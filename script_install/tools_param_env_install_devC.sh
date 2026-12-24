#!/usr/bin/env bash
# Installs a more comfortable terminal for the vagrant account: zsh, Oh My Zsh,
# Powerline, Conky, tmux and htop.
# The default shell is not changed: run zsh, or change the shell with chsh.
# Usage: sudo ./tools_param_env_install_devC.sh
set -Eeuo pipefail

# Stop apt from asking questions during the installation.
export DEBIAN_FRONTEND=noninteractive

apt-get update -y
apt-get install -y --no-install-recommends \
  zsh powerline fonts-powerline conky tmux htop

# Download Oh My Zsh only if it is not already present.
if [[ ! -d /home/vagrant/.oh-my-zsh ]]; then
  sudo -u vagrant -H git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git /home/vagrant/.oh-my-zsh
fi

# Create the zsh configuration without overwriting an existing file.
if [[ ! -f /home/vagrant/.zshrc ]]; then
  cp /home/vagrant/.oh-my-zsh/templates/zshrc.zsh-template /home/vagrant/.zshrc
  chown vagrant:vagrant /home/vagrant/.zshrc
fi