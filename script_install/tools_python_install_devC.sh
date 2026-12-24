#!/usr/bin/env bash
# Creates the Python virtual environment ~/.venv/envdev for the vagrant account.
# Usage: sudo ./tools_python_install_devC.sh
set -Eeuo pipefail

# Stop apt from asking questions during the installation.
export DEBIAN_FRONTEND=noninteractive

apt-get update -y
apt-get install -y --no-install-recommends \
  python3 python3-venv python3-pip python3-dev ansible

# Working directory, then virtual environment created as vagrant.
install -d -o vagrant -g vagrant /home/vagrant/Devel
sudo -u vagrant -H bash -c '
  python3 -m venv /home/vagrant/.venv/envdev
  /home/vagrant/.venv/envdev/bin/python -m pip install --upgrade pip
  /home/vagrant/.venv/envdev/bin/python -m pip install \
    paramiko PyYAML Jinja2 Django robotframework numpy pytest ruff
'

# Add the "envdev" alias, which activates the environment, only once.
grep -q 'envdev/bin/activate' /home/vagrant/.bashrc 2>/dev/null || cat >> /home/vagrant/.bashrc <<'EOF'

# envdev Python virtual environment
alias envdev='source ~/.venv/envdev/bin/activate'
EOF
# The file may have been created by root: give it back to vagrant.
chown vagrant:vagrant /home/vagrant/.bashrc

