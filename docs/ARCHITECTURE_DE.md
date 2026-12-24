# Architektur der Umgebung

[Français](ARCHITECTURE.md) · [English](ARCHITECTURE_EN.md) · **Deutsch** · [Español](ARCHITECTURE_ES.md)

[README](https://github.com/Moberius-labs/DevHive/blob/main/README_DE.md) · [HOWTO](HOWTO_DE.md) · [Inventar](REPOSITORY_INVENTORY_DE.md)

> Dieses Schema beschreibt die Konfiguration im Repository. Der Datenverkehr muss noch unter realen Bedingungen überprüft werden.

![Architektur der Umgebung](architecture_DE.svg)

## Datenverkehr

| Quelle | Ziel | Protokoll und Port | Inhalt |
|---|---|---|---|
| Host | jede VM | SSH über den NAT-Adapter von Vagrant | Administration und VS Code |
| Host | `SrvRouter` | HTTP auf `localhost` | Weiterleitung der Anfragen an die VMs, auf denen die Webdienste laufen |
| `DevC`, `SrvTest` | `SrvNas` | NFSv4 | Arbeitsverzeichnisse (Freigaben `dev` und `test`) |
| alle VMs außer `SrvNas` | `SrvNas` | NFSv4 | gemeinsame Freigabe `data` |
| alle VMs außer `SrvLog` | `SrvLog` | TCP 514 | Protokolle |
| alle VMs außer `SrvRouter` | `SrvRouter` | NTP (UDP 123) | Zeitsynchronisation |
| zum privaten Netzwerk hinzugefügte Rechner | `SrvRouter` | DHCP und DNS | Zuweisung der IP-Adressen und Namensauflösung |
| VMs im privaten Netzwerk | `Srvbdd` | TCP 5432 | PostgreSQL-Datenbank |
| Rechner, die `SrvRouter` als Gateway verwenden | Internet | NAT | ausgehender Datenverkehr |

## Weiterleitung der Webdienste

| Adresse auf dem Host | VM | Port auf der VM |
|---|---|---|
| `http://localhost:8080` | Jenkins | 8080 |
| `http://localhost:8081` | Gitlab | 80 |
| `http://localhost:9000` | SrvSonar | 9000 |
| `http://localhost:3000` | SrvMonitoring (Grafana) | 3000 |
| `http://localhost:9090` | SrvMonitoring (Prometheus) | 9090 |
| `http://localhost:3001` | SrvProject (Redmine) | 3000 |
| `http://localhost:8088` | SrvNas (OpenMediaVault) | 80 |
| `http://localhost:8000` | SrvWeb (Startseite) | 80 |

Diese Liste entspricht `WEB_FORWARDS` im [vagrantfile](https://github.com/Moberius-labs/DevHive/blob/main/vagrantfile).
