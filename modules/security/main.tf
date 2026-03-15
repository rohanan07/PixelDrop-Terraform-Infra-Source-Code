resource "aws_security_group" "bastion_sg" {
  name = "${var.project}-bastion-sg-${var.environment}"
  vpc_id = var.vpc_id
  description = "Security group for bastion host"
  
  ingress{
    description = "allow ssh from any ip"
    from_port = 22
    to_port = 22
    protocol = "tcp"
    cidr_blocks = [ "0.0.0.0/0" ]
  }
  egress{
    description = "allow all outbound access"
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = [ "0.0.0.0/0" ]
  }
}


resource "aws_security_group" "alb_sg" {
  name = "${var.project}-alb-sg-${var.environment}"
  description = "Security Group for front facing alb"
  vpc_id = var.vpc_id

  ingress {
    description = "HTTP from internet"
    from_port = 80
    to_port = 80
    protocol = "tcp"
    cidr_blocks = [ "0.0.0.0/0" ]
  }

  ingress {
    description = "HTTPS from internet"
    from_port = 443
    to_port = 443
    protocol = "tcp"
    cidr_blocks = [ "0.0.0.0/0" ]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = [ "0.0.0.0/0" ]
  }

  tags = {
    name = "${var.project}-alb-sg-${var.environment}"
  }
}

resource "aws_security_group" "backend_sg" {
  name = "${var.project}-backend-asg-${var.environment}"
  vpc_id = var.vpc_id
  description = "Security group for backend instances"

  ingress {
    description = "Allow traffic only from alb"
    from_port = 8080
    to_port = 8080
    protocol = "tcp"
    security_groups = [ aws_security_group.alb_sg.id ]
  }

  ingress {
    description = "SSH from bastion"
    from_port = 22
    to_port = 22
    protocol = "tcp"
    security_groups = [ aws_security_group.bastion_sg.id ]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = [ "0.0.0.0/0" ]
  }

  tags = {
    name = "${var.project}-backend-asg-${var.environment}"
  }

}

resource "aws_security_group" "rds_sg" {
  name = "${var.environment}-${var.project}-rds-sg"
  description = "Security group for database"
  vpc_id = var.vpc_id

  ingress {
    description = "Allow inbound only from backend instances"
    from_port = 5432
    to_port = 5432
    protocol = "tcp"
    security_groups = [ aws_security_group.backend_sg.id ]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port = 0
    to_port = 0
    protocol = "tcp"
    cidr_blocks = [ "0.0.0.0/0" ]
  }

  tags = {
    name = "${var.environment}-${var.project}-rds-sg"
  }
}