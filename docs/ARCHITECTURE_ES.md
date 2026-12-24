# Arquitectura del entorno

[Français](ARCHITECTURE.md) · [English](ARCHITECTURE_EN.md) · [Deutsch](ARCHITECTURE_DE.md) · **Español**

[README](https://github.com/Moberius-labs/DevHive/blob/main/README_ES.md) · [HOWTO](HOWTO_ES.md) · [Inventario](REPOSITORY_INVENTORY_ES.md)

> Este esquema describe la configuración del repositorio. Falta comprobar el tráfico en condiciones reales.

![Arquitectura del entorno](architecture_ES.svg)

## Tráfico

| Origen | Destino | Protocolo y puerto | Contenido |
|---|---|---|---|
| Anfitrión | cada VM | SSH, a través del adaptador NAT de Vagrant | administración y VS Code |
| Anfitrión | `SrvRouter` | HTTP en `localhost` | redirección de las peticiones a las VM que alojan los servicios web |
| `DevC`, `SrvTest` | `SrvNas` | NFSv4 | directorios de trabajo (recursos compartidos `dev` y `test`) |
| todas las VM excepto `SrvNas` | `SrvNas` | NFSv4 | recurso compartido común `data` |
| todas las VM excepto `SrvLog` | `SrvLog` | TCP 514 | registros |
| todas las VM excepto `SrvRouter` | `SrvRouter` | NTP (UDP 123) | sincronización de la hora |
| máquinas añadidas a la red privada | `SrvRouter` | DHCP y DNS | asignación de direcciones IP y resolución de nombres |
| VM de la red privada | `Srvbdd` | TCP 5432 | base de datos PostgreSQL |
| máquinas que usan `SrvRouter` como puerta de enlace | Internet | NAT | tráfico saliente |

## Redirección de los servicios web

| Dirección en el anfitrión | VM | Puerto en la VM |
|---|---|---|
| `http://localhost:8080` | Jenkins | 8080 |
| `http://localhost:8081` | Gitlab | 80 |
| `http://localhost:9000` | SrvSonar | 9000 |
| `http://localhost:3000` | SrvMonitoring (Grafana) | 3000 |
| `http://localhost:9090` | SrvMonitoring (Prometheus) | 9090 |
| `http://localhost:3001` | SrvProject (Redmine) | 3000 |
| `http://localhost:8088` | SrvNas (OpenMediaVault) | 80 |
| `http://localhost:8000` | SrvWeb (página de inicio) | 80 |

Esta lista corresponde a `WEB_FORWARDS` en el [vagrantfile](https://github.com/Moberius-labs/DevHive/blob/main/vagrantfile).
