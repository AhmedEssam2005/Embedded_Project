# ==============================================================================
# ACTUATOR LAMBDA (Publishes to IoT Core topics)
# ==============================================================================

data "archive_file" "actuator_lambda_zip" {
  type        = "zip"
  output_path = "./publishToIoT.zip"
  source_file = "./publishToIoT.py"
}

resource "aws_iam_role" "actuator_lambda_role" {
  name = "actuator_lambda_execution_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy" "actuator_lambda_policy" {
  name = "actuator_lambda_policy"
  role = aws_iam_role.actuator_lambda_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"]
        Resource = "arn:aws:logs:*:*:*"
      },
      {
        Effect = "Allow"
        Action = "iot:Publish"
        Resource = [
          "arn:aws:iot:${data.aws_region.current.id}:${data.aws_caller_identity.current.account_id}:topic/actuators/led/state",
          "arn:aws:iot:${data.aws_region.current.id}:${data.aws_caller_identity.current.account_id}:topic/actuators/gas_valve/state",
          "arn:aws:iot:${data.aws_region.current.id}:${data.aws_caller_identity.current.account_id}:topic/actuators/armed"
        ]
      }
    ]
  })
}

resource "aws_lambda_function" "actuator_lambda" {
  function_name    = "PublishActuatorCommand"
  filename         = data.archive_file.actuator_lambda_zip.output_path
  source_code_hash = data.archive_file.actuator_lambda_zip.output_base64sha256
  role             = aws_iam_role.actuator_lambda_role.arn
  handler          = "publishToIoT.lambda_handler"
  runtime          = "python3.14"
  timeout          = 10
}

# ==============================================================================
# API GATEWAY — POST /actuators
# ==============================================================================

resource "aws_api_gateway_rest_api" "actuator_api" {
  name        = "ActuatorControlAPI"
  description = "API to control LED and gas valve actuators via IoT Core"
}

resource "aws_api_gateway_resource" "actuators_resource" {
  rest_api_id = aws_api_gateway_rest_api.actuator_api.id
  parent_id   = aws_api_gateway_rest_api.actuator_api.root_resource_id
  path_part   = "actuators"
}

# POST method
resource "aws_api_gateway_method" "post_actuator" {
  rest_api_id   = aws_api_gateway_rest_api.actuator_api.id
  resource_id   = aws_api_gateway_resource.actuators_resource.id
  http_method   = "POST"
  authorization = "NONE"
}

# OPTIONS method (CORS preflight)
resource "aws_api_gateway_method" "options_actuator" {
  rest_api_id   = aws_api_gateway_rest_api.actuator_api.id
  resource_id   = aws_api_gateway_resource.actuators_resource.id
  http_method   = "OPTIONS"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "actuator_lambda_integration" {
  rest_api_id             = aws_api_gateway_rest_api.actuator_api.id
  resource_id             = aws_api_gateway_resource.actuators_resource.id
  http_method             = aws_api_gateway_method.post_actuator.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.actuator_lambda.invoke_arn
}

# Route OPTIONS through the same Lambda (it handles CORS response internally)
resource "aws_api_gateway_integration" "options_integration" {
  rest_api_id             = aws_api_gateway_rest_api.actuator_api.id
  resource_id             = aws_api_gateway_resource.actuators_resource.id
  http_method             = aws_api_gateway_method.options_actuator.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.actuator_lambda.invoke_arn
}

resource "aws_lambda_permission" "allow_apigw_actuator" {
  statement_id  = "AllowAPIGatewayInvokeActuator"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.actuator_lambda.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.actuator_api.execution_arn}/*/*"
}

resource "aws_api_gateway_deployment" "actuator_api_deployment" {
  rest_api_id = aws_api_gateway_rest_api.actuator_api.id

  triggers = {
    redeployment = sha1(jsonencode([
      aws_api_gateway_resource.actuators_resource.id,
      aws_api_gateway_method.post_actuator.id,
      aws_api_gateway_integration.actuator_lambda_integration.id,
    ]))
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_api_gateway_stage" "actuator_prod" {
  rest_api_id   = aws_api_gateway_rest_api.actuator_api.id
  deployment_id = aws_api_gateway_deployment.actuator_api_deployment.id
  stage_name    = "prod"
}

resource "aws_api_gateway_method_settings" "actuator_throttle" {
  rest_api_id = aws_api_gateway_rest_api.actuator_api.id
  stage_name  = aws_api_gateway_stage.actuator_prod.stage_name
  method_path = "*/*"

  settings {
    throttling_rate_limit  = 1
    throttling_burst_limit = 1
  }
}

# ==============================================================================
# OUTPUT
# ==============================================================================

output "actuator_api_url" {
  description = "POST to this URL with actuator_type and state in the body"
  value       = "${aws_api_gateway_stage.actuator_prod.invoke_url}/actuators"
}