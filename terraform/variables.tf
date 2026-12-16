
variable "aws_region" {
  description = "AWS deployment region"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "uat"
}

# variable "vpc_id" {
#   description = "Existing AWS VPC ID"
#   type        = string
#   default     = "vpc-0212f604c29291b18"
# }

# variable "subnet_id" {
#   description = "Subnet ID inside the existing VPC"
#   type        = string
# }

variable "ami_id" {
  description = "EC2 AMI ID"
  type        = string
  default     = "ami-0bea84de378110048"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.medium"
}

# variable "key_name" {
#   description = "Existing EC2 key pair"
#   type        = string
#   default     = "app"
# }

# variable "ssh_cidr" {
#   description = "Trusted public IP allowed to access SSH"
#   type        = string

#   validation {
#     condition     = can(cidrhost(var.ssh_cidr, 0))
#     error_message = "Provide a valid IPv4 CIDR, for example 203.0.113.10/32."
#   }
# }

variable "root_volume_size" {
  description = "EC2 root EBS volume size in GB"
  type        = number
  default     = 30
}

variable "root_volume_encrypted" {
  description = "Whether to encrypt the root EBS volume"
  type        = bool
  default     = true
}
