
output "instance_id" {
  description = "Created EC2 instance ID"
  value       = aws_instance.jenkins_server.id
}

output "instance_public_ip" {
  description = "EC2 public IPv4 address"
  value       = aws_instance.jenkins_server.public_ip
}

output "instance_public_dns" {
  description = "EC2 public DNS"
  value       = aws_instance.jenkins_server.public_dns
}

output "security_group_id" {
  description = "Created security group ID"
  value       = aws_security_group.custom_sg.id
}

output "jenkins_ssh_command" {
  description = "SSH connection command"
  value       = "ssh -i web-key.pem ec2-user@${aws_instance.jenkins_server.public_ip}"
}

output "app_ssh_command" {
  description = "SSH connection command"
  value       = "ssh -i web-key.pem ec2-user@${aws_instance.app_server.public_ip}"
}


