# Generate fresh RSA private/public key pair
resource "tls_private_key" "web" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# Save private key locally
resource "local_sensitive_file" "private_key" {
  content         = tls_private_key.web.private_key_pem
  filename        = "${path.module}/web-key.pem"
  file_permission = "0600"
}

# Upload public key to AWS
resource "aws_key_pair" "web" {
  key_name   = "web-key"
  public_key = tls_private_key.web.public_key_openssh
}

resource "aws_instance" "jenkins_server" {
  ami           = var.ami_id
  instance_type = var.instance_type
  key_name      = aws_key_pair.web.key_name

  # Network configuration
  associate_public_ip_address = true
  vpc_security_group_ids = [ aws_security_group.custom_sg.id ]

  # EC2 optimization
  ebs_optimized = true

  # Root EBS volume
  root_block_device {
    volume_size           = var.root_volume_size
    volume_type           = "gp3"
    iops                  = 3000
    throughput            = 125
    encrypted             = var.root_volume_encrypted
    delete_on_termination = true
  }

  # T3 unlimited CPU credits
  credit_specification {
    cpu_credits = "unlimited"
  }

  # Require IMDSv2
  metadata_options {
    http_endpoint               = "enabled"
    http_put_response_hop_limit = 2
    http_tokens                 = "required"
  }

  monitoring = true

  tags = {
    Name = "jenkins-server"
  }

  user_data = file("${path.module}/install_jenkinks.sh")
}



# app server resource creation

resource "aws_instance" "app_server" {
  ami           = var.ami_id
  instance_type = var.instance_type
  key_name      = aws_key_pair.web.key_name

  # Network configuration
  associate_public_ip_address = true
  vpc_security_group_ids = [ aws_security_group.custom_sg.id ]

  # EC2 optimization
  ebs_optimized = true

  # Root EBS volume
  root_block_device {
    volume_size           = var.root_volume_size
    volume_type           = "gp3"
    iops                  = 3000
    throughput            = 125
    encrypted             = var.root_volume_encrypted
    delete_on_termination = true
  }

  # T3 unlimited CPU credits
  credit_specification {
    cpu_credits = "unlimited"
  }

  # Require IMDSv2
  metadata_options {
    http_endpoint               = "enabled"
    http_put_response_hop_limit = 2
    http_tokens                 = "required"
  }

  monitoring = true

  tags = {
    Name = "app-server"
  }

  user_data = file("${path.module}/install_docker.sh")
}