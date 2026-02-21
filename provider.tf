terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket = "awdd-onboarding-terraform-state"
    key    = "onboarding-yogesh.tfstate"
    region = "us-east-1"
  }
}

provider "aws" {
  region = var.aws_region
}
