# Service role for CodeDeploy (if not passed in)
resource "aws_iam_role" "codedeploy_role" {
  count = var.service_role_arn == null ? 1 : 0

  name = "${var.project_name}-codedeploy-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = { Service = "codedeploy.amazonaws.com" }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "codedeploy_attach" {
  count      = var.service_role_arn == null ? 1 : 0
  role       = aws_iam_role.codedeploy_role[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSCodeDeployRole"
}

locals {
  codedeploy_role_arn = var.service_role_arn != null ? var.service_role_arn : aws_iam_role.codedeploy_role[0].arn
}

resource "aws_codedeploy_app" "this" {
  name             = "${var.project_name}-cd-app"
  compute_platform = "Server"
}

resource "aws_codedeploy_deployment_group" "this" {
  app_name              = aws_codedeploy_app.this.name
  deployment_group_name = "${var.project_name}-dg"
  service_role_arn      = local.codedeploy_role_arn

  autoscaling_groups = [var.asg_name]

  deployment_style {
    deployment_type   = "IN_PLACE"
    deployment_option = "WITH_TRAFFIC_CONTROL"
  }

  load_balancer_info {
    target_group_info {
      name = var.alb_target_group_name
    }
  }

  alarm_configuration {
    enabled = false
  }
}
