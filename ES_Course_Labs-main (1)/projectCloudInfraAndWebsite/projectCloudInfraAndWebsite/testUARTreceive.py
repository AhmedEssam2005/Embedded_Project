import serial
import time
import sys

# --- Configuration ---
PORT = "/dev/ttyUSB0"
BAUD = 9600

def manual_control():
    try:
        # Initialize serial with a 1-second timeout
        ser = serial.Serial(PORT, BAUD, timeout=1)
        print(f"--- Connected to {PORT} at {BAUD} baud ---")
        print("Commands: '1' to turn ON, '0' to turn OFF, 'q' to quit")

        while True:
            # Get user input
            cmd = input("Enter Command (1/0): ").strip().lower()

            if cmd == 'q':
                break
            
            if cmd in ('1', '0'):
                # Send the byte
                ser.write(cmd.encode()) 
                ser.flush() # Force it out of the buffer
                print(f"[SENT] {cmd}")
                
                # Wait a moment and see if the PIC is still alive by 
                # checking if there is any sensor data waiting to be read
                time.sleep(0.5)
                if ser.in_waiting > 0:
                    data = ser.read(ser.in_waiting)
                    print(f"[PIC RESPONSE/DATA]: {data}")
                else:
                    print("[WARN] No data received back. PIC might be frozen.")
            else:
                print("Invalid input. Use '1', '0', or 'q'.")

    except serial.SerialException as e:
        print(f"Error: {e}")
    finally:
        if 'ser' in locals() and ser.is_open:
            ser.close()
            print("Serial port closed.")

if __name__ == "__main__":
    manual_control()