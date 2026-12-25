locals {
  github_repo = "lumos-inc@356210201/lumen-infra@1511353784"

  ci_subjects = {
    plan  = "repo:${local.github_repo}:pull_request"
    apply = "repo:${local.github_repo}:ref:refs/heads/main"
  }
}

resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

data "aws_iam_policy_document" "ci_trust" {
  for_each = local.ci_subjects

  statement {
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
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = [each.value]
    }
  }
}

resource "aws_iam_role" "ci" {
  for_each = local.ci_subjects

  name               = "lumen-infra-ci-${each.key}"
  assume_role_policy = data.aws_iam_policy_document.ci_trust[each.key].json
}

# Plan: read-only AWS access + write state lock objects
resource "aws_iam_role_policy_attachment" "plan_readonly" {
  role       = aws_iam_role.ci["plan"].name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

data "aws_iam_policy_document" "plan_lock" {
  statement {
    sid       = "AllowStateLockObjects"
    actions   = ["s3:PutObject", "s3:DeleteObject"]
    resources = ["${aws_s3_bucket.tfstate.arn}/*.tflock"]
  }
}

resource "aws_iam_role_policy" "plan_lock" {
  name   = "tfstate-lock"
  role   = aws_iam_role.ci["plan"].id
  policy = data.aws_iam_policy_document.plan_lock.json
}

# Apply: full admin — this repo manages IAM and the state bucket
resource "aws_iam_role_policy_attachment" "apply_admin" {
  role       = aws_iam_role.ci["apply"].name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}
