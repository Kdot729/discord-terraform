locals {
    ecs_task_name = "${var.image_repo_name}-task"
    fargate_launch_type = "FARGATE"
    ecs_cluster_name = "${var.image_repo_name}-cluster"
    ecs_service_name = "${var.image_repo_name}-service"
    ecs_log_group = "ecs"
    ecr_image_uri = "${var.aws_account_id}.dkr.ecr.${var.aws_region}.${var.aws_domain}/${local.ecr_repo_name}:${var.image_tag}"
    ecs_cluster = aws_ecs_cluster.language_notification_bot_cluster
    ecs_cluster_arn = local.ecs_cluster.arn
}

resource "aws_ecs_cluster" "language_notification_bot_cluster" {
    name = local.ecs_cluster_name

    setting {
        name = "containerInsights"
        value = "enabled"
    }

    tags = {
        Name = local.ecs_cluster_name
    }
}

resource "aws_cloudwatch_log_group" "language_notification_bot_logs" {
    name = "/${local.ecs_log_group}/${var.image_repo_name}"
    retention_in_days = 1

    tags = {
        Name = "${var.image_repo_name}-bot-logs"
    }
}

resource "aws_ecs_task_definition" "language_notification_bot_task" {
    family = local.ecs_task_name
    network_mode = "awsvpc"
    requires_compatibilities = [local.fargate_launch_type]
    cpu = "1024"
    memory = "2048"
    execution_role_arn = var.ecs_task_execution_role_arn
    task_role_arn = var.ecs_task_role_arn

    container_definitions = jsonencode([
        {
            name = var.image_repo_name
            image = local.ecr_image_uri
            essential = true
                secrets = [
                    {
                        name = "DISCORD_TOKEN"
                        valueFrom = local.discord_token_secret
                    }
                ]
            environment = [
                { name = "NODE_ENV", value = var.environment }
            ]
            logConfiguration = {
                logDriver = "awslogs"
                options = {
                    "awslogs-group" = aws_cloudwatch_log_group.language_notification_bot_logs.name
                    "awslogs-region" = var.aws_region
                    "awslogs-stream-prefix" = local.ecs_log_group
                }
            }
        }
    ])

    tags = { Name = local.ecs_task_name }
}

resource "aws_ecs_service" "language_notification_bot_service" {
    name = local.ecs_service_name
    cluster = local.ecs_cluster.id
    task_definition = aws_ecs_task_definition.language_notification_bot_task.arn
    desired_count = 1
    launch_type = local.fargate_launch_type

    network_configuration {
        subnets = [
            var.public_subnet_1_id,
            var.public_subnet_2_id
        ]
        security_groups = [var.security_group_id]
        assign_public_ip = true
    }

    deployment_maximum_percent = var.max_deploy_percent
    deployment_minimum_healthy_percent = var.min_deploy_percent
    force_new_deployment = true

    depends_on = [
        local.ecs_cluster,
        var.ecs_task_execution_role,
        var.ecs_task_role_arn,
        local.ecr_repo
    ]

    tags = { Name = local.ecs_service_name }
}