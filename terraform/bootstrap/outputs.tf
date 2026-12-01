output "state_bucket_name" {
  description = "Name of the Terraform state S3 bucket"
  value       = aws_s3_bucket.tfstate.bucket
}

output "state_bucket_arn" {
  description = "ARN of the Terraform state S3 bucket"
  value       = aws_s3_bucket.tfstate.arn
}

output "dynamodb_table_name" {
  description = "Name of the Terraform state lock DynamoDB table"
  value       = aws_dynamodb_table.tfstate_lock.name
}

output "oidc_provider_arn" {
  description = "ARN of the GitHub Actions OIDC provider"
  value       = aws_iam_openid_connect_provider.github_actions.arn
}

output "role_arns" {
  description = "ARNs of all cloudops-ai IAM roles"
  value = {
    deploy      = aws_iam_role.deploy.arn
    infra       = aws_iam_role.infra.arn
    remediation = aws_iam_role.remediation.arn
    cleanup     = aws_iam_role.cleanup.arn
    readonly    = aws_iam_role.readonly.arn
  }
}
