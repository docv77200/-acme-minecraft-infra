#!/bin/bash
# Destroy infrastructure script

set -e

echo "=========================================="
echo "DESTROYING Minecraft Infrastructure"
echo "=========================================="
echo ""
echo "WARNING: This will destroy all resources!"
echo ""

read -p "Are you sure you want to destroy everything? (yes/no): " response
if [ "$response" != "yes" ]; then
    echo "Destruction cancelled"
    exit 0
fi

cd "$(dirname "$0")/../terraform"

echo "Destroying infrastructure..."
terraform destroy

echo ""
echo "Infrastructure destroyed successfully"
