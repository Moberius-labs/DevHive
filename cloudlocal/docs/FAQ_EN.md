# Local cloud FAQ

[Français](FAQ_FR.md) · **English** · [Deutsch](FAQ_DE.md) · [Español](FAQ_ES.md)

[Getting started](GETTING_STARTED_EN.md) · [HOWTO](HOWTO_EN.md)

> The local cloud has not yet run on a server: the troubleshooting answers are leads taken from the code.

## Choosing

**VM or LXC?** Start with VMs. Containers use less, but share the kernel of the server, do not mount the NAS and are less proven for Podman and GitLab.

**Can I change model?** Yes, but you have to back up the data, destroy the guests, then deploy again.

**Do I need two servers?** Not to run it. The second machine holds the backups.

**Is RAID 0 safe?** Not for data: one failed disk loses everything. Back up elsewhere.

**Does SonarQube analyse C++?** Not the Community edition. Use `clang-tidy` and `cppcheck`.

**Is Docker available?** No, Podman replaces it. The commands are almost the same.

## Passwords

**Where are they?** In `vault.yml`, encrypted. See the [HOWTO](HOWTO_EN.md#web-services-and-accounts).

**I lost `~/.cloudlocal-vault-pass`.** The secrets can no longer be read. They have to be generated again and changed service by service.

**`vault_db_apps_password` is undefined.** Your `vault.yml` is older than the `apps` server. Add the variable with `ansible-vault edit`.

## Troubleshooting

| Symptom | Lead |
|---|---|
| Terraform answers `401` | token wrongly copied into `terraform.tfvars` |
| Terraform cannot find template 9000 | run `02-create-template.sh` again |
| Ansible reaches no internal machine | check the router address and `ssh dev@<router>` |
| `apt` fails on an internal machine | the router is not configured: run `step4` |
| SonarQube keeps restarting | `lxc` model: run `02-download-ct-template.sh`, which sets `vm.max_map_count` on the server |
| A container service is slow to start | the first start downloads the image; see `journalctl -u <service>` |
| An application answers `502` | the `app-<name>` service is stopped or its `port` is wrong |
| An application loses its links or styles | it must work under `/<name>/` |
| GitLab links do not open | GitLab announces `git.cloudlocal.lan`, unknown outside the cloud |
| `terraform destroy` refuses to finish | the `storage` machine is protected on purpose: back it up before removing `prevent_destroy` |

## Limits to know

- Web services use HTTP without TLS, except the image registry.
- Logs are not encrypted on the internal network.
- No high availability: if the server stops, everything stops.
