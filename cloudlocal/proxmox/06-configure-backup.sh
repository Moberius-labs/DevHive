#!/usr/bin/env bash
# Roadmap step 6: send a nightly backup of the VMs to Proxmox Backup Server.
# Proxmox Backup Server must already run on the second machine, with a datastore.
# Usage, as root on the Proxmox VE host:
#   PBS_SERVER=... PBS_PASSWORD=... PBS_FINGERPRINT=... ./06-configure-backup.sh
# Variables: PBS_DATASTORE (backup), PBS_USER (root@pam), PBS_SCHEDULE (02:00).
set -Eeuo pipefail

: "${PBS_SERVER:?Set PBS_SERVER to the address of the backup server.}"
: "${PBS_PASSWORD:?Set PBS_PASSWORD.}"
: "${PBS_FINGERPRINT:?Set PBS_FINGERPRINT (shown on the PBS dashboard).}"
store=cloudlocal-pbs

if ! pvesm status | awk '{print $1}' | grep -qx "$store"; then
  pvesm add pbs "$store" --server "$PBS_SERVER" --datastore "${PBS_DATASTORE:-backup}" \
    --username "${PBS_USER:-root@pam}" --password "$PBS_PASSWORD" \
    --fingerprint "$PBS_FINGERPRINT" --content backup
fi

# Keep 7 daily, 4 weekly and 3 monthly backups.
if ! pvesh get /cluster/backup --output-format json | grep -q '"cloudlocal-nightly"'; then
  pvesh create /cluster/backup --id cloudlocal-nightly --schedule "${PBS_SCHEDULE:-02:00}" \
    --storage "$store" --all 1 --mode snapshot \
    --prune-backups keep-daily=7,keep-weekly=4,keep-monthly=3
fi
echo "Nightly backup configured. Prove it with 06-restore-test.sh."
