# Local cloud HOWTO

[Français](HOWTO_FR.md) · **English** · [Deutsch](HOWTO_DE.md) · [Español](HOWTO_ES.md)

[Getting started](GETTING_STARTED_EN.md) · [FAQ](FAQ_EN.md)

> Procedures taken from the code, not yet tried on a server. The `start.sh` commands take `vm` or `lxc` depending on your model.

## Connect

| Machine | Internal address | | Machine | Internal address |
|---|---|---|---|---|
| dev | `.5` | | project | `.12` |
| test | `.6` | | storage | `.13` |
| database | `.7` | | logs | `.14` |
| ci | `.8` | | portal | `.15` |
| git | `.9` | | apps | `.16` |
| quality | `.10` | | lab | `.20` |
| monitoring | `.11` | | router | `.254` |

The network is `192.168.47.0/24`. You go through the router:

```sh
ssh -J dev@<router> dev@192.168.47.5
```

For VS Code (Remote - SSH), add to `~/.ssh/config`:

```
Host cloud-dev
    HostName 192.168.47.5
    User dev
    ProxyJump dev@<router>
```

## Web services and accounts

| Address | Service | Account | Password |
|---|---|---|---|
| `:8000` | status page | none | |
| `:8001` | your applications | depends on the application | |
| `:8080` | Jenkins | to create | `/var/lib/jenkins/secrets/initialAdminPassword` on `ci` |
| `:8081` | GitLab | `root` | `vault_gitlab_root_password` |
| `:9000` | SonarQube | `admin` | `vault_sonar_admin_password` |
| `:3000` | Grafana | `admin` | `vault_grafana_admin_password` |
| `:9090` | Prometheus | none | |
| `:3001` | Redmine | `admin` | `vault_redmine_admin_password` |
| `:8088` | OpenMediaVault | `admin` | `vault_omv_admin_password` |

Each address uses that of the router: `http://<router>:8080`. To read the passwords, on the control machine:

```sh
ansible-vault view --vault-password-file ~/.cloudlocal-vault-pass cloudlocal/ansible/group_vars/all/vault.yml
```

## Build for several architectures

On `dev`:

```sh
cmake -S . -B build/arm64 -G Ninja --toolchain /usr/local/share/cloudlocal/aarch64.cmake
cmake --build build/arm64
qemu-aarch64 build/arm64/my_program
```

For 32-bit ARM, use `armhf.cmake` and `qemu-arm`. Cross-compiled binaries are statically linked. The Catch2 tests are built natively only.

## Publish an application

1. On `dev`, build and push the image (the [example](../examples/hello-web/Containerfile) works):
   ```sh
   podman login ci.cloudlocal.lan:5000       # account dev, vault_registry_password
   podman build -t ci.cloudlocal.lan:5000/hello-web:1 .
   podman push ci.cloudlocal.lan:5000/hello-web:1
   ```
2. On the control machine, declare it in `cloudlocal/ansible/group_vars/all/main.yml`:
   ```yaml
   applications:
     - name: hello
       image: ci.cloudlocal.lan:5000/hello-web:1
       port: 8000
       env:
         GREETING: hello
         DB_PASSWORD: "{{ vault_db_apps_password }}"
   ```
3. Run `./cloudlocal/start.sh vm step9`, then open `http://<router>:8001/hello/`.

Never write a clear-text password in `main.yml`: git tracks this file. Use a `vault_...` variable.

Static pages: copy them to `/srv/apps/static/<site>/` on `apps`.

## Change the machines

| Need | File in `cloudlocal/ansible/group_vars/all/` | Then |
|---|---|---|
| Add a package | `packages.yml` | `start.sh vm step5` (or the step concerned) |
| Change memory, processors, disk | `vm_types.yml` | `start.sh vm` |
| Change a container version | `main.yml`, `images` section | the step of the service |
| Forward a port | `main.yml`, `web_forwards` | `start.sh vm step4` |

A disk can be enlarged, not shrunk.

## Back up and restore

Proxmox Backup Server must run on the second machine. On the Proxmox server:

```sh
PBS_SERVER=<address> PBS_PASSWORD=<password> PBS_FINGERPRINT=<fingerprint> \
  ./cloudlocal/proxmox/06-configure-backup.sh
./cloudlocal/proxmox/06-restore-test.sh 1005          # a VM
./cloudlocal-lxc/proxmox/06-restore-test-ct.sh 1005   # a container
```

The ID of a guest is `1000` plus the last byte of its address. Also back up, outside the cloud, `~/.cloudlocal-vault-pass`, `vault.yml`, `terraform.tfvars` and `terraform.tfstate`.

## Monitor and read the logs

- Alerts: `http://<router>:9090/alerts` (no notification).
- Central logs: on `logs`, `/var/log/remote/<machine>/`.
- A service in a container: `systemctl status sonarqube`, `journalctl -u sonarqube`.

## Connect from one machine to another

Step 9 (`./cloudlocal/start.sh <vm|lxc> step9`) creates two passwordless SSH accesses:

| From | User | To |
|---|---|---|
| `dev` | your account | `test`, `apps` |
| `ci` | `jenkins` | `test`, `apps` |

On `dev`, `ssh test` is enough. Each private key stays on its machine and is only accepted from its address. To change the accesses, edit `ssh_trust` in `cloudlocal/ansible/group_vars/all/main.yml`, then run step 9 again. Removing an entry does not delete an installed key: remove it from `~/.ssh/authorized_keys` on the target.
