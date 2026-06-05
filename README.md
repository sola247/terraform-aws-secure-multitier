# terraform-aws-secure-multitier

A secure, multi-AZ, two-tier AWS environment provisioned entirely with Terraform.
Built to demonstrate infrastructure-as-code practices on top of AWS Solutions
Architect – Associate (SAA-C03) architecture principles.

![Architecture](docs/architecture.svg)

## What this deploys

| Layer         | Resources                                                                                                                                                |
| ------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Network       | Custom VPC, 2 public + 2 private subnets across 2 AZs, Internet Gateway, single NAT Gateway (cost-toggleable), route tables, VPC Flow Logs to CloudWatch |
| Edge          | Application Load Balancer in public subnets (only internet-facing component)                                                                             |
| Compute       | Auto Scaling Group of Amazon Linux 2023 instances in **private subnets**, launch template with IMDSv2 enforced                                           |
| Storage       | S3 assets bucket: encrypted (SSE-S3), versioned, all public access blocked                                                                               |
| Identity      | Least-privilege EC2 instance role: SSM Session Manager + CloudWatch agent + read-only access scoped to the single assets bucket                          |
| Observability | CloudWatch log groups, CPU-high alarm, ALB unhealthy-host alarm, optional SNS email notifications                                                        |

## Security design decisions

- **No SSH, no bastion, no key pairs.** Instance access is exclusively through
  AWS Systems Manager Session Manager — zero inbound management ports.
- **App tier is unreachable from the internet.** Instances live in private
  subnets; their security group accepts traffic only from the ALB's security
  group (security-group chaining, not CIDR rules).
- **Least-privilege IAM.** The instance role can read one bucket — not `s3:*`.
- **IMDSv2 required**, blocking SSRF-style credential theft.
- **VPC Flow Logs enabled** for network audit evidence.
- **Encrypted, versioned, access-blocked S3** by default.

## Structure

```
.
├── main.tf                  # Root: composes the two modules
├── providers.tf             # AWS provider, default tags, (remote state ready)
├── variables.tf / outputs.tf
├── terraform.tfvars.example
├── docs/
│   ├── architecture.svg
│   └── DEPLOYMENT_GUIDE.md
└── modules/
    ├── network/             # VPC, subnets, NAT, routing, flow logs
    └── app/                 # SGs, IAM, S3, ALB, ASG, CloudWatch
```

## Quick start

```bash
cp terraform.tfvars.example terraform.tfvars   # edit values
terraform init
terraform plan
terraform apply
# visit the alb_dns_name output, then:
terraform destroy
```

Full walkthrough, cost notes, and teardown checklist: [docs/DEPLOYMENT_GUIDE.md](docs/DEPLOYMENT_GUIDE.md)

## Cost

Defaults run roughly **$2–3/day** (NAT Gateway ≈ $0.045/hr, ALB ≈ $0.0225/hr,
2× t3.micro). This is a deploy → demo → destroy project. Set
`enable_nat_gateway = false` to halve idle cost when private-subnet egress
isn't needed. Always `terraform destroy` after demos and keep an AWS Budget
alert configured.

Deployment Validation Evidence
------------------------------

The infrastructure was successfully deployed and validated in AWS us-east-1.

### Validation Checks Completed

* Terraform deployment completed successfully (39 resources added)

* Application Load Balancer deployed and active

* Target Group reported 2/2 healthy instances

* Auto Scaling Group reached desired capacity of 2 instances

* EC2 instances deployed across two Availability Zones

* Public and private subnet segmentation verified

* Application successfully accessed through the ALB DNS endpoint

* Infrastructure destroyed successfully (39 resources destroyed) to prevent unnecessary AWS costs

### Validation Screenshots

#### Terraform Apply Complete

![Terraform Apply Complete](https://chatgpt.com/g/g-p-6a172c336ab881919a981abfd3c9e79c/c/screenshots/01-terraform-apply-complete.PNG)

#### Load Balancer Active

![Load Balancer Active](https://chatgpt.com/g/g-p-6a172c336ab881919a981abfd3c9e79c/c/screenshots/02-load-balancer-active.PNG)

#### Target Group Healthy

![Target Group Healthy](https://chatgpt.com/g/g-p-6a172c336ab881919a981abfd3c9e79c/c/screenshots/03-target-group-healthy.PNG)

#### Auto Scaling Group

![Auto Scaling Group](https://chatgpt.com/g/g-p-6a172c336ab881919a981abfd3c9e79c/c/screenshots/04-auto-scaling-group.PNG)

#### Multi-AZ EC2 Instances

![Multi-AZ EC2 Instances](https://chatgpt.com/g/g-p-6a172c336ab881919a981abfd3c9e79c/c/screenshots/05-multi-az-ec2-instances.PNG)

#### VPC Subnets

![VPC Subnets](https://chatgpt.com/g/g-p-6a172c336ab881919a981abfd3c9e79c/c/screenshots/06-vpc-subnets.PNG)

#### Browser Validation

![Browser Validation](https://chatgpt.com/g/g-p-6a172c336ab881919a981abfd3c9e79c/c/screenshots/07-browser-validation.PNG)

## Author

Sola Samuel Ogunleye — AWS Certified Solutions Architect – Associate
[linkedin.com/in/solagr8](https://www.linkedin.com/in/solagr8)


