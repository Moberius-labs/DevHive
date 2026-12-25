# Cloud local

Environnement de développement sur Proxmox VE, en préparation : **rien n'est encore déployable**. Il reprend les types de VM, les paquets et les exigences de DevHive, sans Vagrant ni VirtualBox. Voir [PLAN.md](PLAN.md).

| Dossier | Contenu prévu |
|---|---|
| `terraform/` | création des VM sur Proxmox |
| `ansible/` | configuration des VM (Debian 13, Podman) |
| `containers/` | services Quadlet et images de compilation croisée |

Les rôles sont copiés depuis `../ansible/` puis adaptés un par un ; les deux environnements ne partagent aucun fichier. Un paquet ajouté d'un côté doit être reporté à la main de l'autre.

N'enregistrez jamais dans git un fichier d'état ou de variables Terraform.
