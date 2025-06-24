variable "aws_region" {
    description = "AWS region for ECR and CodeBuild"
    type = string
}

variable "image_repo_name" {
    description = "Name of the ECR repository where the Docker image will be pushed."
    type = string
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
    type = string
    sensitive = true
}

variable "github_owner" {
    description = "The owner of the GitHub repository."
    type = string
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
    type = string
    description = "The ARN of the AWS CodeStar Connections resource used to connect to GitHub."
}
variable "max_deploy_percent" {
    type = number
    description = "The maximum percentage of the ECS service's desired count that can be running during a deployment. Controls how many tasks can run above the desired count during updates."
}

variable "min_deploy_percent" {
    type  = number
    description = "The minimum percentage of the ECS service's desired count that must remain healthy during a deployment. Ensures a baseline number of tasks stay available during updates."
}

variable "image_definitions_file" {
    type = string
    description = "The relative path to the JSON file that defines the Docker image(s) for the ECS task definition."
}