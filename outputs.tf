output "alb_dns_name" {
  description = "Public URL of the application load balancer"
  value       = "http://${module.app.alb_dns_name}"
}

output "vpc_id" {
  value = module.network.vpc_id
}

output "app_assets_bucket" {
  description = "S3 bucket for application assets"
  value       = module.app.assets_bucket_name
}

output "ssm_connect_hint" {
  description = "Connect to an instance with no SSH keys or bastion"
  value       = "aws ssm start-session --target <instance-id> --region ${var.aws_region}"
}
