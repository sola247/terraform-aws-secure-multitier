variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Name prefix for all resources"
  type        = string
  default     = "secure-multitier"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "az_count" {
  description = "Number of Availability Zones to span"
  type        = number
  default     = 2
}

variable "enable_nat_gateway" {
  description = "Set false to save ~$32/month when not demoing (private instances lose egress)"
  type        = bool
  default     = true
}

variable "instance_type" {
  description = "EC2 instance type for the app tier"
  type        = string
  default     = "t3.micro"
}

variable "asg_desired_capacity" {
  description = "Desired number of app instances"
  type        = number
  default     = 2
}

variable "alarm_email" {
  description = "Email address for CloudWatch alarm notifications (leave empty to skip SNS)"
  type        = string
  default     = ""
}
