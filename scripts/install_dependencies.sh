#!/bin/bash
set -e

echo "Installing Python dependencies..."

cd /opt/aws-devops-pgp

if [ -f "requirements.txt" ]; then
  pip3 install -r requirements.txt
else
  pip3 install flask pymysql boto3
fi

# Optional: create log directory or shared dir usage
mkdir -p /var/log/aws-devops-pgp
