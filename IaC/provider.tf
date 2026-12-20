provider "aws" {
  # Read the configured region from variables.tf
  region = var.aws_region

  # Apply common tags to supported resources created by this provider
  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
  }
}
