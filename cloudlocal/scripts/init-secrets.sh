#!/usr/bin/env bash
# Generates one random password per service, encrypted with Ansible Vault.
# The vault password is stored outside the repository: back it up, the
# secrets cannot be recovered without it.
# Usage: ./scripts/init-secrets.sh
set -Eeuo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
vault="$root/ansible/group_vars/all/vault.yml"
key="${CLOUDLOCAL_VAULT_PASSWORD_FILE:-${ANSIBLE_VAULT_PASSWORD_FILE:-$HOME/.cloudlocal-vault-pass}}"
# The file is passed explicitly; Ansible would otherwise read it a second time.
export CLOUDLOCAL_VAULT_PASSWORD_FILE="$key"
unset ANSIBLE_VAULT_PASSWORD_FILE

# Never replace existing secrets: the services already use them.
[[ ! -e $vault ]] || { echo "$vault already exists."; exit 0; }
command -v ansible-vault >/dev/null || { echo "Install Ansible first." >&2; exit 1; }

# Letters and digits only, so that the values are safe in every configuration file.
random() { python3 -c 'import secrets,string; print("".join(secrets.choice(string.ascii_letters+string.digits) for _ in range(32)))'; }

umask 077
[[ -s $key ]] || random > "$key"

plain="$(mktemp)"
trap 'rm -f "$plain"' EXIT
for name in omv_admin_password registry_password db_developer_password db_sonar_password \
  db_redmine_password gitlab_root_password sonar_admin_password grafana_admin_password \
  redmine_admin_password redmine_secret_key db_apps_password; do
  printf 'vault_%s: "%s"\n' "$name" "$(random)"
done > "$plain"
ansible-vault encrypt --vault-password-file "$key" --output "$vault" "$plain"
echo "Secrets written to $vault. Read them with:"
echo "  ansible-vault view --vault-password-file $key $vault"
