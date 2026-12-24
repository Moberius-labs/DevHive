#!/usr/bin/env bash
# Installs Oracle JDK 7 in /opt/jdk1.7.0_80 and registers it as a Java version.
# The archive jdk-7u80-linux-x64.tar.gz must already be in /tmp/tar/:
# Oracle requires an account to download it. The archive is not deleted.
# Usage: sudo bash "./jdk7_install .sh"
set -Eeuo pipefail

jdk=/opt/jdk1.7.0_80
archive=/tmp/tar/jdk-7u80-linux-x64.tar.gz

# Extract the archive only if this version is not already installed.
if [[ ! -x "$jdk/bin/java" ]]; then
  [[ -f "$archive" ]] || { echo "Archive not found: $archive" >&2; exit 1; }
  echo "Extracting JDK 7..."
  tar -xzf "$archive" -C /opt
  chown -R root:root "$jdk"
fi

# Register this JDK in the Debian alternatives. Priority 1 is low: if another
# Java is installed, select this one with "update-alternatives --config java".
update-alternatives --install /usr/bin/java java "$jdk/bin/java" 1

echo "JDK 7 installed in $jdk."
