#!/usr/bin/env python3
"""Guild Trip: Bindung der Ausruestungs-Gegenstaende (Leveln › Ausruestung), Nutzer 07.12.2026:
"beim Aufheben gebunden" kann dir niemand herstellen oder verkaufen.

Liest src/ONE_Leveling/GearData.lua (welche Gegenstaende) und die Spieltabelle ItemSparse (Spalte Bonding:
1 = beim Aufheben gebunden) und schreibt src/ONE_Leveling/GearBind.lua: GuildTripGear.bop = "id,id,…".
Aufruf: python3 -I scripts/build_gear_bind.py <ItemSparse_enUS.csv> [build]
"""
import csv, re, sys

csvp = sys.argv[1]
build = sys.argv[2] if len(sys.argv) > 2 else "?"
gear = open("src/ONE_Leveling/GearData.lua", encoding="utf-8").read()
ids = set(int(x) for x in re.findall(r'^\[(\d+)\]="', gear, re.M))
bop = []
with open(csvp, newline="", encoding="utf-8") as f:
    for r in csv.DictReader(f):
        i = int(r["ID"])
        if i in ids and (r["Bonding"] or "0") == "1":
            bop.append(i)
bop.sort()
with open("src/ONE_Leveling/GearBind.lua", "w", encoding="utf-8") as f:
    f.write("-- Guild Trip: beim Aufheben gebundene Ausruestung (ERZEUGT von scripts/build_gear_bind.py, nicht von Hand aendern).\n")
    f.write("-- Quelle: Spieltabelle ItemSparse (Bonding = 1) ueber wago.tools, Forever-Build %s.\n" % build)
    f.write("-- Wer so etwas herstellt, kann es nur selbst tragen: keine Herstellung durch die Gilde, kein Auktionshaus.\n")
    f.write("GuildTripGear = GuildTripGear or {}\n")
    f.write('GuildTripGear.bop = "%s"\n' % ",".join(map(str, bop)))
print("gebunden: %d von %d Gegenstaenden" % (len(bop), len(ids)))
