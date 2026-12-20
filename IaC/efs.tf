
# Encrypted EFS file system
resource "aws_efs_file_system" "shared" {
  encrypted        = true
  performance_mode = "generalPurpose"
  throughput_mode  = "bursting"

  tags = {
    Name   = "${var.project_name}-shared-efs"
    Backup = "daily"
  }
}

# Security group controlling access to EFS
resource "aws_security_group" "efs" {
  name        = "${var.project_name}-efs-sg"
  description = "Allow NFS access from Lab 4 EC2 instances"
  vpc_id      = aws_vpc.lab.id

  ingress {
    description     = "Allow NFS from EC2 instances"
    from_port       = 2049
    to_port         = 2049
    protocol        = "tcp"
    security_groups = [aws_security_group.ec2.id]
  }

  tags = {
    Name = "${var.project_name}-efs-sg"
  }
}

# One mount target in each public subnet / Availability Zone
resource "aws_efs_mount_target" "shared" {
  for_each = aws_subnet.public

  file_system_id  = aws_efs_file_system.shared.id
  subnet_id       = each.value.id
  security_groups = [aws_security_group.efs.id]
}
