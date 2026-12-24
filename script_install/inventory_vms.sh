#!/usr/bin/env bash
# Lists the VMs and configures them to send their logs to the central server.
#   --inventory-only   does not change the log configuration
#   --log-server IP    uses a server other than SrvLog
#   --csv FILE         also saves the inventory in CSV format
# Usage, from the host:
#   ./inventory_vms.sh [--inventory-only] [--log-server IP] [--csv FILE]
set -Eeuo pipefail

# shellcheck source=lib_vms.sh
source "$(dirname "$0")/lib_vms.sh"

# Read the options.
configure=1
log_server=""
csv=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --inventory-only) configure=0 ;;
    --log-server) log_server="${2:?}"; shift ;;
    --csv) csv="${2:?}"; shift ;;
    *) echo "usage: $0 [--inventory-only] [--log-server IP] [--csv FILE]" >&2; exit 2 ;;
  esac
  shift
done
log_server="${log_server:-$(vm_ip SrvLog)}"
[[ $log_server =~ ^[0-9.]+$ ]] || { echo "Invalid log server address: $log_server" >&2; exit 2; }

find_vagrant

# Output the script that configures rsyslog on a VM and sends test message $1.
# The settings must stay identical to those of the Ansible role "common".
forward_script() {
  cat <<EOF
set -e
export DEBIAN_FRONTEND=noninteractive
command -v rsyslogd >/dev/null || { apt-get update -qq; apt-get install -y -qq rsyslog >/dev/null; }
install -d /etc/systemd/journald.conf.d
printf '[Journal]\nForwardToSyslog=yes\n' > /etc/systemd/journald.conf.d/envdev.conf
cat > /etc/rsyslog.d/90-envdev-forward.conf <<'CONF'
*.* action(type="omfwd" target="$log_server" port="514" protocol="tcp"
           queue.type="LinkedList" queue.filename="envdev_forward" queue.maxDiskSpace="200m"
           queue.saveOnShutdown="on" action.resumeRetryCount="-1"
           action.resumeInterval="10" action.resumeIntervalMax="60")
CONF
systemctl restart systemd-journald rsyslog
logger -t envdev-inventory "$1"
echo "FORWARD|ok"
EOF
}

# Collect the system, processors, memory, disk and gateway.
# The variables in this script are expanded on the VM, not on the host.
# shellcheck disable=SC2016
facts_script='
. /etc/os-release
gateway=$(ip route get 1.1.1.1 2>/dev/null | sed -n "s/.* via \([0-9.]*\).*/\1/p")
printf "FACTS|%s|%s|%s|%s|%s\n" "$PRETTY_NAME" "$(nproc)" "$(free -m | awk "/^Mem:/ {print \$2}")" \
  "$(df -h / | awk "NR == 2 {print \$3 \"/\" \$2}")" "${gateway:--}"
'

# The token makes the test messages unique to each run.
# rows holds the table rows, and sent holds the VMs whose log delivery must be checked.
states=$(vm_states)
token="inventory-$(date +%s)-$$"
rows=()
sent=()

# Query each running VM and configure it to send its logs.
while read -r name ip role; do
  state=$(awk -v n="$name" '$1 == n { print $2 }' <<<"$states")
  os="-" cpu="-" ram="-" disk="-" gateway="-" logs="-"
  if [[ $state == running ]]; then
    facts=$(vm_run "$name" "$facts_script" | grep '^FACTS|' || true)
    if [[ -n $facts ]]; then
      IFS='|' read -r _ os cpu ram disk gateway <<<"$facts"
    fi
    if [[ $role == logs ]]; then
      logs="server"
    elif ((configure)); then
      output=$(vm_run "$name" "$(forward_script "$token-$name")" || true)
      if grep -q '^FORWARD|ok' <<<"$output"; then
        logs="configured"
        sent+=("$name")
      else
        logs="FAILED"
      fi
    fi
  fi
  rows+=("$name|$ip|$role|${state:--}|$os|$cpu|$ram|$disk|$gateway|$logs")
done < <(vm_list)

# Check on the log server that each test message has arrived.
log_vm=$(vm_list | awk -v ip="$log_server" '$2 == ip { print $1 }')
if ((${#sent[@]})) && [[ -n $log_vm ]] && [[ $(awk -v n="$log_vm" '$1 == n { print $2 }' <<<"$states") == running ]]; then
  sleep 5
  received=$(vm_run "$log_vm" "grep -rhoE '$token-[A-Za-z0-9]+' /var/log/remote || true")
  for i in "${!rows[@]}"; do
    name=${rows[$i]%%|*}
    if grep -qx "$token-$name" <<<"$received"; then
      rows[i]="${rows[$i]%|configured}|ok"
    fi
  done
fi

# Display the table with adjusted column widths, then save the CSV file if requested.
header="VM|IP|ROLE|STATE|SYSTEM|CPU|RAM_MB|DISK|GATEWAY|LOGS"
printf '%s\n' "$header" "${rows[@]}" | awk -F'|' '
  { for (i = 1; i <= NF; i++) { cell[NR, i] = $i; if (length($i) > w[i]) w[i] = length($i) } n = NF }
  END { for (r = 1; r <= NR; r++) { for (i = 1; i <= n; i++) printf "%-*s  ", w[i], cell[r, i]; print "" } }'
if [[ -n $csv ]]; then
  printf '%s\n' "$header" "${rows[@]}" | tr '|' ';' > "$csv"
  echo "Inventory saved to $csv."
fi
((configure)) && echo "Log server $log_server (ok = message received, configured = receipt not confirmed)."
exit 0
