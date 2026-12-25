# Cloud local : modèle LXC

Variante de [cloudlocal/](../cloudlocal/README.md) qui utilise des conteneurs LXC partout où c'est possible. Le choix entre les deux modèles et leurs limites sont détaillés dans le [plan](../cloudlocal/PLAN.md#4-bis-deux-modèles-au-choix).

> **Écrit mais jamais exécuté sur un serveur Proxmox.**

Guides en quatre langues : [démarrage](../cloudlocal/docs/GETTING_STARTED_FR.md), [HOWTO](../cloudlocal/docs/HOWTO_FR.md), [FAQ](../cloudlocal/docs/FAQ_FR.md).

## Déploiement

| Étape | Où | Commande |
|---|---|---|
| 1. Réseau et jeton d'API | hôte Proxmox | `cloudlocal/proxmox/01-prepare-host.sh` |
| 2. Modèle de VM | hôte Proxmox | `cloudlocal/proxmox/02-create-template.sh` |
| 2. Modèle de conteneur et limites du noyau | hôte Proxmox | `cloudlocal-lxc/proxmox/02-download-ct-template.sh` |
| 3 et suivantes | poste de contrôle | adapter `terraform/terraform.tfvars`, puis `cloudlocal/start.sh lxc` |
| 6. Sauvegarde | hôte Proxmox | `cloudlocal/proxmox/06-configure-backup.sh`, puis les tests de restauration des VM et de `06-restore-test-ct.sh` |

## Ce qui est partagé avec le modèle VM

La liste des types (`vm_types.yml`), les paquets, les réglages, les secrets et les rôles Ansible. Ce dossier contient ce qui diffère : la création des invités, [placement.yml](placement.yml), deux rôles de préparation et les scripts propres aux conteneurs.

Une modification d'un rôle vaut pour les deux modèles.
