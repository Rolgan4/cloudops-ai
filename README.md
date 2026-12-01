# CloudOps AI — AWS Platform Engineering & Autonomous Operations Platform

![CI](https://github.com/Rolgan4/cloudops-ai/actions/workflows/terraform-checks.yml/badge.svg)
![License](https://img.shields.io/badge/license-MIT-blue.svg)

CloudOps AI is a portfolio project demonstrating senior platform engineering capabilities on AWS. It provisions a production-grade EKS cluster using Terraform and Karpenter for dynamic node provisioning (Spot and On-Demand), deploys applications via Argo CD following a GitOps model, and observes the platform with Prometheus and Grafana. The project adds an AI-assisted incident investigation layer powered by Amazon Bedrock and AWS Step Functions, enabling autonomous root-cause analysis on alerts.

---

## Architecture

> Coming soon — architecture diagram and component overview will be added after the initial infrastructure is live.

## Quick Start

> In progress — prerequisites, bootstrapping steps, and environment setup instructions will be added here.

## Repositories

| Repository | Description |
|---|---|
| [cloudops-ai](https://github.com/Rolgan4/cloudops-ai) | Platform infrastructure, IaC, Lambda functions, Step Functions workflows |
| [cloudops-boutique](https://github.com/Rolgan4/cloudops-boutique) | Application — Google Online Boutique deployed to EKS via Helm and Argo CD |

## Technology Stack

| Layer | Technology |
|---|---|
| Cloud | AWS (ap-southeast-2 primary, ap-southeast-4 DR) |
| IaC | Terraform |
| Kubernetes | Amazon EKS |
| Node provisioning | Karpenter (Spot + On-Demand) |
| GitOps | Argo CD |
| Observability | Prometheus, Grafana, OpenTelemetry |
| AI engine | Amazon Bedrock |
| Orchestration | AWS Step Functions |
| Serverless | AWS Lambda (Python) |

## Phases

| Phase | Description | Status |
|---|---|---|
| 1 | AWS account setup, EKS cluster, Karpenter, Argo CD | Not started |
| 2 | Online Boutique deployment, Helm charts, GitOps pipeline | Not started |
| 3 | Observability stack (Prometheus, Grafana, OTel) | Not started |
| 4 | AI incident investigation (Bedrock, Step Functions, Lambda) | Not started |
| 5 | Public recruiter dashboard (React, S3, CloudFront) | Not started |

## Cost

Target: AUD $100–$150/month. Cost breakdown and optimisation notes will be added when the platform is live.

## License

MIT
