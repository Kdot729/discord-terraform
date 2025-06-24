variable "image_repo_name" {
    description = "Name of the ECR repository where the Docker image will be pushed."
    type = string
}

variable "environment" {
    description = "The deployment environment name"
    type = string
}

variable "aws_region" {
    description = "AWS region for ECR and CodeBuild"
    type = string
}

variable "aws_domain" {
    description = "AWS service domain suffix"
    type = string
}

variable "image_tag" {
    description = "Docker image tag"
    type = string
}

variable "max_deploy_percent" {
    type = number
    description = "The maximum percentage of the ECS service's desired count that can be running during a deployment. Controls how many tasks can run above the desired count during updates."
}

variable "min_deploy_percent" {
    type = number
    description = "The minimum percentage of the ECS service's desired count that must remain healthy during a deployment. Ensures a baseline number of tasks stay available during updates."
}

variable "public_subnet_1_id" {
    description = "ID of the first public subnet in which to deploy resources."
    type = string
}

variable "public_subnet_2_id" {
    description = "ID of the second public subnet in which to deploy resources to ensure high availability."
    type = string
}

variable "security_group_id" {
    description = "ID of the security group to associate with your ECS tasks or other resources."
    type = string
}

variable "allow_effect" {
    description = "IAM policy effect"
    type = string
}

variable "policy_version" {
    description = "Version identifier for the IAM policy language."
    type = string
}

variable "s3_put_object_action" {
    description = "Action string for granting S3 PutObject permissions."
    type = string
}

variable "aws_account_id" {
    description = "AWS account ID where resources will be created or referenced."
    type = string
}

variable "ecs_task_role_arn" {
    description = "ARN of the IAM role that your ECS tasks will assume at runtime."
    type = string
}

variable "ecs_task_execution_role" {
  description = "ECS task execution IAM role (arn + name)"
  type = object({
    arn  = string
    name = string
  })
}

variable "ecs_task_execution_role_arn" {
    description = "ARN of the IAM role that ECS tasks use to pull images and publish logs."
    type = string
}

variable "secretsmanager_secrets_arn" {
    description = "ARN of the AWS Secrets Manager secret containing sensitive data such as API tokens or credentials."
    type = string
}

variable "codebuild_role_arn" {
    description = "ARN of the IAM role that AWS CodeBuild uses to interact with other AWS services during builds."
    type = string
}