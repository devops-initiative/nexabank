resource "aws_ecr_repository" "this" {
    for_each = var.repositories

    name = each.key
    image_tag_mutability = "IMMUTABLE"

    image_scanning_configuration {
        scan_on_push = true
    }

    encryption_configuration {
        encryption_type = "AES256"
    }

    tags = {
        Project = "NexaBank"
        Environment = var.environment
        ManagedBy = "Terraform"
    }
}