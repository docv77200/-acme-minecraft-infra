# Quick Start Guide

Get your Minecraft server running in under 10 minutes!

## Prerequisites Checklist

- [ ] Terraform installed
- [ ] Ansible installed
- [ ] AWS CLI installed
- [ ] AWS credentials configured
- [ ] SSH key pair created in AWS
- [ ] nmap installed

## Fast Track Deployment

```bash
# 1. Configure Terraform
cp terraform/terraform.tfvars.example terraform/terraform.tfvars
# Edit terraform/terraform.tfvars with your values

# 2. Set up AWS credentials
aws configure  # Or paste Learner Lab credentials to ~/.aws/credentials

# 3. Update Ansible config
# Edit ansible/ansible.cfg and set your SSH key path

# 4. Run setup validation
./scripts/setup.sh

# 5. Deploy everything
./scripts/deploy.sh

# 6. Verify
nmap -sV -Pn -p T:25565 <your-server-ip>
```

## Common Values

**terraform/terraform.tfvars**:
```hcl
aws_region       = "us-east-1"
instance_type    = "t3.medium"
key_name         = "your-key-name"
ssh_allowed_cidr = "YOUR.IP/32"
```

**ansible/ansible.cfg**:
```ini
private_key_file = ~/.ssh/your-key.pem
```

## What Gets Created

- VPC with public subnet
- EC2 instance (t3.medium)
- Security group (ports 22, 25565, 25575)
- Elastic IP
- Dockerized Minecraft server
- Auto-start systemd service

## Need Help?

See the full [README.md](README.md) for detailed instructions and troubleshooting.
