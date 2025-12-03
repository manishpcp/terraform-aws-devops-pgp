variable "vpc_id"            { type = string }
variable "private_subnet_ids"{ type = list(string) }
variable "app_sg_id"         { type = string }
variable "common_tags"       { type = map(string) }
