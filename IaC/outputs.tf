output "vpc_id" {
  description = "ID of the Lab 4 VPC"
  value       = aws_vpc.lab.id
}

output "vpc_cidr" {
  description = "CIDR block of the Lab 4 VPC"
  value       = aws_vpc.lab.cidr_block
}

output "internet_gateway_id" {
  description = "ID of the Lab 4 Internet Gateway"
  value       = aws_internet_gateway.lab.id
}

output "public_subnet_ids" {
  description = "IDs of the two public subnets"
  value = {
    for name, subnet in aws_subnet.public :
    name => subnet.id
  }
}

output "ec2_security_group_id" {
  description = "Security group ID for Lab 4 EC2 instances"
  value       = aws_security_group.ec2.id
}


# --------------------------------------------------
# S3 Bucket Outputs
# --------------------------------------------------

output "assets_bucket_name" {
  description = "Name of the private S3 assets bucket"
  value       = aws_s3_bucket.assets.id
}

output "assets_bucket_arn" {
  description = "ARN of the private S3 assets bucket"
  value       = aws_s3_bucket.assets.arn
}

output "assets_bucket_domain_name" {
  description = "Regional domain name of the S3 bucket"
  value       = aws_s3_bucket.assets.bucket_regional_domain_name
}


# --------------------------------------------------
# CloudFront Outputs
# --------------------------------------------------

output "cloudfront_distribution_id" {
  description = "ID of the CloudFront distribution"
  value       = aws_cloudfront_distribution.website.id
}

output "cloudfront_domain_name" {
  description = "Public domain name of the CloudFront distribution"
  value       = aws_cloudfront_distribution.website.domain_name
}

# --------------------------------------------------
# EFS Outputs
# --------------------------------------------------

output "efs_file_system_id" {
  description = "ID of the shared EFS file system"
  value       = aws_efs_file_system.shared.id
}

output "efs_dns_name" {
  description = "DNS name of the shared EFS file system"
  value       = aws_efs_file_system.shared.dns_name
}

output "efs_security_group_id" {
  description = "Security group controlling EFS access"
  value       = aws_security_group.efs.id
}

output "efs_mount_target_ids" {
  description = "Mount target IDs across both Availability Zones"
  value = {
    for name, target in aws_efs_mount_target.shared :
    name => target.id
  }
}
