# Module: karpenter
#
# Installs and configures Karpenter for dynamic node provisioning with:
# - Karpenter controller IAM role (IRSA) with node lifecycle permissions
# - SQS queue and EventBridge rules for spot interruption handling
# - NodePool and EC2NodeClass resources (via kubectl/helm provider)
#   - Mix of Spot and On-Demand; Spot is preferred to meet budget target
#   - Instance families: m5, m6i, c5, c6i (burstable t3 for non-critical)
# - Helm release for Karpenter controller
#
# Consumed by: terraform/environments/sydney/main.tf (not yet implemented)
# Depends on:  eks module (for cluster endpoint, OIDC issuer, node role ARN)

# TODO: implement
