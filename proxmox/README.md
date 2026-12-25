# Proxmox deployment scaffold

This directory contains the first deployment contract for running DevHive on Proxmox VE. It is intentionally provider-neutral until the target Proxmox VE version and storage model are confirmed.

## Files

- variables.example.yml: non-secret inventory of the node, bridges, networks and VM profiles.
- ../docs/PROXMOX_ARCHITECTURE.md: architecture, migration plan and acceptance criteria.

## Recommended workflow

1. Copy variables.example.yml to a private working directory and replace example values.
2. Create a Debian or Ubuntu cloud-init template on Proxmox and record its VM ID.
3. Export PM_API_URL, PM_API_TOKEN_ID and PM_API_TOKEN_SECRET only in the deployment shell or CI secret store.
4. Generate an OpenTofu plan that clones the template and creates the VMs described by the variables file.
5. Apply only after reviewing the plan; then run the Ansible roles against the resulting inventory.
6. Take a backup and test restoration before enabling automatic startup.

## Safety rules

- Never commit variables.yml, API tokens, passwords or SSH private keys.
- Do not expose the Proxmox API directly to the services VLAN or the public Internet.
- A single Proxmox node is a development profile and has no HA guarantee.
- PostgreSQL data and backups need storage independent from the Proxmox system disk.

The Terraform/OpenTofu module and Ansible roles are the next implementation increment. No production deployment is claimed by this scaffold.
