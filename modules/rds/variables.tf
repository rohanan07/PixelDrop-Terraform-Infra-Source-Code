variable "db_subnet_ids" {
  type = list(string)
}

variable "environment" {
  type = string
}

variable "project" {
  type = string
}

variable "tags" {
  type = map(string)
}

variable "engine_version" {
  type = string
}

variable "instance_class" {
  type = string
}

variable "allocated_storage" {
  type = string
}

variable "db_name" {
  type = string
}

variable "db_username" {
  type = string
}

variable "db_password" {
  type = string
}

variable "db_security_group_id" {
  type = string
}

variable "multi_az" {
  type = bool
  default = false
}

variable "availability_zone" {
  type        = string
  default     = null
}

variable "monitoring_interval" {
  type = number
  default = 0
}