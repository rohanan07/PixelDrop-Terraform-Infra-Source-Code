resource "aws_lb" "main" {
  name = "${var.environment}-${var.project}-alb"
  internal = false
  load_balancer_type = "application"
  security_groups = [ var.alb_sg_id ]
  subnets = var.public_subnet_ids
  enable_cross_zone_load_balancing = true
  idle_timeout = 60
  ip_address_type = "ipv4"
  tags = {
    name = "${var.environment}-${var.project}-alb"
  }
}

resource "aws_lb_target_group" "main" {
  name = "${var.environment}-${var.project}-tg"
  port = var.backend_tg_port
  protocol = "HTTP"
  vpc_id = var.vpc_id

  health_check {
    enabled             = true
    path                = "/"
    port                = "traffic-port"
    protocol            = "HTTP"
    healthy_threshold   = 2
    unhealthy_threshold = 3
    timeout             = 5
    interval            = 30
    matcher             = "200-299"
  }

  deregistration_delay = 30

  tags = {
      Name = "${var.environment}-${var.project}-frontend-tg"
  }
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.main.arn
  port = 80
  protocol = "HTTP"

  default_action {
    type = "forward"
    target_group_arn = aws_lb_target_group.main.arn
  }

  tags = var.tags

}