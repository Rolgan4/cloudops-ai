# ─────────────────────────────────────────────────────────────────────────────
# Local: shared OIDC condition base
# ─────────────────────────────────────────────────────────────────────────────
locals {
  oidc_provider_url_stripped = replace(
    aws_iam_openid_connect_provider.github_actions.url,
    "https://",
    ""
  )
}

# ─────────────────────────────────────────────────────────────────────────────
# Role 1: cloudops-ai-deploy
# Trust: GitHub Actions from cloudops-boutique repo (application deployment)
# Permissions: ECR push/pull, EKS describe, S3 read on tfstate bucket
# ─────────────────────────────────────────────────────────────────────────────
data "aws_iam_policy_document" "deploy_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github_actions.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${local.oidc_provider_url_stripped}:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringLike"
      variable = "${local.oidc_provider_url_stripped}:sub"
      values   = ["repo:${var.github_org}/cloudops-boutique:*"]
    }
  }
}

data "aws_iam_policy_document" "deploy_inline" {
  statement {
    sid    = "ECRAuth"
    effect = "Allow"
    actions = [
      "ecr:GetAuthorizationToken",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "ECRPushPull"
    effect = "Allow"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:PutImage",
      "ecr:InitiateLayerUpload",
      "ecr:UploadLayerPart",
      "ecr:CompleteLayerUpload",
      "ecr:BatchGetImage",
      "ecr:GetDownloadUrlForLayer",
    ]
    resources = ["arn:aws:ecr:${var.aws_region}:${var.aws_account_id}:repository/*"]
  }

  statement {
    sid    = "EKSDescribe"
    effect = "Allow"
    actions = [
      "eks:DescribeCluster",
    ]
    resources = ["arn:aws:eks:${var.aws_region}:${var.aws_account_id}:cluster/*"]
  }

  statement {
    sid    = "TFStateRead"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:ListBucket",
    ]
    resources = [
      aws_s3_bucket.tfstate.arn,
      "${aws_s3_bucket.tfstate.arn}/*",
    ]
  }
}

resource "aws_iam_role" "deploy" {
  name               = "${var.project}-deploy"
  assume_role_policy = data.aws_iam_policy_document.deploy_trust.json

  tags = {
    Project   = var.project
    ManagedBy = "terraform"
    Component = "iam"
  }
}

resource "aws_iam_role_policy" "deploy_inline" {
  name   = "deploy-inline"
  role   = aws_iam_role.deploy.id
  policy = data.aws_iam_policy_document.deploy_inline.json
}

# ─────────────────────────────────────────────────────────────────────────────
# Role 2: cloudops-ai-infra
# Trust: GitHub Actions from cloudops-ai repo (infrastructure deployment)
# Permissions: PowerUserAccess (intentionally broad for lab) + self-protection deny
# ─────────────────────────────────────────────────────────────────────────────
data "aws_iam_policy_document" "infra_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github_actions.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${local.oidc_provider_url_stripped}:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringLike"
      variable = "${local.oidc_provider_url_stripped}:sub"
      values   = ["repo:${var.github_org}/cloudops-ai:*"]
    }
  }
}

# Self-protection: prevent the pipeline from deleting its own IAM roles.
# The infra pipeline uses PowerUserAccess (AWS managed) for this lab --
# a production platform would use a custom least-privilege policy instead.
data "aws_iam_policy_document" "infra_self_protect_deny" {
  statement {
    sid    = "DenyDeleteOwnRoles"
    effect = "Deny"
    actions = [
      "iam:DeleteRole",
      "iam:DeleteRolePolicy",
      "iam:DetachRolePolicy",
    ]
    resources = [
      "arn:aws:iam::${var.aws_account_id}:role/${var.project}-*",
    ]
  }

  statement {
    sid    = "DenyDeleteOwnPolicies"
    effect = "Deny"
    actions = [
      "iam:DeletePolicy",
      "iam:DeletePolicyVersion",
    ]
    resources = [
      "arn:aws:iam::${var.aws_account_id}:policy/${var.project}-*",
    ]
  }
}

resource "aws_iam_role" "infra" {
  name               = "${var.project}-infra"
  assume_role_policy = data.aws_iam_policy_document.infra_trust.json

  tags = {
    Project   = var.project
    ManagedBy = "terraform"
    Component = "iam"
  }
}

# PowerUserAccess is intentionally broad for this lab portfolio context.
# shortcut: replace with a custom policy scoped to required services, when moving to production.
resource "aws_iam_role_policy_attachment" "infra_power_user" {
  role       = aws_iam_role.infra.name
  policy_arn = "arn:aws:iam::aws:policy/PowerUserAccess"
}

resource "aws_iam_role_policy" "infra_self_protect" {
  name   = "self-protection-deny"
  role   = aws_iam_role.infra.id
  policy = data.aws_iam_policy_document.infra_self_protect_deny.json
}

# ─────────────────────────────────────────────────────────────────────────────
# Role 3: cloudops-ai-remediation
# Trust: Lambda and Step Functions services
# Permissions: observability read + Bedrock + controlled S3/SNS write
# Note: does NOT have deploy rights; controlled remediation goes through
#       Step Functions workflows that use separate scoped roles.
# ─────────────────────────────────────────────────────────────────────────────
data "aws_iam_policy_document" "remediation_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type = "Service"
      identifiers = [
        "lambda.amazonaws.com",
        "states.amazonaws.com",
      ]
    }
  }
}

data "aws_iam_policy_document" "remediation_inline" {
  #checkov:skip=CKV_AWS_111:Resource ARNs for EKS/CloudWatch/Bedrock are unknown at bootstrap time; scoped by action not resource
  #checkov:skip=CKV_AWS_356:Read-only actions on managed services cannot be further restricted by resource ARN at bootstrap time
  statement {
    sid    = "EKSRead"
    effect = "Allow"
    actions = [
      "eks:DescribeCluster",
      "eks:ListClusters",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "CloudWatchRead"
    effect = "Allow"
    actions = [
      "cloudwatch:GetMetricData",
      "cloudwatch:DescribeAlarms",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "LogsRead"
    effect = "Allow"
    actions = [
      "logs:GetLogEvents",
      "logs:FilterLogEvents",
      "logs:DescribeLogGroups",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "BedrockInvoke"
    effect = "Allow"
    actions = [
      "bedrock:InvokeModel",
      "bedrock:InvokeModelWithResponseStream",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "IncidentReportWrite"
    effect = "Allow"
    actions = [
      "s3:PutObject",
    ]
    resources = ["${aws_s3_bucket.tfstate.arn}/incident-reports/*"]
  }

  statement {
    sid    = "SNSPublish"
    effect = "Allow"
    actions = [
      "sns:Publish",
    ]
    resources = ["arn:aws:sns:${var.aws_region}:${var.aws_account_id}:*"]
  }
}

resource "aws_iam_role" "remediation" {
  name               = "${var.project}-remediation"
  assume_role_policy = data.aws_iam_policy_document.remediation_trust.json

  tags = {
    Project   = var.project
    ManagedBy = "terraform"
    Component = "iam"
  }
}

resource "aws_iam_role_policy" "remediation_inline" {
  name   = "remediation-inline"
  role   = aws_iam_role.remediation.id
  policy = data.aws_iam_policy_document.remediation_inline.json
}

# ─────────────────────────────────────────────────────────────────────────────
# Role 4: cloudops-ai-cleanup
# Trust: Lambda service
# Permissions: read infra state + trigger CodeBuild destroy; never direct deletes
# ─────────────────────────────────────────────────────────────────────────────
data "aws_iam_policy_document" "cleanup_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "cleanup_inline" {
  #checkov:skip=CKV_AWS_111:Resource ARNs for EKS/EC2 describe actions are unknown at bootstrap time; scoped by action not resource
  #checkov:skip=CKV_AWS_356:Read-only describe actions cannot be further restricted by resource ARN; cleanup triggers CodeBuild not direct deletes
  statement {
    sid    = "ReadInfra"
    effect = "Allow"
    actions = [
      "ec2:DescribeInstances",
      "ec2:DescribeTags",
      "eks:ListClusters",
      "eks:DescribeCluster",
      "tag:GetResources",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "TriggerDestroy"
    effect = "Allow"
    actions = [
      "codebuild:StartBuild",
    ]
    resources = ["arn:aws:codebuild:${var.aws_region}:${var.aws_account_id}:project/*"]
  }

  statement {
    sid    = "TFStateRead"
    effect = "Allow"
    actions = [
      "s3:GetObject",
    ]
    resources = ["${aws_s3_bucket.tfstate.arn}/*"]
  }

  statement {
    sid    = "MetricsWrite"
    effect = "Allow"
    actions = [
      "cloudwatch:PutMetricData",
    ]
    resources = ["*"]
  }

  # Cleanup triggers Terraform destroy via CodeBuild -- never direct deletes.
  statement {
    sid    = "DenyDirectDestructive"
    effect = "Deny"
    actions = [
      "ec2:TerminateInstances",
      "eks:DeleteCluster",
      "s3:DeleteBucket",
    ]
    resources = ["*"]
  }
}

resource "aws_iam_role" "cleanup" {
  name               = "${var.project}-cleanup"
  assume_role_policy = data.aws_iam_policy_document.cleanup_trust.json

  tags = {
    Project   = var.project
    ManagedBy = "terraform"
    Component = "iam"
  }
}

resource "aws_iam_role_policy" "cleanup_inline" {
  name   = "cleanup-inline"
  role   = aws_iam_role.cleanup.id
  policy = data.aws_iam_policy_document.cleanup_inline.json
}

# ─────────────────────────────────────────────────────────────────────────────
# Role 5: cloudops-ai-readonly
# Trust: account root (used for local read-only CLI access and AI tooling)
# Permissions: ReadOnlyAccess managed policy
# ─────────────────────────────────────────────────────────────────────────────
data "aws_iam_policy_document" "readonly_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${var.aws_account_id}:root"]
    }
  }
}

resource "aws_iam_role" "readonly" {
  name               = "${var.project}-readonly"
  assume_role_policy = data.aws_iam_policy_document.readonly_trust.json

  tags = {
    Project   = var.project
    ManagedBy = "terraform"
    Component = "iam"
  }
}

resource "aws_iam_role_policy_attachment" "readonly_policy" {
  role       = aws_iam_role.readonly.name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}
