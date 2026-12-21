terraform {
  required_version = ">= 1.5"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Bucket must exist before "terraform init". Put your own unique name here.
  backend "s3" {
    bucket  = "maleeha-techfest-tfstate-13"
    key     = "techfest/terraform.tfstate"
    region  = "us-east-1"
    encrypt = true
  }
}

provider "aws" {
  region = var.region
  default_tags {
    tags = {
      Project     = "FJWU-TechFest"
      Environment = "Lab"
      Owner       = "Maleeha Nadeem"
      ManagedBy   = "Terraform"
      CostCenter  = "SE-CC-Lab15"
    }
  }
}
