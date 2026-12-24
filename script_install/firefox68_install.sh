#!/usr/bin/env bash
# Installs Firefox 68 ESR in /opt/firefox.
# This version is no longer maintained: use it only for testing.
# To start it: /opt/firefox/firefox
# Usage: sudo bash ./firefox68_install.sh
set -Eeuo pipefail

# Stop apt from asking questions during the installation.
export DEBIAN_FRONTEND=noninteractive

if [[ -d /opt/firefox ]]; then
  echo "Firefox is already installed in /opt/firefox."
  exit 0
fi

# bzip2 extracts the archive; the libraries are needed for the display.
apt-get update -y
apt-get install -y --no-install-recommends ca-certificates curl bzip2 libgtk-3-0 libdbus-glib-1-2 libxt6 libx11-xcb1

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
echo "Downloading Firefox 68 ESR..."
curl -fsSL https://ftp.mozilla.org/pub/firefox/releases/68.0esr/linux-x86_64/en-US/firefox-68.0esr.tar.bz2 -o "$tmp/firefox.tar.bz2"
tar -xjf "$tmp/firefox.tar.bz2" -C /opt

echo "Firefox installed in /opt/firefox."
