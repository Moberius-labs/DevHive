![DevHive: Un entorno completo de desarrollo de software con Vagrant](banner_ES.svg)

# DevHive

[Français](DETAILS_FR.md) · [English](DETAILS_EN.md) · [Deutsch](DETAILS_DE.md) · **Español**

[README principal](https://github.com/Moberius-labs/DevHive/blob/main/README_ES.md) · **[HOWTO](HOWTO_ES.md)** · [Inventario del repositorio](REPOSITORY_INVENTORY_ES.md)

**DevHive** es un entorno local de desarrollo e integración basado en Vagrant, VirtualBox y Debian. Todas las máquinas virtuales (VM) funcionan con Debian 12, excepto el servidor de almacenamiento en red (NAS), que funciona con Debian 13.

## Arquitectura

Vagrant y Ansible configuran cada VM en cuatro pasos.

1. Vagrant crea la máquina virtual.
2. Un script de arranque instala Ansible y `python3-apt`.
3. Vagrant utiliza `ansible_local` para ejecutar el [playbook principal](https://github.com/Moberius-labs/DevHive/blob/main/ansible/playbooks/site.yml) en la VM con los permisos del usuario `root`.
4. Ansible aplica el rol `common` y después el rol propio de la VM.

El rol `docker` lo comparten las VM que utilizan contenedores.

## Máquinas y roles

| VM | Dirección IP | Función | RAM | vCPU | Uso |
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

## Requisitos en el anfitrión

Instale Vagrant (versión 2.4 o posterior) y VirtualBox (versión 7 o posterior) en el equipo anfitrión. Compruebe que dispone de acceso a Internet para descargar los paquetes y las imágenes de las VM.

Antes de iniciar varias VM a la vez, compruebe que el anfitrión dispone de suficiente memoria, núcleos de procesador y espacio en disco para el [perfil elegido](#recursos).

A continuación, instale el complemento `vagrant-hostsupdater`.

```sh
vagrant plugin install vagrant-hostsupdater
```

## Recursos

| Perfil | Máquinas que se inician | Memoria | Procesadores virtuales |
|---|---|---|---|
| Desarrollo | SrvRouter, SrvLog, SrvNas, SrvWeb, DevC | unos 6,5 GB | 11 |
| Integración continua | Las cinco VM del perfil «Desarrollo», además de Jenkins, Gitlab y SrvSonar | unos 13 GB | 21 |
| Completo | Las 12 VM | unos 16,5 GB | 29 |

Estas cifras corresponden a los recursos asignados en el archivo [`../vagrantfile`](https://github.com/Moberius-labs/DevHive/blob/main/vagrantfile). Falta comprobar las necesidades reales de cada perfil.

Si una VM no dispone de espacio de intercambio, Ansible crea un archivo de intercambio de 1 GB durante la instalación. Ansible también configura GitLab para limitar su consumo de memoria.

Si a una VM le falta memoria, aumente el valor del parámetro `:ram` en el archivo `vagrantfile`. Después, ejecute `vagrant reload <VM>` en el anfitrión y sustituya `<VM>` por el nombre de la máquina.

Los discos virtuales ocupan cada vez más espacio en el anfitrión a medida que se llenan. El disco de `DevC` y el disco de datos del NAS tienen cada uno una capacidad máxima de 100 GB. En las demás VM con Debian 12, la capacidad máxima es de 20 GB por disco.

## Utilización

Desde la raíz del repositorio en el anfitrión, inicie el NAS y después las VM de desarrollo y de pruebas. El último comando abre una sesión SSH en `DevC`.

```sh
vagrant validate
vagrant up SrvNas            # El NAS aloja los directorios de trabajo de DevC y SrvTest.
vagrant up DevC SrvTest
vagrant ssh DevC
```

Escriba `exit` para volver al terminal del anfitrión antes de ejecutar otro comando de Vagrant.

- Para iniciar las 12 VM, ejecute `vagrant up` sin argumentos.
- Para aplicar a `DevC` los cambios realizados en los roles de Ansible, ejecute `vagrant rsync DevC && vagrant provision DevC`.
- Si ha modificado los recursos de `DevC` en el archivo `vagrantfile`, ejecute `vagrant reload --provision DevC`.

## Almacenamiento en el NAS

**Sin el NAS** — Para usar `DevC` sola, ejecute `ENVDEV_NAS=off vagrant up DevC` (PowerShell: `$env:ENVDEV_NAS="off"` antes de `vagrant up DevC`). `~/Devel` es entonces una carpeta del disco local y `/mnt/nas` no se monta. La VM recuerda esta elección; `ENVDEV_NAS=on` restablece el montaje en un aprovisionamiento. En una VM existente: `vagrant rsync DevC` y después `ENVDEV_NAS=off vagrant provision DevC`. Los archivos ya guardados en el NAS permanecen allí y no se copian a la VM.

| VM | Directorio local | Recurso compartido |
|---|---|---|
| DevC | `/home/vagrant/Devel` | `dev` |
| SrvTest | `/home/vagrant/Devel` | `test` |
| Todas las VM excepto SrvNas | `/mnt/nas` | `data` |

- Los recursos compartidos se montan en el primer acceso. Una VM se inicia aunque el NAS esté apagado.
- En el NAS, los archivos creados desde las VM pertenecen a la cuenta `vagrant`.
- Abra `http://192.168.47.13` e inicie sesión en la cuenta `admin` con la contraseña inicial `openmediavault`. **Cambie esta contraseña en el primer inicio de sesión.**
- Los datos se guardan en un disco independiente de 100 GB. Haga una copia de seguridad de sus datos antes de ejecutar `vagrant destroy SrvNas`, porque este comando también borra ese disco.
- Para evitar compilaciones lentas en un recurso compartido NFS, coloque el directorio de compilación en el disco local (`cmake -S ~/Devel/mi_proyecto -B ~/build`).

## Registros, hora y red

- **Registros** — `SrvLog` centraliza los registros de las demás VM en `/var/log/remote/<máquina>/<programa>.log` y los conserva durante 14 días. Si `SrvLog` no está disponible, cada VM conserva hasta 200 MB de registros pendientes de envío.
- **Hora** — Gracias a chrony, `SrvRouter` proporciona la hora a las demás VM. Los servidores de hora de Debian toman el relevo en caso necesario.
- **DHCP y DNS** — `SrvRouter` asigna a cada máquina nueva de la red privada una dirección entre `192.168.47.100` y `192.168.47.200`. También resuelve los nombres de las VM.
- **Enrutamiento** — Las máquinas añadidas a la red privada acceden a Internet a través de `SrvRouter` (NAT). Las VM gestionadas por Vagrant conservan su dirección fija y solo pasan por el router después de ejecutar `route_via_router.sh`.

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

Después de activar el enrutamiento, deje `SrvRouter` en marcha para que las VM afectadas conserven su acceso a Internet. Las consultas DNS y las conexiones SSH siguen pasando por la interfaz NAT de Vagrant.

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

En `DevC` y `SrvTest` dispone de Docker, de Valgrind y de las bibliotecas de pruebas Catch2, Criterion y CppUnit. Las herramientas lcov y gcovr permiten medir la cobertura del código. El entorno virtual de Python (`~/.venv/envdev`) incluye `pytest` y Robot Framework.

`DevC` ofrece además GCC, Clang, las herramientas `clang-format`, `clang-tidy` y `clangd`, así como depuradores y herramientas de análisis de rendimiento.

Las pruebas de C++ utilizan Catch2 v2 (paquete Debian `catch2`). Para compilar un proyecto CMake y ejecutar sus pruebas, ejecute los siguientes comandos en la raíz del proyecto.

```sh
cmake -S . -B build
cmake --build build
cd build && ctest --output-on-failure
```

El siguiente script compila un proyecto con AddressSanitizer y UndefinedBehaviorSanitizer.

```sh
envdev-sanitize-build /ruta/al/codigo /ruta/al/build
```

## Scripts de instalación

Vagrant utiliza Ansible para configurar las VM. Los scripts de instalación del directorio [../script_install/](https://github.com/Moberius-labs/DevHive/tree/main/script_install) también permiten instalar el software manualmente en una máquina existente, con los permisos del usuario `root`. Las utilidades marcadas con «desde el anfitrión» se ejecutan en la máquina física.

| Script | Función |
|---|---|
| [install_libs_devC.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/install_libs_devC.sh) | instala las herramientas y bibliotecas de desarrollo y después Docker |
| [tools_python_install_devC.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/tools_python_install_devC.sh) | crea el entorno virtual de Python `~/.venv/envdev` |
| [tools_test_install_devC.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/tools_test_install_devC.sh) | instala las herramientas de prueba y análisis, `pytest` y Robot Framework, y después Docker |
| [install_docker.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/install_docker.sh) | instala Docker Engine y Docker Compose |
| [install_srvnas.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/install_srvnas.sh) | instala el NAS OpenMediaVault (Debian 13) con el rol `nas`; indique el disco de datos vacío con `DATA_DISK=/dev/sdX` |
| [mount_nas.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/mount_nas.sh) | monta los recursos compartidos del NAS (`sudo ./mount_nas.sh dev` o `test`) |
| [inventory_vms.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/inventory_vms.sh) | hace el inventario de las VM y configura el envío de sus registros a `SrvLog` (desde el anfitrión) |
| [route_via_router.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/route_via_router.sh) | configura las VM para acceder a Internet a través de `SrvRouter` (desde el anfitrión) |
| [vscode_setup.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/vscode_setup.sh) | configura la conexión SSH de VS Code con las VM (desde el anfitrión) |
| [install_srvbdd.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/install_srvbdd.sh) | instala PostgreSQL |
| [install_p1jenkins.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/install_p1jenkins.sh) | instala Java 21, Jenkins y Docker |
| [install_srvgitlab.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/install_srvgitlab.sh) | instala GitLab CE |
| [install_srvsonarqube.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/install_srvsonarqube.sh) | instala SonarQube con Docker Compose |
| [install_srvregistry.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/install_srvregistry.sh) | instala un registro privado de Docker (no gestionado por Ansible) |

Los demás scripts son más antiguos y Vagrant no los utiliza. Los que instalan Tomcat, GlassFish, Maven, Firefox, nginx, Xfce, los JDK 7 y 8 y el servidor de VS Code se han reparado para Debian 12, al igual que los que configuran la cuenta `mober` y el archivo `/etc/hosts`. Tomcat 8.5, GlassFish 3.1, Maven 3.5, Firefox 68 y los JDK 7 y 8 son versiones antiguas. El script `closure.sh` limpia una VM y después la apaga.

## Seguridad y limitaciones

El repositorio no contiene ningún secreto de producción. Antes de cualquier uso fuera de una red local de confianza, sustituya las contraseñas predeterminadas y compruebe qué servicios están expuestos en la red.

El registro privado de Docker no está integrado en la configuración de Ansible.
