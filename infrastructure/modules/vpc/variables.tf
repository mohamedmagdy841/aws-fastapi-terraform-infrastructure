variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for the public subnets, one per availability zone"
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for the private subnets, one per availability zone"
  type        = list(string)
}

variable "availability_zones" {
  description = "Availability zones used by the public and private subnets"
  type        = list(string)
}

variable "tags" {
  description = "Common tags"
  type        = map(string)
}