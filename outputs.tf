output "alb_dns_name" {
  value = module.alb.alb_dns_name
}

output "rds_endpoint" {
  value = module.rds_with_app_sg.rds_endpoint
}

output "efs_id" {
  value = module.efs_with_app_sg.efs_id
}

output "eks_cluster_name" {
  value = module.eks.cluster_name
}

output "s3_artifacts_bucket" {
  value = module.s3_artifacts.bucket_name
}
