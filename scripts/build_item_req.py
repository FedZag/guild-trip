#!/usr/bin/env python3
"""Voraussetzungen von Gegenstaenden aus den Forever-Spieltabellen (wago.tools) -> src/ONE_Crafting/ItemReq.lua

  python3 -I scripts/build_item_req.py <wago-ordner mit ItemSparse_enUS.csv> <SkillLine.csv> [ziel]

Fuer „Anfragen“ auf der Berufe-Seite (Nutzer 08.12.2026: „sicherstellen, dass der user dieses item … auch nutzen
kann … nur tragen, wenn du ingenieurskunst 100 kannst“):
  s[item] = {Beruf (Haupt-SkillLine), Fertigkeit}   – „Benötigt Ingenieurskunst (100)“
  c[item] = Klassen-Maske (Bit 1 = Krieger …), nur wenn nicht alle Klassen erlaubt sind
Unter-Berufslinien (Forever, z. B. 2941 Ingenieurskunst) werden auf den Hauptberuf (202) umgeschrieben.
"""
import csv
import os
import sys

if len(sys.argv) < 3:
    sys.exit(__doc__)
wago, skill_csv = sys.argv[1], sys.argv[2]
here = os.path.dirname(os.path.abspath(__file__))
dest = sys.argv[3] if len(sys.argv) > 3 else os.path.join(here, '..', 'src', 'ONE_Crafting', 'ItemReq.lua')

# Berufe, die Guild Trip kennt (Finder.LINES) – andere Linien (Gravur, Verstaendnis, Gift …) bleiben draussen
PROFS = {164, 165, 171, 197, 202, 333, 185, 129, 186, 182, 393, 356}
# Klassen in Forever: 1–9 und 11 (Druide) -> alle erlaubt = Bits 0–8 + 10
ALL_CLASSES = sum(1 << (i - 1) for i in (1, 2, 3, 4, 5, 6, 7, 8, 9, 11))

parent = {}
with open(skill_csv, encoding='utf-8') as f:
    for row in csv.DictReader(f):
        p = int(row.get('ParentSkillLineID') or 0)
        if p:
            parent[int(row['ID'])] = p

skills, classes = {}, {}
build = os.path.basename(os.path.normpath(wago))
with open(os.path.join(wago, 'ItemSparse_enUS.csv'), encoding='utf-8') as f:
    for row in csv.DictReader(f):
        item = int(row['ID'])
        line = int(row['RequiredSkill'] or 0)
        line = parent.get(line, line)
        rank = int(row['RequiredSkillRank'] or 0)
        if line in PROFS and rank > 0:
            skills[item] = (line, rank)
        mask = int(row['AllowableClass'] or -1)
        if mask > 0 and (mask & ALL_CLASSES) != ALL_CLASSES and (mask & ALL_CLASSES):
            classes[item] = mask & ALL_CLASSES

with open(dest, 'w', encoding='utf-8') as out:
    out.write('-- Voraussetzungen von Gegenstaenden (erzeugt von scripts/build_item_req.py – nicht von Hand aendern).\n')
    out.write('-- Daten: wago.tools Forever-Spieltabellen (Build %s), siehe THIRD_PARTY.md.\n' % build)
    out.write('-- s[Gegenstand] = {Beruf (SkillLine), Fertigkeit}; c[Gegenstand] = Klassen-Maske (Bit 1 = Krieger, 2 = Paladin …)\n')
    out.write('local _, crafting = ...\ncrafting.ItemReq = {s = {\n')
    for item in sorted(skills):
        out.write('[%d]={%d,%d},\n' % (item, skills[item][0], skills[item][1]))
    out.write('}, c = {\n')
    for item in sorted(classes):
        out.write('[%d]=%d,\n' % (item, classes[item]))
    out.write('}}\n')
print('ItemReq: %d mit Beruf, %d nur fuer bestimmte Klassen -> %s' % (len(skills), len(classes), dest))
