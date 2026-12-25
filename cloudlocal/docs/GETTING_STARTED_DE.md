# Erste Schritte mit der lokalen Cloud

[Français](GETTING_STARTED_FR.md) · [English](GETTING_STARTED_EN.md) · **Deutsch** · [Español](GETTING_STARTED_ES.md)

[HOWTO](HOWTO_DE.md) · [FAQ](FAQ_DE.md)

> Diese Schritte stammen aus dem Code und **wurden noch nicht auf einem Proxmox-Server ausgeführt**. Die Ergebnisse können abweichen.

## Voraussetzungen

- Ein Intel-Server mit installiertem **Proxmox VE** und Internetzugang.
- Ein Linux-Steuerrechner mit `git`, `python3`, Ansible, Terraform 1.9 oder neuer und einem SSH-Schlüssel (`ssh-keygen -t ed25519`).
- Eine freie IP-Adresse in Ihrem Netz für den Router der Cloud.
- Arbeitsspeicher: rund 26,5 GB für alle Gäste, ohne Proxmox.

## 1. Modell wählen

| Modell | Inhalt | Wählen, wenn |
|---|---|---|
| `vm` | 14 virtuelle Maschinen | Sie beginnen: es ist am berechenbarsten |
| `lxc` | 11 Container und 3 VMs | der Speicher knapp ist |

Es kann immer nur ein Modell bereitgestellt sein.

## 2. Proxmox-Server vorbereiten

Ohne Proxmox-Abonnement zuerst das Repository „No-Subscription“ aktivieren und „Enterprise“ deaktivieren (Weboberfläche: Server → Updates → Repositories), sonst scheitert `apt-get`.

Auf dem Server, als `root`:

```sh
# falls git fehlt: apt-get update && apt-get install -y git
git clone https://github.com/Moberius-labs/DevHive.git && cd DevHive
./cloudlocal/proxmox/01-prepare-host.sh
./cloudlocal/proxmox/02-create-template.sh
```

**Erwartetes Ergebnis:** ein API-Token, das **nur einmal** angezeigt wird (notieren), danach `Template 9000 is ready.`

Für das Modell `lxc` zusätzlich:

```sh
./cloudlocal-lxc/proxmox/02-download-ct-template.sh
```

Notieren Sie die ausgegebene Zeile `ct_template_file_id`.

## 3. Steuerrechner einrichten

```sh
git clone https://github.com/Moberius-labs/DevHive.git && cd DevHive
cd cloudlocal/terraform          # oder cloudlocal-lxc/terraform
cp terraform.tfvars.example terraform.tfvars
```

Füllen Sie `terraform.tfvars` aus:

| Variable | Wert |
|---|---|
| `endpoint` | `https://<Proxmox-Adresse>:8006/` |
| `api_token` | das Token aus Schritt 2 |
| `node_name` | der Name des Proxmox-Servers |
| `router_external_address` | die freie Adresse mit Präfix (`192.168.1.50/24`) |
| `external_gateway` | das Gateway Ihres Netzes |
| `ssh_public_key` | der Inhalt von `~/.ssh/id_ed25519.pub` |
| `ct_template_file_id` | nur Modell `lxc` |

## 4. Bereitstellen

Im Wurzelverzeichnis des Repositorys:

```sh
./cloudlocal/start.sh vm         # oder: lxc
```

Terraform zeigt, was erstellt wird: antworten Sie `yes`. Bestätigen Sie beim ersten Verbinden den SSH-Schlüssel des Routers. Die vollständige Installation dauert lange.

**Sichern Sie `~/.cloudlocal-vault-pass`**: ohne diese Datei sind die erzeugten Passwörter nicht lesbar.

Bricht der Vorgang mit einem Fehler ab, beheben Sie die Ursache und starten Sie denselben Befehl erneut.

## 5. Prüfen

```sh
ssh -J dev@<Router> dev@192.168.47.5      # Entwicklungsrechner
```

Öffnen Sie `http://<Router>:8000/de.html`: die Statusseite sollte die Server als online zeigen.

## 6. Erstes Programm

Auf dem Entwicklungsrechner:

```sh
git clone https://github.com/Moberius-labs/DevHive.git
cd DevHive/cloudlocal/examples/hello-cross
./build.sh native && ./build.sh aarch64 && ./build.sh armhf
```

**Erwartetes Ergebnis:** alle drei Builds und ihre Tests sind erfolgreich.

Weiter: [HOWTO](HOWTO_DE.md).
