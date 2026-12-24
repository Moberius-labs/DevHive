#!/usr/bin/env bash
# Installs Docker Engine and Docker Compose from the official Docker repository.
# Manual equivalent of the Ansible role "docker".
# Usage: sudo ./install_docker.sh
set -Eeuo pipefail

# Stop apt from asking questions during the installation.
export DEBIAN_FRONTEND=noninteractive

# Tools needed to download and verify the repository key.
apt-get update -y
apt-get install -y --no-install-recommends ca-certificates curl gnupg
# Register the repository key and address for the installed Debian version.
install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/debian/gpg | gpg --dearmor --batch --yes -o /etc/apt/keyrings/docker.gpg
printf 'deb [arch=%s signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/debian %s stable\n' \
  "$(dpkg --print-architecture)" "$(sed -n 's/^VERSION_CODENAME=//p' /etc/os-release)" \
  > /etc/apt/sources.list.d/docker.list
apt-get update -y
apt-get install -y --no-install-recommends docker-ce docker-ce-cli containerd.io docker-compose-plugin
# Start Docker now and every time the machine boots.
systemctl enable --now docker

# Let the vagrant account use Docker without sudo (from the next login).
if id vagrant >/dev/null 2>&1; then
  usermod -aG docker vagrant
fi
