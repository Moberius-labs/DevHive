# Environment architecture

[Français](ARCHITECTURE.md) · **English** · [Deutsch](ARCHITECTURE_DE.md) · [Español](ARCHITECTURE_ES.md)

[README](https://github.com/Moberius-labs/DevHive/blob/main/README.md) · [HOWTO](HOWTO_EN.md) · [Inventory](REPOSITORY_INVENTORY_EN.md)

> This diagram describes the configuration in the repository. The traffic has yet to be checked under real conditions.

![Environment architecture](architecture_EN.svg)

## Traffic

| Source | Destination | Protocol and port | Content |
|---|---|---|---|
| Host | each VM | SSH, through the Vagrant NAT adapter | administration and VS Code |
| Host | `SrvRouter` | HTTP on `localhost` | forwarding of requests to the VMs that host the web services |
| `DevC`, `SrvTest` | `SrvNas` | NFSv4 | working directories (`dev` and `test` shares) |
| all VMs except `SrvNas` | `SrvNas` | NFSv4 | common `data` share |
| all VMs except `SrvLog` | `SrvLog` | TCP 514 | logs |
| all VMs except `SrvRouter` | `SrvRouter` | NTP (UDP 123) | time synchronisation |
| machines added to the private network | `SrvRouter` | DHCP and DNS | IP address assignment and name resolution |
| VMs on the private network | `Srvbdd` | TCP 5432 | PostgreSQL database |
| machines using `SrvRouter` as their gateway | Internet | NAT | outbound traffic |

## Web service forwarding

| Address on the host | VM | Port on the VM |
|---|---|---|
| `http://localhost:8080` | Jenkins | 8080 |
| `http://localhost:8081` | Gitlab | 80 |
| `http://localhost:9000` | SrvSonar | 9000 |
| `http://localhost:3000` | SrvMonitoring (Grafana) | 3000 |
| `http://localhost:9090` | SrvMonitoring (Prometheus) | 9090 |
| `http://localhost:3001` | SrvProject (Redmine) | 3000 |
| `http://localhost:8088` | SrvNas (OpenMediaVault) | 80 |
| `http://localhost:8000` | SrvWeb (home page) | 80 |

This list matches `WEB_FORWARDS` in the [vagrantfile](https://github.com/Moberius-labs/DevHive/blob/main/vagrantfile).
