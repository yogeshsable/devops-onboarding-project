resource "aws_sns_topic" "user_upload_topic" {
  name = var.topic_name

  tags = {
    Name    = var.topic_name
    Project = "devops-onboarding"
  }
}


resource "aws_sns_topic_subscription" "sqs_sub" {
  topic_arn = aws_sns_topic.user_upload_topic.arn
  protocol  = "sqs"
  endpoint  = var.sqs_queue_arn
}
