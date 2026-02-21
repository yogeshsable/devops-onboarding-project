output "queue_arn" {
  value = aws_sqs_queue.user_upload_queue.arn
}

output "queue_url" {
  value = aws_sqs_queue.user_upload_queue.id
}

