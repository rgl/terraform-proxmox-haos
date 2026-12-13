# About

[![Lint](https://github.com/rgl/terraform-proxmox-haos/actions/workflows/lint.yml/badge.svg)](https://github.com/rgl/terraform-proxmox-haos/actions/workflows/lint.yml)

An example [Home Assistant Operating System (HAOS)](https://github.com/home-assistant/operating-system) running in a Proxmox QEMU/KVM Virtual Machine.

# Usage (Ubuntu 24.04 host)

Set your Proxmox details:

```bash
# see https://registry.terraform.io/providers/bpg/proxmox/latest/docs#argument-reference
# see environment variables at https://github.com/bpg/terraform-provider-proxmox/blob/v0.125.2/proxmoxtf/provider/provider.go#L52-L61
# NB this expects that the proxmox_pve_node_username user has passwordless ssh key authentication and sudo.
cat >secrets-proxmox.sh <<EOF
unset HTTPS_PROXY
#export HTTPS_PROXY='http://localhost:8080'
export TF_VAR_proxmox_pve_node_username='vagrant'
export TF_VAR_proxmox_pve_node_address='192.168.8.21'
export PROXMOX_VE_INSECURE='1'
export PROXMOX_VE_ENDPOINT="https://$TF_VAR_proxmox_pve_node_address:8006"
export PROXMOX_VE_USERNAME='root@pam'
export PROXMOX_VE_PASSWORD='vagrant'
EOF
source secrets-proxmox.sh
```

Build the HAOS image, and initialize terraform:

```bash
./do init
```

Create the infrastructure:

```bash
time ./do plan-apply
```

Open Home Assistant:

```bash
xdg-open "http://$(terraform output -raw ip_address)"
```

Destroy the infrastructure:

```bash
time ./do destroy
```

List this repository dependencies (and which have newer versions):

```bash
GITHUB_COM_TOKEN='YOUR_GITHUB_PERSONAL_TOKEN' ./renovate.sh
```
