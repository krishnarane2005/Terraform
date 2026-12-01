variable "aws_region" {
  description = "AWS region in which to create the infrastructure."
  type        = string
  default     = "us-east-1"
}

variable "availability_zone" {
  description = "Availability zone used by the subnets and EC2 instances."
  type        = string
  default     = "us-east-1a"
}

variable "vpc_cidr" {
  description = "IPv4 CIDR range for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "IPv4 CIDR range for the public subnet."
  type        = string
  default     = "10.0.1.0/24"
}

variable "private_subnet_cidr" {
  description = "IPv4 CIDR range for the private subnet."
  type        = string
  default     = "10.0.2.0/24"
}

variable "public_instance_private_ip" {
  description = "Fixed private IPv4 address assigned to the public instance network interface."
  type        = string
  default     = "10.0.1.50"
}

variable "ami_id" {
  description = "EC2 AMI ID for the selected AWS region and instance architecture."
  type        = string
  default     = "ami-07ff62358b87c7116"
}

variable "production_instance_type" {
  description = "Instance type for the production EC2 instance."
  type        = string
  default     = "t3.micro"
}

variable "development_instance_one_type" {
  description = "Instance type for the first development EC2 instance."
  type        = string
  default     = "t3.small"
}

variable "development_instance_two_type" {
  description = "Instance type for the second development EC2 instance."
  type        = string
  default     = "t2.micro"
}

variable "ssh_public_key_path" {
  description = "Path to the SSH public key to register with AWS. A leading ~ is expanded."
  type        = string
  default     = "~/.ssh/ec2-terraform.pub"
}

variable "ssh_allowed_cidrs" {
  description = "CIDR ranges allowed to connect over SSH. Leave empty to disable inbound SSH."
  type        = list(string)
  default     = []
}

variable "common_tags" {
  description = "Tags applied to all supported AWS resources."
  type        = map(string)
  default = {
    ManagedBy = "Terraform"
    Project   = "terraform-details"
  }
}
