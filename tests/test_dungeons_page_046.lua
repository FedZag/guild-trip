-- Offline-Test: ONE Dungeons, Datenmodell und Seite (0.4.6b). Echte Optik nur im Spiel.
local root = arg[1] or "src"
local printed = {}
local made = {}
local function Region(kind, parent)
    local r = {kind = kind, parent = parent, shown = true, scripts = {}, scroll = 0}
    made[#made + 1] = r
    setmetatable(r, {__index = function(_, k)
        if type(k) == "string" and k:match("^%u") and not k:match("^Get") and not k:match("^Is") then
            return function() end
        end
    end})
    function r:SetSize(w, h) self.w, self.h = w, h end
    function r:SetPoint(...) self.point = {...} end
    function r:SetText(t) self.text = t end
    function r:GetText() return self.text or "" end
    function r:SetTextColor(...) self.color = {...} end
    function r:SetScript(e, fn) self.scripts[e] = fn end
    function r:HookScript(e, fn) self.scripts["hook:" .. e] = fn end
    function r:RegisterEvent(e) self.events = self.events or {} self.events[e] = true end
    function r:Show() self.shown = true end
    function r:Hide() self.shown = false end
    function r:IsShown() return self.shown end
    function r:SetVerticalScroll(v) self.scroll = v end
    function r:GetVerticalScroll() return self.scroll end
    function r:GetChecked() return self.checked end
    function r:SetChecked(v) self.checked = v end
    function r:GetStringHeight() return 40 end
    function r:SetTexture(t) self.texture = t end
    function r:CreateTexture() return Region("Texture", self) end
    function r:CreateFontString() return Region("FontString", self) end
    return r
end
CreateFrame = function(kind, _, parent) return Region(kind, parent) end
UIParent = Region("Frame")
GetServerTime = function() return 1 end

UnitLevel = function() return 16 end
UnitFactionGroup = function() return "Horde" end
UnitClass = function() return "Priester", "PRIEST" end
local requested = {}
local titles = {[5761] = "Erlegt das Untier"}
C_QuestLog = {
    IsQuestFlaggedCompleted = function(id) return id == 5761 or id == 5726 end,
    GetLogIndexForQuestID = function(id) if id == 5725 then return 3 end end,
    GetTitleForQuestID = function(id) return titles[id] end,
    RequestLoadQuestByID = function(id) requested[#requested + 1] = id end,
}
C_LFGList = {GetActivityInfoTable = function(id)
    if id == 798 then return {fullName = "Ragefireabgrund", minLevelSuggestion = 13, maxLevelSuggestion = 18} end
    if id == 805 then return {fullName = "SM Friedhof", minLevelSuggestion = 30, maxLevelSuggestion = 38} end
    if id == 828 then return {fullName = "SM Kathedrale", minLevelSuggestion = 38, maxLevelSuggestion = 46} end
end}
local pointed
local ONE = {db = {}, modules = {}, slash = {}}
function ONE:Print() end
function ONE:IsEnabled() return true end
function ONE:RegisterSlash(n, fn) self.slash[n] = fn end
function ONE:RegisterModule(id, def) self.modules[id] = def def.Initialize(def) end
ONE.modules.nav = {PointTo = function(_, label, map, x, y) pointed = {label, map, x, y} return true end}
local tabs = {}
local backHandlers, backUpdates = {}, 0
ONE.UI = {Layout = {width = 726}, activeTab = "dungeons", frame = UIParent,
    RegisterBackHandler = function(_, id, can, go) backHandlers[id] = {can = can, go = go} return true end,
    UpdateBackButton = function() backUpdates = backUpdates + 1 end,
    AddTab = function(_, id, _, builder) tabs[id] = builder(Region("Frame")) return true end,
    OpenLink = function(_, id) ONE.opened = id end}
_G.ProjectONE = ONE
for _, f in ipairs({"Themes.lua", "Kit.lua", "Geometry.lua", "Widgets.lua"}) do
    assert(loadfile(root .. "/ONE_Core/" .. f))("ONE_Core", ONE)
end
ONE.Themes:Initialize()
local d = {}
local toc = assert(io.open(root .. "/ONE_Dungeons/ONE_Dungeons.toc")):read("*a")
assert(toc:find("## OptionalDeps: ONE_Nav", 1, true))
for name in toc:gmatch("\n([%w_]+%.lua)") do assert(loadfile(root .. "/ONE_Dungeons/" .. name))("ONE_Dungeons", d) end
local M = d.Model
assert(#d.QuestData.dungeons == 25 and d.QuestData.source.license == "MIT")
local lic = io.open(root .. "/ONE_Dungeons/LICENSE_ForeverDungeonQuests.txt")
assert(lic and lic:read("*a"):find("Copyright (c) 2026 Sundee", 1, true), "Lizenztext muss beiliegen") lic:close()
-- Jeder Katalogeintrag mit Questdaten findet seine Daten
for _, entry in ipairs(d.Catalog) do
    if entry.quests then assert(M:QuestTable(entry.quests), "Questdaten fehlen fuer " .. entry.quests) end
end

-- 1) Liste fuer Horde-Priester Stufe 16
local list = M:Dungeons()
local byKey = {}
for _, x in ipairs(list) do byKey[x.key] = x end
assert(not byKey.stocks, "Allianz-Dungeon fuer Horde ausgeblendet")
assert(byKey.rfc.name == "Ragefireabgrund" and byKey.rfc.suitable and byKey.rfc.kind == "fit")
assert(byKey.sm.min == 30 and byKey.sm.max == 46 and byKey.sm.name == "Scharlachrotes Kloster", "Fluegel zusammengefasst")
assert(not byKey.scholo.suitable and byKey.scholo.kind == "hard")
assert(byKey.dalaran and not byKey.dalaran.hasData, "neuer Dungeon ohne Questdaten bleibt sichtbar")
for _, q in ipairs(byKey.dm.quests) do assert(q.classOnly ~= "PALADIN", "fremde Klassenquest ausgeblendet") end
for _, q in ipairs(byKey.rfc.quests) do assert(q.faction ~= "Alliance") end

assert(byKey.rfc.en == "Ragefire Chasm" and byKey.dalaran.en == "Dalaran")
for _, x in ipairs(list) do assert(type(x.en) == "string" and x.en ~= "", "englischer Name fehlt: " .. x.key) end
-- 2) Status und Titel
local function Find(dg, id) for _, q in ipairs(dg.quests) do for _, i in ipairs(q.ids or {}) do if i == id then return q end end end end
assert(M:Status(Find(byKey.rfc, 5761)) == "done")
assert(M:Status(Find(byKey.rfc, 5725)) == "log")
assert(M:Status(Find(byKey.rfc, 5728)) == "locked", "Vorquests fehlen")
assert(M:Status(Find(byKey.rfc, 5723)) == "open")
assert(M:Title(Find(byKey.rfc, 5761)) == "Erlegt das Untier" and M:Title(Find(byKey.rfc, 5723)) == "Testing an Enemy's Strength")
assert(byKey.rfc.done == 1)
assert(M:RequestTitles(byKey.rfc.quests) >= 3 and #requested >= 3)
titles[5723] = "Die Stärke des Feindes"
assert(M:OnQuestData(5723, true) and ONE.db.dungeons.titles[5723] == "Die Stärke des Feindes")

-- 3) Seite (06.12.2026): Uebersicht als Kacheln mit Bild, Klick oeffnet die Detailseite
assert(tabs.dungeons, "Seite Dungeons fehlt")
assert(d.Page and ONE.Kit.tiles.dungeons, "Kachel fehlt")
tabs.dungeons()
local P = d.Page
local tiles = {}
for _, r in ipairs(made) do if r.kind == "Button" and r.badgeBg then tiles[#tiles + 1] = r end end
assert(#tiles > 0 and tiles[1].shown and tiles[1].item.key == "rfc", "erste Kachel ist Ragefireabgrund")
for _, t in ipairs(tiles) do if t.shown and t.item then assert(t.item.suitable, "nur passende Dungeons") end end
assert(tiles[1].name.text == "Ragefireabgrund" and tiles[1].level.text:find("13", 1, true), "Name und Stufe auf der Kachel")
assert(tiles[1].img.texture == d.Art.data.rfc[1], "Kachel zeigt den Ladebildschirm")
assert(tiles[1].badge.text == tostring(byKey.rfc.open), "offene Quests als Zahl")
assert(P.count.text and P.count.text:find("Dungeon", 1, true), "Anzahl oben rechts")
-- 4 nebeneinander, dann die naechste Reihe
local function Pos(t) return t.point[4], t.point[5] end
if #tiles >= 5 and tiles[5].shown then
    local x1, y1 = Pos(tiles[1]) local x4, y4 = Pos(tiles[4]) local x5, y5 = Pos(tiles[5])
    assert(y1 == y4 and x4 > x1 and x5 == x1 and y5 < y1, "Raster 4 nebeneinander")
end
assert(P.grid.shown and not P.detail.shown and not P:IsDetail())
tiles[1].scripts.OnClick(tiles[1], "LeftButton")
assert(P:IsDetail() and P.detail.shown and not P.grid.shown, "Klick oeffnet die Detailseite")
local qrows = {}
for _, r in ipairs(made) do if r.kind == "Button" and r.cells and r.cells.tag then qrows[#qrows + 1] = r end end
local target, preRow
for _, r in ipairs(qrows) do
    if r.item and not r.item.pre and r.item.q.ids[1] == 5761 then target = r end
    if r.item and r.item.pre and r.item.q.ids[1] == 5728 and not preRow then preRow = r end
end
assert(target and target.cells.name.text == "Erlegt das Untier")
-- Vorquests stehen eingerueckt unter ihrer Quest (Nutzer: "alle pre-quests")
assert(preRow and preRow.shown, "Vorquest-Zeile unter Hidden Enemies")
assert(preRow.cells.name.point[4] > target.cells.name.point[4], "Vorquest eingerueckt")
target.scripts.OnClick(target, "LeftButton")
local detailText
for _, r in ipairs(made) do if r.kind == "FontString" and type(r.text) == "string" and r.text:find("Questgeber:", 1, true) then detailText = r.text end end
assert(detailText and detailText:find("Neeru Fireblade", 1, true) and detailText:find("Orgrimmar", 1, true))
local subline
for _, r in ipairs(made) do if r.kind == "FontString" and type(r.text) == "string" and r.text:find("Ragefire Chasm", 1, true) and r.text:find("Stufe", 1, true) then subline = r.text end end
assert(subline, "englischer Name in der Kopfzeile fehlt")
local guide
-- seit 15.11.: kleiner Navi-Pfeil statt "Hinfuehren", Ziel im Tooltip
for _, r in ipairs(made) do
    if r.kind == "Button" and type(r.tip) == "function" and tostring(r.tip(r)):find("Neeru Fireblade", 1, true) then guide = r end
end
assert(guide and guide.shown)
guide.scripts.OnClick(guide)
assert(pointed and pointed[2] == 1454 and math.abs(pointed[3] - .49) < 1e-9, "Pfeil zum Questgeber in Orgrimmar")
-- Vorquest anklicken: Einzelheiten der Vorquest
preRow.scripts.OnClick(preRow, "LeftButton")
local preText
for _, r in ipairs(made) do if r.kind == "FontString" and type(r.text) == "string" and r.text:find("Vorquest für", 1, true) then preText = r.text end end
assert(preText and preText:find("Schritt 1", 1, true), "Einzelheiten der Vorquest")
-- Quellenangabe sichtbar
local credit = false
for _, r in ipairs(made) do if r.kind == "FontString" and type(r.text) == "string" and r.text:find("Sundee", 1, true) then credit = true end end
assert(credit, "Namensnennung fehlt")
-- rechts: Stufen-Empfehlung aus den Questdaten (RFC: 9/12/14/19), Eingang mit Koordinaten
local C = P.cards
assert(C.levels.note.text:find("schwer ab 9", 1, true) and C.levels.note.text:find("leicht ab 19", 1, true), tostring(C.levels.note.text))
assert(C.levels.mark.shown, "eigene Stufe als Strich")
-- Eingang: Gebiet bzw. "bekannt" + Herkunft, keine rohen Koordinaten (06.12.2026: "(52, 49)" war ein Platzhalter)
assert(not C.door.body.text:find("%(%d+, %d+%)") and C.door.body.text:find(d.Entrances:SourceText(d.Entrances:Get("rfc").source), 1, true),
    "Eingang Orgrimmar: " .. tostring(C.door.body.text))
assert(C.prep.food.text:find("Kein Händler", 1, true), "ohne Navi-Modul kein Händler")
-- Dalaran: keine Empfehlung, kein Questdaten-Hinweis
P:Open("dalaran")
assert(P:IsDetail() and C.levels.note.text:find("Keine Empfehlung", 1, true) and not C.levels.mark.shown)
-- Zurueck zur Uebersicht: der Zurueck-Knopf oben im Fenster (kein zweiter im Kopfbild)
assert(P.back == nil and backHandlers.dungeons, "Zurück über den Fenster-Knopf")
assert(backHandlers.dungeons.can() and backUpdates > 0, "Zurück-Knopf weiß von der Detailseite")
backHandlers.dungeons.go()
assert(not P:IsDetail() and P.grid.shown and not P.detail.shown, "Zurück zeigt wieder die Kacheln")
assert(not backHandlers.dungeons.can(), "auf den Kacheln geht Zurück zum vorigen Reiter")
-- Schluessel-Hinweis auf Deutsch, Herkunft des Eingangs immer benannt (Spielbild 06.12.2026: englisch, "Ort:" leer)
P:Open("brd")
assert(C.door.key.text:find("Schlüssel zur Schattenschmiede", 1, true), tostring(C.door.key.text))
assert(C.door.body.text:find("· .+") and not C.door.body.text:find("Ort: ", 1, true), "Herkunft des Eingangs benannt: " .. tostring(C.door.body.text))
for _, x in ipairs(d.QuestData.dungeons) do
    if x.keyNote then assert(type(d.QuestNotes[x.keyNote]) == "table", "Schlüssel-Hinweis ohne Deutsch: " .. x.name) end
end
for _, src in ipairs({"seed", "pack", "guild", "self", "game", "data"}) do assert(d.Entrances:SourceText(src) ~= "", src) end
P:ShowGrid()
-- Stufen-Erklaerung in zwei Zeilen, nie mitten im Eintrag
P:Open("rfc")
assert(C.levels.note.text:find("machbar ab 12|r\n", 1, true), C.levels.note.text)
-- Aufgeraeumt (06.12.2026): Liste direkt unter dem Kopfbild, Einzelheiten-Karte mit genug Platz,
-- rechte Karte und Quellenangabe innerhalb der Seite (726 x 437)
local PH = ONE.Geometry.tokens.contentHeight
local function Bottom(r) return -r.point[5] + (r.h or 0) end
assert(P.questList.box.point[5] == -(P.BANNER_H + 12), "Questliste 12 unter dem Kopfbild")
assert(P.infoCard.point[5] == P.questList.box.point[5] - P.questList.box.h - 12, "Einzelheiten 12 unter der Liste")
assert(P.infoCard.h - 24 >= 90, "Einzelheiten: mindestens sechs Zeilen sichtbar (vorher 61 px): " .. P.infoCard.h)
assert(Bottom(P.infoCard) <= PH - P.CREDIT_H, "Einzelheiten enden über der Quellenangabe")
assert(P.side.point[5] == P.questList.box.point[5] and P.side.point[4] + P.side.w <= 726 and Bottom(P.side) <= PH,
    "rechte Karte: gleiche Oberkante, endet auf der Seite")
assert(P.side.point[4] == P.LEFT_W + 12, "Spaltenabstand 12")
-- keine Platzhalter ("?", "#123", "(45, 67)") in sichtbaren Texten – in jedem Dungeon, fuer jede Zeile
local function Visible(r) while r do if r.shown == false then return false end r = r.parent end return true end
local function NoPlaceholders(where)
    for _, r in ipairs(made) do
        if r.kind == "FontString" and type(r.text) == "string" and r.text ~= "" and Visible(r) then
            local plain = r.text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", "")
            -- "?" als Platzhalter steht allein (": ?", " ? "), nicht am Ende einer Frage wie "What Is Going On?"
            assert(not plain:find("^%?") and not plain:find("%s%?") and not plain:find("#%d") and not plain:find("%(%d+, %d+%)")
                and not plain:find("^Quest %d+") , where .. ": Platzhalter in „" .. plain .. "“")
        end
    end
end
local checked = 0
for _, dg in ipairs(M:Dungeons()) do
    P:Open(dg.key)
    NoPlaceholders(dg.key)
    for _, it in ipairs(P.QuestRows(dg.quests)) do
        P.state.quest, P.state.pre = it.q, it.pre
        P:Refresh()
        NoPlaceholders(dg.key .. " / " .. P.Known(M:Title(it.q)))
        checked = checked + 1
    end
end
assert(checked > 20, "Zeilen geprueft: " .. checked)
-- fehlender Titel: "wird geladen …" statt "?" bzw. "Quest 1234"
assert(P.Known("?") == "wird geladen …" and P.Known("Quest 1234") == "wird geladen …" and P.Known(nil) == "wird geladen …")
assert(P.Known("Erlegt das Untier") == "Erlegt das Untier")
P:Open("rfc")
P:ShowGrid()
-- Auswahl "Alle": alle Dungeons als Kacheln
M:Store().category = "all"
P:Refresh()
local shown = 0
for _, t in ipairs(tiles) do if t.shown and t.item then shown = shown + 1 end end
tiles = {}
for _, r in ipairs(made) do if r.kind == "Button" and r.badgeBg then tiles[#tiles + 1] = r end end
shown = 0
for _, t in ipairs(tiles) do if t.shown and t.item then shown = shown + 1 end end
assert(shown == #M:Dungeons(), "ohne Filter alle Kacheln")
assert(d.Page.InCategory({suitable = false, min = 15}, "level") == false and d.Page.InCategory({min = 24}, "20"), "Kategorien")
local opts = d.Page:CategoryOptions()
assert(#opts >= 3 and opts[2].value == "all", "Auswahl mit Zaehlern")
-- Suche findet auch englische Namen
local searchBox
for _, r in ipairs(made) do if r.kind == "EditBox" and r.scripts["hook:OnTextChanged"] then searchBox = r end end
searchBox.text = "deadmines"
searchBox.scripts["hook:OnTextChanged"]()
assert(tiles[1].shown and tiles[1].item.key == "dm" and not tiles[2].shown)
searchBox.text = "gibtsnicht"
searchBox.scripts["hook:OnTextChanged"]()
assert(not tiles[1].shown, "nichts gefunden")
searchBox.text = ""
-- Dungeon-Name im Chat: direkt auf dessen Detailseite, "Übersicht" nochmal fuehrt zurueck
P.wantKey = "sm"
P:Refresh()
assert(P:IsDetail() and P.state.selected.key == "sm")
P.view = "dungeons"
P:ShowView("dungeons")
assert(not P:IsDetail(), "Übersicht fuehrt zurueck zu den Kacheln")
-- Reisepass-Ansicht (06.12.2026): Liste ab y = 0, Kopf und Pass-Karte rechts innerhalb der Seite,
-- Ausflug-Stempel ohne gespeicherten Titel zeigt den Dungeon statt "?"
do
    UnitName = UnitName or function() return "Testheld" end
    local first = #made + 1
    local pp = Region("Frame")
    d.PassPage:Build(pp)
    local mine = d.Passport:Mine()
    d.Passport:Visit("rfc", 5)
    mine.t[#mine.t + 1] = {id = "z", time = 5, count = 3, key = "wc"}
    d.PassPage:Refresh()
    local PP = d.PassPage
    assert(PP.list.box.point[5] == 0, "Gilde-Liste ganz oben")
    assert(PP.title.point[5] == 0 and PP.title.text:find("Reisepass", 1, true), "Kopf ganz oben")
    assert(PP.cover.point[5] == -PP.HEAD_H and PP.cover.point[4] == PP.LEFT_W + 12 and PP.cover.point[4] + PP.cover.w <= 726
        and Bottom(PP.cover) == PH, "Pass-Karte rechts bis zum Seitenende")
    local tripStamp = false
    for i = first, #made do
        local r = made[i]
        if r.kind == "FontString" and type(r.text) == "string" and r.text ~= "" then
            assert(not r.text:find("^%?") and not r.text:find("%s%?"), "Platzhalter im Pass: " .. r.text)
            if r.text == "Höhlen des Wehklagens" or r.text == "wc" then tripStamp = true end
        end
    end
    assert(tripStamp, "Ausflug-Stempel mit Dungeon-Namen")
end
-- 4) Kachel
local tileBody = ONE.Kit:Stack(Region("Frame"), 0, 0, 120, 4)
tileBody.Action = function() end
local refreshTile = d.Page:Tile(Region("Frame"), tileBody)
refreshTile()
-- Termin-Fenster: oeffnen fuer jede Art, Felder fuellen sich, Ankuendigen geht nur mit Pflichtangaben
assert(d.TripsPlanner.frame, "Termin-Fenster gebaut")
for _, k in ipairs(d.Trips.kinds) do d.TripsPlanner:Open(k.key) end
d.TripsPlanner:Open("dungeon")
assert(d.TripsPlanner.state.kind == "dungeon" and d.TripsPlanner.state.key)
d.TripsPlanner:Open()
assert(d.TripsPlanner.state.kind == nil and d.TripsPlanner:Missing(d.TripsPlanner.state) ~= nil)
print("OK: 0.4.6b - Dungeons: Katalog, Lizenz, Fraktion/Klasse, Status, Titel, Seite, Hinfuehren, Kachel")
