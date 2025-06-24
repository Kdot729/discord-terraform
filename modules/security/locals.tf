locals {
    codepipeline_name = "${var.image_repo_name}-pipeline"
    all_codepipeline_cloudtrail_logs_arn = "${aws_cloudwatch_log_group.codepipeline_cloudtrail_logs.arn}:*"
    secretsmanager_secrets_arn = aws_secretsmanager_secret.language_notification_bot_secrets.arn
    ecs_task_execution_role = aws_iam_role.ecs_task_execution_role
    ecs_task_execution_role_arn = local.ecs_task_execution_role.arn
    ecs_task_role_arn = aws_iam_role.ecs_task_role.arn
    codebuild_role = aws_iam_role.codebuild_role
    codebuild_role_id = local.codebuild_role.id
    codepipeline_trail_name = "codepipeline-api-trail"

    policy_version = "2012-10-17"
    aws_domain = "amazonaws.com"
    s3_put_object_action = "s3:PutObject"
    allow_effect = "Allow"
}