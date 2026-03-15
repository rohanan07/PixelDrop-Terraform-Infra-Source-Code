resource "aws_ssm_parameter" "backend_image_tag" {
  name        = "/${var.environment}/${var.project}/backend/image_tag"
  description = "The Docker image tag for the Node.js backend. Updated by GitHub Actions."
  type        = "String"
  
  value       = "initial" 

  lifecycle {
    ignore_changes = [value]
  }

  tags = {
    Name = "${var.environment}-${var.project}-image-tag-param"
  }
}