# S3 gateway endpoint
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = var.vpc_id
  service_name      = "com.amazonaws.${data.aws_region.current.name}.s3"
  vpc_endpoint_type = "Gateway"

  route_table_ids = [] # you can associate with private route tables here

  tags = merge(var.common_tags, {
    Name = "s3-endpoint"
  })
}

data "aws_region" "current" {}

# Interface endpoints
locals {
  interface_services = [
    "ssm",
    "ec2messages",
    "ssmmessages",
    "ecr.api",
    "ecr.dkr",
    "logs",
    "codedeploy"
  ]
}

resource "aws_vpc_endpoint" "interface" {
  for_each          = toset(local.interface_services)
  vpc_id            = var.vpc_id
  service_name      = "com.amazonaws.${data.aws_region.current.name}.${each.key}"
  vpc_endpoint_type = "Interface"
  subnet_ids        = var.private_subnet_ids
  security_group_ids = [var.app_sg_id]

  private_dns_enabled = true

  tags = merge(var.common_tags, {
    Name = "vpce-${each.key}"
  })
}
