# terraform/modules/s3/main.tf

variable "project" {
  description = "Project name for resource tagging"
  type        = string
}

variable "environment" {
  description = "Environment name for resource tagging"
  type        = string
}

variable "bucket_name" {
  description = "S3 bucket name"
  type        = string
  default     = ""
}

resource "aws_s3_bucket" "logs" {
  bucket = var.bucket_name != "" ? var.bucket_name : "${var.project}-logs-${var.environment}-${random_string.bucket_suffix.result}"

  tags = {
    Name        = "${var.project}-logs-bucket-${var.environment}"
    Environment = var.environment
    Project     = var.project
    ManagedBy   = "terraform"
  }
}

# Generate a random suffix for globally unique bucket name
resource "random_string" "bucket_suffix" {
  length  = 8
  special = false
  upper   = false
}

# Server-side encryption for the S3 bucket
resource "aws_s3_bucket_server_side_encryption_configuration" "logs" {
  bucket = aws_s3_bucket.logs.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Block public access for the S3 bucket
resource "aws_s3_bucket_public_access_block" "logs" {
  bucket                  = aws_s3_bucket.logs.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Bucket lifecycle configuration
resource "aws_s3_bucket_lifecycle_configuration" "logs" {
  bucket = aws_s3_bucket.logs.id

  rule {
    id     = "log-rotation"
    status = "Enabled"
    filter {
      prefix = "logs/"  # Adjust this path as needed
    }
    expiration {
      days = 90 # Logs expire after 90 days
    }
  }
}

output "bucket_id" {
  value = aws_s3_bucket.logs.id
}

output "bucket_arn" {
  value = aws_s3_bucket.logs.arn
}

output "bucket_name" {
  value = aws_s3_bucket.logs.bucket
}
