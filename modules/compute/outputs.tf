output "codebuild_name" {
    description = "Name of the AWS CodeBuild project used to build and package your application."
    value = local.codebuild_name
}

output "ecs_service_name" {
    description = "Name of the Amazon ECS service that runs your containerized application."
    value = local.ecs_service_name
}

output "ecr_repo_object" {
    description = "All the key attributes of the language_notification_bot ECR repo."
    value = {
        url = aws_ecr_repository.language_notification_bot_ecr_repo.repository_url
        arn = aws_ecr_repository.language_notification_bot_ecr_repo.arn
        registry_id = aws_ecr_repository.language_notification_bot_ecr_repo.registry_id
        repository_name = aws_ecr_repository.language_notification_bot_ecr_repo.name
    }
}

output "ecr_repo_arn" {
    description = "ARN of the Amazon ECR repository where your Docker images are stored."
    value = local.ecr_repo.arn
}

output "ecs_cluster_arn" {
    description = "ARN of the Amazon ECS cluster that hosts your ECS service."
    value = local.ecs_cluster_arn
}

output "ecs_cluster_name" {
    description = "Name of the Amazon ECS cluster used to run your tasks and services."
    value = local.ecs_cluster_name
}

output "ecs_log_group" {
    description = "Name of the CloudWatch Logs log group where ECS task logs are sent."
    value = local.ecs_log_group
}

output "ecr_image_uri" {
    description = "Full URI of the Docker image in ECR, including the registry, repository name, and tag."
    value = local.ecr_image_uri
}

output "cloudtrail_bucket_id" {
    description = "ID of the S3 bucket where AWS CloudTrail delivers log files."
    value = local.cloudtrail_bucket_id
}

output "codepipeline_artifacts_s3_bucket" {
    description = "S3 bucket info for CodePipeline artifacts."
    value = {
        arn    = aws_s3_bucket.codepipeline_artifacts.arn
        bucket = aws_s3_bucket.codepipeline_artifacts.bucket
    }
}

output "cloudtrail_s3_bucket_policy" {
    description = "The CloudTrail S3 bucket policy details."
    value = {
        bucket = aws_s3_bucket_policy.cloudtrail_bucket_policy.bucket
        policy = aws_s3_bucket_policy.cloudtrail_bucket_policy.policy
    }
}