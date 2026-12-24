# Typical content of the /etc/hosts file for the envdev VMs.
# Despite its extension, this file is not a script: do not run it.
# The Ansible role "common" adds these lines automatically.
127.0.0.1       localhost
::1             localhost ip6-localhost ip6-loopback
ff02::1         ip6-allnodes
ff02::2         ip6-allrouters
192.168.47.5    DevC
192.168.47.6    SrvTest
192.168.47.7    Srvbdd
192.168.47.8    Jenkins
192.168.47.9    Gitlab
192.168.47.10   SrvSonar
192.168.47.11   SrvMonitoring
192.168.47.12   SrvProject
192.168.47.13   SrvNas
192.168.47.14   SrvLog
192.168.47.15   SrvWeb
192.168.47.254  SrvRouter
