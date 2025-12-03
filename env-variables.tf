###############################################
# 1. Store environment variables in SSM
###############################################

# Non-sensitive values (String)
resource "aws_ssm_parameter" "custom_bucket" {
  name  = "/zendrix/app/CUSTOM_BUCKET"
  type  = "String"
  value = var.custom_bucket
}

resource "aws_ssm_parameter" "db_table" {
  name  = "/zendrix/app/DB_TABLE"
  type  = "String"
  value = var.db_table
}

resource "aws_ssm_parameter" "db_host" {
  name  = "/zendrix/app/DB_HOST"
  type  = "String"
  value = var.db_host
}

resource "aws_ssm_parameter" "db_user" {
  name  = "/zendrix/app/DB_USER"
  type  = "String"
  value = var.db_user
}

resource "aws_ssm_parameter" "s3_database" {
  name  = "/zendrix/app/S3_DATABASE"
  type  = "String"
  value = var.s3_database
}

resource "aws_ssm_parameter" "k8s_endpoint" {
  name  = "/zendrix/app/K8S_ENDPOINT"
  type  = "String"
  value = var.k8s_endpoint
}


# Sensitive value (SecureString)
resource "aws_ssm_parameter" "db_pass" {
  name   = "/zendrix/app/DB_PASS"
  type   = "SecureString"
  value  = var.db_pass
}

locals {
  ec2_userdata = templatefile("${path.module}/user_data.sh", {
    AWS_REGION    = var.aws_region
    custom_bucket = aws_ssm_parameter.custom_bucket.name
    db_table      = aws_ssm_parameter.db_table.name
    db_host       = aws_ssm_parameter.db_host.name
    db_user       = aws_ssm_parameter.db_user.name
    db_pass       = aws_ssm_parameter.db_pass.name
    s3_database   = aws_ssm_parameter.s3_database.name
    k8s_endpoint  = aws_ssm_parameter.k8s_endpoint.name
    CUSTOM_BUCKET = "CUSTOM_BUCKET"
    DB_TABLE      = "DB_TABLE"
    DB_HOST       = "DB_HOST"
    DB_USER       = "DB_USER"
    DB_PASS       = "DB_PASS"
    S3_DATABASE   = "S3_DATABASE"
    K8S_ENDPOINT  = "K8S_ENDPOINT"
  })
}



data "aws_ami" "amazon_linux_2" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

resource "aws_iam_instance_profile" "ec2_profile" {
  name = "${var.project_name}-ec2-profile"
  role = aws_iam_role.ec2_role.name
}

resource "aws_iam_role" "ec2_role" {
  name = "${var.project_name}-ec2-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
  })
}

# Launch template and security group should be managed by the autoscaling module
# This file only handles SSM parameters and user data template
