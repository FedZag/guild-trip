"""Guild Trip: Lage der Erkundungs-Orte erzeugen -> src/ONE_Nav/ExploreData.lua

  python3 -I scripts/build_explore_data.py ~/Projekte/quellen/wago/71309

Quelle: Forever-Spieldaten (wago.tools, Build 1.60.1.71309), nur Fakten-Tabellen (Koordinaten):
WorldMapOverlay (aufdeckbare Kartenteile mit Lage auf dem Kartenbild), UiMapXMapArt (Kartenbild -> Karte),
UiMapArt + UiMapArtStyleLayer (Groesse des Kartenbilds), UiMap (nur Gebietskarten),
Achievement/CriteriaTree/Criteria (welche Orte „Azeroth entdecken“ verlangt).
Die Teilziele der Erkundungs-Erfolge (Art 43) nennen genau diese Kartenteil-IDs; im Spiel liest Guild Trip
Name und „entdeckt?“ aus dem Erfolg, von hier kommt nur die Lage (Mitte der Klickflaeche, sonst des Bilds)."""
import csv, os, sys

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
src = sys.argv[1]


def rows(name):
    return list(csv.DictReader(open(os.path.join(src, name + ".csv"), encoding="utf-8")))


uimap = {int(r["ID"]): r for r in rows("UiMap")}
art_style = {int(r["ID"]): int(r["UiMapArtStyleID"]) for r in rows("UiMapArt")}
style_size = {}
for r in rows("UiMapArtStyleLayer"):
    if int(r["LayerIndex"]) == 0:
        style_size[int(r["UiMapArtStyleID"])] = (int(r["LayerWidth"]), int(r["LayerHeight"]))
art_map = {}
for r in rows("UiMapXMapArt"):
    art, m = int(r["UiMapArtID"]), int(r["UiMapID"])
    if int(r["PhaseID"]) == 0 and m in uimap and uimap[m]["Type"] == "3" and art not in art_map:
        art_map[art] = m

# Forever hat viele Kartenbilder neu angelegt (Tanaris: altes Bild 1254, neues 2179) und die Kartenteile dafuer
# kopiert; die Erfolge nennen aber noch die alten Teile. Alte Bilder ueber die Gebiets-IDs ihrer Teile der
# Karte zuordnen, die heute dieselben Gebiete zeigt (Mehrheit).
overlays = rows("WorldMapOverlay")
area_map = {}
for r in overlays:
    m = art_map.get(int(r["UiMapArtID"]))
    if m:
        for k in ("AreaID_0", "AreaID_1", "AreaID_2", "AreaID_3"):
            if int(r[k]):
                area_map.setdefault(int(r[k]), m)
votes = {}
for r in overlays:
    art = int(r["UiMapArtID"])
    if art in art_map:
        continue
    m = area_map.get(int(r["AreaID_0"]))
    if m:
        votes.setdefault(art, {}).setdefault(m, 0)
        votes[art][m] += 1
for art, v in votes.items():
    art_map[art] = max(v, key=v.get)

# Nur die Orte, die „Azeroth entdecken“ (62053) ueber Kontinente und Gebiete verlangt (Art 8 = Erfolg, 43 = Ort)
ROOT = 62053
ach = {int(r["ID"]): r for r in rows("Achievement")}
crit = {int(r["ID"]): r for r in rows("Criteria")}
kids = {}
for r in rows("CriteriaTree"):
    kids.setdefault(int(r["Parent"]), []).append(r)
wanted = set()


def walk_tree(tid):
    for r in kids.get(tid, []):
        cid = int(r["CriteriaID"])
        if cid and cid in crit:
            c = crit[cid]
            if c["Type"] == "8":
                walk_ach(int(c["Asset"]))
            elif c["Type"] == "43":
                wanted.add(int(c["Asset"]))
        walk_tree(int(r["ID"]))


def walk_ach(aid):
    if aid in ach:
        walk_tree(int(ach[aid]["Criteria_tree"]))


walk_ach(ROOT)

out = ["-- Guild Trip Erkunden: Lage der aufdeckbaren Kartenteile – ERZEUGT von scripts/build_explore_data.py,",
       "-- nicht von Hand aendern. Quelle: Forever-Spieldaten (wago.tools, Build 1.60.1.71309, WorldMapOverlay).",
       "-- [Kartenteil-ID] = {Gebietskarte (UiMapID), x, y} – x/y 0..1 wie Kartenkoordinaten",
       "local _, nav = ...",
       "nav.EXPLORE_POS = {"]
count = 0
for r in sorted(overlays, key=lambda r: int(r["ID"])):
    art = int(r["UiMapArtID"])
    m = art_map.get(art)
    size = style_size.get(art_style.get(art))
    if int(r["ID"]) not in wanted or not m or not size:
        continue
    w, h = size
    top, bottom, left, right = (int(r[k]) for k in ("HitRectTop", "HitRectBottom", "HitRectLeft", "HitRectRight"))
    if right > left and bottom > top:
        cx, cy = (left + right) / 2, (top + bottom) / 2
    else:
        cx = int(r["OffsetX"]) + int(r["TextureWidth"]) / 2
        cy = int(r["OffsetY"]) + int(r["TextureHeight"]) / 2
    x, y = min(max(cx / w, 0), 1), min(max(cy / h, 0), 1)
    out.append("    [%d] = {%d, %.3f, %.3f}," % (int(r["ID"]), m, x, y))
    count += 1
out.append("}")
path = os.path.join(HERE, "src/ONE_Nav/ExploreData.lua")
open(path, "w", encoding="utf-8").write("\n".join(out) + "\n")
missing = len(wanted) - count
print("%d von %d Orten mit Lage -> %s" % (count, len(wanted), path))
if missing:
    sys.exit("STOP: %d Orte ohne Lage" % missing)
