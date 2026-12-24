#!/usr/bin/env bash
# Installs GitLab CE from the official GitLab repository.
# Unlike the Ansible role "gitlab", this script does not apply the settings
# that reduce memory use.
# Server address: variable GITLAB_EXTERNAL_URL.
# Usage: sudo ./install_srvgitlab.sh
set -Eeuo pipefail

# Stop apt from asking questions during the installation.
export DEBIAN_FRONTEND=noninteractive

apt-get update -y
apt-get install -y --no-install-recommends curl openssh-server ca-certificates tzdata perl

# The script provided by GitLab adds its repository to the apt sources.
curl -fsSL https://packages.gitlab.com/install/repositories/gitlab/gitlab-ce/script.deb.sh | bash

# EXTERNAL_URL sets the address at which GitLab will respond.
EXTERNAL_URL="${GITLAB_EXTERNAL_URL:-http://192.168.47.9}" apt-get install -y gitlab-ce
gitlab-ctl reconfigure

