locals {
  ecr_repositories = toset([
    "lumen/ingestion",
    "lumen/validate-file",
  ])

  stage = {
    stable = {
      mutability = "IMMUTABLE"
      lifecycle = jsonencode({
        rules = [
          {
            rulePriority = 1
            description  = "Keep the last 10 images"
            selection = {
              tagStatus   = "any"
              countType   = "imageCountMoreThan"
              countNumber = 10
            }
            action = { type = "expire" }
          }
        ]
      })
    }

    pr = {
      mutability = "MUTABLE"
      lifecycle = jsonencode({
        rules = [
          {
            rulePriority = 1
            description  = "Expire PR images after 14 days"
            selection = {
              tagStatus   = "any"
              countType   = "sinceImagePushed"
              countUnit   = "days"
              countNumber = 14
            }
            action = { type = "expire" }
          }
        ]
      })
    }
  }

  # one entry per service x stage, keyed by the repository name
  ecr_repos = {
    for pair in setproduct(local.ecr_repositories, keys(local.stage)) :
    "${pair[0]}/${pair[1]}" => { service = pair[0], stage = pair[1] }
  }
}

resource "aws_ecr_repository" "this" {
  for_each = local.ecr_repos

  name                 = each.key
  image_tag_mutability = local.stage[each.value.stage].mutability

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

  tags = {
    project = "lumen"
    service = each.value.service
    stage   = each.value.stage
  }
}

resource "aws_ecr_lifecycle_policy" "this" {
  for_each = local.ecr_repos

  repository = aws_ecr_repository.this[each.key].name
  policy     = local.stage[each.value.stage].lifecycle
}