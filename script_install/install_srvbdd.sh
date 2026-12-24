#!/usr/bin/env bash
# Installs PostgreSQL and creates the project accounts and databases.
# Manual equivalent of the Ansible role "postgresql".
# Passwords: variables VAGRANT_DB_PASSWORD and SONAR_DB_PASSWORD
# (by default, the account name).
# Usage: sudo ./install_srvbdd.sh
set -Eeuo pipefail

# Stop apt from asking questions during the installation.
export DEBIAN_FRONTEND=noninteractive

apt-get update -y
apt-get install -y --no-install-recommends postgresql postgresql-client

# Create account $1 with password $2, if it does not exist yet.
create_role() {
  local role="$1" password="$2"
  if ! runuser -u postgres -- psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='$role'" | grep -q 1; then
    runuser -u postgres -- psql -v ON_ERROR_STOP=1 --command "CREATE ROLE $role LOGIN PASSWORD '$password';"
  fi
}

# Create database $1 owned by account $2, if it does not exist yet.
create_database() {
  local database="$1" owner="$2"
  if ! runuser -u postgres -- psql -tAc "SELECT 1 FROM pg_database WHERE datname='$database'" | grep -q 1; then
    runuser -u postgres -- createdb --owner="$owner" "$database"
  fi
}

# Accounts and databases used by the projects and by SonarQube.
create_role vagrant "${VAGRANT_DB_PASSWORD:-vagrant}"
create_role sonar "${SONAR_DB_PASSWORD:-sonar}"
create_database dev vagrant
create_database test vagrant
create_database prod vagrant
create_database sonar sonar

# Allow password connections from the private network 192.168.47.0/24.
# The path depends on the PostgreSQL version, so the files are searched for.
conf_dir=/etc/postgresql
postgres_conf="$(find "$conf_dir" -path '*/main/postgresql.conf' -print -quit)"
pg_hba="$(find "$conf_dir" -path '*/main/pg_hba.conf' -print -quit)"
sed -ri "s/^#?listen_addresses\s*=.*/listen_addresses = '*'/;" "$postgres_conf"
grep -q "192.168.47.0/24" "$pg_hba" || \
  printf '\nhost all all 192.168.47.0/24 scram-sha-256\n' >> "$pg_hba"

# Apply the new listening address.
systemctl restart postgresql
