# Module: eks
#
# Creates an Amazon EKS cluster with:
# - Managed node group for system workloads (On-Demand, small instance)
# - Karpenter-ready node IAM role and instance profile
# - aws-auth ConfigMap bootstrap for Karpenter and cloudops-ai-deploy role
# - OIDC provider for the cluster (enables IRSA)
# - CloudWatch logging for the control plane
#
# Consumed by: terraform/environments/sydney/main.tf (not yet implemented)
# Depends on:  vpc module (for subnet IDs and VPC ID)

# TODO: implement
