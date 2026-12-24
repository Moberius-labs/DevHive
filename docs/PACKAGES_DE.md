# Auf DevC und SrvTest installierte Pakete

[Français](PACKAGES.md) · [English](PACKAGES_EN.md) · **Deutsch** · [Español](PACKAGES_ES.md)

[README](https://github.com/Moberius-labs/DevHive/blob/main/README_DE.md) · [HOWTO](HOWTO_DE.md) · [Inventar](REPOSITORY_INVENTORY_DE.md)

Diese Liste stammt aus den Ansible-Rollen `common`, `devc`, `test` und `docker` sowie aus dem Bootstrap-Skript im `vagrantfile`. Sie enthält die ausdrücklich angeforderten Pakete, nicht aber die Pakete, die nur als Abhängigkeiten installiert werden.

## Prioritäten

Die hier vorgeschlagene Einstufung dient nur zur Orientierung. Das Repository legt keine Installationsprioritäten fest.

| Priorität | Bedeutung |
|---|---|
| **P1** | Paket, ohne das die VM ihre Rolle nicht erfüllen kann |
| **P2** | wichtiges Paket für die Codequalität, die Diagnose oder den reibungslosen Betrieb der VM |
| **P3** | optionales Paket für mehr Komfort oder gelegentlichen Bedarf |

## Übersicht

Die Kennzeichnung **(D)** steht für Pakete, die nur auf DevC installiert sind. Die anderen Pakete sind auf beiden VMs installiert.

| Typ | P1 | P2 | P3 |
|---|---|---|---|
| **Kompilierung** | `build-essential`, `cmake`, `ninja-build` | `clang` (D), `pkg-config` | `ccache` (D), `bear` (D), `dkms` (D) |
| **Sprachen** | `python3-venv` | `python3-pip`, `python3-dev` (D) | `default-jdk` (D), `nodejs` (D), `npm` (D) |
| **Bibliotheken** | — | — | `libsdl2-dev` (D), `libopencv-dev` (D), `numpy` (D), `paramiko` (D), `PyYAML` (D), `Jinja2` (D), `Django` (D) |
| **Tests** | `catch2`, `pytest` | `libcriterion-dev`, `libcppunit-dev`, `robotframework` | — |
| **Codequalität** | — | `cppcheck`, `clang-format` (D), `clang-tidy` (D), `clangd` (D), `ruff` (D) | `shellcheck` (D), `ansible-lint` (D), `yamllint` (D), `pre-commit` (D) |
| **Debugging und Messungen** | `gdb` | `valgrind`, `lcov`, `strace` (D) | `gdbserver` (D), `lldb` (D), `gcovr`, `ltrace` (D), `linux-perf` (D), `heaptrack` (D) |
| **Container** | `docker-ce`, `docker-ce-cli`, `containerd.io`, `docker-compose-plugin` | — | — |
| **Dokumentation** | — | — | `doxygen` (D), `graphviz` (D) |
| **System und Netzwerk** | `ansible`, `python3-apt`, `git`, `sudo`, `ca-certificates`, `curl`, `nfs-common` | `gnupg`, `cloud-guest-utils`, `chrony`, `rsyslog`, `rsync` (D) | `wget` (D), `unzip` (D), `sshpass`, `net-tools`, `telnet`, `tcpdump` (D) |
| **Komfort** | — | `vim` | `tree`, `htop` (D), `tmux` (D), `jq` (D), `ripgrep` (D) |

## Anzahl der Pakete

| VM | P1 | P2 | P3 | Gesamt |
|---|---|---|---|---|
| DevC | 18 | 21 | 36 | 75 |
| SrvTest | 18 | 13 | 5 | 36 |

## Einzelheiten nach Typ

Ein Sternchen kennzeichnet ein Python-Paket, das mit `pip` in der virtuellen Umgebung `~/.venv/envdev` installiert wird.

### Kompilierung

| Paket | Priorität | DevC | SrvTest | Zweck |
|---|---|---|---|---|
| `build-essential` | P1 | ✓ | ✓ | GCC, G++ und GNU Make |
| `cmake` | P1 | ✓ | ✓ | Erzeugung der Build-Dateien |
| `ninja-build` | P1 | ✓ | ✓ | schnelle Kompilierung |
| `clang` | P2 | ✓ | — | zweiter Compiler |
| `pkg-config` | P2 | ✓ | ✓ | Suche nach Bibliotheken |
| `ccache` | P3 | ✓ | — | Compiler-Cache |
| `bear` | P3 | ✓ | — | Erzeugung von `compile_commands.json` |
| `dkms` | P3 | ✓ | — | Kernelmodule |

### Sprachen

| Paket | Priorität | DevC | SrvTest | Zweck |
|---|---|---|---|---|
| `python3-venv` | P1 | ✓ | ✓ | virtuelle Python-Umgebungen |
| `python3-pip` | P2 | ✓ | ✓ | Installation von Python-Paketen |
| `python3-dev` | P2 | ✓ | — | Python-Header |
| `default-jdk` | P3 | ✓ | — | Java-Entwicklung |
| `nodejs` | P3 | ✓ | — | JavaScript-Entwicklung |
| `npm` | P3 | ✓ | — | JavaScript-Pakete |

### Bibliotheken

| Paket | Priorität | DevC | SrvTest | Zweck |
|---|---|---|---|---|
| `libsdl2-dev` | P3 | ✓ | — | 2D-Grafik (SDL2) |
| `libopencv-dev` | P3 | ✓ | — | Bildverarbeitung (OpenCV) |
| `numpy` \* | P3 | ✓ | — | numerische Berechnungen |
| `paramiko` \* | P3 | ✓ | — | SSH-Verbindungen in Python |
| `PyYAML` \* | P3 | ✓ | — | Lesen und Schreiben von YAML-Dateien |
| `Jinja2` \* | P3 | ✓ | — | Dateivorlagen |
| `Django` \* | P3 | ✓ | — | Webanwendungen |

### Tests

| Paket | Priorität | DevC | SrvTest | Zweck |
|---|---|---|---|---|
| `catch2` | P1 | ✓ | ✓ | C++-Tests |
| `pytest` \* | P1 | ✓ | ✓ | Python-Tests |
| `libcriterion-dev` | P2 | ✓ | ✓ | Tests in C und C++ (Criterion) |
| `libcppunit-dev` | P2 | ✓ | ✓ | C++-Tests (CppUnit) |
| `robotframework` \* | P2 | ✓ | ✓ | Akzeptanztests |

### Codequalität

| Paket | Priorität | DevC | SrvTest | Zweck |
|---|---|---|---|---|
| `cppcheck` | P2 | ✓ | ✓ | statische Analyse von C- und C++-Code |
| `clang-format` | P2 | ✓ | — | Formatierung von C- und C++-Code |
| `clang-tidy` | P2 | ✓ | — | statische Analyse von C++-Code |
| `clangd` | P2 | ✓ | — | Codevervollständigung im Editor |
| `ruff` \* | P2 | ✓ | — | Analyse und Formatierung von Python-Code |
| `shellcheck` | P3 | ✓ | — | Analyse von Shell-Skripten |
| `ansible-lint` | P3 | ✓ | — | Analyse der Ansible-Rollen |
| `yamllint` | P3 | ✓ | — | Analyse von YAML-Dateien |
| `pre-commit` | P3 | ✓ | — | Prüfungen vor jedem Commit |

### Debugging und Messungen

| Paket | Priorität | DevC | SrvTest | Zweck |
|---|---|---|---|---|
| `gdb` | P1 | ✓ | ✓ | Debugger |
| `valgrind` | P2 | ✓ | ✓ | Erkennung ungültiger Speicherzugriffe und von Speicherlecks |
| `lcov` | P2 | ✓ | ✓ | Messung der Codeabdeckung |
| `strace` | P2 | ✓ | — | Verfolgung von Systemaufrufen |
| `gdbserver` | P3 | ✓ | — | Remote-Debugging |
| `lldb` | P3 | ✓ | — | Debugger von LLVM |
| `gcovr` | P3 | ✓ | ✓ | Abdeckungsberichte |
| `ltrace` | P3 | ✓ | — | Verfolgung von Aufrufen der Bibliotheksfunktionen |
| `linux-perf` | P3 | ✓ | — | Leistungsprofiling |
| `heaptrack` | P3 | ✓ | — | Speicherprofiling |

### Container

| Paket | Priorität | DevC | SrvTest | Zweck |
|---|---|---|---|---|
| `docker-ce` | P1 | ✓ | ✓ | Docker-Engine |
| `docker-ce-cli` | P1 | ✓ | ✓ | Befehl `docker` |
| `containerd.io` | P1 | ✓ | ✓ | Ausführung der Container |
| `docker-compose-plugin` | P1 | ✓ | ✓ | Befehl `docker compose` |

### Dokumentation

| Paket | Priorität | DevC | SrvTest | Zweck |
|---|---|---|---|---|
| `doxygen` | P3 | ✓ | — | Codedokumentation |
| `graphviz` | P3 | ✓ | — | Diagramme für Doxygen |

### System und Netzwerk

| Paket | Priorität | DevC | SrvTest | Zweck |
|---|---|---|---|---|
| `ansible` | P1 | ✓ | ✓ | Konfiguration der VM |
| `python3-apt` | P1 | ✓ | ✓ | Paketverwaltung durch Ansible |
| `git` | P1 | ✓ | ✓ | Versionsverwaltung |
| `sudo` | P1 | ✓ | ✓ | Administratorrechte |
| `ca-certificates` | P1 | ✓ | ✓ | HTTPS-Zertifikate |
| `curl` | P1 | ✓ | ✓ | Downloads |
| `nfs-common` | P1 | ✓ | ✓ | Einbinden der NAS-Verzeichnisse |
| `gnupg` | P2 | ✓ | ✓ | Schlüssel des Docker-Repositorys |
| `cloud-guest-utils` | P2 | ✓ | ✓ | Vergrößerung der Festplatte |
| `chrony` | P2 | ✓ | ✓ | Zeitsynchronisation |
| `rsyslog` | P2 | ✓ | ✓ | Versand der Protokolle an `SrvLog` |
| `rsync` | P2 | ✓ | — | Dateisynchronisation |
| `wget` | P3 | ✓ | — | Downloads |
| `unzip` | P3 | ✓ | — | ZIP-Archive |
| `sshpass` | P3 | ✓ | ✓ | SSH mit Passwort in einem Skript |
| `net-tools` | P3 | ✓ | ✓ | Befehle `ifconfig` und `netstat` |
| `telnet` | P3 | ✓ | ✓ | Test eines Ports |
| `tcpdump` | P3 | ✓ | — | Aufzeichnung des Netzwerkverkehrs |

### Komfort

| Paket | Priorität | DevC | SrvTest | Zweck |
|---|---|---|---|---|
| `vim` | P2 | ✓ | ✓ | Texteditor |
| `tree` | P3 | ✓ | ✓ | Verzeichnisbaum |
| `htop` | P3 | ✓ | — | Prozessüberwachung |
| `tmux` | P3 | ✓ | — | Terminal-Multiplexer |
| `jq` | P3 | ✓ | — | Verarbeitung von JSON-Daten |
| `ripgrep` | P3 | ✓ | — | Suche in Dateien |

## Unterschiede zwischen den beiden VMs

Beide VMs verfügen über dieselben Testbibliotheken und -werkzeuge. Nur die VM DevC verfügt über `clang` und `clang-tidy`.
