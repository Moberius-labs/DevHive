#!/usr/bin/env bash
# Creates the VMs with Terraform, then configures them with Ansible.
# Steps 1, 2 and 6 run on the Proxmox host: see proxmox/.
# Usage, from the control machine: ./scripts/deploy.sh [step4|step5|step7|step8|step9|step10]
set -Eeuo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
key="${CLOUDLOCAL_VAULT_PASSWORD_FILE:-${ANSIBLE_VAULT_PASSWORD_FILE:-$HOME/.cloudlocal-vault-pass}}"
# The file is passed explicitly; Ansible would otherwise read it a second time.
export CLOUDLOCAL_VAULT_PASSWORD_FILE="$key"
unset ANSIBLE_VAULT_PASSWORD_FILE
[[ -f $root/terraform/terraform.tfvars ]] || { echo "Create terraform/terraform.tfvars first." >&2; exit 1; }
"$root/scripts/init-secrets.sh"

# Step 3: the plan is shown and Terraform asks for confirmation.
terraform -chdir="$root/terraform" init
terraform -chdir="$root/terraform" apply

# Steps 4 to 10, or only the one given as argument.
cd "$root/ansible"
ansible-galaxy collection install -r requirements.yml
tags=()
[[ -z ${1:-} ]] || tags=(--tags "$1")
ANSIBLE_CONFIG=ansible.cfg ansible-playbook --vault-password-file "$key" site.yml "${tags[@]}"
