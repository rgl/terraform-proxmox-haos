# see https://registry.terraform.io/providers/bpg/proxmox/0.125.2/docs/resources/virtual_environment_file
resource "proxmox_virtual_environment_file" "haos" {
  node_name    = var.proxmox_pve_node_name
  datastore_id = "local"
  content_type = "iso"
  source_file {
    path      = "tmp/haos/haos-${var.haos_version}.qcow2"
    file_name = "haos-${var.haos_version}.img"
  }
}

# see https://registry.terraform.io/providers/bpg/proxmox/0.125.2/docs/resources/virtual_environment_vm
resource "proxmox_virtual_environment_vm" "haos" {
  name            = "${var.prefix}-haos"
  node_name       = var.proxmox_pve_node_name
  tags            = sort(["haos", "example", "terraform"])
  stop_on_destroy = true
  bios            = "ovmf"
  machine         = "q35"
  scsi_hardware   = "virtio-scsi-single"
  operating_system {
    type = "l26"
  }
  cpu {
    type  = "host"
    cores = 4
  }
  memory {
    dedicated = 4 * 1024
  }
  vga {
    type = "qxl"
  }
  network_device {
    bridge = "vmbr0"
  }
  rng {
    source = "/dev/urandom"
  }
  tpm_state {
    version = "v2.0"
  }
  efi_disk {
    datastore_id = "local-lvm"
    file_format  = "raw"
    type         = "4m"
  }
  disk {
    datastore_id = "local-lvm"
    interface    = "scsi0"
    iothread     = true
    ssd          = true
    discard      = "on"
    size         = 32
    file_format  = "raw"
    file_id      = proxmox_virtual_environment_file.haos.id
  }
  agent {
    enabled = true
    trim    = true
  }
}
