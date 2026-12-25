# Guía práctica del entorno DevHive

[Français](HOWTO.md) · [English](HOWTO_EN.md) · [Deutsch](HOWTO_DE.md) · **Español**

[Presentación](https://github.com/Moberius-labs/DevHive/blob/main/README_ES.md) · [Descripción detallada](DETAILS_ES.md) · [Inventario del repositorio](REPOSITORY_INVENTORY_ES.md)

En esta guía, el **anfitrión** es el equipo en el que ejecuta Vagrant. Vagrant crea en él **máquinas virtuales** (VM) que funcionan con Debian.

> Los procedimientos describen la configuración del repositorio. Todavía no se han probado de principio a fin en las VM.

## Índice

1. [Preparar el anfitrión](#1-preparar-el-anfitrión)
2. [Primer inicio](#2-primer-inicio)
3. [Gestionar las VM a diario](#3-gestionar-las-vm-a-diario)
4. [Desarrollar y probar](#4-desarrollar-y-probar)
5. [Usar el NAS](#5-usar-el-nas)
6. [Acceder a los servicios web](#6-acceder-a-los-servicios-web)
7. [Gestionar el inventario, los registros, la hora y la red](#7-gestionar-el-inventario-los-registros-la-hora-y-la-red)
8. [Modificar el entorno](#8-modificar-el-entorno)
9. [Solución de problemas](#9-solución-de-problemas)
10. [Limitaciones conocidas](#10-limitaciones-conocidas)

## 1. Preparar el anfitrión

Necesita acceso a Internet, Git, Vagrant (versión 2.4 o posterior) y VirtualBox (versión 7 o posterior).

### Elegir el disco en Windows y limitar la memoria de WSL

Si a la unidad `C:` le falta espacio, puede guardar los discos virtuales en otra unidad. Una vez instalado VirtualBox, ejecute los comandos siguientes en PowerShell **antes de iniciar la primera VM**. Adapte las rutas a la unidad elegida. Este ejemplo utiliza la unidad `D:`. Si Vagrant ya está instalado, omita el último comando.

```powershell
& "$env:ProgramFiles\Oracle\VirtualBox\VBoxManage.exe" setproperty machinefolder "D:\VirtualBox VMs"
setx VAGRANT_HOME "D:\vagrant.d"
winget install Hashicorp.Vagrant
```

Abra un terminal nuevo para que el cambio de `VAGRANT_HOME` surta efecto.

Si utiliza WSL al mismo tiempo que las VM, puede limitar su consumo de memoria con el parámetro `memory=` del archivo `.wslconfig`.

### Clonar el repositorio y comprobar la configuración

En todos los comandos `git clone` de la guía, sustituya `<url-del-repositorio>` por la URL del repositorio, sin los signos `<` y `>`. Del mismo modo, sustituya `<VM>` por el nombre de la máquina correspondiente, por ejemplo `DevC`.

```sh
vagrant --version
vagrant plugin install vagrant-hostsupdater
git clone <url-del-repositorio> devhive
cd devhive
vagrant validate
```

### Elegir las VM que se van a iniciar

La tabla indica los recursos asignados al conjunto de las VM de cada perfil.

| Perfil | Máquinas que se inician | Memoria | Procesadores virtuales |
|---|---|---|---|
| Desarrollo | SrvRouter, SrvLog, SrvNas, SrvWeb y DevC | unos 6,5 GB | 11 |
| Integración continua | Las cinco VM del perfil «Desarrollo», además de Jenkins, Gitlab y SrvSonar | unos 13 GB | 21 |
| Completo | Las 12 VM | unos 16,5 GB | 29 |

El archivo [`vagrantfile`](https://github.com/Moberius-labs/DevHive/blob/main/vagrantfile) define los recursos de cada VM. Utilice `:ram` para ajustar la cantidad de memoria (en MB) y `:cpu` para elegir el número de procesadores virtuales.

Si una VM no tiene espacio de intercambio, Ansible crea un archivo de intercambio de 1 GB durante la instalación. Para reducir el consumo de memoria de GitLab, Ansible limita el servidor web a un solo proceso y desactiva la supervisión integrada.

Si la falta de memoria ralentiza una VM o provoca el cierre de algunos procesos, aumente el valor de `:ram` de esa VM y ejecute `vagrant reload <VM>`.

## 2. Primer inicio

En el anfitrión, sitúese en la raíz del repositorio e inicie las VM del perfil «Desarrollo» en el orden indicado. La primera vez, prevea tiempo para la instalación de Ansible y del software propio de cada VM.

```sh
vagrant up SrvRouter      # Sincronización de relojes, DHCP, DNS y enrutamiento
vagrant up SrvLog         # Centralización de los registros
vagrant up SrvNas         # Archivos compartidos
vagrant up SrvWeb         # Página de inicio de los servidores
vagrant up DevC           # Máquina de desarrollo
vagrant ssh DevC
```

El último comando abre una sesión SSH en `DevC`. Un mensaje de bienvenida en color recuerda el nombre, la dirección y el uso de la VM. Para volver al terminal del anfitrión, escriba `exit`.

El mensaje está disponible en francés, inglés, alemán y español. Utiliza el idioma que transmite su conexión SSH o, en su defecto, el que tenía el anfitrión cuando se configuró la VM. Para elegir otro, ejecute `echo es > ~/.envdev_lang` en la VM con `fr`, `en`, `de` o `es`.

Puede iniciar las demás VM cuando las necesite, por ejemplo con `vagrant up Jenkins`. Si añade una VM al archivo `vagrantfile`, recuerde [actualizar los permisos del NAS](#añadir-una-vm).

## 3. Gestionar las VM a diario

Ejecute los comandos `vagrant` en la raíz del repositorio en el anfitrión. Los ejemplos siguientes utilizan `DevC`. Para trabajar con otra VM, sustituya `DevC` por su nombre.

| Acción | Comando que debe ejecutar en el anfitrión |
|---|---|
| Consultar el estado de todas las VM | `vagrant status` |
| Abrir una sesión SSH | `vagrant ssh DevC` |
| Detener la VM | `vagrant halt DevC` |
| Reiniciar la VM | `vagrant reload DevC` |
| Copiar en la VM los cambios del repositorio y aplicar la configuración | `vagrant rsync DevC && vagrant provision DevC` |
| Reiniciar la VM tras modificar la memoria, el disco o la red | `vagrant reload --provision DevC` |
| Eliminar la VM y sus datos locales | `vagrant destroy DevC` |

Vagrant copia el repositorio del anfitrión en el directorio `/vagrant` de la VM. **Los cambios que haga en ese directorio no se copian de vuelta al anfitrión.**

Después de modificar archivos en el anfitrión, actualice la copia de la VM con `vagrant rsync` o `vagrant reload`. Si ejecuta directamente `vagrant provision`, Ansible seguirá utilizando la copia antigua.

## 4. Desarrollar y probar

### Elegir el directorio de trabajo

Para abrir una sesión en `DevC`, ejecute `vagrant ssh DevC` en el anfitrión. En la sesión SSH, clone el repositorio en `~/Devel`. Este directorio se encuentra en el servidor de almacenamiento en red (NAS).

```sh
cd ~/Devel
git clone <url-del-repositorio> devhive
```

### Compilar y ejecutar las pruebas

Conserve el código fuente en el NAS y compile el proyecto en el disco local de `DevC`. Así evitará transferir los archivos intermedios por la red en cada compilación.

```sh
cd ~/Devel/mi_proyecto
cmake -S . -B ~/build -G Ninja
cmake --build ~/build
cd ~/build && ctest --output-on-failure
```

Para compilar solo el programa y sus bibliotecas, añada `-DBUILD_TESTING=OFF` al primer comando `cmake` y omita la última línea.

### Añadir una prueba

Las pruebas de C++ pueden utilizar Catch2 v2. En su proyecto, cree el archivo `test/test_ejemplo.cpp` con el código siguiente.

```cpp
#include <catch2/catch.hpp>

TEST_CASE("descripción de la prueba", "[ejemplo]")
{
    REQUIRE(1 + 1 == 2);
}
```

A continuación, abra `test/CMakeLists.txt`. En la llamada a `add_executable`, añada `test_ejemplo.cpp` a la lista de archivos fuente. Vuelva a compilar el proyecto y ejecute de nuevo las pruebas.

### Buscar errores en el código C++

**Accesos no válidos a la memoria y comportamientos indefinidos**

En `DevC`, compile el proyecto con AddressSanitizer y UndefinedBehaviorSanitizer y ejecute después el programa obtenido.

```sh
envdev-sanitize-build ~/Devel/mi_proyecto ~/build-san
```

**Fugas de memoria**

Ejecute Valgrind y sustituya `./mi_programa` por la ruta de su ejecutable.

```sh
valgrind --leak-check=full ./mi_programa
```

**Análisis estático**

Para utilizar `clang-tidy`, añada primero `-DCMAKE_EXPORT_COMPILE_COMMANDS=ON` al comando de configuración de CMake. Sustituya después `archivo.cpp` por la ruta del archivo que quiera analizar.

```sh
clang-tidy -p ~/build archivo.cpp
```

### Ejecutar las pruebas de Python

En `DevC` y `SrvTest`, el entorno virtual de Python contiene `pytest` y Robot Framework. En el directorio de su proyecto, active este entorno y ejecute las pruebas.

```sh
source ~/.venv/envdev/bin/activate
pytest
```

En `DevC`, también puede comprobar la calidad del código con Ruff.

```sh
ruff check .
```

### Comprobar que Docker funciona

En `DevC` y `SrvTest`, inicie sesión con la cuenta `vagrant` y ejecute el contenedor de prueba sin `sudo`.

```sh
docker run --rm hello-world
```

### Transferir un proyecto de DevC a SrvTest

Los directorios `~/Devel` de `DevC` y de `SrvTest` son distintos. En `DevC`, copie el proyecto en el directorio compartido `/mnt/nas`.

```sh
cp -r ~/Devel/mi_proyecto /mnt/nas/
```

Después, en `SrvTest`, copie el proyecto en su directorio de trabajo.

```sh
cp -r /mnt/nas/mi_proyecto ~/Devel/
```

### Usar VS Code desde el anfitrión

Instale VS Code en el anfitrión. La extensión Remote - SSH le permitirá abrir y modificar los archivos de la VM desde ese equipo.

En Windows, instale Git y utilice **Git Bash** para clonar el repositorio y ejecutar el script de configuración. Este script no es compatible con WSL.

En la raíz del repositorio en el anfitrión, inicie el NAS y `DevC` y ejecute después el script.

```sh
vagrant up SrvNas DevC
./script_install/vscode_setup.sh --open
```

En la ventana de VS Code conectada a `DevC`, abra la carpeta de su proyecto y acepte la instalación de las extensiones recomendadas.

Después de reiniciar una VM con `vagrant reload`, vuelva a ejecutar `vscode_setup.sh` en el anfitrión, ya que el puerto SSH de la VM puede haber cambiado.

## 5. Usar el NAS

**Sin el NAS** — Para usar `DevC` sola, ejecute `ENVDEV_NAS=off vagrant up DevC` (PowerShell: `$env:ENVDEV_NAS="off"` antes de `vagrant up DevC`). `~/Devel` es entonces una carpeta del disco local y `/mnt/nas` no se monta. La VM recuerda esta elección; `ENVDEV_NAS=on` restablece el montaje en un aprovisionamiento. En una VM existente: `vagrant rsync DevC` y después `ENVDEV_NAS=off vagrant provision DevC`. Los archivos ya guardados en el NAS permanecen allí y no se copian a la VM.

Inicie `SrvNas` antes de abrir un directorio compartido. Cada VM monta automáticamente el recurso compartido la primera vez que accede a él.

| Recurso compartido | Directorio en la VM | Máquinas autorizadas |
|---|---|---|
| `dev` | `/home/vagrant/Devel` | DevC |
| `test` | `/home/vagrant/Devel` | SrvTest |
| `data` | `/mnt/nas` | Todas las VM excepto SrvNas |

### Acceder a la interfaz de administración

Abra `http://192.168.47.13` en su navegador. Si `SrvRouter` está en marcha, también puede utilizar `http://localhost:8088` desde el anfitrión.

Inicie sesión con la cuenta `admin` y la contraseña inicial `openmediavault`. **Cambie esta contraseña la primera vez que inicie sesión.**

### Hacer una copia de seguridad de los datos

**El comando `vagrant destroy SrvNas` borra el disco de datos del NAS.** Antes de eliminar esta VM, copie los tres recursos compartidos en el anfitrión.

Compruebe que `SrvNas`, `DevC` y `SrvTest` están en marcha. En el anfitrión, cree un archivo de configuración SSH y copie después el contenido de los recursos `data`, `dev` y `test` en tres directorios distintos.

```sh
# El filtro elimina la línea que contiene START para conservar solo la configuración SSH.
vagrant ssh-config DevC SrvTest | grep -v START > ssh-envdev.conf
scp -r -F ssh-envdev.conf DevC:/mnt/nas    copia-data
scp -r -F ssh-envdev.conf DevC:Devel       copia-dev
scp -r -F ssh-envdev.conf SrvTest:Devel    copia-test
```

Compruebe que los tres directorios de copia contienen realmente sus archivos antes de eliminar `SrvNas`.

## 6. Acceder a los servicios web

### Consultar el estado de los servidores

Abra la página de inicio en `http://192.168.47.15` o, desde el anfitrión, en `http://localhost:8000`. La página aparece en el idioma de su navegador (francés, inglés, alemán o español) y ofrece un selector de idioma. Indica qué servidores responden y ofrece un enlace a cada servicio web. Se actualiza cada minuto.

Si creó sus VM antes de que se añadiera `SrvWeb` al proyecto, ejecute estos comandos en el anfitrión para instalar la página de inicio.

```sh
vagrant up SrvWeb
vagrant rsync SrvRouter SrvNas
vagrant reload --provision SrvRouter     # Activa la redirección del puerto 8000.
vagrant provision SrvNas                 # Autoriza a SrvWeb a montar el recurso data.
```

### Acceder a los servicios desde el anfitrión

Para utilizar las direcciones de la tabla, inicie `SrvRouter` y la VM que aloja el servicio elegido. Para acceder directamente a un servicio, utilice la dirección IP de la VM y el número de puerto del servicio. Por ejemplo, Jenkins responde en `http://192.168.47.8:8080`.

| Servicio | Dirección en el anfitrión | Cuenta | Contraseña inicial |
|---|---|---|---|
| Jenkins | `http://localhost:8080` | Se crea durante la configuración | Consulte el comando de desbloqueo más abajo |
| GitLab | `http://localhost:8081` | `root` | Consulte el comando más abajo |
| SonarQube | `http://localhost:9000` | `admin` | `admin` |
| Grafana | `http://localhost:3000` | `admin` | `change-me` |
| Prometheus | `http://localhost:9090` | Ninguna | Ninguna |
| Redmine | `http://localhost:3001` | `admin` | `admin` |
| OpenMediaVault | `http://localhost:8088` | `admin` | `openmediavault` |

Para **desbloquear Jenkins**, obtenga la contraseña inicial desde el terminal del anfitrión.

```sh
vagrant ssh Jenkins -c "sudo cat /var/lib/jenkins/secrets/initialAdminPassword"
```

Para obtener la contraseña inicial de la cuenta `root` de **GitLab**, ejecute el comando siguiente en el anfitrión. El archivo que la contiene se elimina al cabo de 24 horas.

```sh
vagrant ssh Gitlab -c "sudo cat /etc/gitlab/initial_root_password"
```

**Cambie las contraseñas predeterminadas la primera vez que inicie sesión en cada servicio.**

### Conectarse a PostgreSQL desde otra VM

El servidor `Srvbdd` acepta conexiones desde la red privada. Utilice la cuenta `vagrant` para las bases de datos `dev`, `test` y `prod`, y la cuenta `sonar` para la base de datos `sonar`.

Si la VM `Srvbdd` ya existe, actualice su configuración ejecutando `vagrant rsync Srvbdd && vagrant provision Srvbdd` en el anfitrión.

En la VM que prefiera, instale el cliente de PostgreSQL y conéctese después a la base de datos `dev`.

```sh
sudo apt-get install -y postgresql-client
psql -h 192.168.47.7 -U vagrant dev
```

De forma predeterminada, la contraseña coincide con el nombre de la cuenta. En `Srvbdd`, utilice el comando siguiente para cambiar la contraseña de `vagrant`.

```sh
sudo -u postgres psql -c '\password vagrant'
```

## 7. Gestionar el inventario, los registros, la hora y la red

### Hacer el inventario de las VM

En el anfitrión, abra un terminal en la raíz del repositorio. En Windows, puede utilizar WSL o Git Bash para ejecutar los scripts de esta sección. Los scripts muestran sus mensajes en inglés.

Para hacer el inventario de las VM y configurar el envío de sus registros a `SrvLog`, ejecute el script sin argumentos.

```sh
./script_install/inventory_vms.sh
```

Para guardar el inventario en formato CSV sin modificar la configuración de los registros, utilice las opciones `--inventory-only` y `--csv`.

```sh
./script_install/inventory_vms.sh --inventory-only --csv inventario.csv
```

La columna `LOGS` indica el resultado de la comprobación de cada VM.

| Valor mostrado | Significado |
|---|---|
| `ok` | `SrvLog` ha recibido el mensaje de prueba. |
| `configured` | El envío está configurado, pero el script no ha podido confirmar la recepción del mensaje. |
| `server` | Esta VM centraliza los registros de las demás máquinas. |
| `FAILED` | Error: el script no ha podido configurar el envío de los registros. |
| `-` | El script no ha comprobado esta VM. |

### Leer los registros

Desde el anfitrión, conéctese a `SrvLog` con `vagrant ssh SrvLog`. En la sesión SSH, muestre la lista de directorios y siga después en tiempo real los mensajes de `DevC`.

```sh
sudo ls /var/log/remote
sudo tail -f /var/log/remote/DevC/*.log
```

Pulse `Ctrl+C` para detener la visualización. `SrvLog` conserva los registros durante 14 días. Tras una interrupción de la conexión, puede recibir dos veces el mismo mensaje.

### Acceder a Internet a través de SrvRouter

Antes de activar el enrutamiento, inicie `SrvRouter`. Ejecute después en el anfitrión el comando que necesite.

| Acción | Comando |
|---|---|
| Activar el enrutamiento en todas las VM en marcha, excepto `SrvRouter` | `./script_install/route_via_router.sh` |
| Activar el enrutamiento solo en `DevC` | `./script_install/route_via_router.sh DevC` |
| Restablecer el acceso directo en todas las VM en marcha | `./script_install/route_via_router.sh --undo` |

Para comprobar el enrutamiento, ejecute `ip route get 1.1.1.1` en la VM correspondiente. Si el tráfico pasa por `SrvRouter`, el resultado contiene `via 192.168.47.254`.

### Comprobar la sincronización del reloj

En una VM cliente, compruebe qué fuente de hora utiliza chrony para sincronizar el reloj.

```sh
chronyc sources
```

Si el símbolo `^*` precede a la dirección `192.168.47.254`, la VM sincroniza su reloj con el de `SrvRouter`.

### Añadir una máquina a la red privada

1. En el anfitrión, ejecute `VBoxManage list dhcpservers`. Compruebe que el servidor DHCP de VirtualBox está desactivado en la red privada.
2. En VirtualBox, conecte la tarjeta de red de la nueva máquina a la red privada del anfitrión (modo «host-only»).
3. En la nueva máquina, active la asignación automática de una dirección IP por DHCP. La máquina debe recibir una dirección entre `192.168.47.100` y `192.168.47.200`.
4. En `SrvRouter`, ejecute `cat /var/lib/misc/dnsmasq.leases` para consultar la lista de concesiones DHCP.

## 8. Modificar el entorno

### Añadir un paquete

1. Abra el archivo `ansible/playbooks/roles/<rol>/tasks/main.yml` del rol correspondiente y añada el nombre del paquete a la lista de paquetes que se instalan.
2. En el anfitrión, sincronice el repositorio y aplique la configuración a la VM correspondiente. Para `DevC`, ejecute `vagrant rsync DevC && vagrant provision DevC`.
3. Si también utiliza los scripts de instalación manual, añada el paquete al script correspondiente de `script_install/`.

### Modificar los recursos de una VM

En el archivo `vagrantfile`, busque la sección de la VM correspondiente y modifique el parámetro deseado.

| Recurso | Parámetro |
|---|---|
| Memoria en megabytes | `:ram` |
| Número de procesadores virtuales | `:cpu` |
| Capacidad del disco del sistema | `:disksize` |
| Capacidad del disco de datos del NAS | `:datadisk` |

Puede aumentar la capacidad de un disco, pero no reducirla. Para aplicar los cambios, ejecute `vagrant reload --provision <VM>` en el anfitrión.

### Añadir una VM

1. En el archivo `vagrantfile`, duplique la sección de una VM existente. En la copia, adapte los valores de `:hostname`, `:ip`, `:base_mac` y `:ansible_role`.
2. Si crea un rol, defina sus tareas en `ansible/playbooks/roles/<rol>/tasks/main.yml`. Ansible aplica automáticamente el rol `common` antes que el rol de la VM.
3. Inicie la nueva VM con `vagrant up <VM>`.
4. En el anfitrión, ejecute `vagrant rsync SrvNas && vagrant provision SrvNas` para autorizar a la nueva VM a acceder al recurso común del NAS.

### Redirigir un puerto a un servicio web

En el archivo `vagrantfile`, añada una entrada con la forma `[puerto, "VM", puerto_del_servicio]` a la lista `WEB_FORWARDS`. El primer número es el puerto común al anfitrión y al router. El segundo es el puerto en el que escucha el servicio dentro de la VM.

En el anfitrión, ejecute `vagrant reload --provision SrvRouter` para aplicar la regla.

### Definir las contraseñas antes de la instalación

Antes del primer inicio de la VM, abra el archivo `vagrantfile`. En la sección `ansible.extra_vars`, añada la variable que corresponda al servicio.

| Servicio | Variable |
|---|---|
| Grafana | `grafana_admin_password` |
| Base de datos de Redmine | `redmine_db_password` |
| Base de datos de SonarQube | `sonarqube_db_password` |
| Cuentas de PostgreSQL | `postgresql_passwords` |

No guarde nunca una contraseña real en el historial de Git.

## 9. Solución de problemas

| Problema | Qué hacer |
|---|---|
| `vagrant validate` indica que la versión de Vagrant es demasiado antigua. | Instale Vagrant 2.4 o una versión posterior. |
| La VM no tiene en cuenta los cambios del repositorio. | En el anfitrión, ejecute `vagrant rsync <VM>` antes de `vagrant provision <VM>`. |
| El acceso a `~/Devel` o a `/mnt/nas` se queda bloqueado. | Inicie `SrvNas` y ejecute después `ls /mnt/nas` en la VM cliente. En el NAS, compruebe los recursos compartidos con `sudo exportfs -v`. |
| Una VM ya no puede acceder a Internet a través del router. | Inicie `SrvRouter` o restablezca el acceso directo con `route_via_router.sh --undo <VM>` en el anfitrión. |
| `SrvLog` ya no recibe los registros de una VM. | En esa VM, compruebe el servicio con `systemctl status rsyslog`. En el anfitrión, vuelva a ejecutar `inventory_vms.sh`. |
| Ansible no consigue configurar la VM. | En el anfitrión, ejecute `vagrant provision <VM> --debug`. Localice la primera tarea de Ansible que ha fallado. |
| Un servicio de Docker no se inicia. | En la VM que aloja el servicio, consulte los registros con `cd /opt/envdev-<service> && sudo docker compose logs`. |

## 10. Limitaciones conocidas

- Las conexiones SSH y las consultas DNS de las VM pasan por la interfaz NAT de Vagrant, incluso cuando el tráfico web pasa por `SrvRouter`.
- Ansible no gestiona el registro privado de Docker que instala `install_srvregistry.sh`.
- Prometheus solo se supervisa a sí mismo.
