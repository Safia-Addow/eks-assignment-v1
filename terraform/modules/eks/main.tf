resource "aws_security_group" "cluster" {
  name        = "${var.project_name}-eks-cluster-sg"
  description = "Security group for the EKS control plane"
  vpc_id      = var.vpc_id

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-eks-cluster-sg"
    }
  )
}

resource "aws_security_group" "nodes" {
  name        = "${var.project_name}-eks-node-sg"
  description = "Security group for EKS worker nodes"
  vpc_id      = var.vpc_id

  tags = merge(
    var.tags,
    {
      Name = "${var.project_name}-eks-node-sg"
    }
  )
}

# EKS control plane -> worker nodes
# Kubelet API traffic
resource "aws_security_group_rule" "cluster_to_nodes_kubelet" {
  description              = "Allow EKS control plane to reach worker kubelets"
  type                     = "egress"
  security_group_id        = aws_security_group.cluster.id
  source_security_group_id = aws_security_group.nodes.id
  from_port                = 10250
  to_port                  = 10250
  protocol                 = "tcp"
}

# EKS control plane -> internet
# Required for webhooks/OIDC endpoints
resource "aws_security_group_rule" "cluster_to_internet_https" {
  description       = "Allow EKS control plane outbound HTTPS"
  type              = "egress"
  security_group_id = aws_security_group.cluster.id
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
}

# Worker nodes -> EKS control plane
# Kubernetes API server
resource "aws_security_group_rule" "nodes_to_cluster_api" {
  description              = "Allow worker nodes to reach Kubernetes API"
  type                     = "egress"
  security_group_id        = aws_security_group.nodes.id
  source_security_group_id = aws_security_group.cluster.id
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
}

# EKS control plane -> worker nodes
# Kubernetes API server access to kubelets
resource "aws_security_group_rule" "nodes_from_cluster_kubelet" {
  description              = "Allow control plane access to worker kubelets"
  type                     = "ingress"
  security_group_id        = aws_security_group.nodes.id
  source_security_group_id = aws_security_group.cluster.id
  from_port                = 10250
  to_port                  = 10250
  protocol                 = "tcp"
}

# Worker nodes -> EKS control plane
# Kubernetes API server
resource "aws_security_group_rule" "cluster_ingress_from_nodes" {
  description              = "Allow worker nodes to reach Kubernetes API"
  type                     = "ingress"
  security_group_id        = aws_security_group.cluster.id
  source_security_group_id = aws_security_group.nodes.id
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
}

# Worker node -> worker node communication
resource "aws_security_group_rule" "nodes_to_nodes" {
  description              = "Allow communication between worker nodes"
  type                     = "ingress"
  security_group_id        = aws_security_group.nodes.id
  source_security_group_id = aws_security_group.nodes.id
  from_port                = 0
  to_port                  = 65535
  protocol                 = "-1"
}

# Worker nodes -> internet
# Required for ECR, AWS APIs, updates, etc.
resource "aws_security_group_rule" "nodes_egress" {
  description       = "Allow worker nodes outbound internet access"
  type              = "egress"
  security_group_id = aws_security_group.nodes.id
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
}

resource "aws_eks_cluster" "this" {
  name     = var.cluster_name
  role_arn = var.cluster_role_arn
  version  = var.cluster_version

  access_config {
    authentication_mode = "API_AND_CONFIG_MAP"
  }

  vpc_config {
    subnet_ids              = var.private_subnet_ids
    security_group_ids      = [aws_security_group.cluster.id]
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
