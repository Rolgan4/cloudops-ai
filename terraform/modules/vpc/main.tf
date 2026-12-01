# Module: vpc
#
# Creates a VPC suitable for EKS in ap-southeast-2 (Sydney) with:
# - 3 public subnets and 3 private subnets across all available AZs
# - NAT Gateway (single, to minimise cost for lab use)
# - Internet Gateway
# - Route tables for public and private subnets
# - Required subnet tags for EKS and Karpenter auto-discovery
#   (kubernetes.io/role/elb=1, kubernetes.io/role/internal-elb=1)
# - VPC Flow Logs to CloudWatch for observability
#
# Consumed by: terraform/environments/sydney/main.tf (not yet implemented)

# TODO: implement
