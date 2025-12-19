# Configure the AWS Provider
provider "aws" {
  region = "ap-southeast-1"
}

provider "twingate" {
  api_token = var.tg_api_key
  network   = var.tg_network
}

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.27"
    }
    twingate = {
      source = "twingate/twingate"
    }
  }
  backend "s3" {
    bucket                      = "arsanandha-backup"
    key                         = "terraform.tfstate"
    region                      = "ap-southeast-1"
    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    skip_s3_checksum            = true
    use_path_style              = true
  }
}
