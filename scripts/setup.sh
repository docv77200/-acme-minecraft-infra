#!/bin/bash
# Setup script for initial configuration

set -e

echo "=========================================="
echo "Acme Corp Minecraft Server Setup"
echo "=========================================="
echo ""

# Check if required tools are installed
check_command() {
    if ! command -v $1 &> /dev/null; then
        echo "ERROR: $1 is not installed. Please install it first."
        exit 1
    fi
}

echo "Checking required tools..."
check_command terraform
check_command ansible
check_command aws
check_command nmap

echo "[OK] All required tools are installed"
echo ""

# Check AWS credentials
echo "Checking AWS credentials..."
if ! aws sts get-caller-identity &> /dev/null; then
    echo "ERROR: AWS credentials not configured properly"
    echo "Please run: aws configure"
    exit 1
fi
echo "[OK] AWS credentials configured"
echo ""

# Check for terraform.tfvars
if [ ! -f terraform/terraform.tfvars ]; then
    echo "WARNING: terraform/terraform.tfvars not found"
    echo "Please copy terraform/terraform.tfvars.example to terraform/terraform.tfvars"
    echo "and fill in your values"
    exit 1
fi

echo "[OK] Configuration files ready"
echo ""
echo "Setup complete! You can now run:"
echo "  ./scripts/deploy.sh"
