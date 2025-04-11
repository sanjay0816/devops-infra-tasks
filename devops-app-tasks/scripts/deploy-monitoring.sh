#!/bin/bash
set -e

# Ensure AWS CLI and kubectl are installed
command -v aws >/dev/null 2>&1 || { echo "AWS CLI is required but not installed. Aborting."; exit 1; }
command -v kubectl >/dev/null 2>&1 || { echo "kubectl is required but not installed. Aborting."; exit 1; }

# Update kubeconfig from your EKS cluster if needed
# aws eks update-kubeconfig --name your-cluster-name --region your-region --profile cg-dev

echo "Deploying monitoring stack..."

# Create monitoring namespace
kubectl apply -f ../monitoring/namespace.yaml

# Deploy Prometheus
kubectl apply -f ../monitoring/prometheus-rbac.yaml
kubectl apply -f ../monitoring/prometheus-configmap.yaml
kubectl apply -f ../monitoring/prometheus-deployment.yaml
kubectl apply -f ../monitoring/prometheus-service.yaml

# Deploy Grafana
kubectl apply -f ../monitoring/grafana-deployment.yaml
kubectl apply -f ../monitoring/grafana-service.yaml
kubectl apply -f ../monitoring/grafana-ingress.yaml

# Wait for deployments to be ready
echo "Waiting for Prometheus to be ready..."
kubectl rollout status deployment/prometheus -n monitoring

echo "Waiting for Grafana to be ready..."
kubectl rollout status deployment/grafana -n monitoring

echo "Monitoring stack deployed successfully!"

# Port-forward instructions for local access
echo "To access Prometheus locally:"
echo "kubectl port-forward svc/prometheus-service 9090:9090 -n monitoring"

echo "To access Grafana locally:"
echo "kubectl port-forward svc/grafana-service 3000:3000 -n monitoring"

echo "Default Grafana credentials:"
echo "Username: admin"
echo "Password: admin"

# Get Ingress info
echo "Grafana should be accessible through the ALB Ingress:"
kubectl get ingress grafana-ingress -n monitoring
