-- Nutzer 13.12.2026: „wenn ich einen dungeon betrete, wünsche ich mir, dass die dort benötigten quests im kasten
-- stehen … dazu hätte ich gerne eine meldung, die aufploppt, wenn ich einen dungeon betrete und die vorquests nicht,
-- bzw. nicht komplett habe“ – Inside.lua mit echten Quest- und Dungeon-Daten (Ragefireabgrund, Horde-Schurke 15).
local root = arg[1] or "src"
GetLocale = function() return "deDE" end
local function Stub()
    local o = {shown = true}
    return setmetatable(o, {__index = function(t, k)
        if k == "SetText" then return function(self, v) self.text = v end end
        if k == "Show" then return function(self) self.shown = true end end
        if k == "Hide" then return function(self) self.shown = false end end
        if k == "IsShown" then return function(self) return self.shown end end
        if k == "CreateFontString" or k == "CreateTexture" then return function() return Stub() end end
        return function() end
    end})
end
CreateFrame = function() return Stub() end
UIParent = Stub()
local timers = {}
C_Timer = {After = function(_, fn) timers[#timers + 1] = fn end}
local function RunTimers() local t = timers timers = {} for _, fn in ipairs(t) do fn() end end
assert(loadfile(root .. "/ONE_QuestDB/Data.lua"))()
assert(loadfile(root .. "/ONE_QuestDB/Names_deDE.lua"))()
local Q = GuildTripQuestDB
local done, log, complete, objectives = {}, {}, {}, {}
C_QuestLog = {IsQuestFlaggedCompleted = function(id) return done[id] == true end,
    GetLogIndexForQuestID = function(id) return log[id] end, IsComplete = function(id) return complete[id] == true end,
    GetTitleForQuestID = function() return nil end, GetQuestObjectives = function(id) return objectives[id] or {} end}
local level = 15
UnitLevel = function() return level end
UnitClass = function() return "Schurke", "ROGUE" end
UnitRace = function() return "Orc", "Orc" end
UnitFactionGroup = function() return "Horde" end
UnitName = function() return "Saiten" end
local inst = {inside = false, name = nil}
IsInInstance = function() return inst.inside, inst.inside and "party" or "none" end
GetInstanceInfo = function() return inst.name end
local now = 1000000
time = function() return now end
local popups, shown = {}, {}
StaticPopupDialogs = popups
local ONE = {db = {}, modules = {}, ns = {}}
_G.ProjectONE = ONE
local printed
function ONE:Print(t) printed = t end
function ONE:IsEnabled() return true end
function ONE:ShowPopup(name) shown[#shown + 1] = name return true end

-- Dungeon-Modul: echter Katalog, echte Questdaten, echtes Modell; Eingangs-Zuordnung wie Entrances.Match
local dg = {}
ONE.ns.dungeons = dg
assert(loadfile(root .. "/ONE_Dungeons/Catalog.lua"))("ONE_Dungeons", dg)
assert(loadfile(root .. "/ONE_Dungeons/QuestData.lua"))("ONE_Dungeons", dg)
assert(loadfile(root .. "/ONE_Dungeons/Model.lua"))("ONE_Dungeons", dg)
dg.Entrances = {Match = function(text)
    local out = {}
    for _, d in ipairs(dg.Catalog) do
        local base = d.name:lower():gsub("%s*%b()", "")
        if text:lower() == base or text:lower():find(base, 1, true) or base:find(text:lower(), 1, true) then out[#out + 1] = d end
    end
    return out
end}

local lev = {}
for _, f in ipairs({"Planner", "Hubs", "Guide", "Tracker", "Inside"}) do assert(loadfile(root .. "/ONE_Leveling/" .. f .. ".lua"))("ONE_Leveling", lev) end
local G, Tr, I = lev.Guide, lev.Tracker, lev.Inside

-- Ragefireabgrund-Quests fuer die Horde aus den Daten
local M = dg.Model
local rfc = M:QuestTable("Ragefire Chasm")
local horde = {}
for _, q in ipairs(rfc.quests) do if M:Visible(q) then horde[#horde + 1] = q end end
assert(#horde >= 3, "Ragefire: Horde-Quests in den Daten")

-- draussen: keine Dungeon-Ansicht, keine Meldung
assert(I.Detect() == nil and I:Current() == nil and I:Rows(Tr) == nil)
assert(I:Check() == nil and #shown == 0)

-- drin, eine Quest im Log, Rest fehlt
inst.inside, inst.name = true, "Ragefireabgrund"
local cands = I.Detect()
assert(cands and cands[1].key == "rfc")
local first = horde[1].ids[1]
log[first] = 1
objectives[first] = {{text = "Taragaman der Hungerleider getötet: 0/1", numFulfilled = 0, numRequired = 1, finished = false}}
local info = assert(I:Current())
assert(#info.have == 1 and info.have[1].id == first, "Quest im Log erkannt")
assert(#info.missing >= 1 and info.total == #info.have + #info.missing)
for _, m in ipairs(info.missing) do assert(m.why and m.why ~= "", "Grund je fehlender Quest") end

-- Kasten: Kopf, Quest mit Fortschritt, fehlende als Hinweis; die Fuehrung ruht (kein Schritt, kein Pfeil)
local rows = assert(I:Rows(Tr))
local all = {}
for _, r in ipairs(rows) do all[#all + 1] = tostring(r.text or "") .. " | " .. tostring(r.right or "") end
local text = table.concat(all, "\n")
assert(text:find("Dungeon: Ragefireabgrund", 1, true), text)
assert(text:find("Taragaman der Hungerleider getötet | 0/1", 1, true), text)
assert(text:find("Fehlt: ", 1, true), text)
local qrow
for _, r in ipairs(rows) do if r.nav and r.nav.qid == first then qrow = r end end
assert(qrow and qrow.noSkip and qrow.kind == "now", "Quest-Zeile: Navi/Questtext ja, Abwaehlen nein")
local trRows = Tr:Rows({steps = {}})
assert(Tr.inside and trRows[1].text == rows[1].text, "Tracker:Rows nimmt die Dungeon-Ansicht")

-- fertig: Abgabe-NPC statt Ziele
complete[first] = true
rows = I:Rows(Tr)
text = ""
for _, r in ipairs(rows) do text = text .. tostring(r.text) .. "\n" end
assert(text:find("fertig", 1, true) and not text:find("Taragaman der Hungerleider getötet", 1, true), text)
complete[first] = nil

-- Meldung: einmal je Besuch, auch nach /reload drin nicht noch einmal; nach dem Verlassen wieder
assert(I:Check() == true and #shown == 1 and shown[1] == "GUILDTRIP_DUNGEON_MISSING")
local p = popups.GUILDTRIP_DUNGEON_MISSING
assert(p.text:find("Ragefireabgrund: Dir fehlen", 1, true) and p.text:find("Im Questlog: ", 1, true), p.text)
assert(I:Check() == false and #shown == 1, "gleicher Besuch")
now = now + 60
assert(I:Check() == false and #shown == 1, "/reload drin")
inst.inside = false
I:Check()
inst.inside = true
assert(I:Check() == true and #shown == 2, "neuer Besuch")

-- alles im Log: keine Meldung, Kasten sagt "Alle"
for _, q in ipairs(horde) do
    if I.Doable(q, level) and not q.dungeonDrop then log[q.ids[1]] = 1 end
end
info = I:Current()
assert(#info.missing == 0, "nichts fehlt")
assert(I:Popup(info) == false)
rows = I:Rows(Tr)
assert(rows[2].text == "Alle Dungeon-Quests im Questlog", rows[2].text)

-- zu hohe Stufe: graue Quests fehlen nicht
for k in pairs(log) do log[k] = nil end
level = 40
info = I:Current()
assert(#info.missing == 0 and info.total == 0, "grau zaehlt nicht")
level = 15

-- Schalter: Ansicht aus = normale Fuehrung; "Nicht mehr zeigen" schaltet die Meldung aus
G:DB().dungeonView = false
assert(I:Rows(Tr) == nil)
G:DB().dungeonView = nil
info = I:Current()
assert(#info.missing > 0 and I:Popup(info) == true)
popups.GUILDTRIP_DUNGEON_MISSING.OnCancel(nil, nil, "clicked")
assert(G:DB().dungeonPopup == false and printed and printed:find("Optionen › Leveln", 1, true))
assert(I:Popup(info) == false, "aus")
assert(I:Popup(info, true) == true, "Klick im Kasten zeigt sie trotzdem")
G:DB().dungeonPopup = nil

-- Vorquest-Gruende: gesperrte Quest nennt die fehlende Vorquest
local locked
for _, q in ipairs(horde) do if M:Status(q) == "locked" and I.Doable(q, level) then locked = q end end
if locked then
    local why = I.Why(M, locked)
    assert(why:find("Vorquest", 1, true), why)
end

-- Einbindung
local function Read(path) return assert(io.open(root .. "/" .. path)):read("*a") end
assert(Read("ONE_Leveling/ONE_Leveling.toc"):find("Tracker.lua\nInside.lua", 1, true))
assert(Read("ONE_Leveling/Init.lua"):find("lev.Inside:Initialize()", 1, true))
assert(Read("ONE_Leveling/Settings.lua"):find('key = "dungeonView"', 1, true) and Read("ONE_Leveling/Settings.lua"):find('key = "dungeonPopup"', 1, true))
print("OK test_dungeon_drin_233")
