# Inventar des Repositorys und Spezifikationen

[Français](REPOSITORY_INVENTORY.md) · [English](REPOSITORY_INVENTORY_EN.md) · **Deutsch** · [Español](REPOSITORY_INVENTORY_ES.md)

## Zweck

Dieses Repository enthält die Konfiguration einer Entwicklungsumgebung mit Vagrant und VirtualBox.

## Grundlegende Architektur

Vagrant startet ein Bootstrap-Skript, das Ansible in jeder virtuellen Maschine (VM) installiert. Danach führt es mit `ansible_local` das [Haupt-Playbook](https://github.com/Moberius-labs/DevHive/blob/main/ansible/playbooks/site.yml) aus. Dieses wendet die Rolle `common` und anschließend die spezifische Rolle der VM an.

Das Verzeichnis [script_install/](https://github.com/Moberius-labs/DevHive/tree/main/script_install) enthält die Skripte zur manuellen Installation, die Hilfsskripte zur Verwaltung der VMs und einige ältere Skripte.

## Verzeichnisstruktur

| Pfad | Rolle |
|---|---|
| [../vagrantfile](https://github.com/Moberius-labs/DevHive/blob/main/vagrantfile) | Definiert die VMs, ihre Ressourcen und ihre Anfangskonfiguration. |
| [../ansible/](https://github.com/Moberius-labs/DevHive/tree/main/ansible) | Ansible-Konfiguration, Haupt-Playbook und Rollen. |
| [../script_install/](https://github.com/Moberius-labs/DevHive/tree/main/script_install) | Shell-Skripte und Hilfsprogramme. |
| [../README_DE.md](https://github.com/Moberius-labs/DevHive/blob/main/README_DE.md) | Überblick über das Repository. |
| [DETAILS_DE.md](DETAILS_DE.md) | Ausführliche Dokumentation. |
| [HOWTO_DE.md](HOWTO_DE.md) | Schritt-für-Schritt-Anleitungen. |

Die Dokumentation gibt es auf Französisch, Englisch (`_EN`), Deutsch (`_DE`) und Spanisch (`_ES`). Die französische Fassung der ausführlichen Dokumentation ist die Datei `docs/DETAILS_FR.md`.

## Ansible-Inventar

| Pfad | Rolle |
|---|---|
| [../ansible/ansible.cfg](https://github.com/Moberius-labs/DevHive/blob/main/ansible/ansible.cfg) | Lokale Ansible-Einstellungen und Pfad der Rollen. |
| [../ansible/inventory/hosts.ini](https://github.com/Moberius-labs/DevHive/blob/main/ansible/inventory/hosts.ini) | Lokales Inventar für eine eigenständige Ausführung. |
| [../ansible/playbooks/site.yml](https://github.com/Moberius-labs/DevHive/blob/main/ansible/playbooks/site.yml) | Haupt-Playbook, das `common` und anschließend die spezifische Rolle der VM anwendet. |
| [../ansible/playbooks/roles/common/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/common) | Basispakete, `/etc/hosts` und gemeinsames Konto. |
| [../ansible/playbooks/roles/devc/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/devc) | C/C++-Werkzeuge, Tests und Python-Umgebung. |
| [../ansible/playbooks/roles/test/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/test) | Test- und Analysewerkzeuge für C/C++. |
| [../ansible/playbooks/roles/postgresql/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/postgresql) | PostgreSQL-Rollen und -Datenbanken. |
| [../ansible/playbooks/roles/jenkins/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/jenkins) | Repository, Installation und Dienst von Jenkins. |
| [../ansible/playbooks/roles/gitlab/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/gitlab) | Repository und Installation von GitLab CE. |
| [../ansible/playbooks/roles/docker/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/docker) | Docker Engine und Compose aus dem offiziellen Docker-Repository. |
| [../ansible/playbooks/roles/sonarqube/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/sonarqube) | Docker, PostgreSQL und SonarQube Community. |
| [../ansible/playbooks/roles/monitoring/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/monitoring) | Prometheus und Grafana über Docker Compose. |
| [../ansible/playbooks/roles/project/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/project) | Redmine und PostgreSQL für die Verfolgung von Projekten und Fehlern. |
| [../ansible/playbooks/roles/nas/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/nas) | Verwaltung der Datenfestplatte, der freigegebenen Verzeichnisse und der NFS-Exporte mit OpenMediaVault 8. |
| [../ansible/playbooks/roles/logs/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/logs) | Zentraler Protokollserver (rsyslog). |
| [../ansible/playbooks/roles/router/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/router) | NTP, DHCP, DNS und NAT-Routing. |
| [../ansible/playbooks/roles/web/](https://github.com/Moberius-labs/DevHive/tree/main/ansible/playbooks/roles/web) | nginx und Startseite der Server in vier Sprachen. |

## Spezifikationen der VMs

| VM | IP-Adresse | Vagrant-Image | RAM | vCPU | Rolle |
|---|---|---|---|---|---|
| DevC | 192.168.47.5 | debian/bookworm64 | 4 GB | 6 | Entwicklungsrechner |
| SrvTest | 192.168.47.6 | debian/bookworm64 | 1 GB | 2 | Testumgebung |
| Srvbdd | 192.168.47.7 | debian/bookworm64 | 512 MB | 2 | PostgreSQL |
| Jenkins | 192.168.47.8 | debian/bookworm64 | 1 GB | 4 | kontinuierliche Integration |
| Gitlab | 192.168.47.9 | debian/bookworm64 | 2,5 GB | 4 | GitLab |
| SrvSonar | 192.168.47.10 | debian/bookworm64 | 3 GB | 2 | SonarQube |
| SrvMonitoring | 192.168.47.11 | debian/bookworm64 | 1 GB | 2 | Prometheus und Grafana |
| SrvProject | 192.168.47.12 | debian/bookworm64 | 1 GB | 2 | Verfolgung von Projekten und Fehlern |
| SrvNas | 192.168.47.13 | bento/debian-13 | 1 GB | 2 | NAS mit OpenMediaVault 8 |
| SrvLog | 192.168.47.14 | debian/bookworm64 | 512 MB | 1 | zentrale Protokolle |
| SrvWeb | 192.168.47.15 | debian/bookworm64 | 512 MB | 1 | Webserver (nginx) |
| SrvRouter | 192.168.47.254 | debian/bookworm64 | 512 MB | 1 | NTP, DHCP, DNS, Routing |

`DevC` enthält Valgrind, GCC und Clang. Das Skript `envdev-sanitize-build` konfiguriert CMake so, dass AddressSanitizer (ASan) und UndefinedBehaviorSanitizer (UBSan) aktiviert werden.

Die Gesamtzahl der zugewiesenen virtuellen Prozessoren kann die Anzahl der auf dem Host verfügbaren Kerne übersteigen. Passen Sie die Ressourcen in [../vagrantfile](https://github.com/Moberius-labs/DevHive/blob/main/vagrantfile) an.

## Installationsskripte

Vagrant ruft die Skripte zur manuellen Installation nicht auf. Die [ausführliche Anleitung](DETAILS_DE.md#installationsskripte) beschreibt ihre Verwendung.

Die älteren Installationsskripte für die JDKs 7 und 8, Maven, Tomcat, GlassFish, Firefox, nginx und Xfce sowie `closure.sh` wurden in einem isolierten Debian-12-System ausprobiert, aber nicht auf einer VM.

## Zu beachten

- Einige ältere Skripte installieren Versionen, die nicht mehr gepflegt werden (Firefox 68, Tomcat 8.5, GlassFish 3.1, JDK 7).
- Das Repository enthält keine vollständige Pipeline für kontinuierliche Integration.
- Stellen Sie Passwörter und andere vertrauliche Daten außerhalb des Repositorys bereit oder ersetzen Sie die Standardwerte.

## Prüfungen auf dem Host

```sh
vagrant validate
bash -n script_install/*.sh
```

Die Syntaxprüfung der Shell-Skripte garantiert weder, dass die Pakete verfügbar sind, noch, dass die Installation in den VMs gelingt.
