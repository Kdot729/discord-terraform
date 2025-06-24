terraform {
    required_providers {
        aws = {
            source = "hashicorp/aws"
            version = "~> 5.0"
        }
        docker = {
            source = "kreuzwerker/docker"
            version = "~> 3.0"
        }
        null   = {
            source = "hashicorp/null"
            version = "~> 3.0"
        }
    }
    required_version = ">= 1.3.0"
}

provider "aws" {
    region = var.aws_region
}

provider "docker" {
    registry_auth {
        address  = module.data.docker_endpoint
        username = module.data.docker_user_name
        password = module.data.docker_password
    }
}