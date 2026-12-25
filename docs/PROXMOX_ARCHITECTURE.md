# DevHive sur Proxmox VE

## Objet

Cette branche transpose l’infrastructure de DevHive vers une infrastructure cloud privée, physique ou locale, basée sur Proxmox VE. Elle reprend la problématique de la branche principale — disposer d’un environnement reproductible pour le développement, l’intégration continue, les tests et l’observabilité — en remplaçant le socle Vagrant/VirtualBox par une plateforme de virtualisation exploitable sur un serveur local ou un cluster privé.

> Statut : architecture et contrat d’implémentation initiale. Cette branche ne prétend pas encore être validée sur un hôte Proxmox réel ; les rôles Terraform/OpenTofu et Ansible restent à implémenter et à tester.

## Architecture cible

Proxmox VE physique ou cluster privé fournit les VM QEMU DevHive. Les réseaux virtuels séparent l’administration, les services et, si nécessaire, le stockage. Les services sont regroupés en VMs DevC, CI, PostgreSQL, tests, opérations et NAS.

## Principes

- QEMU/VM en premier choix : même noyau et même isolation qu’une machine physique ; LXC pourra être utilisé plus tard pour des services stateless explicitement compatibles.
- Un nœud local est un profil de développement, pas de la haute disponibilité. La HA nécessite au minimum trois nœuds Proxmox correctement dimensionnés et un stockage partagé ou répliqué.
- Séparation des plans : administration Proxmox, services DevHive et stockage doivent pouvoir être séparés par des bridges/VLAN.
- Infrastructure déclarative : OpenTofu/Terraform pour créer les VMs, cloud-init pour le bootstrap, Ansible pour la configuration applicative.
- Secrets hors Git : API token Proxmox, mots de passe et clés SSH via variables d’environnement, SOPS ou Ansible Vault.
- Adressage paramétrable : aucun CIDR ou IP de production ne doit être codé en dur dans les rôles.

## Topologie réseau proposée

| Réseau | Bridge/VLAN | Usage |
|---|---|---|
| Management | vmbr0 | interface Proxmox, SSH et administration |
| Services | vmbr1 | trafic DevHive entre les VMs |
| Stockage | vmbr2 (optionnel) | Ceph, NFS, réplication et sauvegardes |

Le réseau de services doit être isolé du réseau d’administration. Sur une installation mono-hôte, ces bridges peuvent partager une carte physique avec des VLAN taggés ; sur un cluster, prévoir des interfaces et commutateurs redondants.

## Découpage des machines virtuelles

| VM logique | Rôle | Profil de départ | Stockage conseillé |
|---|---|---:|---|
| devc | poste/outillage développeur | 6 vCPU, 8 Go RAM, 100 Go | ZFS/NVMe |
| ci | Jenkins, GitLab Runner, SonarQube | 8 vCPU, 16 Go RAM, 200 Go | SSD/NVMe |
| db | PostgreSQL | 4 vCPU, 8 Go RAM, 150 Go | stockage rapide dédié |
| test | environnements de test | 4 vCPU, 8 Go RAM, 100 Go | ZFS/NVMe |
| ops | monitoring, logs, Web, Router | 4 vCPU, 8 Go RAM, 120 Go | SSD |
| nas | artefacts et sauvegardes | selon volumétrie | ZFS avec snapshots |

Ces chiffres sont un profil de départ, à ajuster après mesure de charge. La base PostgreSQL et les sauvegardes ne doivent pas résider uniquement sur le disque système de Proxmox.

## Contrat d’automatisation

1. OpenTofu/Terraform : connexion à l’API Proxmox, clonage d’un template cloud-init, création des disques, vNIC, CPU, mémoire, tags et ordre de démarrage.
2. cloud-init : utilisateur d’administration, clé SSH, hostname, IP ou DHCP réservé, installation minimale et activation de l’agent QEMU.
3. Ansible : rôles idempotents pour DevC, CI, base de données, tests, observabilité et sauvegarde.
4. CI : lint YAML/HCL, validation Ansible, plan d’infrastructure sans secrets, puis déploiement manuel contrôlé.
5. Sauvegarde : Proxmox Backup Server ou cible NFS/S3 compatible, tests de restauration et rétention documentée.

Les variables d’environnement attendues devront inclure au minimum : PM_API_URL, PM_API_TOKEN_ID, PM_API_TOKEN_SECRET, le nœud cible, le stockage, les bridges et le CIDR des services. Le provider Proxmox précis sera figé dans la prochaine étape après validation de la version de Proxmox VE retenue.

## Profils de déploiement

- local-dev : un seul nœud, stockage ZFS local, snapshots, pas de promesse HA ; adapté au poste ou serveur de développement.
- private-cloud : trois nœuds ou plus, VLAN dédiés, stockage partagé/répliqué, sauvegarde indépendante et migration à chaud après validation.
- ci-isolé : VMs CI et tests sur un pool de ressources séparé, avec quotas pour éviter qu’un build ne consomme la base de données.

## Migration depuis la branche principale

1. Conserver le fonctionnement Vagrant/VirtualBox comme référence de développement portable.
2. Extraire les paramètres spécifiques (IP, mémoire, ports, chemins) dans des variables communes.
3. Construire un template Debian/Ubuntu cloud-init sur Proxmox.
4. Déployer une seule VM devc, puis les services CI et PostgreSQL.
5. Comparer les tests et les ports exposés avec l’environnement principal.
6. Ajouter les snapshots, sauvegardes et procédures de restauration avant toute utilisation durable.

## Critères d’acceptation de cette branche

- La branche est dérivée de main et ne modifie pas la branche principale.
- L’architecture réseau, le placement des services, le stockage et les profils sont documentés.
- Aucun secret réel ni aucune IP d’infrastructure de production n’est versionné.
- Une prochaine PR devra fournir un plan OpenTofu/Terraform, des rôles Ansible et une procédure de test sur un Proxmox disponible.

## Risques à traiter avant production

- capacité CPU/RAM et I/O du serveur physique ;
- disponibilité et corruption du stockage ;
- segmentation réseau et exposition de l’API Proxmox ;
- sauvegarde hors hôte et restauration réellement testée ;
- compatibilité des services DevHive avec une exécution VM/LXC ;
- gestion des mises à jour Proxmox et des templates.

## Prochaine étape

Ajouter dans cette branche un répertoire proxmox/ contenant un fichier de variables d’exemple, un module d’instanciation des VMs et les rôles Ansible associés. Les valeurs réelles (nœud, stockage, VLAN, CIDR et ressources) devront être confirmées à partir de l’hôte Proxmox cible avant le premier déploiement.
