#!/usr/bin/env bash
# Mounts the NAS shares on first access, like the Ansible role "common".
# The "data" share is always mounted on /mnt/nas. The optional argument
# adds the working directory /home/vagrant/Devel.
# NAS address: variable NAS_ADDRESS (192.168.47.13 by default).
# Usage: sudo ./mount_nas.sh [dev|test]
set -Eeuo pipefail

# Stop apt from asking questions during the installation.
export DEBIAN_FRONTEND=noninteractive

nas="${NAS_ADDRESS:-192.168.47.13}"

# Reject any argument other than dev or test.
case "${1:-}" in
  "" | dev | test) ;;
  *) echo "usage: $0 [dev|test]" >&2; exit 2 ;;
esac

# Declare share $1 in directory $2, created for account $3 if needed.
# The old line in /etc/fstab is replaced, so the script can be run again.
mount_share() {
  local share="$1" path="$2" owner="$3"
  [[ -d "$path" ]] || install -d -o "$owner" -g "$owner" "$path"
  sed -i "\\#[[:space:]]${path}[[:space:]]#d" /etc/fstab
  printf '%s:/%s %s nfs4 x-systemd.automount,_netdev,nofail 0 0\n' "$nas" "$share" "$path" >> /etc/fstab
  systemctl daemon-reload
  systemctl start "$(systemd-escape --path --suffix=automount "$path")"
}

# NFS client, then mounting of the requested shares.
apt-get update -y
apt-get install -y --no-install-recommends nfs-common

mount_share data /mnt/nas root
if [[ -n "${1:-}" ]]; then
  mount_share "$1" /home/vagrant/Devel vagrant
fi
