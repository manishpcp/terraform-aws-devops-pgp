locals {
  common_tags = {
    Project = var.project_name
    Env     = "prod"
  }
}

module "vpc" {
  source             = "./modules/vpc"
  project_name       = var.project_name
  vpc_cidr           = var.vpc_cidr
  public_subnets     = var.public_subnets
  private_app_subnets = var.private_app_subnets
  private_db_subnets  = var.private_db_subnets
  common_tags        = local.common_tags
}

module "s3_artifacts" {
  source       = "./modules/s3_artifacts"
  project_name = var.project_name
  common_tags  = local.common_tags
}

module "efs" {
  source              = "./modules/efs"
  project_name        = var.project_name
  vpc_id              = module.vpc.vpc_id
  private_app_subnets = module.vpc.private_app_subnets_ids
  app_sg_id           = null # will be set via autoscaling module output in a later refinement
  common_tags         = local.common_tags
}

module "rds" {
  source             = "./modules/rds"
  project_name       = var.project_name
  vpc_id             = module.vpc.vpc_id
  private_db_subnets = module.vpc.private_db_subnets_ids
  app_sg_id          = null # will be set when wiring SGs together (see note below)
  db_username        = var.db_username
  db_password        = var.db_password
  db_instance_class  = var.db_instance_class
  common_tags        = local.common_tags
}

module "alb" {
  source              = "./modules/alb"
  project_name        = var.project_name
  vpc_id              = module.vpc.vpc_id
  public_subnets_ids  = module.vpc.public_subnets_ids
  common_tags         = local.common_tags
}

module "autoscaling" {
  source                = "./modules/autoscaling"
  project_name          = var.project_name
  vpc_id                = module.vpc.vpc_id
  private_app_subnets   = module.vpc.private_app_subnets_ids
  alb_tg_arn            = module.alb.target_group_arn
  instance_type         = var.instance_type
  desired_capacity      = var.desired_capacity
  max_capacity          = var.max_capacity
  s3_artifacts_bucket   = module.s3_artifacts.bucket_name
  common_tags           = local.common_tags
}

# Now that app_sg_id is known (from autoscaling), we can wire EFS and RDS SGs correctly:

module "vpc_endpoints" {
  source         = "./modules/vpc_endpoints"
  vpc_id         = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_app_subnets_ids
  app_sg_id      = module.autoscaling.app_sg_id
  common_tags    = local.common_tags
}

module "efs_with_app_sg" {
  source              = "./modules/efs"
  project_name        = var.project_name
  vpc_id              = module.vpc.vpc_id
  private_app_subnets = module.vpc.private_app_subnets_ids
  app_sg_id           = module.autoscaling.app_sg_id
  common_tags         = local.common_tags
}

module "rds_with_app_sg" {
  source             = "./modules/rds"
  project_name       = var.project_name
  vpc_id             = module.vpc.vpc_id
  private_db_subnets = module.vpc.private_db_subnets_ids
  app_sg_id          = module.autoscaling.app_sg_id
  db_username        = var.db_username
  db_password        = var.db_password
  db_instance_class  = var.db_instance_class
  common_tags        = local.common_tags
}

module "codedeploy" {
  source                 = "./modules/codedeploy"
  project_name           = var.project_name
  asg_name               = module.autoscaling.asg_name
  alb_target_group_name  = module.alb.target_group_name
  service_role_arn       = null # created inside module
  common_tags            = local.common_tags
}

module "eks" {
  source                = "./modules/eks"
  project_name          = var.project_name
  vpc_id                = module.vpc.vpc_id
  private_subnet_ids    = module.vpc.private_app_subnets_ids
  common_tags           = local.common_tags
}
