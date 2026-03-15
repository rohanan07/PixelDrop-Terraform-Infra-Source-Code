# Output the parameter name so the Launch Template can use it
output "ssm_parameter_name" {
  description = "The name of the SSM parameter storing the image tag"
  value       = aws_ssm_parameter.backend_image_tag.name
}