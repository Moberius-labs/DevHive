#!/usr/bin/env bash
# Installs Maven 3.5.2 in /opt and adds it to the PATH of all accounts.
# Also installs Java if it is missing, because Maven needs it.
# Optional configuration: if /tmp/maven_settings.xml exists, it replaces
# the settings.xml file supplied with Maven.
# Usage: sudo bash ./maven_install.sh, then open a new session.
set -Eeuo pipefail

# Stop apt from asking questions during the installation.
export DEBIAN_FRONTEND=noninteractive

name=apache-maven-3.5.2
url="https://archive.apache.org/dist/maven/maven-3/3.5.2/binaries/$name-bin.tar.gz"

if [[ ! -d "/opt/$name" ]]; then
  apt-get update -y
  apt-get install -y --no-install-recommends ca-certificates curl
  command -v java >/dev/null || apt-get install -y --no-install-recommends default-jdk-headless

  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  echo "Downloading Maven..."
  curl -fsSL "$url" -o "$tmp/maven.tar.gz"
  tar -xzf "$tmp/maven.tar.gz" -C /opt
fi

# Apply the supplied configuration, if there is one.
if [[ -f /tmp/maven_settings.xml ]]; then
  install -m 0644 /tmp/maven_settings.xml "/opt/$name/conf/settings.xml"
fi

# Add Maven to the PATH of future sessions.
# shellcheck disable=SC2016
printf 'export PATH=/opt/%s/bin:$PATH\n' "$name" > /etc/profile.d/maven.sh

echo "Maven installed in /opt/$name."
