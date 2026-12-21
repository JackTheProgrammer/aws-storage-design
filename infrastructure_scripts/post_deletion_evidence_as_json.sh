#!/usr/bin/env bash

set -euo pipefail
umask 077

# ==========================================
# AWS Storage Design - Post-deletion Evidence
# ==========================================

REGION="ap-southeast-2"
TIMESTAMP=$(date +%Y%m%d-%H%M%S)

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IAC_DIR="$ROOT_DIR/IaC"
EVIDENCE_DIR="$ROOT_DIR/evidence/post-deletion-$TIMESTAMP"

mkdir -p "$EVIDENCE_DIR"

cd "$IAC_DIR"

echo "[1/5] Capturing AWS identity"

aws sts get-caller-identity \
  --output json > "$EVIDENCE_DIR/aws-identity.json"

echo "[2/5] Capturing remaining Terraform resources"

terraform state list \
  > "$EVIDENCE_DIR/terraform-resource-list.txt"

echo "[3/5] Checking VPC deletion"

aws ec2 describe-vpcs \
  --filters "Name=vpc-id,Values=vpc-0c575890186515f6b" \
  --region "$REGION" \
  --output json > "$EVIDENCE_DIR/vpc-verification.json"

echo "[4/5] Checking CloudFront deletion"

aws cloudfront list-distributions \
  --query "DistributionList.Items[?Id=='E3LVIVL0MWX2Q0']" \
  --output json > "$EVIDENCE_DIR/cloudfront-verification.json"

echo "[5/5] Checking AWS Backup vault deletion"

aws backup list-backup-vaults \
  --region "$REGION" \
  --query "BackupVaultList[?BackupVaultName=='storage-design-daily-backup-vault']" \
  --output json > "$EVIDENCE_DIR/backup-vault-verification.json"

echo
echo "Post-deletion evidence captured."
echo "Evidence directory: $EVIDENCE_DIR"
echo "Review the JSON files to confirm resource deletion."
