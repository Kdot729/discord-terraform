resource "aws_codepipeline" "language_notification_bot_pipeline" {
    name = local.codepipeline_name
    role_arn = aws_iam_role.codepipeline_role.arn

    depends_on = [
        var.codestar_connection_object,
        aws_iam_role_policy.codepipeline_s3_policy,
        aws_iam_role_policy.cp_codestar_connections_policy,
        aws_iam_role_policy.codepipeline_codebuild_policy,
        var.ecr_repo_object,
        aws_cloudtrail.codepipeline_trail
    ]

    artifact_store {
        type = "S3"
        location = var.codepipeline_artifacts.bucket
    }

    stage {
        name = "Source"
        action {
            name = "Source"
            category = "Source"
            owner = "AWS"
            provider = "CodeStarSourceConnection"
            version = "1"
            output_artifacts = ["source_output"]

            configuration = {
                ConnectionArn = var.codestar_connection_object.arn
                FullRepositoryId = "${var.github_owner}/${var.github_repo}"
                BranchName = var.github_branch
                OutputArtifactFormat = "CODE_ZIP"
            }
        }
    }

    stage {
        name = "Build"
        action {
            name = "Build"
            category = "Build"
            owner = "AWS"
            provider = "CodeBuild"
            input_artifacts = ["source_output"]
            output_artifacts = ["build_output"]
            version = "1"
            configuration = {
                ProjectName = var.codebuild_name
            }
        }
    }

    stage {
        name = "Deploy"
        action {
            name = "DeployToECS"
            category = "Deploy"
            owner = "AWS"
            provider = "ECS"
            input_artifacts = ["build_output"]
            version = "1"
            configuration = {
                ClusterName = var.ecs_cluster_name
                ServiceName = var.ecs_service_name
                FileName = var.image_definitions_file
            }
            run_order = 1
        }
    }

    tags = {
        Name = local.codepipeline_name
        Environment = var.environment
    }
}