resource "aws_dynamodb_table" "tfstate_lock" {
  name         = "${var.project}-tfstate-lock"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }

  point_in_time_recovery {
    enabled = true
  }

  server_side_encryption {
    enabled     = true
    kms_key_arn = null # null = AWS-managed key (SSE-KMS with aws/dynamodb)
  }

  tags = {
    Project   = var.project
    ManagedBy = "terraform"
    Component = "bootstrap"
  }
}
