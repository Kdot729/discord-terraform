output "codestar_connection_obj" {
  description = "GitHub CodeStarConnections connection as a typed object"
  value = {
    owner = data.aws_codestarconnections_connection.github.id
    id = data.aws_codestarconnections_connection.github.id
    arn = data.aws_codestarconnections_connection.github.arn
    connection_status = data.aws_codestarconnections_connection.github.connection_status
  }
}

output "aws_account_id" {
    description = "AWS account ID where resources will be created or referenced."
    value = local.aws_account_id
}

output "availability_zones_available_names" {
    value = data.aws_availability_zones.available.names
}

output "docker_endpoint" {
    value = data.aws_ecr_authorization_token.token.proxy_endpoint
}


output "docker_user_name" {
    value = data.aws_ecr_authorization_token.token.user_name
}

output "docker_password" {
    value = data.aws_ecr_authorization_token.token.password
}