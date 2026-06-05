import json
import boto3
import os

iot_client = boto3.client('iot-data', region_name=os.environ['AWS_REGION'])

ALLOWED_ACTUATORS = {
    'led':    'actuators/led/state',
    'gas_valve': 'actuators/gas_valve/state'
}

def lambda_handler(event, context):
    # Handle CORS preflight
    if event.get('httpMethod') == 'OPTIONS':
        return cors_response(200, {})

    try:
        body = json.loads(event.get('body', '{}'))
    except json.JSONDecodeError:
        return cors_response(400, {'error': 'Invalid JSON body'})

    # --- New Logic for "armed" payload ---
    if 'armed' in body:
        armed_state = body.get('armed')
        
        if armed_state not in (0, 1):
            return cors_response(400, {'error': 'armed value must be 0 or 1'})
            
        topic = 'actuators/armed'
        iot_client.publish(
            topic=topic,
            qos=1,
            payload=json.dumps({'armed': armed_state})
        )
        return cors_response(200, {
            'message': f'Published armed={armed_state} to {topic}'
        })
    # -------------------------------------

    # Existing logic for actuator_type and state
    actuator_type = body.get('actuator_type', '').lower()
    state         = body.get('state')

    # Validate actuator
    if actuator_type not in ALLOWED_ACTUATORS:
        return cors_response(400, {
            'error': f'Invalid request. Body must contain "armed" or a valid "actuator_type": {list(ALLOWED_ACTUATORS.keys())}'
        })

    # Validate state
    if state not in (0, 1):
        return cors_response(400, {'error': 'state must be 0 or 1'})

    topic = ALLOWED_ACTUATORS[actuator_type]

    iot_client.publish(
        topic=topic,
        qos=1,
        payload=json.dumps({'state': state})
    )

    return cors_response(200, {
        'message': f'Published state={state} to {topic}'
    })


def cors_response(status_code, body):
    return {
        'statusCode': status_code,
        'headers': {
            'Access-Control-Allow-Origin':  '*',
            'Access-Control-Allow-Headers': 'Content-Type',
            'Access-Control-Allow-Methods': 'POST, OPTIONS'
        },
        'body': json.dumps(body)
    }