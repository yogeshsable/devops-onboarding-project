########################################
# SQS QUEUE
########################################

resource "aws_sqs_queue" "user_upload_queue" {
  name = var.queue_name

  tags = {
    Project = "devops-onboarding"
  }
}

########################################
# SNS → SQS SUBSCRIPTION
########################################

resource "aws_sns_topic_subscription" "sns_to_sqs" {
  topic_arn = var.sns_topic_arn
  protocol  = "sqs"
  endpoint  = aws_sqs_queue.user_upload_queue.arn
}

########################################
# SQS POLICY (ALLOW SNS)
########################################

resource "aws_sqs_queue_policy" "allow_sns" {
  queue_url = aws_sqs_queue.user_upload_queue.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = "*"
        Action = "sqs:SendMessage"
        Resource = aws_sqs_queue.user_upload_queue.arn
        Condition = {
          ArnEquals = {
            "aws:SourceArn" = var.sns_topic_arn
          }
        }
      }
    ]
  })
}
resource "aws_sqs_queue" "queue" {
  name = var.queue_name
}

resource "aws_sqs_queue_policy" "policy" {
  queue_url = aws_sqs_queue.queue.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Principal = "*",
        Action = "sqs:SendMessage",
        Resource = aws_sqs_queue.queue.arn,
        Condition = {
          ArnEquals = {
            "aws:SourceArn" = var.sns_topic_arn
          }
        }
      }
    ]
  })
}
