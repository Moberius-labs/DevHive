# Paquetes instalados en DevC y SrvTest

[Français](PACKAGES.md) · [English](PACKAGES_EN.md) · [Deutsch](PACKAGES_DE.md) · **Español**

[README](https://github.com/Moberius-labs/DevHive/blob/main/README_ES.md) · [HOWTO](HOWTO_ES.md) · [Inventario](REPOSITORY_INVENTORY_ES.md)

Esta lista procede de los roles de Ansible `common`, `devc`, `test` y `docker`, así como del script de arranque del `vagrantfile`. Recoge los paquetes solicitados explícitamente y excluye los que se instalan únicamente como dependencias.

## Prioridades

La clasificación propuesta aquí es orientativa. El repositorio no define ninguna prioridad de instalación.

| Prioridad | Significado |
|---|---|
| **P1** | paquete indispensable para que la VM cumpla su función |
| **P2** | paquete importante para la calidad del código, el diagnóstico o el buen funcionamiento de la VM |
| **P3** | paquete opcional para mayor comodidad o necesidades puntuales |

## Vista resumida

La marca **(D)** designa los paquetes propios de DevC. Los demás paquetes se instalan en las dos VM.

| Tipo | P1 | P2 | P3 |
|---|---|---|---|
| **Compilación** | `build-essential`, `cmake`, `ninja-build` | `clang` (D), `pkg-config` | `ccache` (D), `bear` (D), `dkms` (D) |
| **Lenguajes** | `python3-venv` | `python3-pip`, `python3-dev` (D) | `default-jdk` (D), `nodejs` (D), `npm` (D) |
| **Bibliotecas** | — | — | `libsdl2-dev` (D), `libopencv-dev` (D), `numpy` (D), `paramiko` (D), `PyYAML` (D), `Jinja2` (D), `Django` (D) |
| **Pruebas** | `catch2`, `pytest` | `libcriterion-dev`, `libcppunit-dev`, `robotframework` | — |
| **Calidad del código** | — | `cppcheck`, `clang-format` (D), `clang-tidy` (D), `clangd` (D), `ruff` (D) | `shellcheck` (D), `ansible-lint` (D), `yamllint` (D), `pre-commit` (D) |
| **Depuración y mediciones** | `gdb` | `valgrind`, `lcov`, `strace` (D) | `gdbserver` (D), `lldb` (D), `gcovr`, `ltrace` (D), `linux-perf` (D), `heaptrack` (D) |
| **Contenedores** | `docker-ce`, `docker-ce-cli`, `containerd.io`, `docker-compose-plugin` | — | — |
| **Documentación** | — | — | `doxygen` (D), `graphviz` (D) |
| **Sistema y red** | `ansible`, `python3-apt`, `git`, `sudo`, `ca-certificates`, `curl`, `nfs-common` | `gnupg`, `cloud-guest-utils`, `chrony`, `rsyslog`, `rsync` (D) | `wget` (D), `unzip` (D), `sshpass`, `net-tools`, `telnet`, `tcpdump` (D) |
| **Comodidad** | — | `vim` | `tree`, `htop` (D), `tmux` (D), `jq` (D), `ripgrep` (D) |

## Número de paquetes

| VM | P1 | P2 | P3 | Total |
|---|---|---|---|---|
| DevC | 18 | 21 | 36 | 75 |
| SrvTest | 18 | 13 | 5 | 36 |

## Detalle por tipo

Un asterisco señala un paquete de Python instalado con `pip` en el entorno virtual `~/.venv/envdev`.

### Compilación

| Paquete | Prioridad | DevC | SrvTest | Uso |
|---|---|---|---|---|
| `build-essential` | P1 | ✓ | ✓ | GCC, G++ y GNU Make |
| `cmake` | P1 | ✓ | ✓ | generación de los archivos de compilación |
| `ninja-build` | P1 | ✓ | ✓ | compilación rápida |
| `clang` | P2 | ✓ | — | segundo compilador |
| `pkg-config` | P2 | ✓ | ✓ | búsqueda de bibliotecas |
| `ccache` | P3 | ✓ | — | caché de compilación |
| `bear` | P3 | ✓ | — | generación de `compile_commands.json` |
| `dkms` | P3 | ✓ | — | módulos del núcleo |

### Lenguajes

| Paquete | Prioridad | DevC | SrvTest | Uso |
|---|---|---|---|---|
| `python3-venv` | P1 | ✓ | ✓ | entornos virtuales de Python |
| `python3-pip` | P2 | ✓ | ✓ | instalación de paquetes de Python |
| `python3-dev` | P2 | ✓ | — | cabeceras de Python |
| `default-jdk` | P3 | ✓ | — | desarrollo en Java |
| `nodejs` | P3 | ✓ | — | desarrollo en JavaScript |
| `npm` | P3 | ✓ | — | paquetes de JavaScript |

### Bibliotecas

| Paquete | Prioridad | DevC | SrvTest | Uso |
|---|---|---|---|---|
| `libsdl2-dev` | P3 | ✓ | — | gráficos 2D (SDL2) |
| `libopencv-dev` | P3 | ✓ | — | procesamiento de imágenes (OpenCV) |
| `numpy` \* | P3 | ✓ | — | cálculo numérico |
| `paramiko` \* | P3 | ✓ | — | conexiones SSH en Python |
| `PyYAML` \* | P3 | ✓ | — | lectura y escritura de archivos YAML |
| `Jinja2` \* | P3 | ✓ | — | plantillas de archivos |
| `Django` \* | P3 | ✓ | — | aplicaciones web |

### Pruebas

| Paquete | Prioridad | DevC | SrvTest | Uso |
|---|---|---|---|---|
| `catch2` | P1 | ✓ | ✓ | pruebas de C++ |
| `pytest` \* | P1 | ✓ | ✓ | pruebas de Python |
| `libcriterion-dev` | P2 | ✓ | ✓ | pruebas en C y C++ (Criterion) |
| `libcppunit-dev` | P2 | ✓ | ✓ | pruebas de C++ (CppUnit) |
| `robotframework` \* | P2 | ✓ | ✓ | pruebas de aceptación |

### Calidad del código

| Paquete | Prioridad | DevC | SrvTest | Uso |
|---|---|---|---|---|
| `cppcheck` | P2 | ✓ | ✓ | análisis estático del código C y C++ |
| `clang-format` | P2 | ✓ | — | formato del código C y C++ |
| `clang-tidy` | P2 | ✓ | — | análisis estático del código C++ |
| `clangd` | P2 | ✓ | — | autocompletado en el editor |
| `ruff` \* | P2 | ✓ | — | análisis y formato del código Python |
| `shellcheck` | P3 | ✓ | — | análisis de los scripts de shell |
| `ansible-lint` | P3 | ✓ | — | análisis de los roles de Ansible |
| `yamllint` | P3 | ✓ | — | análisis de los archivos YAML |
| `pre-commit` | P3 | ✓ | — | comprobaciones antes de cada commit |

### Depuración y mediciones

| Paquete | Prioridad | DevC | SrvTest | Uso |
|---|---|---|---|---|
| `gdb` | P1 | ✓ | ✓ | depurador |
| `valgrind` | P2 | ✓ | ✓ | detección de accesos no válidos a la memoria y de fugas de memoria |
| `lcov` | P2 | ✓ | ✓ | medición de la cobertura del código |
| `strace` | P2 | ✓ | — | seguimiento de las llamadas al sistema |
| `gdbserver` | P3 | ✓ | — | depuración remota |
| `lldb` | P3 | ✓ | — | depurador de LLVM |
| `gcovr` | P3 | ✓ | ✓ | informes de cobertura |
| `ltrace` | P3 | ✓ | — | seguimiento de las llamadas a funciones de bibliotecas |
| `linux-perf` | P3 | ✓ | — | análisis del rendimiento |
| `heaptrack` | P3 | ✓ | — | análisis del uso de la memoria |

### Contenedores

| Paquete | Prioridad | DevC | SrvTest | Uso |
|---|---|---|---|---|
| `docker-ce` | P1 | ✓ | ✓ | motor de Docker |
| `docker-ce-cli` | P1 | ✓ | ✓ | comando `docker` |
| `containerd.io` | P1 | ✓ | ✓ | ejecución de los contenedores |
| `docker-compose-plugin` | P1 | ✓ | ✓ | comando `docker compose` |

### Documentación

| Paquete | Prioridad | DevC | SrvTest | Uso |
|---|---|---|---|---|
| `doxygen` | P3 | ✓ | — | documentación del código |
| `graphviz` | P3 | ✓ | — | esquemas para Doxygen |

### Sistema y red

| Paquete | Prioridad | DevC | SrvTest | Uso |
|---|---|---|---|---|
| `ansible` | P1 | ✓ | ✓ | configuración de la VM |
| `python3-apt` | P1 | ✓ | ✓ | gestión de paquetes con Ansible |
| `git` | P1 | ✓ | ✓ | control de versiones |
| `sudo` | P1 | ✓ | ✓ | permisos de administración |
| `ca-certificates` | P1 | ✓ | ✓ | certificados HTTPS |
| `curl` | P1 | ✓ | ✓ | descargas |
| `nfs-common` | P1 | ✓ | ✓ | montaje de los directorios del NAS |
| `gnupg` | P2 | ✓ | ✓ | clave del repositorio de Docker |
| `cloud-guest-utils` | P2 | ✓ | ✓ | ampliación del disco |
| `chrony` | P2 | ✓ | ✓ | sincronización de la hora |
| `rsyslog` | P2 | ✓ | ✓ | envío de los registros a `SrvLog` |
| `rsync` | P2 | ✓ | — | sincronización de archivos |
| `wget` | P3 | ✓ | — | descargas |
| `unzip` | P3 | ✓ | — | archivos ZIP |
| `sshpass` | P3 | ✓ | ✓ | SSH con contraseña en un script |
| `net-tools` | P3 | ✓ | ✓ | comandos `ifconfig` y `netstat` |
| `telnet` | P3 | ✓ | ✓ | prueba de un puerto |
| `tcpdump` | P3 | ✓ | — | captura del tráfico de red |

### Comodidad

| Paquete | Prioridad | DevC | SrvTest | Uso |
|---|---|---|---|---|
| `vim` | P2 | ✓ | ✓ | editor de texto |
| `tree` | P3 | ✓ | ✓ | árbol de directorios |
| `htop` | P3 | ✓ | — | seguimiento de los procesos |
| `tmux` | P3 | ✓ | — | multiplexor de terminal |
| `jq` | P3 | ✓ | — | procesamiento de datos JSON |
| `ripgrep` | P3 | ✓ | — | búsqueda en los archivos |

## Diferencias entre las dos VM

Las dos VM disponen de las mismas bibliotecas y herramientas de prueba. Solo la VM DevC dispone de `clang` y de `clang-tidy`.
