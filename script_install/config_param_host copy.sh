#!/usr/bin/env bash
# Adds the VM names listed in config_param_host.sh to /etc/hosts.
# The Ansible role "common" already does this on the VMs. This script is for the
# other Linux machines on the private network.
# Usage: sudo bash "./config_param_host copy.sh"
set -Eeuo pipefail

list="$(dirname "$0")/config_param_host.sh"

# For each VM, replace the line with the same address. The script can be run again.
while read -r ip name; do
  [[ $ip == 192.168.47.* ]] || continue
  # The content is rewritten in place, because /etc/hosts cannot always be renamed.
  others=$(awk -v ip="$ip" '$1 != ip' /etc/hosts)
  printf '%s\n%-15s %s\n' "$others" "$ip" "$name" > /etc/hosts
done < "$list"

echo "The VM names have been saved in /etc/hosts."
