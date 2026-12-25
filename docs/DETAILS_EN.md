![DevHive: A complete software development environment on Vagrant](banner_EN.svg)

# DevHive

[Français](DETAILS_FR.md) · **English** · [Deutsch](DETAILS_DE.md) · [Español](DETAILS_ES.md)

[Main README](https://github.com/Moberius-labs/DevHive/blob/main/README.md) · **[HOWTO](HOWTO_EN.md)** · [Repository inventory](REPOSITORY_INVENTORY_EN.md)

**DevHive** is a local development and integration environment based on Vagrant, VirtualBox and Debian. All virtual machines (VMs) run Debian 12, except the network-attached storage server (NAS), which runs Debian 13.

## Architecture

Vagrant and Ansible configure each VM in four steps.

1. Vagrant creates the virtual machine.
2. A bootstrap script installs Ansible and `python3-apt`.
3. Vagrant uses `ansible_local` to run the [main playbook](https://github.com/Moberius-labs/DevHive/blob/main/ansible/playbooks/site.yml) in the VM as the `root` user.
4. Ansible applies the `common` role, then the role specific to the VM.

The `docker` role is shared by the VMs that use containers.

## Machines and roles

| VM | IP address | Role | RAM | vCPU | Purpose |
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

## Host requirements

Install Vagrant (version 2.4 or later) and VirtualBox (version 7 or later) on the host computer. Make sure you have Internet access to download the packages and VM images.

Before starting several VMs at once, check that the host has enough memory, processor cores and disk space for the [chosen profile](#resources).

Then install the `vagrant-hostsupdater` plugin.

```sh
vagrant plugin install vagrant-hostsupdater
```

## Resources

| Profile | Machines to start | Memory | Virtual processors |
|---|---|---|---|
| Development | SrvRouter, SrvLog, SrvNas, SrvWeb, DevC | about 6.5 GB | 11 |
| Continuous integration | The five VMs of the “Development” profile, plus Jenkins, Gitlab and SrvSonar | about 13 GB | 21 |
| Full | All 12 VMs | about 16.5 GB | 29 |

These figures are the resources allocated in the [`../vagrantfile`](https://github.com/Moberius-labs/DevHive/blob/main/vagrantfile). The actual needs of each profile have yet to be checked.

If a VM has no swap space, Ansible creates a 1 GB swap file during installation. Ansible also configures GitLab to limit its memory use.

If a VM runs short of memory, increase the value of the `:ram` parameter in the `vagrantfile`. Then run `vagrant reload <VM>` on the host, replacing `<VM>` with the name of the machine.

The virtual disks take up more and more space on the host as they fill up. The `DevC` disk and the NAS data disk each have a maximum capacity of 100 GB. For the other Debian 12 VMs, the maximum capacity is 20 GB per disk.

## Usage

From the root of the repository on the host, start the NAS, then the development and test VMs. The last command opens an SSH session on `DevC`.

```sh
vagrant validate
vagrant up SrvNas            # The NAS hosts the working directories of DevC and SrvTest.
vagrant up DevC SrvTest
vagrant ssh DevC
```

Type `exit` to return to the host terminal before running another Vagrant command.

- To start all 12 VMs, run `vagrant up` without arguments.
- To apply changes made to the Ansible roles to `DevC`, run `vagrant rsync DevC && vagrant provision DevC`.
- If you changed the resources of `DevC` in the `vagrantfile`, run `vagrant reload --provision DevC`.

## Storage on the NAS

**Without the NAS** — To use `DevC` on its own, run `ENVDEV_NAS=off vagrant up DevC` (PowerShell: `$env:ENVDEV_NAS="off"` before `vagrant up DevC`). `~/Devel` is then a directory on the local disk and `/mnt/nas` is not mounted. The VM remembers this choice; `ENVDEV_NAS=on` restores the shares at a provisioning run. On an existing VM: `vagrant rsync DevC`, then `ENVDEV_NAS=off vagrant provision DevC`. Files already stored on the NAS stay there and are not copied to the VM.

| VM | Local directory | Share |
|---|---|---|
| DevC | `/home/vagrant/Devel` | `dev` |
| SrvTest | `/home/vagrant/Devel` | `test` |
| All VMs except SrvNas | `/mnt/nas` | `data` |

- The shares are mounted on first access. A VM starts even if the NAS is off.
- On the NAS, files created from the VMs belong to the `vagrant` account.
- Open `http://192.168.47.13` and sign in to the `admin` account with the initial password `openmediavault`. **Change this password the first time you sign in.**
- The data is stored on a separate 100 GB disk. Back up your data before running `vagrant destroy SrvNas`, because this command also erases that disk.
- To avoid slow builds on an NFS share, put the build directory on the local disk (`cmake -S ~/Devel/my_project -B ~/build`).

## Logs, time and network

- **Logs** — `SrvLog` collects the logs of the other VMs in `/var/log/remote/<machine>/<programme>.log` and keeps them for 14 days. If `SrvLog` is unavailable, each VM keeps up to 200 MB of logs waiting to be sent.
- **Time** — `SrvRouter` uses chrony to provide the time to the other VMs. The Debian time servers take over if needed.
- **DHCP and DNS** — `SrvRouter` assigns each new machine on the private network an address between `192.168.47.100` and `192.168.47.200`. It also resolves the names of the VMs.
- **Routing** — Machines added to the private network reach the Internet through `SrvRouter` (NAT). The VMs managed by Vagrant keep their fixed address and only go through the router after `route_via_router.sh` has been run.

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

After enabling routing, leave `SrvRouter` running so that the VMs concerned keep their Internet access. DNS queries and SSH connections still go through the Vagrant NAT interface.

## Accessing the web services

The addresses below only work on the host. To access a service, start `SrvRouter` and the VM that hosts the service. If you change the forwarding rules in the `WEB_FORWARDS` list of the `vagrantfile`, run `vagrant reload --provision SrvRouter`.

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

On `DevC` and `SrvTest`, you have Docker, Valgrind and the Catch2, Criterion and CppUnit test libraries. The lcov and gcovr tools measure code coverage. The Python virtual environment (`~/.venv/envdev`) includes `pytest` and Robot Framework.

`DevC` also provides GCC, Clang, the `clang-format`, `clang-tidy` and `clangd` tools, as well as debuggers and profiling tools.

The C++ tests use Catch2 v2 (Debian package `catch2`). To build a CMake project and run its tests, run the following commands at the root of the project.

```sh
cmake -S . -B build
cmake --build build
cd build && ctest --output-on-failure
```

The following script builds a project with AddressSanitizer and UndefinedBehaviorSanitizer.

```sh
envdev-sanitize-build /path/to/source /path/to/build
```

## Installation scripts

Vagrant uses Ansible to configure the VMs. The installation scripts in [../script_install/](https://github.com/Moberius-labs/DevHive/tree/main/script_install) also let you install the software manually on an existing machine, as the `root` user. The utilities marked “from the host” run on the physical machine.

| Script | Role |
|---|---|
| [install_libs_devC.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/install_libs_devC.sh) | installs the development tools and libraries, then Docker |
| [tools_python_install_devC.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/tools_python_install_devC.sh) | creates the Python virtual environment `~/.venv/envdev` |
| [tools_test_install_devC.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/tools_test_install_devC.sh) | installs the test and analysis tools, `pytest` and Robot Framework, then Docker |
| [install_docker.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/install_docker.sh) | installs Docker Engine and Docker Compose |
| [install_srvnas.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/install_srvnas.sh) | installs the OpenMediaVault NAS (Debian 13) with the `nas` role; name the blank data disk with `DATA_DISK=/dev/sdX` |
| [mount_nas.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/mount_nas.sh) | mounts the NAS shares (`sudo ./mount_nas.sh dev` or `test`) |
| [inventory_vms.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/inventory_vms.sh) | lists the VMs and configures them to send their logs to `SrvLog` (from the host) |
| [route_via_router.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/route_via_router.sh) | configures the VMs to reach the Internet through `SrvRouter` (from the host) |
| [vscode_setup.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/vscode_setup.sh) | configures the VS Code SSH connection to the VMs (from the host) |
| [install_srvbdd.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/install_srvbdd.sh) | installs PostgreSQL |
| [install_p1jenkins.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/install_p1jenkins.sh) | installs Java 21, Jenkins and Docker |
| [install_srvgitlab.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/install_srvgitlab.sh) | installs GitLab CE |
| [install_srvsonarqube.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/install_srvsonarqube.sh) | installs SonarQube with Docker Compose |
| [install_srvregistry.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/install_srvregistry.sh) | installs a private Docker registry (not managed by Ansible) |

The other scripts are older and Vagrant does not use them. Those that install Tomcat, GlassFish, Maven, Firefox, nginx, Xfce, JDK 7 and 8 and the VS Code server have been repaired for Debian 12, as have those that configure the `mober` account and the `/etc/hosts` file. Tomcat 8.5, GlassFish 3.1, Maven 3.5, Firefox 68 and JDK 7 and 8 are old versions. The `closure.sh` script cleans up a VM, then shuts it down.

## Security and limitations

The repository contains no production secrets. Before any use outside a trusted local network, replace the default passwords and check which services are exposed on the network.

The private Docker registry is not part of the Ansible configuration.
