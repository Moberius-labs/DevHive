#!/usr/bin/env bash
# Installs Java 21, Jenkins and Docker.
# The Ansible role "jenkins" installs Java and Jenkins, but not Docker.
# Usage: sudo ./install_p1jenkins.sh
set -Eeuo pipefail

# Stop apt from asking questions during the installation.
export DEBIAN_FRONTEND=noninteractive

apt-get update -y
apt-get install -y --no-install-recommends ca-certificates curl gnupg fontconfig

install -d -m 0755 /etc/apt/keyrings
# Java 21 comes from the Adoptium repository, because Debian 12 does not provide it.
curl -fsSL https://packages.adoptium.net/artifactory/api/gpg/key/public \
  -o /etc/apt/keyrings/adoptium.asc
printf 'deb [signed-by=/etc/apt/keyrings/adoptium.asc] https://packages.adoptium.net/artifactory/deb %s main\n' \
  "$(sed -n 's/^VERSION_CODENAME=//p' /etc/os-release)" \
  > /etc/apt/sources.list.d/adoptium.list
apt-get update -y
apt-get install -y --no-install-recommends temurin-21-jre

# Official Jenkins repository (stable versions).
curl -fsSL https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key \
  -o /etc/apt/keyrings/jenkins-2026.asc
printf 'deb [signed-by=/etc/apt/keyrings/jenkins-2026.asc] https://pkg.jenkins.io/debian-stable binary/\n' \
  > /etc/apt/sources.list.d/jenkins.list

apt-get update -y
apt-get install -y --no-install-recommends jenkins
systemctl enable --now jenkins

# Add the official Docker repository, then install Docker Engine and Docker Compose.
curl -fsSL https://download.docker.com/linux/debian/gpg | gpg --dearmor --batch --yes -o /etc/apt/keyrings/docker.gpg
printf 'deb [arch=%s signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/debian %s stable\n' \
  "$(dpkg --print-architecture)" "$(sed -n 's/^VERSION_CODENAME=//p' /etc/os-release)" \
  > /etc/apt/sources.list.d/docker.list
apt-get update -y
apt-get install -y --no-install-recommends docker-ce docker-ce-cli containerd.io docker-compose-plugin
systemctl enable --now docker
# Allow the private registry at 192.168.47.5 without verifying its certificate.
# This setting takes effect the next time Docker restarts.
install -d -m 0755 /etc/docker
cat > /etc/docker/daemon.json <<'EOF'
{
  "insecure-registries": ["192.168.47.5:5000"]
}
EOF

