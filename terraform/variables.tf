variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "us-east-1"
}

variable "instance_type" {
  description = "EC2 instance type for Minecraft server"
  type        = string
  default     = "t3.medium"
}

variable "minecraft_port" {
  description = "Port for Minecraft server"
  type        = number
  default     = 25565
}

variable "ssh_allowed_cidr" {
  description = "CIDR block allowed to SSH (use your IP/32 for security)"
  type        = string
  default     = "0.0.0.0/0"  # WARNING: Change this to your IP for production
}

variable "key_name" {
  description = "Name of the SSH key pair (must exist in AWS)"
  type        = string
}

variable "project_name" {
  description = "Project name for resource tagging"
  type        = string
  default     = "acme-minecraft"
}
