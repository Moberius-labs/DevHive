#!/usr/bin/env bash
# Connects VS Code on the host to the VMs with the Remote - SSH extension.
# Run this script on the host after "vagrant up". On Windows, use Git Bash.
# Usage: ./vscode_setup.sh [--open [VM]]      (DevC by default)
#
# The script writes ~/.ssh/envdev_config for the running VMs and includes it in
# ~/.ssh/config. Run it again after "vagrant reload", because the SSH ports may change.
set -Eeuo pipefail

# shellcheck source=lib_vms.sh
source "$(dirname "$0")/lib_vms.sh"

# Read the options.
open_vm=""
case "${1:-}" in
  "") ;;
  --open) open_vm="${2:-DevC}" ;;
  *) echo "usage: $0 [--open [VM]]" >&2; exit 2 ;;
esac

# On Windows, VS Code uses the SSH keys stored in Windows, not those in WSL.
if grep -qi microsoft /proc/version 2>/dev/null; then
  echo "WSL is not supported. Run this script from Git Bash on Windows." >&2
  exit 1
fi

find_vagrant
command -v code >/dev/null || {
  echo "The 'code' command was not found. Install VS Code and add its directory to PATH." >&2
  exit 1
}

# Only running VMs can provide their SSH configuration.
running=$(vm_states | awk '$2 == "running" { print $1 }')
[[ -n $running ]] || { echo "No VM is running. Run: vagrant up DevC" >&2; exit 1; }

mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"
# The configuration is written to a temporary file, which then replaces the old one.
new="$HOME/.ssh/envdev_config.new"
: > "$new"
while read -r name; do
  # Keep only the SSH settings, without the message printed by the vagrantfile.
  (cd "$ROOT" && "$VAGRANT" ssh-config "$name" </dev/null) | tr -d '\r' |
    awk '/^Host / || /^[[:space:]]+[A-Za-z]/' >> "$new"
  echo >> "$new"
  echo "SSH connection configured for $name."
done <<<"$running"
mv "$new" "$HOME/.ssh/envdev_config"
chmod 600 "$HOME/.ssh/envdev_config"

# "Include" must come before the first "Host" block to apply to all machines.
config="$HOME/.ssh/config"
touch "$config"
if ! grep -qx 'Include envdev_config' "$config"; then
  previous=$(cat "$config")
  printf 'Include envdev_config\n\n%s\n' "$previous" > "$config"
fi
chmod 600 "$config"

# Install the extension, then open the requested VM.
code --install-extension ms-vscode-remote.remote-ssh >/dev/null
echo "The Remote - SSH extension is installed."

if [[ -n $open_vm ]]; then
  grep -qx "$open_vm" <<<"$running" || { echo "VM $open_vm is not running." >&2; exit 1; }
  code --remote "ssh-remote+$open_vm" /home/vagrant/Devel
else
  echo "To open DevC, run: code --remote ssh-remote+DevC /home/vagrant/Devel"
fi
