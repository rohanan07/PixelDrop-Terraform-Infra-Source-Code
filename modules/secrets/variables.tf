variable "project" {
  type = string
}

variable "environment" {
  type = string
}

variable "tags" {
  type = map(string)
}

variable "recovery_window_in_days" {
  description = "Number of days to hold the secret after deletion"
  type = number
  default = 0
}

variable "db_username" {
  type = string
}

variable "db_host" {
  type = string
}

variable "db_name" {
  type = string
}

variable "db_port" {
  type = string
}

variable "db_password" {
  type = string
}