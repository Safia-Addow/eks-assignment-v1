output "aws_region" {
  description = "AWS region used for the infrastructure"
  value       = var.aws_region
}
output "vpc_id" {
  description = "ID of the production VPC"
  value       = module.vpc.vpc_id
}

output "vpc_cidr" {
  description = "CIDR block of the production VPC"
  value       = module.vpc.vpc_cidr
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = module.vpc.private_subnet_ids
}

output "nat_gateway_ids" {
  description = "IDs of the NAT gateways"
  value       = module.vpc.nat_gateway_ids
}
output "eks_cluster_role_arn" {
  description = "ARN of the EKS cluster IAM role"
  value       = module.iam.eks_cluster_role_arn
}

output "eks_node_role_arn" {
  description = "ARN of the EKS worker node IAM role"
  value       = module.iam.eks_node_role_arn
}

output "external_dns_role_arn" {
  description = "ARN of the ExternalDNS IAM role"
  value       = module.iam.external_dns_role_arn
}