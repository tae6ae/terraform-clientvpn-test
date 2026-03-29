variable "aws_region" {
  description = "AWS region"
  type        = "string"
  default     = "ap-northeast-2"
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = "string"
  default     = "10.0.0.0/16"
}

variable "subnet_cidr" {
  description = "Subnet CIDR block for VPN association"
  type        = "string"
  default     = "10.0.1.0/24"
}

variable "client_cidr_block" {
  description = "IP range for VPN clients"
  type        = "string"
  default     = "172.16.0.0/22"
}

variable "group_access_rules" {
  description = "Map of group IDs to their allowed CIDR blocks"
  type        = map(string)
  default     = {
    "group-it-admin" = "10.0.0.0/16"
    "group-dev"      = "10.0.1.0/24"
    "group-db-admin" = "10.0.2.0/24"
  }
}
