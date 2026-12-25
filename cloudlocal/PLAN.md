# Cloud local : plan de travail

Ébauche du 2026-12-25. Rien n'est encore construit.

## But

Développer au quotidien, et apprendre à monter et montrer l'infrastructure. Tout est géré dans un cloud local.

## Ce qui est repris de DevHive

**Sans Vagrant ni VirtualBox.** Le nouvel environnement reprend les **types de VM**, les **paquets** et les **exigences** définis dans DevHive. Il ne reprend ni les images, ni le `vagrantfile`, ni les scripts qui en dépendent.

## Matériel

- Une ou deux machines, serveurs Intel monoprocesseur multicœur, tour ou rack.
- Visé : au moins 8 cœurs, 64 Go de mémoire, SSD.
- RAID 0 possible.

**RAID 0 : aucune redondance.** La panne d'un seul disque fait perdre tout le volume. Il convient à ce qui se reconstruit (VM créées par Terraform et Ansible, laboratoire). Les données qui ne se reconstruisent pas (dépôts Git, bases, NAS) doivent être sauvegardées sur un autre support, idéalement la deuxième machine (Proxmox Backup Server), avec une restauration essayée.

## Architecture

- Proxmox VE ; Terraform crée les VM à partir de modèles cloud-init ; Ansible les configure.
- Zone **stable** (développement, Git et CI, registre, sauvegardes) et zone **laboratoire** (k3s, essais).
- **Podman remplace Docker partout** : services conteneurisés et environnements de compilation croisée.
- Avec deux nœuds en cluster Corosync : prévoir un QDevice pour le quorum.

## Types de VM

Ressources de départ, reprises de la configuration actuelle.

| Type | Mémoire | vCPU | Contenu |
|---|---|---|---|
| Développement (DevC) | 4 Go | 6 | chaîne C, C++, Python, débogage, analyse, Podman |
| Test (SrvTest) | 1 Go | 2 | tests, analyse, couverture, Podman |
| Base de données | 512 Mo | 2 | PostgreSQL : `dev`, `test`, `prod`, `sonar` |
| Intégration continue | 1 Go | 4 | Jenkins, Java 21 |
| Code source | 2,5 Go | 4 | GitLab CE |
| Qualité | 3 Go | 2 | SonarQube et sa base |
| Supervision | 1 Go | 2 | Prometheus, Grafana |
| Suivi de projet | 1 Go | 2 | Redmine et sa base |
| Stockage | 1 Go | 2 | NAS OpenMediaVault, partages NFS `dev`, `test`, `data` |
| Journaux | 512 Mo | 1 | rsyslog central, rétention 14 jours |
| Portail | 512 Mo | 1 | page d'état des serveurs en 4 langues |
| Routeur | 512 Mo | 1 | DHCP, DNS, NTP, NAT |

## Paquets

Les rôles Ansible actuels (`common`, `devc`, `test` et les rôles serveurs) et `docs/PACKAGES.md` servent de référence, environnement Python `~/.venv/envdev` compris. Les paquets Docker sont remplacés par Podman. Un registre d'images privé s'y ajoute.

## Exigences

- Système : **Debian 13 sur toutes les VM**, à partir d'un seul modèle.
- Chaque VM : journaux envoyés au serveur central, heure fournie par le routeur, partage NAS monté à la demande (facultatif, pour qu'un poste de développement fonctionne seul).
- Le NAS ne formate qu'un disque vierge et identifié ; ses données survivent à la reconstruction de la VM.
- Services web accessibles depuis le réseau de l'utilisateur, à travers le routeur.
- Aucun secret dans le dépôt, aucun mot de passe par défaut conservé.
- Documentation en français, anglais, allemand et espagnol : à confirmer pour le nouvel environnement.

## Passage de Docker à Podman

- Concernés : développement, test, qualité, supervision, suivi de projet et registre.
- Le rôle `docker` et le dépôt APT de Docker disparaissent.
- Les fichiers Compose (SonarQube, Prometheus et Grafana, Redmine, registre) deviennent des unités systemd **Quadlet**, pour que les services redémarrent avec la VM.
- Quadlet demande Podman 4.4 ou plus récent : Debian 13 fournit la 5.4.
- Les conteneurs sans privilèges (*rootless*) remplacent le groupe `docker`. SonarQube demande toujours `vm.max_map_count=262144` sur la VM.
- k3s n'est pas concerné : il utilise containerd.

## Effets de Debian 13

Vérifié le 2026-12-25 dans l'index Debian : les 74 paquets Debian cités par les rôles actuels existent dans Debian 13. Les autres viennent de dépôts tiers (GitLab, Jenkins, OpenMediaVault, Temurin, Docker).

- **Catch2 passe de la v2 à la v3** (3.7) : `#include <catch2/catch.hpp>` et l'édition de liens des projets de test sont à adapter.
- Autres versions : PostgreSQL 17, Python 3.13, Clang 19, CMake 3.31, Valgrind 3.24.
- Java 21 est fourni par Debian (`openjdk-21-jre`) : le dépôt Temurin n'est plus nécessaire.
- À vérifier : les dépôts GitLab et Jenkins pour Debian 13, et l'installation des paquets Python.

## Étapes

1. Un nœud Proxmox et un modèle de VM.
2. VM de développement par Terraform et Ansible, avec les paquets définis.
3. Registre d'images et cache APT ; puis les autres types de VM.
4. Git, CI et compilation croisée.
5. k3s dans le laboratoire.
6. Deuxième machine : sauvegarde et restauration.

## À préciser

- Les cibles de compilation croisée (ARM, embarqué, Windows…).
- Des données sont-elles à reprendre depuis les VM actuelles ?
- Le nombre et la taille des disques.
