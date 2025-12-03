resource "aws_security_group" "efs" {
  name        = "${var.project_name}-efs-sg"
  description = "EFS SG"
  vpc_id      = var.vpc_id

  ingress {
    from_port       = 2049
    to_port         = 2049
    protocol        = "tcp"
    security_groups = [var.app_sg_id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-efs-sg"
  })
}

resource "aws_efs_file_system" "this" {
  encrypted = true

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-efs"
  })
}

resource "aws_efs_mount_target" "this" {
  for_each       = toset(var.private_app_subnets)
  file_system_id = aws_efs_file_system.this.id
  subnet_id      = each.value
  security_groups = [aws_security_group.efs.id]
}
