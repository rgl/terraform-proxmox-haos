locals {
  ha_ip = proxmox_virtual_environment_vm.haos.ipv4_addresses[index(proxmox_virtual_environment_vm.haos.network_interface_names, "enp6s18")][0]
}

output "ip_address" {
  value = local.ha_ip
}
