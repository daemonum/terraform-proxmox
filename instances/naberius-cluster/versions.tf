# Terraform and provider requirements plus S3 backend.
terraform {
  required_version = ">= 1.12.0"

  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.124.0"
    }
    sops = {
      source  = "carlpett/sops"
      version = "~> 1.4.1"
    }
  }

  # Remote state backend.
  backend "s3" {
    bucket = "terraform-states"
    key    = "naberius-cluster/terraform.tfstate"
    region = "us-east-1"

    # Custom S3-compatible endpoint.
    endpoints = {
      s3 = "http://unraid.local.daemonum.net:9000"
    }

    use_path_style              = true
    use_lockfile                = true
    skip_credentials_validation = true
    skip_region_validation      = true
    skip_metadata_api_check     = true
    skip_requesting_account_id  = true
  }
}
