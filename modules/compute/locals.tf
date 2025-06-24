locals {
    cloudtrail_bucket_id = aws_s3_bucket.cloudtrail_bucket.id
    discord_token_secret = "${var.secretsmanager_secrets_arn}:discord_token::"
    ecr_repo = aws_ecr_repository.language_notification_bot_ecr_repo
}