resource "aws_ecr_repository" "this" {
  for_each = var.repositories

  name                 = each.key
  image_tag_mutability = "IMMUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "KMS"
    kms_key         = aws_kms_key.ecr.arn
  }

  tags = {
    Project     = "NexaBank"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "aws_kms_key" "ecr" {
  description             = "KMS key for NexaBank ECR repositories"
  deletion_window_in_days = 7
  enable_key_rotation     = true

  tags = {
    Project     = "NexaBank"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "aws_kms_alias" "ecr" {
  name          = "alias/nexabank-${var.environment}-ecr"
  target_key_id = aws_kms_key.ecr.key_id
}