#!/usr/bin/env bash
# Roadmap step 1: prepare a freshly installed Proxmox VE host.
#   - creates the isolated bridge used by the internal network;
#   - creates the API account and token used by Terraform.
# Proxmox VE itself is installed from its ISO image beforehand.
# Usage, as root on the Proxmox host: ./01-prepare-host.sh
# Variables: INTERNAL_BRIDGE (vmbr1), API_USER (terraform@pve), TOKEN_NAME (cloudlocal).
set -Eeuo pipefail

bridge="${INTERNAL_BRIDGE:-vmbr1}"
user="${API_USER:-terraform@pve}"
token="${TOKEN_NAME:-cloudlocal}"
node="$(hostname -s)"

command -v pveum >/dev/null || { echo "Run this script on a Proxmox VE host." >&2; exit 1; }

# A bridge without any physical port: only the router VM connects it to the outside.
if ip link show "$bridge" >/dev/null 2>&1; then
  echo "Bridge $bridge already exists."
else
  pvesh create "/nodes/$node/network" --iface "$bridge" --type bridge --autostart 1
  # Apply the pending network configuration.
  pvesh set "/nodes/$node/network"
fi

# Dedicated account, so that Terraform never uses the root password.
if ! pveum user list --output-format json | grep -q "\"$user\""; then
  pveum user add "$user" --comment "cloudlocal automation"
fi
pveum acl modify / --users "$user" --roles PVEAdmin

# The token secret is displayed only once, when the token is created.
if pveum user token list "$user" --output-format json | grep -q "\"$token\""; then
  echo "Token $user!$token already exists. Delete it to create a new one."
else
  pveum user token add "$user" "$token" --privsep 0
  echo "Put \"$user!$token=<value>\" in terraform.tfvars (api_token)."
fi
