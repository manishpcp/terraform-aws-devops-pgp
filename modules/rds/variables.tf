variable "project_name"       { type = string }
variable "vpc_id"             { type = string }
variable "private_db_subnets" { type = list(string) }
variable "app_sg_id"          { type = string }
variable "db_username"        { type = string }
variable "db_password"        { type = string }
variable "db_instance_class"  { type = string }
variable "common_tags"        { type = map(string) }
