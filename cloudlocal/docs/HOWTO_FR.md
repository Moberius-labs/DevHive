# HOWTO du cloud local

**Français** · [English](HOWTO_EN.md) · [Deutsch](HOWTO_DE.md) · [Español](HOWTO_ES.md)

[Démarrage](GETTING_STARTED_FR.md) · [FAQ](FAQ_FR.md)

> Procédures tirées du code, pas encore essayées sur un serveur. Les commandes `start.sh` prennent `vm` ou `lxc` selon votre modèle.

## Se connecter

| Machine | Adresse interne | | Machine | Adresse interne |
|---|---|---|---|---|
| dev | `.5` | | project | `.12` |
| test | `.6` | | storage | `.13` |
| database | `.7` | | logs | `.14` |
| ci | `.8` | | portal | `.15` |
| git | `.9` | | apps | `.16` |
| quality | `.10` | | lab | `.20` |
| monitoring | `.11` | | router | `.254` |

Le réseau est `192.168.47.0/24`. On passe par le routeur :

```sh
ssh -J dev@<routeur> dev@192.168.47.5
```

Pour VS Code (Remote - SSH), ajoutez à `~/.ssh/config` :

```
Host cloud-dev
    HostName 192.168.47.5
    User dev
    ProxyJump dev@<routeur>
```

## Services web et comptes

| Adresse | Service | Compte | Mot de passe |
|---|---|---|---|
| `:8000` | page d'état | aucun | |
| `:8001` | vos applications | selon l'application | |
| `:8080` | Jenkins | à créer | `/var/lib/jenkins/secrets/initialAdminPassword` sur `ci` |
| `:8081` | GitLab | `root` | `vault_gitlab_root_password` |
| `:9000` | SonarQube | `admin` | `vault_sonar_admin_password` |
| `:3000` | Grafana | `admin` | `vault_grafana_admin_password` |
| `:9090` | Prometheus | aucun | |
| `:3001` | Redmine | `admin` | `vault_redmine_admin_password` |
| `:8088` | OpenMediaVault | `admin` | `vault_omv_admin_password` |

Les adresses se composent avec celle du routeur : `http://<routeur>:8080`. Lire les mots de passe, sur le poste de contrôle :

```sh
ansible-vault view --vault-password-file ~/.cloudlocal-vault-pass cloudlocal/ansible/group_vars/all/vault.yml
```

## Compiler pour plusieurs architectures

Sur `dev` :

```sh
cmake -S . -B build/arm64 -G Ninja --toolchain /usr/local/share/cloudlocal/aarch64.cmake
cmake --build build/arm64
qemu-aarch64 build/arm64/mon_programme
```

Pour ARM 32, utilisez `armhf.cmake` et `qemu-arm`. Les binaires croisés sont liés statiquement. Les tests Catch2 ne sont compilés qu'en natif.

## Publier une application

1. Sur `dev`, construisez et publiez l'image (l'[exemple](../examples/hello-web/Containerfile) convient) :
   ```sh
   podman login ci.cloudlocal.lan:5000       # compte dev, vault_registry_password
   podman build -t ci.cloudlocal.lan:5000/hello-web:1 .
   podman push ci.cloudlocal.lan:5000/hello-web:1
   ```
2. Sur le poste de contrôle, déclarez-la dans `cloudlocal/ansible/group_vars/all/main.yml` :
   ```yaml
   applications:
     - name: hello
       image: ci.cloudlocal.lan:5000/hello-web:1
       port: 8000
       env:
         GREETING: bonjour
         DB_PASSWORD: "{{ vault_db_apps_password }}"
   ```
3. Lancez `./cloudlocal/start.sh vm step9`, puis ouvrez `http://<routeur>:8001/hello/`.

N'écrivez jamais un mot de passe en clair dans `main.yml` : ce fichier est suivi par git. Reprenez une variable `vault_...`.

Pages statiques : copiez-les dans `/srv/apps/static/<site>/` sur `apps`.

## Modifier les machines

| Besoin | Fichier dans `cloudlocal/ansible/group_vars/all/` | Puis |
|---|---|---|
| Ajouter un paquet | `packages.yml` | `start.sh vm step5` (ou l'étape concernée) |
| Changer mémoire, processeurs, disque | `vm_types.yml` | `start.sh vm` |
| Changer la version d'un conteneur | `main.yml`, section `images` | l'étape du service |
| Rediriger un port | `main.yml`, `web_forwards` | `start.sh vm step4` |

Un disque peut être agrandi, pas réduit.

## Sauvegarder et restaurer

Proxmox Backup Server doit tourner sur la seconde machine. Sur le serveur Proxmox :

```sh
PBS_SERVER=<adresse> PBS_PASSWORD=<mot de passe> PBS_FINGERPRINT=<empreinte> \
  ./cloudlocal/proxmox/06-configure-backup.sh
./cloudlocal/proxmox/06-restore-test.sh 1005          # une VM
./cloudlocal-lxc/proxmox/06-restore-test-ct.sh 1005   # un conteneur
```

L'identifiant d'une machine est `1000` plus le dernier octet de son adresse. Sauvegardez aussi, hors du cloud, `~/.cloudlocal-vault-pass`, `vault.yml`, `terraform.tfvars` et `terraform.tfstate`.

## Surveiller et lire les journaux

- Alertes : `http://<routeur>:9090/alerts` (sans notification).
- Journaux centralisés : sur `logs`, `/var/log/remote/<machine>/`.
- Un service en conteneur : `systemctl status sonarqube`, `journalctl -u sonarqube`.

## Se connecter d'une machine à l'autre

Deux accès SSH sans mot de passe sont créés par l'étape 9 (`./cloudlocal/start.sh <vm|lxc> step9`) :

| Depuis | Utilisateur | Vers |
|---|---|---|
| `dev` | votre compte | `test`, `apps` |
| `ci` | `jenkins` | `test`, `apps` |

Depuis `dev`, `ssh test` suffit. Chaque clé privée reste sur sa machine et n'est acceptée que depuis son adresse. Pour changer les accès, modifiez `ssh_trust` dans `cloudlocal/ansible/group_vars/all/main.yml`, puis relancez l'étape 9. Retirer une entrée n'efface pas la clé déjà installée : supprimez-la dans `~/.ssh/authorized_keys` sur la cible.
