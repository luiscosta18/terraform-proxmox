terraform {
  required_version = ">= 1.13"

  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.127"
    }

    talos = {
      source  = "siderolabs/talos"
      version = "~> 0.12"
    }
  }
}
