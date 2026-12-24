# Inventario del repositorio y especificaciones

[Français](REPOSITORY_INVENTORY.md) · [English](REPOSITORY_INVENTORY_EN.md) · [Deutsch](REPOSITORY_INVENTORY_DE.md) · **Español**

## Objeto

Este repositorio contiene la configuración de un entorno de desarrollo con Vagrant y VirtualBox.

## Arquitectura principal

Vagrant ejecuta un script de arranque que instala Ansible en cada máquina virtual (VM). Después utiliza `ansible_local` para ejecutar el [playbook principal](https://github.com/Moberius-labs/DevHive/blob/main/ansible/playbooks/site.yml). Este aplica el rol `common` y después el rol propio de la VM.

El directorio [script_install/](https://github.com/Moberius-labs/DevHive/tree/main/script_install) reúne los scripts de instalación manual, las utilidades de gestión de las VM y algunos scripts antiguos.

## Estructura de directorios

| Ruta | Función |
|---|---|
| [../vagrantfile](https://github.com/Moberius-labs/DevHive/blob/main/vagrantfile) | Define las VM, sus recursos y su configuración inicial. |
| [../ansible/](https://github.com/Moberius-labs/DevHive/tree/main/ansible) | Configuración de Ansible, playbook principal y roles. |
| [../script_install/](https://github.com/Moberius-labs/DevHive/tree/main/script_install) | Scripts de shell y utilidades. |
| [../README_ES.md](https://github.com/Moberius-labs/DevHive/blob/main/README_ES.md) | Presentación del repositorio. |
| [DETAILS_ES.md](DETAILS_ES.md) | Documentación detallada. |
| [HOWTO_ES.md](HOWTO_ES.md) | Procedimientos paso a paso. |

La documentación está disponible en francés, inglés (`_EN`), alemán (`_DE`) y español (`_ES`). La versión francesa de la documentación detallada es el archivo `docs/DETAILS_FR.md`.

## Inventario de Ansible

| Ruta | Función |
|---|---|
| [../ansible/ansible.cfg](https://github.com/Moberius-labs/DevHive/blob/main/ansible/ansible.cfg) | Parámetros locales de Ansible y ruta de los roles. |
| [../ansible/inventory/hosts.ini](https://github.com/Moberius-labs/DevHive/blob/main/ansible/inventory/hosts.ini) | Inventario local para una ejecución autónoma. |
| [../ansible/playbooks/site.yml](https://github.com/Moberius-labs/DevHive/blob/main/ansible/playbooks/site.yml) | Playbook principal que aplica `common` y después el rol propio de la VM. |
| [../ansible/playbooks/roles/common/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/common) | Paquetes básicos, `/etc/hosts` y cuenta común. |
| [../ansible/playbooks/roles/devc/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/devc) | Herramientas de C/C++, pruebas y entorno de Python. |
| [../ansible/playbooks/roles/test/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/test) | Herramientas de prueba y análisis de C/C++. |
| [../ansible/playbooks/roles/postgresql/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/postgresql) | Roles y bases de datos de PostgreSQL. |
| [../ansible/playbooks/roles/jenkins/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/jenkins) | Repositorio, instalación y servicio de Jenkins. |
| [../ansible/playbooks/roles/gitlab/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/gitlab) | Repositorio e instalación de GitLab CE. |
| [../ansible/playbooks/roles/docker/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/docker) | Docker Engine y Compose desde el repositorio oficial de Docker. |
| [../ansible/playbooks/roles/sonarqube/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/sonarqube) | Docker, PostgreSQL y SonarQube Community. |
| [../ansible/playbooks/roles/monitoring/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/monitoring) | Prometheus y Grafana mediante Docker Compose. |
| [../ansible/playbooks/roles/project/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/project) | Redmine y PostgreSQL para el seguimiento de proyectos e incidencias. |
| [../ansible/playbooks/roles/nas/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/nas) | Gestión del disco de datos, de los directorios compartidos y de las exportaciones NFS con OpenMediaVault 8. |
| [../ansible/playbooks/roles/logs/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/logs) | Servidor centralizado de registros (rsyslog). |
| [../ansible/playbooks/roles/router/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/router) | NTP, DHCP, DNS y enrutamiento NAT. |
| [../ansible/playbooks/roles/web/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/web) | nginx y página de inicio de los servidores en cuatro idiomas. |

## Especificaciones de las VM

| VM | Dirección IP | Imagen de Vagrant | RAM | vCPU | Función |
|---|---|---|---|---|---|
| DevC | 192.168.47.5 | debian/bookworm64 | 4 GB | 6 | máquina de desarrollo |
| SrvTest | 192.168.47.6 | debian/bookworm64 | 1 GB | 2 | entorno de pruebas |
| Srvbdd | 192.168.47.7 | debian/bookworm64 | 512 MB | 2 | PostgreSQL |
| Jenkins | 192.168.47.8 | debian/bookworm64 | 1 GB | 4 | integración continua |
| Gitlab | 192.168.47.9 | debian/bookworm64 | 2,5 GB | 4 | GitLab |
| SrvSonar | 192.168.47.10 | debian/bookworm64 | 3 GB | 2 | SonarQube |
| SrvMonitoring | 192.168.47.11 | debian/bookworm64 | 1 GB | 2 | Prometheus y Grafana |
| SrvProject | 192.168.47.12 | debian/bookworm64 | 1 GB | 2 | seguimiento de proyectos e incidencias |
| SrvNas | 192.168.47.13 | bento/debian-13 | 1 GB | 2 | NAS OpenMediaVault 8 |
| SrvLog | 192.168.47.14 | debian/bookworm64 | 512 MB | 1 | registros centralizados |
| SrvWeb | 192.168.47.15 | debian/bookworm64 | 512 MB | 1 | servidor web (nginx) |
| SrvRouter | 192.168.47.254 | debian/bookworm64 | 512 MB | 1 | NTP, DHCP, DNS, enrutamiento |

`DevC` incluye Valgrind, GCC y Clang. El script `envdev-sanitize-build` configura CMake para activar AddressSanitizer (ASan) y UndefinedBehaviorSanitizer (UBSan).

El número total de procesadores virtuales asignados puede superar el número de núcleos disponibles en el anfitrión. Ajuste los recursos en [../vagrantfile](https://github.com/Moberius-labs/DevHive/blob/main/vagrantfile).

## Scripts de instalación

Vagrant no ejecuta los scripts de instalación manual. La [guía detallada](DETAILS_ES.md#scripts-de-instalación) describe su uso.

Los scripts antiguos de instalación de los JDK 7 y 8, Maven, Tomcat, GlassFish, Firefox, nginx y Xfce, así como `closure.sh`, se han probado en un sistema Debian 12 aislado, pero no en una VM.

## Puntos de atención

- Algunos scripts antiguos instalan versiones que ya no reciben mantenimiento (Firefox 68, Tomcat 8.5, GlassFish 3.1, JDK 7).
- El repositorio no incluye una cadena de integración continua completa.
- Proporcione las contraseñas y otros secretos desde fuera del repositorio o sustituya los valores predeterminados.

## Comprobaciones en el anfitrión

```sh
vagrant validate
bash -n script_install/*.sh
```

La comprobación de la sintaxis de los scripts de shell no garantiza ni la disponibilidad de los paquetes ni el buen desarrollo de la instalación en las VM.
