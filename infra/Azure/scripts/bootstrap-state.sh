#!/usr/bin/env bash
set -Eeuo pipefail

ENVIRONMENT="${1:?Environment is required}"
AWS_REGION="${AWS_REGION:-ap-south-1}"
BUCKET="nexabank-terraform-state-${ENVIRONMENT}"

if [[ "${ENVIRONMENT}" != "dev" && "${ENVIRONMENT}" != "test" && "${ENVIRONMENT}" != "prod" ]]; then
  echo "Environment must be dev, test, or prod" >&2
  exit 1
fi

if ! aws s3api head-bucket --bucket "${BUCKET}" 2>/dev/null; then
  aws s3api create-bucket \
    --bucket "${BUCKET}" \
    --region "${AWS_REGION}" \
    --create-bucket-configuration LocationConstraint="${AWS_REGION}"
fi

aws s3api put-public-access-block \
  --bucket "${BUCKET}" \
  --public-access-block-configuration 'BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true'
aws s3api put-bucket-encryption \
  --bucket "${BUCKET}" \
  --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'
aws s3api put-bucket-versioning \
  --bucket "${BUCKET}" \
  --versioning-configuration Status=Enabled

echo "Bootstrapped encrypted and versioned state bucket: ${BUCKET}"
