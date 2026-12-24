#!/usr/bin/env bash
# Installs in the VM the VS Code server that matches a given commit.
# The Remote - SSH extension normally performs this installation itself
# (see vscode_setup.sh). This script is for VMs on which the extension cannot
# install the server. Recent versions of the extension may use a directory
# other than ~/.vscode-server/bin.
# Usage, without sudo: bash ./vscode_install_.sh [COMMIT]
set -Eeuo pipefail

# The commit ID is shown in VS Code, in the "Help" menu, under "About".
commit="${1:-}"
if [[ -z $commit ]]; then
  read -r -p "VS Code commit ID: " commit
fi
[[ $commit =~ ^[0-9a-f]{40}$ ]] || {
  echo "The commit ID must have 40 hexadecimal characters." >&2
  exit 2
}

target="$HOME/.vscode-server/bin/$commit"
if [[ -d $target ]]; then
  echo "This server is already installed in $target."
  exit 0
fi

# Download and extract the server in a temporary directory, then move it into place.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
echo "Downloading the VS Code server..."
curl -fsSL "https://update.code.visualstudio.com/commit:$commit/server-linux-x64/stable" -o "$tmp/server.tar.gz"
tar -xzf "$tmp/server.tar.gz" -C "$tmp"
mkdir -p "$(dirname "$target")"
mv "$tmp/vscode-server-linux-x64" "$target"

echo "VS Code server installed in $target."
