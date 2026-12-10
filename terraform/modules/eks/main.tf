
resource "aws_eks_cluster" "this" {
  #checkov:skip=CKV_AWS_38:Public EKS endpoint required for GitHub-hosted runners with changing outbound IPs; authentication and EKS access controls remain enforced. Accepted risk for low-cost assignment.
  #checkov:skip=CKV_AWS_39:Public endpoint required by GitHub-hosted Argo CD deployment; private endpoint remains enabled.
  #checkov:skip=CKV_AWS_339:EKS 1.36 confirmed in STANDARD_SUPPORT in eu-west-2 via AWS CLI.
  #checkov:skip=CKV_AWS_58:EKS 1.36 automatically encrypts Kubernetes secrets at rest by default.
  name                      = var.cluster_name
  role_arn                  = var.cluster_role_arn
  version                   = var.cluster_version
  enabled_cluster_log_types = ["api", "audit", "authenticator", "controllerManager", "scheduler"]

  access_config {
    authentication_mode = "API_AND_CONFIG_MAP"
  }

  vpc_config {
    subnet_ids = var.private_subnet_ids

    endpoint_private_access = true
    endpoint_public_access  = true
  }

  tags = var.tags
}

resource "aws_eks_node_group" "this" {
  cluster_name    = aws_eks_cluster.this.name
  node_group_name = var.node_group_name
  node_role_arn   = var.node_role_arn
  subnet_ids      = var.private_subnet_ids

  instance_types = var.instance_types
  capacity_type  = var.capacity_type

  scaling_config {
    desired_size = var.desired_size
    min_size     = var.min_size
    max_size     = var.max_size
  }

  update_config {
    max_unavailable = 1
  }

  tags = var.tags
}
resource "aws_eks_pod_identity_association" "external_dns" {
  cluster_name    = aws_eks_cluster.this.name
  namespace       = "external-dns"
  service_account = "external-dns"
  role_arn        = var.external_dns_role_arn

  depends_on = [
    aws_eks_cluster.this
  ]
}
resource "aws_eks_addon" "pod_identity_agent" {
  cluster_name = aws_eks_cluster.this.name
  addon_name   = "eks-pod-identity-agent"

  depends_on = [
    aws_eks_cluster.this,
    aws_eks_node_group.this
  ]
}
resource "aws_eks_access_entry" "github_actions" {
  cluster_name  = aws_eks_cluster.this.name
  principal_arn = var.github_actions_role_arn
  type          = "STANDARD"
}

resource "aws_eks_access_policy_association" "github_actions" {
  cluster_name  = aws_eks_cluster.this.name
  principal_arn = aws_eks_access_entry.github_actions.principal_arn

  policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }
}
