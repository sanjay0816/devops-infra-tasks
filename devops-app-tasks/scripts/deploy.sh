#!/bin/bash
set -e

# Configuration
DOCKER_REGISTRY="YOUR_REGISTRY"  # Same as in build-push script
IMAGE_NAME="demo-app"
TAG=$(git rev-parse --short HEAD 2>/dev/null || echo "latest")
KUBECONFIG_PATH="$HOME/.kube/config"  # Path to your kubeconfig file

# Ensure AWS CLI and kubectl are installed
command -v aws >/dev/null 2>&1 || { echo "AWS CLI is required but not installed. Aborting."; exit 1; }
command -v kubectl >/dev/null 2>&1 || { echo "kubectl is required but not installed. Aborting."; exit 1; }

# Update kubeconfig from your EKS cluster if needed
# Uncomment the following line if you need to update your kubeconfig
# aws eks update-kubeconfig --name your-cluster-name --region your-region --profile cg-dev

# Replace image placeholder in Kubernetes manifests
echo "Preparing Kubernetes manifests..."
sed -i "s|\${YOUR_DOCKER_REGISTRY}/demo-app:latest|${DOCKER_REGISTRY}/${IMAGE_NAME}:${TAG}|g" ../kubernetes/deployment.yaml

# Apply Kubernetes manifests
echo "Applying Kubernetes manifests..."
kubectl apply -f ../kubernetes/namespace.yaml
kubectl apply -f ../kubernetes/configmap.yaml
kubectl apply -f ../kubernetes/secret.yaml
kubectl apply -f ../kubernetes/deployment.yaml
kubectl apply -f ../kubernetes/service.yaml
kubectl apply -f ../kubernetes/ingress.yaml

# Wait for the deployment to be available
echo "Waiting for deployment to be ready..."
kubectl rollout status deployment/demo-app -n demo-app

# Get the Ingress URL
echo "Getting service information..."
kubectl get ingress demo-app-ingress -n demo-app

echo "Deployment completed successfully!"
