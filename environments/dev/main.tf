resource "random_password" "db_password" {
  length  = 16
  special = true
  # Exclude characters that might cause issues in connection strings
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

module "vpc" {
  source = "../../modules/vpc"
  vpc_cidr = var.vpc_cidr
  backend_subnets_cidr = var.backend_subnets_cidr
  database_subnets_cidr = var.database_subnets_cidr
  public_subnets_cidr = var.public_subnets_cidr
  environment = var.environment
  availability_zones = var.availability_zones
  project = var.project
  tags = var.tags
}

module "iam" {
  source = "../../modules/iam"
  project = var.project
  environment = var.environment
  tags = var.tags
}

module "security" {
  source = "../../modules/security"
  vpc_id = module.vpc.vpc_id
  environment = var.environment
  project = var.project
}

module "ec2" {
  source = "../../modules/ec2"
  instance_type = var.instance_type
  project = var.project
  environment = var.environment
  key_name = var.key_name
  public-subnets-1 = module.vpc.public_subnet_id[0]
  bastion_sg_id = module.security.bastion_sg_id
}

module "rds" {
  source = "../../modules/rds"
  project = var.project
  environment = var.environment
  db_username = var.db_username
  db_name = var.db_name
  db_password = random_password.db_password.result
  db_subnet_ids = module.vpc.database_subnets_ids
  engine_version = var.engine_version
  instance_class = var.instance_class
  db_security_group_id = module.security.rds_sg_id
  allocated_storage = var.allocated_storage
  tags = var.tags
}

module "alb" {
  source = "../../modules/alb"
  project = var.project
  environment = var.environment
  backend_tg_port = var.backend_tg_port
  public_subnet_ids = module.vpc.public_subnet_id
  alb_sg_id = module.security.alb_sg_id
  vpc_id = module.vpc.vpc_id
  tags = var.tags
}

module "secrets" {
  source = "../../modules/secrets"
  project = var.project
  environment = var.environment
  db_username = var.db_username
  db_name = var.db_name
  db_password = random_password.db_password.result
  db_host = module.rds.db_address
  db_port = module.rds.db_port
  tags = var.tags
}

module "ssm" {
  source = "../../modules/ssm"
  project = var.project
  environment = var.environment
}

module "asg" {
  source = "../../modules/asg"
  project = var.project
  environment = var.environment
  backend_subnets_ids = module.vpc.backend_subnet_ids
  db_secret_name = module.secrets.db_secret_name
  image_tag_param_name = module.ssm.ssm_parameter_name
  ecr_repository_url = var.ecr_repository_url
  iam_instance_profile = module.iam.instance_profile_name
  target_group_arns = [module.alb.target_group_arns]
  backend_sg_id = module.security.backend_sg_id
  tags = var.tags
}

module "serverless" {
  source = "../../modules/serverless"
  project = var.project
  environment = var.environment
}