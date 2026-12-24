# Inventaire du dépôt et spécifications

**Français** · [English](REPOSITORY_INVENTORY_EN.md) · [Deutsch](REPOSITORY_INVENTORY_DE.md) · [Español](REPOSITORY_INVENTORY_ES.md)

## Objet

Ce dépôt contient la configuration d’un environnement de développement sous Vagrant et VirtualBox.

## Architecture principale

Vagrant lance un script d’amorçage qui installe Ansible dans chaque machine virtuelle (VM). Il utilise ensuite `ansible_local` pour exécuter le [playbook principal](https://github.com/Moberius-labs/DevHive/blob/main/ansible/playbooks/site.yml). Celui-ci applique le rôle `common`, puis le rôle propre à la VM.

Le dossier [script_install/](https://github.com/Moberius-labs/DevHive/tree/main/script_install) regroupe les scripts d’installation manuelle, les utilitaires de gestion des VM et d’anciens scripts.

## Arborescence

| Chemin | Rôle |
|---|---|
| [../vagrantfile](https://github.com/Moberius-labs/DevHive/blob/main/vagrantfile) | Définit les VM, leurs ressources et leur configuration initiale. |
| [../ansible/](https://github.com/Moberius-labs/DevHive/tree/main/ansible) | Configuration Ansible, playbook principal et rôles. |
| [../script_install/](https://github.com/Moberius-labs/DevHive/tree/main/script_install) | Scripts shell et utilitaires. |
| [../README_FR.md](https://github.com/Moberius-labs/DevHive/blob/main/README_FR.md) | Présentation française du dépôt. |
| [DETAILS_FR.md](DETAILS_FR.md) | Documentation française détaillée. |
| [HOWTO.md](HOWTO.md) | Procédures pas à pas. |

La documentation existe aussi en anglais (`_EN`), en allemand (`_DE`) et en espagnol (`_ES`). La description détaillée se trouve dans `docs/` : `DETAILS_FR.md`, `DETAILS_EN.md`, `DETAILS_DE.md` et `DETAILS_ES.md`.

## Inventaire Ansible

| Chemin | Rôle |
|---|---|
| [../ansible/ansible.cfg](https://github.com/Moberius-labs/DevHive/blob/main/ansible/ansible.cfg) | Paramètres locaux d’Ansible et chemin des rôles. |
| [../ansible/inventory/hosts.ini](https://github.com/Moberius-labs/DevHive/blob/main/ansible/inventory/hosts.ini) | Inventaire local pour une exécution autonome. |
| [../ansible/playbooks/site.yml](https://github.com/Moberius-labs/DevHive/blob/main/ansible/playbooks/site.yml) | Playbook principal qui applique `common`, puis le rôle propre à la VM. |
| [../ansible/playbooks/roles/common/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/common) | Paquets de base, `/etc/hosts` et compte commun. |
| [../ansible/playbooks/roles/devc/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/devc) | Outils C/C++, tests et environnement Python. |
| [../ansible/playbooks/roles/test/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/test) | Outils de test et d’analyse C/C++. |
| [../ansible/playbooks/roles/postgresql/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/postgresql) | Rôles et bases PostgreSQL. |
| [../ansible/playbooks/roles/jenkins/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/jenkins) | Dépôt, installation et service Jenkins. |
| [../ansible/playbooks/roles/gitlab/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/gitlab) | Dépôt et installation de GitLab CE. |
| [../ansible/playbooks/roles/docker/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/docker) | Docker Engine et Compose depuis le dépôt officiel de Docker. |
| [../ansible/playbooks/roles/sonarqube/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/sonarqube) | Docker, PostgreSQL et SonarQube Community. |
| [../ansible/playbooks/roles/monitoring/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/monitoring) | Prometheus et Grafana via Docker Compose. |
| [../ansible/playbooks/roles/project/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/project) | Redmine et PostgreSQL pour le suivi des projets et des anomalies. |
| [../ansible/playbooks/roles/nas/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/nas) | Gestion du disque de données, des dossiers partagés et des exportations NFS avec OpenMediaVault 8. |
| [../ansible/playbooks/roles/logs/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/logs) | Serveur de journaux centralisé (rsyslog). |
| [../ansible/playbooks/roles/router/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/router) | NTP, DHCP, DNS et routage NAT. |
| [../ansible/playbooks/roles/web/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/web) | nginx et page d’accueil des serveurs en quatre langues. |

## Spécifications des VM

| VM | Adresse IP | Image Vagrant | RAM | vCPU | Rôle |
|---|---|---|---|---|---|
| DevC | 192.168.47.5 | debian/bookworm64 | 4 Go | 6 | poste de développement |
| SrvTest | 192.168.47.6 | debian/bookworm64 | 1 Go | 2 | environnement de test |
| Srvbdd | 192.168.47.7 | debian/bookworm64 | 512 Mo | 2 | PostgreSQL |
| Jenkins | 192.168.47.8 | debian/bookworm64 | 1 Go | 4 | intégration continue |
| Gitlab | 192.168.47.9 | debian/bookworm64 | 2,5 Go | 4 | GitLab |
| SrvSonar | 192.168.47.10 | debian/bookworm64 | 3 Go | 2 | SonarQube |
| SrvMonitoring | 192.168.47.11 | debian/bookworm64 | 1 Go | 2 | Prometheus et Grafana |
| SrvProject | 192.168.47.12 | debian/bookworm64 | 1 Go | 2 | suivi des projets et des anomalies |
| SrvNas | 192.168.47.13 | bento/debian-13 | 1 Go | 2 | NAS OpenMediaVault 8 |
| SrvLog | 192.168.47.14 | debian/bookworm64 | 512 Mo | 1 | journaux centralisés |
| SrvWeb | 192.168.47.15 | debian/bookworm64 | 512 Mo | 1 | serveur web (nginx) |
| SrvRouter | 192.168.47.254 | debian/bookworm64 | 512 Mo | 1 | NTP, DHCP, DNS, routage |

`DevC` inclut Valgrind, GCC et Clang. Le script `envdev-sanitize-build` configure CMake pour activer AddressSanitizer (ASan) et UndefinedBehaviorSanitizer (UBSan).

Le nombre total de processeurs virtuels alloués peut dépasser le nombre de cœurs disponibles sur l’hôte. Ajustez les ressources dans [../vagrantfile](https://github.com/Moberius-labs/DevHive/blob/main/vagrantfile).

## Scripts d’installation

Vagrant n’appelle pas les scripts d’installation manuelle. Le [guide détaillé](DETAILS_FR.md#scripts-dinstallation) décrit leur utilisation.

Les anciens scripts d’installation des JDK 7 et 8, de Maven, de Tomcat, de GlassFish, de Firefox, de nginx et de Xfce, ainsi que `closure.sh`, ont été essayés dans un système Debian 12 isolé, mais pas sur une VM.

## Points à surveiller

- Certains anciens scripts installent des versions qui ne sont plus maintenues (Firefox 68, Tomcat 8.5, GlassFish 3.1, JDK 7).
- Le dépôt ne comporte pas de chaîne d’intégration continue complète.
- Fournissez les mots de passe et autres secrets en dehors du dépôt ou remplacez les valeurs par défaut.

## Vérifications sur l’hôte

```sh
vagrant validate
bash -n script_install/*.sh
```

La vérification de la syntaxe des scripts shell ne garantit ni la disponibilité des paquets ni le bon déroulement de l’installation dans les VM.
