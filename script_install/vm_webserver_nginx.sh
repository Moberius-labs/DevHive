#!/usr/bin/env bash
# Installs nginx and publishes the contents of /vagrant on port 80.
# All files in this directory become readable from the network, except those
# whose name starts with a dot (.git, .vagrant...).
# Do not use this script on SrvWeb: the Ansible role "web" configures nginx there.
# Usage: sudo bash ./vm_webserver_nginx.sh
set -Eeuo pipefail

# Stop apt from asking questions during the installation.
export DEBIAN_FRONTEND=noninteractive

apt-get update -y
apt-get install -y --no-install-recommends nginx

# Describe the site: file listing enabled, hidden files denied.
cat > /etc/nginx/sites-available/site.conf <<'EOF'
server {
    listen 80 default_server;
    root /vagrant;
    index index.html;
    autoindex on;

    location ~ /\. {
        deny all;
    }
}
EOF

# Enable this site instead of the default one, then check the configuration.
ln -sfn /etc/nginx/sites-available/site.conf /etc/nginx/sites-enabled/site.conf
rm -f /etc/nginx/sites-enabled/default
nginx -t

systemctl enable nginx
systemctl restart nginx

echo "The contents of /vagrant are published on port 80."
