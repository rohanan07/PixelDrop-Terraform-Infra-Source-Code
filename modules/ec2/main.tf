resource "aws_instance" "bastion" {
  ami = "ami-019715e0d74f695be"
  instance_type = var.instance_type
  subnet_id = var.public-subnets-1
  key_name = var.key_name
  associate_public_ip_address = true
  security_groups = [ var.bastion_sg_id ]
  tags = {
    name = "${var.project}-bastion-${var.environment}"
  }
}