-- Offline-Test: Quest-Fuehrung im Spiel (Guide, Ansicht, Kasten) mit nachgebauten Fenstern und echten Daten.
local root = arg[1] or "src"
GetLocale = function() return "deDE" end
-- Allzweck-Fenster: jede Methode geht, Texte werden gemerkt
local function Stub()
    local o = {texts = {}, shown = true}
    return setmetatable(o, {__index = function(t, k)
        if k == "SetText" then return function(self, v) self.text = v end end
        if k == "GetText" then return function(self) return self.text end end
        if k == "Show" then return function(self) self.shown = true end end
        if k == "Hide" then return function(self) self.shown = false end end
        if k == "SetShown" then return function(self, v) self.shown = v and true or false end end
        if k == "IsShown" then return function(self) return self.shown end end
        if k == "CreateFontString" or k == "CreateTexture" then return function() return Stub() end end
        if k == "GetPoint" then return function() return "TOPRIGHT", nil, "TOPRIGHT", -5, -5 end end
        return function() end
    end})
end
CreateFrame = function() return Stub() end
UIParent = Stub()
C_Timer = {After = function(_, fn) fn() end}
local done, log = {}, {}
for id, e in pairs((function() assert(loadfile(root .. "/ONE_QuestDB/Data.lua"))() return GuildTripQuestDB.q end)()) do
    if e[1] > 0 and e[1] < 10 then done[id] = true end
end
assert(loadfile(root .. "/ONE_QuestDB/Names_deDE.lua"))()
C_QuestLog = {IsQuestFlaggedCompleted = function(id) return done[id] end,
    GetLogIndexForQuestID = function(id) return log[id] end, IsComplete = function() return false end}
UnitLevel = function() return 15 end
UnitClass = function() return "Schurke", "ROGUE" end
UnitRace = function() return "Mensch", "Human" end
UnitFactionGroup = function() return "Alliance" end
UnitXP = function() return 0 end
UnitXPMax = function() return 8000 end
IsInGroup = function() return false end
local ONE = {db = {}, modules = {}, ns = {}, features = {}}
_G.ProjectONE = ONE
function ONE:Print() end
function ONE:IsEnabled() return true end
function ONE:RegisterFeature(id, def) self.features[id] = def return true end
function ONE:RegisterModule(id, def) self.modules[id] = def return true end
-- Navi: Fake-Welt wie im Planer-Test
local pointed
ONE.ns.nav = {Travel = {PlayerMapPosition = function() return 1436, .56, .47 end,
    World = function(m, x, y) return 0, (m % 50) * 3000 + x * 3000, y * 3000 end}}
ONE.modules.nav = {PointTo = function(_, label, m, x, y) pointed = {label, m, x, y} return true end,
    DistanceTo = function() return 140 end}
ONE.ns.dungeons = {Catalog = {{key = "dm", name = "Todesminen", min = 17}}, Entrances = {Get = function() return {mapID = 1436, x = .425, y = .717} end}}
-- Bausteine der Oberflaeche
local lists = {}
ONE.Widgets = {Button = function() return Stub() end, NaviArrow = function() return Stub() end}
assert(loadfile(root .. "/ONE_Core/Widgets.lua")) -- Baustein ResizeHandles (echte Fassung unten geprueft)
local resizeOpts
ONE.Widgets.ResizeHandles = function(_, frame, opts) resizeOpts = opts local out = {} for i = 1, 8 do out[i] = Stub() end return out end
ONE.Kit = {List = function(_, _, opts) local l = {box = Stub(), opts = opts} function l:SetItems(items) self.items = items end lists[#lists + 1] = l return l end,
    page = {width = 726, height = 437, gap = 12, toolbarH = 26}, card = {pad = 16, bottom = 12},
    Card = function(_, ...) local c = Stub() c.inner = {width = 282} return c end,
    Text = function(_, _, text) local t = Stub() t.text = text return t end,
    Selection = function() return {Set = function() end} end}
ONE.Geometry = {tokens = {contentHeight = 437, actionHeights = {compact = 26}}}
ONE.UI = {Refresh = function() end}
local lev = {}
for _, f in ipairs({"Rewards", "Planner", "Guide", "Journal", "Page", "Tracker", "Settings", "AutoQuest", "Init"}) do assert(loadfile(root .. "/ONE_Leveling/" .. f .. ".lua"))("ONE_Leveling", lev) end
assert(ONE.modules.leveling and ONE.modules.leveling:OwnsQuestTab())
ONE.modules.leveling.Initialize()
local G, Tr = lev.Guide, lev.Tracker
local plan = assert(G.plan, "beim Start geplant")
-- Navi folgt der Fuehrung von selbst (Kasten an), aber nicht, wenn abgeschaltet oder Kasten aus
assert(pointed and pointed[2] == plan.steps[1].mapID, "Pfeil zeigt von selbst zum ersten Schritt")
pointed, G.autoKey = nil, nil
G:DB().autoNavi = false G:Replan()
assert(not pointed, "abgeschaltet")
G:DB().autoNavi = nil G:DB().tracker = false G.autoKey = nil G:Replan()
assert(not pointed, "nur wenn die Fuehrung benutzt wird")
G:DB().tracker = true G:Replan()
assert(pointed, "wieder an")
-- Schritte nennen den Questgeber
local named = false
for _, st in ipairs(G.plan.steps) do
    if st.kind == "accept" and G.NodeName(st.nr) and G:StepText(st):find(G.NodeName(st.nr), 1, true) then named = true break end
end
assert(named, "Questgeber im Schritt")
assert(#plan.steps > 5 and plan.chosen[166] == "dungeon")
-- Kasten: an allen Kanten/Ecken ziehbar
local f = Tr.frame
assert(f and #f.resize == 8 and resizeOpts.onStop, "8 Griffe (4 Kanten, 4 Ecken)")
resizeOpts.onStart() assert(Tr.sizing) resizeOpts.onStop() assert(not Tr.sizing)
local function Shown()
    local out = {}
    for _, fs in ipairs(Tr.lines) do if fs.shown then out[#out + 1] = fs.text end end
    return out
end
-- Frage zur Schlafsack-Reihe (Nutzer 19.11.2026: "einfach fragen, ob er weiter speed-leveln oder die Reihe jetzt erledigen mag")
do
    local all = table.concat(Shown(), "\n")
    assert(all:find("Sehr empfohlen: Schlafsack", 1, true) and all:find("Jetzt erledigen", 1, true) and all:find("Später", 1, true), "Frage im Kasten: " .. all)
    local later
    for _, b in pairs(Tr.hits or {}) do if type(b.tip) == "string" and b.tip:find("ohne Vorrang") then later = b end end
    assert(later, "Knopf Später")
    later.click()
    assert(G:RecChoice("sleepingbag") == "later")
    Tr:Update(G.plan)
    assert(not table.concat(Shown(), "\n"):find("Jetzt erledigen", 1, true), "Frage beantwortet: weg")
end
local rows = Shown()
-- ueber allem: Gebiet · Quests · Zeit (Nutzer 18.11.2026)
assert(rows[1]:find("^%d+ Quests") and rows[2]:find("nächste Stufe") and rows[1]:find("min") and rows[1]:find("·"), "Gebietszeile oben: " .. tostring(rows[1]))
while rows[1] ~= "JETZT" do table.remove(rows, 1) end
-- JETZT gross: Name, dann "annehmen bei …", Gebiet/Ort, Entfernung + Zeit (Nutzer 18.11.2026)
-- (mehrere Quests beim selben NPC: "Annehmen bei X" gross, darunter die Questnamen – Kasten-Umbau 21.11.2026)
local multiNow = rows[2]:find(": annehmen", 1, true) ~= nil  -- NPC zuerst (22.11.2026)
assert(f.shown and rows[1] == "JETZT" and (multiNow or (not rows[2]:find("annehmen") and rows[3]:find("annehmen bei ", 1, true))),
    "jetzt: Name gross, darunter was/bei wem")
assert(rows[4]:find("%(%d+, %d+%)") and rows[5]:find("140 m") and rows[5]:find("min"), "Ort + Entfernung/Zeit: " .. tostring(rows[4]) .. " / " .. tostring(rows[5]))
assert(f.dist.text == "", "Entfernung nicht mehr im Kopf")
assert(Tr.blockTex and Tr.blockTex[1].bg.shown and Tr.blockTex[2] and Tr.blockTex[2].bg.shown, "JETZT und naechste Schritte hinterlegt")
local label
for i, t in ipairs(rows) do if t == "ALS NÄCHSTES" then label = i end end
assert(label, "Abschnitt Als naechstes")
for i = label + 1, #rows do assert(not (rows[i] or ""):find(" min") and not (rows[i] or ""):find("%(%d+, %d+%)") or (rows[i] or ""):find("Stufe"), "Als naechstes ohne Zeit/Weg: " .. rows[i]) end
local function Steps() local n = 0 for _, t in ipairs(Tr.blockTex) do if t.bg.shown then n = n + 1 end end return n - 1 end
local n0 = Steps()
assert(n0 >= 1 and n0 <= Tr.MAX_NEXT, "hoechstens 3 naechste Schritte: " .. n0)
f.SetHeight = function(self, h) self.h = h end
G:DB().trackerHeight = 500 Tr:Update(G.plan)
assert(Steps() <= Tr.MAX_NEXT, "auch gross gezogen hoechstens 3")
-- Kasten so hoch wie sein Inhalt, kein leeres Stueck unten (Spieltest 08.12.2026)
assert(f.h and f.h < 500 and f.h >= Tr.MIN_H, "Hoehe folgt dem Inhalt: " .. tostring(f.h))
local fullH = f.h
G:DB().trackerHeight = 60 Tr:Update(G.plan)
assert(Steps() >= 1, "mindestens einer")
assert(f.h <= fullH, "klein gezogen: weniger Schritte, niedriger")
G:DB().trackerHeight = nil Tr:Update(G.plan)
-- Schriftgroesse in Grenzen
assert(Tr:SetScale(5) == Tr.MAX_SCALE and Tr:SetScale(.1) == Tr.MIN_SCALE and Tr:SetScale(1.23) == 1.25)
lev.Settings:Set("trackerScale", 1.3) assert(G:DB().trackerScale == 1.3)
-- 0.6.9: Einstellungen in Optionen › Leveln (keine Ansicht im Reiter mehr); Zahnrad springt dorthin
local registered, openedCat = {}, nil
ONE.UI.AddSetting = function(_, o) registered[o.id] = o return true end
ONE.UI.OpenOptions = function(_, cat) openedCat = cat return true end
assert(lev.Settings:Register())
for _, id in ipairs({"lev.tracker", "lev.trackerBare", "lev.replaceBlizzard", "lev.autoNavi",
    "lev.autoQuest", "lev.autoQuestAll", "levScale", "levSizeHint", "levReset"}) do
    assert(registered[id] and registered[id].category == "leveling" and registered[id].module == "leveling", id)
end
assert(registered["lev.autoQuestAll"].indent == 1, "Unterpunkt eingerueckt")
-- keine Tempo-Wahl mehr (Nutzer 22.11.2026: eine Route, die schnellste)
assert(not registered.levTempo and not registered.levTempoHint, "keine Tempo-Wahl mehr")
registered["lev.autoQuest"].set(true) assert(G:DB().autoQuest == true and registered["lev.autoQuest"].get())
registered["lev.autoQuest"].set(false)
-- Schrift A−/A+ und Zuruecksetzen
local row = Stub()
local refreshScale, h = registered.levScale.build(row, 500)
assert(h and h > 0) refreshScale()
G:DB().trackerScale = 1.4 registered.levReset.onClick()
assert(G:DB().trackerScale == nil, "Kasten zurueckgesetzt")
lev.Settings:Open()
assert(openedCat == "leveling", "Zahnrad: Optionen › Leveln")
-- WoW-Questliste ersetzen: umhaengen, Log-Quests im Kasten, zuruecksetzen
local parent = {}
ObjectiveTrackerFrame = {p = parent, SetParent = function(self, p) self.p = p end, GetParent = function(self) return self.p end}
log[99001] = 1
C_QuestLog.GetNumQuestLogEntries = function() return 1 end
C_QuestLog.GetInfo = function() return {questID = 99001, title = "Testquest"} end
C_QuestLog.GetQuestObjectives = function() return {{text = "Eber: 2/5", numFulfilled = 2, numRequired = 5}} end
lev.Settings:Set("replaceBlizzard", true)
assert(ObjectiveTrackerFrame.p ~= parent, "WoW-Liste ausgeblendet")
ObjectiveTrackerFrame.p = parent   -- WoW haengt sie wieder ein (z. B. nach /reload)
Tr:Update(G.plan)
assert(ObjectiveTrackerFrame.p ~= parent, "wieder ausgeblendet")
local all = table.concat(Shown(), "\n")
assert(not all:find("DEINE QUESTS") and not all:find("Testquest"), "keine Questliste im Kasten (alle Quests mit L)")
lev.Settings:Set("replaceBlizzard", false)
assert(ObjectiveTrackerFrame.p == parent, "WoW-Liste zurück")
log[99001] = nil
-- nur Text: Rahmen weg, beim Drueberfahren da
lev.Settings:Set("trackerBare", true)
assert(not f.bg.shown)
Tr:Frame(true) assert(f.bg.shown)
Tr:Frame(false) assert(not f.bg.shown)
-- ohne Rahmen: scharfer schwarzer Rand aus 8 Kopien je Zeile (Nutzer 19.11.2026), mit Rahmen keiner
Tr:Update(G.plan)
local line1 = Tr.lines[1]
assert(Tr.strokes[line1] and #Tr.strokes[line1] == 8, "8 Randkopien")
for _, c in ipairs(Tr.strokes[line1]) do assert(c.shown and c.text == Tr.StrokeText(line1.text), "Kopie zeigt gleichen Text") end
assert(Tr.strokes[f.head] and Tr.strokes[f.head][1].shown, "Kopf mit Rand")
lev.Settings:Set("trackerBare", false)
Tr:Update(G.plan)
for _, c in ipairs(Tr.strokes[line1]) do assert(not c.shown, "mit Rahmen kein Rand") end
lev.Settings:Set("trackerBare", true)
Tr:Update(G.plan)
assert(Tr.StrokeText("|cffffd100Gold|r Text") == "Gold Text", "Farbcodes raus")
assert(Tr.StrokeText("|TInterface\\GossipFrame\\ActiveQuestIcon:14:14|t Quest") ==
    "|TInterface\\GossipFrame\\ActiveQuestIcon:14:14:0:0:64:64:0:64:0:64:0:0:0|t Quest", "Symbol als schwarze Silhouette")
assert(Tr.StrokeText("|TInterface\\GossipFrame\\ActiveQuestIcon:14:14:0:-1|t Quest") ==
    "|TInterface\\GossipFrame\\ActiveQuestIcon:14:14:0:-1:64:64:0:64:0:64:0:0:0|t Quest", "Silhouette mit gleichem Versatz")
lev.Settings:Set("tracker", false)
assert(not f.shown, "Kasten abschaltbar")
lev.Settings:Set("tracker", true)
assert(f.shown)
-- Navi zum Schritt
G:Navi(plan.steps[1])
assert(pointed and pointed[2] == 1436)
-- Ansicht Fuehrung
local mode = "guide"
local refresh = lev.Page:Build(Stub(), 726, 437, function() return mode end)
refresh()
local items = lists[#lists - 2].items -- Plan, Such-Liste (Ausgelassen/Abgebrochen), Tagebuch
assert(items[1].header and items[2].step and items[2].current, "Gebiet als Kopf, dann aktueller Schritt")
-- nur EINE Liste sichtbar (Spieltest 19.11.2026: Plan und Tagebuch lagen uebereinander)
local planList, searchList, journalList = lists[#lists - 2], lists[#lists - 1], lists[#lists]
assert(planList.box.shown and not journalList.box.shown, "Plan: Tagebuch-Liste versteckt")
mode = "journal" refresh()
assert(not planList.box.shown and journalList.box.shown, "Tagebuch: Plan-Liste versteckt")
mode = "guide" refresh()
-- Warum? fuer die Todesminen-Quest
local rows, verdict = G:Why(166)
assert(#rows >= 2 and verdict:find("Todesminen"), verdict)
-- Ausgelassen-Ansicht hat Gruende
mode = "skipped"
refresh()
items = searchList.items
assert(#items > 0 and items[1].text:find("|cff9d9d9d"))
assert(searchList.box.shown and not planList.box.shown, "Ausgelassen: Liste mit Suchfeld")
-- Abgebrochen: gemerkte Quest mit Ort, Suche filtert
G.AbandonStore()[166] = {t = 100}
mode = "abandoned" refresh()
items = searchList.items
assert(#items == 1 and items[1].qid == 166 and items[1].abandoned, "abgebrochene Quest in der Liste")
G.OnQuestAccepted(166)
refresh()
assert(#searchList.items == 0, "wieder angenommen: weg")
mode = "guide" refresh()
-- Abwaehlen / Tempo
local xpQuest
for id, why in pairs(G.plan.chosen) do if why == "xp" then xpQuest = id break end end
assert(xpQuest)
-- Neuplanung nach dem Klick laeuft in Haeppchen (Ruckler-Messer 07.12.2026): Bilder durchlaufen lassen
local sliceStep
CreateFrame = function()
    local f = Stub()
    f.SetScript = function(_, k, fn) if k == "OnUpdate" then sliceStep = fn end end
    return f
end
G.sliceFrame = nil
local function Settle() for _ = 1, 100000 do if not G.co then return end sliceStep() end error("Neuplanung endet nicht") end
G:SetOverride(xpQuest, "no")
Settle()
assert(not G.plan.chosen[xpQuest])
G:SetOverride(xpQuest, nil)
Settle()
-- Reiter "Leveln": drei Ansichten (Plan | Ausgelassen | Questlog), Questlog eingebettet (ONE_Nav)
ONE.UI.Layout = {width = 726}
ONE.Geometry = {tokens = {contentHeight = 437, actionHeights = {compact = 26}}}
ONE.Widgets.PageHeader = function() return Stub(), Stub() end
local logBuilt, logRefreshed, ctx = nil, 0, nil
ONE.ns.nav.Quests = {Build = function(_, panel, embedded) logBuilt = embedded return function() logRefreshed = logRefreshed + 1 end end}
ONE.UI.SetContext = function(_, id, text) ctx = {id, text} end
local tab = lev.Page:BuildTab(Stub())
assert(logBuilt == true, "Questlog ohne eigene Kopfzeile eingebettet")
assert(#lev.Page.VIEWS == 7 and lev.Page.VIEWS[2][1] == "zones" and lev.Page.VIEWS[4][1] == "abandoned" and lev.Page.VIEWS[5][1] == "gear" and lev.Page.VIEWS[6][1] == "journal", "Plan | Gebiete | Ausgelassen | Abgebrochen | Ausrüstung | Tagebuch | Questlog")
for _, v in ipairs({"guide", "zones", "skipped", "abandoned", "gear", "journal", "log"}) do
    G:DB().view = v
    tab()
    assert(ctx[1] == "leveling", v)
end
assert(logRefreshed == 1 and ctx[2]:find("^Questlog"), ctx[2])
G:DB().view = "settings" tab() assert(ctx[2]:find("^Plan  ·  Stufe"), "alte Ansicht Einstellungen -> Plan; Ziel in der Kopfzeile: " .. ctx[2])
G:DB().view = "unsinn" tab() assert(ctx[2]:find("^Plan"), "unbekannte Ansicht -> Plan")
-- ab Stufe 60 heisst die Ausruestung "Raid-Vorbereitung"
do
    local oldLevel = UnitLevel
    UnitLevel = function() return 60 end
    G:DB().view = "gear" tab()
    assert(ctx[2]:find("^Raid%-Vorbereitung"), ctx[2])
    UnitLevel = oldLevel
    G:DB().view = "guide" tab()
end
-- Reise-Schritt: Text, "bei wem", Navi ueber Weltkoordinaten (Flugmeister)
local startedWorld
ONE.ns.nav.Arrow = {StartWorld = function(_, label, c, x, y, opts) startedWorld = {label, c, x, y, opts} return true end, target = "Späherkuppe"}
local tstep = {kind = "travel", actions = {}, stopKey = "t:x", world = {0, 10, 20},
    via = {kind = "flight", from = {0, 10, 20, name = "Späherkuppe, Westfall"}, to = {0, 900, 20, name = "Sturmwind, Elwynn"}}}
assert(G:StepText(tstep):find("Fliegen: Späherkuppe, Westfall › Sturmwind, Elwynn", 1, true), G:StepText(tstep))
assert(G:StepWho(tstep):find("Flugmeister"))
assert(G:Navi(tstep, true) and startedWorld[2] == 0 and startedWorld[3] == 10 and startedWorld[5].quiet, "Navi zum Flugmeister, leise")
-- Neuplanen nur bei echten Aenderungen; im Kampf aufgeschoben
do
    local entries = {{questID = 1}, {questID = 2}}
    C_QuestLog.GetNumQuestLogEntries = function() return #entries end
    C_QuestLog.GetInfo = function(i) return entries[i] end
    local complete = {}
    C_QuestLog.IsComplete = function(id) return complete[id] == true end
    G.logSig = nil
    assert(G:Wants("QUEST_LOG_UPDATE") == true, "erstes Mal")
    assert(G:Wants("QUEST_LOG_UPDATE") == false, "nur Fortschritt: nicht neu planen")
    complete[2] = true
    assert(G:Wants("QUEST_LOG_UPDATE") == true, "Quest fertig: neu planen")
    assert(G:Wants("GET_ITEM_INFO_RECEIVED", 999999999) == false and G:Wants("GET_ITEM_INFO_RECEIVED", 2074) == true)
    local replans = 0
    local orig = G.Replan
    G.Replan = function() replans = replans + 1 end
    InCombatLockdown = function() return true end
    G.pending = false G:Later(1)
    assert(replans == 0 and G.deferred, "im Kampf aufgeschoben")
    InCombatLockdown = function() return false end
    assert(G:Wants("PLAYER_REGEN_ENABLED") == true and not G.deferred, "nach dem Kampf nachholen")
    assert(G:Wants("PLAYER_REGEN_ENABLED") == false, "ohne Aufschub nichts")
    G.Replan = orig
    C_QuestLog.IsComplete = function() return false end
end
-- Tagebuch: Kontinent ist kein Gebiet (Spieltest 18.11.2026 "Neues Gebiet: Kalimdor")
do
    local oldMap = rawget(_G, "C_Map")
    _G.C_Map = {GetMapInfo = function(id) return {mapType = id == 1414 and 2 or 3} end}
    assert(not lev.Journal.IsArea(1414) and lev.Journal.IsArea(1413), "Kalimdor raus, Brachland bleibt")
    _G.C_Map = oldMap
end
-- Farben wie in WoW: gold oder weiss/grau, kein Blau/Orange (Nutzer 19.11.2026)
for k, st in pairs(Tr.STYLE) do
    local gold = st[2] == 1 and st[3] == .82 and st[4] == 0
    local grey = st[2] == st[3] and st[3] == st[4]
    assert(gold or grey, "nur Gold oder Grau in Stil " .. k)
end
-- Rahmen: oben so viel Luft wie unten (Spieltest 08.12.2026), einzeilige Rahmen nur leicht
do
    local pts = {}
    local function Tex()
        local t = {}
        for _, m in ipairs({"SetWidth", "SetColorTexture", "ClearAllPoints", "Show", "Hide"}) do t[m] = function() end end
        t.SetPoint = function(self, a, _, _, _, y) if self.isBg then pts[#pts + 1] = {a, y} end end
        return t
    end
    local real, realTex = Tr.frame, Tr.blockTex
    Tr.frame, Tr.blockTex = {CreateTexture = function() return Tex() end}, nil
    local savedLook = G:DB().trackerLook
    G:DB().trackerLook = nil
    local oldCreate = Tr.frame.CreateTexture
    local n = 0
    Tr.frame.CreateTexture = function() n = n + 1 local t = Tex() t.isBg = n % 2 == 1 return t end
    Tr:Blocks({{top = -50, bottom = -100, color = "now", rows = 4}, {top = -110, bottom = -125, color = "next", rows = 1}})
    assert(pts[1][1] == "TOPLEFT" and pts[1][2] == -50 + 2 + Tr.BLOCK_LIFT, "mehrzeilig: Rahmen hoeher " .. tostring(pts[1][2]))
    assert(pts[2][1] == "BOTTOMRIGHT" and pts[2][2] == -100 - 1 + Tr.BLOCK_LIFT, "unten gleich weit mit")
    assert(pts[3][2] == -110 + 2 + 1, "einzeilig nur 1")
    Tr.frame, Tr.blockTex, G:DB().trackerLook = real, realTex, savedLook
    local _ = oldCreate
end
print("OK: Quest-Fuehrung im Spiel")
