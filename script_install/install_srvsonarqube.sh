#!/usr/bin/env bash
# Installs SonarQube and its PostgreSQL database with Docker Compose (port 9000).
# Manual equivalent of the Ansible role "sonarqube".
# Database password: variable SONAR_DB_PASSWORD (sonar by default).
# Usage: sudo ./install_srvsonarqube.sh
set -Eeuo pipefail

# Stop apt from asking questions during the installation.
export DEBIAN_FRONTEND=noninteractive

apt-get update -y
apt-get install -y --no-install-recommends ca-certificates curl gnupg
install -d -m 0755 /etc/apt/keyrings
# Add the official Docker repository, then install Docker Engine and Docker Compose.
curl -fsSL https://download.docker.com/linux/debian/gpg | gpg --dearmor --batch --yes -o /etc/apt/keyrings/docker.gpg
printf 'deb [arch=%s signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/debian %s stable\n' \
  "$(dpkg --print-architecture)" "$(sed -n 's/^VERSION_CODENAME=//p' /etc/os-release)" \
  > /etc/apt/sources.list.d/docker.list
apt-get update -y
apt-get install -y --no-install-recommends docker-ce docker-ce-cli containerd.io docker-compose-plugin
systemctl enable --now docker

# Elasticsearch, which is built into SonarQube, requires this limit.
# It is applied immediately, then kept for later boots.
sysctl -w vm.max_map_count=262144 >/dev/null
grep -q '^vm.max_map_count=' /etc/sysctl.conf || printf 'vm.max_map_count=262144\n' >> /etc/sysctl.conf

install -d -m 0755 /opt/envdev-sonarqube
# The quotes around EOF let Docker Compose replace the ${...} variables.
cat > /opt/envdev-sonarqube/compose.yaml <<'EOF'
services:
  database:
    image: postgres:16
    restart: unless-stopped
    environment:
      POSTGRES_DB: sonar
      POSTGRES_USER: sonar
      POSTGRES_PASSWORD: ${SONAR_DB_PASSWORD:-sonar}
    volumes:
      - postgresql:/var/lib/postgresql/data

  sonarqube:
    image: sonarqube:lts-community
    depends_on:
      - database
    restart: unless-stopped
    ports:
      - "9000:9000"
    environment:
      SONAR_JDBC_URL: jdbc:postgresql://database:5432/sonar
      SONAR_JDBC_USERNAME: sonar
      SONAR_JDBC_PASSWORD: ${SONAR_DB_PASSWORD:-sonar}
    volumes:
      - sonarqube_data:/opt/sonarqube/data
      - sonarqube_extensions:/opt/sonarqube/extensions
      - sonarqube_logs:/opt/sonarqube/logs

volumes:
  postgresql:
  sonarqube_data:
  sonarqube_extensions:
  sonarqube_logs:
EOF

# Start both containers in the background.
cd /opt/envdev-sonarqube
SONAR_DB_PASSWORD="${SONAR_DB_PASSWORD:-sonar}" docker compose up -d
