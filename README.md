# Acme Corp Minecraft Server - Infrastructure as Code

![Infrastructure](https://img.shields.io/badge/IaC-Terraform-7B42BC?logo=terraform)
![Configuration](https://img.shields.io/badge/Config-Ansible-EE0000?logo=ansible)
![Cloud](https://img.shields.io/badge/Cloud-AWS-FF9900?logo=amazon-aws)
![Container](https://img.shields.io/badge/Container-Docker-2496ED?logo=docker)

Fully automated infrastructure provisioning and configuration for a production-ready Minecraft server on AWS.

## Background

### What We're Building

This project provides a complete Infrastructure as Code (IaC) solution to deploy a Minecraft server on AWS with the following features:

- **Automated provisioning** of AWS resources (VPC, EC2, networking, security groups)
- **Dockerized Minecraft server** for easy management and updates
- **Systemd service integration** for automatic restart on reboot
- **Proper shutdown handling** to prevent world corruption
- **Scalable architecture** using industry-standard tools

### How It Works

The deployment follows a three-stage pipeline:

1. **Infrastructure Provisioning (Terraform)**: Creates AWS resources including VPC, subnets, security groups, EC2 instance, and Elastic IP
2. **Server Configuration (Ansible)**: Installs Docker, configures systemd service, and deploys the Minecraft server container
3. **Service Management (systemd)**: Ensures the server starts on boot and shuts down gracefully

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                         AWS Cloud                            │
│                                                              │
│  ┌────────────────────────────────────────────────────────┐ │
│  │                    VPC (10.0.0.0/16)                   │ │
│  │                                                         │ │
│  │  ┌──────────────────────────────────────────────────┐  │ │
│  │  │         Public Subnet (10.0.1.0/24)              │  │ │
│  │  │                                                   │  │ │
│  │  │  ┌─────────────────────────────────────────┐     │  │ │
│  │  │  │   EC2 Instance (t3.medium)              │     │  │ │
│  │  │  │   - Amazon Linux 2023                   │     │  │ │
│  │  │  │   - Docker Engine                       │     │  │ │
│  │  │  │                                          │     │  │ │
│  │  │  │   ┌──────────────────────────────┐      │     │  │ │
│  │  │  │   │  Minecraft Container         │      │     │  │ │
│  │  │  │   │  - Port 25565                │      │     │  │ │
│  │  │  │   │  - Persistent Volume         │      │     │  │ │
│  │  │  │   │  - Systemd Managed           │      │     │  │ │
│  │  │  │   └──────────────────────────────┘      │     │  │ │
│  │  │  │                                          │     │  │ │
│  │  │  │   Elastic IP: X.X.X.X                   │     │  │ │
│  │  │  └─────────────────────────────────────────┘     │  │ │
│  │  │                                                   │  │ │
│  │  └──────────────────────────────────────────────────┘  │ │
│  │                                                         │ │
│  │  ┌──────────────────────────────────────────────────┐  │ │
│  │  │         Internet Gateway                         │  │ │
│  │  └──────────────────────────────────────────────────┘  │ │
│  │                                                         │ │
│  │  Security Group:                                        │ │
│  │  - Port 22 (SSH)                                        │ │
│  │  - Port 25565 (Minecraft)                               │ │
│  │  - Port 25575 (RCON)                                    │ │
│  └─────────────────────────────────────────────────────────┘ │
│                                                              │
└─────────────────────────────────────────────────────────────┘
                            │
                            ▼
                    ┌───────────────┐
                    │   Players     │
                    │   Connect     │
                    │   X.X.X.X     │
                    └───────────────┘
```

## Requirements

### Tools & Software

The following tools must be installed on your local machine:

| Tool | Version | Purpose | Installation |
|------|---------|---------|--------------|
| **Terraform** | >= 1.0 | Infrastructure provisioning | [Download](https://www.terraform.io/downloads) |
| **Ansible** | >= 2.9 | Server configuration | [Download](https://docs.ansible.com/ansible/latest/installation_guide/intro_installation.html) |
| **AWS CLI** | >= 2.0 | AWS authentication | [Download](https://aws.amazon.com/cli/) |
| **nmap** | Latest | Server verification | `brew install nmap` (macOS) or `apt install nmap` (Linux) |

### AWS Requirements

1. **AWS Account**: Active AWS account (AWS Learner Lab or personal account)
2. **AWS Credentials**: Configured using `aws configure` or environment variables
3. **SSH Key Pair**: Must exist in your AWS region
   - Create one in AWS Console: EC2 → Key Pairs → Create Key Pair
   - Download the `.pem` file and store securely
4. **IAM Permissions**: Your AWS user/role needs:
   - EC2 full access
   - VPC full access
   - Ability to create security groups, elastic IPs, etc.

### Configuration Files

Before running, you must create:

1. **terraform/terraform.tfvars** (from `terraform.tfvars.example`)
2. **ansible/inventory.ini** (automatically updated by deploy script)
3. **~/.ssh/your-key.pem** (SSH private key from AWS)

## Project Structure

```
acme-minecraft-infra/
├── README.md                          # This file
├── .gitignore                         # Git ignore patterns
├── terraform/                         # Infrastructure as Code
│   ├── main.tf                        # Main Terraform configuration
│   ├── variables.tf                   # Input variables
│   ├── outputs.tf                     # Output values
│   └── terraform.tfvars.example       # Example configuration
├── ansible/                           # Configuration management
│   ├── ansible.cfg                    # Ansible configuration
│   ├── playbook.yml                   # Main playbook
│   ├── inventory.ini.example          # Inventory template
│   └── templates/                     # Jinja2 templates
│       ├── minecraft.service.j2       # Systemd service file
│       └── minecraft.env.j2           # Environment variables
└── scripts/                           # Automation scripts
    ├── setup.sh                       # Pre-deployment checks
    ├── deploy.sh                      # Full deployment pipeline
    └── destroy.sh                     # Teardown infrastructure
```

## Pipeline Stages

### Stage 1: Infrastructure Provisioning (Terraform)

Terraform creates the following AWS resources:

- **VPC** with DNS support enabled
- **Internet Gateway** for public internet access
- **Public Subnet** in first available AZ
- **Route Table** with internet gateway route
- **Security Group** with ports 22, 25565, 25575
- **EC2 Instance** running Amazon Linux 2023
- **Elastic IP** for stable public address

### Stage 2: Configuration Management (Ansible)

Ansible configures the EC2 instance with:

- System package updates
- Docker installation and configuration
- Minecraft systemd service setup
- Docker container deployment
- Service enablement for auto-start

### Stage 3: Service Management (systemd)

The systemd service handles:

- **Automatic start** on system boot
- **Graceful shutdown** using RCON stop command
- **Container lifecycle** management
- **Restart policy** on failures

## Step-by-Step Tutorial

### Step 1: Clone and Configure

```bash
# Clone the repository
git clone <your-repo-url>
cd acme-minecraft-infra

# Configure Terraform variables
cp terraform/terraform.tfvars.example terraform/terraform.tfvars
nano terraform/terraform.tfvars
```

Edit `terraform/terraform.tfvars` with your values:

```hcl
aws_region       = "us-east-1"
instance_type    = "t3.medium"
key_name         = "my-aws-key"          # Your AWS key pair name
ssh_allowed_cidr = "123.45.67.89/32"     # Your IP address
project_name     = "acme-minecraft"
```

### Step 2: Configure AWS Credentials

For **AWS Learner Lab**:

```bash
# Copy credentials from AWS Details in Learner Lab
nano ~/.aws/credentials
```

Paste the credentials:

```ini
[default]
aws_access_key_id = YOUR_ACCESS_KEY
aws_secret_access_key = YOUR_SECRET_KEY
aws_session_token = YOUR_SESSION_TOKEN
```

For **Personal AWS Account**:

```bash
aws configure
```

### Step 3: Configure SSH Key

```bash
# Ensure your SSH key is in the right location
cp ~/Downloads/my-aws-key.pem ~/.ssh/
chmod 400 ~/.ssh/my-aws-key.pem

# Update Ansible config with your key path
nano ansible/ansible.cfg
# Change: private_key_file = ~/.ssh/your-key.pem
```

### Step 4: Run Pre-deployment Checks

```bash
./scripts/setup.sh
```

This validates:
- Required tools are installed
- AWS credentials are configured
- Configuration files exist

### Step 5: Deploy Infrastructure

```bash
./scripts/deploy.sh
```

This script will:
1. Initialize Terraform
2. Plan infrastructure changes
3. Prompt for confirmation
4. Provision AWS resources (~2-3 minutes)
5. Update Ansible inventory with server IP
6. Wait for instance to be ready
7. Run Ansible playbook (~3-5 minutes)
8. Display connection information

**Expected output:**

```
========================================
Deployment Complete!
========================================

Minecraft Server Address: 54.123.45.67:25565

To verify the server is running:
  nmap -sV -Pn -p T:25565 54.123.45.67
```

### Step 6: Verify Server

```bash
# Test with nmap (as required)
nmap -sV -Pn -p T:25565 <your-server-ip>
```

**Expected output:**

```
PORT      STATE SERVICE   VERSION
25565/tcp open  minecraft Minecraft 1.XX.X
```

### Step 7: Connect to Minecraft

1. Open Minecraft Java Edition
2. Click **Multiplayer** → **Add Server**
3. Enter server address: `<your-server-ip>:25565`
4. Click **Done** and **Join Server**

### Step 8: Manage the Server

```bash
# Check service status
ssh -i ~/.ssh/your-key.pem ec2-user@<server-ip> 'sudo systemctl status minecraft'

# View logs
ssh -i ~/.ssh/your-key.pem ec2-user@<server-ip> 'sudo journalctl -u minecraft -f'

# Restart server
ssh -i ~/.ssh/your-key.pem ec2-user@<server-ip> 'sudo systemctl restart minecraft'

# Stop server
ssh -i ~/.ssh/your-key.pem ec2-user@<server-ip> 'sudo systemctl stop minecraft'
```

### Step 9: Teardown (Optional)

When you're done:

```bash
./scripts/destroy.sh
```

## Key Features

### Proper Shutdown Handling

The previous sysadmin's server had shutdown issues. This implementation fixes that:

```systemd
# In minecraft.service
ExecStop=/usr/bin/docker exec minecraft-server rcon-cli stop
ExecStop=/usr/bin/docker stop -t 60 minecraft-server
```

- **Step 1**: Sends RCON `stop` command to Minecraft (graceful save)
- **Step 2**: Waits up to 60 seconds for container to stop
- **Result**: No world corruption on shutdown/reboot

### Auto-restart on Reboot

```systemd
[Service]
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

The service is enabled at boot and will automatically restart if it crashes.

### Security Best Practices

- **Restricted SSH**: Only your IP can SSH (configure `ssh_allowed_cidr`)
- **Minimal permissions**: Runs as ec2-user (not root)
- **Isolated networking**: Dedicated VPC and subnet
- **Stateful firewall**: AWS security groups

## Troubleshooting

### Issue: Terraform fails with "InvalidKeyPair.NotFound"

**Solution**: Ensure the key pair name in `terraform.tfvars` matches an existing key in AWS EC2.

### Issue: Ansible cannot connect

**Solution**:
1. Check security group allows SSH from your IP
2. Verify private key path in `ansible/ansible.cfg`
3. Ensure key permissions: `chmod 400 ~/.ssh/your-key.pem`

### Issue: Server not responding on port 25565

**Solution**:
1. Wait 2-3 minutes for server to fully start
2. Check logs: `ssh ec2-user@<ip> 'sudo journalctl -u minecraft -n 100'`
3. Verify security group allows port 25565 from 0.0.0.0/0

### Issue: AWS credentials expired (Learner Lab)

**Solution**: Learner Lab sessions expire after 4 hours. Click "Start Lab" again and update `~/.aws/credentials`.

## Customization

### Change Minecraft Version

Edit `ansible/playbook.yml`:

```yaml
vars:
  minecraft_version: "1.20.1"  # Specific version
```

### Increase Memory

Edit `ansible/playbook.yml`:

```yaml
vars:
  minecraft_memory: "4G"  # Increase to 4GB
```

Also update `instance_type` in `terraform/terraform.tfvars`:

```hcl
instance_type = "t3.large"  # 2 vCPU, 8GB RAM
```

### Change Server Type (Forge, Paper, etc.)

Edit `ansible/templates/minecraft.env.j2`:

```bash
TYPE=PAPER  # Options: VANILLA, FORGE, SPIGOT, PAPER, FABRIC
```

## Cost Estimation

**AWS Costs** (us-east-1, as of 2024):
- **t3.medium**: ~$0.042/hour (~$30/month)
- **EBS gp3 20GB**: ~$1.60/month
- **Elastic IP**: Free while attached
- **Data transfer**: ~$0.09/GB outbound

**Estimated monthly cost**: ~$32-35 for 24/7 operation

**Cost saving tip**: Use AWS Learner Lab credits or schedule shutdown during off-hours.

## Resources & References

- [Terraform AWS Provider Documentation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [Ansible Documentation](https://docs.ansible.com/ansible/latest/index.html)
- [itzg/minecraft-server Docker Image](https://github.com/itzg/docker-minecraft-server)
- [systemd Service Unit Documentation](https://www.freedesktop.org/software/systemd/man/systemd.service.html)
- [AWS VPC Documentation](https://docs.aws.amazon.com/vpc/)
- [nmap Reference Guide](https://nmap.org/book/man.html)

## License

This project is provided as-is for educational purposes.

## Author

Built by the Acme Corp Infrastructure Team

---

**Note**: This is a production-ready, fully automated deployment. No manual AWS Console interaction required after initial setup! 🚀
