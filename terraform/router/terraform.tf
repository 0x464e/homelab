terraform {
  required_version = ">= 1.10.0"

  required_providers {
    proxmox = {
      source  = "registry.opentofu.org/bpg/proxmox"
      version = "0.125.1"
    }
  }
}

provider "proxmox" {
  endpoint  = var.proxmox_api_endpoint
  api_token = var.proxmox_api_token
  insecure  = true

  ssh {
    agent       = true
    username    = "root"
    root_ticket = true

    node {
      name    = "topton"
      address = "192.168.10.3"
    }
  }
}
