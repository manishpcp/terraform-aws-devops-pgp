variable "aws_region" {
  description = "AWS region (US only)"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project/base name"
  type        = string
  default     = "zendrix-aws-devops-pgp"
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnets" {
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_app_subnets" {
  type        = list(string)
  default     = ["10.0.11.0/24", "10.0.12.0/24"]
}

variable "private_db_subnets" {
  type        = list(string)
  default     = ["10.0.21.0/24", "10.0.22.0/24"]
}

variable "instance_type" {
  type        = string
  default     = "t3.micro"
}

variable "desired_capacity" {
  type        = number
  default     = 2
}

variable "max_capacity" {
  type        = number
  default     = 6
}

variable "db_username" {
  description = "RDS master username"
  type        = string
  default     = "admin"
}

variable "db_password" {
  description = "RDS master password"
  type        = string
  sensitive   = true
}

variable "db_instance_class" {
  type        = string
  default     = "db.t4g.micro"
}

variable "custom_bucket" {}
variable "db_table" {}
variable "db_host" {}
variable "db_user" {}
variable "db_pass" {
  sensitive = true
}
variable "s3_database" {}
variable "k8s_endpoint" {}
