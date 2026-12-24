#!/usr/bin/env bash
# Functions shared by the scripts run from the host (the machine that runs Vagrant).
# This file is not run on its own: the other scripts load it with "source".

# Repository root, whatever directory the script is run from.
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)

# Print "name ip role" for each machine declared in the vagrantfile.
vm_list() {
  tr -d '\r' < "$ROOT/vagrantfile" | awk -F'"' '
    /:hostname[[:space:]]*=>/     { name = $2 }
    /:ip[[:space:]]*=>/           { ip = $2 }
    /:ansible_role[[:space:]]*=>/ { print name, ip, $2 }'
}

# Print the IP address of the VM named $1, or nothing if it does not exist.
vm_ip() {
  vm_list | awk -v name="$1" '$1 == name { print $2 }'
}

# Store the Vagrant command in VAGRANT. Under WSL, use vagrant.exe
# when Vagrant is installed on Windows.
find_vagrant() {
  VAGRANT=$(command -v vagrant || command -v vagrant.exe) || {
    echo "Vagrant was not found. Run this script on the machine that manages the VMs." >&2
    exit 1
  }
}

# Print "name state" for each machine (running, poweroff, not_created...).
vm_states() {
  (cd "$ROOT" && "$VAGRANT" status --machine-readable </dev/null) |
    tr -d '\r' | awk -F, '$3 == "state" { print $2, $4 }'
}

# Run the script contained in $2 as root on the VM named $1.
# Base64 encoding avoids quoting problems between the shells.
# "</dev/null" stops Vagrant from reading the input of the "while read" loops.
vm_run() {
  local name="$1" payload
  payload=$(printf '%s' "$2" | base64 | tr -d '\n')
  (cd "$ROOT" && "$VAGRANT" ssh "$name" -c "echo $payload | base64 -d | sudo bash" </dev/null) | tr -d '\r'
}
