#!/usr/bin/env bash
# Installs the development tools and libraries of DevC, then Docker.
# Manual equivalent of the Ansible role "devc", without the Python virtual
# environment (see tools_python_install_devC.sh).
# Usage: sudo ./install_libs_devC.sh
set -Eeuo pipefail

# Stop apt from asking questions during the installation.
export DEBIAN_FRONTEND=noninteractive

# In order: build tools, libraries, system tools, testing and analysis,
# Clang tools and debugging, profiling and script checking, utilities.
apt-get update -y
apt-get install -y --no-install-recommends \
  build-essential clang cmake ninja-build dkms git wget curl \
  ca-certificates software-properties-common default-jdk \
  libssl-dev libfontconfig1 tcl-dev tk-dev \
  libsdl2-dev libsdl2-ttf-dev libtbb-dev \
  libjpeg-dev libpng-dev libtiff-dev libopencv-dev \
  nodejs npm qemu-kvm libvirt-dev nmap htop tmux vim \
  global texlive-base \
  python3-venv python3-dev pkg-config catch2 libcriterion-dev libcppunit-dev cppcheck valgrind gdb lcov doxygen graphviz \
  clang-format clang-tidy clangd gdbserver strace ltrace lldb ccache bear gcovr \
  linux-perf heaptrack shellcheck ansible-lint yamllint pre-commit \
  unzip jq ripgrep rsync tcpdump

# Docker is installed by a script shared by several machines.
bash "$(dirname "$0")/install_docker.sh"

