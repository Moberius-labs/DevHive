#!/usr/bin/env python3
"""Generate the Cloudlocal home page showing server and service availability.

One page is written for each language (fr.html, en.html, de.html, es.html).
nginx serves the page that matches the language of the browser.

Usage: portal.py CONFIG.json OUTPUT_DIRECTORY
"""
import concurrent.futures
import datetime
import html
import json
import os
import socket
import sys

# Texts of the page, by language.
TEXTS = {
    "fr": {
        "language": "Français",
        "title": "Serveurs Cloudlocal",
        "choose": "Langue",
        "headings": ("Serveur", "Adresse", "État", "Services"),
        "summary": "Serveurs en ligne — {online} sur {total}.",
        "up": "en ligne",
        "down": "hors ligne",
        "port": "port",
        "colon": " : ",
        "checked": "Dernière vérification depuis portal le {date}. La page se recharge toutes les minutes.",
        "localhost": "Les liens « localhost » ne fonctionnent que sur la machine qui héberge les VM.",
        "date": "%d/%m/%Y à %H:%M:%S",
    },
    "en": {
        "language": "English",
        "title": "Cloudlocal servers",
        "choose": "Language",
        "headings": ("Server", "Address", "Status", "Services"),
        "summary": "Servers online: {online} of {total}.",
        "up": "online",
        "down": "offline",
        "port": "port",
        "colon": ": ",
        "checked": "Last checked from portal on {date}. The page reloads every minute.",
        "localhost": "The “localhost” links only work on the machine that hosts the VMs.",
        "date": "%Y-%m-%d at %H:%M:%S",
    },
    "de": {
        "language": "Deutsch",
        "title": "Cloudlocal-Server",
        "choose": "Sprache",
        "headings": ("Server", "Adresse", "Status", "Dienste"),
        "summary": "Server online: {online} von {total}.",
        "up": "online",
        "down": "offline",
        "port": "Port",
        "colon": ": ",
        "checked": "Letzte Prüfung durch portal am {date}. Die Seite wird jede Minute neu geladen.",
        "localhost": "Die Links mit „localhost“ funktionieren nur auf dem Rechner, auf dem die VMs laufen.",
        "date": "%d.%m.%Y um %H:%M:%S",
    },
    "es": {
        "language": "Español",
        "title": "Servidores de Cloudlocal",
        "choose": "Idioma",
        "headings": ("Servidor", "Dirección", "Estado", "Servicios"),
        "summary": "Servidores en línea: {online} de {total}.",
        "up": "en línea",
        "down": "fuera de línea",
        "port": "puerto",
        "colon": ": ",
        "checked": "Última comprobación desde portal el {date}. La página se recarga cada minuto.",
        "localhost": "Los enlaces «localhost» solo funcionan en la máquina que aloja las VM.",
        "date": "%d/%m/%Y a las %H:%M:%S",
    },
}

# Page template; doubled braces are literal braces in the style sheet.
PAGE = """<!DOCTYPE html>
<html lang="{lang}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta http-equiv="refresh" content="60">
<title>{title}</title>
<style>
:root {{ color-scheme: light dark; }}
body {{ font: 16px/1.5 system-ui, sans-serif; max-width: 62rem; margin: 2rem auto; padding: 0 1rem; }}
table {{ border-collapse: collapse; width: 100%; }}
th, td {{ text-align: left; vertical-align: top; padding: .6rem .75rem; border-bottom: 1px solid #8884; }}
ul {{ list-style: none; margin: 0; padding: 0; }}
.up {{ color: #1a7f37; font-weight: 600; }}
.down {{ color: #c62828; font-weight: 600; }}
.wrap {{ overflow-x: auto; }}
small {{ opacity: .75; }}
nav {{ text-align: right; }}
nav a, nav strong {{ margin-left: .6rem; }}
</style>
</head>
<body>
<nav aria-label="{choose}">{selector}</nav>
<h1>{title}</h1>
<p>{summary}</p>
<div class="wrap">
<table>
<thead><tr>{headings}</tr></thead>
<tbody>
{rows}
</tbody>
</table>
</div>
<p><small>{checked}
{localhost}</small></p>
</body>
</html>
"""


# A service counts as up when its TCP port accepts a connection.
def is_open(address):
    try:
        with socket.create_connection(address, timeout=2):
            return True
    except OSError:
        return False


# Small HTML helpers for the state label and the links.
def status(up, text):
    state = "up" if up else "down"
    return f'<span class="{state}">{text[state]}</span>'


def link(url):
    return f'<a href="{html.escape(url)}">{html.escape(url)}</a>'


def language_selector(current):
    # The current language is plain text; the others link to their own page.
    return " ".join(
        f'<strong aria-current="page">{text["language"]}</strong>'
        if lang == current
        else f'<a href="/{lang}.html" lang="{lang}" hreflang="{lang}">{text["language"]}</a>'
        for lang, text in TEXTS.items()
    )


# One entry of the service list of a server.
def service_item(ip, service, forwards, vm, up, lang):
    text = TEXTS[lang]
    name = service["name"]
    # A service name is either common to all languages or given for each one.
    name = html.escape(name[lang] if isinstance(name, dict) else name)
    port = service["port"]
    if not service.get("web"):
        return f"<li>{name} ({text['port']} {port}){text['colon']}{status(up, text)}</li>"
    url = f"http://{ip}" if port == 80 else f"http://{ip}:{port}"
    item = f"<li>{name}{text['colon']}{status(up, text)}<br>{link(url)}"
    if (vm, port) in forwards:
        item += f" · {link(f'http://localhost:{forwards[(vm, port)]}')}"
    return item + "</li>"


def check(config, checker=is_open):
    # Check SSH on port 22 as well as the services listed for each VM.
    hosts, services = config["hosts"], config["services"]
    addresses = {(h["ip"], 22) for h in hosts}
    addresses |= {(h["ip"], s["port"]) for h in hosts for s in services.get(h["hostname"], [])}
    addresses = sorted(addresses)
    with concurrent.futures.ThreadPoolExecutor(max_workers=16) as pool:
        return dict(zip(addresses, pool.map(checker, addresses)))


# Build the complete page for one language from the results of check().
def render(config, reachable, lang, now):
    text = TEXTS[lang]
    hosts = config["hosts"]
    services = config["services"]
    forwards = {(f["vm"], f["dport"]): f["port"] for f in config["forwards"]}

    rows = []
    online = 0
    for host in hosts:
        name, ip = host["hostname"], host["ip"]
        own = services.get(name, [])
        up = reachable[(ip, 22)] or any(reachable[(ip, s["port"])] for s in own)
        online += up
        items = "".join(
            service_item(ip, s, forwards, name, reachable[(ip, s["port"])], lang) for s in own
        )
        rows.append(
            f"<tr><th>{html.escape(name)}</th><td>{html.escape(ip)}</td>"
            f"<td>{status(up, text)}</td><td><ul>{items or '<li>SSH</li>'}</ul></td></tr>"
        )
    return PAGE.format(
        lang=lang,
        title=text["title"],
        choose=text["choose"],
        selector=language_selector(lang),
        headings="".join(f"<th>{heading}</th>" for heading in text["headings"]),
        summary=text["summary"].format(online=online, total=len(hosts)),
        rows="\n".join(rows),
        checked=text["checked"].format(date=now.strftime(text["date"])),
        localhost=text["localhost"],
    )


# Entry point: read the configuration, check once, write every language.
def main(config_path, output_directory):
    with open(config_path, encoding="utf-8") as handle:
        config = json.load(handle)
    # Check the servers once, then write the same result in every language.
    reachable = check(config)
    now = datetime.datetime.now()
    for lang in TEXTS:
        output_path = os.path.join(output_directory, f"{lang}.html")
        # Replace the page atomically so visitors always see a complete file.
        temporary = output_path + ".tmp"
        with open(temporary, "w", encoding="utf-8") as handle:
            handle.write(render(config, reachable, lang, now))
        os.chmod(temporary, 0o644)
        os.replace(temporary, output_path)


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
