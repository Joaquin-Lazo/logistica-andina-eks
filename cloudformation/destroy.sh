#!/usr/bin/env bash
# Tears down the entire stack: EKS cluster, node group (the EC2s),
# VPC, NAT gateway, and all 3 ECR repos. Run this the moment you have
# your screenshots.
set -euo pipefail
cd "$(dirname "$0")"

STACK_NAME="logistica-andina-infra"
REGION="us-east-1"

echo "Emptying ECR repos first (CloudFormation won't delete a repo with images in it)..."
for repo in logistica-frontend logistica-ventas logistica-despachos; do
  images=$(aws ecr list-images --repository-name "$repo" --region "$REGION" --query 'imageIds[*]' --output json 2>/dev/null || echo "[]")
  if [ "$images" != "[]" ]; then
    aws ecr batch-delete-image --repository-name "$repo" --region "$REGION" --image-ids "$images" >/dev/null
    echo "  emptied $repo"
  fi
done

aws cloudformation delete-stack --stack-name "$STACK_NAME" --region "$REGION"
echo "Delete initiated. Waiting for it to finish (this can take several minutes for EKS)..."
aws cloudformation wait stack-delete-complete --stack-name "$STACK_NAME" --region "$REGION"
echo "Stack deleted."
