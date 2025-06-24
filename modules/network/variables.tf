variable "image_repo_name" {
    description = "Name of the ECR repository where the Docker image will be pushed."
    type = string
}

variable "available_availability_zones_names" {
    type = list(string)
}