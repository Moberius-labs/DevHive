#!/usr/bin/env bash
# Finishes preparing a VM: cleanup, graphical session, then shutdown.
# Warning: this script deletes /tmp/tar (JDK archives) and shuts the machine down.
# Usage, in the VM: sudo bash ./closure.sh
set -Eeuo pipefail

# Delete the temporary archive directory, if it exists.
rm -rf /tmp/tar
echo "Cleanup complete."

# Enable the graphical session only if a login screen is installed
# (for example LightDM, with xfce_install.sh).
if [[ -e /etc/systemd/system/display-manager.service ]]; then
  systemctl set-default graphical.target
  echo "The machine will start a graphical session at the next boot."
fi

echo "Shutting down the machine..."
shutdown -h now
