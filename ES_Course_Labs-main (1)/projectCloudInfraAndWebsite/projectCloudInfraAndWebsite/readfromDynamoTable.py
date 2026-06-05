import boto3
import json
from decimal import Decimal

dynamodb = boto3.resource('dynamodb')
table = dynamodb.Table('YourSensorDataTableName')

# Helper to convert DynamoDB Decimals to standard JSON floats
class DecimalEncoder(json.JSONEncoder):
    def default(self, obj):
        if isinstance(obj, Decimal):
            return float(obj)
        return super(DecimalEncoder, self).default(obj)

def lambda_handler(event, context):
    try:
        response = table.query(
            KeyConditionExpression=boto3.dynamodb.conditions.Key('sensor_id').eq('sensor_01'),
            ScanIndexForward=False, # Sorts descending (newest first)
            Limit=1                 # Only grab the single newest record
        )
        
        latest_item = response['Items'][0] if response['Items'] else {}
        
        return {
            'statusCode': 200,
            'headers': {
                'Access-Control-Allow-Origin': '*', # Required for CORS
                'Access-Control-Allow-Headers': 'Content-Type',
                'Access-Control-Allow-Methods': 'OPTIONS,GET'
            },
            'body': json.dumps(latest_item, cls=DecimalEncoder)
        }
    except Exception as e:
        return {
            'statusCode': 500,
            'body': json.dumps({'error': str(e)})
        }
