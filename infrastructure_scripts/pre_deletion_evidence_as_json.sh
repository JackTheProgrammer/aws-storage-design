#!/usr/bin/env bash

set -euo pipefail
umask 077

# ==========================================
# AWS Storage Design - Pre-deletion Evidence
# ==========================================

REGION="ap-southeast-2"
TIMESTAMP=$(date +%Y%m%d-%H%M%S)

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IAC_DIR="$ROOT_DIR/IaC"
EVIDENCE_DIR="$ROOT_DIR/evidence/pre-deletion-$TIMESTAMP"

mkdir -p "$EVIDENCE_DIR"

cd "$IAC_DIR"

echo "[1/6] Capturing AWS identity"

aws sts get-caller-identity \
  --output json > "$EVIDENCE_DIR/aws-identity.json"

echo "[2/6] Capturing Terraform state"

terraform state pull \
  > "$EVIDENCE_DIR/terraform-state.json"

terraform show -json \
  > "$EVIDENCE_DIR/terraform-show.json"

terraform output -json \
  > "$EVIDENCE_DIR/terraform-outputs.json"

terraform state list \
  > "$EVIDENCE_DIR/terraform-resource-list.txt"

echo "[3/6] Capturing EC2 instances"

aws ec2 describe-instances \
  --filters "Name=vpc-id,Values=vpc-0c575890186515f6b" \
  --region "$REGION" \
  --output json > "$EVIDENCE_DIR/ec2-instances.json"

echo "[4/6] Capturing VPC infrastructure"

aws ec2 describe-vpcs \
  --vpc-ids vpc-0c575890186515f6b \
  --region "$REGION" \
  --output json > "$EVIDENCE_DIR/vpc.json"

aws ec2 describe-subnets \
  --filters "Name=vpc-id,Values=vpc-0c575890186515f6b" \
  --region "$REGION" \
  --output json > "$EVIDENCE_DIR/subnets.json"

aws ec2 describe-route-tables \
  --filters "Name=vpc-id,Values=vpc-0c575890186515f6b" \
  --region "$REGION" \
  --output json > "$EVIDENCE_DIR/route-tables.json"

aws ec2 describe-security-groups \
  --filters "Name=vpc-id,Values=vpc-0c575890186515f6b" \
  --region "$REGION" \
  --output json > "$EVIDENCE_DIR/security-groups.json"

echo "[5/6] Capturing storage configuration"

aws s3api get-bucket-versioning \
  --bucket storage-design-assets-20261216233435294500000001 \
  --region "$REGION" \
  --output json > "$EVIDENCE_DIR/s3-versioning.json"

aws s3api get-bucket-lifecycle-configuration \
  --bucket storage-design-assets-20261216233435294500000001 \
  --region "$REGION" \
  --output json > "$EVIDENCE_DIR/s3-lifecycle.json"

aws s3api list-object-versions \
  --bucket storage-design-assets-20261216233435294500000001 \
  --region "$REGION" \
  --output json > "$EVIDENCE_DIR/s3-object-versions.json"

aws cloudfront get-distribution \
  --id E3LVIVL0MWX2Q0 \
  --output json > "$EVIDENCE_DIR/cloudfront-distribution.json"

aws efs describe-file-systems \
  --region "$REGION" \
  --output json > "$EVIDENCE_DIR/efs-filesystems.json"

echo "[6/6] Capturing AWS Backup configuration"

aws backup get-backup-plan \
  --backup-plan-id fc2a0026-d152-49d9-9d2f-546a5f3f5d6e \
  --region "$REGION" \
  --output json > "$EVIDENCE_DIR/backup-plan.json"

aws backup describe-backup-vault \
  --backup-vault-name storage-design-daily-backup-vault \
  --region "$REGION" \
  --output json > "$EVIDENCE_DIR/backup-vault.json"

aws backup list-recovery-points-by-backup-vault \
  --backup-vault-name storage-design-daily-backup-vault \
  --region "$REGION" \
  --output json > "$EVIDENCE_DIR/backup-recovery-points.json"

echo
echo "Pre-deletion evidence captured successfully."
echo "Evidence directory: $EVIDENCE_DIR"
