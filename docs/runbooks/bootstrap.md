# Runbook: Apply Terraform Bootstrap

This runbook creates the remote state backend (S3 + DynamoDB) and the GitHub
Actions OIDC provider. It runs once, manually, before any CI/CD pipeline can
apply environment Terraform.

## Prerequisites

- AWS CLI configured with credentials for the target account (admin or
  equivalent; `iam:CreateRole`, `s3:CreateBucket`, `dynamodb:CreateTable`,
  `iam:CreateOpenIDConnectProvider`)
- Terraform >= 1.6 installed (`terraform version`)
- Your 12-digit AWS account ID to hand

## Steps

### 1. Clone the repo

```bash
git clone https://github.com/Rolgan4/cloudops-ai.git
cd cloudops-ai
```

### 2. Enter the bootstrap directory

```bash
cd terraform/bootstrap
```

### 3. Create your tfvars file

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` and replace `123456789012` with your real AWS account
ID. This file is gitignored and will not be committed.

### 4. Initialise Terraform

```bash
terraform init
```

Bootstrap uses a local backend, so no existing bucket is needed.

### 5. Review the plan

```bash
terraform plan
```

Review the resources to be created:
- S3 bucket: `cloudops-ai-tfstate-<ACCOUNT_ID>`
- DynamoDB table: `cloudops-ai-tfstate-lock`
- IAM OIDC provider: `token.actions.githubusercontent.com`
- IAM roles: `cloudops-ai-deploy`, `cloudops-ai-infra`, `cloudops-ai-remediation`,
  `cloudops-ai-cleanup`, `cloudops-ai-readonly`

### 6. Apply

```bash
terraform apply
```

Type `yes` when prompted.

### 7. Record the outputs

```bash
terraform output -json
```

Save the output somewhere safe. You need:
- `state_bucket_name` — for the next step
- `role_arns` — for GitHub Actions secrets and pipeline configuration

### 8. Update the environment backend

Open `terraform/environments/sydney/backend.tf` and replace `ACCOUNT_ID` with
your real account ID (the value of `state_bucket_name` minus the
`cloudops-ai-tfstate-` prefix).

### 9. Commit the backend change

```bash
git add terraform/environments/sydney/backend.tf
git commit -m "chore: set backend bucket for sydney environment"
git push
```

Do **not** commit `terraform.tfvars` — it is gitignored for a reason.

## Notes

- The bootstrap state file (`terraform.tfstate`) is stored locally in
  `terraform/bootstrap/`. Back it up or store it somewhere safe. Losing it
  means manually importing resources if you ever need to change them.
- Running `terraform apply` a second time is safe (idempotent). It will
  report no changes if the resources already exist.
- To tear down the bootstrap (destroy the backend), you must first migrate
  all environment state out of the S3 bucket, then run `terraform destroy`
  in this directory.
