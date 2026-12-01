# ADR 002 — Terraform Repository Structure

**Status:** Accepted
**Date:** 2026-12-01

## Context

The platform needs a Terraform layout that supports multiple environments, a one-time bootstrap, and reusable modules, while keeping the state backend secure and the pipeline permissions separate from the bootstrap.

## Decision

- `terraform/bootstrap/` uses local state and creates the S3/DynamoDB backend and OIDC provider. It is applied once manually by an administrator.
- `terraform/environments/<name>/` uses the S3 backend and is applied by GitHub Actions using the `cloudops-ai-infra` OIDC role.
- `terraform/modules/` holds reusable modules consumed by environments.
- Separate IAM roles per function (deploy, infra, remediation, cleanup, readonly) enforce least privilege.

## Consequences

- Bootstrap must be applied before any environment can run `terraform init`.
- The infra role uses PowerUserAccess in this lab context; a production platform would use a custom policy.
- State is encrypted at rest and versioned; lock table prevents concurrent applies.
