![DevHive: Eine vollständige Umgebung für Softwareentwicklung mit Vagrant](banner_DE.svg)

# DevHive

[Français](DETAILS_FR.md) · [English](DETAILS_EN.md) · **Deutsch** · [Español](DETAILS_ES.md)

[Haupt-README](https://github.com/Moberius-labs/DevHive/blob/main/README_DE.md) · **[HOWTO](HOWTO_DE.md)** · [Inventar des Repositorys](REPOSITORY_INVENTORY_DE.md)

**DevHive** ist eine lokale Entwicklungs- und Integrationsumgebung auf Basis von Vagrant, VirtualBox und Debian. Alle virtuellen Maschinen (VMs) laufen unter Debian 12, außer dem Netzwerkspeicher (NAS), der unter Debian 13 läuft.

## Architektur

Vagrant und Ansible konfigurieren jede VM in vier Schritten.

1. Vagrant erstellt die virtuelle Maschine.
2. Ein Bootstrap-Skript installiert Ansible und `python3-apt`.
3. Vagrant verwendet `ansible_local`, um das [Haupt-Playbook](https://github.com/Moberius-labs/DevHive/blob/main/ansible/playbooks/site.yml) in der VM als Benutzer `root` auszuführen.
4. Ansible wendet die Rolle `common` und anschließend die spezifische Rolle der VM an.

Die Rolle `docker` wird von allen VMs genutzt, die Container verwenden.

## Maschinen und Rollen

| VM | IP-Adresse | Rolle | RAM | vCPU | Zweck |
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

## Voraussetzungen auf dem Host

Installieren Sie Vagrant (Version 2.4 oder neuer) und VirtualBox (Version 7 oder neuer) auf dem Host. Stellen Sie sicher, dass Sie Internetzugang haben, um die Pakete und die VM-Images herunterzuladen.

Bevor Sie mehrere VMs gleichzeitig starten, prüfen Sie, ob der Host über genügend Arbeitsspeicher, Prozessorkerne und Speicherplatz für das [gewählte Profil](#ressourcen) verfügt.

Installieren Sie anschließend das Plugin `vagrant-hostsupdater`.

```sh
vagrant plugin install vagrant-hostsupdater
```

## Ressourcen

| Profil | Zu startende Maschinen | Arbeitsspeicher | Virtuelle Prozessoren |
|---|---|---|---|
| Entwicklung | SrvRouter, SrvLog, SrvNas, SrvWeb, DevC | etwa 6,5 GB | 11 |
| Kontinuierliche Integration | Die fünf VMs des Profils „Entwicklung“ sowie Jenkins, Gitlab und SrvSonar | etwa 13 GB | 21 |
| Vollständig | Alle 12 VMs | etwa 16,5 GB | 29 |

Diese Zahlen entsprechen den im [`../vagrantfile`](https://github.com/Moberius-labs/DevHive/blob/main/vagrantfile) zugewiesenen Ressourcen. Der tatsächliche Bedarf jedes Profils muss noch überprüft werden.

Wenn eine VM keinen Auslagerungsspeicher hat, erstellt Ansible bei der Installation eine Auslagerungsdatei von 1 GB. Außerdem konfiguriert Ansible GitLab so, dass es weniger Arbeitsspeicher verbraucht.

Wenn einer VM der Arbeitsspeicher ausgeht, erhöhen Sie den Wert des Parameters `:ram` im `vagrantfile`. Führen Sie dann auf dem Host `vagrant reload <VM>` aus und ersetzen Sie dabei `<VM>` durch den Namen der Maschine.

Die virtuellen Festplatten belegen auf dem Host immer mehr Platz, je voller sie werden. Die Festplatte von `DevC` und die Datenfestplatte des NAS haben jeweils eine maximale Kapazität von 100 GB. Bei den anderen VMs unter Debian 12 beträgt die maximale Kapazität 20 GB pro Festplatte.

## Verwendung

Starten Sie im Stammverzeichnis des Repositorys auf dem Host zuerst das NAS und dann die Entwicklungs- und Test-VMs. Der letzte Befehl öffnet eine SSH-Sitzung auf `DevC`.

```sh
vagrant validate
vagrant up SrvNas            # Das NAS stellt die Arbeitsverzeichnisse von DevC und SrvTest bereit.
vagrant up DevC SrvTest
vagrant ssh DevC
```

Geben Sie `exit` ein, um zum Terminal des Hosts zurückzukehren, bevor Sie einen weiteren Vagrant-Befehl ausführen.

- Um alle 12 VMs zu starten, führen Sie `vagrant up` ohne Argument aus.
- Um Änderungen an den Ansible-Rollen auf `DevC` anzuwenden, führen Sie `vagrant rsync DevC && vagrant provision DevC` aus.
- Wenn Sie die Ressourcen von `DevC` im `vagrantfile` geändert haben, führen Sie `vagrant reload --provision DevC` aus.

## Speicherung auf dem NAS

**Ohne NAS** — Um `DevC` allein zu nutzen, führen Sie `ENVDEV_NAS=off vagrant up DevC` aus (PowerShell: `$env:ENVDEV_NAS="off"` vor `vagrant up DevC`). `~/Devel` ist dann ein Ordner auf der lokalen Platte, und `/mnt/nas` wird nicht eingehängt. Die VM merkt sich diese Wahl; `ENVDEV_NAS=on` stellt die Freigaben bei einer Provisionierung wieder her. Bei einer vorhandenen VM: `vagrant rsync DevC`, dann `ENVDEV_NAS=off vagrant provision DevC`. Bereits auf dem NAS gespeicherte Dateien bleiben dort und werden nicht auf die VM kopiert.

| VM | Lokales Verzeichnis | Freigabe |
|---|---|---|
| DevC | `/home/vagrant/Devel` | `dev` |
| SrvTest | `/home/vagrant/Devel` | `test` |
| Alle VMs außer SrvNas | `/mnt/nas` | `data` |

- Die Freigaben werden beim ersten Zugriff eingebunden. Eine VM startet auch dann, wenn das NAS ausgeschaltet ist.
- Auf dem NAS gehören die von den VMs erstellten Dateien dem Konto `vagrant`.
- Öffnen Sie `http://192.168.47.13` und melden Sie sich beim Konto `admin` mit dem Anfangspasswort `openmediavault` an. **Ändern Sie dieses Passwort gleich bei der ersten Anmeldung.**
- Die Daten werden auf einer separaten Festplatte mit 100 GB gespeichert. Sichern Sie Ihre Daten, bevor Sie `vagrant destroy SrvNas` ausführen, denn dieser Befehl löscht auch diese Festplatte.
- Um langsame Kompilierungen auf einer NFS-Freigabe zu vermeiden, legen Sie das Build-Verzeichnis auf der lokalen Festplatte an (`cmake -S ~/Devel/mein_projekt -B ~/build`).

## Protokolle, Uhrzeit und Netzwerk

- **Protokolle** — `SrvLog` sammelt die Protokolle der anderen VMs in `/var/log/remote/<Maschine>/<Programm>.log` und bewahrt sie 14 Tage lang auf. Wenn `SrvLog` nicht verfügbar ist, hält jede VM bis zu 200 MB an noch nicht gesendeten Protokollen vor.
- **Uhrzeit** — `SrvRouter` stellt den anderen VMs über chrony die Uhrzeit bereit. Bei Bedarf übernehmen die Zeitserver von Debian.
- **DHCP und DNS** — `SrvRouter` weist jedem neuen Rechner im privaten Netzwerk eine Adresse zwischen `192.168.47.100` und `192.168.47.200` zu. Er löst auch die Namen der VMs auf.
- **Routing** — Zum privaten Netzwerk hinzugefügte Rechner erreichen das Internet über `SrvRouter` (NAT). Die von Vagrant verwalteten VMs behalten ihre feste Adresse und nutzen den Router erst, nachdem `route_via_router.sh` ausgeführt wurde.

Führen Sie auf dem Host `VBoxManage list dhcpservers` aus, um zu prüfen, ob der DHCP-Server von VirtualBox im privaten Netzwerk deaktiviert ist. Nur `SrvRouter` darf dort IP-Adressen per DHCP zuweisen.

## Inventar und Routing

Öffnen Sie auf dem Host ein Terminal im Stammverzeichnis des Repositorys. Verwenden Sie unter Windows WSL oder Git Bash. Wählen Sie den Befehl für den gewünschten Vorgang.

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

Die folgenden Adressen funktionieren nur auf dem Host. Um auf einen Dienst zuzugreifen, starten Sie `SrvRouter` und die VM, auf der dieser Dienst läuft. Wenn Sie die Weiterleitungsregeln in der Liste `WEB_FORWARDS` im `vagrantfile` ändern, führen Sie `vagrant reload --provision SrvRouter` aus.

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

Auf `DevC` und `SrvTest` stehen Ihnen Docker, Valgrind und die Testbibliotheken Catch2, Criterion und CppUnit zur Verfügung. Mit lcov und gcovr lässt sich die Codeabdeckung messen. Die virtuelle Python-Umgebung (`~/.venv/envdev`) enthält `pytest` und Robot Framework.

`DevC` bietet außerdem GCC, Clang, die Werkzeuge `clang-format`, `clang-tidy` und `clangd` sowie Debugger und Profiling-Werkzeuge.

Die C++-Tests verwenden Catch2 v2 (Debian-Paket `catch2`). Um ein CMake-Projekt zu kompilieren und seine Tests zu starten, führen Sie die folgenden Befehle im Stammverzeichnis des Projekts aus.

```sh
cmake -S . -B build
cmake --build build
cd build && ctest --output-on-failure
```

Das folgende Skript kompiliert ein Projekt mit AddressSanitizer und UndefinedBehaviorSanitizer.

```sh
envdev-sanitize-build /pfad/zum/quellcode /pfad/zum/build
```

## Installationsskripte

Vagrant verwendet Ansible, um die VMs zu konfigurieren. Mit den Installationsskripten im Verzeichnis [../script_install/](https://github.com/Moberius-labs/DevHive/tree/main/script_install) können Sie die Software auch manuell als Benutzer `root` auf einer vorhandenen Maschine installieren. Die mit „vom Host aus“ gekennzeichneten Hilfsskripte werden auf dem physischen Rechner ausgeführt.

| Skript | Rolle |
|---|---|
| [install_libs_devC.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/install_libs_devC.sh) | installiert die Entwicklungswerkzeuge und -bibliotheken, danach Docker |
| [tools_python_install_devC.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/tools_python_install_devC.sh) | erstellt die virtuelle Python-Umgebung `~/.venv/envdev` |
| [tools_test_install_devC.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/tools_test_install_devC.sh) | installiert die Test- und Analysewerkzeuge, `pytest` und Robot Framework, danach Docker |
| [install_docker.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/install_docker.sh) | installiert Docker Engine und Docker Compose |
| [install_srvnas.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/install_srvnas.sh) | installiert das NAS mit OpenMediaVault (Debian 13) über die Rolle `nas`; geben Sie die leere Datenplatte mit `DATA_DISK=/dev/sdX` an |
| [mount_nas.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/mount_nas.sh) | bindet die Freigaben des NAS ein (`sudo ./mount_nas.sh dev` oder `test`) |
| [inventory_vms.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/inventory_vms.sh) | erstellt das Inventar der VMs und richtet den Versand ihrer Protokolle an `SrvLog` ein (vom Host aus) |
| [route_via_router.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/route_via_router.sh) | konfiguriert die VMs für den Internetzugang über `SrvRouter` (vom Host aus) |
| [vscode_setup.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/vscode_setup.sh) | richtet die SSH-Verbindung von VS Code zu den VMs ein (vom Host aus) |
| [install_srvbdd.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/install_srvbdd.sh) | installiert PostgreSQL |
| [install_p1jenkins.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/install_p1jenkins.sh) | installiert Java 21, Jenkins und Docker |
| [install_srvgitlab.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/install_srvgitlab.sh) | installiert GitLab CE |
| [install_srvsonarqube.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/install_srvsonarqube.sh) | installiert SonarQube mit Docker Compose |
| [install_srvregistry.sh](https://github.com/Moberius-labs/DevHive/blob/main/script_install/install_srvregistry.sh) | installiert eine private Docker-Registry (nicht von Ansible verwaltet) |

Die übrigen Skripte sind älter und werden von Vagrant nicht verwendet. Die Skripte, die Tomcat, GlassFish, Maven, Firefox, nginx, Xfce, die JDKs 7 und 8 und den VS-Code-Server installieren, wurden für Debian 12 repariert, ebenso die Skripte, die das Konto `mober` und die Datei `/etc/hosts` konfigurieren. Tomcat 8.5, GlassFish 3.1, Maven 3.5, Firefox 68 und die JDKs 7 und 8 sind alte Versionen. Das Skript `closure.sh` bereinigt eine VM und schaltet sie dann aus.

## Sicherheit und Einschränkungen

Das Repository enthält keine produktiven Zugangsdaten. Ersetzen Sie vor jeder Verwendung außerhalb eines vertrauenswürdigen lokalen Netzwerks die Standardpasswörter und prüfen Sie, welche Dienste im Netzwerk erreichbar sind.

Die private Docker-Registry ist nicht in die Ansible-Konfiguration integriert.
