terraform {
  required_version = ">= 1.5"

  backend "s3" {
    bucket = "hello-api-tfstate-637245294452"
    key    = "dev/terraform.tfstate"
    region = "eu-west-1"
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.0"
    }
  }
}
