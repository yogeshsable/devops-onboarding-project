resource "aws_s3_bucket" "event_bucket" {
  bucket = var.bucket_name
}

resource "aws_s3_bucket_versioning" "versioning" {
  bucket = aws_s3_bucket.event_bucket.id

  versioning_configuration {
    status = "Enabled"
  }
}
