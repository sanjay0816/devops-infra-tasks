# terraform/main.tf

terraform {
  required_version = ">= 1.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.20"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.5"
    }
  }

  # Uncomment this to use S3 as a backend for remote state
  # backend "s3" {
  #   bucket  = "your-terraform-state-bucket"
  #   key     = "devops-assignment/terraform.tfstate"
  #   region  = "us-east-1"
  #   encrypt = true
  # }
}

provider "aws" {
  region = var.aws_region
  profile = "cg-dev"

  default_tags {
    tags = {
      Project     = var.project
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  }
}

# VPC Module
module "vpc" {
  source = "./modules/vpc"

  vpc_cidr          = var.vpc_cidr
  project           = var.project
  environment       = var.environment
  availability_zones = var.availability_zones
}

# Security Groups Module
module "security" {
  source = "./modules/security"

  project     = var.project
  environment = var.environment
  vpc_id      = module.vpc.vpc_id
}

# EKS Module
module "eks" {
  source = "./modules/eks"

  project               = var.project
  environment           = var.environment
  vpc_id                = module.vpc.vpc_id
  subnet_ids            = module.vpc.private_subnet_ids
  node_instance_type    = var.node_instance_type
  node_desired_capacity = var.node_desired_capacity
  node_min_size         = var.node_min_size
  node_max_size         = var.node_max_size
}

# S3 Bucket Module
module "s3" {
  source = "./modules/s3"

  project     = var.project
  environment = var.environment
  bucket_name = var.bucket_name
}

# Configure Kubernetes provider once EKS is up and running
provider "kubernetes" {
  host                   = module.eks.eks_cluster_endpoint
  cluster_ca_certificate = base64decode(module.eks.eks_cluster_certificate_authority)

  # Use exec method to retrieve authentication token
  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args = [
      "eks",
      "get-token",
      "--cluster-name",
      module.eks.eks_cluster_name
    ]
  }
}

# Output the kubeconfig command for later use
resource "local_file" "kubeconfig" {
  content = templatefile("${path.module}/templates/kubeconfig.tpl", {
    cluster_name      = module.eks.eks_cluster_name
    cluster_endpoint  = module.eks.eks_cluster_endpoint
    cluster_ca_data   = module.eks.eks_cluster_certificate_authority
    aws_region        = var.aws_region
  })
  filename = "${path.module}/kubeconfig"
}
