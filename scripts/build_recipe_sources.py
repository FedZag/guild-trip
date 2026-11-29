#!/usr/bin/env python3
"""Rezept-Quellen fuer Guild Trip (Berufe › Noch nicht gelernt, Hinweis-Fenster, Minimap).

Quellen (Fakten, Lizenzen in THIRD_PARTY.md):
  - wago.tools Spieltabellen des Forever-Clients (ItemSparse enUS, SkillLineAbility, SpellName), Build-Ordner
    z. B. ~/Projekte/quellen/wago/70959 (ItemSparse_enUS.csv dort).
  - pfQuest (MIT, Daten aus VMaNGOS): Haendler (V), Beute (U/O), NPC-Standorte und -Namen.
Aufruf: python3 -I scripts/build_recipe_sources.py <wago-ordner> <pfQuest-ordner> [ziel=src/ONE_Crafting/RecipeDB.lua]
Ergebnis: Rezept (Zauber-ID) -> Rezeptgegenstand, Beruf, Fertigkeit, Haendler, Beute; NPC -> Fraktion + Standorte.
"""
import csv, os, re, subprocess, sys, tempfile

wago, pfq = sys.argv[1], sys.argv[2]
dest = sys.argv[3] if len(sys.argv) > 3 else "src/ONE_Crafting/RecipeDB.lua"
here = os.path.dirname(os.path.abspath(__file__))

PROF = {164, 165, 171, 197, 202, 333, 185, 129, 186}      # Berufe mit Rezepten (+ Bergbau: Verhuettung)
PREFIX = re.compile(r"^(Pattern|Recipe|Formula|Plans|Schematic|Manual|Design): (.+)$")

# Zone (AreaTable, pfQuest) -> uiMapID; Forever-Neuvermessung wie scripts/import_pfquest.lua
ZONE = {14: 1411, 215: 1412, 17: 1413, 36: 1416, 45: 1417, 3: 1418, 4: 1419, 85: 1420, 130: 1421, 28: 1422,
        139: 1423, 267: 1424, 47: 1425, 1: 1426, 51: 1427, 46: 1428, 12: 1429, 41: 1430, 10: 1431, 38: 1432,
        44: 1433, 33: 1434, 8: 1435, 40: 1436, 11: 1437, 141: 1438, 148: 1439, 331: 1440, 400: 1441, 406: 1442,
        405: 1443, 357: 1444, 15: 1445, 440: 1446, 16: 1447, 361: 1448, 490: 1449, 493: 1450, 1377: 1451,
        618: 1452, 1519: 1453, 1637: 1454, 1537: 1455, 1638: 1456, 1657: 1457, 1497: 1458}
REMAP = {
    1412: ((-3695.6, -274.6, -3083.0, 2044.2), (-3835, 267, -3675, 2479)),
    1423: ((1223.7, 3796.2, -6054.7, -2185.8), (825, 3692, -6558, -2256)),
    1433: ((-10014.5, -8579.7, -3740.6, -1571.1), (-10023, -8575, -3852, -1681)),
    1453: ((-9178.6, -8278.0, 35.8, 1382.7), (-9154, -7996, -15, 1723)),
}
def remap(m, x, y):
    if m not in REMAP: return x, y
    o, n = REMAP[m]
    wx = o[1] - y / 100 * (o[1] - o[0]); wy = o[3] - x / 100 * (o[3] - o[2])
    return (n[3] - wy) / (n[3] - n[2]) * 100, (n[1] - wx) / (n[1] - n[0]) * 100

def rows(name):
    with open(os.path.join(wago, name), newline="", encoding="utf-8") as f:
        yield from csv.DictReader(f)

spellname = {int(r["ID"]): r["Name_lang"] for r in rows("SpellName.csv")}
abil = {}   # (skillLine, name) -> spellID
for r in rows("SkillLineAbility.csv"):
    sl, sp = int(r["SkillLine"]), int(r["Spell"])
    n = spellname.get(sp)
    if n: abil.setdefault((sl, n.lower()), sp)

recipes = {}  # spell -> dict
for r in rows("ItemSparse_enUS.csv"):
    sl = int(r["RequiredSkill"] or 0)
    if sl not in PROF: continue
    m = PREFIX.match(r["Display_lang"])
    if not m: continue
    sp = abil.get((sl, m.group(2).lower()))
    if not sp: continue
    item = int(r["ID"])
    if sp in recipes and recipes[sp]["item"] < item: continue   # kleinste Gegenstandsnummer = Original
    recipes[sp] = {"item": item, "skill": sl, "rank": int(r["RequiredSkillRank"] or 0)}

with tempfile.NamedTemporaryFile("w", delete=False, suffix=".txt") as f:
    f.write("\n".join(str(v["item"]) for v in recipes.values()))
    idfile = f.name
out = subprocess.run(["lua5.1", os.path.join(here, "dump_pfquest_items.lua"), pfq, idfile],
                     capture_output=True, text=True, check=True).stdout
os.unlink(idfile)

vend, drop, chest, coords, fac, names = {}, {}, {}, {}, {}, {"deDE": {}, "enUS": {}}
for line in out.splitlines():
    p = line.split("\t")
    if p[0] == "V": vend.setdefault(int(p[1]), []).append((int(p[2]), int(float(p[3]))))
    elif p[0] == "U": drop.setdefault(int(p[1]), []).append((int(p[2]), float(p[3])))
    elif p[0] == "O": chest.setdefault(int(p[1]), []).append(float(p[3]))
    elif p[0] == "N":
        npc, area = int(p[1]), int(p[3])
        if area in ZONE:
            x, y = remap(ZONE[area], float(p[4]), float(p[5]))
            coords.setdefault(npc, []).append((ZONE[area], round(x * 10), round(y * 10)))
            fac[npc] = {"A": 1, "H": 2, "AH": 3, "HA": 3}.get(p[2], 0)
    elif p[0] == "M": names[p[1]][int(p[2])] = p[3]

used = set()
lines = []
for sp in sorted(recipes):
    r = recipes[sp]
    item = r["item"]
    vs = sorted((n, c) for n, c in vend.get(item, []) if n in coords)
    ds = sorted(drop.get(item, []), key=lambda t: -t[1])
    good = [(n, c) for n, c in ds if c >= 1 and n in coords][:3]
    world = 1 if (len(ds) > 10 and not good) else 0
    for n, _ in vs + good: used.add(n)
    vtxt = ",".join("%d%s" % (n, "*" if c > 0 else "") for n, c in vs)
    dtxt = ",".join("%d:%g" % (n, c) for n, c in good)
    lines.append('[%d]={%d,%d,%d,"%s","%s",%d,%d},' % (sp, item, r["skill"], r["rank"], vtxt, dtxt, world,
                                                     1 if item in chest else 0))

def q(s): return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'
with open(dest, "w", encoding="utf-8") as f:
    f.write("-- Rezept-Quellen (erzeugt von scripts/build_recipe_sources.py – nicht von Hand aendern).\n")
    f.write("-- Daten: wago.tools Forever-Spieltabellen + pfQuest (MIT, VMaNGOS), siehe THIRD_PARTY.md.\n")
    f.write("-- r[Zauber] = {Rezeptgegenstand, Beruf (SkillLine), Fertigkeit, Haendler \"npc,npc*\" (* = begrenzt),\n")
    f.write("--              Beute \"npc:chance%\", Weltbeute 0/1, Truhe 0/1}\n")
    f.write("-- n[npc] = {Fraktion (1 A, 2 H, 3 beide), uiMap, x‰, y‰, uiMap, x‰, y‰, …}\n")
    f.write("local _, crafting = ...\ncrafting.RecipeDB = {r = {\n")
    f.write("\n".join(lines))
    f.write("\n}, n = {\n")
    for n in sorted(used):
        pts = ",".join("%d,%d,%d" % c for c in coords[n][:4])
        f.write("[%d]={%d,%s},\n" % (n, fac.get(n, 0), pts))
    f.write("}, de = {\n")
    for n in sorted(used):
        if n in names["deDE"]: f.write("[%d]=%s,\n" % (n, q(names["deDE"][n])))
    f.write("}, en = {\n")
    for n in sorted(used):
        if n in names["enUS"]: f.write("[%d]=%s,\n" % (n, q(names["enUS"][n])))
    f.write("}}\n")
nv = sum(1 for sp in recipes if vend.get(recipes[sp]["item"]))
print("Rezepte: %d (mit Haendler %d), NPCs: %d -> %s (%d KB)" % (len(recipes), nv, len(used), dest, os.path.getsize(dest) // 1024))
