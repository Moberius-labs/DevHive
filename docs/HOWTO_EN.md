# DevHive environment practical guide

[Français](HOWTO.md) · **English** · [Deutsch](HOWTO_DE.md) · [Español](HOWTO_ES.md)

[Overview](https://github.com/Moberius-labs/DevHive/blob/main/README.md) · [Detailed description](DETAILS_EN.md) · [Repository inventory](REPOSITORY_INVENTORY_EN.md)

In this guide, the **host** is the computer on which you run Vagrant. Vagrant creates **virtual machines** (VMs) on it that run Debian.

> These procedures describe the configuration in the repository. They have not yet been tested end to end on the VMs.

## Contents

1. [Preparing the host](#1-preparing-the-host)
2. [First start](#2-first-start)
3. [Managing the VMs day to day](#3-managing-the-vms-day-to-day)
4. [Developing and testing](#4-developing-and-testing)
5. [Using the NAS](#5-using-the-nas)
6. [Accessing the web services](#6-accessing-the-web-services)
7. [Managing the inventory, logs, time and network](#7-managing-the-inventory-logs-time-and-network)
8. [Changing the environment](#8-changing-the-environment)
9. [Troubleshooting](#9-troubleshooting)
10. [Known limitations](#10-known-limitations)

## 1. Preparing the host

You need Internet access, Git, Vagrant (version 2.4 or later) and VirtualBox (version 7 or later).

### Choosing the disk on Windows and limiting WSL memory

If drive `C:` is short of space, you can store the virtual disks on another drive. Once VirtualBox is installed, run the following commands in PowerShell **before starting the first VM**. Adapt the paths to the drive you choose. This example uses drive `D:`. If Vagrant is already installed, skip the last command.

```powershell
& "$env:ProgramFiles\Oracle\VirtualBox\VBoxManage.exe" setproperty machinefolder "D:\VirtualBox VMs"
setx VAGRANT_HOME "D:\vagrant.d"
winget install Hashicorp.Vagrant
```

Open a new terminal for the change to `VAGRANT_HOME` to take effect.

If you use WSL at the same time as the VMs, you can limit its memory use with the `memory=` setting in the `.wslconfig` file.

### Cloning the repository and checking the configuration

In every `git clone` command in this guide, replace `<repository-url>` with the URL of the repository, without the angle brackets. Likewise, replace `<VM>` with the name of the machine concerned, for example `DevC`.

```sh
vagrant --version
vagrant plugin install vagrant-hostsupdater
git clone <repository-url> devhive
cd devhive
vagrant validate
```

### Choosing which VMs to start

The table shows the total resources allocated to the VMs of each profile.

| Profile | Machines to start | Memory | Virtual processors |
|---|---|---|---|
| Development | SrvRouter, SrvLog, SrvNas, SrvWeb and DevC | about 6.5 GB | 11 |
| Continuous integration | The five VMs of the “Development” profile, plus Jenkins, Gitlab and SrvSonar | about 13 GB | 21 |
| Full | All 12 VMs | about 16.5 GB | 29 |

The [`vagrantfile`](https://github.com/Moberius-labs/DevHive/blob/main/vagrantfile) defines the resources of each VM. Use `:ram` to set the amount of memory (in MB) and `:cpu` to choose the number of virtual processors.

If a VM has no swap space, Ansible creates a 1 GB swap file during installation. To reduce GitLab’s memory use, Ansible limits the web server to a single process and disables the built-in monitoring.

If a lack of memory slows down a VM or causes processes to be killed, increase the `:ram` value for that VM, then run `vagrant reload <VM>`.

## 2. First start

On the host, go to the root of the repository and start the VMs of the “Development” profile in the order shown. The first time, allow for the installation of Ansible and of the software specific to each VM.

```sh
vagrant up SrvRouter      # Clock synchronisation, DHCP, DNS and routing
vagrant up SrvLog         # Central log server
vagrant up SrvNas         # File sharing
vagrant up SrvWeb         # Server home page
vagrant up DevC           # Development machine
vagrant ssh DevC
```

The last command opens an SSH session on `DevC`. A coloured banner shows the name, address and purpose of the VM. To return to the host terminal, type `exit`.

The banner is available in French, English, German and Spanish. It follows the language sent by your SSH connection or, failing that, the language of the host when the VM was configured. To choose another one, run `echo en > ~/.envdev_lang` in the VM with `fr`, `en`, `de` or `es`.

You can start the other VMs as needed, for example with `vagrant up Jenkins`. If you add a VM to the `vagrantfile`, remember to [update the NAS permissions](#adding-a-vm).

## 3. Managing the VMs day to day

Run the `vagrant` commands at the root of the repository on the host. The examples below use `DevC`. To work on another VM, replace `DevC` with its name.

| Action | Command to run on the host |
|---|---|
| Show the state of all VMs | `vagrant status` |
| Open an SSH session | `vagrant ssh DevC` |
| Stop the VM | `vagrant halt DevC` |
| Restart the VM | `vagrant reload DevC` |
| Copy repository changes to the VM and apply the configuration | `vagrant rsync DevC && vagrant provision DevC` |
| Restart the VM after changing its memory, disk or network | `vagrant reload --provision DevC` |
| Delete the VM and its local data | `vagrant destroy DevC` |

Vagrant copies the repository from the host to the `/vagrant` directory of the VM. **Changes you make in that directory are not copied back to the host.**

After changing files on the host, update the copy in the VM with `vagrant rsync` or `vagrant reload`. If you run `vagrant provision` directly, Ansible will still use the old copy.

## 4. Developing and testing

### Choosing the working directory

To open a session on `DevC`, run `vagrant ssh DevC` on the host. In the SSH session, clone the repository into `~/Devel`. This directory is on the network-attached storage server (NAS).

```sh
cd ~/Devel
git clone <repository-url> devhive
```

### Building and running the tests

Keep the sources on the NAS and build the project on the local disk of `DevC`. This avoids transferring intermediate files over the network at every build.

```sh
cd ~/Devel/my_project
cmake -S . -B ~/build -G Ninja
cmake --build ~/build
cd ~/build && ctest --output-on-failure
```

To build only the program and its libraries, add `-DBUILD_TESTING=OFF` to the first `cmake` command and skip the last line.

### Adding a test

C++ tests can use Catch2 v2. In your project, create the file `test/test_example.cpp` with the following code.

```cpp
#include <catch2/catch.hpp>

TEST_CASE("test description", "[example]")
{
    REQUIRE(1 + 1 == 2);
}
```

Then open `test/CMakeLists.txt`. In the `add_executable` call, add `test_example.cpp` to the list of source files. Rebuild the project and run the tests again.

### Finding errors in C++ code

**Invalid memory accesses and undefined behaviour**

On `DevC`, build the project with AddressSanitizer and UndefinedBehaviorSanitizer, then run the resulting program.

```sh
envdev-sanitize-build ~/Devel/my_project ~/build-san
```

**Memory leaks**

Run Valgrind, replacing `./my_program` with the path to your executable.

```sh
valgrind --leak-check=full ./my_program
```

**Static analysis**

To use `clang-tidy`, first add `-DCMAKE_EXPORT_COMPILE_COMMANDS=ON` to the CMake configuration command. Then replace `file.cpp` with the path to the file to analyse.

```sh
clang-tidy -p ~/build file.cpp
```

### Running Python tests

On `DevC` and `SrvTest`, the Python virtual environment contains `pytest` and Robot Framework. In your project directory, activate this environment, then run the tests.

```sh
source ~/.venv/envdev/bin/activate
pytest
```

On `DevC`, you can also check code quality with Ruff.

```sh
ruff check .
```

### Checking that Docker works

On `DevC` and `SrvTest`, log in to the `vagrant` account and start the test container without `sudo`.

```sh
docker run --rm hello-world
```

### Transferring a project from DevC to SrvTest

The `~/Devel` directories of `DevC` and `SrvTest` are separate. On `DevC`, copy the project to the shared directory `/mnt/nas`.

```sh
cp -r ~/Devel/my_project /mnt/nas/
```

On `SrvTest`, then copy the project to your working directory.

```sh
cp -r /mnt/nas/my_project ~/Devel/
```

### Using VS Code from the host

Install VS Code on the host. The Remote - SSH extension lets you open and edit the VM’s files from this computer.

On Windows, install Git and use **Git Bash** to clone the repository and run the setup script. This script does not support WSL.

At the root of the repository on the host, start the NAS and `DevC`, then run the script.

```sh
vagrant up SrvNas DevC
./script_install/vscode_setup.sh --open
```

In the VS Code window connected to `DevC`, open your project folder and agree to install the recommended extensions.

After restarting a VM with `vagrant reload`, run `vscode_setup.sh` again on the host, because the VM’s SSH port may have changed.

## 5. Using the NAS

**Without the NAS** — To use `DevC` on its own, run `ENVDEV_NAS=off vagrant up DevC` (PowerShell: `$env:ENVDEV_NAS="off"` before `vagrant up DevC`). `~/Devel` is then a directory on the local disk and `/mnt/nas` is not mounted. The VM remembers this choice; `ENVDEV_NAS=on` restores the shares at a provisioning run. On an existing VM: `vagrant rsync DevC`, then `ENVDEV_NAS=off vagrant provision DevC`. Files already stored on the NAS stay there and are not copied to the VM.

Start `SrvNas` before opening a shared directory. Each VM mounts the share automatically the first time you access it.

| Share | Directory in the VM | Authorised machines |
|---|---|---|
| `dev` | `/home/vagrant/Devel` | DevC |
| `test` | `/home/vagrant/Devel` | SrvTest |
| `data` | `/mnt/nas` | All VMs except SrvNas |

### Logging in to the administration interface

Go to `http://192.168.47.13` in your browser. If `SrvRouter` is running, you can also use `http://localhost:8088` from the host.

Log in to the `admin` account with the initial password `openmediavault`. **Change this password the first time you log in.**

### Backing up the data

**The `vagrant destroy SrvNas` command erases the NAS data disk.** Before deleting this VM, back up the three shares to the host.

Check that `SrvNas`, `DevC` and `SrvTest` are running. On the host, create an SSH configuration file, then copy the contents of the `data`, `dev` and `test` shares to three separate directories.

```sh
# The filter removes the line containing START to keep only the SSH configuration.
vagrant ssh-config DevC SrvTest | grep -v START > ssh-envdev.conf
scp -r -F ssh-envdev.conf DevC:/mnt/nas    backup-data
scp -r -F ssh-envdev.conf DevC:Devel       backup-dev
scp -r -F ssh-envdev.conf SrvTest:Devel    backup-test
```

Check that the three backup directories do contain your files before deleting `SrvNas`.

## 6. Accessing the web services

### Checking the state of the servers

Open the home page at `http://192.168.47.15` or, from the host, at `http://localhost:8000`. The page is displayed in the language of your browser (French, English, German or Spanish) and has a language selector. It shows which servers respond and provides a link to each web service. It is refreshed every minute.

If you created your VMs before `SrvWeb` was added to the project, run these commands on the host to install the home page.

```sh
vagrant up SrvWeb
vagrant rsync SrvRouter SrvNas
vagrant reload --provision SrvRouter     # Enables forwarding of port 8000.
vagrant provision SrvNas                 # Allows SrvWeb to mount the data share.
```

### Logging in to the services from the host

To use the addresses in the table, start `SrvRouter` and the VM that hosts the service you want. To reach a service directly, use the VM’s IP address and the service’s port number. For example, Jenkins responds at `http://192.168.47.8:8080`.

| Service | Address on the host | Account | Initial password |
|---|---|---|---|
| Jenkins | `http://localhost:8080` | To be created during setup | See the unlock command below |
| GitLab | `http://localhost:8081` | `root` | See the command below |
| SonarQube | `http://localhost:9000` | `admin` | `admin` |
| Grafana | `http://localhost:3000` | `admin` | `change-me` |
| Prometheus | `http://localhost:9090` | None | None |
| Redmine | `http://localhost:3001` | `admin` | `admin` |
| OpenMediaVault | `http://localhost:8088` | `admin` | `openmediavault` |

To **unlock Jenkins**, retrieve the initial password from the host terminal.

```sh
vagrant ssh Jenkins -c "sudo cat /var/lib/jenkins/secrets/initialAdminPassword"
```

To get the initial password of the **GitLab** `root` account, run the following command on the host. The file that contains it is deleted after 24 hours.

```sh
vagrant ssh Gitlab -c "sudo cat /etc/gitlab/initial_root_password"
```

**Change the default passwords the first time you log in to each service.**

### Connecting to PostgreSQL from another VM

The `Srvbdd` server accepts connections from the private network. Use the `vagrant` account for the `dev`, `test` and `prod` databases, and the `sonar` account for the `sonar` database.

If the `Srvbdd` VM already exists, update its configuration by running `vagrant rsync Srvbdd && vagrant provision Srvbdd` on the host.

On the VM of your choice, install the PostgreSQL client, then connect to the `dev` database.

```sh
sudo apt-get install -y postgresql-client
psql -h 192.168.47.7 -U vagrant dev
```

By default, the password is the same as the account name. On `Srvbdd`, use the following command to change the `vagrant` password.

```sh
sudo -u postgres psql -c '\password vagrant'
```

## 7. Managing the inventory, logs, time and network

### Listing the VMs

On the host, open a terminal at the root of the repository. On Windows, you can use WSL or Git Bash to run the scripts in this section. The scripts display their messages in English.

To list the VMs and configure them to send their logs to `SrvLog`, run the script without arguments.

```sh
./script_install/inventory_vms.sh
```

To save the inventory in CSV format without changing the log configuration, use the `--inventory-only` and `--csv` options.

```sh
./script_install/inventory_vms.sh --inventory-only --csv inventory.csv
```

The `LOGS` column shows the result of the check for each VM.

| Displayed value | Meaning |
|---|---|
| `ok` | `SrvLog` received the test message. |
| `configured` | Log forwarding is configured, but the script could not confirm that the message arrived. |
| `server` | This VM collects the logs of the other machines. |
| `FAILED` | Failure: the script could not configure log forwarding. |
| `-` | The script did not check this VM. |

### Reading the logs

From the host, log in to `SrvLog` with `vagrant ssh SrvLog`. In the SSH session, list the directories, then follow the messages from `DevC` in real time.

```sh
sudo ls /var/log/remote
sudo tail -f /var/log/remote/DevC/*.log
```

Press `Ctrl+C` to stop the display. `SrvLog` keeps the logs for 14 days. After a connection failure, it may receive the same message twice.

### Reaching the Internet through SrvRouter

Before enabling routing, start `SrvRouter`. Then run the command you need on the host.

| Action | Command |
|---|---|
| Enable routing for all running VMs except `SrvRouter` | `./script_install/route_via_router.sh` |
| Enable routing for `DevC` only | `./script_install/route_via_router.sh DevC` |
| Restore direct access for all running VMs | `./script_install/route_via_router.sh --undo` |

To check the routing, run `ip route get 1.1.1.1` on the VM concerned. If traffic goes through `SrvRouter`, the result contains `via 192.168.47.254`.

### Checking clock synchronisation

On a client VM, check which time source chrony uses to synchronise the clock.

```sh
chronyc sources
```

If the symbol `^*` appears before the address `192.168.47.254`, the VM synchronises its clock with `SrvRouter`.

### Adding a machine to the private network

1. On the host, run `VBoxManage list dhcpservers`. Check that the VirtualBox DHCP server is disabled on the private network.
2. In VirtualBox, connect the new machine’s network adapter to the host’s private network (“host-only” mode).
3. On the new machine, enable automatic IP address assignment by DHCP. The machine should receive an address between `192.168.47.100` and `192.168.47.200`.
4. On `SrvRouter`, run `cat /var/lib/misc/dnsmasq.leases` to see the list of DHCP leases.

## 8. Changing the environment

### Adding a package

1. Open the file `ansible/playbooks/roles/<role>/tasks/main.yml` of the role concerned and add the package name to the list of packages to install.
2. On the host, synchronise the repository and apply the configuration to the VM concerned. For `DevC`, run `vagrant rsync DevC && vagrant provision DevC`.
3. If you also use the manual installation scripts, add the package to the matching script in `script_install/`.

### Changing the resources of a VM

In the `vagrantfile`, find the section for the VM concerned and change the setting you want.

| Resource | Setting |
|---|---|
| Memory in megabytes | `:ram` |
| Number of virtual processors | `:cpu` |
| System disk size | `:disksize` |
| NAS data disk size | `:datadisk` |

You can increase the size of a disk, but not reduce it. To apply the changes, run `vagrant reload --provision <VM>` on the host.

### Adding a VM

1. In the `vagrantfile`, duplicate the section of an existing VM. In the copy, adapt the values of `:hostname`, `:ip`, `:base_mac` and `:ansible_role`.
2. If you create a role, define its tasks in `ansible/playbooks/roles/<role>/tasks/main.yml`. Ansible automatically applies the `common` role before the VM’s role.
3. Start the new VM with `vagrant up <VM>`.
4. On the host, run `vagrant rsync SrvNas && vagrant provision SrvNas` to allow the new VM to access the common NAS share.

### Forwarding a port to a web service

In the `vagrantfile`, add an entry of the form `[port, "VM", service_port]` to the `WEB_FORWARDS` list. The first number is the port used on both the host and the router. The second is the port on which the service listens in the VM.

On the host, run `vagrant reload --provision SrvRouter` to apply the rule.

### Setting passwords before installation

Before starting the VM for the first time, open the `vagrantfile`. In the `ansible.extra_vars` section, add the variable that matches the service.

| Service | Variable |
|---|---|
| Grafana | `grafana_admin_password` |
| Redmine database | `redmine_db_password` |
| SonarQube database | `sonarqube_db_password` |
| PostgreSQL accounts | `postgresql_passwords` |

Never store a real password in the Git history.

## 9. Troubleshooting

| Problem | What to do |
|---|---|
| `vagrant validate` reports that the Vagrant version is too old. | Install Vagrant 2.4 or later. |
| The VM ignores changes made to the repository. | On the host, run `vagrant rsync <VM>` before `vagrant provision <VM>`. |
| Access to `~/Devel` or `/mnt/nas` hangs. | Start `SrvNas`, then run `ls /mnt/nas` on the client VM. On the NAS, check the shares with `sudo exportfs -v`. |
| A VM can no longer reach the Internet through the router. | Start `SrvRouter` or restore direct access with `route_via_router.sh --undo <VM>` on the host. |
| `SrvLog` no longer receives the logs of a VM. | On that VM, check the service with `systemctl status rsyslog`. On the host, run `inventory_vms.sh` again. |
| Ansible fails to configure the VM. | On the host, run `vagrant provision <VM> --debug`. Find the first Ansible task that failed. |
| A Docker service does not start. | In the VM that hosts the service, read the logs with `cd /opt/envdev-<service> && sudo docker compose logs`. |

## 10. Known limitations

- The VMs’ SSH connections and DNS queries go through the Vagrant NAT interface, even when web traffic goes through `SrvRouter`.
- Ansible does not manage the private Docker registry installed by `install_srvregistry.sh`.
- Prometheus only monitors itself.
