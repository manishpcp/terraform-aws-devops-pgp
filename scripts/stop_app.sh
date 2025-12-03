#!/bin/bash
set -e

echo "Stopping aws-devops-pgp service if running..."
if systemctl is-active --quiet aws-devops-pgp; then
  systemctl stop aws-devops-pgp
fi
