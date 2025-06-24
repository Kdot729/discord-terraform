variable "image_repo_name" {
    description = "Name of the ECR repository where the Docker image will be pushed."
    type = string
}

variable "ecr_repo_object" {
    description = "All the key attributes of the language_notification_bot ECR repo."
    type = object({
        url = string
        arn = string
        registry_id = string
        repository_name = string
    })
}

variable "github_repo" {
    description = "The name of the GitHub repository containing the application source code."
    type = string
}

variable "github_branch" {
    description = "The branch of the GitHub repository to use for the deployment pipeline."
    type = string
    default = "main"
}

variable "environment" {
    description = "The deployment environment name"
    type = string
}

variable "codestar_connection_arn" {
    description = "The ARN of the AWS CodeStar Connections resource used to connect to GitHub."
    type = string
}

variable "codebuild_name" {
    description = "Name of the AWS CodeBuild project used to build and package your application."
    type = string
}


variable "aws_region" {
    description = "AWS region for ECR and CodeBuild"
    type = string
}

variable "aws_account_id" {
    description = "AWS account ID where resources will be created or referenced."
    type = string
}


variable "ecr_repo_arn" {
    description = "ARN of the Amazon ECR repository where your Docker images are stored."
    type = string
}

variable "ecs_cluster_arn" {
    description = "ARN of the Amazon ECS cluster that hosts your ECS service."
    type = string
}

variable "ecs_cluster_name" {
    description = "Name of the Amazon ECS cluster used to run your tasks and services."
    type = string
}

variable "ecs_log_group" {
    description = "Name of the CloudWatch Logs log group where ECS task logs are sent."
    type = string
}


variable "ecs_service_name" {
    description = "Name of the Amazon ECS service that runs your containerized application."
    type = string
}

variable "image_definitions_file" {
    type = string
    description = "The relative path to the JSON file that defines the Docker image(s) for the ECS task definition."
}

variable "codepipeline_artifacts" {
    description = "S3 bucket info for CodePipeline artifacts"
    type = object({
    arn    = string
    bucket = string
  })
}

variable "cloudtrail_s3_bucket_policy" {
    description = "The CloudTrail S3 bucket policy details."
    type = object({
        bucket = string
        policy = string
    })
}

variable "image_tag" {
    description = "Docker image tag"
    type = string
}

variable "github_token" {
    description = "GitHub personal access token to pull private submodules"
    type = string
    sensitive = true
}

variable "discord_token" {
    description = "Discord bot token (injected at runtime into Cloud Run)"
    type        = string
    sensitive   = true
}

variable "github_owner" {
    description = "The owner of the GitHub repository."
    type = string
}

variable "codestar_connection_object" {
  description = "GitHub CodeStarConnections connection"
  type = object({
    owner = string
    id = string
    arn = string
    connection_status = string
  })
}

variable "cloudtrail_bucket_id" {
    description = "ID of the S3 bucket where AWS CloudTrail delivers log files."
    type = string
}