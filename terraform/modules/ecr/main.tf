# Module: ecr
#
# Creates Amazon ECR repositories for Online Boutique microservices with:
# - One repository per service (emailservice, checkoutservice, etc.)
# - Image scan on push enabled
# - Lifecycle policy: keep last 10 tagged images, expire untagged after 1 day
# - Repository policy granting pull access to cloudops-ai-deploy role
#   and push access to GitHub Actions OIDC role
#
# Consumed by: terraform/environments/sydney/main.tf (not yet implemented)
# Depends on:  bootstrap outputs (for OIDC provider ARN and deploy role ARN)

# TODO: implement
