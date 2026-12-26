locals {
  # Same subject format as lumen-infra: org@org-id / repo@repo-id
  validate_file_repo = "lumos-inc@356210201/lumen-validate-file@1511714648"
  validate_file_ecr  = "lumen/validate-file"

  validate_file_ci = {
    stable = "repo:${local.validate_file_repo}:ref:refs/heads/main"
    pr     = "repo:${local.validate_file_repo}:pull_request"
  }
}


data "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"
}


data "aws_iam_policy_document" "validate_file_ci_trust" {
  for_each = local.validate_file_ci
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [data.aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = [each.value]
    }
  }
}

resource "aws_iam_role" "validate_file_ci" {
  for_each = local.validate_file_ci

  name               = "lumen-validate-file-ci-${each.key}"
  assume_role_policy = data.aws_iam_policy_document.validate_file_ci_trust[each.key].json

  tags = {
    project = "lumen"
    stage   = each.key
  }
}

data "aws_iam_policy_document" "validate_file_ci" {
  for_each = local.validate_file_ci
  statement {
    sid       = "EcrLogin"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }


  statement {
    sid = "PushPullOwnStageOnly"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:InitiateLayerUpload",
      "ecr:UploadLayerPart",
      "ecr:CompleteLayerUpload",
      "ecr:PutImage",
      "ecr:BatchGetImage",
      "ecr:GetDownloadUrlForLayer",
    ]
    resources = [aws_ecr_repository.this["${local.validate_file_ecr}/${each.key}"].arn]
  }

  statement {
    sid       = "EcrPublicLogin"
    actions   = ["ecr-public:GetAuthorizationToken", "sts:GetServiceBearerToken"]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "validate_file_ci" {
  for_each = local.validate_file_ci

  name   = "ecr-push"
  role   = aws_iam_role.validate_file_ci[each.key].id
  policy = data.aws_iam_policy_document.validate_file_ci[each.key].json
}