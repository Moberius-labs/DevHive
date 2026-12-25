# Cloud local : architecture et feuille de route

Ébauche du 2026-12-25. Le code des étapes 1 à 10 est écrit mais n'a pas été exécuté sur un serveur : voir [README.md](README.md). Aucune preuve attendue de la feuille de route n'est donc encore obtenue.

## Sommaire

1. [But et périmètre](#1-but-et-périmètre)
2. [Enjeux](#2-enjeux)
3. [Analyse architecturale](#3-analyse-architecturale)
4. [Analyse fonctionnelle par technologie](#4-analyse-fonctionnelle-par-technologie)
4 bis. [Deux modèles au choix](#4-bis-deux-modèles-au-choix)
5. [Ce qui est repris de DevHive](#5-ce-qui-est-repris-de-devhive)
6. [Matériel](#6-matériel)
7. [Feuille de route](#7-feuille-de-route)
8. [À préciser](#8-à-préciser)

## 1. But et périmètre

- Développer au quotidien en C, C++ et Python, avec compilation croisée.
- Apprendre à monter une infrastructure, et la montrer.
- Tout est géré dans un cloud local.

Hors périmètre : Vagrant, VirtualBox, Docker et la haute disponibilité au départ.

## 2. Enjeux

| Enjeu | Risque si on le néglige | Réponse proposée |
|---|---|---|
| Continuité du travail | une expérimentation empêche de compiler | zones stable et laboratoire séparées |
| Protection des données | perte définitive (RAID 0, erreur de manipulation) | sauvegardes sur un autre support, restauration essayée |
| Reproductibilité | un environnement que personne ne sait refaire | tout décrit en Terraform et Ansible, versions fixées |
| Amorçage | le cloud ne peut plus être reconstruit sans lui-même | dépôt d'infrastructure aussi hébergé à l'extérieur (GitHub) |
| Sécurité | mots de passe par défaut, secrets dans git | secrets chiffrés (Ansible Vault), état Terraform hors de git |
| Capacité | VM lentes ou tuées faute de mémoire | 26,5 Go et 33 vCPU pour les 14 types, k3s compris, hors Proxmox |
| Complexité | trop de briques à maintenir pour une personne | une brique à la fois, chacune validée avant la suivante |
| Démonstration | une infrastructure qui existe mais ne prouve rien | à chaque étape, un résultat observable |

## 3. Analyse architecturale

### Vue d'ensemble

```mermaid
flowchart TB
    user["Poste du développeur<br/>SSH, VS Code, navigateur"]
    ctl["Poste de contrôle<br/>Terraform, Ansible, git"]

    subgraph pve["Serveur 1 : Proxmox VE"]
        router["Routeur<br/>DHCP, DNS, NTP, NAT"]

        subgraph stable["Zone stable"]
            dev["Développement"]
            test["Test"]
            git["GitLab"]
            ci["Jenkins"]
            qual["SonarQube"]
            db["PostgreSQL"]
            nas["NAS"]
            ops["Journaux, supervision,<br/>projet, portail"]
            reg["Registre d'images"]
        end

        subgraph lab["Laboratoire"]
            k3s["k3s"]
        end
    end

    pbs["Serveur 2<br/>Proxmox Backup Server"]

    user --> router
    ctl -- "API Proxmox" --> pve
    ctl -- "SSH" --> stable
    router --> stable
    router --> lab
    dev -- "git push" --> git
    git -- "déclenche" --> ci
    ci -- "exécute les tests" --> test
    ci -- "rapport de qualité" --> qual
    ci -- "publie les images" --> reg
    qual --> db
    dev --> nas
    test --> nas
    reg -- "images" --> k3s
    pve -- "sauvegardes" --> pbs
```

### Chaîne de production d'un binaire

```mermaid
flowchart LR
    a["Code sur la VM<br/>de développement"] --> b["GitLab"]
    b --> c["Jenkins"]
    c --> d["Conteneur Podman<br/>par architecture cible"]
    d --> e["Tests<br/>natifs ou sous QEMU"]
    e --> f["SonarQube"]
    f --> g["Artefacts et images"]
```

### Lecture de l'architecture

- **Points de défaillance uniques** : le serveur 1 et, en RAID 0, chacun de ses disques. La réponse est la sauvegarde et la reconstruction, pas la redondance.
- **Dépendances de démarrage** : le routeur d'abord (adresses et noms), puis les journaux et le NAS, puis le reste.
- **Frontières de confiance** : le réseau interne est un pont Proxmox sans accès direct depuis l'extérieur ; seul le routeur le relie au réseau de l'utilisateur.
- **Évolution** : un second nœud Proxmox permet un cluster Corosync, avec un QDevice pour le quorum. C'est un exercice distinct de la sauvegarde.

## 4. Analyse fonctionnelle par technologie

### Socle

| Technologie | Fonction | Dépend de | Limite à connaître | À montrer |
|---|---|---|---|---|
| Proxmox VE | héberger les VM, les réseaux et le stockage ; commandes `qm`, `pvesm`, `pvecm` | matériel | un seul nœud : pas de continuité en cas de panne | une VM clonée en une commande |
| Debian 13 et cloud-init | système unique, configuré au premier démarrage | Proxmox | paquets à revalider à chaque version | un modèle de VM |
| Terraform (fournisseur Proxmox) | créer et détruire les VM de façon déclarative | API Proxmox, modèle | son fichier d'état contient des secrets et doit être sauvegardé | recréer une VM à l'identique |
| Ansible | installer et configurer les VM | SSH, inventaire | n'annule pas ce qu'on retire d'un rôle | un second passage sans changement |
| Proxmox Backup Server | sauvegarder et restaurer les VM | second support | inutile sans essai de restauration | une VM restaurée |

### Conteneurs

| Technologie | Fonction | Dépend de | Limite à connaître | À montrer |
|---|---|---|---|---|
| Podman (*rootless*) | exécuter services et compilations sans démon | Debian 13 | diffère de Docker pour les réseaux et les droits | un conteneur sans `root` |
| Quadlet | transformer un conteneur en service systemd | Podman 4.4 ou plus | un fichier par conteneur, pas de Compose | un service qui redémarre avec la VM |
| Registre d'images | stocker les images localement | stockage, certificat TLS | à héberger : aucune VM prévue | `podman push` puis `pull` |
| k3s | orchestrer des conteneurs, pour apprendre | VM du laboratoire | utilise containerd, pas Podman | un déploiement depuis le registre |

### Développement et intégration

| Technologie | Fonction | Dépend de | Limite à connaître | À montrer |
|---|---|---|---|---|
| GCC, Clang, CMake, Ninja | compiler | VM de développement | Catch2 passe en v3 | un projet d'exemple compilé |
| Chaînes croisées et QEMU | produire et essayer des binaires d'autres architectures | cibles à définir | QEMU ne remplace pas le matériel réel | un binaire par cible |
| GDB, Valgrind, sanitizers, clang-tidy, cppcheck | déboguer et analyser | paquets | Valgrind est lent sur de gros programmes | un défaut détecté |
| GitLab CE | héberger le code | 2,5 Go de mémoire au moins | gourmand | un dépôt cloné |
| Jenkins | enchaîner compilation, tests et publication | GitLab, agents | à relier à GitLab, rien n'existe aujourd'hui | un *commit* qui déclenche la chaîne |
| SonarQube | mesurer la qualité du code | PostgreSQL, `vm.max_map_count` | l'édition Community n'analyse pas le C ni le C++ | un rapport |
| Redmine | suivre le projet | PostgreSQL | recoupe les tickets de GitLab | à confirmer |
| PostgreSQL | stocker les données | disque | à sauvegarder séparément | une base restaurée |

### Services d'infrastructure

| Technologie | Fonction | Dépend de | Limite à connaître | À montrer |
|---|---|---|---|---|
| dnsmasq, chrony, nftables | adresses, noms, heure, routage | pont Proxmox | sa panne coupe tout le réseau interne | les VM joignables par leur nom |
| OpenMediaVault (NFS) | partager les fichiers | disque de données dédié | point unique de défaillance | un partage monté |
| rsyslog | centraliser les journaux | réseau | pas de chiffrement dans la configuration actuelle | les journaux d'une VM |
| Prometheus, Grafana | superviser | un agent par VM | l'existant ne surveille que lui-même | un tableau de bord des VM |
| Portail (nginx) | montrer l'état des serveurs | inventaire | teste les ports, pas la santé des services | la page d'état |

## 4 bis. Deux modèles au choix

L'opérateur choisit **avant** le déploiement, avec `cloudlocal/start.sh`.

| Modèle | Dossier | Contenu |
|---|---|---|
| **VM** | `cloudlocal/` | 14 machines virtuelles |
| **LXC** | [cloudlocal-lxc/](../cloudlocal-lxc/README.md) | 11 conteneurs et 3 VM |

```mermaid
flowchart TB
    start{"cloudlocal/start.sh"}
    start -->|vm| a["14 VM"]
    start -->|lxc| b["Modèle LXC"]
    b --> vm["VM : routeur et NTP,<br/>stockage, laboratoire"]
    b --> ct["Conteneurs : développement, test, base,<br/>CI, git, qualité, supervision, projet,<br/>journaux, portail,<br/>applications"]
```

### Placement dans le modèle LXC

| Type | Forme | Raison ou précaution |
|---|---|---|
| Routeur et NTP | **VM** | point de passage de tout le réseau, et il doit régler son horloge |
| Stockage | **VM** | OpenMediaVault et le serveur NFS demandent leur propre noyau et leur disque |
| Laboratoire k3s | **VM** | Kubernetes dans un conteneur demande des droits étendus |
| Journaux, portail, base, Jenkins | LXC | cas simples |
| Applications | LXC avec Podman | nginx et un conteneur par application |
| Développement, test | LXC | `perf` peut être limité ; pas de montage NFS |
| GitLab | LXC | réglages du noyau désactivés ; configuration moins courante que la VM |
| SonarQube | LXC avec Podman | limites mémoire réglées sur l'hôte Proxmox |
| Supervision, projet, registre | LXC avec Podman | option `nesting`, sans trousseau de clés du noyau |

Le placement se modifie dans [placement.yml](../cloudlocal-lxc/placement.yml). Le routeur, le stockage et le laboratoire restent des VM.

### Comparaison

| Critère | VM | LXC |
|---|---|---|
| Isolation | noyau séparé par machine | noyau de l'hôte partagé |
| Mémoire et disque | réservés par machine | consommation moindre attendue, à mesurer |
| Démarrage | plus lent | plus rapide |
| NAS depuis le poste de développement | montage à la demande | non : `~/Devel` sur le disque local |
| Horloge | chaque VM suit le routeur | les conteneurs suivent l'hôte Proxmox : régler l'hôte sur la même source |
| Risque propre | aucun particulier | Podman et GitLab en conteneur sont à éprouver |

**Recommandation** : commencer par le modèle VM, plus prévisible. Passer au modèle LXC si la mémoire manque.

Les deux modèles utilisent les mêmes adresses : un seul peut être déployé à la fois. Passer de l'un à l'autre demande de sauvegarder les données, détruire, puis redéployer.

## 5. Ce qui est repris de DevHive

Les **types de VM**, les **paquets** et les **exigences**. Ni les images, ni le `vagrantfile`, ni les scripts qui en dépendent.

- Types de VM : [vm_types.yml](ansible/group_vars/all/vm_types.yml).
- Paquets : [packages.yml](ansible/group_vars/all/packages.yml). Podman remplace Docker.

### Exigences

- **Debian 13 sur toutes les VM**, à partir d'un seul modèle.
- Chaque VM envoie ses journaux au serveur central et prend l'heure du routeur.
- Le partage NAS est facultatif, pour qu'un poste de développement fonctionne seul.
- Le NAS ne formate qu'un disque vierge et identifié ; ses données survivent à la reconstruction de la VM.
- Services web accessibles depuis le réseau de l'utilisateur, à travers le routeur.
- Aucun secret dans le dépôt, aucun mot de passe par défaut conservé.
- Documentation en français, anglais, allemand et espagnol : à confirmer.

### Effets de Debian 13

Les 74 paquets Debian cités par les rôles actuels existent dans Debian 13 (index Debian consulté le 2026-12-25). À adapter ou vérifier :

- Catch2 v3 à la place de la v2 : `#include <catch2/catch.hpp>` et l'édition de liens changent.
- Java 21 vient de Debian (`openjdk-21-jre`), sans le dépôt Temurin.
- Dépôts GitLab et Jenkins pour Debian 13, et installation des paquets Python.

## 6. Matériel

- Une ou deux machines, serveurs Intel monoprocesseur multicœur, tour ou rack.
- Visé : au moins 8 cœurs, 64 Go de mémoire, SSD.
- RAID 0 possible.

**RAID 0 : aucune redondance.** La panne d'un seul disque fait perdre tout le volume. Les dépôts git, les bases et le NAS doivent être sauvegardés sur un autre support.

## 7. Feuille de route

Chaque étape se termine par une preuve. On ne passe à la suivante qu'une fois celle-ci obtenue.

```mermaid
flowchart LR
    e0["0. Cadrage"] --> e1["1. Proxmox"] --> e2["2. Modèle"] --> e3["3. Terraform"]
    e3 --> e4["4. Réseau"] --> e5["5. Développement"] --> e6["6. Sauvegarde"]
    e6 --> e7["7. NAS, journaux,<br/>registre"] --> e8["8. Chaîne CI"] --> e9["9. Supervision"]
    e9 --> e10["10. Laboratoire k3s"]
```

| Étape | Objectif | Actions | Preuve attendue |
|---|---|---|---|
| 0. Cadrage | lever les inconnues | cibles de compilation, disques, données à reprendre, public ou privé | section 8 vide |
| 1. Proxmox | un serveur utilisable | installation, disques, ponts réseau, compte et jeton d'API | interface et API accessibles |
| 2. Modèle | une image de départ unique | image cloud Debian 13, cloud-init, clés SSH | un clone démarre et accepte SSH |
| 3. Terraform | créer les VM par le code | fournisseur Proxmox, module de VM, lecture de `vm_types.yml` | créer puis détruire une VM |
| 4. Réseau | un réseau interne isolé | rôles `common` et `router` | DHCP, DNS, NTP et sortie Internet vérifiés |
| 5. Développement | **travailler au quotidien** | rôle `devc` avec Podman, chaînes croisées | un projet compilé, testé et débogué |
| 6. Sauvegarde | ne plus rien risquer | Proxmox Backup Server, planification | une VM restaurée |
| 7. Services communs | partager et tracer | NAS, journaux, registre d'images | partage monté, journaux reçus, image publiée |
| 8. Chaîne CI | du *commit* à l'artefact | GitLab, Jenkins, test, SonarQube, PostgreSQL | un *commit* produit les binaires et un rapport |
| 9. Supervision | voir l'état du cloud | Prometheus, `node_exporter`, Grafana, portail, suivi de projet | alerte quand une VM est arrêtée |
| 10. Laboratoire | apprendre l'orchestration | k3s, déploiement depuis le registre | un service déployé automatiquement |

La sauvegarde vient juste après le poste de développement : dès qu'on y travaille, il y a quelque chose à perdre.

## 8. À préciser

- Les cibles de compilation croisée (ARM, embarqué, Windows…).
- Des données sont-elles à reprendre depuis les VM actuelles ?
- Le nombre et la taille des disques.
- Où tourne le poste de contrôle (Terraform, Ansible) ?
- Quelle VM héberge le registre d'images ?
- Redmine reste-t-il, ou les tickets de GitLab suffisent-ils ?
- Le cloud local est-il public ou privé ?
