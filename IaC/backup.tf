
# --------------------------------------------------
# AWS BACKUP — IAM SERVICE ROLE
# --------------------------------------------------

resource "aws_iam_role" "backup" {
  name = "${var.project_name}-backup-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "backup.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name = "${var.project_name}-backup-role"
  }
}

# Allows AWS Backup to back up supported AWS resources.
resource "aws_iam_role_policy_attachment" "backup" {
  role       = aws_iam_role.backup.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
}

# --------------------------------------------------
# AWS BACKUP — BACKUP VAULT
# --------------------------------------------------

resource "aws_backup_vault" "daily" {
  name = "${var.project_name}-daily-backup-vault"

  tags = {
    Name = "${var.project_name}-daily-backup-vault"
  }
}

# --------------------------------------------------
# AWS BACKUP — DAILY BACKUP PLAN
# --------------------------------------------------

resource "aws_backup_plan" "daily" {
  name = "${var.project_name}-daily-backup-plan"

  rule {
    rule_name         = "daily-backup"
    target_vault_name = aws_backup_vault.daily.name
    schedule          = "cron(0 17 * * ? *)"

    lifecycle {
      delete_after = 7
    }
  }

  tags = {
    Name = "${var.project_name}-daily-backup-plan"
  }
}

# --------------------------------------------------
# AWS BACKUP — RESOURCE SELECTION
# --------------------------------------------------

resource "aws_backup_selection" "daily" {
  name         = "${var.project_name}-daily-backup-selection"
  plan_id      = aws_backup_plan.daily.id
  iam_role_arn = aws_iam_role.backup.arn

  selection_tag {
    type  = "STRINGEQUALS"
    key   = "Backup"
    value = "daily"
  }

  depends_on = [
    aws_iam_role_policy_attachment.backup
  ]
}
