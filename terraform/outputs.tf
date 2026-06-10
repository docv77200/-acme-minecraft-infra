output "instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.minecraft_server.id
}

output "instance_public_ip" {
  description = "Public IP address of the Minecraft server"
  value       = aws_eip.minecraft_eip.public_ip
}

output "instance_public_dns" {
  description = "Public DNS name of the instance"
  value       = aws_instance.minecraft_server.public_dns
}

output "minecraft_server_address" {
  description = "Minecraft server connection address"
  value       = "${aws_eip.minecraft_eip.public_ip}:${var.minecraft_port}"
}

output "ssh_connection_command" {
  description = "SSH command to connect to the instance"
  value       = "ssh -i <your-key.pem> ec2-user@${aws_eip.minecraft_eip.public_ip}"
}

output "nmap_test_command" {
  description = "nmap command to verify server is running"
  value       = "nmap -sV -Pn -p T:${var.minecraft_port} ${aws_eip.minecraft_eip.public_ip}"
}
