#!/bin/bash
set -euo pipefail

# Load environment variables from .env if it exists
if [[ -f .env ]]; then
    set -a
    source .env
    set +a
fi

# Set AWS variables
export AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query "Account" --output text)
export AWS_REGION=${AWS_REGION:-us-east-1}

echo "Using AWS Account: $AWS_ACCOUNT_ID"
echo "Using AWS Region: $AWS_REGION"

# Login to ECR
echo "Logging into ECR..."
aws ecr get-login-password --region $AWS_REGION | docker login --username AWS --password-stdin "$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com"


# Apply Kubernetes configurations with environment variables
echo "Applying Kubernetes configurations..."
kubectl apply -f kubernetes/base/apps/workspace-ui.yaml

# Test the deployments
echo "Testing deployments..."
echo "Waiting for pods to be ready..."
kubectl wait --for=condition=ready pod -l app=workspace-ui -n workspace-system --timeout=60s
kubectl wait --for=condition=ready pod -l app=profile-ui -n workspace-system --timeout=60s

# Get deployment status
echo "Deployment completed! Status:"
kubectl get pods -n workspace-system
