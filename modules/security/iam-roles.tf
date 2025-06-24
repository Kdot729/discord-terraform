locals {
    codepipeline_artifact_bucket_arn = var.codepipeline_artifacts.arn
    all_codepipeline_artifact_buckets = "${local.codepipeline_artifact_bucket_arn}/*"
    ecs_logs = [
            for suffix in ["", ":*"] :
            "arn:aws:logs:${var.aws_region}:${var.aws_account_id}:log-group:/${var.ecs_log_group}/${var.image_repo_name}${suffix}"
        ]
    assume_role = "sts:AssumeRole"
    get_secretsmanager_value = "secretsmanager:GetSecretValue"
    s3_put_object_actions = [local.s3_put_object_action, "${local.s3_put_object_action}Acl"]
    create_log_actions = [
            "logs:CreateLogGroup",
            "logs:CreateLogStream",
        ]
    create_and_put_log_actions = concat(
        local.create_log_actions,
        [
            "logs:PutLogEvents"
        ]
    )
    describe_log_actions = [
        "logs:DescribeLogGroups",
        "logs:DescribeLogStreams"
    ]
    ecs_read_actions = [
        "ecs:ListServices",
        "ecs:DescribeServices"
    ]
    s3_get_object_action = "s3:GetObject"
    s3_list_bucket_action = "s3:ListBucket"
    ecs_task_execution_role_id = local.ecs_task_execution_role.id
    ecr_layer_download_actions = [
        "ecr:GetDownloadUrlForLayer",
        "ecr:BatchCheckLayerAvailability",
    ]
    ecr_image_fetch_actions = concat(
        local.ecr_layer_download_actions,
        [
            "ecr:BatchGetImage",
        ]
    )
    ecr_image_list_actions = concat(
        local.ecr_image_fetch_actions,
        [
            "ecr:ListImages",
        ]
    )
    ecr_describe_repo_and_image_actions = concat(
        local.ecr_image_list_actions,
        [
            "ecr:DescribeRepositories",
            "ecr:DescribeImages",
        ]
    )
}

resource "aws_iam_role_policy" "ecs_task_secrets_policy" {
    name = "ECSTaskSecretsPolicy"
    role = aws_iam_role.ecs_task_role.id

    policy = jsonencode({
        Version = local.policy_version
        Statement = [
            {
                Sid = "ECSTaskSecretsGetSecretValue"
                Effect = local.allow_effect
                Action = local.get_secretsmanager_value
                Resource = local.secretsmanager_secrets_arn
            }
        ]
    })
}

resource "aws_iam_role_policy" "ecs_execution_secrets_policy" {
    name = "ECSExecutionSecretsPolicy"
    role = local.ecs_task_execution_role_id

    policy = jsonencode({
        Version = local.policy_version
        Statement = [
            {
                Sid = "ECSExecutionSecretsGetSecretValue"
                Effect = local.allow_effect
                Action = local.get_secretsmanager_value
                Resource = local.secretsmanager_secrets_arn
            }
        ]
    })
}

resource "aws_iam_role" "codepipeline_role" {
    name = "CodePipelineRole"
    assume_role_policy = jsonencode({
        Version = local.policy_version,
        Statement = [
            {
                Effect = local.allow_effect,
                Principal = {Service = "codepipeline.${local.aws_domain}"},
                Action = local.assume_role
            }
        ]
    })
}

resource "aws_iam_role_policy" "codepipeline_policy" {
    name = "CodePipelinePolicy"
    role = aws_iam_role.codepipeline_role.id

    policy = jsonencode({
        Version = local.policy_version
        Statement = [
            {
                Sid = "CodePipelineStartAndReadPipeline"
                Effect = local.allow_effect
                Action = [
                "codepipeline:StartPipelineExecution",
                "codepipeline:GetPipeline",
                "codepipeline:GetPipelineState",
                "codepipeline:GetPipelineExecution",
                "codepipeline:ListPipelineExecutions"
                ]
                Resource = aws_codepipeline.language_notification_bot_pipeline.arn
            },
            {
                Sid = "ReadCloudWatchLogs"
                Effect = local.allow_effect
                Action = concat(
                    [
                        "logs:GetLogEvents",
                        "logs:FilterLogEvents"
                    ],
                    local.describe_log_actions
                )
                Resource = [
                    for resource in ["codepipeline/${local.codepipeline_name}","codebuild/${var.codebuild_name}"] :
                    "arn:aws:logs:${var.aws_region}:${var.aws_account_id}:log-group:/aws/${resource}:*"
                ]
            }
        ]
    })
}

resource "aws_iam_role_policy" "cp_codestar_connections_policy" {
  name = "CPCodeStarConnectionsPolicy"
  role = aws_iam_role.codepipeline_role.id

  policy = jsonencode({
    Version = local.policy_version
    Statement = [
        {
            Sid = "CodeStarAccessConnection"
            Effect = local.allow_effect
            Action = [
                "codestar-connections:UseConnection",
                "codestar-connections:GetConnection",
                "codestar-connections:ListConnections"
            ]
            Resource = "*"
        }
    ]
  })
}

resource "aws_iam_role_policy" "codebuild_logs_policy" {
  name = "CodeBuildLogsPolicy"
  role = local.codebuild_role_id

  policy = jsonencode({
    Version = local.policy_version
    Statement = [
      {
        Sid = "CodeBuildCloudWatchLogs"
        Effect = local.allow_effect
        Action = local.create_and_put_log_actions
        Resource = [
            for suffix in ["", ":*"] :
            "arn:aws:logs:${var.aws_region}:${var.aws_account_id}:log-group:/aws/codebuild/${var.image_repo_name}*${suffix}"
        ]
      }
    ]
  })
}

resource "aws_iam_role_policy" "codebuild_ecr_auth_policy" {
    name = "CodeBuildECRAuthPolicy"
    role = local.codebuild_role_id

    policy = jsonencode({
        Version = local.policy_version
        Statement = [
            {
                Sid = "ECRGetAuthToken"
                Effect = local.allow_effect
                Action = [
                    "ecr:GetAuthorizationToken"
                ]
                Resource = "*"
            },
            {
                Effect = local.allow_effect
                Action = concat(
                local.ecr_image_fetch_actions,
                    [
                        "ecr:InitiateLayerUpload",
                        "ecr:UploadLayerPart",
                        "ecr:CompleteLayerUpload",
                        "ecr:PutImage"
                    ]
                )
                Resource = var.ecr_repo_arn
            }
        ]
    })
}

resource "aws_iam_role" "ecs_task_role" {
  name = "ECSTaskRole"

  assume_role_policy = jsonencode({
    Version = local.policy_version
    Statement = [
        {
            Effect = local.allow_effect
            Principal = { Service = "ecs-tasks.${local.aws_domain}" }
            Action = local.assume_role
        }
    ]
  })
}

resource "aws_iam_role" "ecs_task_execution_role" {
    name = "ECSTaskExecutionRole"

    assume_role_policy = jsonencode({
        Version = local.policy_version
        Statement = [
            {
                Effect = local.allow_effect
                Action = local.assume_role
                Principal = { Service = "ecs-tasks.${local.aws_domain}" }
            }
        ]
    })
}

resource "aws_iam_role_policy" "ecs_execution_logging_policy" {
    name = "ECSExecutionLoggingPolicy"
    role = local.ecs_task_execution_role_id

    policy = jsonencode({
        Version = local.policy_version
        Statement = [
            {
                Sid = "ECSCloudWatchLogs"
                Effect = local.allow_effect
                Action = concat(
                    local.describe_log_actions,
                    local.create_and_put_log_actions
                )
                Resource = [
                    for suffix in ["", ":*"] :
                    "arn:aws:logs:${var.aws_region}:${var.aws_account_id}:log-group:/aws/${var.ecs_log_group}/${var.image_repo_name}${suffix}"
                ]
            }
        ]
    })
}

resource "aws_iam_role_policy" "codepipeline_ecr_read_policy" {
    name = "CodePipelineECRReadPolicy"
    role = aws_iam_role.codepipeline_role.id

    policy = jsonencode({
        Version = local.policy_version
        Statement = [
            {
                Sid = "ECRGetAuth"
                Effect = local.allow_effect
                Action = ["ecr:GetAuthorizationToken"]
                Resource = "*"
            },
            {
                Sid = "ECRRepoRead"
                Effect = local.allow_effect
                Action = local.ecr_describe_repo_and_image_actions
                Resource = var.ecr_repo_arn
            }
        ]
    })
}

resource "aws_iam_role_policy" "codepipeline_ecs_deploy_policy" {
  name = "CodePipelineECSDeployPolicy"
  role = aws_iam_role.codepipeline_role.id

  policy = jsonencode({
    Version = local.policy_version
    Statement = [
        {
            Sid = "ClusterDescribeAll"
            Effect = local.allow_effect
            Action = [
                "ecs:ListClusters",
                "ecs:DescribeClusters"
            ]
            Resource = "*"
        },
        {
            Sid = "ServiceOperate"
            Effect = local.allow_effect
            Action = concat(
                local.ecs_read_actions,
                [
                    "ecs:UpdateService"
                ]
            )
            Resource = [
                var.ecs_cluster_arn,
                "arn:aws:ecs:${var.aws_region}:${var.aws_account_id}:service/${var.ecs_cluster_name}/${var.ecs_service_name}"
            ]
        },
        {
            Sid = "TaskDefManage"
            Effect = local.allow_effect
            Action = [
                "ecs:RegisterTaskDefinition",
                "ecs:DeregisterTaskDefinition",
                "ecs:ListTaskDefinitions",
                "ecs:DescribeTaskDefinition"
            ]
            Resource = "*"
        },
        {
            Sid = "TagTaskDef"
            Effect = local.allow_effect
            Action = [
                "ecs:TagResource"
            ]
            Resource = "*"
        },
        {
            Sid = "TaskInspect"
            Effect = local.allow_effect
            Action = local.ecs_read_actions
            Resource = "*"
        },
        {
            Sid = "AllowPassRole"
            Effect = local.allow_effect
            Action = "iam:PassRole"
            Resource = [
                local.ecs_task_execution_role_arn,
                local.ecs_task_role_arn
            ]
            Condition = {
                StringEquals = {
                "iam:PassedToService" = "ecs-tasks.${local.aws_domain}"
                }
            }
        },
        {
            Sid = "CloudWatchLogs"
            Effect = local.allow_effect
            Action = concat(
                [
                    "logs:FilterLogEvents",
                    "logs:GetLogEvents"
                ],
                local.create_and_put_log_actions,
                local.describe_log_actions
                )
            Resource = concat(
                local.ecs_logs,
                [
                    for resource in ["codebuild", "codepipeline"] :
                    "arn:aws:logs:${var.aws_region}:${var.aws_account_id}:log-group:/aws/${resource}/*"
                ]
            )
        }
    ]
  })
}

resource "aws_iam_role_policy" "codepipeline_ecr_policy" {
    name = "CodePipelineECRPolicy"
    role = aws_iam_role.codepipeline_role.id

    policy = jsonencode({
        Version = local.policy_version
        Statement = [
            {
                Sid = "ECRAuth"
                Effect = local.allow_effect
                Action = [
                    "ecr:GetAuthorizationToken"
                ]
                Resource = "*"
            },
            {
                Sid = "ECRRepoAccess"
                Effect = local.allow_effect
                Action = concat(
                local.ecr_describe_repo_and_image_actions,
                    [
                        "ecr:DescribeImageScanFindings"
                    ]
                )
                Resource = var.ecr_repo_arn
            }
        ]
    })
}

resource "aws_iam_role_policy" "ecs_task_execution_policy" {
    name = "ECSTaskExecutionPolicy"
    role = local.ecs_task_execution_role_id

    policy = jsonencode({
        Version = local.policy_version
        Statement = [
        {
            Sid = "ECRAuth"
            Effect = local.allow_effect
            Action = ["ecr:GetAuthorizationToken"]
            Resource = "*"
        },
        {
            Sid = "ECRPull"
            Effect = local.allow_effect
            Action = local.ecr_image_fetch_actions
            Resource = var.ecr_repo_arn
        },
        {
            Sid = "CloudWatchLogs"
            Effect = local.allow_effect
            Action = concat(
                local.describe_log_actions,
                local.create_and_put_log_actions
            )
            Resource = local.ecs_logs
        }
        ]
    })
}

resource "aws_iam_role" "codebuild_role" {
    name = "CodebuildRole"

    assume_role_policy = jsonencode({
        Version = local.policy_version
        Statement = [
            {
                Effect = local.allow_effect
                Action = local.assume_role
                Principal = {Service = "codebuild.${local.aws_domain}"}
            }
        ]
    })
}

resource "aws_iam_role_policy" "codebuild_s3_read_policy" {
    name = "CodeBuildS3ReadPolicy"
    role = local.codebuild_role_id

    policy = jsonencode({
        Version = local.policy_version
        Statement = [
            {
                Sid = "CodeBuildS3Read"
                Effect = local.allow_effect
                Action = [local.s3_get_object_action, local.s3_list_bucket_action]
                Resource = [
                    local.codepipeline_artifact_bucket_arn,
                    local.all_codepipeline_artifact_buckets
                ]
            }
        ]
    })
}

resource "aws_iam_role_policy" "codebuild_s3_write_policy" {
    name = "CodeBuildS3WritePolicy"
    role = local.codebuild_role_id

    policy = jsonencode({
        Version = local.policy_version
        Statement = [
            {
                Sid = "CodeBuildS3PutObjects"
                Effect = local.allow_effect
                Action = local.s3_put_object_actions
                Resource = local.all_codepipeline_artifact_buckets
            }
        ]
    })
}

resource "aws_iam_role_policy" "codebuild_policy" {
    name = "CodebuildPolicy"
    role = local.codebuild_role_id

    policy = jsonencode({
        Version = local.policy_version
        Statement = [
            {
                Sid = "CodeBuildGetSecretValue"
                Effect = local.allow_effect
                Action = local.get_secretsmanager_value
                Resource = local.secretsmanager_secrets_arn
            }
        ]
    })
}

resource "aws_iam_role_policy" "codepipeline_codebuild_policy" {
    name = "CodepipelineCodebuildPolicy"
    role = aws_iam_role.codepipeline_role.id

    policy = jsonencode({
        Version = local.policy_version
        Statement = [
            {
                Sid = "CodeBuildAccessBuilds"
                Effect = local.allow_effect
                Action = [
                    "codebuild:StartBuild",
                    "codebuild:BatchGetBuilds"
                ]
                Resource = "arn:aws:codebuild:${var.aws_region}:${var.aws_account_id}:project/${var.codebuild_name}"
            }
        ]
    })
}

resource "aws_iam_role_policy" "codepipeline_s3_policy" {
    name = "CodepipelineS3Policy"
    role = aws_iam_role.codepipeline_role.id

    policy = jsonencode({
        Version = local.policy_version
        Statement = [
            {
                Effect = local.allow_effect
                Action = local.s3_list_bucket_action
                Resource = local.codepipeline_artifact_bucket_arn
            },
            {
                Effect = local.allow_effect
                Action = concat(
                    local.s3_put_object_actions,
                    [
                        local.s3_get_object_action,
                        "s3:GetObjectVersion"
                    ]
                )
                Resource = local.all_codepipeline_artifact_buckets
            }
        ]
    })
}

resource "aws_iam_role" "cloudtrail_cloudwatch_role" {
    name = "CloudTrailCloudWatchRole"

    assume_role_policy = jsonencode({
        Version = local.policy_version
        Statement = [
            {
                Effect = local.allow_effect
                Principal = {
                    Service = "cloudtrail.${local.aws_domain}"
                }
                Action = local.assume_role
            }
        ]
    })
}

resource "aws_iam_role_policy" "cloudtrail_cloudwatch_logs_policy" {
    name = "CloudTrailCloudWatchLogsPolicy"
    role = aws_iam_role.cloudtrail_cloudwatch_role.id

    policy = jsonencode({
        Version = local.policy_version
        Statement = [
            {
                Effect = local.allow_effect
                Action = concat(
                    [
                        "logs:CreateLogStream",
                        "logs:PutLogEvents",
                    ],
                    local.describe_log_actions
                )
                Resource = local.all_codepipeline_cloudtrail_logs_arn
            }
        ]
    })
}