
output "instance_id" {
  description = "Created EC2 instance ID"
  value       = aws_instance.server.id
}

output "instance_public_ip" {
  description = "EC2 public IPv4 address"
  value       = aws_instance.server.public_ip
}

output "instance_public_dns" {
  description = "EC2 public DNS"
  value       = aws_instance.server.public_dns
}

output "security_group_id" {
  description = "Created security group ID"
  value       = aws_security_group.server_sg.id
}

output "ssh_command" {
  description = "SSH connection command"
  value       = "ssh -i app.pem ec2-user@${aws_instance.server.public_ip}"
}
