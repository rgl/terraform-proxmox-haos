#!/bin/bash
set -euo pipefail

# see https://github.com/home-assistant/operating-system/releases
# renovate: datasource=github-releases depName=home-assistant/operating-system
haos_version="18.4"

export CHECKPOINT_DISABLE='1'
export TF_LOG='DEBUG' # TRACE, DEBUG, INFO, WARN or ERROR.
export TF_LOG_PATH='terraform.log'

function step {
  echo "### $* ###"
}

function build_haos_image {
  # see https://github.com/home-assistant/operating-system/releases
  local img_archive_url="https://github.com/home-assistant/operating-system/releases/download/$haos_version/haos_ova-$haos_version.qcow2.xz"
  local img_archive_path="tmp/haos/haos-$haos_version.tmp.qcow2"
  local img_path="tmp/haos/haos-$haos_version.qcow2"
  if [ -r "$img_path" ]; then
    return
  fi
  step "downloading image $img_archive_url"
  rm -rf tmp/haos
  install -d tmp/haos
  wget -qO- "$img_archive_url" | xz -d >"$img_archive_path"
  qemu-img info "$img_archive_path"
  mv "$img_archive_path" "$img_path"
  cat >terraform.tfvars <<EOF
haos_version = "$haos_version"
EOF
}

function init {
  step 'build haos image'
  build_haos_image
  step 'terraform init'
  terraform init -lockfile=readonly
}

function plan {
  step 'terraform plan'
  terraform plan -out=tfplan
}

function apply {
  step 'terraform apply'
  terraform apply tfplan
}

function destroy {
  terraform destroy -auto-approve
}

case $1 in
  init)
    init
    ;;
  plan)
    plan
    ;;
  apply)
    apply
    ;;
  plan-apply)
    plan
    apply
    ;;
  destroy)
    destroy
    ;;
  *)
    echo $"Usage: $0 {init|plan|apply|plan-apply}"
    exit 1
    ;;
esac
