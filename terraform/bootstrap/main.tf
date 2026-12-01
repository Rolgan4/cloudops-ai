terraform {
  required_version = ">= 1.6"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Bootstrap uses local state -- it cannot use the S3 bucket it creates.
  # After applying, copy outputs to terraform/environments/*/backend.tf.
  backend "local" {}
}

provider "aws" {
  region = var.aws_region
}
