#!/usr/bin/env bash

set -euo pipefail
umask 077

# ==========================================
# AWS Storage Design - Infrastructure Deletion
# ==========================================

REGION="ap-southeast-2"
TIMESTAMP=$(date +%Y%m%d-%H%M%S)

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IAC_DIR="$ROOT_DIR/IaC"
EVIDENCE_DIR="$ROOT_DIR/evidence/deletion-$TIMESTAMP"

CLOUDFRONT_ID="E3LVIVL0MWX2Q0"
BUCKET="storage-design-assets-20261216233435294500000001"
BACKUP_VAULT="storage-design-daily-backup-vault"

mkdir -p "$EVIDENCE_DIR"

cd "$IAC_DIR"

# ==========================================
# Step 1: Verify AWS identity
# ==========================================

echo "[1/8] Verifying AWS identity"

aws sts get-caller-identity \
  --output json > "$EVIDENCE_DIR/aws-identity.json"

cat "$EVIDENCE_DIR/aws-identity.json"

ACCOUNT_ID=$(aws sts get-caller-identity \
  --query Account --output text)

if [[ "$ACCOUNT_ID" != "036033293082" ]]; then
  echo "ERROR: Unexpected AWS account."
  exit 1
fi

# ==========================================
# Step 2: Capture pre-deletion evidence
# ==========================================

echo "[2/8] Capturing pre-deletion evidence"

bash "$ROOT_DIR/infrastructure_scripts/pre_deletion_evidence_as_json.sh"

# ==========================================
# Step 3: Disable CloudFront distribution
# ==========================================

echo "[3/8] Disabling CloudFront distribution"

# Only modify the website distribution resource.
sed -i '/^resource "aws_cloudfront_distribution" "website"/,/^}/ {
  s/^\([[:space:]]*enabled[[:space:]]*=[[:space:]]*\)true/\1false/
}' cloudfront.tf

terraform fmt cloudfront.tf
terraform validate

# Apply the configuration change before destruction.
terraform plan \
  -target=aws_cloudfront_distribution.website \
  -out="$EVIDENCE_DIR/cloudfront-disable.tfplan"

terraform apply "$EVIDENCE_DIR/cloudfront-disable.tfplan"

echo "Waiting for CloudFront deployment..."

aws cloudfront wait distribution-deployed \
  --id "$CLOUDFRONT_ID"

aws cloudfront get-distribution \
  --id "$CLOUDFRONT_ID" \
  --output json > "$EVIDENCE_DIR/cloudfront-disabled.json"

# Verify that CloudFront is actually disabled.
ENABLED=$(aws cloudfront get-distribution \
  --id "$CLOUDFRONT_ID" \
  --query 'Distribution.DistributionConfig.Enabled' \
  --output text)

if [[ "$ENABLED" != "False" ]]; then
  echo "ERROR: CloudFront is still enabled."
  exit 1
fi

# ==========================================
# Step 4: Verify S3 bucket is empty
# ==========================================

echo "[4/8] Verifying S3 bucket is empty"

aws s3api list-object-versions \
  --bucket "$BUCKET" \
  --region "$REGION" \
  --output json > "$EVIDENCE_DIR/s3-versions.json"

VERSIONS=$(jq '.Versions | length' \
  "$EVIDENCE_DIR/s3-versions.json")

MARKERS=$(jq '.DeleteMarkers | length' \
  "$EVIDENCE_DIR/s3-versions.json")

if (( VERSIONS > 0 || MARKERS > 0 )); then
  echo "ERROR: S3 bucket still contains versions or delete markers."
  echo "Empty the bucket before running this script."
  exit 1
fi

echo "S3 bucket is empty."

# ==========================================
# Step 5: Delete AWS Backup recovery points
# ==========================================

echo "[5/8] Preparing AWS Backup cleanup"

aws backup list-recovery-points-by-backup-vault \
  --backup-vault-name "$BACKUP_VAULT" \
  --region "$REGION" \
  --output json > "$EVIDENCE_DIR/backup-recovery-points.json"

jq '.RecoveryPoints[]? |
  {RecoveryPointArn, ResourceArn, Status}' \
  "$EVIDENCE_DIR/backup-recovery-points.json"

echo
echo "WARNING: Recovery point deletion is permanent."

read -r -p "Type DELETE to continue: " CONFIRM

if [[ "$CONFIRM" != "DELETE" ]]; then
  echo "Deletion cancelled."
  exit 1
fi

mapfile -t RECOVERY_POINTS < <(
  jq -r '.RecoveryPoints[]?.RecoveryPointArn' \
    "$EVIDENCE_DIR/backup-recovery-points.json"
)

for ARN in "${RECOVERY_POINTS[@]}"; do

  echo "Deleting recovery point: $ARN"

  aws backup delete-recovery-point \
    --backup-vault-name "$BACKUP_VAULT" \
    --recovery-point-arn "$ARN" \
    --region "$REGION"

done

# Verify recovery points have been removed.
aws backup list-recovery-points-by-backup-vault \
  --backup-vault-name "$BACKUP_VAULT" \
  --region "$REGION" \
  --output json > "$EVIDENCE_DIR/backup-vault-after-cleanup.json"

REMAINING=$(jq '.RecoveryPoints | length' \
  "$EVIDENCE_DIR/backup-vault-after-cleanup.json")

if (( REMAINING > 0 )); then
  echo "Recovery points still exist. Check their status before continuing."
  exit 1
fi

# ==========================================
# Step 6: Generate Terraform destruction plan
# ==========================================

echo "[6/8] Generating Terraform destruction plan"

terraform plan -destroy \
  -out="$EVIDENCE_DIR/lab4-destroy.tfplan"

terraform show -json "$EVIDENCE_DIR/lab4-destroy.tfplan" \
  > "$EVIDENCE_DIR/lab4-destroy-plan.json"

# ==========================================
# Step 7: Destroy infrastructure
# ==========================================

echo "[7/8] Terraform destruction"

echo "Review the destruction plan above carefully."

read -r -p "Type DESTROY to destroy Lab 4 infrastructure: " CONFIRM

if [[ "$CONFIRM" != "DESTROY" ]]; then
  echo "Terraform destruction cancelled."
  exit 1
fi

terraform apply "$EVIDENCE_DIR/lab4-destroy.tfplan"

# ==========================================
# Step 8: Capture post-deletion evidence
# ==========================================

echo "[8/8] Capturing post-deletion evidence"

bash "$ROOT_DIR/infrastructure_scripts/post_deletion_evidence_as_json.sh"

terraform state list \
  > "$EVIDENCE_DIR/terraform-state-after.txt"

echo
echo "=========================================="
echo "Terraform destruction completed."
echo "Evidence saved to: $EVIDENCE_DIR"
echo "=========================================="
