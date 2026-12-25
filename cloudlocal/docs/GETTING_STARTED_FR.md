# Démarrage du cloud local

**Français** · [English](GETTING_STARTED_EN.md) · [Deutsch](GETTING_STARTED_DE.md) · [Español](GETTING_STARTED_ES.md)

[HOWTO](HOWTO_FR.md) · [FAQ](FAQ_FR.md)

> Ces étapes sont tirées du code et **n'ont pas encore été exécutées sur un serveur Proxmox**. Les résultats attendus peuvent différer.

## Ce qu'il vous faut

- Un serveur Intel avec **Proxmox VE** installé et un accès à Internet.
- Un poste de contrôle Linux avec `git`, `python3`, Ansible, Terraform 1.9 ou plus et une clé SSH (`ssh-keygen -t ed25519`).
- Une adresse IP libre sur votre réseau pour le routeur du cloud.
- De la mémoire : environ 26,5 Go pour toutes les machines, hors Proxmox.

## 1. Choisir le modèle

| Modèle | Contenu | À choisir si |
|---|---|---|
| `vm` | 14 machines virtuelles | vous débutez : c'est le plus prévisible |
| `lxc` | 11 conteneurs et 3 VM | la mémoire manque |

Un seul modèle peut être déployé à la fois.

## 2. Préparer le serveur Proxmox

Sans abonnement Proxmox, activez d'abord le dépôt « No-Subscription » et désactivez le dépôt « Enterprise » (interface web : serveur → Updates → Repositories), sinon `apt-get` échoue.

Sur le serveur, en `root` :

```sh
# installez git s'il manque : apt-get update && apt-get install -y git
git clone https://github.com/Moberius-labs/DevHive.git && cd DevHive
./cloudlocal/proxmox/01-prepare-host.sh
./cloudlocal/proxmox/02-create-template.sh
```

**Résultat attendu :** un jeton d'API affiché **une seule fois** (notez-le), puis `Template 9000 is ready.`

Pour le modèle `lxc`, ajoutez :

```sh
./cloudlocal-lxc/proxmox/02-download-ct-template.sh
```

Notez la ligne `ct_template_file_id` qu'il affiche.

## 3. Régler le poste de contrôle

```sh
git clone https://github.com/Moberius-labs/DevHive.git && cd DevHive
cd cloudlocal/terraform          # ou cloudlocal-lxc/terraform
cp terraform.tfvars.example terraform.tfvars
```

Remplissez `terraform.tfvars` :

| Variable | Valeur |
|---|---|
| `endpoint` | `https://<adresse de Proxmox>:8006/` |
| `api_token` | le jeton noté à l'étape 2 |
| `node_name` | le nom du serveur Proxmox |
| `router_external_address` | l'adresse libre, avec son préfixe (`192.168.1.50/24`) |
| `external_gateway` | la passerelle de votre réseau |
| `ssh_public_key` | le contenu de `~/.ssh/id_ed25519.pub` |
| `ct_template_file_id` | modèle `lxc` seulement |

## 4. Déployer

Depuis la racine du dépôt :

```sh
./cloudlocal/start.sh vm         # ou : lxc
```

Terraform affiche ce qu'il va créer : répondez `yes`. Acceptez la clé SSH du routeur à la première connexion. L'installation complète est longue.

**Sauvegardez `~/.cloudlocal-vault-pass`** : sans ce fichier, les mots de passe générés sont illisibles.

En cas d'arrêt sur une erreur, relancez la même commande après correction.

## 5. Vérifier

```sh
ssh -J dev@<routeur> dev@192.168.47.5      # poste de développement
```

Ouvrez `http://<routeur>:8000` : la page d'état doit montrer les serveurs en ligne.

## 6. Premier programme

Sur le poste de développement :

```sh
git clone https://github.com/Moberius-labs/DevHive.git
cd DevHive/cloudlocal/examples/hello-cross
./build.sh native && ./build.sh aarch64 && ./build.sh armhf
```

**Résultat attendu :** les trois compilations et leurs tests réussissent.

Ensuite : [HOWTO](HOWTO_FR.md).
