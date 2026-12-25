![DevHive : un environnement de développement logiciel complet sous Vagrant](banner.svg)

# DevHive

**Français** · [English](DETAILS_EN.md) · [Deutsch](DETAILS_DE.md) · [Español](DETAILS_ES.md)

[README principal](https://github.com/Moberius-labs/DevHive/blob/main/README_FR.md) · **[HOWTO](HOWTO.md)** · [Inventaire du dépôt](REPOSITORY_INVENTORY.md)

**DevHive** est un environnement local de développement et d’intégration fondé sur Vagrant, VirtualBox et Debian. Toutes les machines virtuelles (VM) fonctionnent sous Debian 12, sauf le serveur de stockage en réseau (NAS), qui fonctionne sous Debian 13.

## Architecture

Vagrant et Ansible configurent chaque VM en quatre étapes.

1. Vagrant crée la machine virtuelle.
2. Un script d’amorçage installe Ansible et `python3-apt`.
3. Vagrant utilise `ansible_local` pour exécuter le [playbook principal](https://github.com/Moberius-labs/DevHive/blob/main/ansible/playbooks/site.yml) dans la VM avec les droits de l’utilisateur `root`.
4. Ansible applique le rôle `common`, puis le rôle propre à la VM.

Le rôle `docker` est partagé par les VM qui utilisent des conteneurs.

## Machines et rôles

| VM | Adresse IP | Rôle | RAM | vCPU | Usage |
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

## Prérequis sur l’hôte

Installez Vagrant (version 2.4 ou ultérieure) et VirtualBox (version 7 ou ultérieure) sur l’ordinateur hôte. Vérifiez que vous disposez d’un accès à Internet pour télécharger les paquets et les images des VM.

Avant de démarrer plusieurs VM à la fois, vérifiez que l’hôte dispose de suffisamment de mémoire vive, de cœurs de processeur et d’espace disque pour le [profil choisi](#ressources).

Installez ensuite l’extension `vagrant-hostsupdater`.

```sh
vagrant plugin install vagrant-hostsupdater
```

## Ressources

| Profil | Machines à démarrer | Mémoire vive | Processeurs virtuels |
|---|---|---|---|
| Développement | SrvRouter, SrvLog, SrvNas, SrvWeb, DevC | environ 6,5 Go | 11 |
| Intégration continue | Les cinq VM du profil « Développement », ainsi que Jenkins, Gitlab et SrvSonar | environ 13 Go | 21 |
| Complet | Les 12 VM | environ 16,5 Go | 29 |

Ces chiffres correspondent aux ressources allouées dans le fichier [`vagrantfile`](https://github.com/Moberius-labs/DevHive/blob/main/vagrantfile). Les besoins réels de chaque profil restent à vérifier.

Si une VM ne dispose d’aucun espace d’échange, Ansible crée un fichier d’échange de 1 Go lors de l’installation. Ansible configure également GitLab pour limiter sa consommation de mémoire.

Si une VM manque de mémoire, augmentez la valeur du paramètre `:ram` dans le fichier `vagrantfile`. Exécutez ensuite `vagrant reload <VM>` sur l’hôte en remplaçant `<VM>` par le nom de la machine.

Les disques virtuels occupent de plus en plus d’espace sur l’hôte à mesure qu’ils se remplissent. Le disque de `DevC` et le disque de données du NAS ont chacun une capacité maximale de 100 Go. Pour les autres VM sous Debian 12, la capacité maximale est de 20 Go par disque.

## Utilisation

Depuis la racine du dépôt sur l’hôte, démarrez le NAS, puis les VM de développement et de test. La dernière commande ouvre une session SSH sur `DevC`.

```sh
vagrant validate
vagrant up SrvNas            # Le NAS héberge les dossiers de travail de DevC et de SrvTest.
vagrant up DevC SrvTest
vagrant ssh DevC
```

Tapez `exit` pour revenir au terminal de l’hôte avant de lancer une autre commande Vagrant.

- Pour démarrer les 12 VM, exécutez `vagrant up` sans argument.
- Pour appliquer à `DevC` les modifications apportées aux rôles Ansible, exécutez `vagrant rsync DevC && vagrant provision DevC`.
- Si vous avez modifié les ressources de `DevC` dans le fichier `vagrantfile`, exécutez `vagrant reload --provision DevC`.

## Stockage sur le NAS

**Sans le NAS** — Pour utiliser `DevC` seule, lancez `ENVDEV_NAS=off vagrant up DevC` (PowerShell : `$env:ENVDEV_NAS="off"` avant `vagrant up DevC`). `~/Devel` est alors un dossier du disque local et `/mnt/nas` n’est pas monté. La VM retient ce choix ; `ENVDEV_NAS=on` rétablit le montage lors d’un provisionnement. Sur une VM existante : `vagrant rsync DevC`, puis `ENVDEV_NAS=off vagrant provision DevC`. Les fichiers déjà enregistrés sur le NAS y restent et ne sont pas copiés sur la VM.

| VM | Dossier local | Partage |
|---|---|---|
| DevC | `/home/vagrant/Devel` | `dev` |
| SrvTest | `/home/vagrant/Devel` | `test` |
| Toutes les VM sauf SrvNas | `/mnt/nas` | `data` |

- Les partages sont montés au premier accès. Une VM démarre même si le NAS est éteint.
- Sur le NAS, les fichiers créés depuis les VM appartiennent au compte `vagrant`.
- Ouvrez `http://192.168.47.13` et connectez-vous au compte `admin` avec le mot de passe initial `openmediavault`. **Changez ce mot de passe dès la première connexion.**
- Les données sont enregistrées sur un disque séparé de 100 Go. Sauvegardez vos données avant d’exécuter `vagrant destroy SrvNas`, car cette commande efface aussi ce disque.
- Pour éviter les lenteurs de compilation sur un partage NFS, placez le dossier de compilation sur le disque local (`cmake -S ~/Devel/mon_projet -B ~/build`).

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

Sur `DevC` et `SrvTest`, vous disposez de Docker, de Valgrind et des bibliothèques de test Catch2, Criterion et CppUnit. Les outils lcov et gcovr permettent de mesurer la couverture du code. L’environnement virtuel Python (`~/.venv/envdev`) comprend `pytest` et Robot Framework.

`DevC` propose également GCC, Clang, les outils `clang-format`, `clang-tidy` et `clangd`, ainsi que des débogueurs et des outils de profilage.

Les tests C++ utilisent Catch2 v2 (paquet Debian `catch2`). Pour compiler un projet CMake et lancer ses tests, exécutez les commandes suivantes à la racine du projet.

```sh
cmake -S . -B build
cmake --build build
cd build && ctest --output-on-failure
```

Le script suivant compile un projet avec AddressSanitizer et UndefinedBehaviorSanitizer.

```sh
envdev-sanitize-build /chemin/source /chemin/build
```

## Scripts d’installation

Vagrant utilise Ansible pour configurer les VM. Les scripts d’installation du dossier [script_install/](https://github.com/Moberius-labs/DevHive/tree/main/script_install) permettent aussi d’installer les logiciels manuellement sur une machine existante, avec les droits de l’utilisateur `root`. Les utilitaires signalés par la mention « depuis l’hôte » s’exécutent sur la machine physique.

| Script | Rôle |
|---|---|
| [install_libs_devC.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/install_libs_devC.sh) | installe les outils et les bibliothèques de développement, puis Docker |
| [tools_python_install_devC.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/tools_python_install_devC.sh) | crée l’environnement virtuel Python `~/.venv/envdev` |
| [tools_test_install_devC.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/tools_test_install_devC.sh) | installe les outils de test et d’analyse, `pytest` et Robot Framework, puis Docker |
| [install_docker.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/install_docker.sh) | installe Docker Engine et Docker Compose |
| [install_srvnas.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/install_srvnas.sh) | installe le NAS OpenMediaVault (Debian 13) avec le rôle `nas` ; indiquez le disque de données vierge avec `DATA_DISK=/dev/sdX` |
| [mount_nas.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/mount_nas.sh) | monte les partages du NAS (`sudo ./mount_nas.sh dev` ou `test`) |
| [inventory_vms.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/inventory_vms.sh) | dresse l’inventaire des VM et configure l’envoi de leurs journaux à `SrvLog` (depuis l’hôte) |
| [route_via_router.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/route_via_router.sh) | configure les VM pour accéder à Internet via `SrvRouter` (depuis l’hôte) |
| [vscode_setup.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/vscode_setup.sh) | configure la connexion SSH de VS Code aux VM (depuis l’hôte) |
| [install_srvbdd.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/install_srvbdd.sh) | installe PostgreSQL |
| [install_p1jenkins.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/install_p1jenkins.sh) | installe Java 21, Jenkins et Docker |
| [install_srvgitlab.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/install_srvgitlab.sh) | installe GitLab CE |
| [install_srvsonarqube.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/install_srvsonarqube.sh) | installe SonarQube avec Docker Compose |
| [install_srvregistry.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/install_srvregistry.sh) | installe un registre Docker privé (non géré par Ansible) |

Les autres scripts sont plus anciens et Vagrant ne les utilise pas. Ceux qui installent Tomcat, GlassFish, Maven, Firefox, nginx, Xfce, les JDK 7 et 8 et le serveur VS Code ont été réparés pour Debian 12, comme ceux qui configurent le compte `mober` et le fichier `/etc/hosts`. Tomcat 8.5, GlassFish 3.1, Maven 3.5, Firefox 68 et les JDK 7 et 8 sont des versions anciennes. Le script `closure.sh` nettoie une VM, puis l’éteint.

## Sécurité et limites

Le dépôt ne contient aucun secret de production. Avant toute utilisation en dehors d’un réseau local de confiance, remplacez les mots de passe par défaut et vérifiez quels services sont exposés sur le réseau.

Le registre Docker privé n’est pas intégré à la configuration Ansible.
