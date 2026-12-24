#!/usr/bin/env bash
# Creates the mober account and installs its terminal configuration files.
# Optional variables:
#   MOBER_PASSWORD   account password (without it, SSH key login only)
#   DOTFILES_DIR     directory of the configuration files (/vagrant/script_linux by
#                    default). This directory is not in the repository: supply it if needed.
# The VM names are added to /etc/hosts by "config_param_host copy.sh".
# Usage: sudo bash ./variable_install.sh
set -Eeuo pipefail

dotfiles="${DOTFILES_DIR:-/vagrant/script_linux}"

# Create the account if it does not exist. The Ansible role "common" may have created it.
if ! id mober >/dev/null 2>&1; then
  useradd -m -s /bin/bash -U -G users mober
fi
if [[ -n "${MOBER_PASSWORD:-}" ]]; then
  printf 'mober:%s\n' "$MOBER_PASSWORD" | chpasswd
fi
home=$(getent passwd mober | cut -d: -f6)

# Give mober the same SSH keys as vagrant, without overwriting an existing configuration.
if [[ -d /home/vagrant/.ssh && ! -e "$home/.ssh" ]]; then
  cp -R /home/vagrant/.ssh "$home/.ssh"
  chmod 700 "$home/.ssh"
  chown -R mober:mober "$home/.ssh"
fi

# Allow mober to use sudo without a password.
install -d -m 0755 /etc/sudoers.d
printf '%s\n' '%mober ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/mober
chmod 0440 /etc/sudoers.d/mober

# Copy the available configuration files.
for file in .bashrc .bash_aliases .vimrc .conky.rc .dircolors.light .tmux.conf .start_tmux.sh dircolor.setup; do
  if [[ -f "$dotfiles/$file" ]]; then
    install -o mober -g mober -m "$(stat -c %a "$dotfiles/$file")" "$dotfiles/$file" "$home/$file"
  else
    echo "File not found, skipped: $dotfiles/$file"
  fi
done

# Configure the terminal colours as mober.
if [[ -f "$home/dircolor.setup" ]]; then
  runuser -u mober -- env HOME="$home" bash "$home/dircolor.setup"
fi

echo "The mober account is configured."
