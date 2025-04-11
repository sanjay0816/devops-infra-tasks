# Jenkins CI/CD Pipeline Setup

This document explains how to set up the Jenkins pipeline for the demo application.

## Prerequisites

1. Jenkins server with the following plugins installed:
   - Pipeline
   - Git
   - Docker
   - Amazon ECR
   - AWS Credentials
   - Kubernetes CLI

2. Credentials configured in Jenkins:
   - `docker-hub-credentials`: Docker Hub username and password
   - `aws-credentials`: AWS access key and secret key for the `cg-dev` profile

3. Jenkins agent with the following tools installed:
   - Docker
   - kubectl
   - AWS CLI
   - Python and pip

## Jenkins Pipeline Setup

1. Create a new Pipeline job in Jenkins:
   - Go to Jenkins dashboard
   - Click "New Item"
   - Enter a name (e.g., "demo-app-pipeline")
   - Select "Pipeline" and click "OK"

2. In the Pipeline configuration:
   - Under "Pipeline", select "Pipeline script from SCM"
   - Set "SCM" to "Git"
   - Enter your repository URL
   - Set "Script Path" to "Jenkinsfile"
   - Click "Save"

3. Customize the Jenkinsfile:
   - Update `DOCKER_REGISTRY` with your Docker Hub username or ECR repository
   - Update `AWS_REGION` with your AWS region
   - Update `EKS_CLUSTER_NAME` with your EKS cluster name

## Running the Pipeline

You can run the pipeline manually by clicking "Build Now" or configure it to run automatically on code changes:

1. For automatic builds:
   - Go back to the pipeline configuration
   - In the "Build Triggers" section, select "Poll SCM"
   - Enter a schedule (e.g., `H/5 * * * *` for every 5 minutes)
   - Click "Save"

## Pipeline Workflow

The pipeline performs the following steps:

1. **Checkout**: Retrieves the code from the Git repository
2. **Build**: Builds the Docker image from the Dockerfile
3. **Test**: Runs tests on the application code
4. **Push**: Pushes the Docker image to the registry
5. **Deploy**: Updates Kubernetes manifests and applies them to the EKS cluster
6. **Verify**: Checks the deployment status

## Troubleshooting

- **Docker permission issues**: Ensure the Jenkins user has Docker permissions
- **AWS authentication issues**: Verify AWS credentials are correctly configured
- **Kubernetes access issues**: Ensure the kubeconfig is properly generated and the AWS user has the necessary permissions
