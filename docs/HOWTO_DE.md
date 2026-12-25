# Praktische Anleitung zur Umgebung DevHive

[Français](HOWTO.md) · [English](HOWTO_EN.md) · **Deutsch** · [Español](HOWTO_ES.md)

[Überblick](https://github.com/Moberius-labs/DevHive/blob/main/README_DE.md) · [Ausführliche Beschreibung](DETAILS_DE.md) · [Inventar des Repositorys](REPOSITORY_INVENTORY_DE.md)

In dieser Anleitung bezeichnet **Host** den Rechner, auf dem Sie Vagrant ausführen. Vagrant erstellt darauf **virtuelle Maschinen** (VMs), die unter Debian laufen.

> Die Anleitungen beschreiben die Konfiguration des Repositorys. Sie wurden noch nicht vollständig auf den VMs getestet.

## Inhalt

1. [Host vorbereiten](#1-host-vorbereiten)
2. [Erster Start](#2-erster-start)
3. [VMs im Alltag verwalten](#3-vms-im-alltag-verwalten)
4. [Entwickeln und testen](#4-entwickeln-und-testen)
5. [NAS verwenden](#5-nas-verwenden)
6. [Auf die Webdienste zugreifen](#6-auf-die-webdienste-zugreifen)
7. [Inventar, Protokolle, Uhrzeit und Netzwerk verwalten](#7-inventar-protokolle-uhrzeit-und-netzwerk-verwalten)
8. [Umgebung anpassen](#8-umgebung-anpassen)
9. [Fehlerbehebung](#9-fehlerbehebung)
10. [Bekannte Einschränkungen](#10-bekannte-einschränkungen)

## 1. Host vorbereiten

Sie benötigen einen Internetzugang, Git, Vagrant (Version 2.4 oder neuer) und VirtualBox (Version 7 oder neuer).

### Laufwerk unter Windows wählen und Arbeitsspeicher von WSL begrenzen

Wenn auf dem Laufwerk `C:` zu wenig Platz ist, können Sie die virtuellen Festplatten auf einem anderen Laufwerk speichern. Führen Sie nach der Installation von VirtualBox die folgenden Befehle in der PowerShell aus, **bevor Sie die erste VM starten**. Passen Sie die Pfade an das gewählte Laufwerk an. Dieses Beispiel verwendet das Laufwerk `D:`. Ist Vagrant bereits installiert, lassen Sie den letzten Befehl weg.

```powershell
& "$env:ProgramFiles\Oracle\VirtualBox\VBoxManage.exe" setproperty machinefolder "D:\VirtualBox VMs"
setx VAGRANT_HOME "D:\vagrant.d"
winget install Hashicorp.Vagrant
```

Öffnen Sie ein neues Terminal, damit die Änderung von `VAGRANT_HOME` wirksam wird.

Wenn Sie WSL gleichzeitig mit den VMs verwenden, können Sie dessen Speicherverbrauch mit der Einstellung `memory=` in der Datei `.wslconfig` begrenzen.

### Repository klonen und Konfiguration prüfen

Ersetzen Sie in allen `git clone`-Befehlen dieser Anleitung `<URL-des-Repositorys>` durch die URL des Repositorys, ohne die spitzen Klammern. Ersetzen Sie ebenso `<VM>` durch den Namen der jeweiligen Maschine, zum Beispiel `DevC`.

```sh
vagrant --version
vagrant plugin install vagrant-hostsupdater
git clone <URL-des-Repositorys> devhive
cd devhive
vagrant validate
```

### Zu startende VMs auswählen

Die Tabelle zeigt die Ressourcen, die allen VMs eines Profils zusammen zugewiesen sind.

| Profil | Zu startende Maschinen | Arbeitsspeicher | Virtuelle Prozessoren |
|---|---|---|---|
| Entwicklung | SrvRouter, SrvLog, SrvNas, SrvWeb und DevC | etwa 6,5 GB | 11 |
| Kontinuierliche Integration | Die fünf VMs des Profils „Entwicklung“ sowie Jenkins, Gitlab und SrvSonar | etwa 13 GB | 21 |
| Vollständig | Alle 12 VMs | etwa 16,5 GB | 29 |

Das [`vagrantfile`](https://github.com/Moberius-labs/DevHive/blob/main/vagrantfile) legt die Ressourcen jeder VM fest. Mit `:ram` stellen Sie den Arbeitsspeicher (in MB) ein, mit `:cpu` die Anzahl der virtuellen Prozessoren.

Hat eine VM keinen Auslagerungsspeicher, legt Ansible bei der Installation eine 1 GB große Auslagerungsdatei an. Um den Speicherverbrauch von GitLab zu senken, beschränkt Ansible den Webserver auf einen einzigen Prozess und deaktiviert die integrierte Überwachung.

Wenn eine VM aus Speichermangel langsam wird oder Prozesse beendet werden, erhöhen Sie den Wert `:ram` dieser VM und führen Sie dann `vagrant reload <VM>` aus.

## 2. Erster Start

Wechseln Sie auf dem Host in das Stammverzeichnis des Repositorys und starten Sie die VMs des Profils „Entwicklung“ in der angegebenen Reihenfolge. Planen Sie beim ersten Mal Zeit für die Installation von Ansible und der Software jeder VM ein.

```sh
vagrant up SrvRouter      # Uhrensynchronisation, DHCP, DNS und Routing
vagrant up SrvLog         # Zentraler Protokollserver
vagrant up SrvNas         # Dateifreigabe
vagrant up SrvWeb         # Startseite der Server
vagrant up DevC           # Entwicklungsrechner
vagrant ssh DevC
```

Der letzte Befehl öffnet eine SSH-Sitzung auf `DevC`. Ein farbiges Banner zeigt Namen, Adresse und Zweck der VM an. Mit `exit` kehren Sie zum Terminal des Hosts zurück.

Das Banner gibt es auf Französisch, Englisch, Deutsch und Spanisch. Es richtet sich nach der Sprache, die Ihre SSH-Verbindung übermittelt, oder andernfalls nach der Sprache, die der Host bei der Konfiguration der VM hatte. Um eine andere zu wählen, führen Sie in der VM `echo de > ~/.envdev_lang` mit `fr`, `en`, `de` oder `es` aus.

Die anderen VMs können Sie bei Bedarf starten, zum Beispiel mit `vagrant up Jenkins`. Wenn Sie dem `vagrantfile` eine VM hinzufügen, denken Sie daran, [die Berechtigungen des NAS zu aktualisieren](#vm-hinzufügen).

## 3. VMs im Alltag verwalten

Führen Sie die `vagrant`-Befehle im Stammverzeichnis des Repositorys auf dem Host aus. Die folgenden Beispiele verwenden `DevC`. Für eine andere VM ersetzen Sie `DevC` durch deren Namen.

| Aktion | Befehl auf dem Host |
|---|---|
| Status aller VMs anzeigen | `vagrant status` |
| SSH-Sitzung öffnen | `vagrant ssh DevC` |
| VM anhalten | `vagrant halt DevC` |
| VM neu starten | `vagrant reload DevC` |
| Änderungen des Repositorys in die VM kopieren und Konfiguration anwenden | `vagrant rsync DevC && vagrant provision DevC` |
| VM nach einer Änderung von Arbeitsspeicher, Festplatte oder Netzwerk neu starten | `vagrant reload --provision DevC` |
| VM und ihre lokalen Daten löschen | `vagrant destroy DevC` |

Vagrant kopiert das Repository vom Host in das Verzeichnis `/vagrant` der VM. **Änderungen in diesem Verzeichnis werden nicht auf den Host zurückkopiert.**

Wenn Sie Dateien auf dem Host geändert haben, aktualisieren Sie die Kopie in der VM mit `vagrant rsync` oder `vagrant reload`. Wenn Sie direkt `vagrant provision` ausführen, verwendet Ansible noch die alte Kopie.

## 4. Entwickeln und testen

### Arbeitsverzeichnis wählen

Um eine Sitzung auf `DevC` zu öffnen, führen Sie auf dem Host `vagrant ssh DevC` aus. Klonen Sie das Repository in der SSH-Sitzung nach `~/Devel`. Dieses Verzeichnis liegt auf dem Netzwerkspeicher (NAS).

```sh
cd ~/Devel
git clone <URL-des-Repositorys> devhive
```

### Kompilieren und Tests ausführen

Bewahren Sie die Quelltexte auf dem NAS auf und kompilieren Sie das Projekt auf der lokalen Festplatte von `DevC`. So müssen die Zwischendateien nicht bei jedem Kompilieren über das Netzwerk übertragen werden.

```sh
cd ~/Devel/mein_projekt
cmake -S . -B ~/build -G Ninja
cmake --build ~/build
cd ~/build && ctest --output-on-failure
```

Um nur das Programm und seine Bibliotheken zu kompilieren, fügen Sie dem ersten `cmake`-Befehl `-DBUILD_TESTING=OFF` hinzu und lassen Sie die letzte Zeile weg.

### Test hinzufügen

C++-Tests können Catch2 v2 verwenden. Legen Sie in Ihrem Projekt die Datei `test/test_beispiel.cpp` mit folgendem Code an.

```cpp
#include <catch2/catch.hpp>

TEST_CASE("Beschreibung des Tests", "[beispiel]")
{
    REQUIRE(1 + 1 == 2);
}
```

Öffnen Sie anschließend `test/CMakeLists.txt`. Fügen Sie im Aufruf von `add_executable` die Datei `test_beispiel.cpp` zur Liste der Quelldateien hinzu. Kompilieren Sie das Projekt neu und führen Sie die Tests erneut aus.

### Fehler im C++-Code suchen

**Ungültige Speicherzugriffe und undefiniertes Verhalten**

Kompilieren Sie das Projekt auf `DevC` mit AddressSanitizer und UndefinedBehaviorSanitizer und führen Sie dann das erzeugte Programm aus.

```sh
envdev-sanitize-build ~/Devel/mein_projekt ~/build-san
```

**Speicherlecks**

Starten Sie Valgrind und ersetzen Sie dabei `./mein_programm` durch den Pfad Ihrer ausführbaren Datei.

```sh
valgrind --leak-check=full ./mein_programm
```

**Statische Analyse**

Um `clang-tidy` zu verwenden, fügen Sie zuerst dem Konfigurationsbefehl von CMake `-DCMAKE_EXPORT_COMPILE_COMMANDS=ON` hinzu. Ersetzen Sie dann `datei.cpp` durch den Pfad der zu analysierenden Datei.

```sh
clang-tidy -p ~/build datei.cpp
```

### Python-Tests ausführen

Auf `DevC` und `SrvTest` enthält die virtuelle Python-Umgebung `pytest` und Robot Framework. Aktivieren Sie diese Umgebung im Verzeichnis Ihres Projekts und starten Sie dann die Tests.

```sh
source ~/.venv/envdev/bin/activate
pytest
```

Auf `DevC` können Sie mit Ruff auch die Codequalität prüfen.

```sh
ruff check .
```

### Funktion von Docker prüfen

Melden Sie sich auf `DevC` oder `SrvTest` mit dem Konto `vagrant` an und starten Sie den Testcontainer ohne `sudo`.

```sh
docker run --rm hello-world
```

### Projekt von DevC auf SrvTest übertragen

Die Verzeichnisse `~/Devel` von `DevC` und `SrvTest` sind voneinander getrennt. Kopieren Sie das Projekt auf `DevC` in das gemeinsame Verzeichnis `/mnt/nas`.

```sh
cp -r ~/Devel/mein_projekt /mnt/nas/
```

Kopieren Sie das Projekt danach auf `SrvTest` in Ihr Arbeitsverzeichnis.

```sh
cp -r /mnt/nas/mein_projekt ~/Devel/
```

### VS Code vom Host aus verwenden

Installieren Sie VS Code auf dem Host. Mit der Erweiterung Remote - SSH können Sie die Dateien der VM von diesem Rechner aus öffnen und bearbeiten.

Installieren Sie unter Windows Git und verwenden Sie **Git Bash**, um das Repository zu klonen und das Konfigurationsskript auszuführen. Das Skript unterstützt WSL nicht.

Starten Sie im Stammverzeichnis des Repositorys auf dem Host das NAS und `DevC` und führen Sie dann das Skript aus.

```sh
vagrant up SrvNas DevC
./script_install/vscode_setup.sh --open
```

Öffnen Sie in dem mit `DevC` verbundenen Fenster von VS Code Ihren Projektordner und stimmen Sie der Installation der empfohlenen Erweiterungen zu.

Führen Sie `vscode_setup.sh` nach einem Neustart der VM mit `vagrant reload` erneut auf dem Host aus, da sich der SSH-Port der VM geändert haben kann.

## 5. NAS verwenden

**Ohne NAS** — Um `DevC` allein zu nutzen, führen Sie `ENVDEV_NAS=off vagrant up DevC` aus (PowerShell: `$env:ENVDEV_NAS="off"` vor `vagrant up DevC`). `~/Devel` ist dann ein Ordner auf der lokalen Platte, und `/mnt/nas` wird nicht eingehängt. Die VM merkt sich diese Wahl; `ENVDEV_NAS=on` stellt die Freigaben bei einer Provisionierung wieder her. Bei einer vorhandenen VM: `vagrant rsync DevC`, dann `ENVDEV_NAS=off vagrant provision DevC`. Bereits auf dem NAS gespeicherte Dateien bleiben dort und werden nicht auf die VM kopiert.

Starten Sie `SrvNas`, bevor Sie ein gemeinsames Verzeichnis öffnen. Jede VM bindet die Freigabe beim ersten Zugriff automatisch ein.

| Freigabe | Verzeichnis in der VM | Berechtigte Maschinen |
|---|---|---|
| `dev` | `/home/vagrant/Devel` | DevC |
| `test` | `/home/vagrant/Devel` | SrvTest |
| `data` | `/mnt/nas` | Alle VMs außer SrvNas |

### An der Verwaltungsoberfläche anmelden

Rufen Sie in Ihrem Browser `http://192.168.47.13` auf. Wenn `SrvRouter` läuft, können Sie auf dem Host auch `http://localhost:8088` verwenden.

Melden Sie sich mit dem Konto `admin` und dem Anfangspasswort `openmediavault` an. **Ändern Sie dieses Passwort bei der ersten Anmeldung.**

### Daten sichern

**Der Befehl `vagrant destroy SrvNas` löscht die Datenfestplatte des NAS.** Sichern Sie die drei Freigaben auf dem Host, bevor Sie diese VM löschen.

Prüfen Sie, ob `SrvNas`, `DevC` und `SrvTest` laufen. Erstellen Sie auf dem Host eine SSH-Konfigurationsdatei und kopieren Sie dann den Inhalt der Freigaben `data`, `dev` und `test` in drei getrennte Verzeichnisse.

```sh
# Der Filter entfernt die Zeile mit START, damit nur die SSH-Konfiguration bleibt.
vagrant ssh-config DevC SrvTest | grep -v START > ssh-envdev.conf
scp -r -F ssh-envdev.conf DevC:/mnt/nas    sicherung-data
scp -r -F ssh-envdev.conf DevC:Devel       sicherung-dev
scp -r -F ssh-envdev.conf SrvTest:Devel    sicherung-test
```

Prüfen Sie, ob die drei Sicherungsverzeichnisse Ihre Dateien tatsächlich enthalten, bevor Sie `SrvNas` löschen.

## 6. Auf die Webdienste zugreifen

### Status der Server anzeigen

Öffnen Sie die Startseite unter `http://192.168.47.15` oder auf dem Host unter `http://localhost:8000`. Die Seite erscheint in der Sprache Ihres Browsers (Französisch, Englisch, Deutsch oder Spanisch) und bietet eine Sprachauswahl. Sie zeigt, welche Server antworten, und verlinkt jeden Webdienst. Sie wird jede Minute aktualisiert.

Wenn Sie Ihre VMs erstellt haben, bevor `SrvWeb` zum Projekt hinzukam, installieren Sie die Startseite mit diesen Befehlen auf dem Host.

```sh
vagrant up SrvWeb
vagrant rsync SrvRouter SrvNas
vagrant reload --provision SrvRouter     # Aktiviert die Weiterleitung von Port 8000.
vagrant provision SrvNas                 # Erlaubt SrvWeb, die Freigabe data einzubinden.
```

### Vom Host aus an den Diensten anmelden

Um die Adressen in der Tabelle zu verwenden, starten Sie `SrvRouter` und die VM, die den gewünschten Dienst bereitstellt. Für den direkten Zugriff verwenden Sie die IP-Adresse der VM und die Portnummer des Dienstes. Jenkins ist zum Beispiel unter `http://192.168.47.8:8080` erreichbar.

| Dienst | Adresse auf dem Host | Konto | Anfangspasswort |
|---|---|---|---|
| Jenkins | `http://localhost:8080` | Bei der Einrichtung anzulegen | Siehe Befehl zum Entsperren weiter unten |
| GitLab | `http://localhost:8081` | `root` | Siehe Befehl weiter unten |
| SonarQube | `http://localhost:9000` | `admin` | `admin` |
| Grafana | `http://localhost:3000` | `admin` | `change-me` |
| Prometheus | `http://localhost:9090` | Keines | Keines |
| Redmine | `http://localhost:3001` | `admin` | `admin` |
| OpenMediaVault | `http://localhost:8088` | `admin` | `openmediavault` |

Um **Jenkins zu entsperren**, rufen Sie das Anfangspasswort im Terminal des Hosts ab.

```sh
vagrant ssh Jenkins -c "sudo cat /var/lib/jenkins/secrets/initialAdminPassword"
```

Das Anfangspasswort des Kontos `root` von **GitLab** erhalten Sie mit dem folgenden Befehl auf dem Host. Die Datei, die es enthält, wird nach 24 Stunden gelöscht.

```sh
vagrant ssh Gitlab -c "sudo cat /etc/gitlab/initial_root_password"
```

**Ändern Sie die Standardpasswörter bei der ersten Anmeldung an jedem Dienst.**

### Von einer anderen VM aus mit PostgreSQL verbinden

Der Server `Srvbdd` nimmt Verbindungen aus dem privaten Netzwerk an. Verwenden Sie das Konto `vagrant` für die Datenbanken `dev`, `test` und `prod` und das Konto `sonar` für die Datenbank `sonar`.

Wenn die VM `Srvbdd` bereits vorhanden ist, aktualisieren Sie ihre Konfiguration, indem Sie auf dem Host `vagrant rsync Srvbdd && vagrant provision Srvbdd` ausführen.

Installieren Sie auf der VM Ihrer Wahl den PostgreSQL-Client und verbinden Sie sich dann mit der Datenbank `dev`.

```sh
sudo apt-get install -y postgresql-client
psql -h 192.168.47.7 -U vagrant dev
```

Standardmäßig entspricht das Passwort dem Namen des Kontos. Mit dem folgenden Befehl ändern Sie auf `Srvbdd` das Passwort von `vagrant`.

```sh
sudo -u postgres psql -c '\password vagrant'
```

## 7. Inventar, Protokolle, Uhrzeit und Netzwerk verwalten

### Inventar der VMs erstellen

Öffnen Sie auf dem Host ein Terminal im Stammverzeichnis des Repositorys. Unter Windows können Sie die Skripte dieses Abschnitts mit WSL oder Git Bash ausführen. Die Skripte geben ihre Meldungen auf Englisch aus.

Um das Inventar der VMs zu erstellen und den Versand ihrer Protokolle an `SrvLog` einzurichten, starten Sie das Skript ohne Argument.

```sh
./script_install/inventory_vms.sh
```

Um das Inventar im CSV-Format zu speichern, ohne die Konfiguration der Protokolle zu ändern, verwenden Sie die Optionen `--inventory-only` und `--csv`.

```sh
./script_install/inventory_vms.sh --inventory-only --csv inventar.csv
```

Die Spalte `LOGS` zeigt für jede VM das Ergebnis der Prüfung.

| Angezeigter Wert | Bedeutung |
|---|---|
| `ok` | `SrvLog` hat die Testnachricht empfangen. |
| `configured` | Der Versand ist eingerichtet, das Skript konnte den Empfang der Nachricht aber nicht bestätigen. |
| `server` | Diese VM sammelt die Protokolle der anderen Maschinen. |
| `FAILED` | Fehlgeschlagen: Das Skript konnte den Versand der Protokolle nicht einrichten. |
| `-` | Das Skript hat diese VM nicht geprüft. |

### Protokolle lesen

Verbinden Sie sich vom Host aus mit `vagrant ssh SrvLog` mit `SrvLog`. Zeigen Sie in der SSH-Sitzung die Liste der Verzeichnisse an und verfolgen Sie dann die Meldungen von `DevC` in Echtzeit.

```sh
sudo ls /var/log/remote
sudo tail -f /var/log/remote/DevC/*.log
```

Mit `Ctrl+C` (`Strg+C`) beenden Sie die Anzeige. `SrvLog` bewahrt die Protokolle 14 Tage auf. Nach einer Verbindungsunterbrechung kann dieselbe Nachricht doppelt eintreffen.

### Internetzugang über SrvRouter

Starten Sie `SrvRouter`, bevor Sie das Routing aktivieren. Führen Sie dann auf dem Host den gewünschten Befehl aus.

| Aktion | Befehl |
|---|---|
| Routing für alle laufenden VMs außer `SrvRouter` aktivieren | `./script_install/route_via_router.sh` |
| Routing nur für `DevC` aktivieren | `./script_install/route_via_router.sh DevC` |
| Direkten Zugang für alle laufenden VMs wiederherstellen | `./script_install/route_via_router.sh --undo` |

Um das Routing zu prüfen, führen Sie auf der betreffenden VM `ip route get 1.1.1.1` aus. Läuft der Datenverkehr über `SrvRouter`, enthält das Ergebnis `via 192.168.47.254`.

### Synchronisation der Uhr prüfen

Prüfen Sie auf einer Client-VM, welche Zeitquelle chrony zur Synchronisation der Uhr verwendet.

```sh
chronyc sources
```

Steht das Symbol `^*` vor der Adresse `192.168.47.254`, synchronisiert die VM ihre Uhr mit `SrvRouter`.

### Maschine zum privaten Netzwerk hinzufügen

1. Führen Sie auf dem Host `VBoxManage list dhcpservers` aus. Prüfen Sie, ob der DHCP-Server von VirtualBox im privaten Netzwerk deaktiviert ist.
2. Verbinden Sie in VirtualBox die Netzwerkkarte der neuen Maschine mit dem privaten Netzwerk des Hosts (Modus „Host-only“).
3. Aktivieren Sie auf der neuen Maschine die automatische Vergabe einer IP-Adresse per DHCP. Die Maschine muss eine Adresse zwischen `192.168.47.100` und `192.168.47.200` erhalten.
4. Führen Sie auf `SrvRouter` `cat /var/lib/misc/dnsmasq.leases` aus, um die Liste der DHCP-Leases anzuzeigen.

## 8. Umgebung anpassen

### Paket hinzufügen

1. Öffnen Sie die Datei `ansible/playbooks/roles/<Rolle>/tasks/main.yml` der betreffenden Rolle und fügen Sie den Paketnamen zur Liste der zu installierenden Pakete hinzu.
2. Synchronisieren Sie auf dem Host das Repository und wenden Sie die Konfiguration auf die betreffende VM an. Für `DevC` führen Sie `vagrant rsync DevC && vagrant provision DevC` aus.
3. Wenn Sie auch die Skripte zur manuellen Installation verwenden, ergänzen Sie das Paket im entsprechenden Skript in `script_install/`.

### Ressourcen einer VM ändern

Suchen Sie im `vagrantfile` den Abschnitt der betreffenden VM und ändern Sie die gewünschte Einstellung.

| Ressource | Einstellung |
|---|---|
| Arbeitsspeicher in Megabyte | `:ram` |
| Anzahl der virtuellen Prozessoren | `:cpu` |
| Größe der Systemfestplatte | `:disksize` |
| Größe der Datenfestplatte des NAS | `:datadisk` |

Sie können eine Festplatte vergrößern, aber nicht verkleinern. Um die Änderungen anzuwenden, führen Sie auf dem Host `vagrant reload --provision <VM>` aus.

### VM hinzufügen

1. Duplizieren Sie im `vagrantfile` den Abschnitt einer vorhandenen VM. Passen Sie in der Kopie die Werte von `:hostname`, `:ip`, `:base_mac` und `:ansible_role` an.
2. Wenn Sie eine Rolle anlegen, definieren Sie ihre Aufgaben in `ansible/playbooks/roles/<Rolle>/tasks/main.yml`. Ansible wendet die Rolle `common` automatisch vor der Rolle der VM an.
3. Starten Sie die neue VM mit `vagrant up <VM>`.
4. Führen Sie auf dem Host `vagrant rsync SrvNas && vagrant provision SrvNas` aus, damit die neue VM auf die gemeinsame Freigabe des NAS zugreifen darf.

### Port an einen Webdienst weiterleiten

Fügen Sie im `vagrantfile` der Liste `WEB_FORWARDS` einen Eintrag der Form `[port, "VM", port_des_dienstes]` hinzu. Die erste Zahl ist der Port, der auf dem Host und dem Router gleich ist. Die zweite ist der Port, auf dem der Dienst in der VM lauscht.

Führen Sie auf dem Host `vagrant reload --provision SrvRouter` aus, um die Regel anzuwenden.

### Passwörter vor der Installation festlegen

Öffnen Sie vor dem ersten Start der VM das `vagrantfile`. Fügen Sie im Abschnitt `ansible.extra_vars` die Variable des jeweiligen Dienstes hinzu.

| Dienst | Variable |
|---|---|
| Grafana | `grafana_admin_password` |
| Datenbank von Redmine | `redmine_db_password` |
| Datenbank von SonarQube | `sonarqube_db_password` |
| PostgreSQL-Konten | `postgresql_passwords` |

Speichern Sie niemals ein echtes Passwort im Git-Verlauf.

## 9. Fehlerbehebung

| Problem | Vorgehen |
|---|---|
| `vagrant validate` meldet, dass die Version von Vagrant zu alt ist. | Installieren Sie Vagrant 2.4 oder neuer. |
| Die VM berücksichtigt Änderungen am Repository nicht. | Führen Sie auf dem Host `vagrant rsync <VM>` vor `vagrant provision <VM>` aus. |
| Der Zugriff auf `~/Devel` oder `/mnt/nas` bleibt hängen. | Starten Sie `SrvNas` und führen Sie dann auf der Client-VM `ls /mnt/nas` aus. Prüfen Sie auf dem NAS die Freigaben mit `sudo exportfs -v`. |
| Eine VM erreicht das Internet nicht mehr über den Router. | Starten Sie `SrvRouter` oder stellen Sie auf dem Host mit `route_via_router.sh --undo <VM>` den direkten Zugang wieder her. |
| `SrvLog` empfängt die Protokolle einer VM nicht mehr. | Prüfen Sie auf dieser VM den Dienst mit `systemctl status rsyslog`. Führen Sie auf dem Host `inventory_vms.sh` erneut aus. |
| Ansible kann die VM nicht konfigurieren. | Führen Sie auf dem Host `vagrant provision <VM> --debug` aus. Suchen Sie die erste fehlgeschlagene Ansible-Aufgabe. |
| Ein Docker-Dienst startet nicht. | Lesen Sie in der VM, die den Dienst bereitstellt, die Protokolle mit `cd /opt/envdev-<service> && sudo docker compose logs`. |

## 10. Bekannte Einschränkungen

- SSH-Verbindungen und DNS-Anfragen der VMs laufen über die NAT-Schnittstelle von Vagrant, auch wenn der Webverkehr über `SrvRouter` läuft.
- Ansible verwaltet die private Docker-Registry nicht, die `install_srvregistry.sh` installiert.
- Prometheus überwacht nur sich selbst.
