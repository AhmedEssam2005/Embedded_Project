#!/usr/bin/env python3
"""
SecureWatch — Raspberry Pi sensor publisher + actuator subscriber/publisher.

Serial protocol  : /dev/ttyUSB0 emits one byte per reading.
                   Bits: 2=sound  1=motion  0=gas
                   e.g. 6 (0b110) → sound HIGH, motion HIGH, gas LOW

Actuator topics  : actuators/led/state
                   actuators/armed
                   actuators/gas_valve/state      ← auto-published by Pi
                   Inbound payload (led):         {"state": 0|1}
                   Inbound payload (armed):       {"armed": 0|1}

Sensor topics    : sensors/gas/data
                   sensors/motion/data
                   sensors/sound/data
                   sensors/ml_output/data         ← face detection result

Intruder topics  : intruder/state                 ← {"state": 1} on alert,
                                                     {"state": 0} on clear

Intruder logic   : When armed, any of the following triggers the actuators:
                     • face alone
                     • face + motion
                     • motion + sound
                   Face detection runs in a background thread via OpenCV
                   Haar-cascade and updates the shared `face` flag.

Gas valve logic  : Gas sensor HIGH  → valve auto-closed  {"state": 0}
                   Gas sensor LOW   → valve auto-opened   {"state": 1}
"""

import json
import os
import sys
import time
import threading
import serial
import cv2
import paho.mqtt.client as mqtt

# ── Configuration ──────────────────────────────────────────────────────────────

ENDPOINT    = "a1l7epc69d8wl0-ats.iot.us-east-1.amazonaws.com"
CLIENT_ID   = "raspi_001"
CERTS_DIR   = os.path.expanduser("~/certs")
CA_CERT     = f"{CERTS_DIR}/AmazonRootCA1.pem"
DEVICE_CERT = f"{CERTS_DIR}/device.crt"
DEVICE_KEY  = f"{CERTS_DIR}/device.key"
MQTT_PORT   = 8883
INTERVAL    = 5          # seconds between sensor publishes

SERIAL_PORT  = "/dev/ttyUSB0"
BAUD_RATE    = 9600
# Timeout slightly longer than INTERVAL so we don't spin on a missed packet,
# but short enough to detect a dead MCU within one cycle.
SERIAL_TIMEOUT = INTERVAL + 2

# Bit masks for the serial byte
BIT_GAS    = 0b001  # bit 0
BIT_MOTION = 0b010  # bit 1
BIT_SOUND  = 0b100  # bit 2

# Maximum back-off when the MCU goes quiet (seconds)
MAX_BACKOFF = 30

# ── Camera / face-detection configuration ─────────────────────────────────────

CAMERA_INDEX     = 0
CAMERA_WIDTH     = 640
CAMERA_HEIGHT    = 480
CAMERA_FPS       = 30
HAAR_CASCADE_PATH = "/usr/share/opencv4/haarcascades/haarcascade_frontalface_default.xml"

# detectMultiScale tuning — lower scaleFactor catches more faces at the cost
# of speed; minNeighbors=5 reduces false positives.
HAAR_SCALE_FACTOR  = 1.1
HAAR_MIN_NEIGHBORS = 5
FACE_SCAN_INTERVAL = 2.0   # seconds between detection passes

ACTUATOR_TOPICS = [
    "actuators/led/state",
    "actuators/armed",
]

# ── Shared state ───────────────────────────────────────────────────────────────

actuator_state = {
    "led": 0,
}

# Armed flag — set by the website via actuators/armed
armed = False

# Face detection result — updated in real-time by the face_detection_thread.
# Protected by state_lock for cross-thread safety.
face = 0

# Tracks whether we already fired the intruder alert this arm cycle,
# so we don't spam the MCU on every sensor read.
intruder_active = False

# Tracks the last published gas valve state so we only publish on transitions.
# None means we haven't published yet; force publish on first reading.
last_gas_valve_state = None

# serial_lock guards only concurrent *writes* to the port.
# Reads are serialised naturally by the main loop and never overlap with each
# other, so they don't need the lock — holding it across a blocking read was
# what caused the timeout/stall problem.
state_lock  = threading.Lock()
serial_lock = threading.Lock()

# ── Serial helpers ─────────────────────────────────────────────────────────────

def open_serial() -> serial.Serial:
    """Open /dev/ttyUSB0.  Returns None on failure instead of hard-exiting
    so the caller can retry."""
    try:
        ser = serial.Serial(SERIAL_PORT, BAUD_RATE, timeout=SERIAL_TIMEOUT)
        print(f"[SERIAL] Opened {SERIAL_PORT} at {BAUD_RATE} baud")
        return ser
    except serial.SerialException as exc:
        print(f"[ERROR]  Could not open {SERIAL_PORT}: {exc}", file=sys.stderr)
        return None


def open_serial_with_retry(max_attempts: int = 0) -> serial.Serial:
    """
    Keep trying to open the serial port with an increasing back-off.
    max_attempts=0 means retry forever.
    """
    attempt = 0
    delay   = 2
    while True:
        attempt += 1
        ser = open_serial()
        if ser is not None:
            return ser
        if max_attempts and attempt >= max_attempts:
            print("[ERROR]  Giving up on serial port.", file=sys.stderr)
            sys.exit(1)
        print(f"[SERIAL] Retrying in {delay}s …")
        time.sleep(delay)
        delay = min(delay * 2, MAX_BACKOFF)


def read_sensor_byte(ser: serial.Serial) -> int | None:
    """
    Read one sensor value from the serial port.

    The MCU may send either:
      • A raw single byte  (e.g. b'\\x06')
      • An ASCII line      (e.g. b'6\\n')

    Returns an integer 0-7, or None if the read timed out / was invalid.

    NOTE: The serial_lock is intentionally NOT held during ser.read().
    Holding a lock across a multi-second blocking read prevented on_message()
    from writing to the port in a timely fashion and could stall the USB-serial
    driver on some adapters.  Reads are serialised by the main loop; only
    concurrent writes need the lock.
    """
    raw = ser.read(1)          # blocks up to SERIAL_TIMEOUT seconds

    # Drain any trailing bytes (e.g. newline after ASCII digit).
    # Use a short lock window — we're only draining, not blocking.
    if raw and ser.in_waiting:
        with serial_lock:
            ser.read(ser.in_waiting)

    if not raw:
        return None

    byte_val = raw[0]

    # If the MCU sent an ASCII digit, convert '0'–'9' → 0–9
    if 0x30 <= byte_val <= 0x39:
        value = byte_val - 0x30
    else:
        value = byte_val

    if not (0 <= value <= 7):
        print(f"[WARN]   Unexpected serial value {value!r} — ignoring")
        return None

    return value


def parse_sensor_bits(value: int) -> dict[str, bool]:
    """Unpack a 3-bit sensor byte into a named dict.
    Note: gas is inverted — the raw bit is active-low, so HIGH bit → no gas,
    LOW bit → gas detected."""
    return {
        "gas":    not bool(value & BIT_GAS),
        "motion": bool(value & BIT_MOTION),
        "sound":  bool(value & BIT_SOUND),
    }

# ── Face detection (background thread) ────────────────────────────────────────

def face_detection_thread():
    """
    Runs continuously in a daemon thread.  Captures frames from the Pi camera,
    runs Haar-cascade face detection on each one, and writes the result into
    the shared `face` global (0 or 1) under state_lock.

    The thread is intentionally self-healing:
      • If the camera fails to open it retries after a short back-off.
      • If consecutive frame reads fail it reopens the capture device.
    """
    global face

    face_cascade = cv2.CascadeClassifier(HAAR_CASCADE_PATH)
    if face_cascade.empty():
        print(f"[FACE]   ERROR: Could not load cascade from {HAAR_CASCADE_PATH}", file=sys.stderr)
        print("[FACE]   Face detection disabled — `face` will remain 0.", file=sys.stderr)
        return

    print("[FACE]   Cascade loaded. Starting detection loop.")

    while True:
        # ── Open camera ───────────────────────────────────────────────────────
        print(f"[FACE]   Opening camera index {CAMERA_INDEX} ...")
        cap = cv2.VideoCapture(CAMERA_INDEX, cv2.CAP_V4L2)
        cap.set(cv2.CAP_PROP_FOURCC, cv2.VideoWriter_fourcc(*'MJPG'))
        cap.set(cv2.CAP_PROP_FRAME_WIDTH,  CAMERA_WIDTH)
        cap.set(cv2.CAP_PROP_FRAME_HEIGHT, CAMERA_HEIGHT)
        cap.set(cv2.CAP_PROP_FPS,          CAMERA_FPS)

        if not cap.isOpened():
            print("[FACE]   Could not open camera — retrying in 5 s ...", file=sys.stderr)
            time.sleep(5)
            continue

        w = int(cap.get(cv2.CAP_PROP_FRAME_WIDTH))
        h = int(cap.get(cv2.CAP_PROP_FRAME_HEIGHT))
        print(f"[FACE]   Camera opened at {w}x{h}")

        # Flush the buffer — first few frames are often stale
        for _ in range(5):
            cap.read()

        consecutive_failures = 0

        # ── Detection loop ────────────────────────────────────────────────────
        try:
            while True:
                ret, frame = cap.read()

                if not ret:
                    consecutive_failures += 1
                    if consecutive_failures > 30:
                        print("[FACE]   Too many failed reads — reopening camera.")
                        break
                    time.sleep(0.05)
                    continue

                consecutive_failures = 0

                gray  = cv2.cvtColor(frame, cv2.COLOR_BGR2GRAY)
                faces = face_cascade.detectMultiScale(
                    gray,
                    scaleFactor=HAAR_SCALE_FACTOR,
                    minNeighbors=HAAR_MIN_NEIGHBORS,
                )
                detected = 1 if len(faces) > 0 else 0

                with state_lock:
                    face = detected

                if detected:
                    print(f"[FACE]   FACE DETECTED — count: {len(faces)}")
                else:
                    print("[FACE]   Scanning...")

                time.sleep(FACE_SCAN_INTERVAL)

        finally:
            cap.release()
            print("[FACE]   Camera released.")


# ── Intruder detection ─────────────────────────────────────────────────────────

def is_intruder(sensors: dict[str, bool]) -> bool:
    """
    Evaluate intruder conditions against current sensor + face state.

    Conditions (any one sufficient):
      • face alone
      • face + motion
      • motion + sound

    `face` is written by the detection thread under state_lock; we take a
    snapshot here so the evaluation is consistent for this sensor cycle.
    """
    with state_lock:
        current_face = face

    motion = sensors["motion"]
    sound  = sensors["sound"]

    return (
        current_face                         # face alone
        or (current_face and motion)         # face + motion  (subset of above, kept for clarity)
        or (motion and sound)                # motion + sound
    )


def handle_intruder(client: mqtt.Client, ser: serial.Serial, sensors: dict[str, bool]):
    """
    Called every sensor cycle while armed.
    Fires the UART alert on the leading edge of an intruder detection,
    resets when conditions clear so it can re-trigger if needed.
    Publishes intruder/state {"state": 1} on detection and {"state": 0} on clear.
    """
    global intruder_active

    intruder_detected = is_intruder(sensors)

    if intruder_detected and not intruder_active:
        intruder_active = True
        print("[ALERT]  Intruder detected — triggering actuators")
        # Notify all subscribers of the intruder state
        client.publish("intruder/state", json.dumps({"state": 1}), qos=1)
        with serial_lock:
            time.sleep(0.1)  # Give the PIC a breather
            ser.write(b"1")
            ser.flush()
            time.sleep(0.1)

    elif not intruder_detected and intruder_active:
        intruder_active = False
        print("[ALERT]  Intruder conditions cleared")
        # Notify all subscribers that the intruder alert is cleared
        client.publish("intruder/state", json.dumps({"state": 0}), qos=1)
        with serial_lock:
            time.sleep(0.1)  # Give the PIC a breather
            ser.write(b"0")
            ser.flush()
            time.sleep(0.1)

# ── Gas valve auto-control ─────────────────────────────────────────────────────

def handle_gas_valve(client: mqtt.Client, gas_detected: bool):
    """
    Automatically manage the gas valve based on the gas sensor reading:
      • Gas HIGH  → close the valve  (state 0) for safety
      • Gas LOW   → open the valve   (state 1) — gas-free, normal operation

    Only publishes on state transitions to avoid flooding the broker.
    """
    global last_gas_valve_state

    # Gas detected → valve CLOSED (0); no gas → valve OPEN (1)
    desired_valve_state = 0 if gas_detected else 1

    if desired_valve_state != last_gas_valve_state:
        last_gas_valve_state = desired_valve_state
        label = "CLOSED (gas detected)" if gas_detected else "OPEN (gas clear)"
        print(f"[VALVE]  Gas valve auto-set to {label}")
        client.publish(
            "actuators/gas_valve/state",
            json.dumps({"state": desired_valve_state}),
            qos=1,
        )

# ── Face detection publisher ───────────────────────────────────────────────────

def publish_face_detection(client: mqtt.Client):
    """
    Publish the current face detection result to sensors/ml_output/data.
    Reads the shared `face` flag under state_lock so it gets a consistent
    snapshot from the detection thread.
    """
    with state_lock:
        current_face = face

    topic = "sensors/ml_output/data"
    info  = client.publish(topic, json.dumps({"data": current_face}), qos=1)
    if info.rc != mqtt.MQTT_ERR_SUCCESS:
        print(f"[WARN]   Publish to {topic} queued (rc={info.rc})")

# ── MQTT callbacks ─────────────────────────────────────────────────────────────

def on_connect(client, userdata, flags, rc):
    if rc != 0:
        print(f"[ERROR]  MQTT connection failed (rc={rc})", file=sys.stderr)
        return

    print("[MQTT]   Connected to AWS IoT Core")

    for topic in ACTUATOR_TOPICS:
        result, mid = client.subscribe(topic, qos=1)
        status = "OK" if result == mqtt.MQTT_ERR_SUCCESS else f"FAILED (code {result})"
        print(f"[MQTT]   Subscribed to {topic} — {status}")


def on_message(client, userdata, msg):
    """
    Route incoming messages by topic:
      actuators/led/state  → toggle LED via UART
      actuators/armed      → arm / disarm the intruder detection logic
    """
    global armed, intruder_active

    topic = msg.topic
    raw   = msg.payload.decode("utf-8", errors="replace")

    try:
        payload = json.loads(raw)
    except json.JSONDecodeError:
        print(f"[WARN]   Non-JSON payload on {topic}: {raw!r}")
        return

    # ── Armed / disarmed ──────────────────────────────────────────────────────
    if topic == "actuators/armed":
        value = payload.get("armed")
        if value not in (0, 1):
            print(f"[WARN]   Invalid armed value {value!r} — expected 0 or 1")
            return

        with state_lock:
            armed = bool(value)
            if not armed:
                intruder_active = False   # reset alert state on disarm
                # Publish clear intruder state when system is disarmed
                client.publish("intruder/state", json.dumps({"state": 0}), qos=1)

        label = "ARMED" if armed else "DISARMED"
        print(f"[ARM]    System {label}")
        return

    # ── LED control ───────────────────────────────────────────────────────────
    if topic == "actuators/led/state":
        state = payload.get("state")
        if state not in (0, 1):
            print(f"[WARN]   Invalid state {state!r} on {topic} — expected 0 or 1")
            return

        with state_lock:
            actuator_state["led"] = state

        label = "ON" if state else "OFF"
        print(f"[ACT]    led → {label}")

        command = b"1" if state else b"0"
        ser = userdata["ser"]
        with serial_lock:
            time.sleep(0.1)  # Give the PIC a breather
            ser.write(command)
            ser.flush()
            time.sleep(0.1)
        print(f"[UART]   Sent: {command}")
        return

    print(f"[WARN]   Unhandled topic: {topic}")


def on_publish(client, userdata, mid):
    print(f"[MQTT]   Message mid={mid} acknowledged by broker")


def on_disconnect(client, userdata, rc):
    if rc != 0:
        print(f"[WARN]   Unexpected disconnect (rc={rc}) — paho will retry")

# ── MQTT setup ─────────────────────────────────────────────────────────────────

def build_client() -> mqtt.Client:
    client = mqtt.Client(client_id=CLIENT_ID, protocol=mqtt.MQTTv311)
    client.tls_set(ca_certs=CA_CERT, certfile=DEVICE_CERT, keyfile=DEVICE_KEY)
    client.on_connect    = on_connect
    client.on_message    = on_message
    client.on_publish    = on_publish
    client.on_disconnect = on_disconnect
    return client

# ── Publish helpers ────────────────────────────────────────────────────────────

def publish_sensor(client: mqtt.Client, sensor: str, payload: dict):
    topic = f"sensors/{sensor}/data"
    info  = client.publish(topic, json.dumps(payload), qos=1)
    if info.rc != mqtt.MQTT_ERR_SUCCESS:
        print(f"[WARN]   Publish to {topic} queued (rc={info.rc})")

# ── Entry point ────────────────────────────────────────────────────────────────

def main():
    ser    = open_serial_with_retry()
    client = build_client()
    client.user_data_set({"ser": ser})

    print(f"[MQTT]   Connecting to {ENDPOINT}:{MQTT_PORT} ...")
    client.connect(ENDPOINT, MQTT_PORT, keepalive=60)
    client.loop_start()

    # Start face detection in a background daemon thread.
    # Daemon=True means it is killed automatically when the main thread exits.
    t = threading.Thread(target=face_detection_thread, daemon=True, name="FaceDetection")
    t.start()
    print("[FACE]   Detection thread started.")

    consecutive_timeouts = 0

    try:
        while True:
            value = read_sensor_byte(ser)

            if value is None:
                consecutive_timeouts += 1
                backoff = min(2 * consecutive_timeouts, MAX_BACKOFF)

                if consecutive_timeouts == 1:
                    print("[SERIAL] Read timed out — no data from MCU")
                else:
                    print(
                        f"[SERIAL] Still no data from MCU "
                        f"({consecutive_timeouts} consecutive timeouts) "
                        f"— retrying in {backoff}s"
                    )

                # After several misses the adapter may have stalled — reopen it
                if consecutive_timeouts >= 5:
                    print("[SERIAL] Too many timeouts — reopening serial port …")
                    try:
                        ser.close()
                    except Exception:
                        pass
                    ser = open_serial_with_retry()
                    client.user_data_set({"ser": ser})
                    consecutive_timeouts = 0

                time.sleep(backoff)
                continue

            # Successful read — reset timeout counter
            consecutive_timeouts = 0

            sensors = parse_sensor_bits(value)

            print(
                f"[DATA]   raw=0b{value:03b} ({value}) | "
                f"gas={sensors['gas']} motion={sensors['motion']} sound={sensors['sound']}"
            )

            # ── Publish sensor readings ────────────────────────────────────────
            publish_sensor(client, "gas",    {"data": int(sensors["gas"])})
            publish_sensor(client, "motion", {"data": int(sensors["motion"])})
            publish_sensor(client, "sound",  {"data": int(sensors["sound"])})

            # ── Publish face detection output ──────────────────────────────────
            # Publishes current face state to sensors/ml_output/data each cycle.
            # Replace the global `face` variable with real detection output.
            publish_face_detection(client)

            # ── Auto-manage gas valve based on gas sensor ──────────────────────
            handle_gas_valve(client, sensors["gas"])

            # ── Intruder detection (only when armed) ───────────────────────────
            with state_lock:
                currently_armed = armed
            if currently_armed:
                handle_intruder(client, ser, sensors)

    except KeyboardInterrupt:
        print("\n[INFO]   Shutting down gracefully.")
    finally:
        client.loop_stop()
        client.disconnect()
        ser.close()
        print("[INFO]   Disconnected.")


if __name__ == "__main__":
    main()