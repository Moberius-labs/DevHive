#!/usr/bin/env bash
# Entry point: the operator chooses the model, then its deployment runs.
#   vm   every guest is a virtual machine (cloudlocal/)
#   lxc  containers wherever possible (cloudlocal-lxc/)
# Usage: ./start.sh [vm|lxc] [step]
set -Eeuo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
choice="${1:-}"
if [[ -z $choice ]]; then
  echo "1) vm  : virtual machines only, better isolation"
  echo "2) lxc : containers wherever possible, less memory and disk"
  read -r -p "Your choice [1/2]: " choice
fi
case "$choice" in
  1 | vm) model=cloudlocal; other=cloudlocal-lxc ;;
  2 | lxc) model=cloudlocal-lxc; other=cloudlocal ;;
  *) echo "usage: $0 [vm|lxc] [step]" >&2; exit 2 ;;
esac

# Both models use the same addresses and IDs: only one can be deployed.
state="$root/$other/terraform/terraform.tfstate"
if [[ -f $state ]] && grep -q '"type": "proxmox_virtual_environment_' "$state"; then
  echo "The other model is already deployed. Destroy it first: see $other." >&2
  exit 1
fi
exec "$root/$model/scripts/deploy.sh" "${@:2}"
