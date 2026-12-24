#!/usr/bin/env bash
# Installs GlassFish 3.1.2.2 in /opt/glassfish3, with Java 8.
# This version is no longer maintained: use it only for testing.
# To start it: /opt/glassfish3/bin/asadmin start-domain
#   (applications on port 8080, administration on port 4848)
# Optional configuration: if /tmp/glassfish_domain.xml exists, it replaces the
# original domain.xml file, which is kept as domain.xml.bkp.
# Usage: sudo bash ./glassfish_install.sh
set -Eeuo pipefail

# Stop apt from asking questions during the installation.
export DEBIAN_FRONTEND=noninteractive

url=https://download.oracle.com/glassfish/3.1.2.2/release/glassfish-3.1.2.2.zip
# Checksum computed on 24 December 2026, because Oracle does not publish one at this address.
sha256=53b3a5345599c60da78076ac60ea8213b3eb5994e2b25ec67a1418db38b0ab9c

if [[ -d /opt/glassfish3 ]]; then
  echo "GlassFish is already installed in /opt/glassfish3."
  exit 0
fi

# Debian 12 does not provide Java 8: it comes from the Adoptium repository.
apt-get update -y
apt-get install -y --no-install-recommends ca-certificates curl unzip
install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://packages.adoptium.net/artifactory/api/gpg/key/public \
  -o /etc/apt/keyrings/adoptium.asc
printf 'deb [signed-by=/etc/apt/keyrings/adoptium.asc] https://packages.adoptium.net/artifactory/deb %s main\n' \
  "$(sed -n 's/^VERSION_CODENAME=//p' /etc/os-release)" \
  > /etc/apt/sources.list.d/adoptium.list
apt-get update -y
apt-get install -y --no-install-recommends temurin-8-jdk

# Download the archive to a temporary directory and verify its checksum.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
echo "Downloading GlassFish..."
curl -fsSL "$url" -o "$tmp/glassfish.zip"
echo "$sha256  $tmp/glassfish.zip" | sha256sum --check
unzip -q "$tmp/glassfish.zip" -d "$tmp"

# Make GlassFish use Java 8, even if another version is the default.
printf '\nAS_JAVA="/usr/lib/jvm/temurin-8-jdk-%s"\n' "$(dpkg --print-architecture)" \
  >> "$tmp/glassfish3/glassfish/config/asenv.conf"

# GlassFish does not know Java 8 and would not start: it needs the same list
# of components as for Java 7.
# shellcheck disable=SC2016
printf '\njre-1.8=${jre-1.7}\n' >> "$tmp/glassfish3/glassfish/config/osgi.properties"

# Apply the supplied configuration, if there is one.
domain="$tmp/glassfish3/glassfish/domains/domain1/config/domain.xml"
if [[ -f /tmp/glassfish_domain.xml ]]; then
  cp "$domain" "$domain.bkp"
  cp /tmp/glassfish_domain.xml "$domain"
fi

# Let the vagrant account manage the server without sudo.
if id vagrant >/dev/null 2>&1; then
  chown -R vagrant: "$tmp/glassfish3"
fi
mv "$tmp/glassfish3" /opt/glassfish3

echo "GlassFish installed in /opt/glassfish3."
