#!/usr/bin/env bash
# LXC variant: creates the guests with Terraform, then configures them.
# Usage, from the control machine: ./scripts/deploy.sh [step4|step5|step7|step8|step9|step10]
set -Eeuo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
shared="$root/../cloudlocal"
key="${CLOUDLOCAL_VAULT_PASSWORD_FILE:-${ANSIBLE_VAULT_PASSWORD_FILE:-$HOME/.cloudlocal-vault-pass}}"
export CLOUDLOCAL_VAULT_PASSWORD_FILE="$key"
unset ANSIBLE_VAULT_PASSWORD_FILE
[[ -f $root/terraform/terraform.tfvars ]] || { echo "Create terraform/terraform.tfvars first." >&2; exit 1; }
# Both variants use the same secrets.
"$shared/scripts/init-secrets.sh"

terraform -chdir="$root/terraform" init
terraform -chdir="$root/terraform" apply

cd "$root/ansible"
ansible-galaxy collection install -r "$shared/ansible/requirements.yml"
tags=()
[[ -z ${1:-} ]] || tags=(--tags "$1")
# The shared settings are loaded first, those of the LXC variant last.
vars="$shared/ansible/group_vars/all"
ANSIBLE_CONFIG=ansible.cfg ansible-playbook --vault-password-file "$key" \
  -e "@$vars/main.yml" -e "@$vars/packages.yml" -e "@$vars/vm_types.yml" \
  -e "@$vars/vault.yml" -e @lxc.yml site.yml "${tags[@]}"
