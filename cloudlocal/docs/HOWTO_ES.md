# HOWTO de la nube local

[Français](HOWTO_FR.md) · [English](HOWTO_EN.md) · [Deutsch](HOWTO_DE.md) · **Español**

[Primeros pasos](GETTING_STARTED_ES.md) · [FAQ](FAQ_ES.md)

> Procedimientos tomados del código, aún no probados en un servidor. Las órdenes `start.sh` reciben `vm` o `lxc` según su modelo.

## Conectarse

| Máquina | Dirección interna | | Máquina | Dirección interna |
|---|---|---|---|---|
| dev | `.5` | | project | `.12` |
| test | `.6` | | storage | `.13` |
| database | `.7` | | logs | `.14` |
| ci | `.8` | | portal | `.15` |
| git | `.9` | | apps | `.16` |
| quality | `.10` | | lab | `.20` |
| monitoring | `.11` | | router | `.254` |

La red es `192.168.47.0/24`. Se pasa por el router:

```sh
ssh -J dev@<router> dev@192.168.47.5
```

Para VS Code (Remote - SSH), añada a `~/.ssh/config`:

```
Host cloud-dev
    HostName 192.168.47.5
    User dev
    ProxyJump dev@<router>
```

## Servicios web y cuentas

| Dirección | Servicio | Cuenta | Contraseña |
|---|---|---|---|
| `:8000` | página de estado | ninguna | |
| `:8001` | sus aplicaciones | según la aplicación | |
| `:8080` | Jenkins | por crear | `/var/lib/jenkins/secrets/initialAdminPassword` en `ci` |
| `:8081` | GitLab | `root` | `vault_gitlab_root_password` |
| `:9000` | SonarQube | `admin` | `vault_sonar_admin_password` |
| `:3000` | Grafana | `admin` | `vault_grafana_admin_password` |
| `:9090` | Prometheus | ninguna | |
| `:3001` | Redmine | `admin` | `vault_redmine_admin_password` |
| `:8088` | OpenMediaVault | `admin` | `vault_omv_admin_password` |

Cada dirección usa la del router: `http://<router>:8080`. Para leer las contraseñas, en el equipo de control:

```sh
ansible-vault view --vault-password-file ~/.cloudlocal-vault-pass cloudlocal/ansible/group_vars/all/vault.yml
```

## Compilar para varias arquitecturas

En `dev`:

```sh
cmake -S . -B build/arm64 -G Ninja --toolchain /usr/local/share/cloudlocal/aarch64.cmake
cmake --build build/arm64
qemu-aarch64 build/arm64/mi_programa
```

Para ARM de 32 bits, use `armhf.cmake` y `qemu-arm`. Los binarios cruzados se enlazan estáticamente. Las pruebas Catch2 solo se compilan en nativo.

## Publicar una aplicación

1. En `dev`, construya y publique la imagen (sirve el [ejemplo](../examples/hello-web/Containerfile)):
   ```sh
   podman login ci.cloudlocal.lan:5000       # cuenta dev, vault_registry_password
   podman build -t ci.cloudlocal.lan:5000/hello-web:1 .
   podman push ci.cloudlocal.lan:5000/hello-web:1
   ```
2. En el equipo de control, declárela en `cloudlocal/ansible/group_vars/all/main.yml`:
   ```yaml
   applications:
     - name: hello
       image: ci.cloudlocal.lan:5000/hello-web:1
       port: 8000
       env:
         GREETING: hola
         DB_PASSWORD: "{{ vault_db_apps_password }}"
   ```
3. Ejecute `./cloudlocal/start.sh vm step9` y abra `http://<router>:8001/hello/`.

No escriba nunca una contraseña en claro en `main.yml`: git sigue este archivo. Use una variable `vault_...`.

Páginas estáticas: cópielas en `/srv/apps/static/<sitio>/` en `apps`.

## Modificar las máquinas

| Necesidad | Archivo en `cloudlocal/ansible/group_vars/all/` | Después |
|---|---|---|
| Añadir un paquete | `packages.yml` | `start.sh vm step5` (o el paso correspondiente) |
| Cambiar memoria, procesadores, disco | `vm_types.yml` | `start.sh vm` |
| Cambiar la versión de un contenedor | `main.yml`, sección `images` | el paso del servicio |
| Redirigir un puerto | `main.yml`, `web_forwards` | `start.sh vm step4` |

Un disco se puede ampliar, no reducir.

## Copias de seguridad y restauración

Proxmox Backup Server debe funcionar en la segunda máquina. En el servidor Proxmox:

```sh
PBS_SERVER=<dirección> PBS_PASSWORD=<contraseña> PBS_FINGERPRINT=<huella> \
  ./cloudlocal/proxmox/06-configure-backup.sh
./cloudlocal/proxmox/06-restore-test.sh 1005          # una VM
./cloudlocal-lxc/proxmox/06-restore-test-ct.sh 1005   # un contenedor
```

El identificador de una máquina es `1000` más el último byte de su dirección. Guarde también, fuera de la nube, `~/.cloudlocal-vault-pass`, `vault.yml`, `terraform.tfvars` y `terraform.tfstate`.

## Supervisar y leer los registros

- Alertas: `http://<router>:9090/alerts` (sin notificaciones).
- Registros centralizados: en `logs`, `/var/log/remote/<máquina>/`.
- Un servicio en contenedor: `systemctl status sonarqube`, `journalctl -u sonarqube`.

## Conectarse de una máquina a otra

El paso 9 (`./cloudlocal/start.sh <vm|lxc> step9`) crea dos accesos SSH sin contraseña:

| Desde | Usuario | Hacia |
|---|---|---|
| `dev` | su cuenta | `test`, `apps` |
| `ci` | `jenkins` | `test`, `apps` |

En `dev` basta con `ssh test`. Cada clave privada permanece en su máquina y solo se acepta desde su dirección. Para cambiar los accesos, modifique `ssh_trust` en `cloudlocal/ansible/group_vars/all/main.yml` y vuelva a ejecutar el paso 9. Quitar una entrada no borra una clave ya instalada: elimínela de `~/.ssh/authorized_keys` en el destino.
