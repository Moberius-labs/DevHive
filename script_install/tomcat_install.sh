#!/usr/bin/env bash
# Installs Tomcat 8.5.47 in /opt. This version is no longer maintained.
# Also installs Java if it is missing, because Tomcat needs it.
# To start it: /opt/apache-tomcat-8.5.47/bin/startup.sh (port 8080)
# Usage: sudo bash ./tomcat_install.sh
set -Eeuo pipefail

# Stop apt from asking questions during the installation.
export DEBIAN_FRONTEND=noninteractive

name=apache-tomcat-8.5.47
# Old versions are kept only on the Apache archive site.
url="https://archive.apache.org/dist/tomcat/tomcat-8/v8.5.47/bin/$name.tar.gz"

if [[ -d "/opt/$name" ]]; then
  echo "Tomcat is already installed in /opt/$name."
  exit 0
fi

apt-get update -y
apt-get install -y --no-install-recommends ca-certificates curl
command -v java >/dev/null || apt-get install -y --no-install-recommends default-jre-headless

# Download the archive to a temporary directory and verify its checksum.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
echo "Downloading Tomcat..."
curl -fsSL "$url" -o "$tmp/$name.tar.gz"
curl -fsSL "$url.sha512" -o "$tmp/$name.sha512"
(cd "$tmp" && sha512sum --check "$name.sha512")

tar -xzf "$tmp/$name.tar.gz" -C /opt

# Let the vagrant account manage the server without sudo.
if id vagrant >/dev/null 2>&1; then
  chown -R vagrant: "/opt/$name"
fi

echo "Tomcat installed in /opt/$name."
