#!/bin/bash
set -e

echo "Validating aws-devops-pgp app..."

# ALB targets are hitting port 80 on the instance (you may adjust this)
curl -fsS http://localhost/ || {
  echo "Health check failed"
  exit 1
}

echo "Validation succeeded"
