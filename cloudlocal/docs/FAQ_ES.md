# FAQ de la nube local

[Français](FAQ_FR.md) · [English](FAQ_EN.md) · [Deutsch](FAQ_DE.md) · **Español**

[Primeros pasos](GETTING_STARTED_ES.md) · [HOWTO](HOWTO_ES.md)

> La nube local todavía no ha funcionado en un servidor: las respuestas de diagnóstico son pistas tomadas del código.

## Elegir

**¿VM o LXC?** Empiece con las VM. Los contenedores consumen menos, pero comparten el núcleo del servidor, no montan el NAS y están menos probados con Podman y GitLab.

**¿Puedo cambiar de modelo?** Sí, pero hay que guardar los datos, destruir las máquinas y volver a desplegar.

**¿Necesito dos servidores?** No para funcionar. La segunda máquina guarda las copias de seguridad.

**¿Es seguro el RAID 0?** No para los datos: si falla un disco, se pierde todo. Guarde una copia en otro sitio.

**¿Analiza SonarQube C++?** La edición Community no. Use `clang-tidy` y `cppcheck`.

**¿Hay Docker?** No, Podman lo sustituye. Las órdenes son casi iguales.

## Contraseñas

**¿Dónde están?** En `vault.yml`, cifradas. Vea el [HOWTO](HOWTO_ES.md#servicios-web-y-cuentas).

**He perdido `~/.cloudlocal-vault-pass`.** Los secretos ya no se pueden leer. Hay que generarlos de nuevo y cambiarlos servicio por servicio.

**`vault_db_apps_password` no está definida.** Su `vault.yml` es anterior al servidor `apps`. Añada la variable con `ansible-vault edit`.

## Diagnóstico

| Síntoma | Pista |
|---|---|
| Terraform responde `401` | token mal copiado en `terraform.tfvars` |
| Terraform no encuentra la plantilla 9000 | vuelva a ejecutar `02-create-template.sh` |
| Ansible no llega a ninguna máquina interna | compruebe la dirección del router y `ssh dev@<router>` |
| `apt` falla en una máquina interna | el router no está configurado: ejecute `step4` |
| SonarQube se reinicia sin parar | modelo `lxc`: ejecute `02-download-ct-template.sh`, que ajusta `vm.max_map_count` en el servidor |
| Un servicio en contenedor tarda | el primer arranque descarga la imagen; vea `journalctl -u <servicio>` |
| Una aplicación responde `502` | el servicio `app-<nombre>` está parado o su `port` es erróneo |
| Una aplicación pierde enlaces o estilos | debe funcionar bajo `/<nombre>/` |
| Los enlaces de GitLab no se abren | GitLab anuncia `git.cloudlocal.lan`, desconocido fuera de la nube |
| `terraform destroy` no termina | la máquina `storage` está protegida a propósito: guarde una copia antes de quitar `prevent_destroy` |

## Límites que conviene conocer

- Los servicios web usan HTTP sin TLS, salvo el registro de imágenes.
- Los registros no van cifrados en la red interna.
- Sin alta disponibilidad: si el servidor se para, todo se para.
