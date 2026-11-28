variable "vpc_id" {
  description = "ID of the VPC the security group belongs to"
  type        = string
}

variable "environment" {
  description = "Environment name for resource tagging"
  type        = string
}
