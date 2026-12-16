#!/usr/bin/env python3
"""Guild Trip: Haben die fremden Datenquellen einen neueren Stand, der uns betrifft?
(Nutzer 09.12.2026: „erweitere den täglichen Check so, dass alles überprüft wird, was überprüft werden muss“.)

  python3 -I scripts/check_sources.py                 # pruefen und berichten (nur lesen)
  python3 -I scripts/check_sources.py --accept <id> [commit]
                                                      # nach einem Neuimport: genutzten Stand eintragen
                                                      # (ohne commit: neuester Stand der Quelle)

Liste der Quellen mit genutztem Stand: scripts/sources_stamp.json. Je Quelle werden nur die Dateien
betrachtet, die Guild Trip wirklich liest („paths“); Umbauten an anderer Stelle zaehlen nicht.
GitHub-Abfragen ueber `gh api` (angemeldet, kein Limit-Aerger), sonst ohne Anmeldung ueber die
oeffentliche Schnittstelle. Quellen ohne GitHub (Dungeon Codex auf CurseForge) nennt der Bericht mit
Link – die taegliche Aufgabe sieht dort nach.
Nur Bericht – neu importiert wird nach Absprache mit dem Nutzer."""
import json
import os
import shutil
import subprocess
import sys
import urllib.parse
import urllib.request

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
STAMP = os.path.join(HERE, "scripts", "sources_stamp.json")


def gh(path):
    """GitHub-API (JSON). Erst gh (angemeldet), sonst direkt."""
    if shutil.which("gh"):
        r = subprocess.run(["gh", "api", path], capture_output=True, text=True, timeout=60)
        if r.returncode == 0:
            return json.loads(r.stdout)
    req = urllib.request.Request("https://api.github.com/" + path, headers={"User-Agent": "GuildTrip-source-check"})
    return json.loads(urllib.request.urlopen(req, timeout=60).read())


def commit_date(repo, sha):
    return gh(f"repos/{repo}/commits/{sha}")["commit"]["committer"]["date"]


def newer_commits(src):
    """Commits nach src.base, die eine der genutzten Dateien aendern: [(sha, datum, text)]"""
    repo, base = src["repo"], src["base"]
    since = commit_date(repo, base)
    paths = src.get("paths") or [None]
    seen = {}
    for p in paths:
        q = {"since": since, "per_page": "100"}
        if p:
            q["path"] = p
        for c in gh(f"repos/{repo}/commits?" + urllib.parse.urlencode(q)):
            sha = c["sha"]
            if sha.startswith(base) or sha in seen:
                continue
            # Gleiche Commit-Zeit (Rebase/Merge): schon im Stand enthalten, wenn base ihn bereits hat
            if gh(f"repos/{repo}/compare/{base}...{sha}")["status"] in ("behind", "identical"):
                continue
            seen[sha] = (sha[:7], c["commit"]["committer"]["date"][:10], c["commit"]["message"].split("\n")[0][:90])
    return sorted(seen.values(), key=lambda x: x[1], reverse=True)


def head(repo):
    return gh(f"repos/{repo}/commits?per_page=1")[0]["sha"][:7]


def main():
    data = json.load(open(STAMP, encoding="utf-8"))
    if "--accept" in sys.argv:
        i = sys.argv.index("--accept")
        sid = sys.argv[i + 1]
        src = next(s for s in data["sources"] if s["id"] == sid)
        src["base"] = sys.argv[i + 2] if len(sys.argv) > i + 2 else head(src["repo"])
        json.dump(data, open(STAMP, "w", encoding="utf-8"), ensure_ascii=False, indent=2)
        print(f"Eingetragen: {src['name']} -> {src['base']}")
        return
    todo, manual, errors = [], [], []
    for src in data["sources"]:
        if "repo" not in src:
            manual.append(src)
            continue
        try:
            new = newer_commits(src)
        except Exception as e:  # Netz weg, Commit unbekannt …: melden, weitermachen
            errors.append(f"{src['name']}: {e}")
            continue
        if new:
            todo.append((src, new))
    if not todo:
        print("Datenquellen: nichts Neues, das Guild Trip betrifft.")
    for src, new in todo:
        print(f"NEU [{src['importance']}] {src['name']}: {len(new)} Änderung(en) seit {src['base']} an genutzten Dateien")
        for sha, day, msg in new[:5]:
            print(f"    {day} {sha} {msg}")
        if len(new) > 5:
            print(f"    … und {len(new) - 5} weitere")
        print(f"    betrifft: {src['feeds']}")
        print(f"    nachziehen: {src['update']}")
    for src in manual:
        print(f"VON HAND PRÜFEN: {src['name']} – genutzt {src['base']} – {src.get('curseforge', '')}")
    for e in errors:
        print(f"FEHLER beim Prüfen: {e}")


if __name__ == "__main__":
    main()
