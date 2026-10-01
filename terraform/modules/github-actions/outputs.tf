output "oidc_provider_arn" {
  description = "ARN of the GitHub Actions OIDC provider"
  value       = aws_iam_openid_connect_provider.github.arn
}

output "oidc_provider_url" {
  description = "URL of the GitHub Actions OIDC provider"
  value       = aws_iam_openid_connect_provider.github.url
}

output "terraform_role_arn" {
  description = "ARN of the GitHub Actions Terraform role"
  value       = aws_iam_role.terraform.arn
}

output "terraform_role_name" {
  description = "Name of the GitHub Actions Terraform role"
  value       = aws_iam_role.terraform.name
}

output "ecr_role_arn" {
  description = "ARN of the GitHub Actions ECR role"
  value       = aws_iam_role.ecr.arn
}

output "ecr_role_name" {
  description = "Name of the GitHub Actions ECR role"
  value       = aws_iam_role.ecr.name
}