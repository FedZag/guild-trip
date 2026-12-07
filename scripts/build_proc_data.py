#!/usr/bin/env python3
"""Guild Trip: "Chance bei Treffer"-Effekte der Ausruestung (Plan 1.0 Schritt 3, Nutzer 07.12.2026: "Genau aus Spieldaten").

Liest die Spieltabellen von wago.tools (Forever-Build) und schreibt src/ONE_Classes/ProcData.lua:
  GuildTripProcs[itemID] = mittlerer Schaden je Ausloesung (0 = Effekt ohne Schaden, z. B. Tempo, Extra-Angriff)
Gezaehlt: Sofortschaden (Effekt 2), Lebensentzug (9), Schaden ueber Zeit (Aura 3/53 x Dauer/Takt) und vom Effekt
ausgeloeste Zauber (Effekt 64, eine Stufe tief). Die Ausloese-HAEUFIGKEIT steht nicht in den Spieltabellen (liegt
beim Server) – der Ratgeber rechnet sie mit Gear.PROC_PER_MIN.

Aufruf: python3 -I scripts/build_proc_data.py ~/Projekte/quellen/wago/<build> [build]
Tabellen im Ordner: ItemEffect, ItemXItemEffect, SpellEffect, SpellMisc, SpellDuration
(https://wago.tools/db2/<Tabelle>/csv?build=<build>).
"""
import csv, os, sys

d = sys.argv[1]
build = sys.argv[2] if len(sys.argv) > 2 else open(os.path.join(os.path.dirname(__file__), "forever_build.txt")).read().strip()

def rows(t):
    with open(os.path.join(d, t + ".csv"), newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))

effects = {}
for r in rows("SpellEffect"):
    if (r.get("DifficultyID") or "0") == "0":
        effects.setdefault(r["SpellID"], []).append(r)
duration = {r["ID"]: float(r["Duration"] or 0) for r in rows("SpellDuration")}
spellDur = {}
for r in rows("SpellMisc"):
    if (r.get("DifficultyID") or "0") == "0":
        spellDur[r["SpellID"]] = duration.get(r["DurationIndex"], 0)

def num(x):
    try: return float(x or 0)
    except ValueError: return 0.0

def damage(spell, depth=0):
    total = 0.0
    for e in effects.get(spell, []):
        eff, aura, base = e["Effect"], e["EffectAura"], num(e["EffectBasePointsF"])
        if eff in ("2", "9") and base > 0:
            total += base
        elif eff == "6" and aura in ("3", "53") and base > 0:
            period = num(e["EffectAuraPeriod"])
            dur = spellDur.get(spell, 0)
            if period > 0 and dur > 0:
                total += base * int(dur // period)
        elif eff == "64" and depth == 0 and e["EffectTriggerSpell"] not in ("", "0"):
            total += damage(e["EffectTriggerSpell"], 1)
    return total

onhit = {r["ID"]: r["SpellID"] for r in rows("ItemEffect") if r["TriggerType"] == "2"}
out = {}
for r in rows("ItemXItemEffect"):
    spell = onhit.get(r["ItemEffectID"])
    if spell:
        item = int(r["ItemID"])
        out[item] = out.get(item, 0) + round(damage(spell))

with open("src/ONE_Classes/ProcData.lua", "w", encoding="utf-8") as f:
    f.write("-- Guild Trip: Treffer-Effekte der Ausruestung (ERZEUGT von scripts/build_proc_data.py, nicht von Hand aendern).\n")
    f.write("-- Quelle: Spieltabellen ItemEffect/ItemXItemEffect/SpellEffect/SpellMisc/SpellDuration ueber wago.tools, Forever-Build %s.\n" % build)
    f.write("-- Gegenstand = mittlerer Schaden je Ausloesung (0 = Effekt ohne Schaden). Haeufigkeit: Gear.PROC_PER_MIN.\n")
    f.write("GuildTripProcs = {\n")
    items = sorted(out)
    for i in range(0, len(items), 12):
        f.write("    " + " ".join("[%d]=%d," % (k, out[k]) for k in items[i:i + 12]) + "\n")
    f.write("}\n")
dmg = sum(1 for v in out.values() if v > 0)
print("Treffer-Effekte: %d Gegenstaende, davon %d mit Schaden" % (len(out), dmg))
