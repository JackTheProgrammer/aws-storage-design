
# --------------------------------------------------
# S3 Bucket
# --------------------------------------------------

resource "aws_s3_bucket" "assets" {
  # S3 bucket names must be globally unique.
  # bucket_prefix lets AWS/Terraform generate a unique suffix.

  bucket_prefix = "${var.project_name}-assets-"

  tags = {
    Name    = "${var.project_name}-assets"
    Purpose = "Static website assets"
  }
}

# --------------------------------------------------
# S3 Bucket Versioning
# --------------------------------------------------

resource "aws_s3_bucket_versioning" "assets" {
  bucket = aws_s3_bucket.assets.id

  versioning_configuration {
    status = "Enabled"
  }
}

# --------------------------------------------------
# Block Public Access
# --------------------------------------------------

resource "aws_s3_bucket_public_access_block" "assets" {
  bucket = aws_s3_bucket.assets.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# --------------------------------------------------
# Default Server-Side Encryption
# --------------------------------------------------

resource "aws_s3_bucket_server_side_encryption_configuration" "assets" {
  bucket = aws_s3_bucket.assets.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}


# --------------------------------------------------
# Static Website Object
# --------------------------------------------------

resource "aws_s3_object" "website" {
  bucket       = aws_s3_bucket.assets.id
  key          = "index.html"
  source       = "${path.module}/site/index.html"
  content_type = "text/html"

  etag = filemd5("${path.module}/site/index.html")
}
