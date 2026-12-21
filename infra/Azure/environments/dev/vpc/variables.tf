variable "name" {
  description = "Name prefix for VPC resources."
  type        = string
}

variable "environment" {
  description = "Deployment environment."
  type        = string
}

variable "cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.10.0.0/16"
}

variable "az_count" {
  description = "Number of availability zones and public/private subnet pairs."
  type        = number
  default     = 2
}

variable "single_nat_gateway" {
  description = "Create one shared NAT gateway instead of one per availability zone."
  type        = bool
  default     = true
}
