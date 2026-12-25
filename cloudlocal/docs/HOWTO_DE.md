# HOWTO der lokalen Cloud

[Français](HOWTO_FR.md) · [English](HOWTO_EN.md) · **Deutsch** · [Español](HOWTO_ES.md)

[Erste Schritte](GETTING_STARTED_DE.md) · [FAQ](FAQ_DE.md)

> Abläufe aus dem Code, noch nicht auf einem Server erprobt. Die Befehle `start.sh` erhalten je nach Modell `vm` oder `lxc`.

## Verbinden

| Maschine | Interne Adresse | | Maschine | Interne Adresse |
|---|---|---|---|---|
| dev | `.5` | | project | `.12` |
| test | `.6` | | storage | `.13` |
| database | `.7` | | logs | `.14` |
| ci | `.8` | | portal | `.15` |
| git | `.9` | | apps | `.16` |
| quality | `.10` | | lab | `.20` |
| monitoring | `.11` | | router | `.254` |

Das Netz ist `192.168.47.0/24`. Der Zugang führt über den Router:

```sh
ssh -J dev@<Router> dev@192.168.47.5
```

Für VS Code (Remote - SSH) in `~/.ssh/config` eintragen:

```
Host cloud-dev
    HostName 192.168.47.5
    User dev
    ProxyJump dev@<Router>
```

## Webdienste und Konten

| Adresse | Dienst | Konto | Passwort |
|---|---|---|---|
| `:8000` | Statusseite | keines | |
| `:8001` | Ihre Anwendungen | je nach Anwendung | |
| `:8080` | Jenkins | anzulegen | `/var/lib/jenkins/secrets/initialAdminPassword` auf `ci` |
| `:8081` | GitLab | `root` | `vault_gitlab_root_password` |
| `:9000` | SonarQube | `admin` | `vault_sonar_admin_password` |
| `:3000` | Grafana | `admin` | `vault_grafana_admin_password` |
| `:9090` | Prometheus | keines | |
| `:3001` | Redmine | `admin` | `vault_redmine_admin_password` |
| `:8088` | OpenMediaVault | `admin` | `vault_omv_admin_password` |

Jede Adresse verwendet die des Routers: `http://<Router>:8080`. Passwörter auf dem Steuerrechner anzeigen:

```sh
ansible-vault view --vault-password-file ~/.cloudlocal-vault-pass cloudlocal/ansible/group_vars/all/vault.yml
```

## Für mehrere Architekturen übersetzen

Auf `dev`:

```sh
cmake -S . -B build/arm64 -G Ninja --toolchain /usr/local/share/cloudlocal/aarch64.cmake
cmake --build build/arm64
qemu-aarch64 build/arm64/mein_programm
```

Für 32-Bit-ARM `armhf.cmake` und `qemu-arm` verwenden. Kreuzübersetzte Programme sind statisch gelinkt. Die Catch2-Tests werden nur nativ gebaut.

## Eine Anwendung veröffentlichen

1. Auf `dev` das Image bauen und hochladen (das [Beispiel](../examples/hello-web/Containerfile) eignet sich):
   ```sh
   podman login ci.cloudlocal.lan:5000       # Konto dev, vault_registry_password
   podman build -t ci.cloudlocal.lan:5000/hello-web:1 .
   podman push ci.cloudlocal.lan:5000/hello-web:1
   ```
2. Auf dem Steuerrechner in `cloudlocal/ansible/group_vars/all/main.yml` eintragen:
   ```yaml
   applications:
     - name: hello
       image: ci.cloudlocal.lan:5000/hello-web:1
       port: 8000
       env:
         GREETING: hallo
         DB_PASSWORD: "{{ vault_db_apps_password }}"
   ```
3. `./cloudlocal/start.sh vm step9` ausführen, dann `http://<Router>:8001/hello/` öffnen.

Schreiben Sie nie ein Passwort im Klartext in `main.yml`: git verfolgt diese Datei. Verwenden Sie eine Variable `vault_...`.

Statische Seiten: nach `/srv/apps/static/<Site>/` auf `apps` kopieren.

## Maschinen ändern

| Bedarf | Datei in `cloudlocal/ansible/group_vars/all/` | Danach |
|---|---|---|
| Paket hinzufügen | `packages.yml` | `start.sh vm step5` (oder der betreffende Schritt) |
| Speicher, Prozessoren, Platte ändern | `vm_types.yml` | `start.sh vm` |
| Container-Version ändern | `main.yml`, Abschnitt `images` | der Schritt des Dienstes |
| Port weiterleiten | `main.yml`, `web_forwards` | `start.sh vm step4` |

Eine Platte lässt sich vergrößern, nicht verkleinern.

## Sichern und wiederherstellen

Proxmox Backup Server muss auf der zweiten Maschine laufen. Auf dem Proxmox-Server:

```sh
PBS_SERVER=<Adresse> PBS_PASSWORD=<Passwort> PBS_FINGERPRINT=<Fingerabdruck> \
  ./cloudlocal/proxmox/06-configure-backup.sh
./cloudlocal/proxmox/06-restore-test.sh 1005          # eine VM
./cloudlocal-lxc/proxmox/06-restore-test-ct.sh 1005   # ein Container
```

Die Kennung eines Gastes ist `1000` plus das letzte Byte seiner Adresse. Sichern Sie außerhalb der Cloud auch `~/.cloudlocal-vault-pass`, `vault.yml`, `terraform.tfvars` und `terraform.tfstate`.

## Überwachen und Protokolle lesen

- Warnungen: `http://<Router>:9090/alerts` (ohne Benachrichtigung).
- Zentrale Protokolle: auf `logs`, `/var/log/remote/<Maschine>/`.
- Ein Dienst im Container: `systemctl status sonarqube`, `journalctl -u sonarqube`.

## Von einer Maschine zur anderen verbinden

Schritt 9 (`./cloudlocal/start.sh <vm|lxc> step9`) richtet zwei SSH-Zugänge ohne Passwort ein:

| Von | Benutzer | Nach |
|---|---|---|
| `dev` | Ihr Konto | `test`, `apps` |
| `ci` | `jenkins` | `test`, `apps` |

Auf `dev` genügt `ssh test`. Jeder private Schlüssel bleibt auf seiner Maschine und wird nur von deren Adresse angenommen. Um die Zugänge zu ändern, bearbeiten Sie `ssh_trust` in `cloudlocal/ansible/group_vars/all/main.yml` und führen Schritt 9 erneut aus. Das Entfernen eines Eintrags löscht keinen installierten Schlüssel: Entfernen Sie ihn auf dem Ziel aus `~/.ssh/authorized_keys`.
