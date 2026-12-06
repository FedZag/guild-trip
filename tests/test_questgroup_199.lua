-- Offline-Test: zusammengehoerige Quests als eine Gruppe im Kasten (Nutzer 06.12.2026: "quests und dazugehoerige
-- quests einfach buendeln" – "Heilmittel benoetigt" wartet auf "Suche nach dem Gegengift"). JETZT: Hauptquest als
-- Ueberschrift mit Zeitlimit, darunter alle Schritte der Gruppe der Reihe nach; diese Schritte nicht noch einmal
-- unter ALS NAECHSTES; andere Schritte dazwischen bleiben normal. Normale Quests: alles wie bisher.
local root = arg[1] or "src"
GetLocale = function() return "deDE" end
local function Stub() return setmetatable({}, {__index = function() return function() end end}) end
CreateFrame = function() return Stub() end
UIParent = Stub()
local ONE = {db = {}, modules = {}, ns = {}}
_G.ProjectONE = ONE
GuildTripQuestDB = {q = {
    [812] = {9, 7, 0, 0, false, {1}, {1}, {2}, false, false, 980, 0, 0, 14, false, false, false, {813}},
    [813] = {9, 7, 0, 0, false, {2}, {2}, {3}, false, false, 0, 0, 0, 14},
    [5726] = {12, 10, 0, 0, false, {4}, {4}, {5}, false, false, 900, 0, 0, 14},
}, n = {}}
GuildTripLeveling = {r = {}, i = {}, dz = {}}
local L = {}
for _, f in ipairs({"Planner", "Guide", "Tracker"}) do assert(loadfile(root .. "/ONE_Leveling/" .. f .. ".lua"))("ONE_Leveling", L) end
local G, Tr = L.Guide, L.Tracker
local db = {}
G.DB = function() return db end
local npc = {[812] = "Rhinag", [813] = "Kor'ghan", [5726] = "Thrall"}
G.NodeName = function() return "NPC" end
local titles = {[812] = "Heilmittel benötigt", [813] = "Suche nach dem Gegengift", [5726] = "Verborgene Feinde"}
G.Title = function(id) return titles[id] or ("Quest " .. id) end
G.LevelTitle = function(id) return "[9] " .. G.Title(id) end
G.ZoneName = function() return "Durotar" end
G.Distance = function() return 100 end
local timers = {[812] = 1900}
G.QuestTimers = function() return timers end
local function S(kind, id, x) return {kind = kind, nr = 1, mapID = 1411, x = x or .5, y = .5, pos = {1, (x or .5) * 10000, 5000}, actions = {{kind = kind, id = id}}} end
local plan = {steps = {S("turnin", 813, .47), S("accept", 5726, .9), S("obj", 812, .47), S("turnin", 812, .1)}}
local g = Tr.Group(plan)
assert(g and g.parent == 812 and #g.list == 3 and g.idx[1] and g.idx[3] and g.idx[4] and not g.idx[2], "Gruppe: 813 abgeben, 812 Ziel, 812 abgeben")
local rows = Tr:Rows(plan)
local texts, nx = {}, {}
for _, r in ipairs(rows) do
    texts[#texts + 1] = (r.kind or "") .. "|" .. (r.text or "")
    if r.kind == "nxTitle" then nx[#nx + 1] = r.text end
end
local all = table.concat(texts, "\n")
local function Pos(s) return all:find(s, 1, true) end
assert(Pos("now|") and all:match("now|[^\n]*%[9%] Heilmittel benötigt"), "Ueberschrift: Hauptquest\n" .. all)
assert(Pos("Zeitlimit: noch 31 min"), "Zeitlimit unter der Ueberschrift\n" .. all)
assert(not Pos("Zeitlimit für"), "nicht doppelt in der Zeitzeile\n" .. all)
local p1, p2, p3 = Pos("1. "), Pos("2. Heilmittel"), Pos("3. Heilmittel")
assert(p1 and p2 and p3 and p1 < p2 and p2 < p3 and all:match("obj2|1%. [^\n]*Suche nach dem Gegengift"), "Schritte der Reihe nach\n" .. all)
for _, t in ipairs(nx) do assert(not t:find("Heilmittel", 1, true), "Gruppen-Schritt nicht unter ALS NAECHSTES: " .. t) end
local thrall = false
for _, t in ipairs(nx) do if t:find("Verborgene Feinde", 1, true) then thrall = true end end
assert(thrall, "anderer Schritt dazwischen bleibt unter ALS NAECHSTES")
-- 813 schon abgegeben: grau mit Haken, dann die offenen Schritte
G.TurnedIn = function(id) return id == 813 end
plan = {steps = {S("obj", 812, .47), S("turnin", 812, .1)}}
all = ""
for _, r in ipairs(Tr:Rows(plan)) do all = all .. (r.kind or "") .. "|" .. (r.text or "") .. "\n" end
assert(all:find("1. |TInterface\\RaidFrame\\ReadyCheck-Ready", 1, true) and all:find("Suche nach dem Gegengift", 1, true)
    and all:find("2. ", 1, true), "erledigte Zwischenquest grau mit Haken\n" .. all)
-- normale Quest: keine Gruppe
G.TurnedIn = function() return false end
assert(Tr.Group({steps = {S("accept", 5726)}}) == nil, "normale Quest: keine Gruppe")
-- Hauptquest ohne offene/erledigte Zwischenquest im Plan: keine Gruppe
assert(Tr.Group({steps = {S("turnin", 812)}}) == nil, "nichts dazugehoerig: keine Gruppe")
print("OK test_questgroup_199")
