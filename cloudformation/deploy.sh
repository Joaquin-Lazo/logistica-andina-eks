#!/usr/bin/env bash
# Deploys the whole VPC + ECR + EKS stack from one template.
# Run this the moment your Learner Lab session is active.
set -euo pipefail
cd "$(dirname "$0")"

STACK_NAME="logistica-andina-infra"
REGION="us-east-1"

echo "Looking up LabRole ARN to confirm it exists..."
aws iam get-role --role-name LabRole --query 'Role.Arn' --output text

aws cloudformation deploy \
  --template-file logistica-andina-infra.yaml \
  --stack-name "$STACK_NAME" \
  --region "$REGION" \
  --parameter-overrides \
      EksClusterRoleName=LabRole \
      EksNodeRoleName=LabRole \
      ClusterName=logistica-eks
# No --capabilities flag needed: this template only *references* LabRole
# by name, it never creates an AWS::IAM::Role resource itself.


echo
echo "=== Stack outputs ==="
aws cloudformation describe-stacks \
  --stack-name "$STACK_NAME" \
  --region "$REGION" \
  --query "Stacks[0].Outputs" \
  --output table

echo
echo "Point kubectl at the cluster with:"
aws cloudformation describe-stacks \
  --stack-name "$STACK_NAME" \
  --region "$REGION" \
  --query "Stacks[0].Outputs[?OutputKey=='UpdateKubeconfigCommand'].OutputValue" \
  --output text
