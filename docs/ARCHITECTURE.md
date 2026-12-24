# Architecture de l’environnement

**Français** · [English](ARCHITECTURE_EN.md) · [Deutsch](ARCHITECTURE_DE.md) · [Español](ARCHITECTURE_ES.md)

[README](https://github.com/Moberius-labs/DevHive/blob/main/README_FR.md) · [HOWTO](HOWTO.md) · [Inventaire](REPOSITORY_INVENTORY.md)

> Ce schéma décrit la configuration du dépôt. Les flux restent à vérifier en conditions réelles.

![Synoptique de l’architecture DevHive](architecture.svg)

## Flux

| Source | Destination | Protocole et port | Contenu |
|---|---|---|---|
| Hôte | chaque VM | SSH, par la carte NAT de Vagrant | administration et VS Code |
| Hôte | `SrvRouter` | HTTP sur `localhost` | redirection des requêtes vers les VM qui hébergent les services web |
| `DevC`, `SrvTest` | `SrvNas` | NFSv4 | répertoires de travail (partages `dev` et `test`) |
| toutes les VM sauf `SrvNas` | `SrvNas` | NFSv4 | partage commun `data` |
| toutes les VM sauf `SrvLog` | `SrvLog` | TCP 514 | journaux |
| toutes les VM sauf `SrvRouter` | `SrvRouter` | NTP (UDP 123) | synchronisation de l’heure |
| machines ajoutées au réseau privé | `SrvRouter` | DHCP et DNS | attribution des adresses IP et résolution des noms |
| VM du réseau privé | `Srvbdd` | TCP 5432 | base de données PostgreSQL |
| machines utilisant `SrvRouter` comme passerelle | Internet | NAT | trafic sortant |

## Redirection des services web

| Adresse sur l’hôte | VM | Port sur la VM |
|---|---|---|
| `http://localhost:8080` | Jenkins | 8080 |
| `http://localhost:8081` | Gitlab | 80 |
| `http://localhost:9000` | SrvSonar | 9000 |
| `http://localhost:3000` | SrvMonitoring (Grafana) | 3000 |
| `http://localhost:9090` | SrvMonitoring (Prometheus) | 9090 |
| `http://localhost:3001` | SrvProject (Redmine) | 3000 |
| `http://localhost:8088` | SrvNas (OpenMediaVault) | 80 |
| `http://localhost:8000` | SrvWeb (page d’accueil) | 80 |

Cette liste correspond à `WEB_FORWARDS` dans le [vagrantfile](https://github.com/Moberius-labs/DevHive/blob/main/vagrantfile).
