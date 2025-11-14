terraform {
  required_version = ">= 1.0.0"
}

provider "aws" {
  region = "us-east-1"
}

# Example security group with open ingress (misconfiguration)
resource "aws_security_group" "pipelineguardian" {
  name        = "pipelineguardian-demo-sg"
  description = "Security group for PipelineGuardian demo"

  # Allow SSH from anywhere (intentional misconfiguration)
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Wide open egress
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "pipelineguardian-demo"
  }
}

# Example S3 bucket without encryption (misconfiguration)
resource "aws_s3_bucket" "pipelineguardian" {
  bucket = "pipelineguardian-demo-bucket-${random_id.bucket_suffix.hex}"
  acl    = "public-read" # publicly accessible for demonstration

  versioning {
    enabled = true
  }
}

resource "random_id" "bucket_suffix" {
  byte_length = 4
}

