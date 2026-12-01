# ADR 001 — Core Technology Decisions

**Status:** Accepted

## Context

CloudOps AI is a portfolio project targeting a Senior Platform Engineer role. The platform must demonstrate production-grade AWS infrastructure skills, GitOps delivery, dynamic node provisioning, observability, and AI-assisted operations — all within a monthly AWS budget of AUD $100–$150. Technology choices need to reflect current industry standards and show depth across the full platform engineering stack.

## Decisions

| Decision | Technology | Rationale |
|---|---|---|
| Kubernetes | Amazon EKS | Managed control plane reduces ops burden; strong ecosystem and industry adoption |
| Infrastructure as Code | Terraform | IaC industry standard; provider ecosystem covers all required AWS services |
| Node provisioning | Karpenter | Dynamic provisioning with Spot support; reduces cost by 60–80% vs On-Demand-only |
| GitOps delivery | Argo CD | Pull-based deployments; strong RBAC; widely adopted in Kubernetes environments |
| AI engine | Amazon Bedrock | AWS-native; no separate API keys or external service dependencies; integrates with IAM |

## Consequences

- **EKS**: Monthly cluster cost ~$70 AUD even when idle; must be torn down when not in active use to meet budget.
- **Terraform**: State must be stored remotely (S3 + DynamoDB locking) from day one; local state is not safe for a shared workflow.
- **Karpenter**: Requires the EKS cluster to be running before Karpenter can be installed; bootstrap order matters.
- **Argo CD**: All application deployments flow through Git; direct `kubectl apply` bypasses GitOps and must be avoided in normal operation.
- **Bedrock**: Model access must be requested per region in the AWS console before the AI features can be used.
