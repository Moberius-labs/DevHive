# Repository inventory and specifications

[Français](REPOSITORY_INVENTORY.md) · **English** · [Deutsch](REPOSITORY_INVENTORY_DE.md) · [Español](REPOSITORY_INVENTORY_ES.md)

## Purpose

This repository contains the configuration of a development environment based on Vagrant and VirtualBox.

## Main architecture

Vagrant runs a bootstrap script that installs Ansible in each virtual machine (VM). It then uses `ansible_local` to run the [main playbook](https://github.com/Moberius-labs/DevHive/blob/main/ansible/playbooks/site.yml). The playbook applies the `common` role, then the role specific to the VM.

The [script_install/](https://github.com/Moberius-labs/DevHive/tree/main/script_install) directory contains the manual installation scripts, the VM management utilities and some older scripts.

## Directory tree

| Path | Role |
|---|---|
| [../vagrantfile](https://github.com/Moberius-labs/DevHive/blob/main/vagrantfile) | Defines the VMs, their resources and their initial configuration. |
| [../ansible/](https://github.com/Moberius-labs/DevHive/tree/main/ansible) | Ansible configuration, main playbook and roles. |
| [../script_install/](https://github.com/Moberius-labs/DevHive/tree/main/script_install) | Shell scripts and utilities. |
| [../README.md](https://github.com/Moberius-labs/DevHive/blob/main/README.md) | Overview of the repository. |
| [DETAILS_EN.md](DETAILS_EN.md) | Detailed documentation. |
| [HOWTO_EN.md](HOWTO_EN.md) | Step-by-step procedures. |

The documentation is available in French, English (`_EN`), German (`_DE`) and Spanish (`_ES`). The French version of the detailed documentation is `docs/DETAILS_FR.md`.

## Ansible inventory

| Path | Role |
|---|---|
| [../ansible/ansible.cfg](https://github.com/Moberius-labs/DevHive/blob/main/ansible/ansible.cfg) | Local Ansible settings and role path. |
| [../ansible/inventory/hosts.ini](https://github.com/Moberius-labs/DevHive/blob/main/ansible/inventory/hosts.ini) | Local inventory for standalone runs. |
| [../ansible/playbooks/site.yml](https://github.com/Moberius-labs/DevHive/blob/main/ansible/playbooks/site.yml) | Main playbook, which applies `common`, then the role specific to the VM. |
| [../ansible/playbooks/roles/common/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/common) | Base packages, `/etc/hosts` and common account. |
| [../ansible/playbooks/roles/devc/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/devc) | C/C++ tools, tests and Python environment. |
| [../ansible/playbooks/roles/test/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/test) | C/C++ test and analysis tools. |
| [../ansible/playbooks/roles/postgresql/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/postgresql) | PostgreSQL roles and databases. |
| [../ansible/playbooks/roles/jenkins/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/jenkins) | Jenkins repository, installation and service. |
| [../ansible/playbooks/roles/gitlab/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/gitlab) | GitLab CE repository and installation. |
| [../ansible/playbooks/roles/docker/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/docker) | Docker Engine and Compose from the official Docker repository. |
| [../ansible/playbooks/roles/sonarqube/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/sonarqube) | Docker, PostgreSQL and SonarQube Community. |
| [../ansible/playbooks/roles/monitoring/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/monitoring) | Prometheus and Grafana through Docker Compose. |
| [../ansible/playbooks/roles/project/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/project) | Redmine and PostgreSQL for project and issue tracking. |
| [../ansible/playbooks/roles/nas/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/nas) | Management of the data disk, shared directories and NFS exports with OpenMediaVault 8. |
| [../ansible/playbooks/roles/logs/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/logs) | Central log server (rsyslog). |
| [../ansible/playbooks/roles/router/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/router) | NTP, DHCP, DNS and NAT routing. |
| [../ansible/playbooks/roles/web/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/web) | nginx and server home page in four languages. |

## VM specifications

| VM | IP address | Vagrant image | RAM | vCPU | Role |
|---|---|---|---|---|---|
| DevC | 192.168.47.5 | debian/bookworm64 | 4 GB | 6 | development machine |
| SrvTest | 192.168.47.6 | debian/bookworm64 | 1 GB | 2 | test environment |
| Srvbdd | 192.168.47.7 | debian/bookworm64 | 512 MB | 2 | PostgreSQL |
| Jenkins | 192.168.47.8 | debian/bookworm64 | 1 GB | 4 | continuous integration |
| Gitlab | 192.168.47.9 | debian/bookworm64 | 2.5 GB | 4 | GitLab |
| SrvSonar | 192.168.47.10 | debian/bookworm64 | 3 GB | 2 | SonarQube |
| SrvMonitoring | 192.168.47.11 | debian/bookworm64 | 1 GB | 2 | Prometheus and Grafana |
| SrvProject | 192.168.47.12 | debian/bookworm64 | 1 GB | 2 | project and issue tracking |
| SrvNas | 192.168.47.13 | bento/debian-13 | 1 GB | 2 | OpenMediaVault 8 NAS |
| SrvLog | 192.168.47.14 | debian/bookworm64 | 512 MB | 1 | central logs |
| SrvWeb | 192.168.47.15 | debian/bookworm64 | 512 MB | 1 | web server (nginx) |
| SrvRouter | 192.168.47.254 | debian/bookworm64 | 512 MB | 1 | NTP, DHCP, DNS, routing |

`DevC` includes Valgrind, GCC and Clang. The `envdev-sanitize-build` script configures CMake to enable AddressSanitizer (ASan) and UndefinedBehaviorSanitizer (UBSan).

The total number of allocated virtual processors may exceed the number of cores available on the host. Adjust the resources in [../vagrantfile](https://github.com/Moberius-labs/DevHive/blob/main/vagrantfile).

## Installation scripts

Vagrant does not call the manual installation scripts. The [detailed guide](DETAILS_EN.md#installation-scripts) describes how to use them.

The older installation scripts for JDK 7 and 8, Maven, Tomcat, GlassFish, Firefox, nginx and Xfce, as well as `closure.sh`, have been tried in an isolated Debian 12 system, but not on a VM.

## Points to watch

- Some older scripts install versions that are no longer maintained (Firefox 68, Tomcat 8.5, GlassFish 3.1, JDK 7).
- The repository has no complete continuous integration pipeline.
- Supply passwords and other secrets from outside the repository, or replace the default values.

## Checks on the host

```sh
vagrant validate
bash -n script_install/*.sh
```

Checking the syntax of the shell scripts guarantees neither that the packages are available nor that the installation succeeds in the VMs.
