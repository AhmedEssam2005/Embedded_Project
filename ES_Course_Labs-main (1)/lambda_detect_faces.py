import json
import boto3
import cv2
import numpy as np
import os
import urllib.request

# S3 client
s3 = boto3.client("s3")

# Haar cascade XML is bundled with OpenCV — resolve its path at cold start
CASCADE_PATH = cv2.data.haarcascades + "haarcascade_frontalface_default.xml"
face_cascade = cv2.CascadeClassifier(CASCADE_PATH)


def lambda_handler(event, context):
    """
    API Gateway → Lambda handler.

    Expected query-string parameters:
        bucket  – S3 bucket name  (e.g. my-surveillance-bucket)
        key     – S3 object key   (e.g. snapshots/frame_001.jpg)

    Returns:
        200 + "INTRUDER DETECTED"  if ≥1 face is found
        200 + "NO INTRUDER"        if the image is clear
        400                        on missing / bad parameters
        500                        on any processing error
    """

    # ------------------------------------------------------------------ #
    # 1. Parse parameters from the API Gateway event
    # ------------------------------------------------------------------ #
    try:
        params = event.get("queryStringParameters") or {}
        bucket = params.get("bucket")
        key    = params.get("key")

        # Also accept a JSON body (POST requests)
        if (not bucket or not key) and event.get("body"):
            body   = json.loads(event["body"])
            bucket = bucket or body.get("bucket")
            key    = key    or body.get("key")

        if not bucket or not key:
            return _response(400, "Missing required parameters: 'bucket' and 'key'")

    except Exception as exc:
        return _response(400, f"Bad request: {exc}")

    # ------------------------------------------------------------------ #
    # 2. Fetch the image from S3
    # ------------------------------------------------------------------ #
    try:
        s3_object  = s3.get_object(Bucket=bucket, Key=key)
        image_bytes = s3_object["Body"].read()
    except s3.exceptions.NoSuchKey:
        return _response(404, f"Object not found: s3://{bucket}/{key}")
    except Exception as exc:
        return _response(500, f"Failed to retrieve image from S3: {exc}")

    # ------------------------------------------------------------------ #
    # 3. Decode bytes → OpenCV image
    # ------------------------------------------------------------------ #
    try:
        np_array = np.frombuffer(image_bytes, dtype=np.uint8)
        image    = cv2.imdecode(np_array, cv2.IMREAD_COLOR)

        if image is None:
            return _response(400, "Could not decode image. Ensure the S3 object is a valid image (JPEG, PNG, …).")

        gray = cv2.cvtColor(image, cv2.COLOR_BGR2GRAY)
    except Exception as exc:
        return _response(500, f"Image processing error: {exc}")

    # ------------------------------------------------------------------ #
    # 4. Run face detection
    # ------------------------------------------------------------------ #
    try:
        faces = face_cascade.detectMultiScale(
            gray,
            scaleFactor=1.1,   # how much the image is scaled at each step
            minNeighbors=5,    # higher = fewer false positives
            minSize=(30, 30),  # ignore tiny detections
        )
    except Exception as exc:
        return _response(500, f"Face detection error: {exc}")

    # ------------------------------------------------------------------ #
    # 5. Return result
    # ------------------------------------------------------------------ #
    face_count = len(faces) if not isinstance(faces, tuple) else 0  # empty tuple when no faces

    if face_count > 0:
        return _response(200, "INTRUDER DETECTED", {
            "faces_detected": face_count,
            "image": f"s3://{bucket}/{key}",
        })
    else:
        return _response(200, "NO INTRUDER", {
            "faces_detected": 0,
            "image": f"s3://{bucket}/{key}",
        })


# ------------------------------------------------------------------ #
# Helper
# ------------------------------------------------------------------ #
def _response(status_code: int, message: str, extra: dict = None):
    body = {"message": message}
    if extra:
        body.update(extra)
    return {
        "statusCode": status_code,
        "headers": {
            "Content-Type": "application/json",
            "Access-Control-Allow-Origin": "*",
        },
        "body": json.dumps(body),
    }
