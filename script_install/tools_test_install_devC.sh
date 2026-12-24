#!/usr/bin/env bash
# Installs the test and analysis tools, pytest and Robot Framework, then Docker.
# Manual equivalent of the Ansible role "test" (SrvTest machine).
# Usage: sudo ./tools_test_install_devC.sh
set -Eeuo pipefail

# Stop apt from asking questions during the installation.
export DEBIAN_FRONTEND=noninteractive

# Build tools, C and C++ test libraries, analysis, coverage and documentation.
apt-get update -y
apt-get install -y --no-install-recommends \
  build-essential cmake ninja-build pkg-config \
  catch2 libcriterion-dev libcppunit-dev \
  cppcheck valgrind gdb lcov gcovr doxygen graphviz \
  python3-venv python3-pip

# Create the Python virtual environment as vagrant, so that vagrant owns it.
sudo -u vagrant -H bash -c '
  python3 -m venv /home/vagrant/.venv/envdev
  /home/vagrant/.venv/envdev/bin/python -m pip install pytest robotframework
'

# Docker is installed by a script shared by several machines.
bash "$(dirname "$0")/install_docker.sh"
