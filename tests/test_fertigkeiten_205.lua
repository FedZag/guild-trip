-- Offline-Test 06.12.2026: Fenster „Fertigkeiten“ (ONE_Core/Skills.lua) – Gruppen aus den Spiel-Ueberschriften,
-- Weglassen (Sprachen, Reiten 1/1, Ruestung), Zustaende und Hinweise (Lehrer, voll, gemeistert), Summe,
-- Aufleuchten bei gestiegenen Werten, geheime Werte im Kampf, graue Waffen, Klicks, /trip skills und Minimap-Menue.
local root = arg[1] or "src"
local clock = 100
GetTime = function() return clock end
local lvl = 30
UnitLevel = function() return lvl end
UnitClass = function() return "Krieger", "WARRIOR" end

-- Spiel-Fertigkeitenliste (Classic: name, isHeader, isExpanded, rank, temp, mod, max)
local lines
local function Reset()
    lines = {
        {"Berufe", true, true},
        {"Bergbau", false, nil, 75, 0, 0, 75},
        {"Schmiedekunst", false, nil, 52, 0, 0, 75},
        {"Sekundäre Fertigkeiten", true, true},
        {"Kochkunst", false, nil, 300, 0, 0, 300},
        {"Erste Hilfe", false, nil, 146, 0, 0, 150},
        {"Reiten", false, nil, 1, 0, 0, 1},
        {"Waffenfertigkeiten", true, true},
        {"Einhandschwerter", false, nil, 145, 0, 5, 150},
        {"Verteidigung", false, nil, 150, 0, 0, 150},
        {"Klassenfertigkeiten", true, true},
        {"Schlossknacken", false, nil, 80, 0, 0, 150},
        {"Rüstungssachverstand", true, true},
        {"Plattenpanzer", false, nil, 1, 0, 0, 1},
        {"Sprachen", true, true},
        {"Sprache: Orcisch", false, nil, 300, 0, 0, 300},
    }
end
Reset()
-- Zeile nach Namen aendern (Einfuegen verschiebt die Nummern)
local function Set(name, field, value)
    for _, l in ipairs(lines) do if l[1] == name then l[field] = value return end end
    error("keine Zeile " .. name)
end
local secret = false
GetNumSkillLines = function() return #lines end
GetSkillLineInfo = function(i) local l = lines[i] return l[1], l[2], l[3], l[4], l[5], l[6], l[7] end
issecretvalue = function(v) return secret and type(v) == "number" end

-- einfache Rahmen-Attrappen
local Methods = {}
local function Obj(kind)
    return setmetatable({kind = kind, scripts = {}, shown = true}, {__index = function(_, k)
        return Methods[k] or (type(k) == "string" and k:match("^%u") and function() end) or nil
    end})
end
function Methods.SetScript(s, k, fn) s.scripts[k] = fn end
Methods.HookScript = Methods.SetScript
function Methods.Show(s) s.shown = true end
function Methods.Hide(s) s.shown = false end
function Methods.IsShown(s) return s.shown end
function Methods.SetText(s, t) s.text = t end
function Methods.GetText(s) return s.text end
function Methods.SetAlpha(s, a) s.alpha = a end
function Methods.SetHeight(s, h) s.height = h s.h = h end
function Methods.SetWidth(s, w) s.w = w end
function Methods.SetSize(s, w, h) s.w, s.h = w, h end
function Methods.ClearAllPoints(s) s.anchor = nil end
function Methods.SetPoint(s, p, rel, rp, x, y) if rel == UIParent then s.anchor = {p, rel, rp, x, y} end end
function Methods.SetTextColor(s, r, g, b) s.color = {r, g, b} end
function Methods.CreateTexture() return Obj("tex") end
function Methods.CreateFontString() return Obj("fs") end
CreateFrame = function(kind, name)
    local f = Obj(kind)
    if name then _G[name] = f end
    return f
end
UIParent = Obj("Frame")
UISpecialFrames = {}

local ONE = {db = {}, modules = {}}
_G.ProjectONE = ONE
local slash = {}
function ONE:RegisterSlash(name, fn, help) slash[name] = {fn = fn, help = help} return true end
local attached
ONE.WindowLook = {Attach = function(_, owner, gear, opts) attached = {owner = owner, gear = gear, opts = opts} return attached end,
    ApplyBg = function() end, Color = function() return 1, 1, 1 end, Toggle = function() end}
ONE.Widgets = {CloseButton = function() return Obj("Button") end,
    Button = function(_, parent, text, w, h, point, x, y, cb) local b = Obj("Button") b.label, b.onClick = text, cb return b end}
ONE.Kit = {ShowScrollBar = function(_, needed) ONE.scrollShown = needed end}

assert(loadfile(root .. "/ONE_Core/GameText.lua"))("ONE_Core", ONE)
assert(loadfile(root .. "/ONE_Core/Skills.lua"))("ONE_Core", ONE)
local S = ONE.Skills
assert(S and S.W >= 300 and S.W <= 420, "kompakt: 300–420 px breit, ist " .. tostring(S.W))
assert(S.COLS >= 3 and S.COLS <= 4)

-- 1) Lesen und Gruppen
assert(S:Update() == true)
local m = S:Model()
local by, tiles = {}, {}
for _, g in ipairs(m.groups) do
    by[g.key] = g
    for _, t in ipairs(g.tiles) do tiles[t.name] = t end
end
assert(#m.groups == 3 and m.groups[1].key == "prof" and m.groups[2].key == "weapon" and m.groups[3].key == "other")
assert(#by.prof.tiles == 4, "Bergbau, Schmiedekunst, Kochkunst, Erste Hilfe")
assert(tiles["Kochkunst"].group == "prof" and tiles["Erste Hilfe"].second)
assert(tiles["Einhandschwerter"].group == "weapon" and tiles["Einhandschwerter"].key == "sword1")
assert(tiles["Verteidigung"].group == "weapon" and tiles["Verteidigung"].key == "defense")
assert(tiles["Schlossknacken"].group == "other")
assert(not tiles["Reiten"] and not tiles["Plattenpanzer"] and not tiles["Sprache: Orcisch"], "weglassen")
assert(tiles["Bergbau"].icon:find("Trade_Mining", 1, true) and tiles["Einhandschwerter"].icon:find("INV_Sword_04", 1, true))

-- 2) Zustaende und Hinweise
assert(tiles["Bergbau"].state == "trainer" and tiles["Bergbau"].hint == "Beim Lehrer erhöhen", "75/75")
assert(tiles["Erste Hilfe"].state == "trainer", "146/150: 5 vor der Grenze")
assert(tiles["Schmiedekunst"].state == "normal" and tiles["Schmiedekunst"].hint == nil, "52/75")
assert(tiles["Kochkunst"].state == "max" and tiles["Kochkunst"].hint == "Gemeistert", "300/300 gruen")
assert(tiles["Einhandschwerter"].state == "normal" and tiles["Einhandschwerter"].hint == nil, "145/150 bei Stufe 30: kein Hinweis")
assert(tiles["Verteidigung"].state == "max" and tiles["Verteidigung"].hint == "voll", "150 = 5 x Stufe 30")
assert(tiles["Schlossknacken"].state == "normal")
-- Grenzfaelle der Regeln
assert(S.State({group = "prof", rank = 70, max = 75}) == "trainer" and S.State({group = "prof", rank = 69, max = 75}) == "normal")
assert(S.State({group = "prof", rank = 290, max = 300}) == "normal", "300 ist keine Lehrer-Grenze")
assert(S.State({group = "weapon", rank = 150, max = 150}, 31) == "normal", "Stufe 31: Grenze waere 155")
assert(S.State({group = "weapon", rank = 300, max = 300}, 60) == "max")
-- Ueberschriften unbekannt (andere Sprache): Namen entscheiden, Sprachen per Namen
assert(S.Classify("???", "Kochkunst", 75) == "prof" and S.Classify("???", "Dolche", 150) == "weapon")
assert(S.Classify("Languages", "Language: Orcish", 300) == nil and S.Classify("???", "Sprache: Gemeinsprache", 300) == nil)
assert(S.Classify("Secondary Skills", "Riding", 1) == nil and S.Classify("Secondary Skills", "Riding", 75) == "other")
assert(S.Classify("Weapon Skills", "Defense", 150) == "weapon" and S.Classify("Armor Proficiencies", "Mail", 1) == nil)

-- 3) Summe: alle gezeigten Werte (ohne Weggelassenes)
assert(m.total == 75 + 52 + 300 + 146 + 145 + 150 + 80, "Summe " .. m.total)
assert(not m.collapsed and not m.empty)

-- 4) Tooltip-Texte
local function Has(list, part) for _, l in ipairs(list) do if l[1]:find(part, 1, true) then return true end end end
local tt = S:TooltipLines(tiles["Bergbau"], 30)
assert(Has(tt, "Fertigkeit: 75 / 75") and Has(tt, "bis 150"))
tt = S:TooltipLines(tiles["Einhandschwerter"], 30)
assert(Has(tt, "Bonus") and Has(tt, "+5") and Has(tt, "kämpfst"))
assert(Has(S:TooltipLines(tiles["Verteidigung"], 30), "bis 155"))

-- 5) Aufleuchten: erstes Lesen nichts, dann nur gestiegene und neu gelernte
for _, t in pairs(tiles) do assert(not t.flash, "beim ersten Lesen leuchtet nichts: " .. t.name) end
Set("Einhandschwerter", 4, 146)                                        -- Schwert +1
table.insert(lines, 4, {"Alchemie", false, nil, 1, 0, 0, 75})          -- neu gelernt
clock = 101
assert(S:Update())
m = S:Model()
tiles = {}
for _, g in ipairs(m.groups) do for _, t in ipairs(g.tiles) do tiles[t.name] = t end end
assert(tiles["Einhandschwerter"].flash and tiles["Alchemie"].flash, "gestiegen / neu")
assert(not tiles["Bergbau"].flash and not tiles["Kochkunst"].flash)
assert(m.total == 75 + 52 + 300 + 146 + 146 + 150 + 80 + 1)
clock = 101 + S.KEEP + 1
m = S:Model()
for _, g in ipairs(m.groups) do for _, t in ipairs(g.tiles) do assert(not t.flash, "verblasst: " .. t.name) end end

-- 6) Geheime Werte im Kampf: letzter Stand bleibt
secret = true
Set("Einhandschwerter", 4, 150)
assert(S:Update() == false and S.blocked == "secret")
m = S:Model()
assert(m.total == 75 + 52 + 300 + 146 + 146 + 150 + 80 + 1, "alter Stand bleibt")
secret = false
assert(S:Update())
clock = 200
-- ohne Spiel-Funktion: leer, aber kein Fehler
local keepNum = GetNumSkillLines
GetNumSkillLines = nil
local S2 = {}
for k, v in pairs(S) do S2[k] = v end
S2.rows, S2.last = nil, nil
assert(S.Read(S2) == nil)
GetNumSkillLines = keepNum

-- 7) Graue Waffen (nur mit ONE_Classes; seit Spieltest 06.12. abgeschaltet, Weg bleibt fuer andere Clients) und eingeklappte Gruppen
S.WEAPONS = true
ONE.Weapons = {byClass = {WARRIOR = {"sword1", "dagger", "bow"}},
    byKey = {sword1 = {key = "sword1", name = "Einhandschwerter"}, dagger = {key = "dagger", name = "Dolche"}, bow = {key = "bow", name = "Bögen"}},
    Known = function(w) return w.key == "bow" end}                     -- Bogen: als Zauber bekannt, Liste kennt ihn nicht
m = S:Model()
local grey = {}
for _, g in ipairs(m.groups) do for _, t in ipairs(g.tiles) do if t.missing then grey[#grey + 1] = t end end end
assert(#grey == 1 and grey[1].name == "Dolche" and grey[1].state == "missing" and grey[1].hint == "Beim Waffenmeister")
assert(grey[1].icon:find("ShortBlade", 1, true))
assert(m.total == 75 + 52 + 300 + 146 + 150 + 150 + 80 + 1, "graue Kacheln zaehlen nicht")
ONE.db.skillsWindow = {showMissing = false}
m = S:Model()
for _, g in ipairs(m.groups) do for _, t in ipairs(g.tiles) do assert(not t.missing, "abgeschaltet") end end
ONE.db.skillsWindow = nil
S.WEAPONS = nil
Set("Waffenfertigkeiten", 3, false)                                     -- Waffen im Spiel eingeklappt
assert(S:Update() and S:Model().collapsed == true)
Set("Waffenfertigkeiten", 3, true)
S:Update()

-- 8) Klicks: Beruf -> Berufe › Fehlt dir (mit Filter), Waffe -> Klasse › Bewaffnung, grau -> Navi
local navigated
local craftStore = {}
ONE.UI = {tabs = {crafting = {}, classes = {}}, Navigate = function(_, id) navigated = id return true end}
ONE.ns = {crafting = {Recipes = {Store = function() return craftStore end},
    Finder = {MyProfessions = function() return {{prof = "Bergbau", skill = 75}} end}}}
assert(S:Click({group = "prof", name = "Bergbau"}) and navigated == "crafting" and craftStore.view == "missing" and craftStore.missFilter == "Bergbau")
assert(S:Click({group = "prof", name = "Kochkunst"}) and craftStore.missFilter == nil, "nicht in der Liste: alle Berufe")
navigated = nil
assert(S:Click({group = "weapon", name = "Einhandschwerter", key = "sword1"}) and navigated == "classes" and ONE.db.classGuide.view == "weapons")
local navi
ONE.Weapons.Rows = function(_, cls) assert(cls == "WARRIOR") return {{key = "dagger", trainer = {npc = "Sayoc"}}} end
ONE.Weapons.Navi = function(row) navi = row.trainer.npc return true end
ONE.Weapons.TrainerText = function(row) return row.trainer.npc .. "  ·  Orgrimmar" end
ONE.modules.nav = {}
navigated = nil
assert(S:Click({group = "weapon", name = "Dolche", key = "dagger", missing = true}) and navi == "Sayoc" and navigated == nil)
assert(Has(S:TooltipLines({group = "weapon", name = "Dolche", key = "dagger", missing = true}), "Sayoc"))
assert(Has(S:TooltipLines({group = "weapon", name = "Dolche", key = "dagger", missing = true}), "Navi zum Waffenmeister"))
assert(S:Click({group = "other", name = "Schlossknacken"}) == false)
-- ohne Module: nichts passiert, kein Fehler
ONE.UI, ONE.ns = nil, nil
assert(S:Click({group = "prof", name = "Bergbau"}) == false and S:Click({group = "weapon", name = "Dolche", key = "x"}) == false)

-- 9) Fenster: oeffnen, Kacheln, Summe, Aufleuchten wird einmal gezeigt, ESC, Zahnrad + Rechtsklick
Set("Einhandschwerter", 4, 151)
clock = 300
S:Update()
local f = S:Open()
assert(f and f.shown and _G.GuildTripSkills == f)
local inSpecial = false
for _, n in ipairs(UISpecialFrames) do if n == "GuildTripSkills" then inSpecial = true end end
assert(inSpecial, "ESC schliesst")
assert(attached and attached.owner == f and attached.opts.def == S.LOOK and attached.opts.frameClick)
local menu = attached.opts.menu()
assert(#menu == 1 and menu[1].text == "Anzeige" and #menu[1].sub == 2, "nur die Wahl Fenster/Randleiste (kein Waffen-Schalter)")
assert(menu[1].sub[1].selected() and not menu[1].sub[2].selected(), "Standard: Fenster")
assert(f.total.text == "Gesamt: " .. S.model.total)
local shownTiles, flashed = 0, 0
for _, t in ipairs(f.tiles) do
    if t.shown then shownTiles = shownTiles + 1 end
    if t.glowStart then flashed = flashed + 1 end
end
assert(shownTiles == S.model.count and shownTiles == 8, "8 Kacheln (keine graue Waffe mehr), ist " .. shownTiles)
assert(flashed == 1 and S.flash["Einhandschwerter"] == nil, "Aufleuchten einmal gezeigt")
assert(f.height and f.height >= S.TOP + S.BOTTOM and f.height <= S.TOP + S.MAXVIEW + S.BOTTOM)
-- Position merken (ziehen)
Methods.GetLeft = function() return 400 end
Methods.GetTop = function() return 700 end
f.scripts.OnDragStop(f)
assert(ONE.db.skillsWindow.pos[1] == 400 and ONE.db.skillsWindow.pos[2] == 700)
-- Groesse aendern: Fenster bleibt an derselben Bildschirmstelle (Pruefung 06.12.)
Methods.SetScale = function(s2, v) s2.scale = v end
Methods.GetScale = function(s2) return s2.scale or 1 end
S.LOOK.scale.set(1.25)
assert(f.scale == 1.25 and f.anchor and f.anchor[4] == 320 and f.anchor[5] == 560, "Versatz umgerechnet")
assert(ONE.db.skillsWindow.pos[1] == 320 and ONE.db.skillsWindow.pos[2] == 560)
S.LOOK.scale.set(1)
Methods.SetScale, Methods.GetScale = nil, nil
S:Toggle()
assert(not f.shown)

-- 10) /trip skills und Ereignisse
S:Initialize()
assert(slash.skills and slash.fertigkeiten and slash.skills.help)
slash.skills.fn()
assert(f.shown, "/trip skills oeffnet")
assert(S.events and S.events.scripts.OnEvent)
S.events.scripts.OnEvent(S.events, "PLAYER_LEVEL_UP", 31)
assert(S.levelSeen == 31 and S.Level() == 31)

-- 11) Minimap-Menue (Nutzer 09.12.2026: nur Leitfaden, Fehler melden, Optionen): Fertigkeiten nicht mehr dort,
-- aber ueber Taste und /trip erreichbar; Hoehe passt zur Zahl der Eintraege
local mm = assert(io.open(root .. "/ONE_Core/MinimapButton.lua")):read("*a")
assert(not mm:find('{T("Fertigkeiten"),function()', 1, true) and not mm:find('{T("Gilde"),function()', 1, true)
    and not mm:find('{T("Klassisch"),function()', 1, true) and not mm:find('{T("Chat"),function()', 1, true))
local n = 0
for _ in mm:gmatch('\n        {T%("[^"]+"%),function%(%)') do n = n + 1 end
assert(n == 3 and mm:find('{T("Leitfaden"),function()', 1, true), "drei Eintraege: " .. n)
local kb = assert(io.open(root .. "/ONE_Core/Keybinds.lua")):read("*a")
assert(kb:find('"GUILDTRIP_SKILLS"', 1, true) and kb:find("ONE.Skills:Toggle()", 1, true), "Taste fuer Fertigkeiten")
assert(mm:find("menu:SetHeight(24+#items*47)", 1, true), "Menue-Hoehe wird aus der Zahl der Eintraege berechnet")
-- Eintrag „Fehler melden“ (08.12.2026) oeffnet /trip bug, steht vor „Optionen“ (die bleiben zuletzt)
local fm, op = mm:find('{T("Fehler melden"),function()', 1, true), mm:find('{T("Optionen"),function()', 1, true)
assert(fm and op and fm < op and mm:find("ONE.BugReport:Open()", 1, true))
-- 9) Forever (Spieltest 06.12.2026): keine Fertigkeitenliste, nur GetProfessions/GetProfessionInfo
local keepN, keepI = GetNumSkillLines, GetSkillLineInfo
GetNumSkillLines, GetSkillLineInfo = nil, nil
local profs = {[5] = {"Bergbau", 136248, 74, 75}, [7] = {"Kräuterkunde", 136246, 30, 150}, [6] = {"Kochkunst", 133971, 120, 150}}
GetProfessions = function() return 5, 7, nil, nil, 6, nil end
GetProfessionInfo = function(i) local p = profs[i] return p[1], p[2], p[3], p[4], 0, 0, 0, 0 end
S.rows, S.last = nil, nil
assert(S:Update())
m = S:Model()
assert(#m.groups == 1 and m.groups[1].key == "prof" and #m.groups[1].tiles == 3, "nur Berufe")
local byName = {}
for _, t in ipairs(m.groups[1].tiles) do byName[t.name] = t end
assert(byName.Bergbau.state == "trainer" and byName.Bergbau.icon == "Interface\\Icons\\Trade_Mining", "bekannter Beruf: eigenes Symbol (Spiel lieferte Waffenbild)")
assert(byName["Kochkunst"].rank == 120 and m.total == 74 + 30 + 120)
ONE.Weapons.byClass.ROGUE = {"dagger"}
for _, g in ipairs(m.groups) do for _, t in ipairs(g.tiles) do assert(not t.missing, "keine grauen Waffen") end end
profs[6][3] = 121
assert(S:Update())
m = S:Model()
for _, t in ipairs(m.groups[1].tiles) do if t.name == "Kochkunst" then assert(t.flash, "Anstieg leuchtet") end end
-- 9b) Waffen aus den Chat-Meldungen (Nutzer: „im Chat wird angezeigt, dass du Streitkolben, Stäbe … levelst“)
assert(S.ParseRankUp("Eure Fertigkeit in Streitkolben hat sich auf 45 erhöht.") == "Streitkolben")
assert(select(2, S.ParseRankUp("Your skill in Staves has increased to 12.")) == 12)
assert(S.ParseRankUp("Eure Fertigkeit in Kochkunst hat sich auf 121 erhöht.") == "Kochkunst")
assert(S.ParseRankUp("Irgendwas anderes") == nil)
SKILL_RANK_UP = "Fertigkeit %1$s jetzt %2$d."
assert(S.ParseRankUp("Fertigkeit Dolche jetzt 7.") == "Dolche", "Vorlage des Spiels mit %1$s")
-- umgestellte Platzhalter (andere Sprachen): Reihenfolge der Argumente zaehlt, nicht die im Satz
SKILL_RANK_UP = "Auf %2$d gestiegen: %1$s."
local nm, rk = S.ParseRankUp("Auf 33 gestiegen: Äxte.")
assert(nm == "Äxte" and rk == 33, tostring(nm))
SKILL_RANK_UP = nil
S:OnEvent("CHAT_MSG_SKILL", "Eure Fertigkeit in Streitkolben hat sich auf 45 erhöht.")
S:OnEvent("CHAT_MSG_SKILL", "Eure Fertigkeit in Verteidigung hat sich auf 50 erhöht.")
S:OnEvent("CHAT_MSG_SKILL", "Eure Fertigkeit in Streitkolben hat sich auf 44 erhöht.") -- aelter: nicht zurueck
S:OnEvent("CHAT_MSG_SKILL", "Eure Fertigkeit in Kochkunst hat sich auf 122 erhöht.")    -- Beruf: aus GetProfessions
assert(S:Update())
m = S:Model()
local wg
for _, g in ipairs(m.groups) do if g.key == "weapon" then wg = g end end
assert(wg and #wg.tiles == 2, "Streitkolben + Verteidigung")
for _, t in ipairs(wg.tiles) do
    assert(t.fromChat and t.max == 5 * S.Level(), "Hoechstwert 5 x Stufe")
    if t.name == "Streitkolben" then assert(t.rank == 45) end
end
assert(not (ONE.db.skillsSeen and next(ONE.db.skillsSeen) and select(2, next(ONE.db.skillsSeen))["Kochkunst"]), "Berufe nicht doppelt")
-- dieselbe Waffe unter zwei Namen (Spielsprache gewechselt): nur einmal, hoechster Wert
S:Seen()["Maces"] = 50
local maces = 0
for _, r in ipairs(S:SeenRows({})) do if r.key == "mace1" then maces = maces + 1 assert(r.rank == 50) end end
assert(maces == 1, "Streitkolben/Maces nur einmal")
S:Seen()["Maces"] = nil
GetNumSkillLines, GetSkillLineInfo, GetProfessions, GetProfessionInfo = keepN, keepI, nil, nil

-- 12) Randleiste (Nutzer 06.12.2026: Symbole + Mouseover, Standard links, frei verschiebbar)
UIParent.GetWidth = function() return 1600 end
UIParent.GetHeight = function() return 900 end
attached = nil
assert(S:Mode() == "window")
slash.skills.fn("leiste")
local rail = S.rail
assert(S:Mode() == "rail" and rail and rail.shown and _G.GuildTripSkillsRail == rail, "/trip skills leiste zeigt die Leiste")
assert(not f.shown, "Fenster geht zu, wenn die Leiste kommt")
assert(attached and attached.owner == rail and attached.opts.def == S.LOOK and attached.opts.frameClick, "Zahnrad + Rechtsklick")
local rm = attached.opts.menu()
assert(#rm == 3 and rm[1].sub[2].selected(), "Menue: Anzeige, linker Rand, ausblenden")
-- Standard links oben
local pts = rail.points or {}
assert(rail.anchor and rail.anchor[1] == "TOPLEFT" and rail.anchor[3] == "TOPLEFT" and rail.anchor[4] == S.RAIL.EDGE, "Standard: linker Rand")
-- je Fertigkeit ein Symbol, Gruppen mit Abstand, senkrecht
local shownIcons = 0
for _, b in ipairs(rail.icons) do if b.shown then shownIcons = shownIcons + 1 end end
assert(shownIcons == S.railModel.count and shownIcons > 0)
assert(rail.w == S.RAIL.ICON + 2 * S.RAIL.PAD and rail.h > rail.w, "senkrecht")
local first = rail.icons[1]
assert(first.value.text == tostring(first.tile.rank), "kleiner Wert am Symbol")
assert(S.RAIL.HANDLE == 0 and S.RAIL.NUM <= 10, "kein Leerraum oben (Zahnrad in der Ecke), kleine Zahl")
assert(rail.h == 2 * S.RAIL.PAD + S.RAIL.CELL + (shownIcons - 1) * S.RAIL.STEP_V + (#S.railModel.groups - 1) * S.RAIL.GROUP, "oben und unten gleicher Rand")
-- Tooltip beim Drueberfahren
local tipLines = {}
GameTooltip = {SetOwner = function(_, _, a) tipLines.anchor = a end, AddLine = function(_, t) tipLines[#tipLines + 1] = t end, Show = function() end, Hide = function() end}
first.scripts.OnEnter(first)
assert(tipLines[1] == first.tile.name and #tipLines >= 3 and tipLines.anchor == "ANCHOR_RIGHT", "Tooltip mit Name und Hinweisen")
-- gold/gruen umrandet: Lehrer bzw. voll
for _, b in ipairs(rail.icons) do
    if b.shown and b.tile and (b.tile.state == "trainer" or b.tile.state == "max") then assert(b.ring.shown) end
    if b.shown and b.tile and b.tile.state == "normal" then assert(not b.ring.shown) end
end
-- Einrasten: oben -> waagerecht, an der oberen Ecke verankert
local pt, horiz = S.RailSnap(700, 860, 36, 200, 1600, 900, false)
assert(horiz == true and pt[1] == "TOPLEFT" and pt[4] == -S.RAIL.EDGE, "oben einrasten = waagerecht")
pt, horiz = S.RailSnap(1570, 300, 36, 200, 1600, 900, true)
assert(horiz == false and pt[1] == "BOTTOMRIGHT" and pt[3] == -S.RAIL.EDGE, "rechter Rand = senkrecht")
pt, horiz = S.RailSnap(10, 10, 300, 41, 1600, 900, true)
assert(horiz == true and pt[1] == "BOTTOMLEFT", "Ecke: bleibt waagerecht")
pt, horiz = S.RailSnap(700, 400, 36, 200, 1600, 900, false)
assert(horiz == false and pt[3] == 700 and pt[1] == "TOPLEFT", "frei: bleibt, wo sie ist")
-- ziehen speichert
Methods.GetLeft = function() return 700 end
Methods.GetBottom = function() return 860 end
Methods.GetWidth = function(s2) return s2.w or 36 end
Methods.GetHeight = function(s2) return s2.h or 200 end
rail.scripts.OnDragStop(rail)
assert(ONE.db.skillsWindow.railHoriz == true and ONE.db.skillsWindow.railPoint[1] == "TOPLEFT")
assert(rail.h == S.RAIL.CELL + 2 * S.RAIL.PAD and rail.w > rail.h, "jetzt waagerecht")
-- ausblenden / zurueckholen / Rand
S:Toggle()
assert(not rail.shown and ONE.db.skillsWindow.railHidden)
S.events.scripts.OnEvent(S.events, "PLAYER_ENTERING_WORLD")
assert(not rail.shown, "ausgeblendet bleibt nach Reload aus")
slash.skills.fn("")
assert(rail.shown and not ONE.db.skillsWindow.railHidden, "/trip skills holt sie zurueck")
slash.skills.fn("zeigen") slash.skills.fn("zeigen")
assert(rail.shown and not ONE.db.skillsWindow.railHidden, "„zeigen“ klappt nie zu (Leitfaden)")
slash.skills.fn("rand")
assert(ONE.db.skillsWindow.railPoint == nil and not ONE.db.skillsWindow.railHoriz and rail.anchor[1] == "TOPLEFT")
-- nach Reload: Leiste kommt von selbst
rail:Hide()
S.events.scripts.OnEvent(S.events, "PLAYER_ENTERING_WORLD")
assert(rail.shown, "Leiste nach dem Einloggen wieder da")
-- leer: ein Fragezeichen mit Hinweis statt nichts
local keepRows = S.rows
S.rows = {}
assert(S:RenderRail() == 1 and rail.icons[1].tile.empty)
S.rows = keepRows
-- abgerundete Ecken wie die Chat-Leiste (Glas-Neunteiler), ohne Glas eckig
assert(S.RoundedBg(Obj("Frame"), 10) == nil, "ohne ONE.Glass: kein Fehler, eckig")
local placed, colored = {}, {}
ONE.Glass = {tex = {round = "R", roundRing = "RR"}, Nine = function(_, _, tex)
    local n = {tex = tex}
    function n:Place(r) placed[#placed + 1] = {tex, r} return self end
    function n:SetColor(r, g, b, a) colored[tex] = a end
    function n:SetShown(on) n.on = on end
    return n
end}
local bg, edges = S.RoundedBg(Obj("Frame"), S.RAIL.RADIUS)
assert(bg and #edges == 1 and #placed == 2 and placed[1][2] == S.RAIL.RADIUS and placed[2][1] == "RR")
bg:SetColorTexture(0, 0, 0, .5) edges[1]:Hide()
assert(colored.R == .5 and edges[1].nine.on == false, "Aussehen faerbt die runde Flaeche")
ONE.Glass = nil
-- zurueck zum Fenster
slash.skills.fn("fenster")
assert(S:Mode() == "window" and not rail.shown and f.shown)

local toc = assert(io.open(root .. "/ONE_Core/ONE_Core.toc")):read("*a")
assert(toc:find("\nSkills.lua", 1, true))
local core = assert(io.open(root .. "/ONE_Core/Core.lua")):read("*a")
assert(core:find("self.Skills:Initialize()", 1, true))
print("OK test_fertigkeiten_205")
