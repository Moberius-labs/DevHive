# Guide pratique de l’environnement DevHive

**Français** · [English](HOWTO_EN.md) · [Deutsch](HOWTO_DE.md) · [Español](HOWTO_ES.md)

[Présentation](https://github.com/Moberius-labs/DevHive/blob/main/README_FR.md) · [Description détaillée](DETAILS_FR.md) · [Inventaire du dépôt](REPOSITORY_INVENTORY.md)

Dans ce guide, le terme **hôte** désigne l’ordinateur sur lequel vous lancez Vagrant. Vagrant y crée des **machines virtuelles** (VM) qui fonctionnent sous Debian.

> Les procédures décrivent la configuration du dépôt. Elles n’ont pas encore été testées de bout en bout sur les VM.

## Sommaire

1. [Préparer l’hôte](#1-préparer-lhôte)
2. [Premier démarrage](#2-premier-démarrage)
3. [Gérer les VM au quotidien](#3-gérer-les-vm-au-quotidien)
4. [Développer et tester](#4-développer-et-tester)
5. [Utiliser le NAS](#5-utiliser-le-nas)
6. [Accéder aux services web](#6-accéder-aux-services-web)
7. [Gérer l’inventaire, les journaux, l’heure et le réseau](#7-gérer-linventaire-les-journaux-lheure-et-le-réseau)
8. [Modifier l’environnement](#8-modifier-lenvironnement)
9. [Dépannage](#9-dépannage)
10. [Limites connues](#10-limites-connues)

## 1. Préparer l’hôte

Vous avez besoin d’un accès à Internet, de Git, de Vagrant (version 2.4 ou ultérieure) et de VirtualBox (version 7 ou ultérieure).

### Choisir le disque sous Windows et limiter la mémoire de WSL

Si le lecteur `C:` manque de place, vous pouvez stocker les disques virtuels sur un autre lecteur. Une fois VirtualBox installé, exécutez les commandes suivantes dans PowerShell **avant de démarrer la première VM**. Adaptez les chemins au lecteur choisi. Dans cet exemple, il s’agit du lecteur `D:`. Si Vagrant est déjà installé, omettez la dernière commande.

```powershell
& "$env:ProgramFiles\Oracle\VirtualBox\VBoxManage.exe" setproperty machinefolder "D:\VirtualBox VMs"
setx VAGRANT_HOME "D:\vagrant.d"
winget install Hashicorp.Vagrant
```

Ouvrez un nouveau terminal pour que la modification de `VAGRANT_HOME` prenne effet.

Si vous utilisez WSL en même temps que les VM, vous pouvez limiter sa consommation de mémoire avec le paramètre `memory=` du fichier `.wslconfig`.

### Cloner le dépôt et vérifier la configuration

Dans chaque commande `git clone` du guide, remplacez `<url-du-depot>` par l’URL du dépôt, sans les chevrons. De même, remplacez `<VM>` par le nom de la machine concernée, par exemple `DevC`.

```sh
vagrant --version
vagrant plugin install vagrant-hostsupdater
git clone <url-du-depot> devhive
cd devhive
vagrant validate
```

### Choisir les VM à démarrer

Le tableau indique les ressources allouées à l’ensemble des VM de chaque profil.

| Profil | Machines à démarrer | Mémoire vive | Processeurs virtuels |
|---|---|---|---|
| Développement | SrvRouter, SrvLog, SrvNas, SrvWeb et DevC | environ 6,5 Go | 11 |
| Intégration continue | Les cinq VM du profil « Développement », ainsi que Jenkins, Gitlab et SrvSonar | environ 13 Go | 21 |
| Complet | Les 12 VM | environ 16,5 Go | 29 |

Le fichier [`vagrantfile`](https://github.com/Moberius-labs/DevHive/blob/main/vagrantfile) définit les ressources de chaque VM. Utilisez `:ram` pour régler la quantité de mémoire vive (en Mo) et `:cpu` pour choisir le nombre de processeurs virtuels.

Si une VM ne dispose d’aucun espace d’échange, Ansible crée un fichier d’échange de 1 Go lors de l’installation. Pour réduire la consommation de mémoire de GitLab, Ansible limite le serveur web à un seul processus et désactive la supervision intégrée.

Si le manque de mémoire ralentit une VM ou provoque l’arrêt de certains processus, augmentez la valeur de `:ram` pour cette VM, puis exécutez `vagrant reload <VM>`.

## 2. Premier démarrage

Sur l’hôte, placez-vous à la racine du dépôt et démarrez les VM du profil « Développement » dans l’ordre indiqué. La première fois, prévoyez du temps pour l’installation d’Ansible et des logiciels propres à chaque VM.

```sh
vagrant up SrvRouter      # Synchronisation des horloges, DHCP, DNS et routage
vagrant up SrvLog         # Centralisation des journaux
vagrant up SrvNas         # Partage de fichiers
vagrant up SrvWeb         # Page d’accueil des serveurs
vagrant up DevC           # Poste de développement
vagrant ssh DevC
```

La dernière commande ouvre une session SSH sur `DevC`. Une bannière en couleur rappelle le nom, l’adresse et l’usage de la VM. Pour revenir au terminal de l’hôte, tapez `exit`.

La bannière existe en français, en anglais, en allemand et en espagnol. Elle suit la langue transmise par votre connexion SSH ou, à défaut, celle de l’hôte au moment de la configuration de la VM. Pour en choisir une autre, exécutez `echo fr > ~/.envdev_lang` dans la VM avec `fr`, `en`, `de` ou `es`.

Vous pouvez démarrer les autres VM à la demande, par exemple avec `vagrant up Jenkins`. Si vous ajoutez une VM au fichier `vagrantfile`, pensez à [mettre à jour les autorisations du NAS](#ajouter-une-vm).

## 3. Gérer les VM au quotidien

Exécutez les commandes `vagrant` à la racine du dépôt sur l’hôte. Les exemples ci-dessous utilisent `DevC`. Pour intervenir sur une autre VM, remplacez `DevC` par son nom.

| Action | Commande à exécuter sur l’hôte |
|---|---|
| Consulter l’état de toutes les VM | `vagrant status` |
| Ouvrir une session SSH | `vagrant ssh DevC` |
| Arrêter la VM | `vagrant halt DevC` |
| Redémarrer la VM | `vagrant reload DevC` |
| Copier les modifications du dépôt dans la VM et appliquer la configuration | `vagrant rsync DevC && vagrant provision DevC` |
| Redémarrer la VM après une modification de la mémoire, du disque ou du réseau | `vagrant reload --provision DevC` |
| Supprimer la VM et ses données locales | `vagrant destroy DevC` |

Vagrant copie le dépôt de l’hôte dans le dossier `/vagrant` de la VM. **Les modifications que vous apportez dans ce dossier ne sont pas recopiées sur l’hôte.**

Après avoir modifié des fichiers sur l’hôte, mettez à jour la copie de la VM avec `vagrant rsync` ou `vagrant reload`. Si vous lancez directement `vagrant provision`, Ansible utilisera encore l’ancienne copie.

## 4. Développer et tester

### Choisir le dossier de travail

Pour ouvrir une session sur `DevC`, exécutez `vagrant ssh DevC` sur l’hôte. Dans la session SSH, clonez le dépôt dans `~/Devel`. Ce dossier se trouve sur le serveur de stockage en réseau (NAS).

```sh
cd ~/Devel
git clone <url-du-depot> devhive
```

### Compiler et lancer les tests

Conservez les sources sur le NAS et compilez le projet sur le disque local de `DevC`. Vous éviterez ainsi de transférer les fichiers intermédiaires sur le réseau à chaque compilation.

```sh
cd ~/Devel/mon_projet
cmake -S . -B ~/build -G Ninja
cmake --build ~/build
cd ~/build && ctest --output-on-failure
```

Pour compiler uniquement le programme et ses bibliothèques, ajoutez `-DBUILD_TESTING=OFF` à la première commande `cmake` et omettez la dernière ligne.

### Ajouter un test

Les tests C++ peuvent utiliser Catch2 v2. Dans votre projet, créez le fichier `test/test_exemple.cpp` et insérez-y le code suivant.

```cpp
#include <catch2/catch.hpp>

TEST_CASE("description du test", "[exemple]")
{
    REQUIRE(1 + 1 == 2);
}
```

Ouvrez ensuite `test/CMakeLists.txt`. Dans l’appel à `add_executable`, ajoutez `test_exemple.cpp` à la liste des fichiers sources. Recompilez le projet et relancez les tests.

### Rechercher des erreurs dans le code C++

**Accès non valides à la mémoire et comportements indéfinis**

Sur `DevC`, compilez le projet avec AddressSanitizer et UndefinedBehaviorSanitizer, puis exécutez le programme obtenu.

```sh
envdev-sanitize-build ~/Devel/mon_projet ~/build-san
```

**Fuites de mémoire**

Lancez Valgrind en remplaçant `./mon_programme` par le chemin de votre exécutable.

```sh
valgrind --leak-check=full ./mon_programme
```

**Analyse statique**

Pour utiliser `clang-tidy`, ajoutez d’abord `-DCMAKE_EXPORT_COMPILE_COMMANDS=ON` à la commande de configuration de CMake. Remplacez ensuite `fichier.cpp` par le chemin du fichier à analyser.

```sh
clang-tidy -p ~/build fichier.cpp
```

### Exécuter les tests Python

Sur `DevC` et `SrvTest`, l’environnement virtuel Python contient `pytest` et Robot Framework. Dans le dossier de votre projet, activez cet environnement, puis lancez les tests.

```sh
source ~/.venv/envdev/bin/activate
pytest
```

Sur `DevC`, vous pouvez aussi vérifier la qualité du code avec Ruff.

```sh
ruff check .
```

### Vérifier le fonctionnement de Docker

Sur `DevC` et `SrvTest`, connectez-vous au compte `vagrant` et lancez le conteneur de test sans `sudo`.

```sh
docker run --rm hello-world
```

### Transférer un projet de DevC à SrvTest

Les dossiers `~/Devel` de `DevC` et de `SrvTest` sont distincts. Sur `DevC`, copiez le projet dans le dossier partagé `/mnt/nas`.

```sh
cp -r ~/Devel/mon_projet /mnt/nas/
```

Sur `SrvTest`, copiez ensuite le projet dans votre dossier de travail.

```sh
cp -r /mnt/nas/mon_projet ~/Devel/
```

### Utiliser VS Code depuis l’hôte

Installez VS Code sur l’hôte. L’extension Remote - SSH vous permettra d’ouvrir et de modifier les fichiers de la VM depuis cet ordinateur.

Sous Windows, installez Git et utilisez **Git Bash** pour cloner le dépôt et exécuter le script de configuration. Ce script ne prend pas en charge WSL.

À la racine du dépôt sur l’hôte, démarrez le NAS et `DevC`, puis lancez le script.

```sh
vagrant up SrvNas DevC
./script_install/vscode_setup.sh --open
```

Dans la fenêtre de VS Code connectée à `DevC`, ouvrez le dossier de votre projet et acceptez l’installation des extensions recommandées.

Après avoir redémarré une VM avec `vagrant reload`, relancez `vscode_setup.sh` sur l’hôte, car le port SSH de la VM peut avoir changé.

## 5. Utiliser le NAS

**Sans le NAS** — Pour utiliser `DevC` seule, lancez `ENVDEV_NAS=off vagrant up DevC` (PowerShell : `$env:ENVDEV_NAS="off"` avant `vagrant up DevC`). `~/Devel` est alors un dossier du disque local et `/mnt/nas` n’est pas monté. La VM retient ce choix ; `ENVDEV_NAS=on` rétablit le montage lors d’un provisionnement. Sur une VM existante : `vagrant rsync DevC`, puis `ENVDEV_NAS=off vagrant provision DevC`. Les fichiers déjà enregistrés sur le NAS y restent et ne sont pas copiés sur la VM.

Démarrez `SrvNas` avant d’ouvrir un dossier partagé. Chaque VM monte automatiquement le partage la première fois que vous y accédez.

| Partage | Dossier dans la VM | Machines autorisées |
|---|---|---|
| `dev` | `/home/vagrant/Devel` | DevC |
| `test` | `/home/vagrant/Devel` | SrvTest |
| `data` | `/mnt/nas` | Toutes les VM sauf SrvNas |

### Se connecter à l’interface d’administration

Ouvrez `http://192.168.47.13` dans votre navigateur. Si `SrvRouter` est en marche, vous pouvez aussi utiliser `http://localhost:8088` depuis l’hôte.

Connectez-vous au compte `admin` avec le mot de passe initial `openmediavault`. **Changez ce mot de passe dès la première connexion.**

### Sauvegarder les données

**La commande `vagrant destroy SrvNas` efface le disque de données du NAS.** Avant de supprimer cette VM, sauvegardez les trois partages sur l’hôte.

Vérifiez que `SrvNas`, `DevC` et `SrvTest` sont en marche. Sur l’hôte, créez un fichier de configuration SSH, puis copiez le contenu des partages `data`, `dev` et `test` dans trois dossiers distincts.

```sh
# Le filtre retire la ligne contenant START pour ne garder que la configuration SSH.
vagrant ssh-config DevC SrvTest | grep -v START > ssh-envdev.conf
scp -r -F ssh-envdev.conf DevC:/mnt/nas    sauvegarde-data
scp -r -F ssh-envdev.conf DevC:Devel       sauvegarde-dev
scp -r -F ssh-envdev.conf SrvTest:Devel    sauvegarde-test
```

Vérifiez que les trois dossiers de sauvegarde contiennent bien vos fichiers avant de supprimer `SrvNas`.

## 6. Accéder aux services web

### Consulter l’état des serveurs

Ouvrez la page d’accueil à l’adresse `http://192.168.47.15` ou, depuis l’hôte, à l’adresse `http://localhost:8000`. La page s’affiche dans la langue de votre navigateur (français, anglais, allemand ou espagnol) et propose un sélecteur de langue. Elle indique quels serveurs répondent et propose un lien vers chaque service web. La page s’actualise toutes les minutes.

Si vous avez créé vos VM avant l’ajout de `SrvWeb` au projet, exécutez ces commandes sur l’hôte pour installer la page d’accueil.

```sh
vagrant up SrvWeb
vagrant rsync SrvRouter SrvNas
vagrant reload --provision SrvRouter     # Active la redirection du port 8000.
vagrant provision SrvNas                 # Autorise SrvWeb à monter le partage data.
```

### Se connecter aux services depuis l’hôte

Pour utiliser les adresses du tableau, démarrez `SrvRouter` et la VM qui héberge le service choisi. Pour accéder directement à un service, utilisez l’adresse IP de la VM et le numéro de port du service. Par exemple, Jenkins répond à l’adresse `http://192.168.47.8:8080`.

| Service | Adresse sur l’hôte | Compte | Mot de passe initial |
|---|---|---|---|
| Jenkins | `http://localhost:8080` | À créer lors de la configuration | Voir la commande de déverrouillage ci-dessous |
| GitLab | `http://localhost:8081` | `root` | Voir la commande ci-dessous |
| SonarQube | `http://localhost:9000` | `admin` | `admin` |
| Grafana | `http://localhost:3000` | `admin` | `change-me` |
| Prometheus | `http://localhost:9090` | Aucun | Aucun |
| Redmine | `http://localhost:3001` | `admin` | `admin` |
| OpenMediaVault | `http://localhost:8088` | `admin` | `openmediavault` |

Pour **déverrouiller Jenkins**, récupérez le mot de passe initial depuis le terminal de l’hôte.

```sh
vagrant ssh Jenkins -c "sudo cat /var/lib/jenkins/secrets/initialAdminPassword"
```

Pour obtenir le mot de passe initial du compte `root` de **GitLab**, exécutez la commande suivante sur l’hôte. Le fichier qui le contient est supprimé au bout de 24 heures.

```sh
vagrant ssh Gitlab -c "sudo cat /etc/gitlab/initial_root_password"
```

**Changez les mots de passe par défaut dès la première connexion à chaque service.**

### Se connecter à PostgreSQL depuis une autre VM

Le serveur `Srvbdd` accepte les connexions depuis le réseau privé. Utilisez le compte `vagrant` pour les bases `dev`, `test` et `prod`, et le compte `sonar` pour la base `sonar`.

Si la VM `Srvbdd` existe déjà, mettez sa configuration à jour en exécutant `vagrant rsync Srvbdd && vagrant provision Srvbdd` sur l’hôte.

Sur la VM de votre choix, installez le client PostgreSQL, puis connectez-vous à la base `dev`.

```sh
sudo apt-get install -y postgresql-client
psql -h 192.168.47.7 -U vagrant dev
```

Par défaut, le mot de passe correspond au nom du compte. Sur `Srvbdd`, utilisez la commande suivante pour changer le mot de passe de `vagrant`.

```sh
sudo -u postgres psql -c '\password vagrant'
```

## 7. Gérer l’inventaire, les journaux, l’heure et le réseau

### Dresser l’inventaire des VM

Sur l’hôte, ouvrez un terminal à la racine du dépôt. Sous Windows, vous pouvez utiliser WSL ou Git Bash pour exécuter les scripts de cette section. Les scripts affichent leurs messages en anglais.

Pour dresser l’inventaire des VM et configurer l’envoi de leurs journaux à `SrvLog`, lancez le script sans argument.

```sh
./script_install/inventory_vms.sh
```

Pour enregistrer l’inventaire au format CSV sans modifier la configuration des journaux, utilisez les options `--inventory-only` et `--csv`.

```sh
./script_install/inventory_vms.sh --inventory-only --csv inventaire.csv
```

La colonne `LOGS` indique le résultat de la vérification pour chaque VM.

| Valeur affichée | Signification |
|---|---|
| `ok` | `SrvLog` a reçu le message de test. |
| `configured` | L’envoi est configuré, mais le script n’a pas pu confirmer la réception du message. |
| `server` | Cette VM centralise les journaux des autres machines. |
| `FAILED` | Le script n’a pas pu configurer l’envoi des journaux. |
| `-` | Le script n’a effectué aucune vérification pour cette VM. |

### Lire les journaux

Depuis l’hôte, connectez-vous à `SrvLog` avec `vagrant ssh SrvLog`. Dans la session SSH, affichez la liste des dossiers, puis suivez en temps réel les messages de `DevC`.

```sh
sudo ls /var/log/remote
sudo tail -f /var/log/remote/DevC/*.log
```

Appuyez sur `Ctrl+C` pour interrompre l’affichage. `SrvLog` conserve les journaux pendant 14 jours. Après une interruption de la connexion, il peut recevoir deux fois le même message.

### Accéder à Internet via SrvRouter

Avant d’activer le routage, démarrez `SrvRouter`. Exécutez ensuite sur l’hôte la commande de votre choix.

| Action | Commande |
|---|---|
| Activer le routage pour toutes les VM en marche, sauf `SrvRouter` | `./script_install/route_via_router.sh` |
| Activer le routage pour `DevC` uniquement | `./script_install/route_via_router.sh DevC` |
| Rétablir l’accès direct pour toutes les VM en marche | `./script_install/route_via_router.sh --undo` |

Pour vérifier le routage, exécutez `ip route get 1.1.1.1` sur la VM concernée. Si le trafic passe par `SrvRouter`, le résultat contient `via 192.168.47.254`.

### Vérifier la synchronisation de l’horloge

Sur une VM cliente, vérifiez quelle source de temps chrony utilise pour synchroniser l’horloge.

```sh
chronyc sources
```

Si le symbole `^*` précède l’adresse `192.168.47.254`, la VM synchronise son horloge avec celle de `SrvRouter`.

### Ajouter une machine au réseau privé

1. Sur l’hôte, exécutez `VBoxManage list dhcpservers`. Vérifiez que le serveur DHCP de VirtualBox est désactivé sur le réseau privé.
2. Dans VirtualBox, raccordez la carte réseau de la nouvelle machine au réseau privé de l’hôte (mode « host-only »).
3. Sur la nouvelle machine, activez l’attribution automatique d’une adresse IP par DHCP. La machine doit recevoir une adresse comprise entre `192.168.47.100` et `192.168.47.200`.
4. Sur `SrvRouter`, exécutez `cat /var/lib/misc/dnsmasq.leases` pour consulter la liste des baux DHCP.

## 8. Modifier l’environnement

### Ajouter un paquet

1. Ouvrez le fichier `ansible/playbooks/roles/<rôle>/tasks/main.yml` du rôle concerné et ajoutez le nom du paquet à la liste des paquets à installer.
2. Sur l’hôte, synchronisez le dépôt et appliquez la configuration à la VM concernée. Pour `DevC`, exécutez `vagrant rsync DevC && vagrant provision DevC`.
3. Si vous utilisez aussi les scripts d’installation manuelle, ajoutez le paquet au script correspondant dans `script_install/`.

### Modifier les ressources d’une VM

Dans le fichier `vagrantfile`, recherchez la section de la VM concernée et modifiez le paramètre voulu.

| Ressource | Paramètre |
|---|---|
| Mémoire vive en mégaoctets | `:ram` |
| Nombre de processeurs virtuels | `:cpu` |
| Capacité du disque système | `:disksize` |
| Capacité du disque de données du NAS | `:datadisk` |

Vous pouvez augmenter la capacité d’un disque, mais pas la réduire. Pour appliquer les modifications, exécutez `vagrant reload --provision <VM>` sur l’hôte.

### Ajouter une VM

1. Dans le fichier `vagrantfile`, dupliquez la section d’une VM existante. Dans la copie, adaptez les valeurs de `:hostname`, `:ip`, `:base_mac` et `:ansible_role`.
2. Si vous créez un rôle, définissez ses tâches dans `ansible/playbooks/roles/<rôle>/tasks/main.yml`. Ansible applique automatiquement le rôle `common` avant le rôle de la VM.
3. Démarrez la nouvelle VM avec `vagrant up <VM>`.
4. Sur l’hôte, exécutez `vagrant rsync SrvNas && vagrant provision SrvNas` pour autoriser la nouvelle VM à accéder au partage commun du NAS.

### Rediriger un port vers un service web

Dans le fichier `vagrantfile`, ajoutez une entrée de la forme `[port, "VM", port_du_service]` à la liste `WEB_FORWARDS`. Le premier numéro désigne le port commun à l’hôte et au routeur. Le second désigne le port d’écoute du service dans la VM.

Sur l’hôte, exécutez `vagrant reload --provision SrvRouter` pour appliquer la règle.

### Définir les mots de passe avant l’installation

Avant le premier démarrage de la VM, ouvrez le fichier `vagrantfile`. Dans la section `ansible.extra_vars`, ajoutez la variable qui correspond au service.

| Service | Variable |
|---|---|
| Grafana | `grafana_admin_password` |
| Base de données de Redmine | `redmine_db_password` |
| Base de données de SonarQube | `sonarqube_db_password` |
| Comptes PostgreSQL | `postgresql_passwords` |

N’enregistrez jamais de mot de passe réel dans l’historique Git.

## 9. Dépannage

| Problème | Marche à suivre |
|---|---|
| `vagrant validate` signale que la version de Vagrant est trop ancienne. | Installez Vagrant 2.4 ou une version ultérieure. |
| La VM ne tient pas compte des modifications apportées au dépôt. | Sur l’hôte, exécutez `vagrant rsync <VM>` avant `vagrant provision <VM>`. |
| L’accès à `~/Devel` ou à `/mnt/nas` reste bloqué. | Démarrez `SrvNas`, puis exécutez `ls /mnt/nas` sur la VM cliente. Sur le NAS, vérifiez les partages avec `sudo exportfs -v`. |
| Une VM ne peut plus accéder à Internet par le routeur. | Démarrez `SrvRouter` ou rétablissez l’accès direct avec `route_via_router.sh --undo <VM>` sur l’hôte. |
| `SrvLog` ne reçoit plus les journaux d’une VM. | Sur cette VM, vérifiez l’état du service avec `systemctl status rsyslog`. Sur l’hôte, relancez `inventory_vms.sh`. |
| Ansible ne parvient pas à configurer la VM. | Sur l’hôte, exécutez `vagrant provision <VM> --debug`. Repérez la première tâche Ansible qui a échoué. |
| Un service Docker ne démarre pas. | Dans la VM qui héberge le service, consultez les journaux avec `cd /opt/envdev-<service> && sudo docker compose logs`. |

## 10. Limites connues

- Les connexions SSH et les requêtes DNS des VM passent par l’interface NAT de Vagrant, même lorsque le trafic web passe par `SrvRouter`.
- Ansible ne gère pas le registre Docker privé installé par `install_srvregistry.sh`.
- Prometheus ne surveille que son propre fonctionnement.
