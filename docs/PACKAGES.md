# Paquets installés sur DevC et SrvTest

**Français** · [English](PACKAGES_EN.md) · [Deutsch](PACKAGES_DE.md) · [Español](PACKAGES_ES.md)

[README](https://github.com/Moberius-labs/DevHive/blob/main/README_FR.md) · [HOWTO](HOWTO.md) · [Inventaire](REPOSITORY_INVENTORY.md)

Cette liste est tirée des rôles Ansible `common`, `devc`, `test` et `docker`, ainsi que du script d’amorçage du `vagrantfile`. Elle recense les paquets demandés explicitement et exclut ceux installés uniquement comme dépendances.

## Priorités

Le classement proposé ici est indicatif. Le dépôt ne définit aucune priorité d’installation.

| Priorité | Signification |
|---|---|
| **P1** | paquet indispensable au fonctionnement de la VM dans son rôle |
| **P2** | paquet important pour la qualité du code, le diagnostic ou le bon fonctionnement de la VM |
| **P3** | paquet facultatif pour le confort d’utilisation ou un besoin ponctuel |

## Vue synthétique

La mention **(D)** désigne les paquets propres à DevC. Les autres paquets sont installés sur les deux VM.

| Type | P1 | P2 | P3 |
|---|---|---|---|
| **Compilation** | `build-essential`, `cmake`, `ninja-build` | `clang` (D), `pkg-config` | `ccache` (D), `bear` (D), `dkms` (D) |
| **Langages** | `python3-venv` | `python3-pip`, `python3-dev` (D) | `default-jdk` (D), `nodejs` (D), `npm` (D) |
| **Bibliothèques** | — | — | `libsdl2-dev` (D), `libopencv-dev` (D), `numpy` (D), `paramiko` (D), `PyYAML` (D), `Jinja2` (D), `Django` (D) |
| **Tests** | `catch2`, `pytest` | `libcriterion-dev`, `libcppunit-dev`, `robotframework` | — |
| **Qualité du code** | — | `cppcheck`, `clang-format` (D), `clang-tidy` (D), `clangd` (D), `ruff` (D) | `shellcheck` (D), `ansible-lint` (D), `yamllint` (D), `pre-commit` (D) |
| **Débogage et mesures** | `gdb` | `valgrind`, `lcov`, `strace` (D) | `gdbserver` (D), `lldb` (D), `gcovr`, `ltrace` (D), `linux-perf` (D), `heaptrack` (D) |
| **Conteneurs** | `docker-ce`, `docker-ce-cli`, `containerd.io`, `docker-compose-plugin` | — | — |
| **Documentation** | — | — | `doxygen` (D), `graphviz` (D) |
| **Système et réseau** | `ansible`, `python3-apt`, `git`, `sudo`, `ca-certificates`, `curl`, `nfs-common` | `gnupg`, `cloud-guest-utils`, `chrony`, `rsyslog`, `rsync` (D) | `wget` (D), `unzip` (D), `sshpass`, `net-tools`, `telnet`, `tcpdump` (D) |
| **Confort** | — | `vim` | `tree`, `htop` (D), `tmux` (D), `jq` (D), `ripgrep` (D) |

## Nombre de paquets

| VM | P1 | P2 | P3 | Total |
|---|---|---|---|---|
| DevC | 18 | 21 | 36 | 75 |
| SrvTest | 18 | 13 | 5 | 36 |

## Détail par type

Un astérisque signale un paquet Python installé avec `pip` dans l’environnement virtuel `~/.venv/envdev`.

### Compilation

| Paquet | Priorité | DevC | SrvTest | Usage |
|---|---|---|---|---|
| `build-essential` | P1 | ✓ | ✓ | GCC, G++ et GNU Make |
| `cmake` | P1 | ✓ | ✓ | génération des fichiers de compilation |
| `ninja-build` | P1 | ✓ | ✓ | compilation rapide |
| `clang` | P2 | ✓ | — | second compilateur |
| `pkg-config` | P2 | ✓ | ✓ | recherche des bibliothèques |
| `ccache` | P3 | ✓ | — | cache de compilation |
| `bear` | P3 | ✓ | — | génération de `compile_commands.json` |
| `dkms` | P3 | ✓ | — | modules du noyau |

### Langages

| Paquet | Priorité | DevC | SrvTest | Usage |
|---|---|---|---|---|
| `python3-venv` | P1 | ✓ | ✓ | environnements virtuels Python |
| `python3-pip` | P2 | ✓ | ✓ | installation de paquets Python |
| `python3-dev` | P2 | ✓ | — | en-têtes Python |
| `default-jdk` | P3 | ✓ | — | développement Java |
| `nodejs` | P3 | ✓ | — | développement JavaScript |
| `npm` | P3 | ✓ | — | paquets JavaScript |

### Bibliothèques

| Paquet | Priorité | DevC | SrvTest | Usage |
|---|---|---|---|---|
| `libsdl2-dev` | P3 | ✓ | — | graphisme 2D (SDL2) |
| `libopencv-dev` | P3 | ✓ | — | traitement d’images (OpenCV) |
| `numpy` \* | P3 | ✓ | — | calcul numérique |
| `paramiko` \* | P3 | ✓ | — | connexions SSH en Python |
| `PyYAML` \* | P3 | ✓ | — | lecture et écriture de fichiers YAML |
| `Jinja2` \* | P3 | ✓ | — | modèles de fichiers |
| `Django` \* | P3 | ✓ | — | applications web |

### Tests

| Paquet | Priorité | DevC | SrvTest | Usage |
|---|---|---|---|---|
| `catch2` | P1 | ✓ | ✓ | tests C++ |
| `pytest` \* | P1 | ✓ | ✓ | tests Python |
| `libcriterion-dev` | P2 | ✓ | ✓ | tests en C et en C++ (Criterion) |
| `libcppunit-dev` | P2 | ✓ | ✓ | tests C++ (CppUnit) |
| `robotframework` \* | P2 | ✓ | ✓ | tests d’acceptation |

### Qualité du code

| Paquet | Priorité | DevC | SrvTest | Usage |
|---|---|---|---|---|
| `cppcheck` | P2 | ✓ | ✓ | analyse statique du code C et C++ |
| `clang-format` | P2 | ✓ | — | mise en forme du code C et C++ |
| `clang-tidy` | P2 | ✓ | — | analyse statique du code C++ |
| `clangd` | P2 | ✓ | — | saisie semi-automatique dans l’éditeur |
| `ruff` \* | P2 | ✓ | — | analyse et mise en forme du code Python |
| `shellcheck` | P3 | ✓ | — | analyse des scripts shell |
| `ansible-lint` | P3 | ✓ | — | analyse des rôles Ansible |
| `yamllint` | P3 | ✓ | — | analyse des fichiers YAML |
| `pre-commit` | P3 | ✓ | — | contrôles avant chaque commit |

### Débogage et mesures

| Paquet | Priorité | DevC | SrvTest | Usage |
|---|---|---|---|---|
| `gdb` | P1 | ✓ | ✓ | débogueur |
| `valgrind` | P2 | ✓ | ✓ | détection des accès mémoire invalides et des fuites de mémoire |
| `lcov` | P2 | ✓ | ✓ | mesure de la couverture du code |
| `strace` | P2 | ✓ | — | suivi des appels système |
| `gdbserver` | P3 | ✓ | — | débogage à distance |
| `lldb` | P3 | ✓ | — | débogueur de LLVM |
| `gcovr` | P3 | ✓ | ✓ | rapports de couverture |
| `ltrace` | P3 | ✓ | — | suivi des appels aux fonctions des bibliothèques |
| `linux-perf` | P3 | ✓ | — | profilage des performances |
| `heaptrack` | P3 | ✓ | — | profilage de la mémoire |

### Conteneurs

| Paquet | Priorité | DevC | SrvTest | Usage |
|---|---|---|---|---|
| `docker-ce` | P1 | ✓ | ✓ | moteur Docker |
| `docker-ce-cli` | P1 | ✓ | ✓ | commande `docker` |
| `containerd.io` | P1 | ✓ | ✓ | exécution des conteneurs |
| `docker-compose-plugin` | P1 | ✓ | ✓ | commande `docker compose` |

### Documentation

| Paquet | Priorité | DevC | SrvTest | Usage |
|---|---|---|---|---|
| `doxygen` | P3 | ✓ | — | documentation du code |
| `graphviz` | P3 | ✓ | — | schémas pour Doxygen |

### Système et réseau

| Paquet | Priorité | DevC | SrvTest | Usage |
|---|---|---|---|---|
| `ansible` | P1 | ✓ | ✓ | configuration de la VM |
| `python3-apt` | P1 | ✓ | ✓ | gestion des paquets par Ansible |
| `git` | P1 | ✓ | ✓ | gestion de versions |
| `sudo` | P1 | ✓ | ✓ | droits d’administration |
| `ca-certificates` | P1 | ✓ | ✓ | certificats HTTPS |
| `curl` | P1 | ✓ | ✓ | téléchargements |
| `nfs-common` | P1 | ✓ | ✓ | montage des dossiers du NAS |
| `gnupg` | P2 | ✓ | ✓ | clé du dépôt Docker |
| `cloud-guest-utils` | P2 | ✓ | ✓ | agrandissement du disque |
| `chrony` | P2 | ✓ | ✓ | synchronisation de l’heure |
| `rsyslog` | P2 | ✓ | ✓ | envoi des journaux à `SrvLog` |
| `rsync` | P2 | ✓ | — | synchronisation de fichiers |
| `wget` | P3 | ✓ | — | téléchargements |
| `unzip` | P3 | ✓ | — | archives ZIP |
| `sshpass` | P3 | ✓ | ✓ | SSH avec mot de passe dans un script |
| `net-tools` | P3 | ✓ | ✓ | commandes `ifconfig` et `netstat` |
| `telnet` | P3 | ✓ | ✓ | test d’un port |
| `tcpdump` | P3 | ✓ | — | capture du trafic réseau |

### Confort

| Paquet | Priorité | DevC | SrvTest | Usage |
|---|---|---|---|---|
| `vim` | P2 | ✓ | ✓ | éditeur de texte |
| `tree` | P3 | ✓ | ✓ | arborescence des dossiers |
| `htop` | P3 | ✓ | — | suivi des processus |
| `tmux` | P3 | ✓ | — | multiplexeur de terminal |
| `jq` | P3 | ✓ | — | traitement des données JSON |
| `ripgrep` | P3 | ✓ | — | recherche dans les fichiers |

## Écarts entre les deux VM

Les deux VM disposent des mêmes bibliothèques et outils de test. Seule la VM DevC dispose de `clang` et de `clang-tidy`.
