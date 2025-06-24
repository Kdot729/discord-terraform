locals {
    ecr_repo_name = local.ecr_repo.name
}

resource "aws_ecr_repository" "language_notification_bot_ecr_repo" {
    name = var.image_repo_name
    image_tag_mutability = "MUTABLE"
    force_delete = true
    image_scanning_configuration {scan_on_push = true}
    tags = {
        Name = var.image_repo_name
        Environment = var.environment
    }
}