# DevOps Demo Application

This repository contains a simple Python web service and Kubernetes deployment manifests for the Senior DevOps Engineer home assignment.

## Directory Structure

- `app/`: Contains the Python Flask application, requirements, and Dockerfile
- `kubernetes/`: Contains Kubernetes deployment manifests
- `scripts/`: Contains build, push, and deployment scripts

## Setup and Deployment

### Prerequisites

- Docker installed and configured
- AWS CLI installed and configured with `cg-dev` profile
- kubectl installed
- Access to an EKS cluster (configured in your terraform project)

### Build and Push Docker Image

1. Edit `scripts/build-push.sh` and replace `YOUR_REGISTRY` with your Docker Hub username or ECR repository URL
2. Make the script executable: `chmod +x scripts/build-push.sh`
3. Run the script: `./scripts/build-push.sh`

### Deploy to Kubernetes

1. Edit `scripts/deploy.sh` and replace `YOUR_REGISTRY` with the same value used in the build script
2. Make the script executable: `chmod +x scripts/deploy.sh`
3. Run the script: `./scripts/deploy.sh`

### Verify Deployment

```bash
kubectl get pods -n demo-app
kubectl get svc -n demo-app
kubectl get ingress -n demo-app


