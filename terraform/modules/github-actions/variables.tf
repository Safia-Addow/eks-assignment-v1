variable "project_name" {
  description = "Project name used for IAM role naming"
  type        = string
  default     = "eks-assignment-v1"
}

variable "github_repository" {
  description = "GitHub repository in owner/repository format"
  type        = string
  default     = "codercohq/eks-assignment-v1"
}

variable "github_branch" {
  description = "GitHub branch allowed to assume the deployment roles"
  type        = string
  default     = "master"
}

variable "aws_account_id" {
  description = "AWS account ID used to scope AWS resources"
  type        = string
}

variable "aws_region" {
  description = "AWS region used by the infrastructure"
  type        = string
  default     = "eu-west-2"
}

variable "tags" {
  description = "Tags to apply to GitHub Actions IAM resources"
  type        = map(string)
  default     = {}
}