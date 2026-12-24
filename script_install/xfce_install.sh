#!/usr/bin/env bash
# Installs the Xfce graphical desktop and the LightDM login screen.
# Usage: sudo bash ./xfce_install.sh, then restart the machine.
set -Eeuo pipefail

# Stop apt from asking questions during the installation.
export DEBIAN_FRONTEND=noninteractive

apt-get update -y
apt-get install -y xfce4 xfce4-terminal lightdm

# At the next boot, the machine will start a graphical session.
systemctl set-default graphical.target

echo "Xfce is installed. Restart the machine to use it."
