local _, classes = ...

-- Baupläne der übrigen Klassen (erster Entwurf aus allgemeinem Spielwissen,
-- 14.11.2026). Wie beim Priester: nur Zauber-Nummern und Stichworte; Namen,
-- Ränge, Werte und Tooltips kommen live aus dem Spiel. Unbekannte Zauber
-- werden ausgegraut und halten ihren Platz frei.
-- Talentpläne fehlen bewusst (Forever hat die Bäume umgebaut) -> "Plan folgt".
-- Situationen: ohne eigene Angaben gilt der Grundplan.
local Data = classes.Data
local WAND = Data.WAND

-- Grundplan einer Ausrichtung aus gemeinsamen Leisten + eigener Kampf-Leiste.
-- add = {[Leiste] = {Plaetze}}: Talent-Faehigkeiten dieser Ausrichtung, hinten
-- angehaengt (ab Taste 9), damit die festen Plaetze 1-8 nie verrutschen.
-- Sie erscheinen erst, wenn das Talent gelernt ist (talent = true), sonst
-- waeren die Karten im Buch zu eng. Hoechstens 3 je Leiste.
local function Build(combat, shared, flow, stats, add, forms)
    local function Join(title, bar, slots)
        local extra = add and add[bar]
        if not extra then return {title = title, bar = bar, slots = slots} end
        local all = {}
        for _, step in ipairs(slots) do all[#all + 1] = step end
        for _, step in ipairs(extra) do all[#all + 1] = {step[1], step[2], talent = true} end
        return {title = title, bar = bar, slots = all}
    end
    local bars = {Join("Kampf", 1, combat)}
    for _, bar in ipairs(shared) do bars[#bars + 1] = Join(bar.title, bar.bar, bar.slots) end
    return {flow = flow, stats = stats, bars = bars, forms = forms}
end

-- Talent-Faehigkeiten aus Forever (Auslese 14.11.2026, Spalte im Talentbaum
-- = Ausrichtung). Viele sind neu in Forever (Nummern ab 399000 bzw. 1000000).

-- ===== Krieger =====
-- 06.12.2026 neu abgeglichen mit den Wowhead-Forever-Guides (Waffen 4.11./18.11., Furor 1.–5.12., Schutz 4.–29.11.;
-- nur Fakten, eigene Worte): neue Fähigkeit Siegesrausch (ab 20) auf jeder Leiste, Schutz mit Heldenhaftem Stoß und
-- Sturmangriff (ab Vorhut-Talent auch in der Verteidigungshaltung), Hilfe-Leiste je Stil (Donnerknall, Rüstung zerreißen,
-- Wirbelwind/Kniesehne bzw. Spöttischer Schlag/Herausforderungsruf). Leisten stehen schon in Tasten-Reihenfolge.
local WARRIOR_HELP = {
    {6673, "Schlachtruf"}, {1160, "Schwächen"}, {2457, "Kampf"}, {71, "Verteid."}, {2458, "Berserker"},
    {676, "Entwaffnen"}, {6552, "Zuschlagen"}, {20252, "Abfangen"}}
local function WarriorShared(extraHelp, extraNeed)
    local help = {}
    for _, st in ipairs(WARRIOR_HELP) do help[#help + 1] = st end
    for _, st in ipairs(extraHelp) do help[#help + 1] = st end
    local need = {{2687, "Wut"}, {5246, "Furcht"}, {871, "Schildwall"}, {1719, "Tollkühn"}, {20230, "Gegenschlag"},
        {18499, "Wut lösen"}}
    for _, st in ipairs(extraNeed or {}) do need[#need + 1] = st end
    need[#need + 1] = {12975, "Letztes", talent = true}
    return {{title = "Notfall", bar = 2, slots = need}, {title = "Hilfe", bar = 3, slots = help}}
end
local WARRIOR_ARMS = {{100, "Start"}, {772, "Blutung"}, {12294, "Haupt"}, {7384, "Überwält."}, {1464, "Füller"},
    {402927, "Sieg"}, {78, "Wut übrig"}, {5308, "Hinrichten"}, {845, "Spalten"}}
local WARRIOR_FURY = {{100, "Start"}, {23881, "Haupt"}, {1680, "Wirbel"}, {7384, "Überwält."}, {772, "Blutung"},
    {402927, "Sieg"}, {78, "Wut übrig"}, {5308, "Hinrichten"}, {845, "Spalten"}}
local WARRIOR_PROT = {{100, "Start"}, {2565, "Block"}, {6572, "Rache"}, {23922, "Schildschlag"}, {7386, "Rüstung"},
    {6343, "Donner"}, {78, "Wut übrig"}, {355, "Spott"}, {72, "Unterbrechen"}, {845, "Spalten"}}
Data.classes.WARRIOR = {
    name = "Krieger", specs = {"Waffen", "Furor", "Schutz"}, defaultSpec = 1,
    roles = {"melee", "melee", "tank"},
    specNotes = {
        "Stabil und mit viel Burst – so levelt die Mehrheit · braucht eine gute Zweihandwaffe.",
        "Viel Schaden mit zwei Waffen, heilt sich über Blutdurst und Bluttrinker · braucht zwei gute Einhandwaffen, richtig stark ab Stufe 40.",
        "Tank: hält große Gruppen und verliert dabei wenig Leben, auch zum Leveln stark · alleine etwas langsamer.",
    },
    build = {
        [1] = Build(WARRIOR_ARMS, WarriorShared({{6343, "Donner"}, {7386, "Rüstung"}, {1680, "Wirbel"}}),
            "Vorher: Schlachtruf, Kampfhaltung · 1 · 2 halten · 3 sobald möglich · 4 wenn es aufleuchtet · 6 nach einem Sieg · 5 als Füller · 7 erst ab 40 Wut · 8 unter 20 % · mehrere: 10, dann 9 · Wirbelwind in der Berserkerhaltung bei vielen",
            {"Stärke", "Ausdauer", "Beweglichkeit"},
            {[1] = {{12292, "Schwünge"}, {1310222, "Aufspießen"}}}),
        [2] = Build(WARRIOR_FURY, WarriorShared({{6343, "Donner"}, {7386, "Rüstung"}, {1715, "Kniesehne"}}),
            "Vorher: Schlachtruf, Berserkerhaltung · 1 aus der Kampfhaltung · 2 sobald möglich · 3 bei Abklingen · 6 nach einem Sieg · 11 bei Abklingen, nicht wenn fast tot · Blutrausch und Berserkerwut bei Abklingen (Wut und Heilung) · 4 in der Kampfhaltung bei wenig Wut · 7 ab 65 Wut · 9 statt 7 bei mehreren · 8 unter 20 % · 10 bei harten Gegnern",
            {"Stärke", "Beweglichkeit", "Ausdauer"},
            {[1] = {{12328, "Todeswunsch"}, {1329555, "Mehr Wut"}}}),
        [3] = Build(WARRIOR_PROT, WarriorShared({{694, "Spott 2"}, {1161, "Alle"}}, {{402927, "Sieg"}}),
            "Vorher: Schlachtruf, Verteidigungshaltung · 1 zum Ziehen · 2 vor Treffern · 3 wenn es aufleuchtet · 4 sobald möglich · 5 bis 5 Stapel · 6 halten · Demoralisierungsruf halten · 7 ab 30 Wut · 10 statt 7 bei mehreren · 9 bei Zaubern · 8 wenn ein Gegner wegläuft · Siegesrausch nach einem Sieg",
            {"Ausdauer", "Rüstung", "Stärke"},
            {[1] = {{12809, "Betäuben"}}}),
    },
    buffs = {{ids = {6673}}},
    tips = {
        {function(p) return p.spec ~= 3 end, "Wut entsteht durch Treffen und Getroffenwerden – Heldenhafter Stoß nur, wenn Wut übrig ist."},
        {function(p) return p.level >= 20 end, "Siegesrausch nach jedem Sieg: heilt 10 % deines Lebens und kostet keine Wut – beim Leveln die beste Pause."},
        {function() return true end, "Im Dungeon tankt der Schutz-Krieger: Verteidigungshaltung und Rüstung zerreißen."},
    },
}

-- ===== Schurke =====
-- 06.12.2026 neu abgeglichen mit den Forever-Guides (Wowhead Stand 2.–5.12. mit denselben Zauber-Nummern,
-- dazu Timesaver, Warcraft Tavern, Icy Veins; nur Fakten, eigene Worte): Scharfe Klinge (ab 24) bei Abklingen in
-- allen drei Stilen; Kampf eröffnet ohne Dolch mit Erdrosseln; Täuschung hält Erdrosseln, Blutung und Todesmal.
-- Jede Ausrichtung hat ihre eigene Kampfleiste, schon in Tasten-Reihenfolge (KEY_OVERRIDE unten = gleich).
local ROGUE_SHARED = {
    {title = "Notfall", bar = 2, slots = {
        {5277, "Ausweichen"}, {2983, "Sprinten"}, {1856, "Weg"}, {1833, "Betäuben"}, {408, "Niere"},
        {2094, "Blenden"}, {1966, "Finte"}}},
    {title = "Hilfe", bar = 3, slots = {
        {921, "Stehlen"}, {6770, "Kopfnuss"}, {1804, "Schloss"}, {1725, "Ablenken"}, {2836, "Fallen"},
        {1842, "Entschärfen"}}},
}
-- Täuschung: Solarplexus wandert auf die Notfall-Leiste, damit Erdrosseln und Blutung vorne Platz haben
local ROGUE_SHARED_SUB = {
    {title = "Notfall", bar = 2, slots = {
        {5277, "Ausweichen"}, {2983, "Sprinten"}, {1856, "Weg"}, {1833, "Betäuben"}, {408, "Niere"},
        {2094, "Blenden"}, {1966, "Finte"}, {1776, "Solarplexus"}}},
    ROGUE_SHARED[2],
}
local ROGUE_ASSA = {{1784, "vorher"}, {8676, "Start"}, {1752, "Punkte"}, {5171, "Tempo"}, {2098, "Finisher"},
    {1329283, "Energie"}, {1766, "Tritt"}, {53, "von hinten"}, {1776, "Solarplexus"}}
local ROGUE_COMBAT = {{1784, "vorher"}, {1752, "Punkte"}, {5171, "Tempo"}, {2098, "Finisher"}, {703, "Start"},
    {1329283, "Energie"}, {1766, "Tritt"}, {1776, "Solarplexus"}}
local ROGUE_SUB = {{1784, "vorher"}, {703, "Start"}, {8676, "Burst"}, {1752, "Punkte"}, {2098, "Finisher"},
    {5171, "Tempo"}, {1943, "Blutung"}, {1329283, "Energie"}, {1766, "Tritt"}}
Data.classes.ROGUE = {
    name = "Schurke", specs = {"Meucheln", "Kampf", "Täuschung"}, defaultSpec = 2,
    roles = {"agile", "agile", "agile"},
    specNotes = {
        "Wird mit Verstümmeln sehr stark, Gifte machen viel Schaden · kein Einsteiger-Stil, weniger robust als Kampf.",
        "Einsteiger-Stil: robust dank Abwehr und Riposte, ein Gegner nach dem anderen · weniger Burst als Täuschung.",
        "Leveln: Burst aus der Verstohlenheit (Hinterhalt, Erdrosseln) · Raid: Blutungen halten (Erdrosseln, Blutung, Todesmal) · braucht Übung.",
    },
    build = {
        [1] = Build(ROGUE_ASSA, ROGUE_SHARED, "Vorher: Gifte auf beide Waffen, 1 · 2 von hinten mit Dolch oder Fieser Trick · 10 für Punkte · 4 bei zweitem Gegner in der Nähe · 6 bei Abklingen · 5 bei 4–5 Punkten · 11 vor 5 bei harten Gegnern · 7 bei Zaubern · nächstes Ziel angreifen, bevor Gnadenlose Angriffe ausläuft",
            {"Kritische Treffer", "Beweglichkeit", "Angriffskraft"},
            {[1] = {{399956, "Verstümmeln"}, {14177, "Kaltblütig"}}}),
        [2] = Build(ROGUE_COMBAT, ROGUE_SHARED, "Vorher: Gifte auf beide Waffen · direkt angreifen oder 1 und Fieser Trick, von hinten auch 5 · 2 für Punkte · 3 bei zweitem Gegner in der Nähe · 4 bei 3–5 Punkten · 6 bei Abklingen · 9 nach Parieren · 10 bei mehreren · 11 als Burst · 7 bei Zaubern",
            {"Kritische Treffer", "Beweglichkeit", "Angriffskraft"},
            {[1] = {{14251, "Riposte"}, {13877, "Klingen"}, {13750, "Adrenalin"}}, [2] = {{14177, "Kaltblütig"}}}),
        [3] = Build(ROGUE_SUB, ROGUE_SHARED_SUB, "Vorher: Gifte auf beide Waffen, 1 · von hinten 3 bei schwachen Gegnern, 2 bei zähen, sonst Fieser Trick · 10 für Punkte · 11 bei Abklingen · 8 bei Abklingen · 6 bei zweitem Gegner in der Nähe · 5 bei 4–5 Punkten · 9 bei Zaubern · Notfall: Verschwinden, dann 3",
            {"Kritische Treffer", "Beweglichkeit", "Angriffskraft"},
            {[1] = {{16511, "Blutsturz"}, {14278, "Geist"}},
             [2] = {{14185, "Vorbereitung"}, {1316709, "Todesmal"}, {14183, "Vorab"}}}),
    },
    buffs = {},
    tips = {
        {function() return true end, "Gifte auf die Waffen nicht vergessen – ab Stufe 20 beim Giftlehrer."},
    },
}

local rogue = Data.classes.ROGUE.build
-- Dungeon/Raid je Ausrichtung (Raid-Eröffnung und Reihenfolge nach den Wowhead-Raidseiten, Stand 1.–5.12.2026)
rogue[1].situations = {
    dungeon = {flow = "Tank zieht zuerst · hinter den Gegner stellen · 10 für Punkte (vorher 3) · 4 mit wenig Punkten halten · 5 bei 4–5 Punkten · 6 bei Abklingen · 7 bei Zaubern · Finte bei Aggro"},
    raid = {flow = "Vorher: Sofortgift auf die Haupthand, Tödliches Gift auf die Nebenhand · Start: 10, Verschwinden und Erdrosseln, 6, 4 · 4 immer halten, am besten mit 1 Punkt · 10 für Punkte · 5 ab 3 Punkten · 11 vor dem ersten 5 mit 5 Punkten · 6 bei Abklingen · 7 bei Zaubern · Finte regelmäßig"},
}
rogue[2].situations = {
    dungeon = {flow = "Tank zieht zuerst · hinter den Gegner stellen · 2 für Punkte · 3 halten · 4 bei 5 Punkten · 6 bei Abklingen · 10 bei mehreren · 7 bei Zaubern · Finte bei Aggro"},
    raid = {flow = "Vorher: Sofortgift auf die Haupthand, Tödliches Gift auf die Nebenhand · Start: 10, 2, Verschwinden und 5, 6, 3, 11, 2 bis 5 Punkte, Kaltblütigkeit und 4 · 3 immer halten, am besten mit 1 Punkt · 2 für Punkte · 4 mit übrigen Punkten · 6 bei Abklingen · 10 und 11 zusammen · 7 bei Zaubern · Finte regelmäßig"},
}
rogue[3].situations = {
    dungeon = {flow = "Tank zieht zuerst · hinter den Gegner stellen · 10 für Punkte (vorher 4) · 8 bei Abklingen · 7 bei zähen Gegnern · 5 bei 4–5 Punkten · 9 bei Zaubern · Finte bei Aggro"},
    raid = {flow = "Vorher: Vorab-Punkte (Konzentration), Sofortgift auf die Haupthand, Tödliches Gift auf die Nebenhand · Start: 11, dann 2, Todesmal, 8, 10, 7 · 2 über 11 erneuern, Verschwinden falls 11 verfehlt · Todesmal bei Abklingen mit 4–5 Punkten, vor 7 · 7 mit 4–5 Punkten halten · 10 für Punkte · 8 bei Abklingen · Zerhäckseln weglassen · 9 bei Zaubern"},
}
-- Waffen je Ausrichtung (06.12.2026, Spieldaten + Wowhead-Guides; nur Hinweis, die Skillung wechselt nie):
-- Meucheln/Hinterhalt/Verstümmeln „Benötigt Dolche“. Kampf-Talent Niedermetzeln: Schwert/Axt Zusatzangriff,
-- Streitkolben ignoriert Rüstung, Dolch/Faust mehr kritische Treffer – Finsterer Stoß trifft mit langsamer Waffe härter.
rogue[1].weapons = {main = {"dagger"}, off = {"dagger"}, dual = true,
    text = "Dolche in beiden Händen – Meucheln, Hinterhalt und Verstümmeln gehen nur mit Dolch.",
    wrong = "Meucheln braucht Dolche: ohne sie fehlen Meucheln, Hinterhalt und Verstümmeln."}
rogue[2].weapons = {main = {"sword1", "axe1", "mace1", "fist"},
    text = "Haupthand: eine langsame Waffe (Schwert, Axt oder Streitkolben) – Finsterer Stoß trifft damit härter. Nebenhand: eine schnelle Waffe.",
    wrong = "Finsterer Stoß trifft mit einer langsamen Haupthand-Waffe (Schwert, Axt, Streitkolben) härter als mit einem gleich guten Dolch."}
rogue[3].weapons = {main = {"dagger"},
    text = "Haupthand: ein Dolch für Hinterhalt aus der Verstohlenheit. Nebenhand: beliebig, gern schnell.",
    wrong = "Ohne Dolch in der Haupthand fehlt Hinterhalt – dann bleibt nur Erdrosseln als Start."}
rogue[3].situations.raid.weapons = {main = {"sword1", "axe1", "mace1", "fist"},
    text = "Raid: Haupthand eine langsame Waffe mit hohem Schaden – Blutsturz trifft damit härter. Nebenhand: eine schnelle Waffe.",
    wrong = "Im Raid trifft Blutsturz mit einer langsamen Haupthand-Waffe härter als mit einem Dolch."}

-- 06.12.2026: Leveln-Plaene nach den Wowhead-Levelseiten (Stand 2.12.). Alle drei starten mit Effiziente Schlaege +
-- Gnadenlose Angriffe; Kampf und Taeuschung exakt in deren Reihenfolge. Meucheln behaelt Verstuemmeln (Wowheads
-- Meucheln-Reihenfolge verweist noch auf einen Zauber vor dem Talent-Umbau), nur der Anfang wie bei Wowhead.
rogue[1].talents = { -- Meucheln
    {13732, 2}, {14144, 2}, {14138, 5}, {14165, 3}, {14156, 3}, {14128, 2}, {14113, 5}, {16513, 5},
    {14179, 5}, {14186, 3}, {14177, 1}, {1329328, 1}, {399956, 1}, {14162, 3}, {13705, 3}, {13713, 3},
    {14251, 1}, {13743, 2}, {14983, 1},
}
rogue[2].talents = { -- Kampf
    {13732, 2}, {14144, 2}, {14162, 3}, {13705, 2}, {13713, 3}, {14251, 1}, {1329265, 2}, {13705, 3},
    {13742, 1}, {30919, 2}, {18427, 3}, {13877, 1}, {13715, 2}, {1310711, 1}, {13960, 1}, {1329284, 5},
    {13750, 1}, {13960, 5}, {14138, 3}, {14165, 3}, {14138, 5}, {14983, 2}, {14128, 2}, {14156, 1}, {14177, 1},
}
rogue[3].talents = { -- Taeuschung: erst Taeuschung bis Blutsturz/Vorbereitung, dann Kampf (Wowhead 2/27/22)
    {13732, 2}, {14144, 2}, {14057, 5}, {14079, 3}, {13958, 1}, {13975, 1}, {14171, 3}, {13976, 2},
    {14278, 1}, {13976, 3}, {14183, 1}, {13975, 2}, {13958, 2}, {16511, 1}, {14185, 1}, {14162, 3},
    {13705, 2}, {13713, 3}, {14251, 1}, {1329265, 2}, {13705, 3}, {13742, 1}, {30919, 2}, {1310711, 1},
    {13742, 2}, {18427, 1}, {13877, 1}, {13715, 2}, {13960, 2}, {1329284, 2},
}

local warrior = Data.classes.WARRIOR.build
warrior[1].situations = {
    dungeon = {flow = "Tank zieht zuerst · 2 halten · 3 sobald möglich · 4 wenn es aufleuchtet · 5 als Füller · mehrere: 10, dann 9 · 7 erst ab 40 Wut · 8 unter 20 %"},
    raid = {flow = "Vorher: Schlachtruf · hinter dem Boss stehen · 2 halten · 3 sobald möglich · 4 wenn es aufleuchtet · 11 vor 5 bei Riesen und Drachkin, sonst danach · 5 als Füller · Rüstung zerreißen auf 5 Stapel, wenn kein Tank es macht · 7 erst ab 40 Wut, nicht unter 20 % · 8 unter 20 % · Tollkühnheit mit Schmuckstück oder unter 20 %"},
}
warrior[2].situations = {
    dungeon = {flow = "Tank zieht zuerst · 2 sobald möglich · 3 bei Abklingen · 9 bei mehreren ab 60 Wut · 7 ab 65 Wut · 4 in der Kampfhaltung bei wenig Wut · 8 unter 20 % · 10 bei harten Gegnern"},
    raid = {flow = "Vorher: Schlachtruf · hinter dem Boss stehen · 8 unter 20 % · 3 bei Abklingen · 2 sobald möglich · 7 ab 65 Wut · Kniesehne ab 85 Wut · 10 mit Abklingzeiten, am besten unter 20 % · Tollkühnheit zusammen mit 10"},
}
warrior[3].situations = {
    dungeon = {flow = "Vorher: Schlachtruf, Verteidigungshaltung · 1 zum Ziehen · 6 auf alle · 4 und 3 aufs Hauptziel · 5 aufs Hauptziel · 10 ab 30 Wut für die anderen · 2 vor Treffern · 8 wenn ein Gegner zum Heiler läuft · Herausforderungsruf, wenn viele lose sind"},
    raid = {flow = "Vorher: Schlachtruf · 2 vor großen Treffern · 3 wenn es aufleuchtet · 4 sobald möglich · 5 auf 5 Stapel · 6 und Demoralisierungsruf halten · 7 ab 30 Wut · 8 bei Tankwechsel · Schildwall und Letztes Gefecht im Notfall"},
}
-- Waffen je Ausrichtung (Wowhead: Waffenmeister wirkt je Waffenart – Axt/Stangenwaffe mehr kritische Treffer,
-- Streitkolben/Stab ignoriert Rüstung, Schwert Extra-Angriff; Beidhändigkeit/Wütende Präzision nur mit zwei Waffen)
warrior[1].weapons = {main = {"sword2", "axe2", "mace2", "polearm", "staff"},
    text = "Eine langsame Zweihandwaffe – Tödlicher Stoß, Zerschmettern und Überwältigen treffen damit härter. Waffenmeister: Axt oder Stangenwaffe mehr kritische Treffer, Streitkolben ignoriert Rüstung, Schwert gibt Extra-Angriffe.",
    wrong = "Waffen kämpft mit einer Zweihandwaffe – mit Einhandwaffen fehlt viel Schaden."}
warrior[2].weapons = {main = {"sword1", "axe1", "mace1", "fist", "dagger"}, off = {"sword1", "axe1", "mace1", "fist", "dagger"}, dual = true,
    text = "Zwei Einhandwaffen, die Haupthand langsam – Beidhändigkeits-Spezialisierung und Wütende Präzision wirken nur mit zwei Waffen. Eine sehr gute Zweihandwaffe geht auch.",
    wrong = "Furor ist auf zwei Einhandwaffen ausgelegt."}
warrior[3].weapons = {main = {"sword1", "axe1", "mace1", "fist", "dagger"}, off = {"shield"},
    text = "Einhandwaffe und Schild – Schildschlag wird mit dem Blockwert stärker. Für viele Gegner (Spalten) lieber eine langsame Einhandwaffe.",
    wrong = "Schutz braucht einen Schild: ohne ihn fehlen Schildschlag, Schildblock und Schildhieb."}
-- Leveln-Pläne 06.12.2026 = Wowhead-Levelseiten in deren Reihenfolge (Waffen 35/16/0, Furor 11/40/0, Schutz 0/19/32)
warrior[1].talents = { -- Waffen
    {12286, 3}, {16462, 2}, {12290, 2}, {12295, 3}, {12834, 3}, {12296, 1}, {12285, 1}, {12163, 3}, {16493, 2},
    {1289682, 2}, {12292, 1}, {1290261, 2}, {12862, 1}, {1290261, 5}, {12862, 2}, {12294, 1}, {12320, 5},
    {1323964, 5}, {12317, 3}, {12323, 1}, {12317, 5}, {12285, 2}, {16462, 5},
}
warrior[2].talents = { -- Furor
    {12320, 5}, {12322, 5}, {12317, 2}, {16487, 3}, {1329555, 1}, {23584, 4}, {12328, 1}, {1323967, 2},
    {23584, 5}, {12317, 3}, {12319, 3}, {1310315, 2}, {23881, 1}, {12317, 5}, {1323963, 3}, {16462, 5},
    {20502, 2}, {20500, 2}, {12290, 2}, {12295, 3}, {12296, 1},
}
warrior[3].talents = { -- Schutz
    {12298, 5}, {12797, 3}, {12287, 2}, {1310316, 2}, {12287, 3}, {12975, 1}, {12792, 1}, {1310317, 1},
    {12792, 3}, {12301, 2}, {12809, 1}, {29787, 3}, {12312, 1}, {16538, 5}, {23922, 1}, {12312, 2},
    {12320, 5}, {12321, 5}, {12317, 5}, {12323, 1}, {16487, 3},
}

-- ===== Jäger =====
-- 06.12.2026 neu abgeglichen mit den Wowhead-Forever-Guides (Autor Docoda, Stand 4.–6.12.; nur Fakten, eigene Worte):
-- Salve (40) und Sprengfalle (34) fehlten, Einlullender Schuss und Frostfalle auf die Notfall-Leiste, Abschreckung
-- (Überleben-Talent) nur noch als Talent-Platz, Falke beschwören zweimal, dann Arkaner Schuss (gleiche Abklingzeit).
-- Leisten stehen schon in Tasten-Reihenfolge (KEY_OVERRIDE HUNTER = gleich).
local function HunterShared(extraNeed)
    local need = {{136, "Tier heilen"}, {5384, "Totstellen"}, {1499, "Falle"}, {781, "Rückzug"}, {3045, "Schnellfeuer"},
        {5116, "Bremsen"}, {13809, "Frostfalle"}, {19801, "Beruhigen"}}
    for _, st in ipairs(extraNeed) do need[#need + 1] = st end
    need[#need + 1] = {19263, "Abschrecken", talent = true}
    return {{title = "Notfall", bar = 2, slots = need},
        {title = "Hilfe", bar = 3, slots = {
            {883, "Tier rufen"}, {982, "Beleben"}, {6991, "Füttern"}, {13165, "Falke"}, {13163, "Affe"},
            {5118, "Gepard"}, {1494, "Aufspüren"}, {1515, "Zähmen"}, {2641, "Freigeben"}}}}
end
local HUNTER_RANGED = {{1130, "Mal"}, {1978, "Biss"}, {3044, "Sofort"}, {19434, "Gezielt"}, {2643, "Mehrere"},
    {1510, "Salve"}, {13813, "Sprengfalle"}, {2973, "Nah"}}
local HUNTER_SV = {{1130, "Mal"}, {1978, "Biss"}, {2973, "Raptor"}, {1495, "Mungo"}, {13795, "Feuerfalle"},
    {2974, "Stutzen"}, {3044, "Sofort"}, {19434, "Gezielt"}, {2643, "Mehrere"}}
Data.classes.HUNTER = {
    name = "Jäger", specs = {"Tierherrschaft", "Treffsicherheit", "Überleben"}, defaultSpec = 1,
    roles = {"hunter", "hunter", "hunter"},
    specNotes = {
        "Am angenehmsten zum Leveln: dein Tier hält die Gegner, du schießt sicher aus der Ferne · weniger eigener Schaden.",
        "Starker eigener Schaden mit Gezieltem und Heckenschützenschuss · braucht viel Mana, weniger verzeihend.",
        "Nahkampf mit Fallen und Streichertritt, dazwischen Schüsse aus der Ferne · beim Leveln bis etwa Stufe 30 schwächer.",
    },
    build = {
        [1] = Build(HUNTER_RANGED, HunterShared({{2974, "Stutzen"}}),
            "Vorher: Aspekt des Falken, Tier bereit · 1 auf das Ziel · Tier greift an · 2 halten · 9 bei Abklingen, zweimal · 3 nach jedem zweiten 9 · 4 bei Abklingen · Schnellfeuer und 10 bei Abklingen · 11 nur zum Betäuben · 5 bei mehreren · 7 bei vielen · 6 bei vielen · Tier verliert Aggro: Erschütternder Schuss oder Eiskältefalle",
            {"Beweglichkeit", "Angriffskraft", "Intelligenz"},
            {[1] = {{1293241, "Falke"}, {19574, "Zorn"}, {19577, "Einschüchtern"}}}),
        [2] = Build(HUNTER_RANGED, HunterShared({{2974, "Stutzen"}}),
            "Vorher: Aspekt des Falken, Tier bereit · 1 · 2 halten · 3 bei Abklingen · 4 bei Abklingen · 9 bei Abklingen, wenn Mana reicht · Schnellfeuer bei Abklingen · 5 bei mehreren · 7 bei vielen · 6 bei vielen · nah: Zurechtstutzen, dann Abstand (unter 8 Meter kein Schuss)",
            {"Beweglichkeit", "Angriffskraft", "Kritische Treffer"},
            {[1] = {{1310687, "Heckenschuss"}, {1299346, "Aura"}, {19503, "Streuschuss"}}}),
        [3] = Build(HUNTER_SV, HunterShared({{1510, "Salve"}, {13813, "Sprengfalle"}}),
            "Vorher: Aspekt des Falken, Tier bereit · 1 · 8 aus der Ferne · 2 wenn er fehlt · 7 bei Abklingen · 3 im Nahkampf vormerken · 4 wenn es aufleuchtet · 5 · 6 · 10 bei Abklingen (gleiche Abklingzeit wie Gezielter Schuss und Mehrfachschuss) · 11 bei Abklingen · wieder raus und von vorn · 9 bei mehreren · Sprengfalle und Salve (30 s Abklingzeit) bei vielen",
            {"Beweglichkeit", "Angriffskraft", "Kritische Treffer"},
            {[1] = {{1317257, "Tritt"}, {1293241, "Falke"}}}),
    },
    buffs = {{ids = {13165}, also = {13163, 5118, 13159, 20043, 13161}}},
    tips = {
        {function() return true end, "Dein Tier ist dein Tank: es greift zuerst an, du schießt danach."},
        {function() return true end, "Einsamer Wolf (ohne Tier) lohnt sich nicht – das Tier hält dir die Gegner vom Leib und macht viel Schaden."},
        {function(p) return p.level >= 10 end, "Bestes Tier für Schaden: Katze oder Raptor; am sichersten: Aasvogel. Gib ihm eine Fokus-Fähigkeit wie Klaue."},
        {function() return true end, "Zwei Fernwaffen in der Tasche: eine schnelle für einzelne Gegner, eine langsame für Mehrfachschuss."},
    },
}
local hunter = Data.classes.HUNTER.build
hunter[1].situations = {
    dungeon = {flow = "Tank zieht zuerst · Tier auf Verteidigen, Knurren aus · 1 aufs Ziel des Tanks · 2 · 9 bei Abklingen, zweimal · 3 danach · 4 · 5 bei mehreren · 7 bei vielen · 6 bei vielen · nie auf Schafe · Totstellen bei Aggro"},
    raid = {flow = "Vorher: Aspekt des Falken · 1 auf den Boss · 2 halten · 9 bei Abklingen, zweimal · 3 danach · 4 bei Abklingen · Schnellfeuer und 10 sofort bei Abklingen (mit Schmuckstück) · Einlullender Schuss bei Raserei · Totstellen bei Aggro"},
}
hunter[2].situations = {
    dungeon = {flow = "Tank zieht zuerst · Tier auf Verteidigen, Knurren aus · 1 aufs Ziel des Tanks · 2 · 3 · 4 · 9 bei langen Kämpfen · 5 bei mehreren · 7 bei vielen · 6 bei vielen · nie auf Schafe · Totstellen bei Aggro"},
    raid = {flow = "Vorher: Aspekt des Falken · 1 auf den Boss · 2 halten · 3 bei Abklingen · 4 bei Abklingen · 9 bei Abklingen · Schnellfeuer sofort bei Abklingen · Einlullender Schuss bei Raserei · Totstellen bei Aggro"},
}
hunter[3].situations = {
    dungeon = {flow = "Tank zieht zuerst · Tier auf Verteidigen, Knurren aus · 1 aufs Ziel des Tanks · 2 · 3 hinter dem Gegner vormerken · 4 wenn es aufleuchtet · 5 · 10 bei Abklingen (gleiche Abklingzeit wie Gezielter Schuss und Mehrfachschuss) · 9 bei mehreren · Sprengfalle und Salve (30 s Abklingzeit) bei vielen · Totstellen bei Aggro"},
    raid = {flow = "Vorher: Aspekt des Wildtiers · 1 auf den Boss · 3 immer vormerken · 4 wenn es aufleuchtet · 5 · 10 bei Abklingen · 11 bei Abklingen · 2 erneuern: kurz raus, Automatischer Schuss, wieder rein · Schnellfeuer bei Abklingen (gilt auch im Nahkampf) · Einlullender Schuss bei Raserei"},
}
-- Waffen: Nahkampfwaffe (die Fernwaffe prüft die Empfehlung nicht)
hunter[1].weapons = {main = {"sword2", "axe2", "polearm", "staff"},
    text = "Nahkampf: eine Zweihandwaffe mit Beweglichkeit – die Werte zählen mehr als der Schaden. Fernkampf: ein schneller Bogen für einzelne Gegner, ein langsamer für Mehrfachschuss.",
    wrong = "Für Fernkampf-Jäger bringt eine Zweihandwaffe mehr Werte als Einhandwaffen."}
hunter[2].weapons = hunter[1].weapons
hunter[3].weapons = {main = {"sword1", "axe1", "mace1", "fist", "dagger"}, off = {"sword1", "axe1", "mace1", "fist", "dagger"}, dual = true,
    text = "Nahkampf: Einhandwaffe und schnelle Nebenhand, z. B. ein Dolch – Vorteil des Raubtiers macht die Nebenhand stärker. Fernwaffe eher langsam. Wer viel zwischen Fern- und Nahkampf wechselt, nimmt eine Zweihandwaffe.",
    wrong = "Überleben im Nahkampf ist auf zwei Einhandwaffen ausgelegt."}
-- Leveln-Pläne 06.12.2026 = Wowhead-Levelseiten (Tierherrschaft 31/16/4, Treffsicherheit 15/36/0, Überleben 16/9/26)
hunter[1].talents = { -- Tierherrschaft
    {19552, 5}, {1223755, 2}, {19583, 3}, {19596, 1}, {19616, 4}, {1293241, 1}, {19616, 5}, {19598, 3},
    {19577, 1}, {19590, 2}, {19598, 5}, {19621, 5}, {19574, 1}, {19426, 5}, {1223984, 5}, {1310661, 3},
    {415405, 2}, {1299346, 1}, {24293, 4},
}
hunter[2].talents = { -- Treffsicherheit (mit Tier, Heckenschützenschuss erst mit dem Raid-Plan)
    {19426, 5}, {1223984, 5}, {415405, 2}, {19416, 3}, {1299346, 1}, {19485, 4}, {1223987, 2}, {19485, 5},
    {19416, 5}, {19507, 5}, {19552, 5}, {1223755, 2}, {19583, 3}, {19596, 1}, {19503, 1}, {19616, 4}, {19454, 5},
}
hunter[3].talents = { -- Überleben
    {24293, 5}, {19159, 2}, {19255, 3}, {19263, 1}, {19290, 3}, {19239, 1}, {19306, 1}, {1310627, 4},
    {1317257, 1}, {440529, 2}, {1310627, 5}, {1310532, 2}, {19552, 5}, {1223755, 2}, {19583, 3}, {19596, 1},
    {19616, 4}, {1293241, 1}, {19426, 5}, {1223984, 4},
}

-- ===== Magier =====
-- Hilfe-Leiste fuer alle Magier (5.12.2026, Nutzer-Abgleich): Eisruestung ab 30 statt Frostruestung,
-- Mana-Edelstein (hoechster bekannter), Teleports der eigenen Fraktion; Magie verstaerken entfaellt (selten).
local MAGE_HELP = {title = "Hilfe", bar = 3, slots = {
    {1459, "Intelligenz"}, {{7302, 168}, "Rüstung"}, {6117, "Magierüstung"}, {587, "Essen"}, {5504, "Wasser"},
    {475, "Fluch weg"}, {130, "Schweben"}, {604, "Dämpfen"}, {{10054, 10053, 3552, 759}, "Edelstein"},
    {{3567, 3561}, "Teleport"}, {{3563, 3562}, "Teleport 2"}}}
-- 06.12.2026 neu abgeglichen mit den Wowhead-Forever-Guides (Arkan/Feuer Foolipe 4.–18.11., Frost Porom 2.–30.11.;
-- nur Fakten, eigene Worte). Eisbarriere/Eisblock/Druckwelle sind Talente -> nur noch Talent-Plätze (zeigen sich, wenn gelernt).
local function MageShared(extra, talents)
    local need = {}
    for _, st in ipairs(extra) do need[#need + 1] = st end
    for _, st in ipairs({{543, "Feuerschutz"}, {6143, "Frostschutz"}}) do need[#need + 1] = st end
    for _, st in ipairs(talents) do need[#need + 1] = {st[1], st[2], talent = true} end
    return {{title = "Notfall", bar = 2, slots = need}, MAGE_HELP}
end
local MAGE_NEED = {{1953, "Blinzeln"}, {1463, "Manaschild"}, {12051, "Mana"}, {2139, "Gegenzauber"}, {118, "Schaf"}}
-- Kampfleisten je Ausrichtung; Auslöser (passive Talente) stehen im Ablauf: Geschosssalve -> Arkane Geschosse,
-- Arkane Konzentration (Freizauber), Aufwärmen -> Pyroschlag, Eisige Finger -> Eislanze.
-- Arkan: Frostblitz Rang 1 ab Stufe 27 (exact = 27): billig und schnell, bremst, löst Geschosssalve aus (Idee aus dem
-- Leveling-Guide von Mr. Ronnet, Nov. 2026); vorher der höchste Rang als Hauptzauber.
local MAGE_ARCANE = {{116, "Bremsen", exact = 27}, {5143, "Salve"}, {2136, "Erledigen"}, {122, "Einfrieren"}, {2120, "Mehrere"},
    {WAND, "Sparen"}, {1449, "Nah"}, {10, "Blizzard"}}
local MAGE_FIRE = {{133, "Füller"}, {2136, "Sofort"}, {2948, "Versengen"}, {122, "Einfrieren"}, {5143, "Salve"},
    {WAND, "Sparen"}, {2120, "Mehrere"}, {116, "Bremsen"}}
-- Frost: Eislanze gleich neben Frostblitz (Taste 2, ausgegraut bis gelernt); Feuerschlag teilt sich die 8 s Abklingzeit
-- mit Eislanze. Arkane Geschosse fallen weg (Wowhead-Frost nimmt keine Geschosssalve), dafür Eisbarriere als Talent-Platz:
-- in Forever Teil des Ablaufs (Buff der Barriere halten).
local MAGE_FROST = {{116, "Füller"}, {1312002, "Eislanze"}, {122, "Einfrieren"}, {120, "Kegel"}, {WAND, "Sparen"},
    {2136, "Sofort"}, {1953, "Blinzeln"}, {2139, "Gegenzauber"}, {10, "Blizzard"}}
Data.classes.MAGE = {
    name = "Magier", specs = {"Arkan", "Feuer", "Frost"}, defaultSpec = 3,
    -- Kurz: Vor- und Nachteile je Spielstil (Auswahl auf der Klassen-Seite)
    specNotes = {
        "Bester Magier zum Leveln: Arkaner Zorn, kostenlose Geschosse und Blizzard per Freizauber, kaum Pausen · richtig stark erst ab Stufe 20–27, Arkanschlag nur sparsam.",
        "Hoher Schaden aus großer Entfernung, Pyroschlag nach Aufwärmen · wenig Mana, schwach gegen viele Gegner, braucht gute Ausrüstung.",
        "Am sichersten: bremsen, einfrieren, Eislanze – ideal zum Leveln allein · schwach gegen frostimmune Gegner.",
    },
    build = {
        [1] = Build(MAGE_ARCANE, MageShared(MAGE_NEED, {{12042, "Arkane Macht"}, {11366, "Pyroschlag"}}),
            "Ab Stufe 27 – vorher: Arkane Intelligenz, Frostrüstung (ab 34 Magierrüstung) · 10 zum Eröffnen · 2 sofort bei Geschosssalve oder Freizauber · 9 höchstens zweimal (danach zu teuer) · 1 bis 10 wieder bereit (Rang 1 bremst) · 3 bei Abklingen, wenn Mana reicht · 4 wenn er nah ist, dann zurückgehen · 6 zum Erledigen · 7 bei mehreren nah · 11 bei zähen Gegnern, dann 10",
            {"Intelligenz", "Ausdauer", "Zauberschaden"},
            {[1] = {{400574, "Aufladen"}, {1326079, "Zorn"}, {12043, "Sofort"}}}),
        [2] = Build(MAGE_FIRE, MageShared(MAGE_NEED, {{11113, "Druckwelle"}}),
            "Vorher: Arkane Intelligenz, Frostrüstung (ab 34 Magierrüstung) · 9 vorab und bei 3x Aufwärmen · 2 bei Abklingen · 5 bei Geschosssalve (ab 36) · 1 Füller · 4 wenn er nah ist, dann Blinzeln · 7 vorab bei vielen, dann Arkane Explosion · 6 bei leerem Mana",
            {"Zauberschaden", "Intelligenz", "Willenskraft"},
            {[1] = {{11366, "Pyroschlag"}, {11129, "Verbrennung"}, {400574, "Aufladen"}}}),
        [3] = Build(MAGE_FROST, MageShared({{1463, "Manaschild"}, {12051, "Mana"}, {118, "Schaf"}, {1449, "Mehrere"}}, {{11958, "Eisblock"}}),
            "Vorher: Arkane Intelligenz, Frostrüstung (ab 30 Eisrüstung) · 1 vorab und weiter, solange er läuft · 6 wenn er ankommt oder zum Erledigen · 2 wenn eingefroren oder bei Eisigen Fingern · 3 wenn er nah ist, dann weggehen · 4 wenn eingefroren, bei Eisigen Fingern oder 3+ Winterkälte · 11 halten (ab 42) · 10 setzt 4 zurück (ab 34) · 5 zum Erledigen und bei leerem Mana · 9 nur zum Wegziehen bei vielen · weg: 7 · Zauber unterbrechen: 8",
            {"Zauberschaden", "Intelligenz", "Willenskraft"},
            {[1] = {{12472, "Kälte"}, {11426, "Barriere"}}}),
    },
    buffs = {{ids = {1459}, also = {23028}}, {ids = {168}, also = {7302, 6117}}},
    tips = {
        {function() return true end, "Essen und Wasser selbst herbeizaubern – vor jeder Spielrunde gleich viel, dann spielst du ohne Pausen."},
        {function(p) return p.spec ~= 3 end, "Geschosssalve (Talent): nach Arkanschlag, Arkanem Zorn, Feuerball oder Frostblitz leuchtet Arkane Geschosse – dann sofort wirken, kostet nichts."},
        {function(p) return p.spec == 1 end, "Arkan: Waffenverzauberung „Offenbarung“ (etwa 3–4 Gold) – trifft ein Zauber nicht kritisch, trifft der nächste sicher kritisch; laut Spielerberichten hält das über den ganzen Blizzard."},
        {function(p) return p.spec == 1 end, "Arkan: Intelligenz vor Zauberschaden – Arkaner Zorn wird mit jedem Punkt Mana stärker."},
        {function() return true end, "Hervorrufung nicht aufheben: beim Leveln immer nutzen, sobald das Mana knapp wird."},
        {function() return true end, "Erste Hilfe lernen: Magier können sich nicht heilen, Verbände sparen Pausen."},
    },
}
-- Situationen: Dungeon (mehrere Gegner, Tank zieht) und Raid (Stufe 60)
local mage = Data.classes.MAGE.build
mage[1].situations = {
    dungeon = {flow = "Tank zieht zuerst · 10 bei Abklingen · 2 bei Geschosssalve oder Freizauber · 9 höchstens zweimal · 5 vorab bei vielen Gegnern · 7 bei mehreren nah · 8 bei Freizauber und vielen Gegnern · Hervorrufung bei wenig Mana"},
    raid = {flow = "Vorher: 10 vorab · 9 bis 4 Ladungen, dann Arkane Macht und 11 · Pyroschlag bei 3x Aufwärmen · 3 bei Abklingen · 2 bei Geschosssalve · 9 bis 4 Ladungen · 10 bei Abklingen · sonst Versengen · Hervorrufung erst kurz vor leerem Mana"},
}
mage[2].situations = {
    dungeon = {flow = "Tank zieht zuerst · 9 bei 3x Aufwärmen · 2 bei Abklingen · 5 bei Geschosssalve · 1 Füller · 7 vorab bei vielen, dann Arkane Explosion · Druckwelle, wenn sie nah sind"},
    raid = {flow = "Vorher: 9 vorab · 3 hält 5 Stapel · 11 auf 1 Ladung halten · 9 bei 3x Aufwärmen · 2 bei Abklingen · 5 bei Geschosssalve · 1 Füller (3, wenn 2 gleich wieder bereit ist) · 10 bei vollen Versengen-Stapeln und Aufwärmen, mit Schmuckstücken"},
}
mage[3].situations = {
    dungeon = {flow = "Tank zieht zuerst · 11 vorab · 1 Füller · 2 bei Eisigen Fingern · 4 bei 5 Stapeln Winterkälte oder Eisigen Fingern · 11 erneuern, wenn sie fällt · 9 bei vielen, nie im Nahkampf · 10 wenn 4 noch lange abklingt · 8 gegen Zauberer"},
    raid = {flow = "Vorher: 11 kurz vor dem Ziehen, 1 vorab · nah am Boss stehen (für 4) · 10 wenn 4 noch lange abklingt · 4 bei 5 Stapeln Winterkälte · 2 bei Eisigen Fingern (1 davor in die Warteschlange) · 11 halten, ihr Buff darf nie auslaufen · 1 Füller · Hervorrufung nur zwischen den Kämpfen"},
}
mage[1].stages = { -- Leveln ab Stufe 1 (Lernstufen aus den Spieldaten 70959: Frostblitz 4, Feuerschlag 6,
    -- Geschosse 8, Frostnova 10, Arkane Explosion 14, Flammenstoß 16, Blizzard 20, Magierrüstung 34; Talente laut Plan)
    {upTo = 3, flow = "Stufe 1–3 – vorher: Frostrüstung, Arkane Intelligenz · Feuerball bis tot (liegt schon auf der Leiste) · ab Stufe 4 Frostblitz · Mana knapp: essen und trinken"},
    {upTo = 9, flow = "Stufe 4–9 – vorher: Frostrüstung, Arkane Intelligenz · 1 bis tot (bremst, Nahkämpfer erreichen dich kaum) · fast tot: 3 (ab 6) · ab 8: 2 bei vollem Mana · Mana knapp: 6, sobald du einen Zauberstab hast · Wasser herbeizaubern ab 4"},
    {upTo = 19, flow = "Stufe 10–19 – vorher: Frostrüstung, Arkane Intelligenz · 1 Füller · nah: 4, zurückgehen, weiter 1 · Geschosssalve (ab 16): sofort 2 · fast tot: 6 oder 3 · mehrere nah: 7 (ab 14) · Mana knapp: 6"},
    {upTo = 26, flow = "Stufe 20–26 – vorher: Frostrüstung, Arkane Intelligenz · 9 zweimal (ab 21, nicht öfter, sonst zu teuer) · dann 1 bis tot · Geschosssalve oder Freizauber (ab 23): sofort 2 · nah: 4, zurückgehen · fast tot: 6 · Mana knapp: 6"},
}
-- Waffen: kein Talent hängt an der Waffenart -> nur ein Tipp, keine Prüfung
local MAGE_WEAPONS = {text = "Ein Stab mit Zauberschaden (Verzauberung bis +65 Zauberschaden) oder Einhandwaffe + Nebenhand mit Intelligenz – es zählen die Werte, nicht der Waffenschaden. Dazu ein Zauberstab."}
mage[1].weapons, mage[2].weapons, mage[3].weapons = MAGE_WEAPONS, MAGE_WEAPONS, MAGE_WEAPONS
-- Leveln-Pläne 06.12.2026 = Wowhead-Levelseiten (Reihenfolge = ein Punkt je Stufe; {Talent, Zielrang}).
mage[1].talents = { -- Arkan 36/12/3: erst 2 Punkte Zauberstab, dann Mana-Talente, später Feuer
    {6057, 2}, {29438, 1}, {11237, 3}, {400588, 2}, {11210, 2}, {11237, 5}, {400574, 1}, {11213, 5},
    {1326079, 1}, {18462, 3}, {29438, 2}, {11232, 5}, {12043, 1}, {11242, 3}, {15058, 3}, {11069, 5},
    {18459, 5}, {12042, 1}, {29438, 3}, {11247, 2}, {11078, 2},
}
mage[2].talents = { -- Feuer 18/31/2
    {11069, 5}, {29438, 1}, {18459, 5}, {11366, 1}, {11078, 2}, {11119, 5}, {400624, 1}, {11237, 5},
    {400588, 2}, {11210, 2}, {11100, 2}, {11115, 3}, {11083, 3}, {11124, 3}, {11129, 1}, {29438, 2},
    {11213, 5}, {400574, 1}, {18462, 3},
}
mage[3].talents = { -- Frost 7/0/44
    {6057, 2}, {11070, 5}, {11071, 3}, {29438, 2}, {1312002, 1}, {11185, 1}, {11207, 5}, {11170, 3},
    {400647, 2}, {12472, 1}, {11190, 3}, {11180, 5}, {11426, 1}, {11958, 1}, {29438, 3}, {11185, 3},
    {11160, 3}, {11175, 3}, {16757, 2}, {28574, 3}, {11210, 2},
}

-- ===== Hexenmeister =====
-- 06.12.2026 neu abgeglichen mit den Wowhead-Forever-Guides (Autor Zephan, Gebrechen 11.11./5.12., Dämonologie und
-- Zerstörung 4.11.; nur Fakten, eigene Worte). Forever: Banne (Pein, Verdammnis) und Flüche (Elemente, Tollkühnheit …)
-- gleichzeitig; Fluch der Elemente ab 40 als erster Fluch; Höllenfeuer Pflicht im Dungeon; Leerwandler bis 20, dann Sayaad.
-- Leisten stehen schon in Tasten-Reihenfolge (KEY_OVERRIDE WARLOCK = gleich).
local WARLOCK_NEED = {
    {1454, "Aderlass"}, {755, "Tier heilen"}, {6789, "Todesmantel"}, {5484, "Heulen"}, {6229, "Zauberschutz"},
    {1120, "Splitter"}, {{1311680, 1311677, 1311676, 1490}, "Elemente"}, {704, "Tollkühn"}, {603, "Verdammnis"},
    {5697, "Atem"}}
local WARLOCK_SHARED = {
    {title = "Notfall", bar = 2, slots = WARLOCK_NEED},
    {title = "Hilfe", bar = 3, slots = {
        {688, "Wichtel"}, {697, "Leerwandler"}, {712, "Sukkubus"}, {691, "Teufelsjäger"}, {687, "Haut"},
        {706, "Rüstung"}, {6201, "Stein"}, {693, "Seelenstein"}}},
}
local WARLOCK_AFF = {{172, "DoT"}, {980, "Pein"}, {348, "Feuerbrand"}, {689, "Leben"}, {686, "Füller"},
    {WAND, "Sparen"}, {5782, "Furcht"}, {711, "Mehrere"}}
local WARLOCK_DEMO = {{5676, "Brandmal"}, {172, "DoT"}, {980, "Pein"}, {348, "Feuerbrand"}, {689, "Leben"},
    {WAND, "Sparen"}, {686, "Füller"}, {5782, "Furcht"}, {711, "Mehrere"}, {6353, "Seelenfeuer"}}
local WARLOCK_DESTRO = {{348, "Start"}, {980, "Pein"}, {172, "DoT"}, {689, "Leben"}, {686, "Füller"},
    {WAND, "Sparen"}, {5782, "Furcht"}, {711, "Mehrere"}}
Data.classes.WARLOCK = {
    name = "Hexenmeister", specs = {"Gebrechen", "Dämonologie", "Zerstörung"}, defaultSpec = 1,
    specNotes = {
        "Am einfachsten: Schaden über Zeit, auch im Laufen, zwei Gegner gleichzeitig · braucht Geduld bis zum Tod des Gegners.",
        "Schnelle Kills mit Sayaad und Brandmal, ab 40 mit Dämonischem Pakt · bis Stufe 25 wie Gebrechen spielen.",
        "Viel Burst, stark im Dungeon · allein beim Leveln am langsamsten, hoher Manaverbrauch.",
    },
    build = {
        [1] = Build(WARLOCK_AFF, WARLOCK_SHARED,
            "Vorher: Dämonenrüstung, Sayaad · Tier vor · Fluch der Elemente (ab 40, Leiste 2) · 1 · 2 bei zähen Gegnern · 3 bei viel Leben · 9 (ab 37) · 4 als Füller, heilt dich · 10 statt 4, wenn 1, 2 und 9 laufen und Leben und Mana fast voll sind (ab 47) · 5 sofort bei Einbruch der Nacht · 6 zum Erledigen · zweiter Gegner: 1 und 2 drauf, dann 7 · Leben > Mana: Aderlass",
            {"Zauberschaden", "Intelligenz", "Ausdauer"},
            {[1] = {{18265, "Entzug"}, {1316697, "Zermürben"}, {18288, "Verstärken"}}}),
        [2] = Build(WARLOCK_DEMO, WARLOCK_SHARED,
            "Vorher: Dämonenrüstung, Sayaad · Tier vor · 1 auf das Ziel des Dämons, erneuern, wenn das Brandmal weg ist · Fluch der Elemente (ab 40, Leiste 2) · 2 · 3 · 4 nur bei dicken Gegnern · 5 als Füller, heilt dich · 6 zum Erledigen · ab 40: Wichtel opfern, dann Sayaad rufen (der Pakt hält den Bonus) · Leben > Mana: Aderlass",
            {"Zauberschaden", "Ausdauer", "Intelligenz"},
            {[3] = {{18788, "Opferung"}, {19028, "Verbindung"}, {18708, "Schnell rufen"}}}),
        [3] = Build(WARLOCK_DESTRO, WARLOCK_SHARED,
            "Vorher: Dämonenrüstung, Sayaad · Tier vor, kurz warten · Fluch der Elemente (ab 40, Leiste 2) · 1 · 9 nach dem vorletzten Tick von 1 oder wenn es tötet · 2 bei zähen Gegnern · 3 nur bei langen Kämpfen · 11 als Füller (ab 40), sonst 4 · 5 statt 4, wenn Mana übrig ist · 10 zum Erledigen · Leben > Mana: Aderlass",
            {"Zauberschaden", "Intelligenz", "Ausdauer"},
            {[1] = {{1293817, "Feuersbrunst"}, {17877, "Schattenbrand"}, {412758, "Verbrennen"}}}),
    },
    buffs = {{ids = {706}, also = {687}}},
    tips = {
        {function() return true end, "Mit Aderlass Leben in Mana tauschen, dann mit Blutsauger zurückholen – kaum Pausen."},
        {function() return true end, "Zwei Gegner: den zweiten mit DoTs belegen und fürchten, während dein Dämon den ersten hält."},
        {function(p) return p.level >= 20 end, "Ab 20 den Sayaad nehmen – er macht viel mehr Schaden; den Leerwandler nur, wenn es eng wird."},
        {function(p) return p.level >= 40 end, "In Forever passen ein Bann (Pein oder Verdammnis) und ein Fluch (Elemente, Tollkühnheit …) gleichzeitig auf ein Ziel."},
    },
}
local warlock = Data.classes.WARLOCK.build
warlock[1].situations = {
    dungeon = {flow = "Tank zieht zuerst · 1 auf jeden · 2 auf jeden, der länger lebt · 11 vor 2 bei Bossen · 9 aufs Hauptziel · 10 aufs Hauptziel als Füller · 8 bei vielen nah, wenn sie schnell sterben · 5 sofort bei Einbruch der Nacht · Seelenstein auf den Heiler · Leben > Mana: Aderlass"},
    raid = {flow = "Vorher: Wichtel opfern · 5 so, dass er kurz nach dem Tank trifft · 11 · 2 gleich danach · Fluch nach Absprache (Elemente oder Tollkühnheit, Leiste 2) · 1 · 9 · 10 als Füller, stoppen, wenn etwas fällig ist · 5 nur bei Einbruch der Nacht · Aderlass direkt nach vollem 10, unter etwa 40 % Mana · nie Verdammnis · Todesmantel in der letzten Sekunde"},
}
warlock[2].situations = {
    dungeon = {flow = "Tank zieht zuerst · Dämon greift das Ziel des Tanks an · 1 auf dasselbe Ziel, Brandmal halten · 2 · 3 · 4 · 9 bei vielen nah · Feuerregen, wenn sie nicht nah sind · Seelenstein auf den Heiler"},
    raid = {flow = "Vorher: 10 so, dass es beim Ziehen trifft · Dämon mit dem ersten Zauber schicken · 1 wenn das Brandmal fehlt, sonst als Füller · Verdammnis bei langem Restkampf, sonst 3 · Fluch nach Absprache · 4 · 10 unter 35 % (Dezimierung) · 2 · Aderlass in Lücken"},
}
warlock[3].situations = {
    dungeon = {flow = "Tank zieht zuerst · Fluch nach Absprache · 1 · 3 · 9 bei Abklingen · 10 bei Abklingen · 11 als Füller (vorher 5) · 8 bei vielen nah · Feuerregen, wenn sie nicht nah sind · Furcht nie im Dungeon"},
    raid = {flow = "Vorher: Seelenfeuer so, dass es beim Ziehen trifft (zwei Seelensplitter bereit) · Verdammnis bei langem Restkampf, sonst 2 · Fluch nach Absprache · 1 · 3 · 9 bei Abklingen · 10 bei Abklingen · Aderlass in Lücken · 11 Füller · Todesmantel kurz vor Schluss"},
}
local WARLOCK_WEAPONS = {text = "Ein Stab mit teurer Zauberschaden-Verzauberung (bis +65) ist am besten; ohne sie ist Einhandwaffe + Nebenhand mit der Verzauberung „Offenbarung“ besser. Dazu ein Zauberstab – vor Stufe 30 dein Füller."}
warlock[1].weapons, warlock[2].weapons, warlock[3].weapons = WARLOCK_WEAPONS, WARLOCK_WEAPONS, WARLOCK_WEAPONS
-- Leveln-Pläne 06.12.2026 = Wowhead-Levelseiten (Gebrechen „ohne Umskillen“ 41/7/3, Dämonologie 20/31/0;
-- Zerstörung: der Dungeon-Plan mit Verbrennen ab 40 – der Solo-Plan der Seite ergab keine 51 Punkte)
warlock[1].talents = {
    {17810, 5}, {18174, 3}, {18769, 5}, {1225214, 2}, {403511, 3}, {18288, 1}, {18827, 2}, {18174, 5},
    {427712, 3}, {18182, 1}, {18265, 1}, {17804, 3}, {18182, 2}, {18271, 5}, {1316697, 1}, {1310949, 5},
    {17783, 3}, {18094, 2}, {17793, 3},
}
warlock[2].talents = {
    {18769, 5}, {1225214, 2}, {18731, 3}, {18709, 2}, {18754, 3}, {1293695, 3}, {18788, 1}, {18708, 1},
    {19028, 1}, {412732, 3}, {18697, 1}, {23785, 5}, {425464, 1},
    {17810, 5}, {18182, 2}, {18174, 5}, {403511, 3}, {427712, 3}, {18288, 1}, {1310949, 1},
}
warlock[3].talents = {
    {17788, 5}, {18119, 5}, {17877, 1}, {17778, 3}, {17959, 1}, {1293817, 1}, {17927, 3}, {17959, 2},
    {1225228, 1}, {412751, 3}, {17959, 3}, {426316, 5}, {412758, 1}, {18694, 3}, {18174, 5}, {17810, 5},
    {18288, 1}, {427712, 3}, {18182, 2}, {1310949, 1},
}

-- ===== Paladin =====
-- 06.12.2026 nach Wowhead Forever (Vergeltung 24.11., Schutz 2.–6.11., Heilig 4./29.11.): Leisten in Tasten-
-- Reihenfolge. Forever: Urteil verbraucht das Siegel nicht mehr; Heiliger Stoss ab 6; Siegel der Wut = Tank-Siegel
-- (ab 10); Stimme der Wahrheit ab 20; Entfesselter Zorn ist passiv (Stapel), darum kein Leisten-Platz.
local PALADIN_SHARED = {
    {title = "Notfall & Heilung", bar = 2, slots = {
        {19750, "Schnell"}, {635, "Viel"}, {498, "Gottesschutz"}, {642, "Gottesschild"}, {633, "Handauflegen"},
        {1022, "Schützen"}, {1152, "Läutern"}, {4987, "Reinigen"}}},
    {title = "Hilfe", bar = 3, slots = {
        {19740, "Macht"}, {19742, "Weisheit"}, {20217, "Könige"}, {465, "Hingabe"}, {7294, "Vergeltung"},
        {19746, "Konzentr."}, {7328, "Erlösung"}, {1044, "Freiheit"}, {25780, "Zorn"}, {1310897, "Stimme"}}},
}
-- Heilig: Schaden beim Leveln mit Rechtschaffenheit, in Gruppen Siegel der Weisheit fuers Mana
local PALADIN_HOLY = {{21084, "Siegel"}, {20271, "Urteil"}, {679, "Heil. Stoß"}, {26573, "Weihe"}, {21082, "Eröffnen"},
    {879, "Untote"}, {24275, "unter 20 %"}, {1105, "Weisheit"}, {853, "Betäuben"}}
-- Schutz: Siegel der Wut halten (Spott per Urteil), vor Stufe 10 Rechtschaffenheit
local PALADIN_PROT = {{1311649, "Tank-Siegel"}, {20271, "Urteil"}, {26573, "Weihe"}, {679, "Heil. Stoß"}, {879, "Untote"},
    {853, "Betäuben"}, {24275, "unter 20 %"}, {21084, "Rechtsch."}}
-- Vergeltung: Siegel des Befehls (Talent ab 20), Kreuzfahrer + Urteil zum Eroeffnen, Rechtschaffenheit
-- vor 20 und fuer Entfesselten Zorn (ab 40); Betaeuben ersetzt die Konzentrationsaura auf der Hilfe-Leiste
local PALADIN_RET = {{20375, "Befehl"}, {20271, "Urteil"}, {679, "Heil. Stoß"}, {26573, "Weihe"}, {21082, "Eröffnen"},
    {879, "Untote"}, {24275, "unter 20 %"}, {21084, "Rechtsch."}}
local PALADIN_RET_SHARED = {PALADIN_SHARED[1], {title = PALADIN_SHARED[2].title, bar = 3, slots = {}}}
for _, step in ipairs(PALADIN_SHARED[2].slots) do
    table.insert(PALADIN_RET_SHARED[2].slots, step[1] == 19746 and {853, "Betäuben"} or step)
end
Data.classes.PALADIN = {
    name = "Paladin", specs = {"Heilig", "Schutz", "Vergeltung"}, defaultSpec = 3,
    roles = {"healer", "tank", "melee"},
    specNotes = {
        "Heiler mit Lichtblitz, Heiligem Licht und ab 40 Heiligem Schock · beim Leveln langsamer, Schaden kommt aus Siegel und Urteil.",
        "Tank für große Gruppen mit Weihe und Heiligem Schild, braucht einen Schild · alleine langsamer, braucht Zauberschaden.",
        "Am einfachsten: sparsam mit Mana, langsame Zweihandwaffe, Siegel des Befehls macht viel Burst · wenig Fernkampf.",
    },
    build = {
        [1] = Build(PALADIN_HOLY, PALADIN_SHARED, "Vorher: Segen der Macht, Vergeltungsaura · 5 und 2 zum Eröffnen bei zähen Gegnern · 1 an · 2 bei Abklingen · 3 bei Abklingen · 6 gegen Untote und Dämonen · 7 unter 20 % · 4 bei mehreren · 9 bei Zauberern · Heilen: Leiste 2, ab 40 Heiliger Schock · in Gruppen: 8 statt 1 für Mana",
            {"Zauberschaden", "Intelligenz", "Ausdauer"},
            {[2] = {{1311606, "Schock"}, {20216, "Gunst"}, {1310911, "Lichtwacht"}}, [3] = {{1328548, "Eid"}}}),
        [2] = Build(PALADIN_PROT, PALADIN_SHARED, "Vorher: Segen der Könige, Vergeltungsaura, Zorn der Gerechtigkeit · 1 an (vor Stufe 10: 8) · 2 zum Ziehen, dann bei Abklingen · 9 bei Abklingen (Talent, mit Schild) · 4 bei Abklingen · 3 bei mehreren, wenn Mana reicht · 5 gegen Untote und Dämonen · 6 bei Zauberern · 7 unter 20 %, nur bei einem Gegner · 10 setzt 2 zurück",
            {"Zauberschaden", "Ausdauer", "Intelligenz"},
            {[1] = {{20925, "Heil. Schild"}, {1310994, "Schnell-Urteil"}}, [2] = {{1311015, "Bollwerk"}}}),
        [3] = Build(PALADIN_RET, PALADIN_RET_SHARED, "Vorher: Segen der Macht, Vergeltungsaura · 5 und 2 zum Eröffnen bei zähen Gegnern · 1 an (vor Stufe 20: 8) · 2 bei Abklingen · 3 bei Abklingen · 7 unter 20 % · 6 gegen Untote und Dämonen · 4 bei mehreren, wenn Mana reicht · Entfesselter Zorn mit 3 Stapeln (ab 40): 8 für einen Schlag, dann 1 · 9 oder Betäuben, dann 2 (Befehl trifft doppelt)",
            {"Stärke", "Ausdauer", "Zauberschaden"},
            {[1] = {{20066, "Buße"}}}),
    },
    buffs = {{ids = {19740}, also = {19742, 20217, 1038, 19977, 20911}}, {ids = {465}, also = {7294, 19746, 19876, 19888, 19891, 20218}}},
    tips = {
        {function(p) return p.spec == 2 end, "Schutz: Urteil kostet keine globale Abklingzeit – zusammen mit Heiliger Stoß drücken, das spart Mana."},
        {function(p) return p.spec == 3 end, "Vergeltung: langsame Zweihandwaffe – Siegel des Befehls und Heiliger Stoß richten sich nach dem Waffenschaden."},
        {function() return true end, "Immer ein Siegel aktiv halten – in Forever verbraucht das Urteil es nicht mehr."},
    },
}
local PALADIN_HOLY_WEAPONS = {text = "Einhandwaffe und Schild oder Nebenhand mit Heilung und Intelligenz – es zählen die Werte, nicht der Waffenschaden. Beim Leveln reicht jede Waffe zum Mitschlagen."}
Data.classes.PALADIN.build[1].weapons = PALADIN_HOLY_WEAPONS
Data.classes.PALADIN.build[2].weapons = {main = {"sword1", "axe1", "mace1"}, off = {"shield"},
    text = "Einhandwaffe und Schild – Heiliger Schild und der Schutz des Tank-Siegels brauchen den Schild. Ab mittlerer Stufe Waffen mit Zauberschaden, das Tempo ist egal.",
    wrong = "Schutz braucht einen Schild: ohne ihn fehlen Heiliger Schild und der Schutz des Tank-Siegels."}
Data.classes.PALADIN.build[3].weapons = {main = {"sword2", "axe2", "mace2", "polearm"},
    text = "Eine langsame Zweihandwaffe (Tempo 2,8 oder langsamer) mit hohem Schaden – Siegel des Befehls und Heiliger Stoß richten sich nach dem Waffenschaden. Mit Einhandwaffe und Schild bleibt Rechtschaffenheit das bessere Siegel.",
    wrong = "Vergeltung kämpft mit einer Zweihandwaffe – mit einer Einhandwaffe fehlt viel Schaden."}

-- ===== Schamane =====
-- 06.12.2026 nach Wowhead Forever (Verstaerkung 29.10.–6.12., Elementar 22.11.–5.12., Wiederherstellung 1.–24.11.):
-- Leisten in Tasten-Reihenfolge. Forever: Feuernova ist ein Zauber um das eigene Feuertotem (408341, ab 12, braucht
-- ein Feuertotem); kein Beidhaendig fuer Schamanen; Lavaeruption steht in keinem Guide und nicht beim Lehrer – raus.
local SHAMAN_SHARED = {
    {title = "Notfall & Heilung", bar = 2, slots = {
        {8004, "Schnell"}, {331, "Viel"}, {1064, "Kettenheilung"}, {2645, "Geisterwolf"}, {2484, "Erdbindung"},
        {8143, "Erdstoß"}, {5394, "Heilung"}}},
    {title = "Hilfe", bar = 3, slots = {
        {324, "Schild"}, {8017, "Felsbeißer"}, {8024, "Flamme"}, {8232, "Windzorn"}, {8071, "Steinhaut"},
        {5675, "Manaquelle"}, {526, "Gift weg"}, {2008, "Beleben"}, {8512, "Windzorn-Totem"}}},
}
local SHAMAN_ELE = {{403, "Füller"}, {8050, "Dauer"}, {3599, "Totem"}, {421, "Kette"}, {8042, "Unterbrechen"},
    {8056, "Bremsen"}, {408341, "Nova"}, {8190, "Magma"}}
local SHAMAN_ENH = {{403, "Ziehen"}, {17364, "Sturmschlag"}, {8050, "Dauer"}, {8042, "Füller"}, {3599, "Totem"},
    {8075, "Stärke"}, {408341, "Nova"}, {8190, "Magma"}, {8056, "Bremsen"}}
local SHAMAN_RESTO = {{403, "Start"}, {8050, "Dauer"}, {8042, "Unterbrechen"}, {3599, "Totem"}, {8075, "Stärke"},
    {8056, "Bremsen"}, {408341, "Nova"}, {421, "Kette"}}
Data.classes.SHAMAN = {
    name = "Schamane", specs = {"Elementar", "Verstärkung", "Wiederherstellung"}, defaultSpec = 2,
    roles = {"caster", "melee", "healer"},
    specNotes = {
        "Fernkampf mit Blitzschlag und Flammenschock, ab etwa 48 Blitzbeherrschung · früh langsam, braucht viel Mana.",
        "Bester Weg zum Leveln: starker Nahkampf mit Zweihandwaffe, beweglich · in Forever ohne Beidhändigkeit.",
        "Gruppenheiler mit Springflut, Kettenheilung und Totems · zum Leveln allein zäh – besser ab 40 als zweite Ausrichtung.",
    },
    build = {
        [1] = Build(SHAMAN_ELE, SHAMAN_SHARED, "Vorher: Blitzschlagschild, Flammenzunge-Waffe, Totem der Erdstärke · 3 stellen · 2 zum Eröffnen, dann halten · 9 bei Abklingen · 4 nur während 9 · 1 Füller · 5 bei Zaubern unterbrechen · 6 wenn ein Gegner nah kommt · mehrere: 8 stellen · 7 bei Abklingen · 4 bei Abklingen",
            {"Zauberschaden", "Intelligenz", "Kritische Treffer"},
            {[1] = {{16166, "Beherrschung"}}}),
        [2] = Build(SHAMAN_ENH, SHAMAN_SHARED, "Vorher: Blitzschlagschild, Windzorn-Waffe · 6 und Windzorn-Totem stellen · 8 stellen (sonst 5) · 1 zum Ziehen · 3 halten · 2 bei Abklingen · Mahlstrom 5 Stapel: 1 sofort · 4 nach 2 (Sturmschlag macht ihn 20 % stärker) · 7 als Füller, wenn Mana übrig ist · 9 wenn ein Gegner wegläuft · 10 mit Schmuckstücken",
            {"Stärke", "Angriffskraft", "Trefferchance"},
            {[1] = {{425336, "Tempo"}}}),
        [3] = Build(SHAMAN_RESTO, SHAMAN_SHARED, "Vorher: Wasserschild, Flammenzunge-Waffe · 4 und 5 stellen · 1 zum Ziehen · 2 halten · 1 Füller, solange Mana reicht · 3 bei Zaubern · 6 wenn ein Gegner wegläuft · mehrere: 7 bei Abklingen · 8 bei Abklingen · Heilen: Springflut zuerst, dann Leiste 2 · Totem der Manaflut bei wenig Mana",
            {"Intelligenz", "Willenskraft", "Ausdauer"},
            {[2] = {{408521, "Springflut"}, {16188, "Sofort"}}, [3] = {{408510, "Wasserschild"}, {16190, "Manaflut"}}}),
    },
    buffs = {{ids = {324}, also = {408510}}},
    tips = {
        {function(p) return p.spec == 2 end, "Verstärkung: langsame Zweihandwaffe mit Windzorn-Waffe – Beidhändigkeit gibt es für Schamanen in Forever nicht. Intelligenz zählt über Mentale Gewandtheit auch als Angriffskraft."},
        {function(p) return p.level >= 12 end, "Feuernova wirkt in Forever um dein eigenes Feuertotem – erst ein Feuertotem stellen."},
        {function() return true end, "Waffenverzauberung (Felsbeißer, später Flammenzunge/Windzorn) vor jedem Kampf prüfen."},
    },
}
local SHAMAN_CASTER_WEAPONS = {text = "Einhandwaffe mit Zauberschaden (Wiederherstellung: Heilung) und Schild, dazu Flammenzunge-Waffe – Windzorn-Waffe lohnt nur mit einer langsamen Zweihandwaffe."}
Data.classes.SHAMAN.build[1].weapons = SHAMAN_CASTER_WEAPONS
Data.classes.SHAMAN.build[3].weapons = SHAMAN_CASTER_WEAPONS
Data.classes.SHAMAN.build[2].weapons = {main = {"axe2", "mace2", "staff"},
    text = "Eine langsame Zweihandwaffe mit Windzorn-Waffe – Beidhändigkeit gibt es für Schamanen in Forever nicht. Mit Einhandwaffe und Schild lieber Flammenzunge-Waffe.",
    wrong = "Verstärkung kämpft in Forever mit einer Zweihandwaffe – mit einer Einhandwaffe fehlt viel Schaden."}

-- ===== Druide =====
-- 06.12.2026 nach Wowhead Forever (Gleichgewicht 26.11./5.12., Wilder Kampf Katze 2.–5.12. und Baer 2.–6.12.,
-- Wiederherstellung 1.–25.11.): Leisten in Tasten-Reihenfolge. Forever: Omen der Klarsicht ist Grundfaehigkeit (ab 20),
-- Feenfeuer (770) geht auch in Gestalt (Tier-Feenfeuer als Talent gibt es nicht mehr), Machtverschiebung ersetzt das
-- Powershiften, Aufschlitzen und Biss (Urbiss) sind Talente, Faehigkeiten in Gestalt richten sich nach dem Waffenschaden.
local DRUID_SHARED = {
    {title = "Notfall & Heilung", bar = 2, slots = {
        {8936, "Schnell"}, {5185, "Viel"}, {774, "Dauer"}, {22812, "Rinde"}, {20484, "Wiedergeburt"},
        {2637, "Schlaf"}, {1850, "Spurt"}, {29166, "Anregen"}}},
    {title = "Hilfe", bar = 3, slots = {
        {1126, "Mal"}, {467, "Dornen"}, {2782, "Fluch weg"}, {8946, "Gift weg"}, {783, "Reisen"},
        {1066, "Wasser"}, {18960, "Mondlichtung"}, {770, "Feenfeuer"}}},
}
local DRUID_BALANCE = {{5176, "Füller"}, {2912, "Haupt"}, {8921, "Dot"}, {339, "Fesseln"}, {16914, "Mehrere"},
    {5487, "Bär"}, {768, "Katze"}, {24858, "Mondkin"}}
local DRUID_FERAL = {{5176, "Start"}, {8921, "Dauer"}, {339, "Fesseln"}, {5487, "Bär"}, {768, "Katze"}}
local DRUID_RESTO = {{5176, "Start"}, {8921, "Dauer"}, {339, "Fesseln"}, {5487, "Bär"}, {768, "Katze"},
    {2912, "Sternenfeuer"}, {16914, "Hurrikan"}}
-- Gestalt-Leisten: ersetzen in Katzen-/Baerengestalt die Leiste 1 (Tasten 1-12), Plaetze = Tasten.
local DRUID_FORMS = {
    {title = "Katzengestalt", bar = 7, flow = "1 vor dem Angriff · 2 aus 1, von hinten · 3 halten, wenn er nicht gleich stirbt · 4 bei 5 Punkten halten · 5 bei Freizauber (Omen), von hinten · 6 sammelt Punkte, wenn 5 nicht geht · 7 bei 4–5 Punkten, wenn er gleich stirbt · 8 unter 50 Energie, wenn keine verfällt · Energie für 3 und 4 aufsparen",
        slots = {{5215, "Schleichen"}, {6785, "Öffner"}, {1822, "Blutung"}, {1079, "Zerfetzen"}, {5221, "Schreddern"},
            {1082, "Klaue"}, {22568, "Biss"}, {1322605, "Energie", talent = true}}},
    {title = "Bärengestalt", bar = 9, flow = "11 zum Heranspringen · 1 vor dem Ziehen für Wut · 10 sobald bereit · 9 auf 5 Stapel, nie ablaufen lassen · 9 als Füller (gegen Blutungs-Immune: 3) · 2 bei über 35 Wut, nie wenn dann Wut für 10 fehlt · 4 halten · mehrere: 3 · 5 wenn einer wegläuft · 6 wenn viele weglaufen · 7 bei Zaubern · 8 wenn es eng wird",
        slots = {{5229, "Wutanfall"}, {6807, "Zermalmen"}, {779, "Prankenhieb"}, {99, "Gebrüll"}, {6795, "Spott"},
            {5209, "Alle spotten"}, {5211, "Hieb"}, {22842, "Regeneration"},
            {1328617, "Aufschlitzen", talent = true}, {407995, "Biss", talent = true}, {1238122, "Attacke", talent = true}}},
}
Data.classes.DRUID = {
    name = "Druide", specs = {"Gleichgewicht", "Wilder Kampf", "Wiederherstellung"}, defaultSpec = 2,
    roles = {"caster", "agile", "healer"},
    specNotes = {
        "Fernkampf mit Zorn, Sternenfeuer und Finsternis, ab 40 Mondkin · lange Zauber, braucht Trefferchance.",
        "Bester Weg zum Leveln: Katze für Schaden, Bär zum Tanken, sehr beweglich · Zweihandwaffe wichtig, viele Ressourcen.",
        "Starke Heilung über Zeit mit Wildwuchs, gut für die Gruppe · zum Leveln allein schwach, besser für Dungeons.",
    },
    build = {
        [1] = Build(DRUID_BALANCE, DRUID_SHARED, "Vorher: Mal der Wildnis, Dornen, Omen der Klarsicht · 8 an (ab 40) · 1 vorab zaubern · 3 und 9 halten · 1 einmal · 2 zweimal danach (Finsternis) · Freizauber (Omen): 2 · in Bewegung: 3 oder 9 · 5 bei 5+ Gegnern · Mana knapp: 1 statt 2, 3 weglassen",
            {"Zauberschaden", "Intelligenz", "Willenskraft"},
            {[1] = {{5570, "Schwarm"}}}, DRUID_FORMS),
        [2] = Build(DRUID_FERAL, DRUID_SHARED, "Vorher: Mal der Wildnis, Dornen, Omen der Klarsicht · 2 zum Ziehen · dann 5 Katze oder 4 Bär (Leisten unter „Gestalten“) · fällt der Tank: sofort 4 · Heilen: zurück in Normalgestalt",
            {"Stärke", "Beweglichkeit", "Ausdauer"}, nil, DRUID_FORMS),
        [3] = Build(DRUID_RESTO, DRUID_SHARED, "Vorher: Mal der Wildnis, Dornen, Omen der Klarsicht · 2 aufs Ziel · 8 halten (Talent) · 1 Füller · 6 wenn Zeit ist · 3 wenn er nah ist, dann zurückgehen · zäher Gegner: 4 · 7 bei vielen · Heilen: Verjüngung zuerst, Rasche Heilung, wenn ein HoT drauf ist",
            {"Intelligenz", "Willenskraft", "Ausdauer"},
            {[1] = {{5570, "Schwarm"}}, [2] = {{408120, "Wildwuchs"}, {18562, "Rasch"}, {17116, "Sofort"}}}, DRUID_FORMS),
    },
    buffs = {{ids = {1126}, also = {21849}}, {ids = {467}}},
    tips = {
        {function(p) return p.spec == 2 end, "Wilder Kampf: Zweihandwaffe mit hohem Schaden – in Forever richten sich Katzen- und Bärenfähigkeiten nach dem Waffenschaden."},
        {function(p) return p.spec == 1 end, "Gleichgewicht: ein Zorn, dann zwei Sternenfeuer – trifft der Zorn nicht, gibt es keine Finsternis. Trefferchance lohnt sich."},
        {function() return true end, "Katzen- und Bärenleiste: oben auf „Gestalten“ klicken. „Leisten einrichten“ belegt sie mit."},
    },
}
Data.classes.DRUID.build[1].weapons = {text = "Waffe mit Zauberschaden ab Stufe 10 – Stab oder Einhandwaffe mit Nebenhand ist beides gut. Die Verzauberung „Offenbarung“ löst Natürliche Anmut aus."}
Data.classes.DRUID.build[2].weapons = {main = {"mace2", "staff", "polearm"},
    text = "Eine Zweihandwaffe mit hohem Schaden – in Forever richten sich Katzen- und Bärenfähigkeiten nach dem Waffenschaden. Als Nebenhand nur ein Götze.",
    wrong = "Wilder Kampf nutzt den Waffenschaden – mit einer Einhandwaffe fehlt viel Schaden."}
Data.classes.DRUID.build[3].weapons = {text = "Stab oder Einhandwaffe mit Nebenhand, beides mit Heilung und Intelligenz – es zählen die Werte, nicht der Waffenschaden."}

local druid = Data.classes.DRUID.build
druid[1].situations = {
    dungeon = {flow = "Tank zieht zuerst · 8 an · 3 und 9 aufs Ziel · 1 einmal · 2 zweimal danach · 5 bei 5+ Gegnern · Feenfeuer auf den Boss · Anregen auf den Heiler"},
    raid = {flow = "8 an · Feenfeuer auf den Boss, wenn kein anderer Druide es hält · 3 und 9 halten · 1 einmal · 2 zweimal danach (Finsternis) · Freizauber (Omen): 2 · Anregen bei etwa 10 % Mana, lieber auf den Heiler",
        stats = {"Trefferchance", "Kritische Treffer", "Zauberschaden"}},
}
druid[2].situations = {
    dungeon = {flow = "Katze: Krallenhieb halten, Zerfetzen bei 5 Punkten, Schreddern bei Freizauber, sonst Klaue · Machtverschiebung unter 50 Energie · Bär als Tank: Aufschlitzen auf 5 Stapel, Biss bei Abklingen, Prankenhieb bei mehreren, Zermalmen bei viel Wut · fällt der Tank: sofort Bärengestalt"},
    raid = {flow = "Katze hinter dem Boss · Krallenhieb halten, wenn er lange lebt · Zerfetzen bei 5 Punkten halten · Schreddern bei Freizauber, sonst Klaue · Wilder Biss nur, wenn er gleich stirbt · Machtverschiebung, wenn keine Energie verfällt · Energie sparen, um Blutungen sofort zu erneuern",
        stats = {"Kritische Treffer", "Trefferchance", "Stärke"}},
}
druid[3].situations = {
    dungeon = {flow = "Verjüngung vorab auf den Tank · Nachwachsen bei Schadensspitzen · Rasche Heilung, sobald ein HoT drauf ist · Wildwuchs, wenn drei oder mehr verletzt sind (lange Zauberzeit, vorausschauend) · Schnelligkeit der Natur und Heilende Berührung im Notfall · Gelassenheit lieber nicht",
        talents = {{16814, 5}, {1223081, 5}, {1223082, 2}, {1223083, 1}, {17063, 5}, {17003, 5}, {17069, 5}, {17106, 3}, {17104, 5}, {1328621, 1}, {17111, 3}, {18562, 1}, {17116, 1}, {1309631, 3}, {17074, 5}, {408120, 1}},
        talentsNote = "Dungeon-Skillung nur Heilen (Wowhead „Strictly Healing“)"},
    raid = {flow = "Verjüngung verteilt halten · Wildwuchs bei Gruppenschaden (nur im Stehen) · Rasche Heilung im Notfall, auch auf fremde HoTs · Schnelligkeit der Natur und Heilende Berührung = sofort · Anregen lieber auf andere Heiler"},
}
-- Leveln-Plaene 06.12.2026 = Wowhead-Levelseiten in deren Reihenfolge:
-- Gleichgewicht: 44 Kernpunkte bis 53, dann die 7 freien Punkte wie Wowheads Kontroll-Plan (38/0/13)
druid[1].talents = {
    {16814, 5}, {16845, 3}, {16821, 2}, {1223082, 2}, {1223083, 1}, {16819, 2}, {5570, 1}, {16909, 5},
    {408248, 3}, {16880, 1}, {1223081, 5}, {24858, 1}, {17063, 5}, {17106, 3}, {17069, 5}, {16918, 3},
    {17245, 2}, {16850, 2},
}
-- Wilder Kampf 0/34/17 (Katze und Baer, mit Aufschlitzen und Biss)
druid[2].talents = {
    {16934, 5}, {17002, 2}, {16947, 3}, {1238122, 1}, {16998, 2}, {16942, 2}, {1328613, 1}, {16958, 2},
    {1328617, 1}, {16972, 1}, {17007, 1}, {1223242, 2}, {16972, 3}, {1223246, 5}, {1322605, 1}, {407995, 1},
    {17003, 5}, {16833, 3}, {17106, 3}, {17069, 5}, {18562, 1}, {16940, 2},
}
-- Wiederherstellung „HoTs und DoTs“ 23/0/28 (allein und in Dungeons); reiner Heil-Plan unter Dungeon
druid[3].talents = {
    {16814, 5}, {17063, 5}, {17106, 3}, {17069, 2}, {1328621, 1}, {1223082, 2}, {1223081, 3}, {1223083, 1},
    {16918, 3}, {1223081, 4}, {5570, 1}, {1223081, 5}, {16845, 3}, {16880, 1}, {17245, 2}, {17104, 4},
    {18562, 1}, {17104, 5}, {17069, 5}, {17116, 1}, {17111, 3}, {1309631, 1}, {17074, 3},
}

local shaman = Data.classes.SHAMAN.build
shaman[1].situations = {
    dungeon = {flow = "Tank zieht zuerst · 3 stellen, dazu Totem der Manaquelle · 2 halten · 1 Füller · 9 mit Abklingzeiten · 4 nur während 9 · 5 bei Zaubern unterbrechen · mehrere: 8 stellen · 7 bei Abklingen"},
    raid = {flow = "Totems nach Absprache (Erdstärke, Windzorn) · 3 stellen · 2 halten · 9 mit Schmuckstücken und Tränken · 4 nur während 9 · 1 Füller",
        stats = {"Trefferchance", "Kritische Treffer", "Zauberschaden"}},
}
shaman[2].situations = {
    dungeon = {flow = "Tank zieht zuerst · 6 und Windzorn-Totem stellen · 8 stellen · 3 halten · 2 bei Abklingen · Mahlstrom 5 Stapel: 1 sofort · 4 nach 2 · 7 bei mehreren · 4 bei Zaubern unterbrechen"},
    raid = {flow = "6 und Windzorn-Totem in der Nahkampfgruppe · 8 stellen · 3 halten · 2 bei Abklingen · Mahlstrom 5 Stapel: 1 sofort, nicht warten · 4 nach 2 · 7 als Füller, wenn Mana übrig ist · 10 mit Schmuckstücken",
        stats = {"Trefferchance", "Kritische Treffer", "Intelligenz"}},
}
shaman[3].situations = {
    dungeon = {flow = "Wasserschild · Totem der Erdstärke und Windzorn-Totem · Springflut auf den, der am meisten verliert · Welle der Heilung als Standard (bei wenig Mana kleinerer Rang) · Kettenheilung auf Springflut-Ziele · Schnelligkeit der Natur und Welle der Heilung im Notfall · Totem der Manaflut, sobald alle höchstens 80 % Mana haben"},
    raid = {flow = "Springflut auf die Tanks halten · Kettenheilung auf Springflut-Ziele (stärker) · Welle der Heilung als Standard · Totem der Manaflut, sobald alle höchstens 80 % Mana haben · Schnelligkeit der Natur im Notfall · Wasserschild erneuern"},
}
-- Leveln-Plaene 06.12.2026 = Wowhead-Levelseiten in deren Reihenfolge (Elementar 31/4/16 mit Manaflut,
-- Verstaerkung 17/26/8, Wiederherstellung 0/17/34); alle drei nutzen Punkte in anderen Baeumen
shaman[1].talents = {
    {16179, 5}, {1223033, 3}, {16035, 5}, {16578, 3}, {16038, 3}, {16164, 1}, {16039, 3}, {1222988, 1},
    {29062, 3}, {16086, 1}, {16120, 1}, {408438, 3}, {16086, 2}, {16089, 5}, {16166, 1}, {16173, 2},
    {408510, 1}, {16173, 5}, {29187, 1}, {16190, 1}, {16255, 4},
}
shaman[2].talents = {
    {16255, 5}, {415140, 3}, {17485, 2}, {1223030, 1}, {16266, 3}, {17485, 3}, {17364, 1}, {16262, 2},
    {16256, 2}, {1223031, 2}, {30812, 2}, {16268, 1}, {408498, 1}, {16179, 5}, {1223033, 3}, {16035, 5},
    {16038, 3}, {30160, 3}, {16164, 1}, {16040, 3}, {16086, 2},
}
shaman[3].talents = {
    {16179, 5}, {1223033, 3}, {16184, 2}, {408510, 1}, {16181, 3}, {16182, 1}, {16190, 1}, {16194, 4},
    {16188, 1}, {29206, 3}, {16194, 5}, {16178, 5}, {408521, 1}, {16255, 5}, {415140, 3}, {17485, 2},
    {1223030, 1}, {17485, 5}, {16266, 1}, {16262, 2}, {16176, 3},
}

local paladin = Data.classes.PALADIN.build
paladin[1].situations = {
    dungeon = {flow = "Segen verteilen, 8 an · einmal 2, dann beim Mitschlagen auffrischen · Lichtblitz als Standard · Heiliges Licht bei viel Schaden (Lichtinfusion macht es schneller) · Heiliger Schock, wenn es schnell gehen muss · Lichtwacht auf einen, dann Heiliger Schock auf ihn: heilt seine ganze Gruppe · Göttliche Gunst für einen sicheren Krit · Reinigen gegen Gift, Krankheit und Magie"},
    raid = {flow = "Urteil und Segen nach Absprache · Eid des Lichts auf den Tank · Lichtwacht, dann Heiliger Schock aufs gleiche Ziel für Gruppenheilung · Lichtblitz als Standard · Heiliges Licht nach Lichtinfusion · Göttliche Gunst vor Heiligem Licht · Handauflegung als letzter Notfall",
        stats = {"Heilung", "Intelligenz", "Kritische Treffer"}},
}
paladin[2].situations = {
    dungeon = {flow = "Vorher: Zorn der Gerechtigkeit · 9 vor dem Ziehen · 2 zum Ziehen · 10 für ein zweites Urteil · 1 an · 3 sofort, Gegner sammeln · 9 bei Abklingen · 4 bei Abklingen, zweimal je Heiliger Schild · 2 bei Abklingen · 5 gegen Untote und Dämonen · 7 nur bei einem Gegner · Notfall: Bollwerk"},
    raid = {flow = "Vorher: Zorn der Gerechtigkeit · 2 mit dem zugeteilten Siegel (Kreuzfahrer oder Weisheit) · 9 vor dem Ziehen · 1 an · 2 bei Abklingen, spottet mit dem Tank-Siegel · 3 wenn Mana reicht · 9 bei Abklingen · 4 bei Abklingen · 5 gegen Untote und Dämonen · 10 als Notfall-Spott · Bollwerk vor großen Treffern",
        stats = {"Ausdauer", "Zauberschaden", "Trefferchance"}},
}
paladin[3].situations = {
    dungeon = {flow = "Tank zieht zuerst · 5 und 2 auf Bosse · 1 an · 2 bei Abklingen · 3 bei Abklingen · 4 bei mehreren · 7 unter 20 % · 6 gegen Untote und Dämonen · Entfesselter Zorn mit 3 Stapeln: 8 für einen Schlag, dann 1 · Segen der Macht verteilen"},
    raid = {flow = "Urteil nach Absprache · 1 an · 2 bei Abklingen · 3 bei Abklingen · Entfesselter Zorn mit 3 Stapeln: 8 für einen Schlag, dann 1 · 7 unter 20 % · 6 gegen Untote und Dämonen · 4 nur wenn Mana reicht",
        stats = {"Trefferchance", "Kritische Treffer", "Stärke"}},
}
-- Leveln-Plaene 06.12.2026 = Wowhead-Levelseiten in deren Reihenfolge:
-- Heilig: Phase bis 40 (19/0/12), danach bis zum Dungeon-Plan 34/5/12 (Heiliger Schock nach 40)
paladin[1].talents = {
    {20205, 5}, {1310899, 2}, {20101, 5}, {20117, 3}, {25956, 2}, {26022, 2}, {20237, 3}, {20210, 5},
    {1328548, 1}, {20216, 1}, {426065, 2}, {1310904, 1}, {1311606, 1}, {1328550, 2}, {1310904, 2}, {1237268, 1},
    {5923, 5}, {1310911, 1}, {20257, 5}, {1237268, 2}, {1310905, 2},
}
-- Schutz 0/32/19 (Wowhead-Levelseite; zugleich der Dungeon-Plan): erst Segen-/Urteil-Talente bei Vergeltung
paladin[2].talents = {
    {20101, 5}, {1311074, 3}, {20117, 2}, {26022, 2}, {20127, 5}, {20189, 3}, {20174, 2}, {1311015, 1},
    {20150, 2}, {20143, 2}, {1310994, 1}, {20468, 3}, {20143, 3}, {20925, 1}, {20177, 5}, {1311034, 3},
    {1224697, 1}, {1328544, 1}, {25956, 2}, {9452, 1}, {1311087, 1}, {9452, 3}, {20117, 3}, {1224697, 2},
}
-- Vergeltung 12/8/31 mit Entfesseltem Zorn (Wowhead-Levelseite; zugleich Dungeon- und Raid-Plan)
paladin[3].talents = {
    {20101, 5}, {25956, 2}, {1311074, 3}, {20375, 1}, {26022, 2}, {20117, 2}, {1311087, 1}, {20111, 3},
    {20117, 3}, {20049, 3}, {20066, 1}, {9453, 1}, {1311084, 5}, {1310735, 1}, {20262, 5}, {20224, 5},
    {1237268, 2}, {20257, 5}, {20189, 3},
}

-- ===== Stufen-Abläufe beim Leveln für alle Klassen (25.11.2026, Freigabe 21.11. „gerne“: erst Magier, dann alle) =====
-- Lernstufen aus den Spieldaten 1.60.1.70959 (SpellLevels), Talentstufen aus den Talentplänen (ungefähr).
-- Zahlen = Plätze der Kampfleiste in Original-Reihenfolge (werden wie der normale Ablauf umsortiert).
-- ===== Stufen-Abläufe Krieger, Schurke, Jäger (Leveln ab Stufe 1) =====
-- Lernstufen aus den Spieldaten 70959 (SpellLevels.csv); Talentstufen aus den Talentplänen oben
-- (ein Punkt je Stufe ab 10, Punkt n = Stufe 9 + n).

warrior[1].stages = { -- Waffen (Lehrer laut Wowhead): Sturmangriff/Verwunden 4, Donnerknall 6, Blutrausch/Rüstung zerreißen 10,
    -- Überwältigen 12, Demoralisierungsruf 14, Zerschmettern/Spalten/Siegesrausch 20, Hinrichten 24, Berserkerhaltung 30,
    -- Wirbelwind 36; Talente laut Plan: Verbessertes Zerschmettern 35, Weitreichende Stöße 32, Tödlicher Stoß 40
    {upTo = 9, flow = "Stufe 1–9 – vorher: Schlachtruf, Kampfhaltung · ab 4: 1 zum Eröffnen, dann 2 · 7 bei Wut übrig · ab 6: Donnerknall bei mehreren · fast tot: Verband oder essen"},
    {upTo = 19, flow = "Stufe 10–19 – vorher: Schlachtruf, Kampfhaltung · 1 · 2 · ab 12: 4 wenn es aufleuchtet · 7 erst ab 40 Wut · Blutrausch für Wut zum Start · mehrere: Donnerknall und Demoralisierungsruf (ab 14) · fast tot: Verteidigungshaltung"},
    {upTo = 39, flow = "Stufe 20–39 – vorher: Schlachtruf, Kampfhaltung · 1 · 2 · 4 wenn es aufleuchtet · 6 nach einem Sieg · 5 erst mit Verbessertem Zerschmettern (ab 35) · 7 erst ab 40 Wut · mehrere: 9, ab 32 10 vorher · Tödlicher Stoß kommt mit dem Talent (Stufe 40)"},
}
warrior[2].stages = { -- Furor: wie Waffen, dazu Berserkerhaltung 30, Wirbelwind 36; Talente laut Plan:
    -- Tollkühne Schwünge 25, Todeswunsch 30, Bluttrinker 32, Blutdurst 40
    {upTo = 9, flow = "Stufe 1–9 – vorher: Schlachtruf, Kampfhaltung · ab 4: 1 zum Eröffnen, dann 5 · 7 bei Wut übrig · ab 6: Donnerknall bei mehreren · fast tot: Verband oder essen"},
    {upTo = 19, flow = "Stufe 10–19 – vorher: Schlachtruf, Kampfhaltung · 1 · 5 wenn der Gegner länger lebt · ab 12: 4 wenn es aufleuchtet · 7 erst ab 40 Wut · Blutrausch für Wut zum Start · mehrere: Donnerknall und Demoralisierungsruf (ab 14)"},
    {upTo = 39, flow = "Stufe 20–39 – vorher: Schlachtruf, Kampfhaltung · 1 · 6 nach einem Sieg · 4 wenn es aufleuchtet · 11 bei Abklingen (ab 25) · 10 bei harten Gegnern (ab 30) · 7 erst ab 40 Wut · 9 bei mehreren · ab 30 Berserkerhaltung, 3 ab 36 · Blutdurst kommt mit dem Talent (Stufe 40)"},
}
warrior[3].stages = { -- Schutz: Verteidigungshaltung/Spott/Rüstung zerreißen 10, Schildhieb 12, Demoralisierungsruf 14,
    -- Schildblock und Rache 16, Siegesrausch 20, Schildwall 28; Talente laut Plan: Vorhut 17, Letztes Gefecht 15,
    -- Erschütternder Schlag 22, Schildschlag 40
    {upTo = 9, flow = "Stufe 1–9 – vorher: Schlachtruf, Kampfhaltung · ab 4: 1 zum Eröffnen, dann Verwunden · 7 bei Wut übrig · ab 6: 6 bei mehreren · fast tot: Verband oder essen"},
    {upTo = 15, flow = "Stufe 10–15 – vorher: Schlachtruf · 1 aus der Kampfhaltung, dann Verteidigungshaltung · 5 mehrmals · 6 bei mehreren · Demoralisierungsruf halten (ab 14) · 7 ab 30 Wut · 9 bei Zaubern (ab 12) · fast tot: Verband oder essen"},
    {upTo = 39, flow = "Stufe 16–39 – vorher: Schlachtruf, Verteidigungshaltung · 1 zum Ziehen (ab 17 auch in der Verteidigungshaltung) · 2 vor Treffern · 3 wenn es aufleuchtet · 5 mehrmals · 6 halten · 7 ab 30 Wut · 10 statt 7 bei mehreren · 9 bei Zaubern · Siegesrausch nach einem Sieg (ab 20) · fast tot: Letztes Gefecht, Schildwall (ab 28) · Schildschlag kommt mit dem Talent (Stufe 40)"},
}

rogue[1].stages = { -- Meucheln: Verstohlenheit/Finsterer Stoß/Ausweiden 1, Meucheln 4, Solarplexus 6, Entrinnen 8,
    -- Zerhäckseln/Kopfnuss/Sprinten 10, Tritt 12, Hinterhalt 18, Gifte 20 (Tipp), Verschwinden 22, Fieser Trick 26,
    -- Nierenhieb 30, Scharfe Klinge 24; Talente laut Plan: Kaltblütigkeit 45, Verstümmeln 47
    -- 06.12.2026: Zerhäckseln beim Leveln nur, wenn gleich ein zweiter Gegner kommt (Wowhead-Levelseiten)
    {upTo = 9, flow = "Stufe 1–9 – vorher: 1 zum Anschleichen · 3 für Punkte · 5 bei 3–5 Punkten · ab 4: mit Dolch von hinten 8 statt 3 · ab 6: 9 für eine kurze Pause · fast tot: Entrinnen (ab 8), Verband"},
    {upTo = 17, flow = "Stufe 10–17 – vorher: 1 zum Anschleichen · 8 von hinten mit Dolch, sonst 3 · 4 bei zweitem Gegner in der Nähe · 5 bei 4–5 Punkten · 7 bei Zaubern (ab 12) · mehrere: Kopfnuss auf einen, Entrinnen · fast tot: 9, Sprinten"},
    {upTo = 23, flow = "Stufe 18–23 – vorher: Gifte auf beide Waffen (ab 20), 1 · 2 von hinten mit Dolch · 3 für Punkte, von hinten 8 · 4 bei zweitem Gegner in der Nähe · 5 bei 4–5 Punkten · 7 bei Zaubern · Notfall: Entrinnen, Verschwinden (ab 22)"},
    {upTo = 46, flow = "Stufe 24–46 – vorher: Gifte auf beide Waffen, 1 · 2 von hinten mit Dolch oder Fieser Trick (ab 26) · 3 für Punkte, von hinten 8 · 6 bei Abklingen · 4 bei zweitem Gegner in der Nähe · 5 bei 4–5 Punkten · 11 vor 5 bei harten Gegnern (ab 45) · 7 bei Zaubern · Notfall: Entrinnen, Verschwinden · Verstümmeln kommt mit dem Talent (Stufe 47)"},
}
rogue[2].stages = { -- Kampf: Verstohlenheit/Finsterer Stoß/Ausweiden 1, Solarplexus 6, Entrinnen 8, Zerhäckseln/Sprinten 10,
    -- Tritt 12, Erdrosseln 14, Gifte 20 (Tipp), Verschwinden 22, Scharfe Klinge 24, Fieser Trick 26;
    -- Talente laut Plan: Riposte 22, Klingenwirbel 32, Adrenalinrausch 42
    {upTo = 9, flow = "Stufe 1–9 – vorher: direkt angreifen oder 1 · 2 für Punkte · 4 bei 3–5 Punkten · ab 6: 8 für eine kurze Pause · fast tot: Entrinnen (ab 8), Verband"},
    {upTo = 19, flow = "Stufe 10–19 – vorher: direkt angreifen oder 1 · 2 für Punkte · 3 bei zweitem Gegner in der Nähe · 4 bei 3–5 Punkten · 7 bei Zaubern (ab 12) · 5 von hinten zum Start (ab 14) · mehrere: Entrinnen, einer nach dem anderen · fast tot: 8, Sprinten"},
    {upTo = 31, flow = "Stufe 20–31 – vorher: Gifte auf beide Waffen · direkt angreifen oder 1 und Fieser Trick (ab 26), von hinten auch 5 · 2 für Punkte · 3 bei zweitem Gegner in der Nähe · 4 bei 3–5 Punkten · 9 nach Parieren (ab 22) · 6 bei Abklingen (ab 24) · 7 bei Zaubern · mehrere: Entrinnen · Notfall: Verschwinden (ab 22)"},
}
rogue[3].stages = { -- Täuschung: Verstohlenheit/Finsterer Stoß/Ausweiden 1, Solarplexus 6 (Notfall-Leiste), Entrinnen 8,
    -- Zerhäckseln/Kopfnuss/Sprinten 10, Tritt 12, Erdrosseln 14, Hinterhalt 18, Gifte 20 (Tipp), Blutung 20,
    -- Verschwinden 22, Scharfe Klinge 24, Fieser Trick 26; Talente laut Plan: Geisterhafter Stoß 29, Blutsturz 34
    {upTo = 9, flow = "Stufe 1–9 – vorher: 1 zum Anschleichen · 4 für Punkte · 5 bei 3–5 Punkten · ab 6: Solarplexus für eine kurze Pause · fast tot: Entrinnen (ab 8), Verband"},
    {upTo = 17, flow = "Stufe 10–17 – vorher: 1 zum Anschleichen · 2 von hinten zum Start (ab 14) · 4 für Punkte · 6 bei zweitem Gegner in der Nähe · 5 bei 4–5 Punkten · 9 bei Zaubern (ab 12) · mehrere: Kopfnuss auf einen · fast tot: Entrinnen, Solarplexus, Sprinten"},
    {upTo = 28, flow = "Stufe 18–28 – vorher: Gifte auf beide Waffen (ab 20), 1 · von hinten 3 bei schwachen Gegnern, 2 bei zähen · 4 für Punkte · 8 bei Abklingen (ab 24) · 6 bei zweitem Gegner in der Nähe · 5 bei 4–5 Punkten · 9 bei Zaubern · Notfall: Verschwinden (ab 22), dann 3"},
    {upTo = 33, flow = "Stufe 29–33 – vorher: Gifte auf beide Waffen, 1 · von hinten 3 bei schwachen Gegnern, 2 bei zähen, sonst Fieser Trick · 4 für Punkte · 11 bei Abklingen · 8 bei Abklingen · 6 bei zweitem Gegner in der Nähe · 5 bei 4–5 Punkten · 9 bei Zaubern · Notfall: Verschwinden, dann 3"},
}

hunter[1].stages = { -- Tierherrschaft (Lehrer laut Wowhead): Schlangenbiss 4, Arkaner Schuss/Mal 6, Erschütternder Schuss 8,
    -- Falke/Zähmen 10, Tier heilen/Zurechtstutzen 12, Mehrfachschuss 18, Gezielter Schuss 20, Schnellfeuer 26, Eiskälte-/
    -- Frostfalle 20/28, Totstellen 30, Sprengfalle 34, Salve 40; Talente laut Plan: Falke beschwören 15, Einschüchterung 29,
    -- Zorn des Wildtiers 40
    {upTo = 9, flow = "Stufe 1–9 – vorher: Aspekt des Affen (ab 4) · Automatischer Schuss aus der Ferne · 1 zuerst (ab 6) · 2 (ab 4) · 3 bei Abklingen (ab 6) · Erschütternder Schuss bremst (ab 8), Abstand halten · 8 wenn er nah ist"},
    {upTo = 19, flow = "Stufe 10–19 – vorher: Aspekt des Falken, Tier bereit (ab 10 zähmen) · 1 · Tier greift an · 2 · 9 bei Abklingen (ab 15) · 3 bei Abklingen · 5 bei mehreren (ab 18) · Tier verliert Aggro: Erschütternder Schuss · nah: Zurechtstutzen (ab 12), zurückgehen · Tier heilen (ab 12)"},
    {upTo = 39, flow = "Stufe 20–39 – vorher: Aspekt des Falken, Tier bereit · 1 · Tier greift an · 2 · 9 bei Abklingen, zweimal · 3 danach · 4 bei Abklingen · Schnellfeuer (ab 26) bei Abklingen · 11 wenn es eng wird · 5 bei mehreren · 7 bei vielen (ab 34) · Tier verliert Aggro: Erschütternder Schuss oder Eiskältefalle · Notfall: Totstellen (ab 30) · Zorn des Wildtiers kommt mit dem Talent (Stufe 40)"},
}
hunter[2].stages = { -- Treffsicherheit: Lernstufen wie Tierherrschaft; Talente laut Plan: Aura des Volltreffers 25
    {upTo = 9, flow = "Stufe 1–9 – vorher: Aspekt des Affen (ab 4) · Automatischer Schuss aus der Ferne · 1 zuerst (ab 6) · 2 (ab 4) · 3 bei Abklingen (ab 6) · Erschütternder Schuss bremst (ab 8), Abstand halten · 8 wenn er nah ist"},
    {upTo = 19, flow = "Stufe 10–19 – vorher: Aspekt des Falken, Tier bereit (ab 10 zähmen) · 1 · Tier greift an · 2 · 3 bei Abklingen · 5 bei mehreren (ab 18) · Tier verliert Aggro: Erschütternder Schuss · nah: Zurechtstutzen (ab 12), zurückgehen · Tier heilen (ab 12)"},
    {upTo = 39, flow = "Stufe 20–39 – vorher: Aspekt des Falken, Tier bereit, Aura des Volltreffers (ab 25) · 1 · Tier greift an · 2 · 3 bei Abklingen · 4 bei Abklingen · Schnellfeuer (ab 26) bei Abklingen · 5 bei mehreren · 7 bei vielen (ab 34) · nah: Zurechtstutzen, Abstand halten · Notfall: Rückzug, Totstellen (ab 30)"},
}
hunter[3].stages = { -- Überleben: Raptorstoß 1, Feuerbrandfalle/Mungobiss 16; Talente laut Plan: Abschreckung 20, Streichertritt 30
    {upTo = 9, flow = "Stufe 1–9 – vorher: Aspekt des Affen (ab 4) · Automatischer Schuss aus der Ferne · 1 zuerst (ab 6) · 2 (ab 4) · 7 bei Abklingen (ab 6) · 3 bei Abklingen, wenn er nah ist"},
    {upTo = 15, flow = "Stufe 10–15 – vorher: Aspekt des Falken, Tier bereit (ab 10 zähmen) · 1 · 2 aus der Ferne · Tier greift an · 7 bei Abklingen · 3 im Nahkampf · 6 wenn er wegläuft (ab 12) · Tier heilen (ab 12)"},
    {upTo = 29, flow = "Stufe 16–29 – vorher: Aspekt des Falken, Tier bereit · 1 · 2 aus der Ferne · 7 bei Abklingen · 8 aus der Ferne (ab 20) · 3 im Nahkampf · 4 wenn es aufleuchtet · 5 sobald möglich · 6 · 9 bei mehreren (ab 18) · Notfall: Abschreckung (ab 20), Rückzug · Streichertritt kommt mit dem Talent (Stufe 30)"},
}

-- Stufen-Abläufe (stages) Hexenmeister, Priester, Magier Feuer/Frost
-- Hinweis: der erste Abschnitt endet nie unter Stufe 9, sonst würde die zweite Zahl in „Stufe 1–X“
-- von Data.RemapFlow als Platz umgeschrieben (Zahl nach „–“ ohne „Stufe/ab/bis“ davor).

mage[2].stages = { -- Feuer (Lernstufen aus den Spieldaten 70959: Feuerball 1, Frostblitz 4, Feuerschlag 6, Geschosse 8,
    -- Frostnova 10, Flammenstoß 16, Blinzeln 20, Versengen 22; Talente laut Plan: Pyroschlag 21, Aufwärmen 26)
    {upTo = 9, flow = "Stufe 1–9 – vorher: Frostrüstung, Arkane Intelligenz · 1 bis tot · Nahkämpfer: ab 4 zuerst 8 zum Bremsen · fast tot: 2 (ab 6) · ab 8: 5 bei vollem Mana · Mana knapp: 6, sobald du einen Zauberstab hast · Wasser herbeizaubern ab 4"},
    {upTo = 19, flow = "Stufe 10–19 – vorher: Frostrüstung, Arkane Intelligenz · 1 Füller · 2 sobald bereit · nah: 4, zurückgehen, weiter 1 · mehrere: 7 (ab 16) · fast tot: 2 oder 6 · Mana knapp: 6"},
    {upTo = 25, flow = "Stufe 20–25 – vorher: Frostrüstung, Arkane Intelligenz · 9 vorab (ab 21) · 1 Füller · 2 sobald bereit · nah: 4 und Blinzeln · mehrere: 7 · Mana knapp: 6"},
}
mage[3].stages = { -- Frost (Lernstufen aus den Spieldaten 70959: Frostblitz 4, Feuerschlag 6, Geschosse 8, Frostnova 10,
    -- Arkane Explosion 14, Blinzeln 20, Blizzard 20, Gegenzauber 24, Kältekegel 26; Talente laut Plan: Eislanze 22)
    {upTo = 9, flow = "Stufe 1–9 – vorher: Frostrüstung, Arkane Intelligenz · vor Stufe 4 Feuerball (liegt schon auf der Leiste) · 1 vorab und weiter, solange er läuft (ab 4) · 6 wenn er ankommt oder zum Erledigen (ab 6) · 5 bei leerem Mana, sobald du einen Zauberstab hast · Wasser herbeizaubern ab 4"},
    {upTo = 19, flow = "Stufe 10–19 – vorher: Frostrüstung, Arkane Intelligenz · 1 vorab und weiter, solange er läuft · 6 wenn er ankommt · 3 wenn er nah ist, dann weggehen · 5 zum Erledigen und bei leerem Mana · mehrere nah: 3, dann Arkane Explosion (Leiste 2)"},
    {upTo = 25, flow = "Stufe 20–25 – vorher: Frostrüstung, Arkane Intelligenz · 1 vorab und weiter, solange er läuft · 6 wenn er ankommt · 2 wenn eingefroren (ab 22) · 3 wenn er nah ist, dann weggehen oder 7 · 8 gegen Zauberer (ab 24) · 5 zum Erledigen · 9 nur zum Wegziehen bei vielen"},
}

warlock[1].stages = { -- Gebrechen (Lernstufen aus den Spieldaten 70959: Schattenblitz 1, Feuerbrand 1, Wichtel 1, Dämonenhaut 1,
    -- Verderbnis 4, Aderlass 6, Bann der Pein 8, Furcht 8, Leerwandler 10, Seelendieb 10, Blutsauger 14, Dämonenrüstung 20,
    -- Sayaad 20, Höllenfeuer 30; Blutsauger erst ab Rang 3 (Stufe 30) besser als der Zauberstab)
    {upTo = 9, flow = "Stufe 1–9 – vorher: Dämonenhaut, Wichtel · 5 zum Eröffnen · 3 · ab 4: 1 zuerst · ab 8: 2 dazu · 5 bis tot · zweiter Gegner: 7 (ab 8) · Leben > Mana: Aderlass (ab 6) · Mana knapp: essen und trinken"},
    {upTo = 19, flow = "Stufe 10–19 – vorher: Dämonenhaut, Leerwandler · Tier vor · 2 · 1 · 3 bei zähen Gegnern · 6 bis tot (spart Mana) · ab 14: 4 statt 6, wenn du Leben brauchst · Seelendieb (Leiste 2) für einen Seelensplitter, wenn er fast tot ist · zweiter Gegner: 1 und 2 drauf, dann 7 · Leben > Mana: Aderlass"},
    {upTo = 29, flow = "Stufe 20–29 – vorher: Dämonenrüstung, Sayaad (Leerwandler, wenn es eng wird) · Tier vor · 2 · 1 · 3 bei zähen Gegnern · 6 bis tot · Leben knapp: 4 · zweiter Gegner: 1 und 2 drauf, dann 7 · Leben > Mana: Aderlass"},
}
warlock[2].stages = { -- Dämonologie (Lernstufen wie Gebrechen, dazu Sengender Schmerz 18, Sayaad 20;
    -- Talent laut Plan: Dämonisches Brandmal ab 25)
    {upTo = 9, flow = "Stufe 1–9 – vorher: Dämonenhaut, Wichtel · 7 zum Eröffnen · 4 · ab 4: 2 zuerst · ab 8: 3 dazu · 7 bis tot · zweiter Gegner: 8 (ab 8) · Leben > Mana: Aderlass (ab 6) · Mana knapp: essen und trinken"},
    {upTo = 19, flow = "Stufe 10–19 – vorher: Dämonenhaut, Leerwandler · Tier vor · 2 · 3 · 4 bei zähen Gegnern · 6 bis tot (spart Mana) · ab 14: 5, wenn du Leben brauchst · ab 18: 1 als schneller Füller · zweiter Gegner: 2 und 3 drauf, dann 8 · Leben > Mana: Aderlass"},
    {upTo = 24, flow = "Stufe 20–24 – vorher: Dämonenrüstung, Sayaad (Leerwandler, wenn es eng wird) · Tier vor · 2 · 3 · 4 bei zähen Gegnern · 1 oder 6 als Füller · Leben knapp: 5 · zweiter Gegner: 2 und 3 drauf, dann 8 · Leben > Mana: Aderlass"},
}
warlock[3].stages = { -- Zerstörung (Lernstufen wie Gebrechen; Talente laut Plan: Schattenbrand 20, Feuersbrunst 25, Verbrennen 40)
    {upTo = 9, flow = "Stufe 1–9 – vorher: Dämonenhaut, Wichtel · 1 zum Start · 5 bis tot · ab 4: 3 dazu · ab 8: 2 dazu · zweiter Gegner: 7 (ab 8) · Leben > Mana: Aderlass (ab 6) · Mana knapp: essen und trinken"},
    {upTo = 19, flow = "Stufe 10–19 – vorher: Dämonenhaut, Leerwandler · Tier vor, kurz warten (sonst zieht 1 die Aggro) · 1 · 2 bei zähen Gegnern · 6 als Füller (spart Mana) · ab 14: 4, wenn du Leben brauchst · zweiter Gegner: 1 und 2 drauf, dann 7 · Leben > Mana: Aderlass"},
    {upTo = 24, flow = "Stufe 20–24 – vorher: Dämonenrüstung, Sayaad · Tier vor, kurz warten · 1 · 2 bei zähen Gegnern · 6 als Füller · 10 zum Erledigen · Leben knapp: 4 · Leben > Mana: Aderlass"},
}

Data.classes.PRIEST.build[3].stages = { -- Schatten (Lernstufen aus den Spieldaten 70959: Göttliche Pein 1, Seelenstärke 1,
    -- Schmerz 4, Schild 6, Gedankenschlag 10, Inneres Feuer 12, Psychischer Schrei 14, Verschlingende Seuche 20,
    -- Dunkles Opfer 20, Schattenwort: Tod 32; Talente laut Plan: Willensentzug 12, Gedankenschinden 22, Vampirumarmung 30)
    {upTo = 9, flow = "Stufe 1–9 – vorher: Seelenstärke · Göttliche Pein aus dem Zauberbuch · ab 4: 2 zuerst · ab 6: 4 vor dem Kampf · fast tot: 5, sobald du einen Zauberstab hast · Mana knapp: essen und trinken"},
    {upTo = 19, flow = "Stufe 10–19 – vorher: Seelenstärke, Inneres Feuer (ab 12) · 4 vorher · 1 Start · 2 · 5 bis tot (spart Mana) · 1 bei Abklingen · zwei Gegner: Psychischer Schrei (ab 14) · Mana knapp: 5"},
    {upTo = 30, flow = "Stufe 20–30 – vorher: Seelenstärke, Inneres Feuer · 4 vorher · 1 Start · 2 · 7 bei zähen Gegnern · ab 22: 3 Füller, sonst 5 · Mana knapp: 5 oder Dunkles Opfer"},
}
Data.classes.PRIEST.build[2].stages = { -- Heilig (Lernstufen aus den Spieldaten 70959: Göttliche Pein 1, Seelenstärke 1,
    -- Schmerz 4, Schild 6, Gedankenschlag 10, Inneres Feuer 12, Psychischer Schrei 14, Heilen 16, Heiliges Feuer 20)
    {upTo = 9, flow = "Stufe 1–9 – vorher: Seelenstärke · 3 bis tot · ab 4: 2 zuerst · ab 6: 4 vor dem Kampf · fast tot: 5, sobald du einen Zauberstab hast · Mana knapp: essen und trinken"},
    {upTo = 15, flow = "Stufe 10–15 – vorher: Seelenstärke, Inneres Feuer (ab 12) · 4 vorher · 6 Start · 2 · 3 bis tot · zwei Gegner: Psychischer Schrei (ab 14) · Mana knapp: 5"},
    {upTo = 19, flow = "Stufe 16–19 – vorher: Seelenstärke, Inneres Feuer · 4 vorher · 6 Start · 2 · 3 bis tot · Leben knapp: Heilen · Mana knapp: 5"},
}
Data.classes.PRIEST.build[1].stages = { -- Disziplin (Lernstufen aus den Spieldaten 70959: Göttliche Pein 1, Seelenstärke 1,
    -- Schmerz 4, Schild 6, Gedankenschlag 10, Inneres Feuer 12, Heiliges Feuer 20, Blitzheilung 20; Talent laut Plan: Sühne 28)
    {upTo = 9, flow = "Stufe 1–9 – vorher: Seelenstärke · 3 bis tot · ab 4: 2 zuerst · ab 6: 4 vor dem Kampf · fast tot: 5, sobald du einen Zauberstab hast · Mana knapp: essen und trinken"},
    {upTo = 19, flow = "Stufe 10–19 – vorher: Seelenstärke, Inneres Feuer (ab 12) · 4 vorher · 7 Start · 2 · 3 bis tot · zwei Gegner: Psychischer Schrei (ab 14) · Mana knapp: 5"},
    {upTo = 30, flow = "Stufe 20–30 – vorher: Seelenstärke, Inneres Feuer · 4 vorher · 1 Start · 2 · 7 bei Abklingen · 3 bis tot · Leben knapp: Blitzheilung · Mana knapp: 5"},
}

-- Stufen-Abläufe Paladin, Schamane, Druide (Lernstufen aus den Spieldaten 70959, Talente aus den Talentplänen:
-- erster Punkt Stufe 10, ein Punkt je Stufe). Hinweis: obere Grenzen im Kopf "Stufe A–B" sind bewusst nie 1–8,
-- sonst hielte RemapFlow das B für einen Platz (Zahl nach "–" zählt als Platz-Bezug).

-- Paladin (06.12.2026 nach Wowhead-Lehrerliste): Siegel der Rechtschaffenheit 1, Hingabeaura 1, Heiliges Licht 1,
-- Richturteil 4, Segen der Macht 4, Heiliger Stoß 6, Siegel des Kreuzfahrers 6, Göttlicher Schutz 6,
-- Hammer der Gerechtigkeit 8, Siegel der Wut 10, Zorn der Gerechtigkeit 10, Handauflegung 10, Vergeltungsaura 16,
-- Weihe 20, Exorzismus 20, Lichtblitz 20, Segen der Könige 20; Heiliger Schock Talent (Heilig-Plan: nach 40)
paladin[1].stages = {
    {upTo = 9, flow = "Stufe 1–9 – vorher: Hingabeaura, ab 4 Segen der Macht · 1 an · ab 4: 2 bei Abklingen · ab 6: 3 bei Abklingen · ab 8: 9 bei Zaubern oder Gefahr · fast tot: Heiliges Licht, ab 6 vorher Göttlicher Schutz · Mana knapp: essen und trinken"},
    {upTo = 19, flow = "Stufe 10–19 – vorher: Hingabeaura (ab 16 Vergeltungsaura), Segen der Macht · 5 und 2 zum Eröffnen bei zähen Gegnern · 1 an · 2 bei Abklingen · 3 bei Abklingen · 9 bei Zauberern · fast tot: Heiliges Licht · Notfall: Handauflegung"},
    {upTo = 29, flow = "Stufe 20–29 – vorher: Segen der Macht, Vergeltungsaura · 1 an · 2 bei Abklingen · 3 bei Abklingen · 6 gegen Untote und Dämonen · 4 bei mehreren · Heilen: Lichtblitz, bei viel Schaden Heiliges Licht"},
}
-- Schutz: Heiliger Schild Talent (Plan: 33. Punkt = Stufe 42), Schnelles Urteil (Plan: Stufe 37)
paladin[2].stages = {
    {upTo = 9, flow = "Stufe 1–9 – vorher: Hingabeaura, ab 4 Segen der Macht · 8 an · ab 4: 2 bei Abklingen · ab 6: 4 bei Abklingen · ab 8: 6 bei Zaubern · fast tot: Heiliges Licht, ab 6 vorher Göttlicher Schutz · Mana knapp: essen und trinken"},
    {upTo = 19, flow = "Stufe 10–19 – vorher: Hingabeaura (ab 16 Vergeltungsaura), Segen der Macht, Zorn der Gerechtigkeit · 1 an · 2 bei Abklingen · 4 bei Abklingen · 6 bei Zauberern · höchstens zwei Gegner zugleich · fast tot: Heiliges Licht · Notfall: Handauflegung"},
    {upTo = 41, flow = "Stufe 20–41 – vorher: Segen der Könige, Vergeltungsaura, Zorn der Gerechtigkeit · 1 an · 2 bei Abklingen · 4 bei Abklingen · 3 bei mehreren, wenn Mana reicht · 5 gegen Untote und Dämonen · 6 bei Zauberern · 10 (ab 37) setzt 2 zurück"},
}
-- Vergeltung: Siegel des Befehls Talent (Plan: 11. Punkt = Stufe 20), Entfesselter Zorn (Plan: Stufe 40)
paladin[3].stages = {
    {upTo = 9, flow = "Stufe 1–9 – vorher: Hingabeaura, ab 4 Segen der Macht · 8 an · ab 4: 2 bei Abklingen · ab 6: 3 bei Abklingen · ab 8: Hammer der Gerechtigkeit bei Zaubern oder Gefahr · fast tot: Heiliges Licht, ab 6 vorher Göttlicher Schutz"},
    {upTo = 19, flow = "Stufe 10–19 – vorher: Hingabeaura (ab 16 Vergeltungsaura), Segen der Macht · 5 und 2 zum Eröffnen bei zähen Gegnern · 8 an · 2 bei Abklingen · 3 bei Abklingen · Hammer der Gerechtigkeit bei Zaubern · fast tot: Heiliges Licht · Notfall: Handauflegung"},
    {upTo = 39, flow = "Stufe 20–39 – vorher: Vergeltungsaura, Segen der Macht · 5 und 2 zum Eröffnen bei zähen Gegnern · 1 an · 2 bei Abklingen · 3 bei Abklingen · 6 gegen Untote und Dämonen · 4 nur bei mehreren · Hammer der Gerechtigkeit, dann 2 (Befehl trifft doppelt)"},
}

-- Schamane (06.12.2026 nach Wowhead-Lehrerlisten): Blitzschlag 1, Felsbeißer-Waffe 1, Welle der Heilung 1,
-- Erdschock 4, Blitzschlagschild 8, Flammenschock 10, Totem der Verbrennung 10, Totem der Erdstärke 10,
-- Flammenzunge-Waffe 10, Feuernova 12 (um ein Feuertotem), Frostschock 20, Geisterwolf 20, Geringe Welle der Heilung 20,
-- Magmatotem 26, Windzorn-Waffe 30, Kettenblitz 32, Windzorn-Totem 32; Talente nach den Plaenen: Sturmschlag 25,
-- Wasserschild 20, Blitzbeherrschung 48
shaman[1].stages = {
    {upTo = 9, flow = "Stufe 1–9 – vorher: Felsbeißer-Waffe, ab 8 Blitzschlagschild · 1 zum Ziehen, dann 1 bis er nah ist · ab 4: 5 zum Erledigen oder bei Zaubern · fast tot: Welle der Heilung · Mana knapp: Nahkampf"},
    {upTo = 19, flow = "Stufe 10–19 – vorher: Blitzschlagschild, Flammenzunge-Waffe · 3 stellen · 1 zum Ziehen · 2 nur, wenn er lange genug lebt · 1 Füller · 5 bei Zaubern oder zum Erledigen · mehrere: 7 (ab 12, braucht 3) · fast tot: Welle der Heilung"},
    {upTo = 31, flow = "Stufe 20–31 – vorher: Blitzschlagschild, Flammenzunge-Waffe · 3 stellen · 1 zum Ziehen · 2 halten · 1 Füller · 6 wenn ein Gegner nah kommt, dann zurückgehen · 5 bei Zaubern · mehrere: 8 (ab 26) · 7 bei Abklingen · fast tot: Geringe Welle der Heilung"},
    {upTo = 47, flow = "Stufe 32–47 – vorher: Blitzschlagschild, Flammenzunge-Waffe · 3 stellen · 1 zum Ziehen · 2 halten · 1 Füller · 5 bei Zaubern · 6 wenn ein Gegner nah kommt · mehrere: 8 stellen · 4 bei Abklingen · 7 bei Abklingen · fast tot: Geringe Welle der Heilung"},
}
shaman[2].stages = {
    {upTo = 9, flow = "Stufe 1–9 – vorher: Felsbeißer-Waffe, ab 8 Blitzschlagschild · 1 zum Ziehen · dann Nahkampf · ab 4: 4 bei Zaubern oder zum Erledigen · fast tot: Welle der Heilung"},
    {upTo = 19, flow = "Stufe 10–19 – vorher: Blitzschlagschild, Felsbeißer-Waffe · 5 und 6 stellen · 1 zum Ziehen · 3 halten · 4 als Füller, solange Mana reicht · mehrere: 7 (ab 12, braucht 5) · fast tot: Welle der Heilung · Mana knapp: nur Nahkampf"},
    {upTo = 29, flow = "Stufe 20–29 – vorher: Blitzschlagschild, Felsbeißer-Waffe · 5 und 6 stellen · 1 zum Ziehen · 3 halten · ab 25: 2 (Talent) bei Abklingen, gleich danach 4 · sonst 4 als Füller · 9 wenn ein Gegner wegläuft · mehrere: 8 (ab 26) · fast tot: Geringe Welle der Heilung · Geisterwolf zwischen den Kämpfen"},
    {upTo = 39, flow = "Stufe 30–39 – vorher: Blitzschlagschild, Windzorn-Waffe (langsame Zweihandwaffe), ab 32 Windzorn-Totem · 5 und 6 stellen · 1 zum Ziehen · 3 halten · 2 (Talent) bei Abklingen · 4 gleich danach · 9 wenn ein Gegner wegläuft · mehrere: 8 stellen · 7 bei Abklingen · fast tot: Geringe Welle der Heilung"},
}
shaman[3].stages = {
    {upTo = 9, flow = "Stufe 1–9 – vorher: Felsbeißer-Waffe, ab 8 Blitzschlagschild · 1 zum Ziehen · dann Nahkampf · ab 4: 3 bei Zaubern oder zum Erledigen · fast tot: Welle der Heilung"},
    {upTo = 19, flow = "Stufe 10–19 – vorher: Blitzschlagschild, Flammenzunge-Waffe · 4 stellen · 1 zum Ziehen · 2 · Nahkampf · 3 bei Zaubern · fast tot: Welle der Heilung · Mana knapp: nur Nahkampf"},
    {upTo = 31, flow = "Stufe 20–31 – vorher: Wasserschild (Talent), Flammenzunge-Waffe · 4 stellen · 1 zum Ziehen · 2 halten · 3 bei Zaubern · 6 wenn ein Gegner wegläuft · Heilen: Leiste 2, Geringe Welle der Heilung bei Gefahr · lange Kämpfe: Totem des heilenden Flusses"},
    {upTo = 39, flow = "Stufe 32–39 – vorher: Wasserschild, Flammenzunge-Waffe · 4 stellen · 1 zum Ziehen · 2 halten · mehrere: 7 bei Abklingen · 8 bei Abklingen · Heilen: Leiste 2"},
}

-- Druide Gleichgewicht: Zorn 1, Mal der Wildnis 1, Heilende Berührung 1, Mondfeuer 4, Verjüngung 4, Dornen 6,
-- Wucherwurzeln 8, Bärengestalt 10 (Zermalmen, Demoralisierendes Gebrüll 10), Nachwachsen 12, Prankenhieb 16,
-- Sternenfeuer 20, Katzengestalt 20, Omen der Klarsicht 20; Insektenschwarm Talent (Plan: 16. Punkt = Stufe 25)
druid[1].stages = {
    {upTo = 9, flow = "Stufe 1–9 – vorher: Mal der Wildnis, ab 6 Dornen · 1 zum Ziehen, dann 1 bis tot · ab 4: 3 zuerst, dann 1 · ab 8: 4, wenn er nah ist, und zurückgehen · fast tot: Heilende Berührung, ab 4 Verjüngung · Mana knapp: essen und trinken"},
    {upTo = 19, flow = "Stufe 10–19 – vorher: Mal der Wildnis, Dornen · 3 · 1 bis tot · nah: 4, zurückgehen, weiter 1 · mehrere nah: 6, dort Demoralisierendes Gebrüll und Prankenhieb (ab 16) · fast tot: Heilende Berührung, ab 12 Nachwachsen · Mana knapp: 6 für den Rest des Kampfes"},
    {upTo = 24, flow = "Stufe 20–24 – vorher: Mal der Wildnis, Dornen, Omen der Klarsicht · 2 zum Ziehen · 3 · 1 Füller · 2 bei Freizauber · nah: 4, zurückgehen · fast tot: Nachwachsen · Mana knapp: 6 oder 7"},
}
-- Druide Wilder Kampf: wie oben, dazu in Bärengestalt Wutanfall 12, Hieb 14, Prankenhieb 16;
-- Katzengestalt 20 (Klaue, Schreddern, Zerfetzen, Schleichen 20; Krallenhieb, Tigerfuror 24)
druid[2].stages = {
    {upTo = 9, flow = "Stufe 1–9 – vorher: Mal der Wildnis, ab 6 Dornen · 1 zum Ziehen · ab 4: 2 zuerst, dann 1 · ab 8: 3, wenn er nah ist, und zurückgehen · fast tot: Heilende Berührung, ab 4 Verjüngung · Mana knapp: Nahkampf"},
    {upTo = 15, flow = "Stufe 10–15 – vorher: Mal der Wildnis, Dornen · 2 zum Ziehen · 4 wenn er nah ist · in Bärengestalt: Demoralisierendes Gebrüll, dann Zermalmen bei genug Wut · ab 12 Wutanfall für Wut zum Start · ab 14 Hieb bei Zaubern · fast tot: raus aus der Gestalt, Heilende Berührung, ab 12 Nachwachsen"},
    {upTo = 19, flow = "Stufe 16–19 – vorher: Mal der Wildnis, Dornen · 2 zum Ziehen · 4 · Demoralisierendes Gebrüll · Zermalmen einzeln · Prankenhieb bei mehreren · Hieb bei Zaubern · fast tot: raus aus der Gestalt, Nachwachsen"},
}
-- Druide Wiederherstellung: wie Gleichgewicht, dazu Feenfeuer 18; Heil-Talente erst später (Wildwuchs 40)
druid[3].stages = {
    {upTo = 9, flow = "Stufe 1–9 – vorher: Mal der Wildnis, ab 6 Dornen · 1 zum Ziehen · ab 4: 2 zuerst, dann 1 · ab 8: 3, wenn er nah ist, und zurückgehen · fast tot: Heilende Berührung, ab 4 Verjüngung · Mana knapp: essen und trinken"},
    {upTo = 15, flow = "Stufe 10–15 – vorher: Mal der Wildnis, Dornen · 1 und 2 · nah: 3, zurückgehen, weiter 1 · zäher Gegner: 4, dort Demoralisierendes Gebrüll und Zermalmen · Heilen: Verjüngung zuerst, dann Heilende Berührung · ab 12 Nachwachsen"},
    {upTo = 19, flow = "Stufe 16–19 – vorher: Mal der Wildnis, Dornen · 1 und 2 · nah: 3, zurückgehen · mehrere nah: 4, Prankenhieb · Heilen: Leiste 2, Verjüngung zuerst · Feenfeuer (ab 18) zum Ziehen"},
}

-- ===== Tasten in Ablauf-Reihenfolge (15.11.2026, Nutzer-Wunsch) =====
-- Leiste 1 wird je Ausrichtung so umgeordnet, dass der Ablauf einfach 1, 2, 3 … ist.
-- Die Bauplaene oben behalten ihre Nummern; beim Laden wird umsortiert und jede
-- Platznummer in den Ablauf-Texten (Leveln/Dungeon/Raid) per slotMap umgeschrieben.
-- Talent-Plaetze (9-11) bleiben, Zahlen wie "Stufe 20", "5 Stapel", "Leiste 2" bleiben.
local KEY_OVERRIDE = {
    MAGE = {[1] = {1, 2, 3, 6, 4, 5, 7, 8},       -- Arkan: vor Stufe 20 ist Frostblitz der Hauptzauber
        [2] = {1, 2, 3, 4, 5, 6, 7, 8},           -- Feuer: Plaetze wie im Bauplan (06.12.2026)
        [3] = {1, 2, 3, 4, 5, 6, 7, 8, 9}},       -- Frost: Plaetze wie im Bauplan (06.12.2026 ohne Geschosse)
    -- Schurke: Leisten stehen seit 06.12.2026 schon in Tasten-Reihenfolge
    ROGUE = {[1] = {1, 2, 3, 4, 5, 6, 7, 8, 9}, [2] = {1, 2, 3, 4, 5, 6, 7, 8}, [3] = {1, 2, 3, 4, 5, 6, 7, 8, 9}},
    -- Krieger: seit 06.12.2026 ebenfalls schon in Tasten-Reihenfolge
    WARRIOR = {[1] = {1, 2, 3, 4, 5, 6, 7, 8, 9}, [2] = {1, 2, 3, 4, 5, 6, 7, 8, 9}, [3] = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10}},
    HUNTER = {[1] = {1, 2, 3, 4, 5, 6, 7, 8}, [2] = {1, 2, 3, 4, 5, 6, 7, 8}, [3] = {1, 2, 3, 4, 5, 6, 7, 8, 9}},
    WARLOCK = {[1] = {1, 2, 3, 4, 5, 6, 7, 8}, [2] = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10}, [3] = {1, 2, 3, 4, 5, 6, 7, 8}},
    PALADIN = {[1] = {1, 2, 3, 4, 5, 6, 7, 8, 9}, [2] = {1, 2, 3, 4, 5, 6, 7, 8}, [3] = {1, 2, 3, 4, 5, 6, 7, 8}},
    SHAMAN = {[1] = {1, 2, 3, 4, 5, 6, 7, 8}, [2] = {1, 2, 3, 4, 5, 6, 7, 8, 9}, [3] = {1, 2, 3, 4, 5, 6, 7, 8}},
    DRUID = {[1] = {1, 2, 3, 4, 5, 6, 7, 8}, [2] = {1, 2, 3, 4, 5}, [3] = {1, 2, 3, 4, 5, 6, 7}},
}
-- Ist die Zahl an dieser Stelle ein Platz-Bezug? (nicht "Stufe 20", "5 Stapel", "3x" …)
function Data.IsSlotRef(text, s, e, n, fixed)
    if n < 1 or n > fixed then return false end
    local before, after = text:sub(1, s - 1), text:sub(e + 1)
    if after:match("^%s*[%%+%-]") or after:match("^%s*–") or after:match("^x[%s%)]") or after:match("^%s+Punkt") or after:match("^%s+Stapel") or after:match("^%s+Energie")
        or after:match("^%s+Ladung") then return false end
    -- "Stufe 1–3": auch die Zahl nach dem Strich ist eine Stufe (Fund 25.11.2026: sonst wird sie als Platz umgeschrieben)
    if before:match("Stufe%s*%d+%s*–%s*$") or before:match("^%s*%d+%s*–%s*$") then return false end
    if before:match("Stufe%s*$") or before:match("Leiste%s*$") or before:match("bis%s*$") or before:match("[%d%.]$")
        or before:match("ab%s*$") or before:match("unter%s*$") or before:match("auf%s*$") then return false end
    return true
end
-- Alle Platz-Bezuege eines Ablaufs in Reihenfolge des ersten Auftretens
function Data.FlowSlots(flow, fixed)
    local order, seen = {}, {}
    flow = (flow or ""):gsub("^Vorher:[^·]*·%s*", "")
    local pos = 1
    while true do
        local s, e, num = flow:find("(%d+)", pos)
        if not s then break end
        local n = tonumber(num)
        if Data.IsSlotRef(flow, s, e, n, fixed) and not seen[n] then seen[n] = true order[#order + 1] = n end
        pos = e + 1
    end
    return order
end
-- Zahlen eines (auch uebersetzten) Ablauf-Texts auf die neuen Plaetze umschreiben
function Data.RemapFlow(text, map, fixed)
    if type(text) ~= "string" or not map then return text end
    local out, pos = {}, 1
    while true do
        local s, e, num = text:find("(%d+)", pos)
        if not s then break end
        out[#out + 1] = text:sub(pos, s - 1)
        local n = tonumber(num)
        out[#out + 1] = (Data.IsSlotRef(text, s, e, n, fixed) and map[n]) and tostring(map[n]) or num
        pos = e + 1
    end
    out[#out + 1] = text:sub(pos)
    return table.concat(out)
end
function Data.ApplyKeyOrder()
    for cls, def in pairs(Data.classes) do
        for spec, b in pairs(def.build or {}) do
            local bar = b.bars and b.bars[1]
            if bar and not b.slotMap then
                local fixed, fixedSlots, talentSlots = 0, {}, {}
                for _, st in ipairs(bar.slots) do
                    if st.talent then talentSlots[#talentSlots + 1] = st else fixed = fixed + 1 fixedSlots[fixed] = st end
                end
                local order = KEY_OVERRIDE[cls] and KEY_OVERRIDE[cls][spec]
                if not order then
                    order = Data.FlowSlots(b.flow, fixed)
                    local used = {}
                    for _, n in ipairs(order) do used[n] = true end
                    for i = 1, fixed do if not used[i] then order[#order + 1] = i end end
                end
                local slots, map = {}, {}
                for newPos, oldPos in ipairs(order) do slots[newPos] = fixedSlots[oldPos] map[oldPos] = newPos end
                for _, st in ipairs(talentSlots) do slots[#slots + 1] = st end
                -- neue Tabelle: gemeinsame Kampfleisten anderer Ausrichtungen bleiben unberuehrt
                local newBar = {}
                for k, v in pairs(bar) do newBar[k] = v end
                newBar.slots = slots
                b.bars[1] = newBar
                b.slotMap, b.slotFixed = map, fixed
            end
        end
    end
end
Data.ApplyKeyOrder()

-- ===== Raid-Skillungen Stufe 60 (19.11.2026; 16.12.2026 nach der Raid-Oeffnung am 9.12. gegen Wowhead abgeglichen:
-- 22 von 27 unveraendert, geaendert Waffen-Krieger, Schatten-Priester, Verstaerkungs-Schamane, Wiederherstellungs-Druide) =====
-- Talentwahl aus foreverspec.com (Stand 13.11.2026, Live 1.60.1.70790) als Fakten; Talentnummern ueber die
-- Spieltabellen von Forever 1.60.1.70959 (wago.tools, scripts/raid_talents.py), je 51 Punkte geprueft.
-- Gilt in der Situation "Raid" (in Schlachtzuegen automatisch); Text-Hinweis talentsNote im Klassen-Reiter.
local RAID_NOTE = "Raid-Skillung"
paladin[1].situations.raid.talents = {{20205, 5}, {20237, 3}, {1310899, 2}, {429144, 1}, {20216, 1}, {20210, 5}, {1310904, 2}, {426065, 2}, {1328548, 1}, {1311606, 1}, {1328550, 2}, {5923, 5}, {1310911, 1}, {20257, 5}, {1224697, 2}, {20101, 5}, {20117, 3}, {1311074, 3}, {26022, 2}}  -- Heilig 31/7/13 (Wowhead 06.12.2026)
paladin[1].situations.raid.talentsNote = RAID_NOTE
druid[3].situations.raid.talents = {{16814, 5}, {1223081, 5}, {1223082, 2}, {1223083, 1}, {17003, 5}, {17069, 5}, {17063, 5}, {17106, 3}, {17104, 5}, {1328621, 1}, {17111, 3}, {18562, 1}, {17116, 1}, {1309631, 3}, {17074, 5}, {408120, 1}}  -- Wiederherstellung 13/0/38 (Wowhead 15.12.2026 „Deep Resto“, Wildwuchs stark gebufft)
druid[3].situations.raid.talentsNote = RAID_NOTE
druid[2].situations.raid.talents = {{1223081, 5}, {1223082, 2}, {16819, 2}, {16934, 5}, {17002, 2}, {16947, 3}, {16929, 3}, {16998, 2}, {1238122, 1}, {16942, 2}, {16972, 3}, {1328617, 1}, {1328613, 1}, {17007, 1}, {1223242, 2}, {1223246, 4}, {407995, 1}, {1322605, 1}, {17003, 5}, {17069, 5}}  -- Hybrid Baer/Katze 9/32/10 (Wowhead 06.12.2026)
druid[2].situations.raid.talentsNote = "Raid-Skillung (Bär und Katze)"
shaman[3].situations.raid.talents = {{16043, 2}, {16255, 5}, {17485, 5}, {16258, 2}, {1223030, 1}, {16262, 2}, {16182, 5}, {16179, 3}, {1223033, 3}, {16176, 3}, {16181, 3}, {408510, 1}, {16194, 5}, {16190, 1}, {29206, 3}, {16188, 1}, {16178, 5}, {408521, 1}}  -- Wiederherstellung 0/17/34 (Wowhead 06.12.2026, Geisterwolf)
shaman[3].situations.raid.talentsNote = RAID_NOTE

-- Schadensklassen (gleiche Quelle/Version, je 51 Punkte geprueft; Taeuschung: Seite hat keine Raid-Skillung,
-- dort deren Stufe-60-Plan). Priester Disziplin/Schatten stehen in Data.lua.
local function Raid(spec, talents, note)
    spec.situations = spec.situations or {}
    spec.situations.raid = spec.situations.raid or {}
    spec.situations.raid.talents = talents
    spec.situations.raid.talentsNote = note or RAID_NOTE
end
-- Paladin: 06.12.2026 nach Wowhead (Schutz Standard 0/35/16, Vergeltung Entfesselter Zorn 12/8/31), nach Baum/Reihe
Raid(paladin[2], {{20127, 5}, {20189, 3}, {1224697, 2}, {1311015, 1}, {20150, 2}, {20143, 3}, {1310994, 1}, {20468, 3}, {20096, 5}, {20925, 1}, {20177, 5}, {1311034, 3}, {1328544, 1}, {20060, 5}, {25956, 2}, {20117, 3}, {1311074, 3}, {26022, 2}, {1311087, 1}}, "Raid-Skillung (Schutz/Tank)")
Raid(paladin[3], {{20262, 5}, {20224, 5}, {1237268, 2}, {20257, 5}, {20189, 3}, {20101, 5}, {25956, 2}, {20117, 3}, {1311074, 3}, {9453, 1}, {20375, 1}, {26022, 2}, {1311087, 1}, {20111, 3}, {20066, 1}, {20049, 3}, {1311084, 5}, {1310735, 1}})
-- Krieger: 06.12.2026 nach Wowhead (Waffen 32/17/2, Furor mit zwei Waffen 17/34/0, Schutz 4/15/32), Seiten-Reihenfolge
Raid(warrior[1], {{12282, 3}, {12286, 3}, {12290, 2}, {12295, 3}, {12834, 3}, {12296, 1}, {16493, 2}, {12163, 3}, {12292, 1}, {1289682, 2}, {1290261, 5}, {12862, 2}, {12294, 1}, {12301, 2}, {12320, 5}, {1310222, 1}, {12322, 5}, {12317, 5}, {20502, 2}})
Raid(warrior[2], {{12286, 3}, {12282, 3}, {12295, 3}, {12290, 2}, {12834, 3}, {12296, 1}, {16493, 2}, {12320, 5}, {12322, 5}, {1323963, 3}, {12317, 4}, {23584, 5}, {1329555, 1}, {20502, 2}, {12328, 1}, {20500, 2}, {1310315, 2}, {12319, 3}, {23881, 1}})
Raid(warrior[3], {{12298, 5}, {12797, 3}, {12297, 5}, {1310316, 2}, {12975, 1}, {12792, 3}, {1310317, 1}, {12312, 2}, {12809, 1}, {29787, 3}, {16538, 5}, {23922, 1}, {12320, 5}, {12322, 5}, {12317, 5}, {16462, 4}}, "Raid-Skillung (Schutz/Tank)")
-- Schurke: 06.12.2026 nach Wowhead (Raid-/Dungeon-Builds, Stand 24.11./5.12.); Täuschung = „Deep Sub“ 12/8/31,
-- Meucheln 31/19/1, Kampf mit Finsterem Stoß 16/35/0. Reihenfolge so, dass jede Reihe freigeschaltet ist.
Raid(rogue[1], {{14138, 5}, {14156, 3}, {14165, 3}, {14128, 2}, {1329256, 1}, {14983, 1}, {14113, 2}, {16513, 3}, {14177, 1}, {14179, 5}, {1329328, 1}, {14186, 3}, {399956, 1}, {14162, 3}, {13732, 2}, {13705, 3}, {1224716, 3}, {13742, 2}, {1329265, 2}, {18427, 3}, {1310711, 1}, {14057, 1}})
Raid(rogue[2], {{14138, 5}, {14156, 3}, {14165, 3}, {14128, 2}, {14983, 2}, {14177, 1}, {14162, 3}, {13732, 2}, {13705, 3}, {13713, 1}, {13743, 2}, {13742, 2}, {1329265, 2}, {30919, 2}, {18427, 3}, {1310711, 1}, {13715, 2}, {13877, 1}, {13960, 5}, {1329284, 5}, {13750, 1}})
Raid(rogue[3], {{14057, 5}, {13958, 3}, {14082, 2}, {13975, 3}, {13976, 3}, {14183, 1}, {14171, 3}, {13981, 2}, {14278, 1}, {14185, 1}, {16511, 1}, {1329286, 5}, {1316709, 1}, {14138, 5}, {14156, 3}, {14168, 2}, {14128, 1}, {1329256, 1}, {14162, 3}, {13732, 2}, {13705, 3}})
-- Jäger: 06.12.2026 nach Wowhead (Tierherrschaft 31/20/0, Treffsicherheit 7/39/5, Überleben Nahkampf 16/10/25)
Raid(hunter[1], {{19552, 5}, {1223755, 2}, {19583, 3}, {19596, 1}, {19616, 5}, {1293241, 1}, {19598, 5}, {19577, 1}, {19590, 2}, {19621, 5}, {19574, 1}, {19426, 5}, {1223984, 5}, {1310661, 3}, {415405, 2}, {1299346, 1}, {19485, 4}})
Raid(hunter[2], {{19426, 5}, {1223984, 5}, {415405, 2}, {19454, 5}, {1299346, 1}, {19485, 5}, {1223987, 2}, {19507, 5}, {1310687, 1}, {19552, 5}, {19416, 5}, {24293, 5}, {1310661, 3}, {1223755, 2}})
Raid(hunter[3], {{24293, 5}, {19159, 2}, {19255, 3}, {19290, 3}, {19239, 2}, {1310627, 5}, {1317257, 1}, {1310532, 2}, {19552, 5}, {1223755, 2}, {24443, 2}, {19583, 1}, {19616, 5}, {1293241, 1}, {19426, 5}, {440529, 2}, {1223984, 5}})
-- Magier: 06.12.2026 nach Wowhead (Arkan mit Feuer 32/16/3, Feuer tief 16/32/3, Frost 18/0/33)
Raid(mage[1], {{11237, 5}, {11210, 2}, {11213, 5}, {400588, 2}, {11242, 3}, {400574, 1}, {18462, 3}, {1326079, 1}, {12043, 1}, {11232, 5}, {15058, 3}, {12042, 1}, {18459, 5}, {11069, 2}, {11119, 5}, {11366, 1}, {11078, 2}, {400624, 1}, {29438, 3}})
Raid(mage[2], {{11237, 5}, {11210, 2}, {11213, 5}, {400588, 2}, {400574, 1}, {18462, 1}, {18459, 5}, {11069, 5}, {11119, 5}, {11366, 1}, {11078, 2}, {11095, 3}, {400624, 1}, {29074, 3}, {11115, 3}, {11124, 3}, {11129, 1}, {29438, 3}})
Raid(mage[3], {{6057, 2}, {28574, 3}, {11210, 2}, {29441, 2}, {11213, 5}, {11247, 1}, {18462, 3}, {11070, 5}, {29438, 3}, {11207, 5}, {11160, 2}, {1312002, 1}, {16757, 2}, {11170, 3}, {11190, 3}, {12472, 1}, {400647, 2}, {11180, 5}, {11426, 1}})
-- Hexenmeister: 06.12.2026 nach Wowhead (Gebrechen Zermürben 35/11/5, Dämonologie Feuer 2/31/18, Zerstörung Sayaad 14/4/33)
Raid(warlock[1], {{18182, 2}, {18174, 5}, {17810, 5}, {18288, 1}, {18827, 2}, {427712, 3}, {1310949, 5}, {18094, 2}, {18265, 1}, {17804, 3}, {18271, 5}, {1316697, 1}, {18697, 5}, {1235316, 2}, {18731, 3}, {18788, 1}, {17793, 5}})
Raid(warlock[2], {{18174, 1}, {17810, 1}, {18694, 3}, {18769, 5}, {18731, 3}, {1225214, 2}, {18788, 1}, {18709, 2}, {440870, 2}, {1293695, 3}, {19028, 1}, {412732, 3}, {23785, 5}, {425464, 1}, {17788, 5}, {18119, 5}, {17959, 5}, {17927, 3}})
Raid(warlock[3], {{18182, 2}, {18174, 5}, {17810, 3}, {18288, 1}, {427712, 3}, {18769, 4}, {17788, 5}, {17778, 3}, {18119, 5}, {17959, 5}, {17877, 1}, {17927, 3}, {1293817, 1}, {1225228, 1}, {412751, 3}, {426316, 5}, {412758, 1}})
-- Werte im Raid nach den Wowhead-Werteseiten (06.12.2026); beim Leveln gelten weiter die Grundwerte der Baupläne
-- (Trefferwertung ist beim Leveln selten und gegen gleichstufige Gegner kaum nötig)
for _, x in ipairs({
    {warrior[1], {"Stärke", "Kritische Treffer", "Trefferchance"}}, {warrior[2], {"Stärke", "Kritische Treffer", "Trefferchance"}},
    {hunter[1], {"Trefferchance", "Kritische Treffer", "Beweglichkeit"}}, {hunter[2], {"Trefferchance", "Kritische Treffer", "Beweglichkeit"}},
    {hunter[3], {"Trefferchance", "Kritische Treffer", "Beweglichkeit"}},
    {mage[1], {"Trefferchance", "Zauberschaden", "Kritische Treffer"}}, {mage[2], {"Trefferchance", "Zauberschaden", "Kritische Treffer"}},
    {mage[3], {"Trefferchance", "Zauberschaden", "Kritische Treffer"}},
    {warlock[1], {"Zauberschaden", "Kritische Treffer", "Trefferchance"}}, {warlock[2], {"Zauberschaden", "Trefferchance", "Kritische Treffer"}},
    {warlock[3], {"Zauberschaden", "Trefferchance", "Kritische Treffer"}},
}) do
    x[1].situations = x[1].situations or {}
    x[1].situations.raid = x[1].situations.raid or {}
    x[1].situations.raid.stats = x[2]
end
-- Druide Gleichgewicht: 06.12.2026 nach Wowhead (Kern + Traumzustand/Feinsinnigkeit 35/0/16), nach Baum/Reihe
Raid(druid[1], {{16814, 5}, {1223081, 5}, {16845, 3}, {16821, 2}, {1223082, 2}, {16819, 2}, {1223083, 1}, {5570, 1}, {16909, 5}, {16880, 1}, {408248, 3}, {408258, 4}, {24858, 1}, {17063, 5}, {17069, 5}, {17106, 3}, {17118, 3}})
-- Schamane: 06.12.2026 nach Wowhead (Elementar mit Manaflut 31/4/16, Verstaerkung 17/34/0), nach Baum/Reihe
Raid(shaman[1], {{16039, 3}, {16035, 5}, {16578, 3}, {16038, 3}, {16164, 1}, {16086, 2}, {29062, 3}, {1222988, 1}, {16120, 1}, {408438, 3}, {16089, 5}, {16166, 1}, {16255, 4}, {16179, 5}, {1223033, 3}, {29187, 1}, {16173, 5}, {408510, 1}, {16190, 1}})
Raid(shaman[2], {{16035, 5}, {30160, 3}, {16040, 3}, {16038, 3}, {16164, 1}, {16086, 2}, {16255, 5}, {17485, 3}, {415140, 3}, {16266, 3}, {1223030, 1}, {16256, 5}, {17364, 1}, {16262, 2}, {16268, 1}, {30812, 2}, {1223031, 1}, {408498, 5}, {425336, 1}, {16179, 1}})
