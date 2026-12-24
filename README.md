![DevHive: A complete software development environment on Vagrant](docs/banner_EN.svg)

# DevHive

[Français](README_FR.md) · **English** · [Deutsch](README_DE.md) · [Español](README_ES.md)

**DevHive** sets up a local development and integration environment with Vagrant, VirtualBox and Debian. All virtual machines (VMs) run Debian 12, except the network-attached storage server (NAS), which runs Debian 13.

## Documentation

| Document | Contents |
|---|---|
| [HOWTO](docs/HOWTO_EN.md) | getting started, development, using the NAS and the web services, troubleshooting |
| [Architecture](docs/ARCHITECTURE_EN.md) | overview diagram, traffic between the VMs and web service forwarding |
| [Detailed description](docs/DETAILS_EN.md) | machines, storage, network and scripts |
| [DevC and SrvTest packages](docs/PACKAGES_EN.md) | installed packages, sorted by type and priority |
| [Repository inventory](docs/REPOSITORY_INVENTORY_EN.md) | directory tree, Ansible roles and VM specifications |

To [connect VS Code to a VM](docs/HOWTO_EN.md#using-vs-code-from-the-host), run `./script_install/vscode_setup.sh --open` on the host.

To **open the server home page**, run `vagrant up SrvRouter SrvWeb`, then go to `http://localhost:8000` or `http://192.168.47.15`.

## Architecture

[![DevHive architecture](docs/architecture_EN.svg)](docs/architecture_EN.svg)

Click the image to enlarge it. [docs/ARCHITECTURE_EN.md](docs/ARCHITECTURE_EN.md) describes the traffic and ports in detail.

Vagrant and Ansible configure each VM in four steps.

1. Vagrant creates the virtual machine.
2. A bootstrap script installs Ansible and `python3-apt`.
3. Vagrant uses `ansible_local` to run the [main playbook](ansible/playbooks/site.yml) inside the VM as `root`.
4. Ansible applies the `common` role, then the role specific to the VM.

The scripts in [script_install/](script_install/) allow manual installation. They are described in [docs/DETAILS_EN.md](docs/DETAILS_EN.md#installation-scripts).

## Machines

| VM | Address | Ansible role | RAM | vCPU | Purpose |
|---|---|---|---|---|---|
| DevC | 192.168.47.5 | `devc` | 4 GB | 6 | C, C++ and Python development with Docker |
| SrvTest | 192.168.47.6 | `test` | 1 GB | 2 | testing and analysis with Docker |
| Srvbdd | 192.168.47.7 | `postgresql` | 512 MB | 2 | PostgreSQL database |
| Jenkins | 192.168.47.8 | `jenkins` | 1 GB | 4 | continuous integration (Java 21) |
| Gitlab | 192.168.47.9 | `gitlab` | 2.5 GB | 4 | source code management |
| SrvSonar | 192.168.47.10 | `sonarqube` | 3 GB | 2 | code analysis with SonarQube (port 9000) |
| SrvMonitoring | 192.168.47.11 | `monitoring` | 1 GB | 2 | monitoring with Prometheus (port 9090) and Grafana (port 3000) |
| SrvProject | 192.168.47.12 | `project` | 1 GB | 2 | project and issue tracking with Redmine (port 3000) |
| SrvNas | 192.168.47.13 | `nas` | 1 GB | 2 | OpenMediaVault 8 NAS (Debian 13) with the NFS shares `dev`, `test` and `data` |
| SrvLog | 192.168.47.14 | `logs` | 512 MB | 1 | central log server (rsyslog, TCP port 514) |
| SrvWeb | 192.168.47.15 | `web` | 512 MB | 1 | hosting of the server home page |
| SrvRouter | 192.168.47.254 | `router` | 512 MB | 1 | NTP, DHCP, DNS and routing for the private network |

## Requirements

Install Vagrant (version 2.4 or later) and VirtualBox (version 7 or later) on the host computer. Make sure you have Internet access to download the packages and VM images.

Before starting several VMs at once, check that the host has enough memory, processor cores and disk space for the [profile you choose](#resources).

## Resources

Choose a profile according to the VMs you need.

| Profile | Machines to start | Memory | Virtual processors |
|---|---|---|---|
| Development | SrvRouter, SrvLog, SrvNas, SrvWeb and DevC | about 6.5 GB | 11 |
| Continuous integration | The five VMs of the “Development” profile, plus Jenkins, Gitlab and SrvSonar | about 13 GB | 21 |
| Full | All 12 VMs | about 16.5 GB | 29 |

These figures are the resources allocated in the [`vagrantfile`](vagrantfile). The actual needs of each profile have yet to be checked.

If a VM has no swap space, Ansible creates a 1 GB swap file during installation. Ansible also configures GitLab to limit its memory use.

If a VM runs out of memory, increase its `:ram` value in the `vagrantfile`. Then run `vagrant reload <VM>` on the host, replacing `<VM>` with the name of the machine.

Virtual disks take up more space on the host as they fill up. The `DevC` disk and the NAS data disk can each grow to 100 GB. For the other Debian 12 VMs, the limit is 20 GB per disk.

On Windows, you can [store the virtual disks on a drive other than `C:`](docs/HOWTO_EN.md#choosing-the-disk-on-windows-and-limiting-wsl-memory).

## Getting started

On the host, go to the root of the repository. Install the `vagrant-hostsupdater` plugin, check the configuration, then start the VMs of the “Development” profile in the order shown.

```sh
vagrant plugin install vagrant-hostsupdater
vagrant validate
vagrant up SrvRouter
vagrant up SrvLog
vagrant up SrvNas
vagrant up SrvWeb
vagrant up DevC
vagrant ssh DevC
```

The `vagrant ssh DevC` command opens a session on `DevC`. Type `exit` to return to the host terminal.

Without arguments, `vagrant up` starts all 12 VMs. To update only the configuration of `DevC`, run the following two commands on the host. The first synchronises the repository files and the second runs Ansible in the VM.

```sh
vagrant rsync DevC && vagrant provision DevC
```

The [ansible/](ansible/) directory contains the Ansible configuration. The roles are in [ansible/playbooks/roles/](ansible/playbooks/roles/).

## NAS storage

The VMs mount the NAS shares on first access.

| VM | Local directory | Share |
|---|---|---|
| DevC | `/home/vagrant/Devel` | `dev` |
| SrvTest | `/home/vagrant/Devel` | `test` |
| All VMs except SrvNas | `/mnt/nas` | `data` |

Start the NAS with `vagrant up SrvNas` before using these directories. To open the web interface, go to `http://192.168.47.13` and log in to the `admin` account with the initial password `openmediavault`. **Change this password the first time you log in.**

**Back up your data before running `vagrant destroy SrvNas`.** This command also erases the NAS data disk.

## Logs, time and network

- **Logs** — `SrvLog` collects the logs of the other VMs in `/var/log/remote/<machine>/<program>.log` and keeps them for 14 days. If `SrvLog` is unavailable, each VM keeps up to 200 MB of logs waiting to be sent.
- **Time** — `SrvRouter` uses chrony to provide the time to the other VMs. The Debian time servers take over if needed.
- **DHCP and DNS** — `SrvRouter` gives each new machine on the private network an address between `192.168.47.100` and `192.168.47.200`. It also resolves the names of the VMs.
- **Routing** — Machines added to the private network reach the Internet through `SrvRouter` (NAT). VMs managed by Vagrant keep their fixed address and only use the router after you run `route_via_router.sh`.

On the host, run `VBoxManage list dhcpservers` to check that the VirtualBox DHCP server is disabled on the private network. Only `SrvRouter` should assign IP addresses there by DHCP.

## Inventory and routing

On the host, open a terminal at the root of the repository. On Windows, use WSL or Git Bash. Choose the command that matches what you want to do.

```sh
# List the VMs and configure them to send their logs to SrvLog
./script_install/inventory_vms.sh

# Save the inventory without changing the log configuration
./script_install/inventory_vms.sh --inventory-only --csv inventory.csv

# Route the VMs’ Internet traffic through SrvRouter
./script_install/route_via_router.sh

# Restore direct Internet access for DevC
./script_install/route_via_router.sh --undo DevC
```

Once routing is enabled, keep `SrvRouter` running so that the VMs concerned keep their Internet access. DNS queries and SSH connections still go through the Vagrant NAT interface.

## Access to web services

The addresses below only work on the host. To reach a service, start `SrvRouter` and the VM that hosts the service. If you change the forwarding rules in the `WEB_FORWARDS` list of the `vagrantfile`, run `vagrant reload --provision SrvRouter`.

| Address on the host | Service |
|---|---|
| `http://localhost:8080` | Jenkins |
| `http://localhost:8081` | GitLab |
| `http://localhost:9000` | SonarQube |
| `http://localhost:3000` | Grafana |
| `http://localhost:9090` | Prometheus |
| `http://localhost:3001` | Redmine |
| `http://localhost:8088` | OpenMediaVault |
| `http://localhost:8000` | server home page |

## Development and testing

The C++ tests use Catch2 v2 (Debian package `catch2`). To build a CMake project and run its tests, run the following commands at the root of the project.

```sh
cmake -S . -B build
cmake --build build
cd build && ctest --output-on-failure
```

`DevC` provides Valgrind as well as the AddressSanitizer and UndefinedBehaviorSanitizer tools of GCC and Clang. The following script enables these last two tools at build time.

```sh
envdev-sanitize-build /chemin/source /chemin/build
```

## Security and limitations

The repository contains no production secrets. Before using it outside a trusted local network, replace the default passwords and check which services are exposed on the network.

The private Docker registry (`install_srvregistry.sh`) is not part of the Ansible configuration.
