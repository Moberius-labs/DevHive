![DevHive: Un entorno completo de desarrollo de software con Vagrant](docs/banner_ES.svg)

# DevHive

[Français](README.md) · [English](README_EN.md) · [Deutsch](README_DE.md) · **Español**

**DevHive** crea un entorno local de desarrollo e integración con Vagrant, VirtualBox y Debian. Todas las máquinas virtuales (VM) funcionan con Debian 12, excepto el servidor de almacenamiento en red (NAS), que funciona con Debian 13.

## Documentación

| Documento | Contenido |
|---|---|
| [HOWTO](docs/HOWTO_ES.md) | primeros pasos, desarrollo, uso del NAS y de los servicios web, solución de problemas |
| [Arquitectura](docs/ARCHITECTURE_ES.md) | esquema general, tráfico entre las VM y redirección de los servicios web |
| [Descripción detallada](docs/DETAILS_ES.md) | máquinas, almacenamiento, red y scripts |
| [Paquetes de DevC y SrvTest](docs/PACKAGES_ES.md) | paquetes instalados, clasificados por tipo y prioridad |
| [Inventario del repositorio](docs/REPOSITORY_INVENTORY_ES.md) | estructura de directorios, roles de Ansible y características de las VM |

Para [conectar VS Code a una VM](docs/HOWTO_ES.md#usar-vs-code-desde-el-anfitrión), ejecute `./script_install/vscode_setup.sh --open` en el anfitrión.

Para **abrir la página de inicio de los servidores**, ejecute `vagrant up SrvRouter SrvWeb` y abra después `http://localhost:8000` o `http://192.168.47.15`.

## Arquitectura

[![Arquitectura de DevHive](docs/architecture_ES.svg)](docs/architecture_ES.svg)

Haga clic en la imagen para ampliarla. El tráfico y los puertos se detallan en [docs/ARCHITECTURE_ES.md](docs/ARCHITECTURE_ES.md).

Vagrant y Ansible configuran cada VM en cuatro pasos.

1. Vagrant crea la máquina virtual.
2. Un script de arranque instala Ansible y `python3-apt`.
3. Vagrant utiliza `ansible_local` para ejecutar el [playbook principal](ansible/playbooks/site.yml) dentro de la VM como usuario `root`.
4. Ansible aplica el rol `common` y, a continuación, el rol propio de la VM.

Los scripts del directorio [script_install/](script_install/) permiten una instalación manual. Se describen en [docs/DETAILS_ES.md](docs/DETAILS_ES.md#scripts-de-instalación).

## Máquinas

| VM | Dirección | Rol de Ansible | RAM | vCPU | Uso |
|---|---|---|---|---|---|
| DevC | 192.168.47.5 | `devc` | 4 GB | 6 | desarrollo en C, C++ y Python con Docker |
| SrvTest | 192.168.47.6 | `test` | 1 GB | 2 | pruebas y análisis con Docker |
| Srvbdd | 192.168.47.7 | `postgresql` | 512 MB | 2 | base de datos PostgreSQL |
| Jenkins | 192.168.47.8 | `jenkins` | 1 GB | 4 | integración continua (Java 21) |
| Gitlab | 192.168.47.9 | `gitlab` | 2,5 GB | 4 | gestión del código fuente |
| SrvSonar | 192.168.47.10 | `sonarqube` | 3 GB | 2 | análisis de código con SonarQube (puerto 9000) |
| SrvMonitoring | 192.168.47.11 | `monitoring` | 1 GB | 2 | supervisión con Prometheus (puerto 9090) y Grafana (puerto 3000) |
| SrvProject | 192.168.47.12 | `project` | 1 GB | 2 | seguimiento de proyectos e incidencias con Redmine (puerto 3000) |
| SrvNas | 192.168.47.13 | `nas` | 1 GB | 2 | NAS OpenMediaVault 8 (Debian 13) con los recursos compartidos NFS `dev`, `test` y `data` |
| SrvLog | 192.168.47.14 | `logs` | 512 MB | 1 | centralización de los registros (rsyslog, puerto TCP 514) |
| SrvWeb | 192.168.47.15 | `web` | 512 MB | 1 | alojamiento de la página de inicio de los servidores |
| SrvRouter | 192.168.47.254 | `router` | 512 MB | 1 | NTP, DHCP, DNS y enrutamiento de la red privada |

## Requisitos

Instale Vagrant (versión 2.4 o posterior) y VirtualBox (versión 7 o posterior) en el equipo anfitrión. Necesita acceso a Internet para descargar los paquetes y las imágenes de las VM.

Antes de iniciar varias VM a la vez, compruebe que el anfitrión dispone de memoria, núcleos de procesador y espacio en disco suficientes para el [perfil elegido](#recursos).

## Recursos

Elija un perfil según las VM que necesite.

| Perfil | Máquinas que se inician | Memoria | Procesadores virtuales |
|---|---|---|---|
| Desarrollo | SrvRouter, SrvLog, SrvNas, SrvWeb y DevC | unos 6,5 GB | 11 |
| Integración continua | Las cinco VM del perfil «Desarrollo», además de Jenkins, Gitlab y SrvSonar | unos 13 GB | 21 |
| Completo | Las 12 VM | unos 16,5 GB | 29 |

Estas cifras corresponden a los recursos asignados en el archivo [`vagrantfile`](vagrantfile). Las necesidades reales de cada perfil están por comprobar.

Si una VM no tiene espacio de intercambio, Ansible crea un archivo de intercambio de 1 GB durante la instalación. Ansible también configura GitLab para limitar su consumo de memoria.

Si a una VM le falta memoria, aumente el valor de `:ram` en el archivo `vagrantfile`. Después, ejecute `vagrant reload <VM>` en el anfitrión y sustituya `<VM>` por el nombre de la máquina.

Los discos virtuales ocupan más espacio en el anfitrión a medida que se llenan. El disco de `DevC` y el disco de datos del NAS pueden alcanzar 100 GB cada uno. Para las demás VM con Debian 12, el límite es de 20 GB por disco.

En Windows, puede [guardar los discos virtuales en una unidad distinta de `C:`](docs/HOWTO_ES.md#elegir-el-disco-en-windows-y-limitar-la-memoria-de-wsl).

## Primeros pasos

En el anfitrión, sitúese en la raíz del repositorio. Instale el complemento `vagrant-hostsupdater`, compruebe la configuración e inicie las VM del perfil «Desarrollo» en el orden indicado.

```sh
vagrant plugin install vagrant-hostsupdater
vagrant validate
vagrant up SrvRouter
vagrant up SrvLog
vagrant up SrvNas
vagrant up SrvWeb
vagrant up DevC
vagrant ssh DevC
```

El comando `vagrant ssh DevC` abre una sesión en `DevC`. Escriba `exit` para volver al terminal del anfitrión.

Sin argumentos, `vagrant up` inicia las 12 VM. Para actualizar solo la configuración de `DevC`, ejecute los dos comandos siguientes en el anfitrión. El primero sincroniza los archivos del repositorio y el segundo ejecuta Ansible en la VM.

```sh
vagrant rsync DevC && vagrant provision DevC
```

El directorio [ansible/](ansible/) contiene la configuración de Ansible. Los roles están en [ansible/playbooks/roles/](ansible/playbooks/roles/).

## Almacenamiento en el NAS

Las VM montan los recursos compartidos del NAS en el primer acceso.

| VM | Directorio local | Recurso compartido |
|---|---|---|
| DevC | `/home/vagrant/Devel` | `dev` |
| SrvTest | `/home/vagrant/Devel` | `test` |
| Todas las VM excepto SrvNas | `/mnt/nas` | `data` |

Inicie el NAS con `vagrant up SrvNas` antes de utilizar estos directorios. Para acceder a la interfaz web, abra `http://192.168.47.13` e inicie sesión con la cuenta `admin` y la contraseña inicial `openmediavault`. **Cambie esta contraseña la primera vez que inicie sesión.**

**Haga una copia de seguridad de sus datos antes de ejecutar `vagrant destroy SrvNas`.** Este comando también borra el disco de datos del NAS.

## Registros, hora y red

- **Registros** — `SrvLog` centraliza los registros de las demás VM en `/var/log/remote/<máquina>/<programa>.log` y los conserva durante 14 días. Si `SrvLog` no está disponible, cada VM guarda hasta 200 MB de registros pendientes de envío.
- **Hora** — `SrvRouter` proporciona la hora a las demás VM mediante chrony. Los servidores de hora de Debian toman el relevo si es necesario.
- **DHCP y DNS** — `SrvRouter` asigna a cada máquina nueva de la red privada una dirección entre `192.168.47.100` y `192.168.47.200`. También resuelve los nombres de las VM.
- **Enrutamiento** — Las máquinas añadidas a la red privada acceden a Internet a través de `SrvRouter` (NAT). Las VM gestionadas por Vagrant conservan su dirección fija y solo utilizan el router después de ejecutar `route_via_router.sh`.

En el anfitrión, ejecute `VBoxManage list dhcpservers` para comprobar que el servidor DHCP de VirtualBox está desactivado en la red privada. Solo `SrvRouter` debe asignar en ella direcciones IP por DHCP.

## Inventario y enrutamiento

En el anfitrión, abra un terminal en la raíz del repositorio. En Windows, utilice WSL o Git Bash. Elija el comando que corresponda a la operación deseada.

```sh
# Hacer el inventario de las VM y configurar el envío de los registros a SrvLog
./script_install/inventory_vms.sh

# Guardar el inventario sin modificar la configuración de los registros
./script_install/inventory_vms.sh --inventory-only --csv inventario.csv

# Hacer pasar el tráfico de Internet de las VM por SrvRouter
./script_install/route_via_router.sh

# Restablecer el acceso directo a Internet de DevC
./script_install/route_via_router.sh --undo DevC
```

Una vez activado el enrutamiento, mantenga `SrvRouter` en marcha para que las VM afectadas conserven el acceso a Internet. Las consultas DNS y las conexiones SSH siguen pasando por la interfaz NAT de Vagrant.

## Acceso a los servicios web

Las direcciones siguientes solo funcionan en el anfitrión. Para acceder a un servicio, inicie `SrvRouter` y la VM que aloja ese servicio. Si modifica las reglas de redirección en la lista `WEB_FORWARDS` del archivo `vagrantfile`, ejecute `vagrant reload --provision SrvRouter`.

| Dirección en el anfitrión | Servicio |
|---|---|
| `http://localhost:8080` | Jenkins |
| `http://localhost:8081` | GitLab |
| `http://localhost:9000` | SonarQube |
| `http://localhost:3000` | Grafana |
| `http://localhost:9090` | Prometheus |
| `http://localhost:3001` | Redmine |
| `http://localhost:8088` | OpenMediaVault |
| `http://localhost:8000` | página de inicio de los servidores |

## Desarrollo y pruebas

Las pruebas de C++ utilizan Catch2 v2 (paquete Debian `catch2`). Para compilar un proyecto CMake y ejecutar sus pruebas, ejecute los siguientes comandos en la raíz del proyecto.

```sh
cmake -S . -B build
cmake --build build
cd build && ctest --output-on-failure
```

`DevC` incluye Valgrind y las herramientas AddressSanitizer y UndefinedBehaviorSanitizer de GCC y Clang. El script siguiente activa estas dos últimas herramientas durante la compilación.

```sh
envdev-sanitize-build /chemin/source /chemin/build
```

## Seguridad y limitaciones

El repositorio no contiene ningún secreto de producción. Antes de utilizarlo fuera de una red local de confianza, sustituya las contraseñas predeterminadas y compruebe qué servicios están expuestos en la red.

El registro privado de Docker (`install_srvregistry.sh`) no forma parte de la configuración de Ansible.
