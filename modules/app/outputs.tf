output "alb_dns_name" { value = aws_lb.app.dns_name }
output "assets_bucket_name" { value = aws_s3_bucket.assets.id }
output "app_security_group_id" { value = aws_security_group.app.id }
output "instance_role_name" { value = aws_iam_role.app_instance.name }
