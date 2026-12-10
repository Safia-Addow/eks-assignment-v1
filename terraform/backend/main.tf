terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "eu-west-2"
}

resource "aws_s3_bucket" "terraform_state" {
  #checkov:skip=CKV_AWS_18:Dedicated access-log bucket adds cost; S3 API access should be audited separately in production.
  #checkov:skip=CKV2_AWS_62:State bucket has no event consumer; notifications would not improve state confidentiality.
  #checkov:skip=CKV_AWS_144:Cross-region replication adds cost; state versioning is enabled; regional disaster recovery remains a risk.
  #checkov:skip=CKV_AWS_145:State uses S3-managed AES256 encryption; customer-managed KMS is outside this assignment budget.
  bucket = "eks-assignment-v1-terraform-state-940848997729"

  tags = {
    Name        = "eks-assignment-v1-terraform-state"
    Project     = "eks-assignment-v1"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}

# Block all public access to the Terraform state bucket.
resource "aws_s3_bucket_public_access_block" "terraform_state" {
  bucket                  = aws_s3_bucket.terraform_state.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Clean up incomplete uploads without deleting Terraform state versions.
resource "aws_s3_bucket_lifecycle_configuration" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  rule {
    id     = "abort-incomplete-multipart-uploads"
    status = "Enabled"

    filter {}

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}

resource "aws_dynamodb_table" "terraform_locks" {
  #checkov:skip=CKV_AWS_119:Terraform locking table uses AWS default encryption; customer-managed KMS is not required for this assignment.
  name         = "eks-assignment-v1-terraform-locks"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  point_in_time_recovery {
    enabled = true
  }

  attribute {
    name = "LockID"
    type = "S"
  }

  tags = {
    Name        = "eks-assignment-v1-terraform-locks"
    Project     = "eks-assignment-v1"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}