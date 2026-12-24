#!/usr/bin/env bash
# Routes the Internet traffic of the VMs through SrvRouter.
# Usage, from the host:
#   ./route_via_router.sh [--undo] [VM...]      (by default, all running VMs)
#
# Two /1 routes take precedence over the default route of the Vagrant NAT
# interface. The default route is kept so that "vagrant ssh" still works.
# If the Internet access check fails, the VM returns to direct access.
set -Eeuo pipefail

# shellcheck source=lib_vms.sh
source "$(dirname "$0")/lib_vms.sh"

# Read the options and the VM names.
undo=0
wanted=()
for arg in "$@"; do
  case "$arg" in
    --undo) undo=1 ;;
    -*) echo "usage: $0 [--undo] [VM...]" >&2; exit 2 ;;
    *) wanted+=("$arg") ;;
  esac
done

# Check that the router and the requested VMs are declared in the vagrantfile.
router=$(vm_ip SrvRouter)
[[ -n $router ]] || { echo "The vagrantfile does not define SrvRouter." >&2; exit 1; }
for name in "${wanted[@]}"; do
  [[ -n $(vm_ip "$name") ]] || { echo "Unknown VM: $name" >&2; exit 2; }
done

find_vagrant
states=$(vm_states)
# Print the state of the VM named $1.
state_of() { awk -v n="$1" '$1 == n { print $2 }' <<<"$states"; }

if ((!undo)) && [[ $(state_of SrvRouter) != running ]]; then
  echo "SrvRouter is not running. Run: vagrant up SrvRouter" >&2
  exit 1
fi

# Script run on each VM: it creates a systemd service that restores the routes
# at every boot, then checks Internet access.
route_script=$(cat <<EOF
set -e
ping -c 1 -W 2 $router >/dev/null || { echo "RESULT|router unreachable"; exit 0; }
cat > /etc/systemd/system/envdev-route.service <<'UNIT'
[Unit]
Description=envdev: Internet traffic through SrvRouter
Wants=network-online.target
After=network-online.target

[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/sbin/ip route replace 0.0.0.0/1 via $router
ExecStart=/sbin/ip route replace 128.0.0.0/1 via $router
ExecStop=-/sbin/ip route del 0.0.0.0/1 via $router
ExecStop=-/sbin/ip route del 128.0.0.0/1 via $router
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload
systemctl enable --quiet envdev-route
systemctl restart envdev-route
if curl -fsS -m 15 -o /dev/null https://deb.debian.org; then
  echo "RESULT|routed via $router"
else
  systemctl disable --quiet --now envdev-route
  echo "RESULT|no Internet access through the router. Routing undone."
fi
EOF
)

# Script that removes this service and restores direct access.
undo_script='
if [ -e /etc/systemd/system/envdev-route.service ]; then
  systemctl disable --quiet --now envdev-route
  rm /etc/systemd/system/envdev-route.service
  systemctl daemon-reload
fi
echo "RESULT|direct route"
'

# Apply the script to the requested VMs (all by default), except the router.
# The exit code is 1 if a VM failed.
failed=0
while read -r name _ role; do
  [[ $role == router ]] && continue
  if ((${#wanted[@]})) && [[ " ${wanted[*]} " != *" $name "* ]]; then
    continue
  fi
  if [[ $(state_of "$name") != running ]]; then
    printf '%-14s skipped (%s)\n' "$name" "$(state_of "$name")"
    continue
  fi
  script=$route_script
  ((undo)) && script=$undo_script
  result=$(vm_run "$name" "$script" | sed -n 's/^RESULT|//p' || true)
  printf '%-14s %s\n' "$name" "${result:-FAILED}"
  [[ $result == "routed via "* || $result == "direct route" ]] || failed=1
done < <(vm_list)

exit "$failed"
