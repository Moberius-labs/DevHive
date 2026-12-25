#!/usr/bin/env bash
# Roadmap step 2: build the Debian 13 cloud-init template that all VMs clone.
# The image checksum is verified, then the guest agent is installed in the image
# so that Proxmox and the restore test can talk to the VMs.
# Usage, as root on the Proxmox host: ./02-create-template.sh
# Variables: TEMPLATE_ID (9000), STORAGE (local-lvm), BRIDGE (vmbr1).
set -Eeuo pipefail

id="${TEMPLATE_ID:-9000}"
storage="${STORAGE:-local-lvm}"
bridge="${BRIDGE:-vmbr1}"
base="https://cloud.debian.org/images/cloud/trixie/latest"
image="debian-13-genericcloud-amd64.qcow2"

if qm status "$id" >/dev/null 2>&1; then
  echo "VM $id already exists. Destroy it to rebuild the template."
  exit 0
fi

# virt-customize comes from libguestfs-tools.
command -v virt-customize >/dev/null || { apt-get update; apt-get install -y libguestfs-tools; }

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
curl -fsSL "$base/$image" -o "$work/$image"
curl -fsSL "$base/SHA512SUMS" -o "$work/SHA512SUMS"
(cd "$work" && grep " $image\$" SHA512SUMS | sha512sum --check -)

# The machine ID is emptied so that each clone generates its own.
virt-customize -a "$work/$image" --install qemu-guest-agent --truncate /etc/machine-id

qm create "$id" --name debian13-cloudinit --memory 1024 --cores 1 --cpu host \
  --net0 "virtio,bridge=$bridge" --scsihw virtio-scsi-single --agent enabled=1 \
  --serial0 socket --vga serial0 --ostype l26
qm set "$id" --scsi0 "$storage:0,import-from=$work/$image,discard=on"
qm set "$id" --ide2 "$storage:cloudinit" --boot order=scsi0
qm template "$id"
echo "Template $id is ready."
