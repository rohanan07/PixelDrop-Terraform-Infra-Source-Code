variable "backend_subnets_ids" {
  type = list(string)
}

variable "project" {
  type = string
}

variable "environment" {
  type = string
}

variable "tags" {
  type = map(string)
}

variable "instance_type" {
  type = string
  default = "t3.micro"
}

variable "iam_instance_profile" {
  type = string
}

variable "backend_sg_id" {
  type = string 
}

variable "region" {
  type = string
  default = "ap-south-1"
}

variable "desired_capacity" {
  default = 2
}

variable "max_size" {
  default = 4
}

variable "min_size" {
  default = 2
}

variable "github_repo" {
  default = "https://github.com/your-org/node-backend.git"
}

variable "target_group_arns" {
  type = list(string)
}

variable "ecr_repository_url" {
  type = string
}

variable "image_tag_param_name" {
  description = "The name of the SSM parameter holding the image tag"
  type        = string
}

variable "db_secret_name" {
  type = string
}