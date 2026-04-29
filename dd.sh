#!/bin/bash
set -euo pipefail

# Step 0: Load environment variables
if [[ -f .env ]]; then
  set -a
  source .env
  set +a
else
  echo "❌ .env file not found!"
  exit 1
fi


# Step 2: Get Terraform outputs
echo "Step 2: Getting Terraform outputs..."
EFS_ID=$(terraform -chdir=terraform output -raw efs_id)
AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query "Account" --output text)
AWS_REGION=${AWS_REGION:-us-east-1}
export AWS_ACCOUNT_ID AWS_REGION EFS_ID

# Step 3: Configure kubectl for EKS
echo "Step 3: Configuring kubectl..."
aws eks update-kubeconfig --region "$AWS_REGION" --name workspace-cluster

echo "Step 8: Creating ClusterIssuer for cert-manager..."
AWS_HOSTED_ZONE_ID=$(aws route53 list-hosted-zones-by-name --dns-name "$DOMAIN" --query "HostedZones[0].Id" --output text | sed 's|/hostedzone/||')
echo "Hosted Zone ID for $DOMAIN is: $AWS_HOSTED_ZONE_ID"
export AWS_HOSTED_ZONE_ID AWS_REGION EFS_ID
envsubst < ./kubernetes/cert-manager/issuers/workspace-cluster-issuer.yaml > ./kubernetes/cert-manager/issuers/workspace-cluster-issuer-generated.yaml
kubectl apply -f ./kubernetes/cert-manager/issuers/workspace-cluster-issuer-generated.yaml

# Step 9: Build and push Docker image BEFORE deploying
echo "Step 9: Building and pushing Docker image..."
cd kubernetes/workspace_controller
aws ecr get-login-password --region "$AWS_REGION" | docker login --username AWS --password-stdin "${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"
docker buildx build --platform linux/amd64 -t workspace-controller .
docker tag workspace-controller:latest "${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/workspace-controller:latest"
aws ecr get-login-password --region ${AWS_REGION} | docker login --username AWS --password-stdin ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com
docker push "${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/workspace-controller:latest"
cd ../..



# Step 19: Set service account for EFS CSI Controller
echo "Step 19: Setting service account for EFS CSI Controller..."
kubectl set serviceaccount deployment/efs-csi-controller -n kube-system efs-csi-controller-sa
echo "Restarting EFS CSI Controller deployment..."
kubectl -n kube-system rollout restart deployment efs-csi-controller

# Step 20: Verify controller is running
echo "⏳ Step 20: Waiting for workspace controller to be ready..."
kubectl rollout status deployment/workspace-controller -n workspace-system --timeout=120s

# Step 21: Verify deployment status
echo "Step 21: Verifying deployment..."
kubectl get pods,svc,ingress -n workspace-system
echo "🎉 Deployment completed successfully!"
