![DevHive: Eine vollständige Umgebung für Softwareentwicklung mit Vagrant](docs/banner_DE.svg)

# DevHive

[Français](README_FR.md) · [English](README.md) · **Deutsch** · [Español](README_ES.md)

**DevHive** richtet mit Vagrant, VirtualBox und Debian eine lokale Entwicklungs- und Integrationsumgebung ein. Alle virtuellen Maschinen (VMs) laufen unter Debian 12, außer dem Netzwerkspeicher (NAS), der unter Debian 13 läuft.

## Dokumentation

| Dokument | Inhalt |
|---|---|
| [HOWTO](docs/HOWTO_DE.md) | erste Schritte, Entwicklung, Nutzung des NAS und der Webdienste, Fehlerbehebung |
| [Architektur](docs/ARCHITECTURE_DE.md) | Übersichtsschema, Datenverkehr zwischen den VMs und Weiterleitung der Webdienste |
| [Ausführliche Beschreibung](docs/DETAILS_DE.md) | Maschinen, Speicher, Netzwerk und Skripte |
| [Pakete von DevC und SrvTest](docs/PACKAGES_DE.md) | installierte Pakete, nach Typ und Priorität geordnet |
| [Inventar des Repositorys](docs/REPOSITORY_INVENTORY_DE.md) | Verzeichnisstruktur, Ansible-Rollen und Eigenschaften der VMs |

Um [VS Code mit einer VM zu verbinden](docs/HOWTO_DE.md#vs-code-vom-host-aus-verwenden), führen Sie auf dem Host `./script_install/vscode_setup.sh --open` aus.

Um **die Startseite der Server zu öffnen**, führen Sie `vagrant up SrvRouter SrvWeb` aus und rufen Sie dann `http://localhost:8000` oder `http://192.168.47.15` auf.

## Architektur

[![Architektur von DevHive](docs/architecture_DE.svg)](docs/architecture_DE.svg)

Klicken Sie auf das Bild, um es zu vergrößern. Datenverkehr und Ports sind in [docs/ARCHITECTURE_DE.md](docs/ARCHITECTURE_DE.md) ausführlich beschrieben.

Vagrant und Ansible konfigurieren jede VM in vier Schritten.

1. Vagrant erstellt die virtuelle Maschine.
2. Ein Startskript installiert Ansible und `python3-apt`.
3. Vagrant führt mit `ansible_local` das [Haupt-Playbook](ansible/playbooks/site.yml) in der VM als Benutzer `root` aus.
4. Ansible wendet die Rolle `common` und danach die Rolle der jeweiligen VM an.

Die Skripte im Verzeichnis [script_install/](script_install/) ermöglichen eine manuelle Installation. Sie sind in [docs/DETAILS_DE.md](docs/DETAILS_DE.md#installationsskripte) beschrieben.

## Maschinen

| VM | Adresse | Ansible-Rolle | RAM | vCPU | Zweck |
|---|---|---|---|---|---|
| DevC | 192.168.47.5 | `devc` | 4 GB | 6 | Entwicklung in C, C++ und Python mit Docker |
| SrvTest | 192.168.47.6 | `test` | 1 GB | 2 | Tests und Analysen mit Docker |
| Srvbdd | 192.168.47.7 | `postgresql` | 512 MB | 2 | PostgreSQL-Datenbank |
| Jenkins | 192.168.47.8 | `jenkins` | 1 GB | 4 | kontinuierliche Integration (Java 21) |
| Gitlab | 192.168.47.9 | `gitlab` | 2,5 GB | 4 | Quellcodeverwaltung |
| SrvSonar | 192.168.47.10 | `sonarqube` | 3 GB | 2 | Codeanalyse mit SonarQube (Port 9000) |
| SrvMonitoring | 192.168.47.11 | `monitoring` | 1 GB | 2 | Überwachung mit Prometheus (Port 9090) und Grafana (Port 3000) |
| SrvProject | 192.168.47.12 | `project` | 1 GB | 2 | Verfolgung von Projekten und Fehlern mit Redmine (Port 3000) |
| SrvNas | 192.168.47.13 | `nas` | 1 GB | 2 | NAS mit OpenMediaVault 8 (Debian 13) und den NFS-Freigaben `dev`, `test` und `data` |
| SrvLog | 192.168.47.14 | `logs` | 512 MB | 1 | zentraler Protokollserver (rsyslog, TCP-Port 514) |
| SrvWeb | 192.168.47.15 | `web` | 512 MB | 1 | Bereitstellung der Startseite der Server |
| SrvRouter | 192.168.47.254 | `router` | 512 MB | 1 | NTP, DHCP, DNS und Routing des privaten Netzwerks |

## Voraussetzungen

Installieren Sie Vagrant (Version 2.4 oder neuer) und VirtualBox (Version 7 oder neuer) auf dem Host-Rechner. Für den Download der Pakete und der VM-Images benötigen Sie einen Internetzugang.

Bevor Sie mehrere VMs gleichzeitig starten, prüfen Sie, ob der Host genügend Arbeitsspeicher, Prozessorkerne und Speicherplatz für das [gewählte Profil](#ressourcen) hat.

## Ressourcen

Wählen Sie ein Profil, das zu den benötigten VMs passt.

| Profil | Zu startende Maschinen | Arbeitsspeicher | Virtuelle Prozessoren |
|---|---|---|---|
| Entwicklung | SrvRouter, SrvLog, SrvNas, SrvWeb und DevC | etwa 6,5 GB | 11 |
| Kontinuierliche Integration | Die fünf VMs des Profils „Entwicklung“ sowie Jenkins, Gitlab und SrvSonar | etwa 13 GB | 21 |
| Vollständig | Alle 12 VMs | etwa 16,5 GB | 29 |

Diese Zahlen entsprechen den im [`vagrantfile`](vagrantfile) zugewiesenen Ressourcen. Der tatsächliche Bedarf der einzelnen Profile muss noch überprüft werden.

Hat eine VM keinen Auslagerungsspeicher, legt Ansible bei der Installation eine 1 GB große Auslagerungsdatei an. Außerdem konfiguriert Ansible GitLab so, dass es weniger Arbeitsspeicher verbraucht.

Reicht der Arbeitsspeicher einer VM nicht aus, erhöhen Sie den Wert `:ram` im `vagrantfile`. Führen Sie anschließend auf dem Host `vagrant reload <VM>` aus und ersetzen Sie `<VM>` durch den Namen der Maschine.

Die virtuellen Festplatten belegen auf dem Host umso mehr Platz, je voller sie werden. Die Festplatte von `DevC` und die Datenfestplatte des NAS können jeweils bis zu 100 GB groß werden. Für die anderen VMs unter Debian 12 liegt die Grenze bei 20 GB pro Festplatte.

Unter Windows können Sie [die virtuellen Festplatten auf einem anderen Laufwerk als `C:` speichern](docs/HOWTO_DE.md#laufwerk-unter-windows-wählen-und-arbeitsspeicher-von-wsl-begrenzen).

## Erste Schritte

Wechseln Sie auf dem Host in das Stammverzeichnis des Repositorys. Installieren Sie die Erweiterung `vagrant-hostsupdater`, prüfen Sie die Konfiguration und starten Sie dann die VMs des Profils „Entwicklung“ in der angegebenen Reihenfolge.

```sh
vagrant plugin install vagrant-hostsupdater
vagrant validate
vagrant up SrvRouter
vagrant up SrvLog
vagrant up SrvNas
vagrant up SrvWeb
vagrant up DevC
vagrant ssh DevC
```

Der Befehl `vagrant ssh DevC` öffnet eine Sitzung auf `DevC`. Mit `exit` kehren Sie zum Terminal des Hosts zurück.

Ohne Argument startet `vagrant up` alle 12 VMs. Um nur die Konfiguration von `DevC` zu aktualisieren, führen Sie auf dem Host die beiden folgenden Befehle aus. Der erste synchronisiert die Dateien des Repositorys, der zweite startet Ansible in der VM.

```sh
vagrant rsync DevC && vagrant provision DevC
```

Das Verzeichnis [ansible/](ansible/) enthält die Ansible-Konfiguration. Die Rollen befinden sich in [ansible/playbooks/roles/](ansible/playbooks/roles/).

## Speicher auf dem NAS

Die VMs binden die Freigaben des NAS beim ersten Zugriff ein.

| VM | Lokales Verzeichnis | Freigabe |
|---|---|---|
| DevC | `/home/vagrant/Devel` | `dev` |
| SrvTest | `/home/vagrant/Devel` | `test` |
| Alle VMs außer SrvNas | `/mnt/nas` | `data` |

Starten Sie das NAS mit `vagrant up SrvNas`, bevor Sie diese Verzeichnisse verwenden. Die Weboberfläche erreichen Sie unter `http://192.168.47.13`. Melden Sie sich mit dem Konto `admin` und dem Anfangspasswort `openmediavault` an. **Ändern Sie dieses Passwort bei der ersten Anmeldung.**

**Sichern Sie Ihre Daten, bevor Sie `vagrant destroy SrvNas` ausführen.** Dieser Befehl löscht auch die Datenfestplatte des NAS.

## Protokolle, Uhrzeit und Netzwerk

- **Protokolle** — `SrvLog` sammelt die Protokolle der anderen VMs in `/var/log/remote/<Maschine>/<Programm>.log` und bewahrt sie 14 Tage auf. Ist `SrvLog` nicht erreichbar, hält jede VM bis zu 200 MB Protokolle für den späteren Versand vor.
- **Uhrzeit** — `SrvRouter` stellt den anderen VMs mit chrony die Uhrzeit bereit. Bei Bedarf springen die Zeitserver von Debian ein.
- **DHCP und DNS** — `SrvRouter` weist jeder neuen Maschine im privaten Netzwerk eine Adresse zwischen `192.168.47.100` und `192.168.47.200` zu. Außerdem löst er die Namen der VMs auf.
- **Routing** — Maschinen, die dem privaten Netzwerk hinzugefügt werden, erreichen das Internet über `SrvRouter` (NAT). Die von Vagrant verwalteten VMs behalten ihre feste Adresse und nutzen den Router erst, nachdem Sie `route_via_router.sh` ausgeführt haben.

Führen Sie auf dem Host `VBoxManage list dhcpservers` aus, um zu prüfen, ob der DHCP-Server von VirtualBox im privaten Netzwerk deaktiviert ist. Nur `SrvRouter` darf dort IP-Adressen per DHCP vergeben.

## Inventar und Routing

Öffnen Sie auf dem Host ein Terminal im Stammverzeichnis des Repositorys. Verwenden Sie unter Windows WSL oder Git Bash. Wählen Sie den passenden Befehl.

```sh
# Inventar der VMs erstellen und Protokollversand an SrvLog einrichten
./script_install/inventory_vms.sh

# Inventar speichern, ohne die Protokollkonfiguration zu ändern
./script_install/inventory_vms.sh --inventory-only --csv inventar.csv

# Internetverkehr der VMs über SrvRouter leiten
./script_install/route_via_router.sh

# Direkten Internetzugang für DevC wiederherstellen
./script_install/route_via_router.sh --undo DevC
```

Lassen Sie `SrvRouter` nach dem Aktivieren des Routings eingeschaltet, damit die betroffenen VMs ihren Internetzugang behalten. DNS-Anfragen und SSH-Verbindungen laufen weiterhin über die NAT-Schnittstelle von Vagrant.

## Zugriff auf die Webdienste

Die folgenden Adressen funktionieren nur auf dem Host. Um einen Dienst zu erreichen, starten Sie `SrvRouter` und die VM, die den Dienst bereitstellt. Wenn Sie die Weiterleitungsregeln in der Liste `WEB_FORWARDS` des `vagrantfile` ändern, führen Sie `vagrant reload --provision SrvRouter` aus.

| Adresse auf dem Host | Dienst |
|---|---|
| `http://localhost:8080` | Jenkins |
| `http://localhost:8081` | GitLab |
| `http://localhost:9000` | SonarQube |
| `http://localhost:3000` | Grafana |
| `http://localhost:9090` | Prometheus |
| `http://localhost:3001` | Redmine |
| `http://localhost:8088` | OpenMediaVault |
| `http://localhost:8000` | Startseite der Server |

## Entwicklung und Tests

Die C++-Tests verwenden Catch2 v2 (Debian-Paket `catch2`). Um ein CMake-Projekt zu kompilieren und seine Tests zu starten, führen Sie die folgenden Befehle im Stammverzeichnis des Projekts aus.

```sh
cmake -S . -B build
cmake --build build
cd build && ctest --output-on-failure
```

`DevC` bietet Valgrind sowie die Werkzeuge AddressSanitizer und UndefinedBehaviorSanitizer von GCC und Clang. Das folgende Skript aktiviert die beiden letztgenannten Werkzeuge beim Kompilieren.

```sh
envdev-sanitize-build /chemin/source /chemin/build
```

## Sicherheit und Einschränkungen

Das Repository enthält keine produktiven Zugangsdaten. Ersetzen Sie vor jeder Nutzung außerhalb eines vertrauenswürdigen lokalen Netzwerks die Standardpasswörter und prüfen Sie, welche Dienste im Netzwerk erreichbar sind.

Die private Docker-Registry (`install_srvregistry.sh`) ist nicht Teil der Ansible-Konfiguration.
