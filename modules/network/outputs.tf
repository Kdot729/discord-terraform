output "public_subnet_1_id" {
    description = "ID of the first public subnet in which to deploy resources."
    value = local.public_subnet_1_id
}

output "public_subnet_2_id" {
    description = "ID of the second public subnet in which to deploy resources to ensure high availability."
    value = local.public_subnet_2_id
}

output "security_group_id" {
    description = "ID of the security group to associate with your ECS tasks or other resources."
    value = aws_security_group.language_notification_bot_sg.id
}