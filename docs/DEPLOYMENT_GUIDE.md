# Deployment Guide

## Prerequisites
1. AWS account with an IAM identity for Terraform (do NOT use the root user).
   Attach AdministratorAccess for the lab, or a scoped power-user policy.
2. AWS CLI v2 configured: `aws configure` (use a named profile if you prefer).
3. Terraform >= 1.7: `terraform -version`.
4. **Set a budget alert first**: AWS Console → Billing → Budgets → create a
   $10–15 monthly budget with email alerts. Non-negotiable habit.
5. Session Manager plugin for the AWS CLI (for the no-SSH demo):
   https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager-working-with-install-plugin.html

## Step 1 — Configure
```bash
cp terraform.tfvars.example terraform.tfvars
```
Edit `terraform.tfvars`: set `alarm_email` to receive alarm notifications
(confirm the SNS subscription email after apply), adjust region if desired.

## Step 2 — Initialize and review
```bash
terraform init      # downloads the AWS provider, sets up modules
terraform validate  # syntax check
terraform plan      # READ THIS - it is the contract of what will be created
```
Expect ~35 resources. Read the plan until you can explain every line; the
plan output is a primary interview artifact.

## Step 3 — Apply
```bash
terraform apply     # type yes
```
Provisioning takes 3–5 minutes (ALB is the slow part). Outputs print at the
end. Open `alb_dns_name` in a browser — refresh several times and watch the
AZ change as the ALB round-robins across private-subnet instances.

## Step 4 — Verify the security story (interview demo script)
```bash
# 1. Instances have NO public IPs:
aws ec2 describe-instances --filters "Name=tag:Name,Values=secure-multitier-app" \
  --query "Reservations[].Instances[].[InstanceId,PublicIpAddress,PrivateIpAddress]"

# 2. Shell access with zero open ports (SSM, not SSH):
aws ssm start-session --target <instance-id>

# 3. Least privilege is real - inside the session, this works:
aws s3 ls s3://<assets-bucket-name>
#    ...and this fails (no write permission):
echo test > /tmp/t && aws s3 cp /tmp/t s3://<assets-bucket-name>/t

# 4. Flow logs flowing:
aws logs describe-log-streams --log-group-name /vpc/secure-multitier/flow-logs --max-items 3
```

## Step 5 — The IaC money demo
```bash
terraform destroy   # tear the entire environment down
terraform apply     # rebuild it identically in one command
```
Time both. "I can rebuild the full environment in about five minutes from
code" is the sentence that lands in interviews.

## Step 6 — Teardown checklist (avoid surprise bills)
```bash
terraform destroy
```
Then verify in the console: EC2 instances terminated, ALB gone, NAT Gateway
deleted, Elastic IP released, S3 bucket removed (force_destroy handles
non-empty buckets). Check the Billing dashboard the next day.

## Phase 2 upgrade — remote state (do after first successful cycle)
1. Manually create an S3 bucket (unique name) and DynamoDB table
   (`terraform-locks`, partition key `LockID`, type String).
2. Uncomment the `backend "s3"` block in `providers.tf`, fill in your bucket.
3. `terraform init -migrate-state`.
Now you can explain remote state, state locking, and why teams need both.

## Troubleshooting
- `AccessDenied` on apply → your CLI identity lacks permissions; check
  `aws sts get-caller-identity`.
- ALB targets unhealthy → instances need ~90s after launch; check the target
  group health tab and that user_data installed httpd (SSM session →
  `systemctl status httpd`).
- SSM session won't start → instances need the NAT Gateway enabled to reach
  SSM endpoints (or add VPC endpoints as a stretch goal).
- `BucketAlreadyExists` → bucket names are global; the account-id suffix
  normally prevents this.
