variable "project" {
  type = string
}

variable "environment" {
  type = string
}

variable "tags" {
  type = map(string)
}

variable "secrets_arns" {
  type = list(string)
  default = [ "*" ]
}
