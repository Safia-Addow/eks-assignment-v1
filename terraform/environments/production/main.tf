terraform {
  backend "s3" {
    bucket       = "eks-assignment-v1-terraform-state-940848997729"
    key          = "production/terraform.tfstate"
    region       = "eu-west-2"
    use_lockfile = true
  }

  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "eks-assignment-v1"
      Environment = "production"
      ManagedBy   = "Terraform"
    }
  }
}

module "vpc" {
  source = "../../modules/vpc"

  project_name = "eks-assignment-v1"
  environment  = "production"

  vpc_cidr = "10.0.0.0/16"

  availability_zones = [
    "eu-west-2a",
    "eu-west-2b"
  ]

  public_subnet_cidrs = [
    "10.0.1.0/24",
    "10.0.2.0/24"
  ]

  private_subnet_cidrs = [
    "10.0.11.0/24",
    "10.0.12.0/24"
  ]
}

module "ecr" {
  source = "../../modules/ecr"

  repository_name      = "eks-assignment-app"
  image_tag_mutability = "IMMUTABLE"
  scan_on_push         = true
  encryption_type      = "AES256"

  tags = {
    Project     = "eks-assignment-v1"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}

module "iam" {
  source = "../../modules/iam"

  project_name = "eks-assignment-v1"

  tags = {
    Project     = "eks-assignment-v1"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}

module "eks" {
  source = "../../modules/eks"

  project_name    = "eks-assignment-v1"
  cluster_name    = "eks-assignment-v1-production"
  cluster_version = "1.36"

  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids

  cluster_role_arn      = module.iam.eks_cluster_role_arn
  node_role_arn         = module.iam.eks_node_role_arn
  external_dns_role_arn = module.iam.external_dns_role_arn

  node_group_name = "production-nodes"
  instance_types  = ["t3.medium"]
  capacity_type   = "ON_DEMAND"

  desired_size = 2
  min_size     = 2
  max_size     = 4

  tags = {
    Project     = "eks-assignment-v1"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
  depends_on = [module.iam]


}
module "github_actions" {
  source = "../../modules/github-actions"

  project_name      = "eks-assignment-v1"
  github_repository = "Safia-Addow/eks/eks-assignment-v1"
  github_branch     = "master"
  aws_account_id    = "940848997729"
  aws_region        = var.aws_region

  tags = {
    Project     = "eks-assignment-v1"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}