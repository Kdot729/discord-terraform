output "codestar_connection_arn" {
    description = "The ARN of the AWS CodeStar Connections resource used to connect to GitHub."
    value = var.codestar_connection_arn
}

output "secretsmanager_secrets_arn" {
    description = "ARN of the AWS Secrets Manager secret containing sensitive data such as API tokens or credentials."
    value = local.secretsmanager_secrets_arn
}

output "ecs_task_execution_role_arn" {
    description = "ARN of the IAM role that ECS tasks use to pull images and publish logs."
    value = local.ecs_task_execution_role.arn
}

output "ecs_task_role_arn" {
    description = "ARN of the IAM role that your ECS tasks will assume at runtime."
    value = local.ecs_task_role_arn
}
output "ecs_task_execution_role" {
    description = "Attributes of the ECS task execution IAM role"
    value = {
        arn  = aws_iam_role.ecs_task_execution_role.arn
        name = aws_iam_role.ecs_task_execution_role.name
    }
}

output "codebuild_role_arn" {
    description = "ARN of the IAM role that AWS CodeBuild uses to interact with other AWS services during builds."
    value = local.codebuild_role.arn
}

output "aws_domain" {
    description = "AWS service domain suffix"
    value = local.aws_domain
}

output "allow_effect" {
    description = "IAM policy effect"
    value = local.allow_effect
}

output "policy_version" {
    description = "Version identifier for the IAM policy language."
    value = local.policy_version
}

output "s3_put_object_action" {
    description = "Action string for granting S3 PutObject permissions."
    value = local.s3_put_object_action
}