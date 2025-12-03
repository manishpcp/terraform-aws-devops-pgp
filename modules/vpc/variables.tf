variable "project_name" { type = string }
variable "vpc_cidr"     { type = string }
variable "public_subnets" {
  type = list(string)
}
variable "private_app_subnets" {
  type = list(string)
}
variable "private_db_subnets" {
  type = list(string)
}
variable "common_tags" {
  type = map(string)
}
