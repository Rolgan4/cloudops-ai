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

variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
  default     = "cloudops-ai-sydney"
}

variable "kubernetes_version" {
  description = "Kubernetes version for the EKS cluster"
  type        = string
  default     = "1.31"
}
