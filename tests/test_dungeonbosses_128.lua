-- Offline-Test 19.11.2026: Bosse und Beute (BossData aus Dungeon Codex, Bosses.lua, Umschalter auf der Dungeon-Seite).
-- (Spielattrappe wie test_dungeons_page_046)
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
ONE.UI = {Layout = {width = 726}, activeTab = "dungeons", frame = UIParent,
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
local B, BD = d.Bosses, d.BossData

-- 1) Daten: genau die neun Forever-Dungeons aus Dungeon Codex (seit v2.0.0, 14.12.2026), mit Herkunft
assert(BD and BD.source.name == "Dungeon Codex" and BD.source.version and BD.source.license:find("GPL-3.0-or-later", 1, true))
local catalog = {}
for _, e in ipairs(d.Catalog) do catalog[e.key] = e end
local keys = 0
for key, list in pairs(BD) do
    if key ~= "source" then
        keys = keys + 1
        assert(catalog[key], "Schluessel nicht im Katalog: " .. key)
        assert(#list > 0)
        for _, b in ipairs(list) do
            -- Beute darf fehlen (Codex kennt sie noch nicht, z. B. Mana Wraith) – Anzeige zeigt dann "keine"
            assert(type(b.npc) == "number" and type(b.name) == "string" and type(b.items) == "table", "Boss unvollstaendig")
            for _, id in ipairs(b.items) do assert(type(id) == "number" and id > 0) end
        end
    end
end
assert(keys == 9 and B:For("thanes") and B:For("ruins") and B:For("excavation") and B:For("dalaran"))
assert(#B:For("dalaran") == 9 and #B:For("ruins") == 7)
for _, k in ipairs({"drowned", "krol", "alcaz", "blackmaw", "shaper"}) do assert(B:For(k) and #B:For(k) >= 5, "neuer Dungeon ohne Bosse: " .. k) end
-- bekannte deutsche Namen bleiben erhalten, seltene Gegner stehen am Ende
assert(B:For("ruins")[1].de == "Welkzahn" and B:For("ruins")[#B:For("ruins")].rare)
assert(B:For("source") == nil and B:For(nil) == nil)
-- klassische Dungeons aus classic-db, jeder Katalog-Dungeon hat Bosse
local CD = d.BossDataClassic
assert(CD and CD.source.license == "GPL-3.0")
for _, e in ipairs(d.Catalog) do
    local list, from = B:For(e.key)
    assert(list, "Bosse fehlen: " .. e.key)
    if list and not BD[e.key] then assert(from == "BossDataClassic" and CD[e.key]) end
end
local vc = B:For("dm")[#B:For("dm")]
assert(vc.name == "Edwin VanCleef" and vc.de == "Edwin van Cleef" and vc.encounter == 167 and vc.drops[vc.items[1]] > 0)
assert(#B:For("lbrs") == 9 and #B:For("ubrs") == 5 and #B:For("dmn") == 7 and #B:For("stratud") == 6, "Fluegel getrennt")
assert(B:Credit("dm"):find("classic-db", 1, true) and B:Credit("ruins"):find("Dungeon Codex", 1, true))
-- Sieg ueber den Encounter (Roster.bosses) zaehlt auch
local keepRoster = ONE.db.dungeons.roster
ONE.db.dungeons.roster = {dm = {npcs = {}, bosses = {[167] = "Edwin VanCleef"}, runs = 1}}
assert(B:Killed("dm", vc))
ONE.db.dungeons.roster = keepRoster

-- 2) Namen: Englisch, Deutsch aus den Daten, im Spiel gesammelter Name gewinnt
local welk = B:For("ruins")[1]
ONE.Language = function() return "en" end
assert(B:Name("ruins", welk) == "Witherfang")
ONE.Language = function() return "de" end
assert(B:Name("ruins", welk) == "Welkzahn")
assert(not B:Killed("ruins", welk))
ONE.db.dungeons = ONE.db.dungeons or {}
ONE.db.dungeons.roster = {ruins = {npcs = {[welk.npc] = {name = "Welkzahn (Spiel)", n = 2, boss = true}}, bosses = {}, runs = 1}}
assert(B:Name("ruins", welk) == "Welkzahn (Spiel)" and B:Killed("ruins", welk))

-- 3) Gegenstand: Name/Qualitaet/Art aus dem Spiel, sonst Nummer und Nachladen
local loads = {}
_G.INVTYPE_HEAD = "Kopf"
C_Item = {
    RequestLoadItemDataByID = function(id) loads[#loads + 1] = id end,
    GetItemInfoInstant = function(id) return id, "Rüstung", "Leder", "INVTYPE_HEAD", 134001 end,
}
GetItemInfo = function(id) if id == 271201 then return "Welkhaube", "|cff1eff00|Hitem:271201|h[Welkhaube]|h|r", 2 end end
local it = B.Item(271201)
assert(it.name == "Welkhaube" and it.quality == 2 and it.kind == "Kopf · Leder" and it.icon == 134001)
assert(B.Colored(it) == "|cff1eff00Welkhaube|r")
local unknown = B.Item(271202)
assert(unknown.name == nil and loads[#loads] == 271202 and B.Colored(unknown):find("wird geladen", 1, true) and not B.Colored(unknown):find("#", 1, true), "noch nicht geladen: Hinweis statt #id")

-- 4) Detailseite (06.12.2026): Reiter "Bosse & Beute" nur bei Dungeons mit Bossdaten, Bossliste + Beute + Nennung
M:Store().category = "all"
tabs.dungeons()
local function Find(pred) for _, r in ipairs(made) do if pred(r) then return r end end end
local function All(pred) local t = {} for _, r in ipairs(made) do if pred(r) then t[#t + 1] = r end end return t end
local P = d.Page
-- die Seite kann mehrfach gebaut sein: immer die zuletzt gebaute ansprechen
local function Select(key)
    local tile
    for _, r in ipairs(made) do if r.kind == "Button" and r.badgeBg and r.item and r.item.key == key and r.shown then tile = r end end
    if not tile then P:Open(key) return P:IsDetail() end
    tile.scripts.OnClick(tile, "LeftButton")
    return P:IsDetail() and P.state.selected.key == key
end
local viewBtn = P.bossTab
assert(viewBtn and P.questTab, "Reiter fehlen")
-- seit Codex v2 haben alle Dungeons Bossdaten: Fall "ohne Daten" mit voruebergehend entfernten Daten pruefen
local savedDrowned = BD.drowned
BD.drowned = nil
assert(Select("drowned"))
assert(not viewBtn.shown, "ohne Bossdaten kein Reiter Bosse & Beute")
P:ShowGrid()
BD.drowned = savedDrowned
assert(Select("dalaran"))
assert(viewBtn.shown, "Dalaran hat Bosse")
viewBtn.scripts.OnClick(viewBtn, "LeftButton")
assert(P.state.view == "bosses")
local bossRows = All(function(r) return r.kind == "Button" and r.cells and r.cells.name and not r.cells.open and not r.cells.tag and r.parent and r.parent.w == d.Bosses.BOSS_W end)
assert(bossRows[1].shown and bossRows[1].item == B:For("dalaran")[1], "Bossliste zeigt Dalaran")
assert(bossRows[1].cells.name.text:find("Atrexis der Grabritter", 1, true))
local lootRows = All(function(r) return r.kind == "Button" and r.cells and r.cells.item end)
assert(lootRows[1].shown and lootRows[1].item.id == B:For("dalaran")[1].items[1], "Beute des ersten Bosses")
assert(#lootRows >= 6 and #bossRows >= 8, "volle Hoehe: genug Zeilen")
assert(not lootRows[4].shown, "Atrexis hat 3 Teile")
-- anderen Boss waehlen
bossRows[8].scripts.OnClick(bossRows[8], "LeftButton")
local shade = B:For("dalaran")[8]
assert(shade.de == "Schemen des Erzmagiers" and #shade.items == 5)
assert(lootRows[5].shown and lootRows[5].item.id == shade.items[5] and not lootRows[6].shown, "Schemen des Erzmagiers: 5 Teile")
-- Tooltip zeigt den echten Gegenstand
local tipLink
GameTooltip = setmetatable({SetHyperlink = function(_, l) tipLink = l end}, {__index = function() return function() end end})
lootRows[1].scripts.OnEnter(lootRows[1])
assert(tipLink == "item:" .. lootRows[1].item.id)
-- Umschalt+Klick verlinkt (nur mit echtem Link)
local linked
HandleModifiedItemClick = function(l) linked = l end
GetItemInfo = function(id) return "X", "|Hitem:" .. id .. "|h[X]|h", 3 end
lootRows[1].scripts.OnClick(lootRows[1], "LeftButton")
assert(linked and linked:find("item:" .. lootRows[1].item.id, 1, true))
-- Nennung von Dungeon Codex sichtbar, Questliste versteckt
assert(Find(function(r) return r.kind == "FontString" and type(r.text) == "string" and r.text:find("Dungeon Codex (Baxter", 1, true) end), "Nennung fehlt")
local qrow = Find(function(r) return r.kind == "Button" and r.cells and r.cells.tag end)
assert(qrow.parent and qrow.parent.shown == false, "Questliste in der Bossansicht versteckt")
-- Reiter "Quests" zurueck
P.questTab.scripts.OnClick(P.questTab, "LeftButton")
assert(P.state.view == "quests" and qrow.parent.shown and not bossRows[1].parent.shown)
-- anderer Dungeon ohne Bossdaten: Quests (ab hier bis zum Ende ohne Codex-Daten fuer drowned,
-- damit auch "selbst gesammelte Bosse ohne mitgelieferte Daten" geprueft bleibt)
BD.drowned = nil
viewBtn.scripts.OnClick(viewBtn, "LeftButton")
P:ShowGrid()
assert(Select("drowned"))
assert(not viewBtn.shown and qrow.parent.shown and not bossRows[1].parent.shown)
assert(Find(function(r) return r.kind == "FontString" and type(r.text) == "string" and r.text:find("Sundee", 1, true) end))

-- 5) Import-Skript liest die Quelle nur als Text (kein loadstring/dofile auf fremde Dateien)
local script = assert(io.open("scripts/import_codex.lua")):read("*a")
assert(not script:find("loadstring(", 1, true) and not script:find("dofile(", 1, true) and not script:find("loadfile(", 1, true))
-- Boss ohne bekannte Beute: Hinweis statt leerer Liste
local view = {boss = {items = {}}, bossList = {Update = function() end}, lootList = {SetItems = function(_, it) view_items = it end}}
B.ShowLoot(view)
assert(view_items and #view_items == 1 and view_items[1].none, "Hinweis-Zeile")
-- 6) Beute mitschreiben (LOOT_OPENED) und anzeigen
local R = d.Roster
d.Recap.run = {key = "drowned"}
local roster = ONE.db.dungeons.roster or {}
ONE.db.dungeons.roster = roster
roster.drowned = {npcs = {[300001] = {name = "Tiefenkoenig", n = 1, boss = true}, [300002] = {name = "Fischer", n = 3}}, bosses = {}, runs = 1}
local slots = {
    {link = "|Hitem:280001::|h[Neuer Ring]|h", q = 3, src = {"Creature-0-1-2-3-300001-0000AAAA", 1}},
    {link = "|Hitem:280002::|h[Grauzeug]|h", q = 0, src = {"Creature-0-1-2-3-300001-0000AAAA", 1}},
    {link = "|Hitem:280003::|h[Trash-Gruenes]|h", q = 2, src = {"Creature-0-1-2-3-300002-0000BBBB", 1}},
}
GetNumLootItems = function() return #slots end
GetLootSlotLink = function(i) return slots[i].link end
GetLootSlotInfo = function(i) return 1, "x", 1, nil, slots[i].q end
GetLootSourceInfo = function(i) return unpack(slots[i].src) end
assert(R:OnLoot() == 1, "nur Boss-Beute ab gruen")
assert(R:OnLoot() == 0, "dieselbe Leiche zaehlt nur einmal")
local boss = roster.drowned.npcs[300001]
assert(boss.loot[280001] == 1 and boss.looted == 1 and not boss.loot[280002])
assert(not roster.drowned.npcs[300002].loot, "Trash wird nicht mitgeschrieben")
-- zweite Leiche (neuer Lauf)
slots[1].src = {"Creature-0-1-2-3-300001-0000CCCC", 1}
assert(R:OnLoot() == 1 and boss.loot[280001] == 2 and boss.looted == 2)
-- ohne mitgelieferte Daten: selbst gesammelte Bosse werden zur Liste
local list, from = B:For("drowned")
assert(from == "Roster" and #list == 1 and list[1].name == "Tiefenkoenig" and B:For("drowned", true) == nil)
-- Boss ohne gemerkten Namen: lesbarer Hinweis statt "#300003"
roster.drowned.npcs[300003] = {n = 1, boss = true}
for _, b in ipairs(B:Found("drowned")) do assert(not b.name:find("#", 1, true), b.name) end
assert(#B:Found("drowned") == 2 and B:Found("drowned")[2].name == "Unbekannter Boss" or B:Found("drowned")[1].name == "Unbekannter Boss")
roster.drowned.npcs[300003] = nil
assert(B:Credit("drowned"):find("selbst", 1, true) or B:Credit("drowned"):find("von dir", 1, true))
local loot = B:LootOf("drowned", list[1])
assert(#loot == 1 and loot[1].id == 280001 and loot[1].found == 2 and loot[1].looted == 2 and loot[1].own)
-- bei Dungeons mit Daten: Funde werden ergaenzt bzw. bei bekannten Teilen gezaehlt
local atrexis = B:For("dalaran")[1]
d.Recap.run = {key = "dalaran"}
roster.dalaran = {npcs = {}, bosses = {}, runs = 1}
slots = {{link = "|Hitem:" .. atrexis.items[1] .. "::|h[A]|h", q = 3, src = {"Creature-0-1-2-3-" .. atrexis.npc .. "-0000DDDD", 1}},
         {link = "|Hitem:280009::|h[B]|h", q = 4, src = {"Creature-0-1-2-3-" .. atrexis.npc .. "-0000DDDD", 1}}}
assert(R:OnLoot() == 2, "bekannter Boss aus den Daten zaehlt auch ohne Boss-Leiste")
local l2 = B:LootOf("dalaran", atrexis)
assert(#l2 == #atrexis.items + 1 and l2[1].found == 1 and l2[#l2].id == 280009 and l2[#l2].own)
d.Recap.run = nil
-- 7) Quest-Stufe aus der Questdatenbank statt Mindeststufe (Nutzer 19.11.2026)
GuildTripQuestDB = {q = {[92401] = {22, 15}, [5] = {20, 20}}}
local qx = {ids = {92401}, level = 15}
local lv, mn = M:Levels(qx)
assert(lv == 22 and mn == 15 and M:LevelText(qx):find("^22 ") and M:LevelText(qx):find("(15)", 1, true))
assert(select(2, M:Levels({ids = {5}, level = 9})) == nil and M:LevelText({ids = {5}}) == "20", "gleich: keine Klammer")
assert(M:Levels({ids = {123456}, level = 9}) == 9, "unbekannt: Wert der Dungeon-Daten")
GuildTripQuestDB = nil
assert(M:Levels(qx) == 15)
-- 8) Vorquests aus der Questdatenbank (Nutzer 30.11.2026: Zorn von Rath'mael ohne Vorquests,
--    Endlose Qual mit Folgeschritten als "Vorquests")
GuildTripQuestDB = {titles = {[356] = "Patrouille zur Rückendeckung", [97288] = "Unending Torment", [97289] = "Unending Torment", [97290] = "Unending Torment", [97291] = "Unending Torment", [97292] = "Unending Torment"}, names = {[1495] = "Todeswache Linnea"}, q = {
    [356] = {11, 6, 178, 0, false, {1495}, {1495}, {}, false, false, 660, 99156, 0, 85},
    [99156] = {13, 6, 18, 0, {356}, {1495}, {1495}, {}, false, false, 910, 92422, 0, 85},
    [92422] = {22, 15, 178, 0, {99156}, {251001}, {251001}, {}, false, false, 0, 0, 0, 16611},
    [97288] = {21, 15, 178, 0, false, {}, {2055}, {}, false, false, 0, 97289, 0, 16611, false, 280438},
    [97289] = {21, 15, 178, 0, {97288}, {2055}, {271613}, {}, false, false, 1650, 97290, 0, 16611},
    [97290] = {21, 15, 178, 0, {97289}, {271613}, {2055}, {}, false, false, 1650, 97291, 0, 1497},
    [97291] = {21, 15, 178, 0, {97290}, {2055}, {2055}, {}, false, false, 1650, 97292, 0, 16611},
    [97292] = {21, 15, 178, 0, {97291}, {2055}, {2055}, {}, false, false, 1650, 0, 0, 16611},
}}
local rath = M:Prereqs({ids = {92422}})
assert(#rath == 2 and rath[1].ids[1] == 356 and rath[2].ids[1] == 99156, "aelteste zuerst")
assert(rath[1].name == "Patrouille zur Rückendeckung" and rath[1].giver == "Todeswache Linnea")
local torment = {ids = {97290}, prereqs = {{ids = {97288}, name = "U"}, {ids = {97289}, name = "U"}, {ids = {97292}, name = "U"}, {ids = {97291}, name = "U"}}}
local tp = M:Prereqs(torment)
assert(#tp == 2 and tp[1].ids[1] == 97288 and tp[1].item == 280438 and tp[2].ids[1] == 97289, "nur echte Vorgaenger")
local fu = M:FollowUps(torment)
assert(#fu == 2 and fu[1] == 97291 and fu[2] == 97292, "Folgeschritte")
-- Vorquests der Dungeon-Daten, die die Datenbank nicht kennt, bleiben
-- Navi zum naechsten offenen Schritt (Nutzer 30.11.2026)
GuildTripQuestDB.n = {[1495] = {2, 1420, 655, 603}, [2055] = {2, 1458, 488, 691}}
GuildTripQuestDB.names[2055] = "Apothekermeister Faranell"
local doneIds, logIds = {}, {}
local oldQL = C_QuestLog
C_QuestLog = {IsQuestFlaggedCompleted = function(id) return doneIds[id] == true end,
    GetLogIndexForQuestID = function(id) return logIds[id] end}
local rq = {ids = {92422}}
local st = M:NextStep(rq)
assert(st and st.prereq.ids[1] == 356 and st.npc == "Todeswache Linnea" and st.map == 1420 and math.abs(st.x - .655) < 1e-9 and not st.turnIn)
doneIds[356] = true
st = M:NextStep(rq)
assert(st and st.prereq.ids[1] == 99156, "Teil 2 als Naechstes")
logIds[99156] = 4
st = M:NextStep(rq)
assert(st and st.turnIn and st.npc == "Todeswache Linnea", "im Log: zum Abgeber")
doneIds[99156] = true
assert(M:NextStep(rq) == nil, "alles erledigt: Questgeber der Dungeonquest")
local ts = M:NextStep({ids = {97290}})
assert(ts and ts.dungeon and ts.prereq.ids[1] == 97288, "beginnt mit Beute: zum Dungeon")
doneIds[97288] = true
ts = M:NextStep({ids = {97290}})
assert(ts and ts.npc == "Apothekermeister Faranell" and ts.map == 1458)
C_QuestLog = oldQL
local extra = M:Prereqs({ids = {92422}, prereqs = {{ids = {777777}, name = "Sonderquest"}}})
assert(#extra == 3 and extra[3].ids[1] == 777777)
-- Details: gleichnamige Kette mit "Teil n" statt scheinbar doppelter Eintraege (Nutzer 30.11.2026)
P:ShowGrid()
assert(Select("ruins"))
-- Liste: Vorquests stehen eingerueckt darunter, gleichnamige mit "Teil n · Stufe x"
local tormentItem, preNames = nil, {}
for _, it in ipairs(P.questList.items) do
    if it.q.ids[1] == 97290 then
        if it.pre then preNames[#preNames + 1] = it.chain.Part(it.i, it.pre.ids) else tormentItem = it end
    end
end
assert(tormentItem, "Endlose Qual in der Liste")
assert(#preNames == 2 and preNames[1]:find("Teil 1 · Stufe 21", 1, true) and preNames[2]:find("Teil 2 · Stufe 21", 1, true), table.concat(preNames, " | "))
P.state.quest, P.state.pre = tormentItem.q, nil
P:Refresh()
local text
for _, r in ipairs(made) do if r.kind == "FontString" and type(r.text) == "string" and r.text:find("Danach geht die Kette weiter", 1, true) then text = r.text end end
assert(text, "Details mit Folgeschritten")
assert(text:find("Teil 4 · Stufe 21", 1, true) and text:find("Teil 5 · Stufe 21", 1, true), text)
assert(text:find("(Teil 3 von 5)", 1, true), "Kopfzeile nennt den Teil")
assert(text:find("Vorquests: ", 1, true), "Stand der Vorquests")
assert(not text:find("Teil 6", 1, true))
GuildTripQuestDB = nil
-- 9) Hinweise der Dungeon-Questdaten auf Deutsch, Programmierer-Notizen nie (Nutzer 30.11.2026)
local QN = d.QuestNote
for _, dg in ipairs(d.QuestData.dungeons) do for _, q in ipairs(dg.quests) do
    if q.notes and q.notes ~= "" then
        assert(d.QuestNotes[q.notes] ~= nil, "Hinweis ohne Uebersetzung: " .. q.notes)
        local de, en = QN(q.notes, "de"), QN(q.notes, "en")
        for _, txt in ipairs({de or "", en or ""}) do
            assert(not txt:find("Core.lua", 1, true) and not txt:find("best-effort", 1, true) and not txt:find("omitted below", 1, true), txt)
        end
        if de then assert(de ~= q.notes, "nicht uebersetzt: " .. q.notes) end
    end
end end
assert(QN("Mage only.", "de") == "Nur für Magier." and QN("Mage only.", "en") == "Mage only.")
assert(QN("5-step in-dungeon/Undercity chain; step order after the first two is best-effort (Wowhead's chain-order data doesn't fully disambiguate steps 3-4).", "de"):find("5 Quests", 1, true))
assert(QN(nil, "de") == nil and QN("", "de") == nil and QN("Unbekannt.", "de") == "Unbekannt.")
local script2 = assert(io.open("scripts/import_bosses_classic.py")):read("*a")
assert(not script2:find("exec(", 1, true) and not script2:find("eval(", 1, true))
-- 8) Detailseite rechts (06.12.2026): Stufen-Empfehlung, Vorbereitung je Rolle, naechster Essens-Haendler beim Eingang
local adv = M:Advice({advice = {hard = 15, medium = 17, atLevel = 19, easy = 24}})
assert(#adv == 4 and adv[1].key == "hard" and adv[4].level == 24)
assert(M:Advice({advice = {hard = 54, medium = 56}}) and #M:Advice({advice = {hard = 54, medium = 56}}) == 2, "unvollstaendige Daten")
assert(M:Advice({advice = {easy = 30}}) == nil and M:Advice({}) == nil)
-- jede Empfehlung der Questdaten passt zur Gruppensuche-Spanne grob (nicht erfunden, nur geprueft)
for _, x in ipairs(d.QuestData.dungeons) do
    if x.levels then for _, k in ipairs(M.ADVICE_KEYS) do local v = x.levels[k] assert(v == nil or (v >= 5 and v <= 62), x.name) end end
end
-- Klassen-Modul (Data.prep, Rolle aus der Ausrichtung) und Navi-Modul (Haendler, Weltkoordinaten) als Attrappe
ONE.ns = {classes = {Data = {prep = {healer = {food = "Essen H", elixir = "Elixier H", potion = "Trank H"}, caster = {food = "Essen C", elixir = "E", potion = "T"}},
    classes = {PRIEST = {roles = {"healer", "healer", "caster"}}}},
    Player = {Read = function() return {classFile = "PRIEST", spec = 1} end}}}
local prep, role = M:Prep()
assert(role == "healer" and prep.food == "Essen H")
ONE.ns.classes.Player.Read = function() return {classFile = "PRIEST", spec = 3} end
assert(select(2, M:Prep()) == "caster", "Schatten = Zauberer")
ONE.ns.classes.Player.Read = function() error("kaputt") end
assert(select(2, M:Prep()) == "healer", "ohne Ausrichtung: erste Rolle der Klasse")
ONE.ns.nav = {
    Merchants = {List = function(_, f)
        assert(f == "food")
        return {{name = "Weit", mapID = 1, x = .9, y = .9}, {name = "Nah", mapID = 1, x = .52, y = .5}, {name = "Anderer Kontinent", mapID = 2, x = .5, y = .5}}
    end},
    Travel = {World = function(map, x, y) if map == 2 then return 2, x * 1000, y * 1000 end return 1, x * 1000, y * 1000 end,
        Distance = function(ax, ay, bx, by) return math.sqrt((bx - ax) ^ 2 + (by - ay) ^ 2) end,
        FormatDistance = function(v) return math.floor(v + .5) .. " m" end},
}
local keepGet = d.Entrances.Get
d.Entrances.Get = function(_, key) if key == "wc" then return {mapID = 1, x = .5, y = .5, source = "data"} end end
local m, dist = M:FoodVendor("wc")
assert(m and m.name == "Nah" and math.abs(dist - 20) < .01, "naechster Haendler auf demselben Kontinent")
assert(M:FoodVendor("rfc") == nil, "ohne Eingang kein Haendler")
P:ShowGrid()
P:Open("wc")
local C = P.cards
assert(C.prep.body.shown and C.prep.body.text:find("Essen H", 1, true) and C.prep.body.text:find("Trank H", 1, true))
assert(C.prep.food.text:find("Nah", 1, true) and C.prep.food.text:find("20 m", 1, true), C.prep.food.text)
assert(C.prep.head.text:find("Heiler", 1, true), tostring(C.prep.head.text))
assert(C.levels.note.text:find("schwer ab 15", 1, true) and C.levels.note.text:find("leicht ab 24", 1, true))
d.Entrances.Get = keepGet
ONE.ns = nil
BD.drowned = savedDrowned
assert(#B:For("drowned") >= 5)
print("OK: Bosse und Beute (9 Forever-Dungeons Dungeon Codex, Classic aus classic-db), Namen, Gegenstaende, Umschalter, Nennung")
