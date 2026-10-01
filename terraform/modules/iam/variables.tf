variable "project_name" {
  description = "Project name used for IAM role naming"
  type        = string
  default     = "eks-assignment-v1"
}

variable "tags" {
  description = "Tags to apply to IAM resources"
  type        = map(string)
  default     = {}
}