# Primeros pasos con la nube local

[Français](GETTING_STARTED_FR.md) · [English](GETTING_STARTED_EN.md) · [Deutsch](GETTING_STARTED_DE.md) · **Español**

[HOWTO](HOWTO_ES.md) · [FAQ](FAQ_ES.md)

> Estos pasos proceden del código y **todavía no se han ejecutado en un servidor Proxmox**. Los resultados pueden diferir.

## Qué necesita

- Un servidor Intel con **Proxmox VE** instalado y acceso a Internet.
- Un equipo de control Linux con `git`, `python3`, Ansible, Terraform 1.9 o posterior y una clave SSH (`ssh-keygen -t ed25519`).
- Una dirección IP libre en su red para el router de la nube.
- Memoria: unos 26,5 GB para todas las máquinas, sin contar Proxmox.

## 1. Elegir el modelo

| Modelo | Contenido | Elíjalo si |
|---|---|---|
| `vm` | 14 máquinas virtuales | está empezando: es el más predecible |
| `lxc` | 11 contenedores y 3 VM | falta memoria |

Solo puede haber un modelo desplegado a la vez.

## 2. Preparar el servidor Proxmox

Sin suscripción de Proxmox, active primero el repositorio «No-Subscription» y desactive el «Enterprise» (interfaz web: servidor → Updates → Repositories); si no, `apt-get` falla.

En el servidor, como `root`:

```sh
# si falta git: apt-get update && apt-get install -y git
git clone https://github.com/Moberius-labs/DevHive.git && cd DevHive
./cloudlocal/proxmox/01-prepare-host.sh
./cloudlocal/proxmox/02-create-template.sh
```

**Resultado esperado:** un token de API que se muestra **una sola vez** (anótelo) y después `Template 9000 is ready.`

Para el modelo `lxc`, ejecute además:

```sh
./cloudlocal-lxc/proxmox/02-download-ct-template.sh
```

Anote la línea `ct_template_file_id` que muestra.

## 3. Preparar el equipo de control

```sh
git clone https://github.com/Moberius-labs/DevHive.git && cd DevHive
cd cloudlocal/terraform          # o cloudlocal-lxc/terraform
cp terraform.tfvars.example terraform.tfvars
```

Rellene `terraform.tfvars`:

| Variable | Valor |
|---|---|
| `endpoint` | `https://<dirección de Proxmox>:8006/` |
| `api_token` | el token del paso 2 |
| `node_name` | el nombre del servidor Proxmox |
| `router_external_address` | la dirección libre, con su prefijo (`192.168.1.50/24`) |
| `external_gateway` | la puerta de enlace de su red |
| `ssh_public_key` | el contenido de `~/.ssh/id_ed25519.pub` |
| `ct_template_file_id` | solo el modelo `lxc` |

## 4. Desplegar

Desde la raíz del repositorio:

```sh
./cloudlocal/start.sh vm         # o: lxc
```

Terraform muestra lo que va a crear: responda `yes`. Acepte la clave SSH del router en la primera conexión. La instalación completa es larga.

**Haga una copia de `~/.cloudlocal-vault-pass`**: sin este archivo, las contraseñas generadas no se pueden leer.

Si se detiene por un error, corrija la causa y vuelva a ejecutar la misma orden.

## 5. Comprobar

```sh
ssh -J dev@<router> dev@192.168.47.5      # equipo de desarrollo
```

Abra `http://<router>:8000/es.html`: la página de estado debe mostrar los servidores en línea.

## 6. Primer programa

En el equipo de desarrollo:

```sh
git clone https://github.com/Moberius-labs/DevHive.git
cd DevHive/cloudlocal/examples/hello-cross
./build.sh native && ./build.sh aarch64 && ./build.sh armhf
```

**Resultado esperado:** las tres compilaciones y sus pruebas terminan correctamente.

Siguiente: [HOWTO](HOWTO_ES.md).
