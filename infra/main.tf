# Deliberately insecure Terraform for IaC scanning testing.
# Contains multiple KICS-detectable misconfigurations.

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# CKV_AWS_18: S3 Bucket ACL Allows Read to Any Authenticated User
resource "aws_s3_bucket" "data" {
  bucket = "my-insecure-data-bucket"
  acl    = "public-read"

  tags = {
    Environment = "production"
  }
}

# CKV_AWS_19: S3 Bucket without encryption
resource "aws_s3_bucket" "logs" {
  bucket = "my-insecure-logs-bucket"
  # No server_side_encryption_configuration block
}

# CKV_AWS_20: S3 Bucket without access logging
# (No logging block on either bucket above)

# CKV_AWS_145: RDS without encryption
resource "aws_db_instance" "main" {
  identifier     = "mydb"
  engine         = "postgres"
  engine_version = "15.4"
  instance_class = "db.t3.micro"
  username       = "admin"
  password       = "hardcoded_password_123!"  # CKV_AWS_96: hardcoded password

  # No storage_encrypted = true
  publicly_accessible = true  # CKV_AWS_17: RDS publicly accessible

  skip_final_snapshot = true
}

# CKV_AWS_88: EC2 instance without IMDSv2
resource "aws_instance" "web" {
  ami           = "ami-0c55b159cbfafe1f0"
  instance_type = "t3.micro"

  # No metadata_options with http_tokens = "required"

  tags = {
    Name = "web-server"
  }
}

# CKV_AWS_79: Security group with unrestricted ingress
resource "aws_security_group" "allow_all" {
  name        = "allow-all"
  description = "Allow all traffic"

  ingress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]  # Open to the world
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# CKV_AWS_24: IAM policy with wildcard actions
resource "aws_iam_policy" "admin" {
  name = "admin-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "*"
        Resource = "*"
      }
    ]
  })
}
