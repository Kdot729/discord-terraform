locals {
    secretsmanager_name = "${var.image_repo_name}-secrets"
}
resource "aws_secretsmanager_secret" "language_notification_bot_secrets" {
    name = local.secretsmanager_name
    recovery_window_in_days = 0
    tags = {
        Name = local.secretsmanager_name
        Environment = var.environment
    }
}

resource "aws_secretsmanager_secret_version" "language_notification_bot_values" {
    secret_id = aws_secretsmanager_secret.language_notification_bot_secrets.id
    secret_string = jsonencode(
        {
            discord_token = var.discord_token
            github_token = var.github_token
            github_owner = var.github_owner
            aws_default_region = var.aws_region
            aws_account_id = var.aws_account_id
            image_repo_name = var.image_repo_name
            image_tag = var.image_tag
            image_definitions_file = var.image_definitions_file
        }
    )
}