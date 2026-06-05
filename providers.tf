terraform {
  required_version = ">= 1.7.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  # Phase 2 upgrade: after you create the state bucket, uncomment and run `terraform init -migrate-state`
  # backend "s3" {
  #   bucket         = "YOUR-UNIQUE-TFSTATE-BUCKET"
  #   key            = "secure-multitier/terraform.tfstate"
  #   region         = "us-east-1"
  #   dynamodb_table = "terraform-locks"
  #   encrypt        = true
  # }
}

provider "aws" {
  region = var.aws_region
  default_tags {
    tags = {
      Project   = var.project_name
      ManagedBy = "Terraform"
      Owner     = "Sola Ogunleye"
    }
  }
}
