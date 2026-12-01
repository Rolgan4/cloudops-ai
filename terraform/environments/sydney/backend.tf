# Run terraform/bootstrap first to create this bucket and table.
# After applying bootstrap, replace ACCOUNT_ID with the value from:
#   terraform -chdir=terraform/bootstrap output -raw state_bucket_name
terraform {
  backend "s3" {
    bucket         = "cloudops-ai-tfstate-ACCOUNT_ID" # Replace ACCOUNT_ID
    key            = "environments/sydney/terraform.tfstate"
    region         = "ap-southeast-2"
    dynamodb_table = "cloudops-ai-tfstate-lock"
    encrypt        = true
  }
}
