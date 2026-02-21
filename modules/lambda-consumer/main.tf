########################################
# IAM ROLE
########################################

resource "aws_iam_role" "consumer_role" {
  name = "${var.function_name}-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "basic" {
  role       = aws_iam_role.consumer_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy_attachment" "sqs_access" {
  role       = aws_iam_role.consumer_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSQSFullAccess"
}


########################################
# LAMBDA FUNCTION
########################################

resource "aws_lambda_function" "consumer" {
  function_name = var.function_name
  role          = aws_iam_role.consumer_role.arn
  handler       = "lambda_function.lambda_handler"
  runtime       = "python3.9"

  filename         = "${path.module}/../../lambda_consumer_code/lambda_function.zip"
  source_code_hash = filebase64sha256("${path.module}/../../lambda_consumer_code/lambda_function.zip")
}

########################################
# SQS → LAMBDA TRIGGER
########################################

resource "aws_lambda_event_source_mapping" "sqs_trigger" {
  event_source_arn = var.queue_arn
  function_name    = aws_lambda_function.consumer.arn
  batch_size       = 5
}


# IAM Role
resource "aws_iam_role" "lambda2_role" {
  name = "lambda2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Action = "sts:AssumeRole",
      Effect = "Allow",
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })
}

# Custom Policy
resource "aws_iam_policy" "lambda2_policy" {
  name = "lambda2-policy"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [

      {
        Effect = "Allow",
        Action = [
          "sqs:ReceiveMessage",
          "sqs:DeleteMessage",
          "sqs:GetQueueAttributes"
        ],
        Resource = var.queue_arn
      },

      {
        Effect = "Allow",
        Action = [
          "s3:PutObject"
        ],
        Resource = "${var.bucket_arn}/*"
      },

      {
        Effect = "Allow",
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ],
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "attach" {
  role       = aws_iam_role.lambda2_role.name
  policy_arn = aws_iam_policy.lambda2_policy.arn
}

# Lambda Function
resource "aws_lambda_function" "lambda2" {
  function_name = var.function_name


  filename         = "${path.module}/../../lambda_consumer_code/lambda_function.zip"
  handler          = "lambda_function.lambda_handler"
  runtime          = "python3.9"
  role             = aws_iam_role.lambda2_role.arn
  source_code_hash = filebase64sha256("${path.module}/../../lambda_consumer_code/lambda_function.zip")

  environment {
    variables = {
      BUCKET_NAME = var.bucket_name
    }
  }
}
