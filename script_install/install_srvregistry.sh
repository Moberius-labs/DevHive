#!/usr/bin/env bash
# Installs a private Docker registry with Docker Compose, over HTTPS on port 5000.
# No Ansible role installs this registry.
# Account: mober. Password: variable REGISTRY_PASSWORD (change-me by default).
# Usage: sudo REGISTRY_PASSWORD=... ./install_srvregistry.sh
set -Eeuo pipefail

# Stop apt from asking questions during the installation.
export DEBIAN_FRONTEND=noninteractive

apt-get update -y
apt-get install -y --no-install-recommends ca-certificates curl gnupg apache2-utils
install -d -m 0755 /etc/apt/keyrings
# Add the official Docker repository, then install Docker Engine and Docker Compose.
curl -fsSL https://download.docker.com/linux/debian/gpg | gpg --dearmor --batch --yes -o /etc/apt/keyrings/docker.gpg
printf 'deb [arch=%s signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/debian %s stable\n' \
  "$(dpkg --print-architecture)" "$(sed -n 's/^VERSION_CODENAME=//p' /etc/os-release)" \
  > /etc/apt/sources.list.d/docker.list
apt-get update -y
apt-get install -y --no-install-recommends docker-ce docker-ce-cli containerd.io docker-compose-plugin
systemctl enable --now docker

# Directories for the images, the password file and the certificate.
install -d -m 0755 /opt/envdev-registry/{data,auth,certs}
# Self-signed certificate, valid for one year, for the address 192.168.47.5.
openssl req -x509 -newkey rsa:4096 -nodes -sha256 -days 365 \
  -keyout /opt/envdev-registry/certs/registry.key \
  -out /opt/envdev-registry/certs/registry.crt \
  -subj "/CN=192.168.47.5"
# The password is read from standard input and stored as a hash (bcrypt).
printf '%s\n' "${REGISTRY_PASSWORD:-change-me}" | htpasswd -iBc /opt/envdev-registry/auth/htpasswd mober

# Service description: authentication, certificate and volumes.
cat > /opt/envdev-registry/compose.yaml <<'EOF'
services:
  registry:
    image: registry:2
    restart: unless-stopped
    ports:
      - "5000:5000"
    environment:
      REGISTRY_AUTH: htpasswd
      REGISTRY_AUTH_HTPASSWD_PATH: /auth/htpasswd
      REGISTRY_AUTH_HTPASSWD_REALM: Envdev Registry
      REGISTRY_HTTP_TLS_CERTIFICATE: /certs/registry.crt
      REGISTRY_HTTP_TLS_KEY: /certs/registry.key
    volumes:
      - ./data:/var/lib/registry
      - ./auth:/auth:ro
      - ./certs:/certs:ro
EOF

# Start the registry in the background.
cd /opt/envdev-registry
docker compose up -d
