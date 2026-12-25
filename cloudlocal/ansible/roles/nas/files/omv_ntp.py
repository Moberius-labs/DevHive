#!/usr/bin/env python3
"""Put the envdev NTP server first in the OpenMediaVault time settings.

Usage: omv_ntp.py ADDRESS
"""
import json
import subprocess
import sys


# Call the OpenMediaVault API and return the decoded answer; stop on any error.
def rpc(service, method, params=None):
    cmd = ["omv-rpc", service, method]
    if params is not None:
        cmd.append(json.dumps(params))
    result = subprocess.run(cmd, capture_output=True, text=True)
    if result.returncode:
        sys.exit(f"omv-rpc {service} {method} failed: {result.stderr}")
    return json.loads(result.stdout) if result.stdout.strip() else None


def main(server):
    # Change the settings only when the server is not already the first one.
    current = rpc("System", "getTimeSettings")
    servers = current["ntptimeservers"].replace(",", " ").replace(";", " ").split()
    changed = not current["ntpenable"] or servers[:1] != [server]
    if changed:
        rpc("System", "setTimeSettings", {
            "timezone": current["timezone"],
            "ntpenable": True,
            "ntptimeservers": ",".join([server] + [s for s in servers if s != server]),
            "ntpclients": current["ntpclients"],
        })
    rpc("Config", "applyChanges", {"modules": [], "force": False})
    print("CHANGED" if changed else "OK")


if __name__ == "__main__":
    main(sys.argv[1])
