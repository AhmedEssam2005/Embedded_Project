terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "us-east-1" # Recommended for CloudFront/Cognito integrations
}

# Fetch dynamic Account ID and Region for use in ARNs
data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

# ==============================================================================
# VARIABLES
# ==============================================================================

variable "domain_name" {
  description = "The subdomain for the website"
  type        = string
  default     = "embedded.yass1n.com"
}

variable "certificate_arn" {
  description = "ACM certificate ARN (must be in us-east-1 for CloudFront)"
  type        = string
  sensitive   = true
}

variable "hosted_zone_id" {
  description = "Route53 Hosted Zone ID for yass1n.com where records will be created"
  type        = string
  sensitive   = true
}

# ==============================================================================
# DYNAMODB TABLE
# ==============================================================================

resource "aws_dynamodb_table" "sensor_data" {
  name           = "SensorDataTable"
  billing_mode   = "PAY_PER_REQUEST"
  
  # A Sort Key is mandatory if you are using ScanIndexForward=False in your Query
  hash_key       = "data_type"
  range_key      = "timestamp" 

  attribute {
    name = "data_type"
    type = "S"
  }

  attribute {
    name = "timestamp"
    type = "N" # Assuming timestamp is stored as a Unix Epoch Number
  }

  tags = {
    Name = "IoT Sensor Data Table"
  }
}

# ==============================================================================
# LAMBDA FUNCTION
# ==============================================================================

# 1. Package the Python code automatically
data "archive_file" "lambda_zip" {
  type        = "zip"
  output_path = "./lambda_function.zip"
  source_file = "./writeToDynamoDB.py"
}

# 2. Lambda IAM Role
resource "aws_iam_role" "lambda_exec_role" {
  name = "sensor_lambda_execution_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })
}

# 3. Lambda IAM Policy (Logs + DynamoDB Read access)
resource "aws_iam_role_policy" "lambda_policy" {
  name = "sensor_lambda_dynamodb_policy"
  role = aws_iam_role.lambda_exec_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:*"
      },
      {
        # NEW CHANGE: Allow Lambda to write new rows to the table
        Effect = "Allow"
        Action = [
          "dynamodb:PutItem"
        ]
        Resource = aws_dynamodb_table.sensor_data.arn
      }
    ]
  })
}

# 4. Deploy the Lambda Function
resource "aws_lambda_function" "sensor_lambda" {
  function_name    = "WriteLatestSensorData"
  filename         = data.archive_file.lambda_zip.output_path
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256
  role             = aws_iam_role.lambda_exec_role.arn
  handler          = "writeToDynamoDB.lambda_handler"
  runtime          = "python3.14" # Updated to modern runtime
  timeout          = 10
}

# AWS IOT CORE RULE & LAMBDA TRIGGER PERMISSIONS
# 1. Allow our Lambda function to be invoked by IoT Core
resource "aws_lambda_permission" "allow_iot_invoke" {
  statement_id  = "AllowExecutionFromIoTCore"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.sensor_lambda.function_name
  principal     = "iot.amazonaws.com"
  
  # Restrict invocation so only this specific IoT rule can trigger it
  source_arn    = aws_iot_topic_rule.sensor_dynamo_rule.arn
}

# 2. Create the IoT Topic Rule
resource "aws_iot_topic_rule" "sensor_dynamo_rule" {
  name        = "WriteSensorDataToDynamoDB"
  description = "Routes incoming sensor telemetry to Lambda to be written to DynamoDB"
  enabled     = true
  
  # The SQL statement uses the '+' wildcard to match heat_sensor, sound_sensor, etc.
  # 'topic() AS topic' injects the exact topic name into the payload so your Python script can read it.
  sql         = "SELECT *, topic() AS topic FROM 'sensors/+/data'"
  sql_version = "2016-03-23"

  lambda {
    function_arn = aws_lambda_function.sensor_lambda.arn
  }

  # Ensure the rule isn't created until the Lambda function actually exists
  depends_on = [aws_lambda_function.sensor_lambda]
}



# ==============================================================================
# COGNITO IDENTITY POOL (FOR IOT WEBSOCKETS)
# ==============================================================================

resource "aws_cognito_identity_pool" "iot_guest_pool" {
  identity_pool_name               = "SecureWatchGuestPool"
  allow_unauthenticated_identities = true
}

resource "aws_iam_role" "cognito_unauth_role" {
  name = "cognito_iot_guest_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Federated = "cognito-identity.amazonaws.com"
      }
      Action = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "cognito-identity.amazonaws.com:aud" = aws_cognito_identity_pool.iot_guest_pool.id
        }
        "ForAnyValue:StringLike" = {
          "cognito-identity.amazonaws.com:amr" = "unauthenticated"
        }
      }
    }]
  })
}

# Granular IoT Policy for WebSockets
resource "aws_iam_role_policy" "cognito_iot_policy" {
  name = "CognitoIoTAccessPolicy"
  role = aws_iam_role.cognito_unauth_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "iot:Connect"
        Resource = "arn:aws:iot:${data.aws_region.current.id}:${data.aws_caller_identity.current.account_id}:client/dashboard_user_*"
      },
      {
        Effect   = "Allow"
        Action   = "iot:Subscribe"
        Resource = [
          "arn:aws:iot:${data.aws_region.current.id}:${data.aws_caller_identity.current.account_id}:topicfilter/sensors/sound/data",
          "arn:aws:iot:${data.aws_region.current.id}:${data.aws_caller_identity.current.account_id}:topicfilter/sensors/motion/data",
          "arn:aws:iot:${data.aws_region.current.id}:${data.aws_caller_identity.current.account_id}:topicfilter/sensors/gas/data",
          "arn:aws:iot:${data.aws_region.current.id}:${data.aws_caller_identity.current.account_id}:topicfilter/sensors/ml_output/data",
          "arn:aws:iot:${data.aws_region.current.id}:${data.aws_caller_identity.current.account_id}:topicfilter/actuators/gas_valve/state",
          "arn:aws:iot:${data.aws_region.current.id}:${data.aws_caller_identity.current.account_id}:topicfilter/actuators/led/state",
          "arn:aws:iot:${data.aws_region.current.id}:${data.aws_caller_identity.current.account_id}:topicfilter/intruder/state"
        ]
      },
      {
        Effect   = "Allow"
        Action   = "iot:Receive"
        Resource = [
          "arn:aws:iot:${data.aws_region.current.id}:${data.aws_caller_identity.current.account_id}:topic/sensors/sound/data",
          "arn:aws:iot:${data.aws_region.current.id}:${data.aws_caller_identity.current.account_id}:topic/sensors/motion/data",
          "arn:aws:iot:${data.aws_region.current.id}:${data.aws_caller_identity.current.account_id}:topic/sensors/gas/data",
          "arn:aws:iot:${data.aws_region.current.id}:${data.aws_caller_identity.current.account_id}:topic/sensors/ml_output/data",
          "arn:aws:iot:${data.aws_region.current.id}:${data.aws_caller_identity.current.account_id}:topic/actuators/gas_valve/state",
          "arn:aws:iot:${data.aws_region.current.id}:${data.aws_caller_identity.current.account_id}:topic/actuators/led/state",
          "arn:aws:iot:${data.aws_region.current.id}:${data.aws_caller_identity.current.account_id}:topic/intruder/state"
        ]
      }
    ]
  })
}

resource "aws_cognito_identity_pool_roles_attachment" "main" {
  identity_pool_id = aws_cognito_identity_pool.iot_guest_pool.id
  roles = {
    "unauthenticated" = aws_iam_role.cognito_unauth_role.arn
  }
}

# ==============================================================================
# S3, CLOUDFRONT, AND ROUTE53 (STATIC WEBSITE)
# ==============================================================================

resource "aws_s3_bucket" "bucket" {
  bucket = var.domain_name

  tags = {
    Name = "SecureWatch Website Bucket"
  }
}

resource "aws_s3_bucket_versioning" "bucket_versioning" {
  bucket = aws_s3_bucket.bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "bucket_pab" {
  bucket                  = aws_s3_bucket.bucket.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_cloudfront_origin_access_control" "oac" {
  name                              = "${var.domain_name}-oac-for-embedded-S3"
  description                       = "OAC for CloudFront to access the Embedded project's S3 bucket"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_distribution" "distribution" {
  enabled             = true
  is_ipv6_enabled     = true  
  http_version        = "http2"  
  comment             = "SecureWatch Dashboard CDN"
  default_root_object = "index.html"
  aliases             = [var.domain_name]

  origin {
    origin_id                = "S3Origin"
    domain_name              = aws_s3_bucket.bucket.bucket_regional_domain_name
    origin_access_control_id = aws_cloudfront_origin_access_control.oac.id
  }

  default_cache_behavior {
    target_origin_id       = "S3Origin"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    compress               = true

    cache_policy_id          = "658327ea-f89d-4fab-a63d-7e88639e58f6" # Managed-CachingOptimized
    origin_request_policy_id = "88a5eaf4-2fd4-4709-b370-b4c650ea3fcf" # Managed-CORS-S3Origin
  }

  viewer_certificate {
    acm_certificate_arn      = var.certificate_arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  tags = {
    Name = "SecureWatch Distribution"
  }
}

resource "aws_s3_bucket_policy" "bucket_policy" {
  bucket = aws_s3_bucket.bucket.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "AllowCloudFrontAccessOnly"
        Effect    = "Allow"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
        Action   = "s3:GetObject"
        Resource = "${aws_s3_bucket.bucket.arn}/*"
        Condition = {
          StringEquals = {
            "AWS:SourceArn" = aws_cloudfront_distribution.distribution.arn
          }
        }
      }
    ]
  })
}

resource "aws_route53_record" "a_record" {
  zone_id = var.hosted_zone_id
  name    = var.domain_name
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.distribution.domain_name
    zone_id                = "Z2FDTNDATAQYW2" # CloudFront static hosted zone ID
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "aaaa_record" {
  zone_id = var.hosted_zone_id
  name    = var.domain_name
  type    = "AAAA"

  alias {
    name                   = aws_cloudfront_distribution.distribution.domain_name
    zone_id                = "Z2FDTNDATAQYW2"
    evaluate_target_health = false
  }
}


# ==============================================================================
# IOT CORE - RASPBERRY PI CERTIFICATE, POLICY & ATTACHMENT
# ==============================================================================

# 1. Register the Thing (the logical representation of your Pi)
resource "aws_iot_thing" "raspberry_pi" {
  name = "RaspberryPi"

  attributes = {
    device_type = "raspberry_pi"
    location    = "home"          # change to wherever it's deployed
  }
}

# 2. Attach the certificate to the Thing
#    (the cert↔policy attachment you already have is separate —
#     you need BOTH: cert→thing AND cert→policy)
resource "aws_iot_thing_principal_attachment" "raspberry_pi_cert_attachment" {
  thing     = aws_iot_thing.raspberry_pi.name
  principal = aws_iot_certificate.raspberry_pi_cert.arn
}

# 3. Generate the X.509 certificate + key pair in IoT Core
resource "aws_iot_certificate" "raspberry_pi_cert" {
  active = true
}

# 4. Define what the certificate is allowed to do
resource "aws_iot_policy" "raspberry_pi_policy" {
  name = "RaspberryPiIoTPolicy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "AllowConnect"
        Effect   = "Allow"
        Action   = "iot:Connect"
        Resource = "arn:aws:iot:${data.aws_region.current.id}:${data.aws_caller_identity.current.account_id}:client/raspi_*"
      },
      {
        Sid    = "AllowPublishToSensorTopics"
        Effect = "Allow"
        Action = "iot:Publish"
        Resource = [
          "arn:aws:iot:${data.aws_region.current.id}:${data.aws_caller_identity.current.account_id}:topic/sensors/sound/data",
          "arn:aws:iot:${data.aws_region.current.id}:${data.aws_caller_identity.current.account_id}:topic/sensors/motion/data",
          "arn:aws:iot:${data.aws_region.current.id}:${data.aws_caller_identity.current.account_id}:topic/sensors/gas/data",
          "arn:aws:iot:${data.aws_region.current.id}:${data.aws_caller_identity.current.account_id}:topic/sensors/ml_output/data"
        ]
      },
      {
        Sid    = "AllowPublishToActuatorTopics"
        Effect = "Allow"
        Action = "iot:Publish"
        Resource = [
          # Pi auto-publishes gas valve state changes based on the gas sensor
          "arn:aws:iot:${data.aws_region.current.id}:${data.aws_caller_identity.current.account_id}:topic/actuators/gas_valve/state",
          "arn:aws:iot:${data.aws_region.current.id}:${data.aws_caller_identity.current.account_id}:topic/actuators/led/state"
        ]
      },
      {
        # Added: Pi must be able to publish intruder alert state changes
        Sid    = "AllowPublishToIntruderTopic"
        Effect = "Allow"
        Action = "iot:Publish"
        Resource = "arn:aws:iot:${data.aws_region.current.id}:${data.aws_caller_identity.current.account_id}:topic/intruder/state"
      },
      {
        Sid    = "AllowSubscribeToActuatorTopics"
        Effect = "Allow"
        Action = "iot:Subscribe"
        Resource = [
          "arn:aws:iot:${data.aws_region.current.id}:${data.aws_caller_identity.current.account_id}:topicfilter/actuators/gas_valve/state",
          "arn:aws:iot:${data.aws_region.current.id}:${data.aws_caller_identity.current.account_id}:topicfilter/actuators/led/state",
          "arn:aws:iot:${data.aws_region.current.id}:${data.aws_caller_identity.current.account_id}:topicfilter/actuators/armed"
        ]
      },
      {
        Sid    = "AllowReceiveFromActuatorTopics"
        Effect = "Allow"
        Action = "iot:Receive"
        Resource = [
          "arn:aws:iot:${data.aws_region.current.id}:${data.aws_caller_identity.current.account_id}:topic/actuators/gas_valve/state",
          "arn:aws:iot:${data.aws_region.current.id}:${data.aws_caller_identity.current.account_id}:topic/actuators/led/state",
          "arn:aws:iot:${data.aws_region.current.id}:${data.aws_caller_identity.current.account_id}:topic/actuators/armed"
        ]
      }
    ]
  })
}

# 5. Attach the policy to the certificate
resource "aws_iot_policy_attachment" "raspberry_pi_policy_attachment" {
  policy = aws_iot_policy.raspberry_pi_policy.name
  target = aws_iot_certificate.raspberry_pi_cert.arn
}

# ==============================================================================
# OUTPUTS - Copy these files onto your Raspberry Pi
# ==============================================================================

# The cert and private key are sensitive — they only appear in state once on creation.
# Run: terraform output -raw raspberry_pi_certificate_pem > device.crt
# Run: terraform output -raw raspberry_pi_private_key    > device.key
# The Amazon Root CA can be downloaded from:
# https://www.amazontrust.com/repository/AmazonRootCA1.pem

output "raspberry_pi_certificate_pem" {
  description = "Device certificate — save as device.crt on the Pi"
  value       = aws_iot_certificate.raspberry_pi_cert.certificate_pem
  sensitive   = true
}

output "raspberry_pi_private_key" {
  description = "Private key — save as device.key on the Pi"
  value       = aws_iot_certificate.raspberry_pi_cert.private_key
  sensitive   = true
}

output "raspberry_pi_certificate_arn" {
  description = "Certificate ARN (for reference)"
  value       = aws_iot_certificate.raspberry_pi_cert.arn
}

# ==============================================================================
# OUTPUTS
# ==============================================================================

output "cognito_identity_pool_id" {
  description = "COPY THIS INTO YOUR index.html (IDENTITY_POOL_ID)"
  value       = aws_cognito_identity_pool.iot_guest_pool.id
}

output "dynamodb_table_name" {
  value = aws_dynamodb_table.sensor_data.name
}

output "website_url" {
  value = "https://${var.domain_name}"
}
