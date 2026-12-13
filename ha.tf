# see https://developer.hashicorp.com/terraform/language/resources/terraform-data
resource "terraform_data" "ha_onboard" {
  triggers_replace = {
    haos_vm_id = proxmox_virtual_environment_vm.haos.id
  }

  provisioner "local-exec" {
    when = create
    environment = {
      HA_IP       = local.ha_ip
      HA_USERNAME = var.ha_username
      HA_PASSWORD = var.ha_password
    }
    interpreter = ["bash"]
    command     = "${path.module}/ha-onboard.sh"
  }
}
