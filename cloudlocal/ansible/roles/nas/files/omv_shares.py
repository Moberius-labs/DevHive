#!/usr/bin/env python3
"""Declare the envdev data volume, shared folders, and NFS exports in OpenMediaVault.

Usage: omv_shares.py FILESYSTEM_UUID '{"share": ["client IP", ...]}'
The script uses omv-rpc to create only missing resources through the web interface’s API.
"""
import json
import subprocess
import sys

# Identifier that tells OpenMediaVault to create a new object.
NEW = "fa4b1c66-ef79-11e5-87a0-0002b3a176b4"
# All clients write as user "vagrant" (UID 1000) and group "users" (GID 100).
OPTIONS = "rw,sync,no_subtree_check,all_squash,anonuid=1000,anongid=100"


# Call the OpenMediaVault API and return the decoded answer; stop on any error.
def rpc(service, method, params=None):
    cmd = ["omv-rpc", service, method]
    if params is not None:
        cmd.append(json.dumps(params))
    result = subprocess.run(cmd, capture_output=True, text=True)
    if result.returncode:
        sys.exit(f"omv-rpc {service} {method} failed: {result.stderr}")
    return json.loads(result.stdout) if result.stdout.strip() else None


def apply():
    """Apply pending changes as the "Apply" button does in the web interface."""
    rpc("Config", "applyChanges", {"modules": [], "force": False})


def main(uuid, wanted):
    changed = False

    fsname = f"/dev/disk/by-uuid/{uuid}"
    mount = rpc("FsTab", "getByFsName", {"fsname": fsname})
    if not mount:
        rpc("FileSystemMgmt", "setMountPoint", {"id": fsname})
        mount = rpc("FsTab", "getByFsName", {"fsname": fsname})
        changed = True
    apply()  # Mount the volume before creating folders on it.

    # Create the missing shared folders only, so the script can be run again.
    folders = {f["name"]: f for f in rpc("ShareMgmt", "enumerateSharedFolders")}
    for name in wanted:
        if name not in folders:
            folders[name] = rpc("ShareMgmt", "set", {
                "uuid": NEW, "name": name, "reldirpath": name,
                "comment": "envdev", "mntentref": mount["uuid"], "mode": "775",
            })
            changed = True

    # Existing NFS exports, identified by folder and client address.
    exports = {
        (s["sharedfolderref"], s["client"])
        for s in rpc("NFS", "getShareList", {"start": 0, "limit": None})["data"]
    }
    for name, clients in wanted.items():
        folder = folders[name]
        for client in clients:
            if (folder["uuid"], client) not in exports:
                rpc("NFS", "setShare", {
                    "uuid": NEW, "sharedfolderref": folder["uuid"],
                    "mntentref": folder["mntentref"], "client": client,
                    "options": OPTIONS, "extraoptions": "", "comment": "envdev",
                })
                changed = True

    # Enable the NFS service, then apply every pending change.
    if not rpc("NFS", "getSettings")["enable"]:
        rpc("NFS", "setSettings", {"enable": True, "versions": ["3", "4", "4.1", "4.2"]})
        changed = True
    apply()

    print("CHANGED" if changed else "OK")


if __name__ == "__main__":
    main(sys.argv[1], json.loads(sys.argv[2]))
