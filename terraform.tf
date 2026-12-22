terraform {
  # Resource Manager supports no Terraform version later than 1.5.x.
  required_version = ">= 1.5.0"

  required_providers {
    cloudinit = {
      source  = "hashicorp/cloudinit"
      version = "~> 2.3"
    }
    oci = {
      source  = "oracle/oci"
      version = ">= 9.0.0, < 11.0.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "oci" {
  region = var.region
}
