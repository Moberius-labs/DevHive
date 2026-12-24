#!/usr/bin/env bash
# Installs the basic tools of a VM and prepares the VirtualBox shared folder.
# Vagrant no longer uses this script: the Ansible role "common" replaces it.
# Usage: sudo ./start.sh
set -Eeuo pipefail

# Stop apt from asking questions during the installation.
export DEBIAN_FRONTEND=noninteractive

# Print a message preceded by the script name.
log() { printf '[start] %s\n' "$*"; }

log "Updating package metadata"
apt-get update -y
apt-get install -y --no-install-recommends ca-certificates curl git vim tree net-tools wget unzip sudo

# Give vagrant access to the shared folders, if the guest additions are present.
if getent group vboxsf >/dev/null; then
  usermod -aG vboxsf vagrant 2>/dev/null || true
fi

# Make vagrant the owner of the shared folder, if it is mounted.
if [[ -d /media/sf_vagrant ]]; then
  chown -R vagrant:vagrant /media/sf_vagrant
fi

log "Base provisioning complete"