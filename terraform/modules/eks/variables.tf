variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
  default     = "eks-assignment-v1"
}

variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
  default     = "eks-assignment-v1-production"
}

variable "cluster_version" {
  description = "Kubernetes version for the EKS cluster"
  type        = string
  default     = "1.36"
}

variable "vpc_id" {
  description = "ID of the VPC where EKS will run"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for the EKS cluster and worker nodes"
  type        = list(string)
}

variable "cluster_role_arn" {
  description = "ARN of the IAM role used by the EKS control plane"
  type        = string
}

variable "node_role_arn" {
  description = "ARN of the IAM role used by EKS worker nodes"
  type        = string
}

variable "node_group_name" {
  description = "Name of the EKS managed node group"
  type        = string
  default     = "production-nodes"
}

variable "instance_types" {
  description = "EC2 instance types for the EKS nodes"
  type        = list(string)
  default     = ["t3.small"]
}

variable "capacity_type" {
  description = "EKS node group capacity type"
  type        = string
  default     = "ON_DEMAND"

  validation {
    condition = contains(
      ["ON_DEMAND", "SPOT"],
      var.capacity_type
    )

    error_message = "capacity_type must be ON_DEMAND or SPOT."
  }
}

variable "desired_size" {
  description = "Desired number of worker nodes"
  type        = number
  default     = 2
}

variable "min_size" {
  description = "Minimum number of worker nodes"
  type        = number
  default     = 2
}

variable "max_size" {
  description = "Maximum number of worker nodes"
  type        = number
  default     = 4
}

/*
variable "ssh_key_name" {
  description = "EC2 key pair name for node SSH access"
  type        = string
}*/


variable "tags" {
  description = "Tags to apply to EKS resources"
  type        = map(string)
  default     = {}
}

variable "external_dns_role_arn" {
  description = "ARN of the IAM role used by ExternalDNS"
  type        = string
}
variable "github_actions_role_arn" {
  description = "IAM role ARN used by GitHub Actions to deploy infrastructure and Argo CD"
  type        = string
}