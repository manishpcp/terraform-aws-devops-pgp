variable "project_name"        { type = string }
variable "vpc_id"              { type = string }
variable "private_app_subnets" { type = list(string) }
variable "app_sg_id"           { type = string }
variable "common_tags"         { type = map(string) }
