variable "aws_account_id" {
  description = "AWS account ID for the cloudops-ai project account"
  type        = string
  validation {
    condition     = can(regex("^[0-9]{12}$", var.aws_account_id))
    error_message = "Must be a 12-digit AWS account ID."
  }
}

variable "aws_region" {
  description = "Primary AWS region"
  type        = string
  default     = "ap-southeast-2"
}

variable "project" {
  description = "Project name, used in resource naming"
  type        = string
  default     = "cloudops-ai"
}

variable "github_org" {
  description = "GitHub org or username for OIDC trust"
  type        = string
  default     = "Rolgan4"
}

variable "environment_ttl_days" {
  description = "Default TTL tag for disposable lab resources"
  type        = number
  default     = 1
}
