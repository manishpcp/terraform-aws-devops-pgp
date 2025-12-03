variable "project_name"          { type = string }
variable "asg_name"              { type = string }
variable "alb_target_group_name" { type = string }
variable "service_role_arn" {
  type    = string
  default = null
}
variable "common_tags" { type = map(string) }
