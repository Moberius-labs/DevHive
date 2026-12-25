# Cloud local

Environnement de développement sur Proxmox VE. Il reprend les types de VM, les paquets et les exigences de DevHive, sans Vagrant, VirtualBox ni Docker. Voir [PLAN.md](PLAN.md).

> **État au 2026-12-25 : le code des étapes 1 à 10 est écrit, mais rien n'a été exécuté sur un serveur Proxmox.** Voir [ce qui a été vérifié](#ce-qui-a-été-vérifié).

## Documentation

| Language | Getting started | HOWTO | FAQ |
|---|---|---|---|
| Français | [GETTING_STARTED](docs/GETTING_STARTED_FR.md) | [HOWTO](docs/HOWTO_FR.md) | [FAQ](docs/FAQ_FR.md) |
| English | [GETTING_STARTED](docs/GETTING_STARTED_EN.md) | [HOWTO](docs/HOWTO_EN.md) | [FAQ](docs/FAQ_EN.md) |
| Deutsch | [GETTING_STARTED](docs/GETTING_STARTED_DE.md) | [HOWTO](docs/HOWTO_DE.md) | [FAQ](docs/FAQ_DE.md) |
| Español | [GETTING_STARTED](docs/GETTING_STARTED_ES.md) | [HOWTO](docs/HOWTO_ES.md) | [FAQ](docs/FAQ_ES.md) |

## Choisir le modèle

Ce dossier décrit le modèle **VM**. Un modèle **LXC** existe dans [../cloudlocal-lxc/](../cloudlocal-lxc/README.md). `./start.sh` demande lequel déployer ; la comparaison est dans le [plan](PLAN.md#4-bis-deux-modèles-au-choix).

## Prérequis

- Un serveur avec Proxmox VE installé.
- Un poste de contrôle Linux avec Terraform 1.9 ou plus, Ansible et une clé SSH.

## Déploiement

| Étape | Où | Commande |
|---|---|---|
| 1. Réseau et jeton d'API | hôte Proxmox | `proxmox/01-prepare-host.sh` |
| 2. Modèle Debian 13 | hôte Proxmox | `proxmox/02-create-template.sh` |
| 3 et suivantes | poste de contrôle | copier `terraform/terraform.tfvars.example` vers `terraform.tfvars`, l'adapter, puis `scripts/deploy.sh` |
| 6. Sauvegarde | hôte Proxmox | `proxmox/06-configure-backup.sh`, puis `proxmox/06-restore-test.sh <VMID>` |

`scripts/deploy.sh step5` n'applique que les rôles d'une étape (`step4`, `step5`, `step7` à `step10`).

Les mots de passe sont générés au premier lancement, chiffrés dans `ansible/group_vars/all/vault.yml`. La clé est dans `~/.cloudlocal-vault-pass` : **sauvegardez-la**, les secrets sont illisibles sans elle.

Les services web sont accessibles par l'adresse externe du routeur, sur les ports de `web_forwards` dans [main.yml](ansible/group_vars/all/main.yml).

## Héberger vos applications

Le serveur `apps` (`192.168.47.16`) est joignable depuis votre réseau à `http://<routeur>:8001`.

- **Pages statiques** : copiez-les dans `/srv/apps/static/<site>/` sur `apps` ; elles sont servies sous `/<site>/`.
- **Applications** : publiez une image dans le registre, ajoutez-la à la liste `applications` de [main.yml](ansible/group_vars/all/main.yml), puis lancez `scripts/deploy.sh step9`. Elle est servie sous `/<nom>/`. L'[exemple](examples/hello-web/Containerfile) montre les commandes.
- **Base de données** : base `apps`, compte `apps`, sur `database.cloudlocal.lan` ; le mot de passe est `vault_db_apps_password`. Passez-le à l'application par son champ `env`.

L'application doit fonctionner sous un préfixe d'adresse (`/<nom>/`) : nginx transmet ce préfixe dans l'en-tête `X-Forwarded-Prefix`. Le site est en HTTP, sans TLS.

## À faire à la main

- Installer Proxmox VE, et Proxmox Backup Server sur la seconde machine.
- Jenkins : assistant de premier démarrage, greffons, déclaration de la VM `test` comme agent `test`, lien avec GitLab, puis le [Jenkinsfile](examples/hello-cross/Jenkinsfile).
- Construire et publier les images `toolchain` et `hello` avant le [job k3s](examples/hello-cross/k8s/job.yaml).

## Limites connues

- **SonarQube Community n'analyse pas le C ni le C++.** Il faut une édition payante ou un greffon tiers ; `clang-tidy` et `cppcheck` restent utilisables.
- Les alertes sont visibles dans Prometheus, sans envoi de notification.
- GitLab annonce l'adresse `git.cloudlocal.lan` : depuis l'extérieur, certains liens ne fonctionneront pas.
- Les journaux circulent sans chiffrement sur le réseau interne, et le routeur ne filtre pas ce qui lui est adressé.
- Les services conteneurisés tournent avec les droits `root` ; le mode sans privilèges reste celui du développeur.
- La VM `storage` est protégée contre `terraform destroy` : ses données ne survivent pas à une suppression de la VM faite autrement.

## Ce qui a été vérifié

| Élément | Vérification |
|---|---|
| Terraform | `validate`, et `plan` donnant 14 VM |
| Ansible | syntaxe du playbook |
| Paquets Debian | installation simulée sur Debian 13, rôle par rôle |
| Unités Quadlet | générées sans erreur par Podman |
| Exemple C++ | compilé et testé en natif, ARM 64 et ARM 32 |
| Pare-feu | règles chargées dans un espace réseau isolé |
| Secrets et page d'état | exécutés localement |
| Scripts Proxmox | syntaxe et ShellCheck seulement |

Aucun rôle n'a été appliqué à une machine. Les points les plus incertains sont OpenMediaVault avec cloud-init, les scripts Proxmox et la première installation de GitLab et SonarQube.

## Organisation

| Dossier | Contenu |
|---|---|
| `proxmox/` | scripts exécutés sur l'hôte |
| `terraform/` | création des VM |
| `ansible/` | configuration des VM |
| `containers/` | image de compilation croisée |
| `examples/hello-cross/` | projet C++ d'exemple |
| `scripts/` | secrets et déploiement |

N'enregistrez jamais dans git un fichier d'état ou de variables Terraform.
