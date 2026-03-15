variable "vpc_cidr" {
  type = string
  default = "10.0.0.0/16"
}

variable "public_subnets_cidr" {
  type = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "backend_subnets_cidr" {
  type = list(string)
  default     = ["10.0.21.0/24", "10.0.22.0/24"]
}

variable "database_subnets_cidr" {
  type = list(string)
  default     = ["10.0.31.0/24", "10.0.32.0/24"]
}

variable "availability_zones" {
  type = list(string)
  default = [ "ap-south-1a", "ap-south-1b" ]
}

variable "project" {
  type = string
  default = "pixeldrop"
}

variable "environment" {
  type = string
  default = "dev"
}

variable "region" {
  type = string
  default = "ap-south-1"
}

variable "tags" {
  description = "Common tags for all resources"
  type        = map(string)
  default = {
    Environment = "dev"
    Project     = "PixelDrop"
    ManagedBy   = "terraform"
  }
}

variable "key_name" {
  type = string
  default = "new-login-key"
}

variable "instance_type" {
  type = string
  default = "t3.micro"
}

variable "backend_tg_port" {
  type = string
  default = "8080"
}

variable "db_name" {
  type = string
  default = "pixeldrop"
}

variable "db_username" {
  type = string
  default = "postgres"
}

variable "db_backup_retention" {
  description = "RDS backup retention period in days"
  type        = number
  default     = 7
}

variable "engine_version" {
  type = string
  default = "15"
}

variable "instance_class" {
  type = string
  default = "db.t3.micro"
}

variable "allocated_storage" {
  type = number
  default = 20
}

variable "multi_az" {
  type = bool
  default = false
}

variable "ecr_repository_url" {
  type = string
  default = "443245368315.dkr.ecr.ap-south-1.amazonaws.com/pixeldrop"
}