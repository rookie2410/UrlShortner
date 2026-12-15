
resource "aws_security_group" "server_sg" {
  name        = "launch-wizard-2"
  description = "Security group for URL Shortener server"
  vpc_id      = var.vpc_id

  # Manage outbound access separately.
  egress = []

  tags = {
    Name = "launch-wizard-2"
  }
}

# SSH access - restricted to trusted IP
resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.server_sg.id

  description = "SSH access from trusted IP"
  cidr_ipv4   = var.ssh_cidr
  from_port   = 22
  to_port     = 22
  ip_protocol = "tcp"
}

# HTTP access
resource "aws_vpc_security_group_ingress_rule" "http" {
  security_group_id = aws_security_group.server_sg.id

  description = "HTTP public access"
  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 80
  to_port     = 80
  ip_protocol = "tcp"
}

# HTTPS access
resource "aws_vpc_security_group_ingress_rule" "https" {
  security_group_id = aws_security_group.server_sg.id

  description = "HTTPS public access"
  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 443
  to_port     = 443
  ip_protocol = "tcp"
}
# jenkins and app port access
resource "aws_vpc_security_group_ingress_rule" "jenkins" {
  security_group_id = aws_security_group.server_sg.id

  description = "Jenkins port access"
  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 8080
  to_port     = 8080
  ip_protocol = "tcp"
}



# Outbound internet access
resource "aws_vpc_security_group_egress_rule" "allow_all" {
  security_group_id = aws_security_group.server_sg.id

  description = "Allow outbound IPv4 traffic"
  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"
}
