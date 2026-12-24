![DevHive : un environnement de développement logiciel complet sous Vagrant](docs/banner.svg)

# DevHive

**Français** · [English](README.md) · [Deutsch](README_DE.md) · [Español](README_ES.md)

**DevHive** met en place un environnement local de développement et d’intégration avec Vagrant, VirtualBox et Debian. Toutes les machines virtuelles (VM) fonctionnent sous Debian 12, sauf le serveur de stockage en réseau (NAS), qui fonctionne sous Debian 13.

## Documentation

| Document | Contenu |
|---|---|
| [HOWTO](docs/HOWTO.md) | démarrage, développement, utilisation du NAS et des services web, dépannage |
| [Architecture](docs/ARCHITECTURE.md) | synoptique, flux entre les VM et redirection des services web |
| [Description détaillée](docs/DETAILS_FR.md) | machines, stockage, réseau et scripts |
| [Paquets de DevC et SrvTest](docs/PACKAGES.md) | paquets installés, classés par type et par priorité |
| [Inventaire du dépôt](docs/REPOSITORY_INVENTORY.md) | arborescence, rôles Ansible et caractéristiques des VM |

Pour [connecter VS Code à une VM](docs/HOWTO.md#utiliser-vs-code-depuis-lhôte), lancez `./script_install/vscode_setup.sh --open` sur l’hôte.

Pour **accéder à la page d’accueil des serveurs**, lancez `vagrant up SrvRouter SrvWeb`, puis ouvrez `http://localhost:8000` ou `http://192.168.47.15`.

## Architecture

[![Synoptique de l’environnement de développement et d’intégration](docs/architecture.svg)](docs/architecture.svg)

Cliquez sur l’image pour l’agrandir. Les flux et les ports sont détaillés dans [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

Vagrant et Ansible configurent chaque VM en quatre étapes.

1. Vagrant crée la machine virtuelle.
2. Un script d’amorçage installe Ansible et `python3-apt`.
3. Vagrant utilise `ansible_local` pour exécuter le [playbook principal](ansible/playbooks/site.yml) dans la VM avec les droits de l’utilisateur `root`.
4. Ansible applique le rôle `common`, puis le rôle propre à la VM.

Les scripts du dossier [script_install/](script_install/) permettent une installation manuelle. Vous trouverez leur description dans [docs/DETAILS_FR.md](docs/DETAILS_FR.md#scripts-dinstallation).

## Machines

| VM | Adresse | Rôle Ansible | RAM | vCPU | Usage |
|---|---|---|---|---|---|
| DevC | 192.168.47.5 | `devc` | 4 Go | 6 | développement en C, C++ et Python avec Docker |
| SrvTest | 192.168.47.6 | `test` | 1 Go | 2 | tests et analyses avec Docker |
| Srvbdd | 192.168.47.7 | `postgresql` | 512 Mo | 2 | base de données PostgreSQL |
| Jenkins | 192.168.47.8 | `jenkins` | 1 Go | 4 | intégration continue (Java 21) |
| Gitlab | 192.168.47.9 | `gitlab` | 2,5 Go | 4 | gestion du code source |
| SrvSonar | 192.168.47.10 | `sonarqube` | 3 Go | 2 | analyse de code avec SonarQube (port 9000) |
| SrvMonitoring | 192.168.47.11 | `monitoring` | 1 Go | 2 | supervision avec Prometheus (port 9090) et Grafana (port 3000) |
| SrvProject | 192.168.47.12 | `project` | 1 Go | 2 | suivi des projets et des anomalies avec Redmine (port 3000) |
| SrvNas | 192.168.47.13 | `nas` | 1 Go | 2 | NAS OpenMediaVault 8 (Debian 13) avec les partages NFS `dev`, `test` et `data` |
| SrvLog | 192.168.47.14 | `logs` | 512 Mo | 1 | centralisation des journaux (rsyslog, port TCP 514) |
| SrvWeb | 192.168.47.15 | `web` | 512 Mo | 1 | hébergement de la page d’accueil des serveurs |
| SrvRouter | 192.168.47.254 | `router` | 512 Mo | 1 | NTP, DHCP, DNS et routage du réseau privé |

## Prérequis

Installez Vagrant (version 2.4 ou ultérieure) et VirtualBox (version 7 ou ultérieure) sur l’ordinateur hôte. Vérifiez que vous disposez d’un accès à Internet pour télécharger les paquets et les images des VM.

Avant de démarrer plusieurs VM à la fois, vérifiez que l’hôte dispose de suffisamment de mémoire vive, de cœurs de processeur et d’espace disque pour le [profil choisi](#ressources).

## Ressources

Choisissez un profil en fonction des VM dont vous avez besoin.

| Profil | Machines à démarrer | Mémoire vive | Processeurs virtuels |
|---|---|---|---|
| Développement | SrvRouter, SrvLog, SrvNas, SrvWeb, DevC | environ 6,5 Go | 11 |
| Intégration continue | Les cinq VM du profil « Développement », ainsi que Jenkins, Gitlab et SrvSonar | environ 13 Go | 21 |
| Complet | Les 12 VM | environ 16,5 Go | 29 |

Ces chiffres correspondent aux ressources allouées dans le fichier [`vagrantfile`](vagrantfile). Les besoins réels de chaque profil restent à vérifier.

Si une VM ne dispose d’aucun espace d’échange, Ansible crée un fichier d’échange de 1 Go lors de l’installation. Ansible configure également GitLab pour limiter sa consommation de mémoire.

Si une VM manque de mémoire, augmentez la valeur du paramètre `:ram` dans le fichier `vagrantfile`. Exécutez ensuite `vagrant reload <VM>` sur l’hôte en remplaçant `<VM>` par le nom de la machine.

Les disques virtuels occupent de plus en plus d’espace sur l’hôte à mesure qu’ils se remplissent. Le disque de `DevC` et le disque de données du NAS ont chacun une capacité maximale de 100 Go. Pour les autres VM sous Debian 12, la capacité maximale est de 20 Go par disque.

Sous Windows, vous pouvez [choisir un autre lecteur que `C:` pour stocker les disques virtuels](docs/HOWTO.md#choisir-le-disque-sous-windows-et-limiter-la-mémoire-de-wsl).

## Démarrage

Sur l’hôte, placez-vous à la racine du dépôt. Installez l’extension `vagrant-hostsupdater`, vérifiez la configuration, puis démarrez les VM du profil « Développement » dans l’ordre indiqué.

```sh
vagrant plugin install vagrant-hostsupdater
vagrant validate
vagrant up SrvRouter
vagrant up SrvLog
vagrant up SrvNas
vagrant up SrvWeb
vagrant up DevC
vagrant ssh DevC
```

La commande `vagrant ssh DevC` ouvre une session sur `DevC`. Tapez `exit` pour revenir au terminal de l’hôte.

Sans argument, `vagrant up` démarre les 12 VM. Pour mettre à jour uniquement la configuration de `DevC`, exécutez les deux commandes suivantes sur l’hôte. La première synchronise les fichiers du dépôt et la seconde lance Ansible dans la VM.

```sh
vagrant rsync DevC && vagrant provision DevC
```

Le dossier [ansible/](ansible/) contient la configuration d’Ansible. Les rôles se trouvent dans [ansible/playbooks/roles/](ansible/playbooks/roles/).

## Stockage sur le NAS

Les VM montent les partages du NAS au premier accès.

| VM | Dossier local | Partage |
|---|---|---|
| DevC | `/home/vagrant/Devel` | `dev` |
| SrvTest | `/home/vagrant/Devel` | `test` |
| Toutes les VM sauf SrvNas | `/mnt/nas` | `data` |

Démarrez le NAS avec `vagrant up SrvNas` avant d’utiliser ces dossiers. Pour accéder à l’interface web, ouvrez `http://192.168.47.13` et connectez-vous au compte `admin` avec le mot de passe initial `openmediavault`. **Changez ce mot de passe dès la première connexion.**

**Sauvegardez vos données avant d’exécuter `vagrant destroy SrvNas`.** Cette commande efface aussi le disque de données du NAS.

## Journaux, heure et réseau

- **Journaux** — `SrvLog` centralise les journaux des autres VM dans `/var/log/remote/<machine>/<programme>.log` et les conserve pendant 14 jours. Si `SrvLog` est indisponible, chaque VM conserve jusqu’à 200 Mo de journaux en attente d’envoi.
- **Heure** — Grâce à chrony, `SrvRouter` fournit l’heure aux autres VM. Les serveurs de temps de Debian prennent le relais en cas de besoin.
- **DHCP et DNS** — `SrvRouter` attribue à chaque nouvelle machine du réseau privé une adresse comprise entre `192.168.47.100` et `192.168.47.200`. Il assure aussi la résolution des noms des VM.
- **Routage** — Les machines ajoutées au réseau privé accèdent à Internet via `SrvRouter` (NAT). Les VM gérées par Vagrant conservent leur adresse fixe et ne passent par le routeur qu’après l’exécution de `route_via_router.sh`.

Sur l’hôte, exécutez `VBoxManage list dhcpservers` pour vérifier que le serveur DHCP de VirtualBox est désactivé sur le réseau privé. Seul `SrvRouter` doit y attribuer des adresses IP par DHCP.

## Inventaire et routage

Sur l’hôte, ouvrez un terminal à la racine du dépôt. Sous Windows, utilisez WSL ou Git Bash. Choisissez la commande qui correspond à l’opération souhaitée.

```sh
# Dresser l’inventaire des VM et configurer l’envoi des journaux à SrvLog
./script_install/inventory_vms.sh

# Enregistrer l’inventaire sans modifier la configuration des journaux
./script_install/inventory_vms.sh --inventory-only --csv inventaire.csv

# Faire passer le trafic Internet des VM par SrvRouter
./script_install/route_via_router.sh

# Rétablir l’accès direct à Internet pour DevC
./script_install/route_via_router.sh --undo DevC
```

Après avoir activé le routage, laissez `SrvRouter` en marche pour que les VM concernées conservent leur accès à Internet. Les requêtes DNS et les connexions SSH continuent de passer par l’interface NAT de Vagrant.

## Accès aux services web

Les adresses ci-dessous ne fonctionnent que sur l’hôte. Pour accéder à un service, démarrez `SrvRouter` et la VM qui héberge ce service. Si vous modifiez les règles de redirection dans la liste `WEB_FORWARDS` du fichier `vagrantfile`, exécutez `vagrant reload --provision SrvRouter`.

| Adresse sur l’hôte | Service |
|---|---|
| `http://localhost:8080` | Jenkins |
| `http://localhost:8081` | GitLab |
| `http://localhost:9000` | SonarQube |
| `http://localhost:3000` | Grafana |
| `http://localhost:9090` | Prometheus |
| `http://localhost:3001` | Redmine |
| `http://localhost:8088` | OpenMediaVault |
| `http://localhost:8000` | page d’accueil des serveurs |

## Développement et tests

Les tests C++ utilisent Catch2 v2 (paquet Debian `catch2`). Pour compiler un projet CMake et lancer ses tests, exécutez les commandes suivantes à la racine du projet.

```sh
cmake -S . -B build
cmake --build build
cd build && ctest --output-on-failure
```

`DevC` fournit Valgrind ainsi que les outils AddressSanitizer et UndefinedBehaviorSanitizer de GCC et de Clang. Le script suivant active ces deux derniers outils lors de la compilation.

```sh
envdev-sanitize-build /chemin/source /chemin/build
```

## Sécurité et limites

Le dépôt ne contient aucun secret de production. Avant toute utilisation en dehors d’un réseau local de confiance, remplacez les mots de passe par défaut et vérifiez quels services sont exposés sur le réseau.

Le registre Docker privé (`install_srvregistry.sh`) n’est pas intégré à la configuration Ansible.
