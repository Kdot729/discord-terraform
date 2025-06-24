module "data" {
    source = "../../modules/data"

    codestar_connection_arn = var.codestar_connection_arn
}

module "compute" {
    source = "../../modules/compute"

    image_repo_name = var.image_repo_name
    secretsmanager_secrets_arn = module.security.secretsmanager_secrets_arn

    environment = var.environment
    aws_region = var.aws_region
    codebuild_role_arn = module.security.codebuild_role_arn

    image_tag = var.image_tag
    max_deploy_percent = var.max_deploy_percent
    min_deploy_percent = var.min_deploy_percent
    public_subnet_1_id = module.network.public_subnet_1_id
    public_subnet_2_id = module.network.public_subnet_2_id
    security_group_id = module.network.security_group_id

    aws_domain = module.security.aws_domain
    allow_effect = module.security.allow_effect
    policy_version = module.security.policy_version

    s3_put_object_action = module.security.s3_put_object_action
    aws_account_id = module.data.aws_account_id
    ecs_task_role_arn = module.security.ecs_task_role_arn
    ecs_task_execution_role = module.security.ecs_task_execution_role
    ecs_task_execution_role_arn = module.security.ecs_task_execution_role_arn
}

module "network" {
    source = "../../modules/network"

    image_repo_name = var.image_repo_name
    available_availability_zones_names = module.data.availability_zones_available_names
}

module "security" {
    source = "../../modules/security"

    cloudtrail_bucket_id = module.compute.cloudtrail_bucket_id
    ecs_cluster_name = module.compute.ecs_cluster_name
    ecs_service_name = module.compute.ecs_service_name
    discord_token = var.discord_token
    github_token = var.github_token
    image_tag = var.image_tag
    aws_region = var.aws_region
    image_repo_name = var.image_repo_name
    ecr_repo_object = module.compute.ecr_repo_object
    github_repo = var.github_repo
    github_owner = var.github_owner
    github_branch = var.github_branch
    environment = var.environment

    codestar_connection_arn = module.data.codestar_connection_obj.arn
    codebuild_name = module.compute.codebuild_name
    image_definitions_file = var.image_definitions_file
    ecs_log_group = module.compute.ecs_log_group

    ecr_repo_arn = module.compute.ecr_repo_arn
    ecs_cluster_arn = module.compute.ecs_cluster_arn

    codepipeline_artifacts = module.compute.codepipeline_artifacts_s3_bucket
    cloudtrail_s3_bucket_policy = module.compute.cloudtrail_s3_bucket_policy

    codestar_connection_object = module.data.codestar_connection_obj
    aws_account_id = module.data.aws_account_id
}