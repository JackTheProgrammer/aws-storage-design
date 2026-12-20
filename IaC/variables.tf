
# --------------------------------------------------
# General Configuration
# --------------------------------------------------

variable "aws_region" {
  description = "AWS region for the Lab 4 infrastructure"
  type        = string
}

variable "project_name" {
  description = "Name of this infrastructure project"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

# --------------------------------------------------
# Network Configuration
# --------------------------------------------------

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the Lab 4 VPC"
  type        = string
  default     = "10.20.0.0/16"
}

variable "public_subnets" {
  description = "Public subnet CIDRs and Availability Zones"
  type = map(object({
    cidr_block        = string
    availability_zone = string
  }))

  default = {
    public_a = {
      cidr_block        = "10.20.1.0/24"
      availability_zone = "ap-southeast-2a"
    }

    public_b = {
      cidr_block        = "10.20.2.0/24"
      availability_zone = "ap-southeast-2b"
    }
  }
}
