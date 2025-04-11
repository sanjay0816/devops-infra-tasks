#!/bin/bash
set -e

# Configuration
IMAGE_NAME="demo-app"
DOCKER_REGISTRY="YOUR_REGISTRY"  # Use your Docker Hub username or ECR URL
TAG=$(git rev-parse --short HEAD 2>/dev/null || echo "latest")

# Build the Docker image
echo "Building Docker image ${IMAGE_NAME}:${TAG}..."
docker build -t ${IMAGE_NAME}:${TAG} ../app

# Tag the image with registry info
echo "Tagging image for registry ${DOCKER_REGISTRY}/${IMAGE_NAME}:${TAG}..."
docker tag ${IMAGE_NAME}:${TAG} ${DOCKER_REGISTRY}/${IMAGE_NAME}:${TAG}
docker tag ${IMAGE_NAME}:${TAG} ${DOCKER_REGISTRY}/${IMAGE_NAME}:latest

# Push to registry
echo "Pushing image to registry..."
docker push ${DOCKER_REGISTRY}/${IMAGE_NAME}:${TAG}
docker push ${DOCKER_REGISTRY}/${IMAGE_NAME}:latest

echo "Image pushed successfully: ${DOCKER_REGISTRY}/${IMAGE_NAME}:${TAG}"

# Output the image name for use in Kubernetes deployment
echo "Full image name: ${DOCKER_REGISTRY}/${IMAGE_NAME}:${TAG}"
