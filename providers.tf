# see https://github.com/hashicorp/terraform
terraform {
  required_version = "1.17.3"
  required_providers {
    # see https://registry.terraform.io/providers/bpg/proxmox
    # see https://github.com/bpg/terraform-provider-proxmox
    proxmox = {
      source  = "bpg/proxmox"
      version = "0.125.2"
    }
  }
}

provider "proxmox" {
  tmp_dir = "tmp"
  ssh {
    username = var.proxmox_pve_node_username
    node {
      name    = var.proxmox_pve_node_name
      address = var.proxmox_pve_node_address
    }
  }
}
