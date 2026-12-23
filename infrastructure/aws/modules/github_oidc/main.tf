data "aws_caller_identity" "current" {}

data "aws_iam_policy_document" "github_oidc_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values   = [for branch in var.allowed_branches : "repo:${var.github_repository}:ref:refs/heads/${branch}"]
    }
  }
}

resource "aws_iam_openid_connect_provider" "github" {
  url             = "https://token.actions.githubusercontent.com"
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = ["6938fd4d98bab03faadb97b34396831e3780aea1"]
  tags = {
    Project     = "NexaBank"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "aws_iam_role" "github_actions" {
  name               = var.role_name
  assume_role_policy = data.aws_iam_policy_document.github_oidc_assume_role.json
}

data "aws_iam_policy_document" "terraform_deployment" {
  statement {
    sid = "TerraformInfrastructure"
    actions = [
      "ec2:*", "eks:*", "ecr:*", "logs:*", "cloudtrail:*",
      "kms:*", "route53:*", "elasticloadbalancing:*",
      "autoscaling:*", "s3:Get*", "s3:List*", "s3:PutObject",
      "s3:CreateBucket", "s3:DeleteBucket", "s3:DeleteObject",
      "secretsmanager:*",
      "ssm:*", "iam:Get*", "iam:List*", "iam:CreateRole",
      "iam:DeleteRole", "iam:UpdateRole", "iam:AttachRolePolicy",
      "iam:DetachRolePolicy", "iam:PutRolePolicy", "iam:DeleteRolePolicy",
      "iam:CreatePolicy", "iam:DeletePolicy", "iam:CreateOpenIDConnectProvider",
      "iam:DeleteOpenIDConnectProvider", "iam:UpdateOpenIDConnectProviderThumbprint",
      "iam:Tag*"
    ]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "terraform_deployment" {
  name   = "${var.role_name}-terraform"
  policy = data.aws_iam_policy_document.terraform_deployment.json
}

resource "aws_iam_role_policy_attachment" "terraform_deployment" {
  role       = aws_iam_role.github_actions.name
  policy_arn = aws_iam_policy.terraform_deployment.arn
}
