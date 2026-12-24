# Packages installed on DevC and SrvTest

[Français](PACKAGES.md) · **English** · [Deutsch](PACKAGES_DE.md) · [Español](PACKAGES_ES.md)

[README](https://github.com/Moberius-labs/DevHive/blob/main/README.md) · [HOWTO](HOWTO_EN.md) · [Inventory](REPOSITORY_INVENTORY_EN.md)

This list is taken from the Ansible roles `common`, `devc`, `test` and `docker`, and from the bootstrap script in the `vagrantfile`. It covers the packages requested explicitly and leaves out those installed only as dependencies.

## Priorities

The ranking given here is indicative. The repository does not define any installation priority.

| Priority | Meaning |
|---|---|
| **P1** | package essential for the VM to perform its role |
| **P2** | package important for code quality, diagnostics or the smooth running of the VM |
| **P3** | optional package for convenience or occasional needs |

## Overview

The mark **(D)** denotes packages specific to DevC. The other packages are installed on both VMs.

| Type | P1 | P2 | P3 |
|---|---|---|---|
| **Build** | `build-essential`, `cmake`, `ninja-build` | `clang` (D), `pkg-config` | `ccache` (D), `bear` (D), `dkms` (D) |
| **Languages** | `python3-venv` | `python3-pip`, `python3-dev` (D) | `default-jdk` (D), `nodejs` (D), `npm` (D) |
| **Libraries** | — | — | `libsdl2-dev` (D), `libopencv-dev` (D), `numpy` (D), `paramiko` (D), `PyYAML` (D), `Jinja2` (D), `Django` (D) |
| **Testing** | `catch2`, `pytest` | `libcriterion-dev`, `libcppunit-dev`, `robotframework` | — |
| **Code quality** | — | `cppcheck`, `clang-format` (D), `clang-tidy` (D), `clangd` (D), `ruff` (D) | `shellcheck` (D), `ansible-lint` (D), `yamllint` (D), `pre-commit` (D) |
| **Debugging and measurement** | `gdb` | `valgrind`, `lcov`, `strace` (D) | `gdbserver` (D), `lldb` (D), `gcovr`, `ltrace` (D), `linux-perf` (D), `heaptrack` (D) |
| **Containers** | `docker-ce`, `docker-ce-cli`, `containerd.io`, `docker-compose-plugin` | — | — |
| **Documentation** | — | — | `doxygen` (D), `graphviz` (D) |
| **System and network** | `ansible`, `python3-apt`, `git`, `sudo`, `ca-certificates`, `curl`, `nfs-common` | `gnupg`, `cloud-guest-utils`, `chrony`, `rsyslog`, `rsync` (D) | `wget` (D), `unzip` (D), `sshpass`, `net-tools`, `telnet`, `tcpdump` (D) |
| **Convenience** | — | `vim` | `tree`, `htop` (D), `tmux` (D), `jq` (D), `ripgrep` (D) |

## Number of packages

| VM | P1 | P2 | P3 | Total |
|---|---|---|---|---|
| DevC | 18 | 21 | 36 | 75 |
| SrvTest | 18 | 13 | 5 | 36 |

## Details by type

An asterisk marks a Python package installed with `pip` in the virtual environment `~/.venv/envdev`.

### Build

| Package | Priority | DevC | SrvTest | Purpose |
|---|---|---|---|---|
| `build-essential` | P1 | ✓ | ✓ | GCC, G++ and GNU Make |
| `cmake` | P1 | ✓ | ✓ | build file generation |
| `ninja-build` | P1 | ✓ | ✓ | fast builds |
| `clang` | P2 | ✓ | — | second compiler |
| `pkg-config` | P2 | ✓ | ✓ | library lookup |
| `ccache` | P3 | ✓ | — | compilation cache |
| `bear` | P3 | ✓ | — | generation of `compile_commands.json` |
| `dkms` | P3 | ✓ | — | kernel modules |

### Languages

| Package | Priority | DevC | SrvTest | Purpose |
|---|---|---|---|---|
| `python3-venv` | P1 | ✓ | ✓ | Python virtual environments |
| `python3-pip` | P2 | ✓ | ✓ | Python package installation |
| `python3-dev` | P2 | ✓ | — | Python headers |
| `default-jdk` | P3 | ✓ | — | Java development |
| `nodejs` | P3 | ✓ | — | JavaScript development |
| `npm` | P3 | ✓ | — | JavaScript packages |

### Libraries

| Package | Priority | DevC | SrvTest | Purpose |
|---|---|---|---|---|
| `libsdl2-dev` | P3 | ✓ | — | 2D graphics (SDL2) |
| `libopencv-dev` | P3 | ✓ | — | image processing (OpenCV) |
| `numpy` \* | P3 | ✓ | — | numerical computing |
| `paramiko` \* | P3 | ✓ | — | SSH connections in Python |
| `PyYAML` \* | P3 | ✓ | — | reading and writing YAML files |
| `Jinja2` \* | P3 | ✓ | — | file templates |
| `Django` \* | P3 | ✓ | — | web applications |

### Testing

| Package | Priority | DevC | SrvTest | Purpose |
|---|---|---|---|---|
| `catch2` | P1 | ✓ | ✓ | C++ tests |
| `pytest` \* | P1 | ✓ | ✓ | Python tests |
| `libcriterion-dev` | P2 | ✓ | ✓ | C and C++ tests (Criterion) |
| `libcppunit-dev` | P2 | ✓ | ✓ | C++ tests (CppUnit) |
| `robotframework` \* | P2 | ✓ | ✓ | acceptance tests |

### Code quality

| Package | Priority | DevC | SrvTest | Purpose |
|---|---|---|---|---|
| `cppcheck` | P2 | ✓ | ✓ | static analysis of C and C++ code |
| `clang-format` | P2 | ✓ | — | formatting of C and C++ code |
| `clang-tidy` | P2 | ✓ | — | static analysis of C++ code |
| `clangd` | P2 | ✓ | — | code completion in the editor |
| `ruff` \* | P2 | ✓ | — | analysis and formatting of Python code |
| `shellcheck` | P3 | ✓ | — | shell script analysis |
| `ansible-lint` | P3 | ✓ | — | Ansible role analysis |
| `yamllint` | P3 | ✓ | — | YAML file analysis |
| `pre-commit` | P3 | ✓ | — | checks before each commit |

### Debugging and measurement

| Package | Priority | DevC | SrvTest | Purpose |
|---|---|---|---|---|
| `gdb` | P1 | ✓ | ✓ | debugger |
| `valgrind` | P2 | ✓ | ✓ | detection of invalid memory accesses and memory leaks |
| `lcov` | P2 | ✓ | ✓ | code coverage measurement |
| `strace` | P2 | ✓ | — | system call tracing |
| `gdbserver` | P3 | ✓ | — | remote debugging |
| `lldb` | P3 | ✓ | — | LLVM debugger |
| `gcovr` | P3 | ✓ | ✓ | coverage reports |
| `ltrace` | P3 | ✓ | — | library function call tracing |
| `linux-perf` | P3 | ✓ | — | performance profiling |
| `heaptrack` | P3 | ✓ | — | memory profiling |

### Containers

| Package | Priority | DevC | SrvTest | Purpose |
|---|---|---|---|---|
| `docker-ce` | P1 | ✓ | ✓ | Docker engine |
| `docker-ce-cli` | P1 | ✓ | ✓ | `docker` command |
| `containerd.io` | P1 | ✓ | ✓ | container runtime |
| `docker-compose-plugin` | P1 | ✓ | ✓ | `docker compose` command |

### Documentation

| Package | Priority | DevC | SrvTest | Purpose |
|---|---|---|---|---|
| `doxygen` | P3 | ✓ | — | code documentation |
| `graphviz` | P3 | ✓ | — | diagrams for Doxygen |

### System and network

| Package | Priority | DevC | SrvTest | Purpose |
|---|---|---|---|---|
| `ansible` | P1 | ✓ | ✓ | VM configuration |
| `python3-apt` | P1 | ✓ | ✓ | package management by Ansible |
| `git` | P1 | ✓ | ✓ | version control |
| `sudo` | P1 | ✓ | ✓ | administrator rights |
| `ca-certificates` | P1 | ✓ | ✓ | HTTPS certificates |
| `curl` | P1 | ✓ | ✓ | downloads |
| `nfs-common` | P1 | ✓ | ✓ | mounting of the NAS directories |
| `gnupg` | P2 | ✓ | ✓ | key of the Docker repository |
| `cloud-guest-utils` | P2 | ✓ | ✓ | disk expansion |
| `chrony` | P2 | ✓ | ✓ | time synchronisation |
| `rsyslog` | P2 | ✓ | ✓ | sending logs to `SrvLog` |
| `rsync` | P2 | ✓ | — | file synchronisation |
| `wget` | P3 | ✓ | — | downloads |
| `unzip` | P3 | ✓ | — | ZIP archives |
| `sshpass` | P3 | ✓ | ✓ | SSH with a password in a script |
| `net-tools` | P3 | ✓ | ✓ | `ifconfig` and `netstat` commands |
| `telnet` | P3 | ✓ | ✓ | testing a port |
| `tcpdump` | P3 | ✓ | — | network traffic capture |

### Convenience

| Package | Priority | DevC | SrvTest | Purpose |
|---|---|---|---|---|
| `vim` | P2 | ✓ | ✓ | text editor |
| `tree` | P3 | ✓ | ✓ | directory tree |
| `htop` | P3 | ✓ | — | process monitoring |
| `tmux` | P3 | ✓ | — | terminal multiplexer |
| `jq` | P3 | ✓ | — | JSON data processing |
| `ripgrep` | P3 | ✓ | — | searching in files |

## Differences between the two VMs

Both VMs have the same test libraries and tools. Only the DevC VM has `clang` and `clang-tidy`.
