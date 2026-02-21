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
