locals {
    secretsmanager_type = "SECRETS_MANAGER"
    codebuild_name = "${var.image_repo_name}-codebuild"
}

resource "aws_codebuild_project" "language_notification_bot_codebuild" {
    name = local.codebuild_name
    description = "Build notification bot Docker image"
    service_role = var.codebuild_role_arn

    artifacts {type = "CODEPIPELINE"}
    cache {
        type = "LOCAL"
        modes = ["LOCAL_SOURCE_CACHE"]
    }

    environment {
        compute_type = "BUILD_GENERAL1_SMALL"
        image = "aws/codebuild/standard:7.0"
        type = "LINUX_CONTAINER"
        image_pull_credentials_type = "CODEBUILD"
        privileged_mode = true

        environment_variable {
            name = "DISCORD_TOKEN"
            type = local.secretsmanager_type
            value = local.discord_token_secret
        }
        environment_variable {
            name = "GITHUB_TOKEN"
            type = local.secretsmanager_type
            value = "${var.secretsmanager_secrets_arn}:github_token::"
        }
        environment_variable {
            name = "AWS_DEFAULT_REGION"
            type = local.secretsmanager_type
            value = "${var.secretsmanager_secrets_arn}:aws_default_region::"
        }
        environment_variable {
            name = "AWS_ACCOUNT_ID"
            type = local.secretsmanager_type
            value = "${var.secretsmanager_secrets_arn}:aws_account_id::"
        }
        environment_variable {
            name = "IMAGE_REPO_NAME"
            type = local.secretsmanager_type
            value = "${var.secretsmanager_secrets_arn}:image_repo_name::"
        }
        environment_variable {
            name = "IMAGE_TAG"
            type = local.secretsmanager_type
            value = "${var.secretsmanager_secrets_arn}:image_tag::"
        }
    }

    source {
        type = "CODEPIPELINE"
        buildspec = "buildspec.yml"
    }

    tags = {
        Name = local.codebuild_name
        Environment = var.environment
    }

    depends_on = [
        local.ecr_repo
    ]
}