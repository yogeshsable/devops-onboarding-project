resource "aws_s3_bucket" "tf_state_bucket" {
  bucket = "awdd-onboarding-terraform-state"

  tags = {
    Name    = "tf-state"
    Project = "onboarding"
  }
}


resource "aws_s3_bucket" "test_bucket" {
  bucket = "onboarding-yogesh-test-bucket-12345"

  tags = {
    Name    = "onboarding-test"
    Project = "onboarding"
  }
}

########################################
# SECRETS MANAGER
########################################



module "webserver" {
  source = "./modules/ec2-webserver"

  instance_name = "onboarding-web"
  subnet_id     = var.subnet_id
  vpc_id        = var.vpc_id
  ami_id        = var.ami_id
  instance_type = "t3.micro"
}
module "sns" {
  source         = "./modules/sns"
  topic_name     = "user-upload-topic"
  sqs_queue_arn  = module.sqs.queue_arn
}


data "aws_secretsmanager_secret" "existing_secret" {
  name = "onboarding-webserver-credentials"
}

module "lambda" {
  source         = "./modules/lambda"
  function_name  = "csv-processor"

  secret_arn     = data.aws_secretsmanager_secret.existing_secret.arn
  secret_name    = "onboarding-webserver-credentials"

  sns_topic_arn  = module.sns.topic_arn
  csv_url        = var.csv_url
}

module "sqs" {
  source        = "./modules/sqs"
  queue_name    = "user-upload-queue"
  sns_topic_arn = module.sns.sns_topic_arn
}

module "consumer_lambda" {
  source = "./modules/lambda-consumer"

  function_name = "lambda-consumer"

  queue_arn   = module.sqs.queue_arn
  bucket_name = module.s3_bucket.bucket_name
  bucket_arn  = module.s3_bucket.bucket_arn
}


resource "aws_sns_topic_subscription" "sns_to_sqs" {
  topic_arn = module.sns.topic_arn
  protocol  = "sqs"
  endpoint  = module.sqs.queue_arn
}

module "s3_bucket" {
  source = "./modules/s3"

  bucket_name = "devops-onboarding-events-bucket"
}

