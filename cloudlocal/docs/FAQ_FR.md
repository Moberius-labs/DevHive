# FAQ du cloud local

**Français** · [English](FAQ_EN.md) · [Deutsch](FAQ_DE.md) · [Español](FAQ_ES.md)

[Démarrage](GETTING_STARTED_FR.md) · [HOWTO](HOWTO_FR.md)

> Le cloud local n'a pas encore tourné sur un serveur : les réponses de dépannage sont des pistes tirées du code.

## Choisir

**VM ou LXC ?** Commencez par les VM. Les conteneurs consomment moins, mais partagent le noyau du serveur, ne montent pas le NAS et sont moins éprouvés pour Podman et GitLab.

**Puis-je changer de modèle ?** Oui, mais il faut sauvegarder les données, détruire les machines, puis redéployer.

**Faut-il deux serveurs ?** Non pour fonctionner. La seconde machine sert aux sauvegardes.

**Le RAID 0 est-il prudent ?** Non pour les données : la panne d'un disque fait tout perdre. Sauvegardez ailleurs.

**SonarQube analyse-t-il le C++ ?** Pas l'édition Community. Utilisez `clang-tidy` et `cppcheck`.

**Docker est-il disponible ?** Non, Podman le remplace. Les commandes sont presque les mêmes.

## Mots de passe

**Où sont-ils ?** Dans `vault.yml`, chiffré. Voir le [HOWTO](HOWTO_FR.md#services-web-et-comptes).

**J'ai perdu `~/.cloudlocal-vault-pass`.** Les secrets ne peuvent plus être lus. Il faut les régénérer et les changer service par service.

**`vault_db_apps_password` est indéfini.** Votre `vault.yml` date d'avant le serveur `apps`. Ajoutez la variable avec `ansible-vault edit`.

## Dépannage

| Symptôme | Piste |
|---|---|
| Terraform répond `401` | jeton mal recopié dans `terraform.tfvars` |
| Terraform ne trouve pas le modèle 9000 | relancez `02-create-template.sh` |
| Ansible ne joint aucune machine interne | vérifiez l'adresse du routeur et `ssh dev@<routeur>` |
| `apt` échoue sur une machine interne | le routeur n'est pas configuré : lancez l'étape `step4` |
| SonarQube redémarre en boucle | modèle `lxc` : lancez `02-download-ct-template.sh`, qui règle `vm.max_map_count` sur le serveur |
| Un service en conteneur tarde | le premier démarrage télécharge l'image ; voir `journalctl -u <service>` |
| Une application répond `502` | le service `app-<nom>` est arrêté ou son `port` est faux |
| Une application perd ses liens ou ses styles | elle doit fonctionner sous `/<nom>/` |
| Les liens de GitLab ne s'ouvrent pas | GitLab annonce `git.cloudlocal.lan`, inconnu hors du cloud |
| `terraform destroy` refuse de finir | la machine `storage` est protégée, à dessein : sauvegardez avant de lever `prevent_destroy` |

## Limites à connaître

- Services web en HTTP, sans TLS, sauf le registre d'images.
- Journaux sans chiffrement sur le réseau interne.
- Pas de haute disponibilité : si le serveur s'arrête, tout s'arrête.
