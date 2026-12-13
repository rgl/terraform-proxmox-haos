variable "proxmox_pve_node_username" {
  type    = string
  default = "vagrant"
}

variable "proxmox_pve_node_name" {
  type    = string
  default = "pve"
}

variable "proxmox_pve_node_address" {
  type = string
}

# see https://github.com/home-assistant/operating-system/releases
variable "haos_version" {
  type = string
  # renovate: datasource=github-releases depName=home-assistant/operating-system
  default = "18.4"
  validation {
    condition     = can(regex("^\\d+", var.haos_version))
    error_message = "Must be a version number."
  }
}

variable "prefix" {
  type    = string
  default = "haos-example"
}

variable "ha_username" {
  type    = string
  default = "vagrant"
}

variable "ha_password" {
  type      = string
  default   = "vagrant"
  sensitive = true
}
