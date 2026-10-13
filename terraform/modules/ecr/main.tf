resource "aws_ecr_repository" "this" {
  #checkov:skip=CKV_AWS_136:Existing ECR repository uses AES256; changing encryption may require replacement and disrupt CI images.
  name                 = var.repository_name
  image_tag_mutability = var.image_tag_mutability

  image_scanning_configuration {
    scan_on_push = var.scan_on_push
  }

  encryption_configuration {
    encryption_type = var.encryption_type
  }

  tags = var.tags
}