locals {
    bot_vpc_id = aws_vpc.language_notification_bot_vpc.id
    public_subnet = "${var.image_repo_name}-public-subnet"
    security_group_name = "${var.image_repo_name}-security_group"
    public_rt_id = aws_route_table.language_notification_bot_public_rt.id
    public_subnet_1_id = aws_subnet.language_notification_bot_public_subnet_1.id
    public_subnet_2_id = aws_subnet.language_notification_bot_public_subnet_2.id
}

resource "aws_vpc" "language_notification_bot_vpc" {
    cidr_block = "10.0.0.0/16"
    enable_dns_hostnames = true
    enable_dns_support   = true

    tags = { Name = "${var.image_repo_name}-vpc" }
}

resource "aws_internet_gateway" "language_notification_bot_igw" {
    vpc_id = local.bot_vpc_id

    tags = { Name = "${var.image_repo_name}-igw" }
}

resource "aws_subnet" "language_notification_bot_public_subnet_1" {
    vpc_id = local.bot_vpc_id
    cidr_block = "10.0.1.0/24"
    availability_zone = var.available_availability_zones_names[0]
    map_public_ip_on_launch = true

    tags = { Name = "${local.public_subnet}-1" }
}

resource "aws_subnet" "language_notification_bot_public_subnet_2" {
    vpc_id  = local.bot_vpc_id
    cidr_block = "10.0.2.0/24"
    availability_zone = var.available_availability_zones_names[1]
    map_public_ip_on_launch = true

    tags = { Name = "${local.public_subnet}-2" }
}

resource "aws_route_table" "language_notification_bot_public_rt" {
    vpc_id = local.bot_vpc_id

    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.language_notification_bot_igw.id
    }
    tags = { Name = "${var.image_repo_name}-rt" }

}

resource "aws_route_table_association" "language_notification_bot_public_rta_1" {
    subnet_id = local.public_subnet_1_id
    route_table_id = local.public_rt_id
}

resource "aws_route_table_association" "language_notification_bot_public_rta_2" {
    subnet_id = local.public_subnet_2_id
    route_table_id = local.public_rt_id
}

resource "aws_security_group" "language_notification_bot_sg" {
    name = local.security_group_name
    description = "Security group for language notification bot ECS tasks"
    vpc_id = local.bot_vpc_id

    egress {
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }

    tags = { Name = local.security_group_name }
}