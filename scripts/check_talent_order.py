"""Prueft die Talentplaene ALLER Klassen (Leveln + Raid) gegen die Talentbaeume einer Forever-Version:
Nummer im Baum, Rang <= Hoechstrang, Reihen-Freischaltung (5 Punkte je Reihe im selben Baum), Voraussetzungen
(TraitEdge Typ 2 = eine reicht, Typ 3 = Pflicht; Rueckrichtungs-Kanten werden ignoriert) VOLL ausgebaut, 51 Punkte.
  python3 -I scripts/check_talent_order.py <wago-Ordner>            (alle Klassen, gibt nur Fehler aus)
  python3 -I scripts/check_talent_order.py <wago-Ordner> <KLASSE> [Plan,Plan]   (Plan mit Namen auflisten)
Gebaut 06.12.2026 (13 Leveln-Plaene hatten Talente vor ihrer Voraussetzung). Nach jedem Forever-Update laufen lassen."""
import csv, sys, re, subprocess
if len(sys.argv) == 2:
    bad = 0
    for c in ["WARRIOR", "ROGUE", "HUNTER", "MAGE", "WARLOCK", "PALADIN", "SHAMAN", "DRUID", "PRIEST"]:
        plans = subprocess.run(["lua5.1", "scripts/dump_talent_plans.lua", c], capture_output=True, text=True).stdout
        out = subprocess.run([sys.executable, "-I", __file__, sys.argv[1], c], input=plans, capture_output=True, text=True).stdout
        for line in out.splitlines():
            if not line.endswith("/0") and ": 51 Punkte" in line and "\n" not in line: pass
        blocks = [b for b in out.split("\n") if b]
        cur = None
        for b in blocks:
            if not b.startswith("   "): cur = b
            else:
                bad += 1
                print(c, cur); print(b)
            if b.startswith(c) is False and not b.startswith("   ") and ": 51 Punkte" not in b:
                bad += 1; print(c, b)
    print("OK: alle Talentplaene stimmig" if bad == 0 else f"{bad} Problem(e)")
    sys.exit(1 if bad else 0)
W = sys.argv[1]; CLS = sys.argv[2]
SKILL = {"MAGE": "237", "DRUID": "574", "HUNTER": "50", "PALADIN": "184", "PRIEST": "613", "ROGUE": "38", "SHAMAN": "373", "WARLOCK": "354", "WARRIOR": "26"}
def rows(t): return list(csv.DictReader(open(f"{W}/{t}.csv", encoding="utf-8")))
name = {r["ID"]: r["Name_lang"] for r in rows("SpellName")}
tdef = {r["ID"]: r for r in rows("TraitDefinition")}
entry = {r["ID"]: r for r in rows("TraitNodeEntry")}
node = {r["ID"]: r for r in rows("TraitNode")}
tree = {r["SkillLineID"]: r["TraitTreeID"] for r in rows("SkillLineXTraitTree")}[SKILL[CLS]]
info, nodeOf = {}, {}
for x in rows("TraitNodeXTraitNodeEntry"):
    n, e = node.get(x["TraitNodeID"]), entry.get(x["TraitNodeEntryID"])
    if not n or not e or n["TraitTreeID"] != tree: continue
    d = tdef.get(e["TraitDefinitionID"])
    if not d: continue
    sid = int(d["SpellID"]); px, py = int(n["PosX"]), int(n["PosY"])
    if px >= 20000 or py >= 10000: continue
    info[sid] = dict(max=int(e["MaxRanks"]), x=px, y=py, node=n["ID"], name=d["OverrideName_lang"] or name.get(d["SpellID"], "?"))
    nodeOf[n["ID"]] = sid
pre, req = {}, {}
for r in rows("TraitEdge"):
    if r["LeftTraitNodeID"] in nodeOf and r["RightTraitNodeID"] in nodeOf and r["Type"] in ("2", "3"):
        d = pre if r["Type"] == "2" else req   # 2 = einer reicht, 3 = Pflicht
        if info[nodeOf[r["LeftTraitNodeID"]]]["y"] >= info[nodeOf[r["RightTraitNodeID"]]]["y"]: continue  # Rueckrichtung
        d.setdefault(nodeOf[r["RightTraitNodeID"]], []).append(nodeOf[r["LeftTraitNodeID"]])
ys = sorted({v["y"] for v in info.values()})
def grp(x): return 1 if x < 4000 else 2 if x < 8000 else 3
plans = sys.stdin.read().strip().split("\n")
for line in plans:
    label, body = line.split("=", 1)
    steps = [(int(a), int(b)) for a, b in re.findall(r"\{(\d+),\s*(\d+)\}", body)]
    have, spent, total, issues = {}, {1: 0, 2: 0, 3: 0}, 0, []
    for i, (sid, r) in enumerate(steps, 1):
        t = info.get(sid)
        if not t: issues.append(f"#{i} {sid} nicht im Baum"); continue
        add = r - have.get(sid, 0)
        if add <= 0: issues.append(f"#{i} {t['name']} Rang {r} nicht höher"); continue
        if r > t["max"]: issues.append(f"#{i} {t['name']} Rang {r} > {t['max']}")
        row = round((t["y"] - 2130) / 600)
        g = grp(t["x"])
        # each point needs 5*row points in tree before it (check at first new point)
        if spent[g] < 5 * row: issues.append(f"#{i} {t['name']} Reihe {row+1} braucht {5*row}, hat {spent[g]}")
        ps = pre.get(sid, [])
        if ps and not any(have.get(p, 0) >= info[p]["max"] for p in ps):
            issues.append(f"#{i} {t['name']} braucht voll: " + " oder ".join(f"{info[p]['name']} ({have.get(p,0)}/{info[p]['max']})" for p in ps))
        for p in req.get(sid, []):
            if have.get(p, 0) < info[p]["max"]: issues.append(f"#{i} {t['name']} braucht Pflicht {info[p]['name']} voll")
        have[sid] = r; spent[g] += add; total += add
    print(f"{label}: {total} Punkte, Bäume {spent[1]}/{spent[2]}/{spent[3]}" + ("" if not issues else "\n   " + "\n   ".join(issues)))
if len(sys.argv) > 3:
    for line in plans:
        label, body = line.split("=", 1)
        if label not in sys.argv[3].split(","): continue
        print("##", label)
        for i, (a, b) in enumerate(re.findall(r"\{(\d+),\s*(\d+)\}", body), 1):
            t = info.get(int(a), {})
            pp = [info[p]["name"] for p in pre.get(int(a), []) + req.get(int(a), [])]
            print(f"  {i:2} {a:>8} {b} /{t.get('max')} R{round((t.get('y',2130)-2130)/600)+1} T{grp(t.get('x',0))} {t.get('name')}" + (f"  <- {pp}" if pp else ""))
