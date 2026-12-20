terraform {
  # Minimum Terraform CLI version required by this project
  required_version = ">= 1.5.0, < 2.0.0"

  # Declare the providers this configuration depends on
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}
