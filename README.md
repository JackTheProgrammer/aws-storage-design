# AWS Storage Design — Lab 4

## Overview

This project is a part of the **AWS Solutions Architecture Lab 4** of the DevOps Batch 2 cohort at AntonX.

The purpose of this lab is to understand how different AWS storage services can be integrated together to design a secure, scalable and cost-effective storage infrastructure.

Throughout this lab, I have used Terraform to provision the infrastructure, AWS Console to understand the configuration of individual services, and AWS CLI to verify the provisioned resources, collect evidence and perform the infrastructure cleanup.

---

## Lab Objectives

- Host a static website using a private S3 bucket.
- Serve the website through CloudFront using Origin Access Control (OAC).
- Implement S3 versioning and lifecycle management.
- Generate presigned URLs for secure object uploads.
- Provision an encrypted EFS file system.
- Mount EFS on EC2 instances deployed across two Availability Zones.
- Verify shared file access between both EC2 instances.
- Configure automated and on-demand backups using AWS Backup.
- Collect infrastructure evidence in JSON format.
- Tear down the provisioned infrastructure while keeping the Terraform configuration reusable.

---

## Technologies Used

| Technology | Purpose |
|---|---|
| Terraform | Infrastructure as Code (IaC) |
| Amazon S3 | Object storage |
| Amazon CloudFront | Content delivery |
| Origin Access Control | Secure access to S3 from CloudFront |
| Amazon EFS | Shared file storage |
| Amazon EC2 | Compute instances |
| AWS Backup | Backup management |
| AWS KMS | Backup encryption |
| AWS IAM | Roles and permissions |
| AWS Systems Manager | EC2 instance access |
| AWS CLI | Resource verification and cleanup |
| Python (Boto3) | Presigned URL generation |
| Bash | Infrastructure cleanup and evidence collection |

---

## Lab Environment

- **Operating System:** Ubuntu 24.04.5 LTS (WSL2)
- **Cloud Provider:** Amazon Web Services
- **AWS Region:** `ap-southeast-2` (Sydney)
- **AWS CLI:** v2.43.6
- **Terraform:** v1.17.3
- **AWS Terraform Provider:** v5.100.0
- **Python:** v3.12.3
- **Project:** DevOps Batch 2 / AWS Solutions Architecture

---

## Project Structure

```text
storage-design/
├── .gitignore
├── README.md
│
├── IaC/
│   ├── .terraform.lock.hcl
│   ├── provider.tf
│   ├── versions.tf
│   ├── variables.tf
│   ├── terraform.tfvars
│   ├── networking.tf
│   ├── s3.tf
│   ├── cloudfront.tf
│   ├── lifecycle.tf
│   ├── efs.tf
│   ├── ec2.tf
│   ├── backup.tf
│   ├── outputs.tf
│   │
│   └── site/
│       └── index.html
│
├── infrastructure_scripts/
│   ├── pre_deletion_evidence_as_json.sh
│   ├── post_deletion_evidence_as_json.sh
│   └── infrastructure_deletion.sh
│
└── evidence/
    ├── pre-deletion-<timestamp>/
    ├── deletion-<timestamp>/
    └── post-deletion-<timestamp>/
```

---

## Infrastructure Implementation

### 1. Networking

A custom VPC was provisioned to host the infrastructure required for this lab.

| Resource | Configuration |
|---|---|
| VPC CIDR | `10.20.0.0/16` |
| Public Subnet A | `10.20.1.0/24` |
| Public Subnet B | `10.20.2.0/24` |
| Availability Zone A | `ap-southeast-2a` |
| Availability Zone B | `ap-southeast-2b` |
| Internet Gateway | 1 |
| Public Route Table | 1 |
| Security Groups | 2 |

The EC2 instances were provisioned across two different Availability Zones to verify the shared storage functionality of EFS.

---

### 2. S3 and CloudFront

A private S3 bucket was provisioned to store the static website and uploaded objects.

The website is accessible through CloudFront, while direct public access to the S3 bucket is restricted.

#### Configuration

- S3 versioning enabled.
- Block Public Access enabled.
- Server-side encryption enabled.
- CloudFront Origin Access Control configured.
- Bucket policy restricted to the CloudFront distribution.
- S3 lifecycle rules configured.

#### Verification

The following command was used to verify that the website was accessible through CloudFront.

```bash
curl -I https://<cloudfront-domain>/
```

The website returned `HTTP/2 200`, confirming that CloudFront was successfully serving the content from the private S3 bucket.

Direct access to the S3 bucket was denied, as expected.

---

### 3. S3 Lifecycle Management

Lifecycle rules were configured for objects under the `uploads/` prefix.

| Object Age | Storage Class |
|---|---|
| 30 days | S3 Standard-IA |
| 90 days | S3 Glacier Flexible Retrieval |
| 365 days | S3 Glacier Deep Archive |

Noncurrent object versions are configured to expire after 30 days.

The purpose of this configuration was to understand how S3 lifecycle policies can be used to manage storage costs over time.

---

### 4. Presigned URL Uploads

Presigned URLs were generated using Python and Boto3 to upload objects to the private S3 bucket without making the bucket publicly accessible.

The following was verified:

- Successful generation of a presigned PUT URL.
- Successful object upload using `curl`.
- Object versioning.
- Server-side encryption.
- Successful upload under the `uploads/` prefix.

The upload returned an HTTP `200` response.

---

### 5. EFS and EC2

An encrypted EFS file system was provisioned with mount targets in both Availability Zones.

Two EC2 instances were provisioned to verify the shared file system.

| Resource | Configuration |
|---|---|
| Instance Type | `t3.micro` |
| Operating System | Ubuntu 24.04 |
| Root Volume | 8 GiB gp3 |
| EBS Encryption | Enabled |
| EFS Encryption | Enabled |
| EFS Performance Mode | General Purpose |
| EFS Throughput Mode | Bursting |
| Access Method | AWS Systems Manager |

#### Verification

- Both EC2 instances were provisioned successfully.
- Both instances passed their status checks.
- Both instances were accessible through AWS Systems Manager.
- EFS was mounted on both instances using NFSv4.1.
- A file named `shared-test.txt` was created on the first instance.
- The same file was successfully accessed from the second instance.

This verified that both EC2 instances were using the same shared file system across different Availability Zones.

---

### 6. AWS Backup

AWS Backup was configured to automate the backup process for the provisioned storage resources.

#### Backup Configuration

| Configuration | Value |
|---|---|
| Backup Frequency | Daily |
| Backup Schedule | 17:00 UTC |
| Retention Period | 7 Days |
| Start Window | 60 Minutes |
| Completion Window | 180 Minutes |
| Encryption | AWS KMS |
| Resource Selection | Tag-based |
| Selection Tag | `Backup=daily` |

#### On-Demand Backups

On-demand backups were also performed to verify the backup mechanism without waiting for the scheduled backup window.

The following backups were verified:

- EFS file system backup.
- EBS volume backup of the first EC2 instance.

Both backup jobs completed successfully.

---

## Infrastructure Provisioning

### Step 1: Clone the Repository

```bash
git clone https://github.com/JackTheProgrammer/aws-storage-design.git

cd aws-storage-design
```

### Step 2: Navigate to the Terraform Directory

```bash
cd IaC
```

### Step 3: Initialize Terraform

```bash
terraform init
```

### Step 4: Validate the Configuration

```bash
terraform fmt -recursive

terraform validate
```

### Step 5: Review the Infrastructure Plan

```bash
terraform plan
```

### Step 6: Provision the Infrastructure

```bash
terraform apply
```

### Step 7: Verify the Provisioned Resources

```bash
terraform state list

terraform output
```

---

## Infrastructure Evidence

The infrastructure evidence is collected in JSON format using AWS CLI and Terraform.

The purpose of collecting this evidence is to preserve the proof of work before destroying the infrastructure.

### Pre-Deletion Evidence

The `pre_deletion_evidence_as_json.sh` script captures:

- AWS account identity.
- Terraform state and outputs.
- EC2 instances.
- VPC and subnets.
- Route tables and security groups.
- S3 versioning and lifecycle configuration.
- S3 object versions.
- CloudFront distribution.
- EFS file systems.
- AWS Backup plans, vaults and recovery points.

### Post-Deletion Evidence

The `post_deletion_evidence_as_json.sh` script captures:

- Remaining Terraform-managed resources.
- VPC deletion verification.
- CloudFront deletion verification.
- AWS Backup vault deletion verification.

### Collect Pre-Deletion Evidence

From the `IaC/` directory:

```bash
bash ../infrastructure_scripts/pre_deletion_evidence_as_json.sh
```

### Collect Post-Deletion Evidence

```bash
bash ../infrastructure_scripts/post_deletion_evidence_as_json.sh
```

**Note:** The evidence directory is excluded from Git tracking because it may contain sensitive infrastructure information, including Terraform state files.

---

## Infrastructure Deletion

Since several AWS resources provisioned in this lab incur charges, a dedicated infrastructure deletion script was created.

The purpose of this script is to destroy the provisioned infrastructure while keeping the Terraform configuration intact for future deployments.

### Deletion Mechanism

The script performs the following tasks:

1. Verifies the AWS account identity.
2. Captures pre-deletion evidence.
3. Disables the CloudFront distribution using `sed`.
4. Applies the CloudFront configuration change using Terraform.
5. Waits for the CloudFront distribution to finish deploying.
6. Verifies that the S3 bucket contains no object versions or delete markers.
7. Deletes AWS Backup recovery points after confirmation.
8. Generates a Terraform destruction plan.
9. Destroys the infrastructure after confirmation.
10. Captures post-deletion evidence.

### Make the Scripts Executable

```bash
chmod +x ../infrastructure_scripts/*.sh
```

### Execute the Infrastructure Deletion Script

```bash
../infrastructure_scripts/infrastructure_deletion.sh
```

### Important Considerations

- S3 object versions and delete markers must be removed before destroying the bucket.
- CloudFront must be disabled before its distribution can be deleted.
- AWS Backup recovery points must be removed before deleting the backup vault.
- Deleting backup recovery points is irreversible.
- The Terraform destruction plan must be reviewed before proceeding.
- The deletion script uses resource IDs from the current lab deployment. These must be updated before using the script against a new deployment.

---

## Redeploying the Infrastructure

The infrastructure deletion process does not remove the Terraform source files.

This allows the entire lab to be provisioned again without having to rewrite the infrastructure configuration.

Before redeploying, restore the CloudFront distribution configuration in `cloudfront.tf`:

```hcl
enabled = true
```

Then execute:

```bash
terraform init

terraform validate

terraform plan

terraform apply
```

New AWS resource IDs will be generated during the deployment.

---

## GitHub and Sensitive Files

The following files and directories are excluded from Git tracking:

- Terraform state files.
- Terraform plan files.
- Terraform variable files.
- AWS credentials.
- Python virtual environments.
- Infrastructure evidence.
- Local diagnostic files.
- Logs and temporary files.

The Terraform source files, infrastructure scripts, documentation and dependency lock file remain available in the repository.

---

## Challenges and Learning Outcomes

Throughout this lab, I gained hands-on experience with:

- Designing private object storage using S3 and CloudFront.
- Understanding the difference between public access and controlled origin access.
- Managing object versions and storage lifecycle transitions.
- Uploading objects securely using presigned URLs.
- Implementing shared file storage across multiple Availability Zones.
- Accessing EC2 instances without opening inbound SSH ports.
- Configuring automated and on-demand backups.
- Managing AWS infrastructure through Terraform.
- Handling resource dependencies during infrastructure destruction.
- Preserving infrastructure evidence before resource deletion.
- Reducing unnecessary AWS costs by cleaning up provisioned resources.

---

## Conclusion

The main objective of this lab was to understand how different AWS storage services work together within a single infrastructure.

Rather than provisioning individual services and testing them separately, I integrated S3, CloudFront, EFS, EC2 and AWS Backup into one Terraform-managed infrastructure.

The lab also covers the complete infrastructure lifecycle, from provisioning and verification to evidence collection and destruction.

The Terraform configuration and infrastructure scripts have been retained so that the lab can be reproduced whenever required.

---

**Part of the AntonX PSEB DevOps Cohort — Batch 2.**
