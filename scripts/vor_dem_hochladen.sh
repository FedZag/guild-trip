#!/usr/bin/env bash
# Guild Trip: alles pruefen, BEVOR eine Version gebaut und hochgeladen wird
# (Nutzer 09.12.2026: „demnächst sollten wir solche prüfungen VOR dem hochladen machen“).
#   bash scripts/vor_dem_hochladen.sh
# 1. Forever-Patch: neue Spielversion? Talente, Zauber, Legacy-Herausforderungen, Gegenstaende, Karten
# 2. Fremde Datenquellen: neuere Staende, die Guild Trip betreffen (QuestieDB, Shortest Path, Polestar …)
# 3. Offene Spieltests der Version in Arbeit (docs/TESTLISTE_1.0.md)
# 4. Alle Pruefungen (check.sh)
# Nur Bericht. Was neu ist, vor dem Paketbau mit dem Nutzer klaeren: nachziehen oder bewusst fuers naechste Mal.
set -u
cd "$(dirname "$0")/.."
rc=0
# Version in Arbeit: erste Changelog-Ueberschrift „## x.y.z (in Arbeit …)“, sonst die im Code
ver=$(sed -n 's/^## \([0-9.]*\) (in Arbeit.*/\1/p' docs/CHANGELOG_CURSEFORGE.md | head -1)
[ -n "$ver" ] || ver=$(sed -n 's/^ONE.version = "\(.*\)"$/\1/p' src/ONE_Core/Core.lua)
echo "=== Guild Trip $ver: Pruefung vor dem Hochladen ==="
echo
echo "--- 1. Forever-Patch ---"
python3 -I scripts/check_forever_update.py --full || rc=1
echo
echo "--- 2. Datenquellen ---"
python3 -I scripts/check_sources.py || rc=1
echo
echo "--- 3. Offene Spieltests dieser Version ---"
open=$(grep -n "^- \[ \].*(${ver}" docs/TESTLISTE_1.0.md 2>/dev/null | cut -c1-140)
if [ -n "$open" ]; then echo "$open"; else echo "keine"; fi
echo
echo "--- 4. Alle Pruefungen ---"
if bash scripts/check.sh > /tmp/guildtrip_check_vorab.log 2>&1; then
    tail -1 /tmp/guildtrip_check_vorab.log
else
    rc=1
    grep -v "^OK " /tmp/guildtrip_check_vorab.log | tail -15
fi
echo
[ $rc -eq 0 ] && echo "Fertig. Neues oben mit dem Nutzer klaeren, dann Paketbau." || echo "ACHTUNG: mindestens eine Pruefung lief nicht durch (siehe oben)."
exit $rc
