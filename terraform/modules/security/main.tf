# terraform/modules/security/main.tf

variable "project" {
  description = "Project name for resource tagging"
  type        = string
}

variable "environment" {
  description = "Environment name for resource tagging"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID for security groups"
  type        = string
}

# Security group for EKS nodes
resource "aws_security_group" "eks_nodes" {
  name        = "${var.project}-eks-nodes-sg"
  description = "Security group for EKS worker nodes"
  vpc_id      = var.vpc_id

  tags = {
    Name        = "${var.project}-eks-nodes-sg-${var.environment}"
    Environment = var.environment
    Project     = var.project
    ManagedBy   = "terraform"
  }
}

# Allow all outbound traffic
resource "aws_security_group_rule" "nodes_outbound" {
  security_group_id = aws_security_group.eks_nodes.id
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  description       = "Allow all outbound traffic"
}

# Allow nodes to communicate with each other
resource "aws_security_group_rule" "nodes_internal" {
  security_group_id        = aws_security_group.eks_nodes.id
  type                     = "ingress"
  from_port                = 0
  to_port                  = 65535
  protocol                 = "-1"
  source_security_group_id = aws_security_group.eks_nodes.id
  description              = "Allow nodes to communicate with each other"
}

# Allow worker Kubelets and pods to receive communication from the cluster control plane
resource "aws_security_group_rule" "nodes_cluster_inbound" {
  security_group_id        = aws_security_group.eks_nodes.id
  type                     = "ingress"
  from_port                = 1025
  to_port                  = 65535
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.eks_cluster.id
  description              = "Allow worker Kubelets and pods to receive communication from the cluster control plane"
}

# Security group for EKS cluster
resource "aws_security_group" "eks_cluster" {
  name        = "${var.project}-eks-cluster-sg"
  description = "Security group for EKS control plane"
  vpc_id      = var.vpc_id

  tags = {
    Name        = "${var.project}-eks-cluster-sg-${var.environment}"
    Environment = var.environment
    Project     = var.project
    ManagedBy   = "terraform"
  }
}

# Allow all outbound traffic
resource "aws_security_group_rule" "cluster_outbound" {
  security_group_id = aws_security_group.eks_cluster.id
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  description       = "Allow all outbound traffic"
}

# Allow nodes to communicate with the cluster API Server
resource "aws_security_group_rule" "cluster_nodes_inbound" {
  security_group_id        = aws_security_group.eks_cluster.id
  type                     = "ingress"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.eks_nodes.id
  description              = "Allow nodes to communicate with the cluster API Server"
}

# Security group for ALB/Ingress (if needed)
resource "aws_security_group" "alb" {
  name        = "${var.project}-alb-sg"
  description = "Security group for ALB/Ingress"
  vpc_id      = var.vpc_id

  tags = {
    Name        = "${var.project}-alb-sg-${var.environment}"
    Environment = var.environment
    Project     = var.project
    ManagedBy   = "terraform"
  }
}

# Allow incoming HTTP traffic
resource "aws_security_group_rule" "alb_http_inbound" {
  security_group_id = aws_security_group.alb.id
  type              = "ingress"
  from_port         = 80
  to_port           = 80
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  description       = "Allow incoming HTTP traffic"
}

# Allow incoming HTTPS traffic
resource "aws_security_group_rule" "alb_https_inbound" {
  security_group_id = aws_security_group.alb.id
  type              = "ingress"
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  description       = "Allow incoming HTTPS traffic"
}

# Allow all outbound traffic
resource "aws_security_group_rule" "alb_outbound" {
  security_group_id = aws_security_group.alb.id
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  description       = "Allow all outbound traffic"
}

output "eks_nodes_sg_id" {
  value = aws_security_group.eks_nodes.id
}

output "eks_cluster_sg_id" {
  value = aws_security_group.eks_cluster.id
}

output "alb_sg_id" {
  value = aws_security_group.alb.id
}
