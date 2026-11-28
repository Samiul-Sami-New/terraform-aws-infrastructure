variable "ami_id" {
  description = "AMI ID for the EC2 instance (keep pinned to avoid replacement)"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID to launch the instance in"
  type        = string
}

variable "security_group_id" {
  description = "Security group ID attached to the instance"
  type        = string
}

variable "environment" {
  description = "Environment name for resource tagging"
  type        = string
}
