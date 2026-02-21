output "sns_topic_arn" {
  description = "SNS Topic ARN"
  value       = aws_sns_topic.user_upload_topic.arn
}

output "sns_topic_name" {
  value = aws_sns_topic.user_upload_topic.name
}

output "topic_arn" {
  value = aws_sns_topic.user_upload_topic.arn
}
