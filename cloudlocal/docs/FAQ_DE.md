# FAQ der lokalen Cloud

[Français](FAQ_FR.md) · [English](FAQ_EN.md) · **Deutsch** · [Español](FAQ_ES.md)

[Erste Schritte](GETTING_STARTED_DE.md) · [HOWTO](HOWTO_DE.md)

> Die lokale Cloud lief noch nicht auf einem Server: die Antworten zur Fehlersuche sind Hinweise aus dem Code.

## Auswählen

**VM oder LXC?** Beginnen Sie mit VMs. Container verbrauchen weniger, teilen sich aber den Kernel des Servers, hängen das NAS nicht ein und sind für Podman und GitLab weniger erprobt.

**Kann ich das Modell wechseln?** Ja, aber Sie müssen die Daten sichern, die Gäste löschen und neu bereitstellen.

**Brauche ich zwei Server?** Nicht für den Betrieb. Die zweite Maschine hält die Sicherungen.

**Ist RAID 0 sicher?** Nicht für Daten: fällt eine Platte aus, ist alles verloren. Sichern Sie anderswo.

**Analysiert SonarQube C++?** Die Community-Ausgabe nicht. Nutzen Sie `clang-tidy` und `cppcheck`.

**Gibt es Docker?** Nein, Podman ersetzt es. Die Befehle sind fast gleich.

## Passwörter

**Wo sind sie?** In `vault.yml`, verschlüsselt. Siehe [HOWTO](HOWTO_DE.md#webdienste-und-konten).

**Ich habe `~/.cloudlocal-vault-pass` verloren.** Die Geheimnisse sind nicht mehr lesbar. Sie müssen neu erzeugt und Dienst für Dienst geändert werden.

**`vault_db_apps_password` ist nicht definiert.** Ihre `vault.yml` ist älter als der Server `apps`. Ergänzen Sie die Variable mit `ansible-vault edit`.

## Fehlersuche

| Symptom | Hinweis |
|---|---|
| Terraform antwortet `401` | Token falsch in `terraform.tfvars` übernommen |
| Terraform findet die Vorlage 9000 nicht | `02-create-template.sh` erneut ausführen |
| Ansible erreicht keine interne Maschine | Routeradresse und `ssh dev@<Router>` prüfen |
| `apt` scheitert auf einer internen Maschine | der Router ist nicht eingerichtet: `step4` ausführen |
| SonarQube startet ständig neu | Modell `lxc`: `02-download-ct-template.sh` ausführen, das `vm.max_map_count` auf dem Server setzt |
| Ein Containerdienst startet langsam | der erste Start lädt das Image; siehe `journalctl -u <Dienst>` |
| Eine Anwendung antwortet `502` | der Dienst `app-<Name>` steht oder sein `port` ist falsch |
| Einer Anwendung fehlen Links oder Stile | sie muss unter `/<Name>/` funktionieren |
| GitLab-Links öffnen sich nicht | GitLab meldet `git.cloudlocal.lan`, außerhalb der Cloud unbekannt |
| `terraform destroy` bricht ab | die Maschine `storage` ist absichtlich geschützt: erst sichern, dann `prevent_destroy` entfernen |

## Bekannte Grenzen

- Webdienste nutzen HTTP ohne TLS, außer der Image-Registry.
- Protokolle sind im internen Netz unverschlüsselt.
- Keine Hochverfügbarkeit: steht der Server, steht alles.
