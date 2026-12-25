#!/usr/bin/env bash
# LXC variant, step 6: prove that the backup of a container can be restored.
# The latest backup is restored under a temporary ID without any network card,
# started, checked, then destroyed. For the VMs use
# cloudlocal/proxmox/06-restore-test.sh.
# Usage, as root on the Proxmox host: ./06-restore-test-ct.sh CTID [TEMPORARY_ID]
set -Eeuo pipefail

ctid="${1:?usage: $0 CTID [TEMPORARY_ID]}"
tmp_id="${2:-9998}"
store="${BACKUP_STORAGE:-cloudlocal-pbs}"

# Never touch an existing guest: the temporary ID must be free.
if pct status "$tmp_id" >/dev/null 2>&1 || qm status "$tmp_id" >/dev/null 2>&1; then
  echo "ID $tmp_id is already used. Choose another temporary ID." >&2
  exit 1
fi

backup="$(pvesm list "$store" --vmid "$ctid" | awk 'NR>1 {print $1}' | sort | tail -n 1)"
[[ -n $backup ]] || { echo "No backup of container $ctid on $store." >&2; exit 1; }

pct restore "$tmp_id" "$backup" --unique 1 --storage "${STORAGE:-local-lvm}"
trap 'pct stop "$tmp_id" >/dev/null 2>&1 || true; pct destroy "$tmp_id" --purge >/dev/null 2>&1 || true' EXIT

# Remove every network card so that the copy cannot clash with the original.
for card in $(pct config "$tmp_id" | awk -F: '/^net[0-9]+:/ {print $1}'); do
  pct set "$tmp_id" --delete "$card"
done

pct start "$tmp_id"
for _ in $(seq 30); do
  if pct exec "$tmp_id" -- systemctl is-system-running 2>/dev/null | grep -qE 'running|degraded'; then
    echo "Restore test passed: container $ctid boots from $backup."
    exit 0
  fi
  sleep 5
done
echo "Restore test failed: the restored container did not start." >&2
exit 1
