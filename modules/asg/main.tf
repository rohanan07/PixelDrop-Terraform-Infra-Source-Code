data "aws_ami" "ubuntu" {
  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["099720109477"] # Canonical
}

resource "aws_launch_template" "backend_lt" {
  name_prefix   = "${var.environment}-${var.project}-backend-lt"
  image_id      = data.aws_ami.ubuntu.id
  instance_type = "t3.micro" 

  iam_instance_profile {
    name = var.iam_instance_profile
  }

  vpc_security_group_ids = [var.backend_sg_id]

  user_data = base64encode(templatefile("${path.module}/user_data.sh", {
    aws_region           = var.region
    ecr_url              = var.ecr_repository_url
    image_tag_param_name = var.image_tag_param_name
    secret_name          = var.db_secret_name
  }))

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "${var.environment}-${var.project}-backend-node"
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_autoscaling_group" "backend_asg" {
  name = "${var.environment}-${var.project}-backend-asg"
  
  vpc_zone_identifier = var.backend_subnets_ids
  
  min_size         = var.min_size
  max_size         = var.max_size
  desired_capacity = var.desired_capacity

  launch_template {
    id      = aws_launch_template.backend_lt.id
    version = "$Latest" 
  }

  target_group_arns = var.target_group_arns

  instance_refresh {
    strategy = "Rolling"
    preferences {
      min_healthy_percentage = 50 
    }
  }

  tag {
    key                 = "Name"
    value               = "${var.environment}-${var.project}-backend-node"
    propagate_at_launch = true 
  }

}