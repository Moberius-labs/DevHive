#!/usr/bin/env bash
# LXC variant, step 2: download the Debian 13 container template and set the
# kernel limits that containers cannot set themselves.
# Also run cloudlocal/proxmox/01 and 02: the router, storage and lab are VMs.
# Usage, as root on the Proxmox host: ./02-download-ct-template.sh
# Variable: TEMPLATE_STORAGE (local).
set -Eeuo pipefail

storage="${TEMPLATE_STORAGE:-local}"
command -v pveam >/dev/null || { echo "Run this script on a Proxmox VE host." >&2; exit 1; }

pveam update
# Take the most recent Debian 13 standard template.
template="$(pveam available --section system | awk '$2 ~ /^debian-13-standard_/ {print $2}' | sort -V | tail -n 1)"
[[ -n $template ]] || { echo "No Debian 13 template found." >&2; exit 1; }
pveam list "$storage" | grep -q "$template" || pveam download "$storage" "$template"

# SonarQube runs in a container and needs these limits of the host kernel.
printf 'vm.max_map_count=524288\nfs.file-max=131072\n' > /etc/sysctl.d/99-cloudlocal.conf
sysctl -p /etc/sysctl.d/99-cloudlocal.conf

echo "Put this in terraform.tfvars:"
echo "  ct_template_file_id = \"$storage:vztmpl/$template\""
