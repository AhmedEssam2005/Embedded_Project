import base64
import time
from AWSIoTPythonSDK.MQTTLib import AWSIoTMQTTClient

# Setup MQTT Client
myMQTTClient = AWSIoTMQTTClient("RaspberryPi")
myMQTTClient.configureEndpoint("YOUR_IOT_://amazonaws.com", 8883)
myMQTTClient.configureCredentials("RootCA.pem", "private.key", "certificate.pem.crt")

myMQTTClient.connect()

while True:
    # 1. Capture image
    with open("/dev/ttyUSB1", "rb") as image_file:
        # 2. Convert to Base64
        encoded_string = base64.b64encode(image_file.read()).decode('utf-8')
    
    # 3. Publish to IoT Topic
    myMQTTClient.publish("pi/image", encoded_string, 0)
    print("Image streamed via MQTT!")
    
    time.sleep(0.5) # Near real-time interval
