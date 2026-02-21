variable "function_name" {
  description = "Lambda function name"
  type        = string
}

variable "secret_arn" {
  type = string
}

variable "sns_topic_arn" {
  type = string
}

variable "csv_url" {
  description = "EC2 CSV URL"
  type        = string
}

variable "secret_name" {
  description = "Secrets Manager secret name"
  type        = string
}
