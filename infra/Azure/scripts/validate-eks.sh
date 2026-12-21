#!/usr/bin/env bash
set -Eeuo pipefail

CLUSTER_NAME="${1:?Cluster name is required}"
AWS_REGION="${AWS_REGION:-ap-south-1}"

echo "Verifying cluster: ${CLUSTER_NAME}"
aws eks describe-cluster \
  --name "${CLUSTER_NAME}" \
  --region "${AWS_REGION}" \
  --query 'cluster.{Name:name,Status:status,Version:version,Endpoint:endpoint}' \
  --output table

STATUS="$(aws eks describe-cluster --name "${CLUSTER_NAME}" --region "${AWS_REGION}" --query 'cluster.status' --output text)"
test "${STATUS}" = "ACTIVE"

echo "Verifying managed node group:"
NODE_GROUPS="$(aws eks list-nodegroups --cluster-name "${CLUSTER_NAME}" --region "${AWS_REGION}" --query 'nodegroups[]' --output text)"
test -n "${NODE_GROUPS}"
for NODE_GROUP in ${NODE_GROUPS}; do
  aws eks describe-nodegroup \
    --cluster-name "${CLUSTER_NAME}" \
    --nodegroup-name "${NODE_GROUP}" \
    --region "${AWS_REGION}" \
    --query 'nodegroup.{Name:nodegroupName,Status:status,Desired:scalingConfig.desiredSize,Ready:status}' \
    --output table
  NODE_STATUS="$(aws eks describe-nodegroup --cluster-name "${CLUSTER_NAME}" --nodegroup-name "${NODE_GROUP}" --region "${AWS_REGION}" --query 'nodegroup.status' --output text)"
  test "${NODE_STATUS}" = "ACTIVE"
done

kubectl wait --for=condition=Ready nodes --all --timeout=10m
kubectl get nodes -o wide
kubectl wait --for=condition=Ready pods --all -n kube-system --timeout=10m
kubectl get pods -n kube-system

kubectl get addons -n default >/dev/null 2>&1 || true
echo "EKS cluster and node health validation completed successfully."
