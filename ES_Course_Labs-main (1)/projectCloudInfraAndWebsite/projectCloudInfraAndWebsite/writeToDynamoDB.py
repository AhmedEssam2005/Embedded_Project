import boto3
import json
import time
from decimal import Decimal

dynamodb = boto3.resource('dynamodb')
# Make sure this matches the exact name of your table in Terraform
table = dynamodb.Table('SensorDataTable') 

def lambda_handler(event, context):
    try:
        # 1. Extract the topic to determine which sensor sent the data.
        # (Requires your IoT Rule to pass the topic name inside the event payload)
        topic = event.get('topic', 'unknown_topic')
        
        # Example topic: 'sensors/heat/data' -> splits to ['sensors', 'heat', 'data']
        topic_parts = topic.split('/')
        if len(topic_parts) >= 2:
            data_type = topic_parts[1]
        else:
            data_type = topic
            
        # 2. Ensure there is a timestamp for the DynamoDB Sort Key
        # If the sensor didn't provide one, generate a current Unix timestamp (in milliseconds)
        timestamp = event.get('timestamp', int(time.time() * 1000))
        
        # 3. DynamoDB does not accept standard Python floats. 
        # We must convert all floats in the payload to DynamoDB 'Decimal' types.
        # The easiest way to convert a deeply nested dictionary is dumping to JSON and reloading with parse_float.
        payload_str = json.dumps(event)
        dynamodb_item = json.loads(payload_str, parse_float=Decimal)
        
        # 4. Attach our Partition Key and Sort Key
        dynamodb_item['data_type'] = data_type
        dynamodb_item['timestamp'] = timestamp
        
        # 5. Write the item to DynamoDB
        table.put_item(Item=dynamodb_item)
        
        print(f"Successfully wrote data for {data_type} to DynamoDB")
        return {
            'statusCode': 200,
            'body': json.dumps('Write successful')
        }
        
    except Exception as e:
        print(f"Error writing to DynamoDB: {str(e)}")
        # Raise the exception so AWS Lambda logs the failure properly
        raise e