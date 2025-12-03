#!/bin/bash
set -e

echo "Bootstrapping environment variables from SSM..."

# Install dependencies
yum install -y awscli jq

# Function to fetch SecureString or String
get_param () {
  aws ssm get-parameter \
    --name "$1" \
    --with-decryption \
    --query "Parameter.Value" \
    --output text \
    --region ${AWS_REGION}
}

# Fetch all params
CUSTOM_BUCKET=$(get_param "${custom_bucket}")
DB_TABLE=$(get_param "${db_table}")
DB_HOST=$(get_param "${db_host}")
DB_USER=$(get_param "${db_user}")
DB_PASS=$(get_param "${db_pass}")
S3_DATABASE=$(get_param "${s3_database}")
K8S_ENDPOINT=$(get_param "${k8s_endpoint}")

# Write to /etc/environment (global env vars)
cat <<EOF >> /etc/environment
CUSTOM_BUCKET=${CUSTOM_BUCKET}
DB_TABLE=${DB_TABLE}
DB_HOST=${DB_HOST}
DB_USER=${DB_USER}
DB_PASS=${DB_PASS}
S3_DATABASE=${S3_DATABASE}
K8S_ENDPOINT=${K8S_ENDPOINT}
EOF

echo "Environment variables initialized."
