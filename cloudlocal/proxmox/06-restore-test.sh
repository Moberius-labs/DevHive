#!/usr/bin/env bash
# Roadmap step 6: prove that a backup can be restored.
# The latest backup of a VM is restored under a temporary ID, started with its
# network cable unplugged, checked through the guest agent, then destroyed.
# Usage, as root on the Proxmox VE host: ./06-restore-test.sh VMID [TEMPORARY_ID]
set -Eeuo pipefail

vmid="${1:?usage: $0 VMID [TEMPORARY_ID]}"
tmp_id="${2:-9999}"
store="${BACKUP_STORAGE:-cloudlocal-pbs}"

# Never touch an existing VM: the temporary ID must be free.
if qm status "$tmp_id" >/dev/null 2>&1; then
  echo "VM $tmp_id already exists. Choose another temporary ID." >&2
  exit 1
fi

backup="$(pvesm list "$store" --vmid "$vmid" | awk 'NR>1 {print $1}' | sort | tail -n 1)"
[[ -n $backup ]] || { echo "No backup of VM $vmid on $store." >&2; exit 1; }

echo "Restoring $backup as VM $tmp_id..."
qmrestore "$backup" "$tmp_id" --unique 1
# From here on the temporary VM exists and is removed on exit.
trap 'qm stop "$tmp_id" >/dev/null 2>&1 || true; qm destroy "$tmp_id" --purge >/dev/null 2>&1 || true' EXIT

# Disconnect every network card so that the copy cannot clash with the original.
while IFS=': ' read -r key value; do
  qm set "$tmp_id" "--$key" "${value},link_down=1" >/dev/null
done < <(qm config "$tmp_id" | grep -E '^net[0-9]+:')

qm start "$tmp_id"
for _ in $(seq 60); do
  if qm agent "$tmp_id" ping >/dev/null 2>&1; then
    echo "Restore test passed: VM $vmid boots from $backup."
    exit 0
  fi
  sleep 5
done
echo "Restore test failed: the restored VM did not answer." >&2
exit 1
