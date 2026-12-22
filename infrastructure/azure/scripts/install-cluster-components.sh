#!/usr/bin/env bash
set -Eeuo pipefail

CLUSTER_NAME="${1:?Cluster name is required}"
AWS_REGION="${AWS_REGION:-ap-south-1}"
LB_ROLE_ARN="${LB_ROLE_ARN:?LB_ROLE_ARN is required}"
CA_ROLE_ARN="${CA_ROLE_ARN:?CA_ROLE_ARN is required}"

helm repo add eks https://aws.github.io/eks-charts
helm repo update

helm upgrade --install aws-load-balancer-controller eks/aws-load-balancer-controller \
  --namespace kube-system \
  --set clusterName="${CLUSTER_NAME}" \
  --set region="${AWS_REGION}" \
  --set vpcId="$(aws eks describe-cluster --name "${CLUSTER_NAME}" --region "${AWS_REGION}" --query 'cluster.resourcesVpcConfig.vpcId' --output text)" \
  --set serviceAccount.create=true \
  --set serviceAccount.name=aws-load-balancer-controller \
  --set "serviceAccount.annotations.eks\\.amazonaws\\.com/role-arn=${LB_ROLE_ARN}"

helm upgrade --install cluster-autoscaler autoscaler/cluster-autoscaler \
  --repo https://kubernetes.github.io/autoscaler \
  --namespace kube-system \
  --set awsRegion="${AWS_REGION}" \
  --set autoDiscovery.clusterName="${CLUSTER_NAME}" \
  --set rbac.serviceAccount.create=true \
  --set rbac.serviceAccount.name=cluster-autoscaler \
  --set "rbac.serviceAccount.annotations.eks\\.amazonaws\\.com/role-arn=${CA_ROLE_ARN}"
