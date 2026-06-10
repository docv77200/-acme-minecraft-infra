#!/bin/bash
# Main deployment script

set -e

echo "=========================================="
echo "Deploying Minecraft Infrastructure"
echo "=========================================="
echo ""

# Navigate to terraform directory
cd "$(dirname "$0")/../terraform"

echo "Step 1: Initializing Terraform..."
terraform init
echo ""

echo "Step 2: Planning infrastructure..."
terraform plan -out=tfplan
echo ""

read -p "Review the plan above. Continue with deployment? (yes/no): " response
if [ "$response" != "yes" ]; then
    echo "Deployment cancelled"
    exit 0
fi

echo "Step 3: Applying infrastructure..."
terraform apply tfplan
echo ""

echo "Step 4: Extracting server IP..."
SERVER_IP=$(terraform output -raw instance_public_ip)
echo "Server IP: $SERVER_IP"
echo ""

# Update Ansible inventory
cd ../ansible
if [ ! -f inventory.ini ]; then
    cp inventory.ini.example inventory.ini
fi
sed -i.bak "s/YOUR_SERVER_IP/$SERVER_IP/g" inventory.ini
echo "[OK] Updated Ansible inventory"
echo ""

echo "Step 5: Waiting for instance to be ready (60 seconds)..."
sleep 60
echo ""

echo "Step 6: Testing SSH connectivity..."
MAX_RETRIES=10
RETRY_COUNT=0
while [ $RETRY_COUNT -lt $MAX_RETRIES ]; do
    if ansible minecraft -m ping; then
        echo "[OK] SSH connection successful"
        break
    else
        RETRY_COUNT=$((RETRY_COUNT+1))
        echo "Retry $RETRY_COUNT/$MAX_RETRIES..."
        sleep 10
    fi
done

if [ $RETRY_COUNT -eq $MAX_RETRIES ]; then
    echo "ERROR: Could not connect to server"
    exit 1
fi
echo ""

echo "Step 7: Running Ansible playbook..."
ansible-playbook playbook.yml
echo ""

echo "=========================================="
echo "Deployment Complete!"
echo "=========================================="
echo ""
echo "Minecraft Server Address: $SERVER_IP:25565"
echo ""
echo "To verify the server is running:"
echo "  nmap -sV -Pn -p T:25565 $SERVER_IP"
echo ""
echo "To check server status:"
echo "  ssh ec2-user@$SERVER_IP 'sudo systemctl status minecraft'"
echo ""
