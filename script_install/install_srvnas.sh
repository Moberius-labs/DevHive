#!/usr/bin/env bash
# Installs the OpenMediaVault NAS on a Debian 13 machine.
# This script reuses the Ansible role "nas", so that the installation is
# described in one place only.
# Client machine addresses: variables DEVC_IP and SRVTEST_IP.
# Usage: sudo ./install_srvnas.sh
set -Eeuo pipefail

# Stop apt from asking questions during the installation.
export DEBIAN_FRONTEND=noninteractive

apt-get update -y
apt-get install -y ansible python3-apt

# Variables that Vagrant normally passes to Ansible.
cd "$(dirname "$0")/../ansible"
vars=$(cat <<EOF
{
  "target_role": "nas",
  "target_hostname": "SrvNas",
  "vm_hosts": [
    {"ip": "${DEVC_IP:-192.168.47.5}", "hostname": "DevC"},
    {"ip": "${SRVTEST_IP:-192.168.47.6}", "hostname": "SrvTest"},
    {"ip": "192.168.47.13", "hostname": "SrvNas"}
  ]
}
EOF
)
# Apply the playbook to the local machine.
ANSIBLE_CONFIG=ansible.cfg ansible-playbook -i inventory/hosts.ini playbooks/site.yml -e "$vars"
