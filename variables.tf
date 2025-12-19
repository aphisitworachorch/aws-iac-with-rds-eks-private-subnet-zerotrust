variable "region" {
  description = "Region in which AWS Resources to be created"
  type        = string
  default     = "ap-southeast-1"
}

variable "environment" {
  description = "Environment Variable used as a prefix"
  type        = string
}

variable "owners" {
  description = "organization this Infrastructure belongs"
  type        = string
}

variable "project_name" {
  description = "Project Name"
  type        = string
}

variable "jumpbox_name" {
  description = "jumpbox name"
  type        = string
  default     = "jumpbox-dev"
}

variable "jumpbox_instance_type" {
  description = "jumpbox instance type"
  type        = string
  default     = "t3a.micro"
}

variable "jumpbox_security_group_name" {
  type    = string
  default = "dev-jumpbox-sg"
}

variable "keypair_name" {
  description = "Key pairs name"
  type        = string
}

variable "vpc_name" {
  description = "VPC name"
  type        = string
}

variable "vpc_cidr_block" {
  description = "VPC CIDR Block"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_vpc_cidr" {
  description = "Subnet VPC CIDR Block"
  type        = map(string)
  default = {
    "private-ap-southeast-1a" = "192.168.0.0/19"
    "private-ap-southeast-1b" = "192.168.32.0/19"
  }
}

variable "private_subnet_vpc_cidr" {
  description = "Subnet VPC CIDR Block"
  type        = map(string)
  default = {
    "public-ap-southeast-1a" = "192.168.64.0/19"
    "public-ap-southeast-1b" = "192.168.96.0/19"
  }
}

variable "eks_cluster_name" {
  type = string
}

variable "eks_node_group_name" {
  type = string
}

variable "worker_count" {
  type = number
}

variable "postgresql_db_name" {
  type = string
}

variable "postgresql_db_instance_type" {
  type = string
}

variable "postgresql_db_database_name" {
  type = string
}

variable "postgresql_db_username" {
  type = string
}

variable "postgresql_db_password" {
  type = string
}

variable "tg_api_key" {
  type = string
}

variable "tg_network" {
  type = string
}

variable "s3_bucket_name" {
  type = string
}
