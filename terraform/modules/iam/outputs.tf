output "eks_cluster_role_arn" {
  description = "ARN of the IAM role used by the EKS control plane"
  value       = aws_iam_role.eks_cluster.arn
}

output "eks_cluster_role_name" {
  description = "Name of the IAM role used by the EKS control plane"
  value       = aws_iam_role.eks_cluster.name
}

output "eks_node_role_arn" {
  description = "ARN of the IAM role used by EKS worker nodes"
  value       = aws_iam_role.eks_nodes.arn
}

output "eks_node_role_name" {
  description = "Name of the IAM role used by EKS worker nodes"
  value       = aws_iam_role.eks_nodes.name
}

output "external_dns_role_arn" {
  description = "ARN of the IAM role used by ExternalDNS"
  value       = aws_iam_role.external_dns.arn
}

