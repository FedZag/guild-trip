-- Offline-Test: angefangene Quest bleibt oben (Nutzer 05.12.2026: "wenn ich eine quest anfange ... und bin
-- mittendrin, warum steht dann ploetzlich oben 'vereitelung der ...' das lenkt ab"). Ursache: der Stuetzpunkt
-- ordnete bei jeder Neuplanung vom Standort aus neu. Jetzt: zuletzt weitergekommene Quest (WorkLog) bzw. die
-- schon oben stehende angefangene Quest bleibt vorn, bis ihr Ziel erledigt ist oder du selbst wechselst.
local root = arg[1] or "src"
GetLocale = function() return "deDE" end
local ONE = {db = {}, ns = {}, modules = {}}
_G.ProjectONE = ONE
local lev = {}
-- 1) WorkLog: woran du gerade arbeitest
assert(loadfile(root .. "/ONE_Leveling/WorkLog.lua"))("ONE_Leveling", lev)
local W = lev.WorkLog
UnitName = function() return "Test" end
local pos = {1, 0, 0}
local function Obs(t, list) return W:Observe(list, t, pos) end
Obs(0, {{id = 818, have = 0, need = 12}, {id = 786, have = 0, need = 3}})
assert(W:Current(0) == nil, "noch nichts getan: keine")
Obs(10, {{id = 818, have = 1, need = 12}, {id = 786, have = 0, need = 3}})
assert(W:Current(10) == 818, "818 weitergekommen: gerade dran")
Obs(60, {{id = 818, have = 4, need = 12}, {id = 786, have = 0, need = 3}})
assert(W:Current(300) == 818, "bleibt dran, auch ohne neuen Fortschritt")
-- ein Kill bringt beide weiter: bisherige bleibt
Obs(70, {{id = 818, have = 5, need = 12}, {id = 786, have = 1, need = 3}})
assert(W:Current(70) == 818, "beide weiter: bisherige bleibt")
-- du wechselst selbst
Obs(80, {{id = 818, have = 5, need = 12}, {id = 786, have = 2, need = 3}})
assert(W:Current(80) == 786, "selbst gewechselt: 786")
-- erfuellt: keine mehr
Obs(90, {{id = 818, have = 5, need = 12}, {id = 786, have = 3, need = 3}})
assert(W:Current(90) == nil, "Ziel erledigt: nicht mehr festhalten")
Obs(100, {{id = 818, have = 6, need = 12}})
assert(W:Current(100 + W.STICK + 1) == nil, "lange nichts getan: nicht mehr festhalten")
assert(W:Current(100) == 818)
Obs(110, {})
assert(W:Current(110) == nil, "nicht mehr im Log: keine")

-- 2) Stuetzpunkt: Ziel-Halt der angefangenen Quest an den Anfang, Rest unveraendert
OFF = {[1411] = 0}
local function World(m, x, y) if not OFF[m] then return nil end return 1, OFF[m] + x * 5000, y * 5000 end
local N = {[1] = {0, 1411, 100, 100}, [11] = {0, 1411, 300, 100}, [12] = {0, 1411, 900, 900}}
local function Q(giver, objs) return {5, 1, 0, 0, false, {giver}, {giver}, objs, false, false, 400, 0, 0, 1411} end
GuildTripQuestDB = {q = {[101] = Q(1, {11}), [102] = Q(1, {12})}, n = N}
GuildTripLeveling = {r = {}, i = {}, dz = {}, sp = {}}
assert(loadfile(root .. "/ONE_Leveling/Planner.lua"))("ONE_Leveling", lev)
assert(loadfile(root .. "/ONE_Leveling/Hubs.lua"))("ONE_Leveling", lev)
local P, H = lev.Planner, lev.Hubs
local function Ctx(workOn)
    local log = {[101] = true, [102] = true}
    return {me = {level = 6, xp = 0, xpMax = P.XP_NEED[6], race = 2, class = 1, faction = "Horde", mapID = 1411, x = .3, y = .1},
        done = function() return false end, inLog = function(id) return log[id] == true end,
        complete = function() return false end, world = World, workOn = workOn}
end
local r = H.Decide(Ctx(nil), {})
assert(r.keys[1] == "obj:101", "ohne angefangene Quest: naechstes Ziel zuerst (" .. tostring(r.keys[1]) .. ")")
r = H.Decide(Ctx(102), {})
assert(r.keys[1] == "obj:102", "angefangene Quest 102 bleibt oben, obwohl 101 naeher ist (" .. tostring(r.keys[1]) .. ")")
assert(r.follow["obj:101"] and r.follow["turnin:102"] > r.follow["obj:102"], "Rest bleibt, Abgabe nach dem Ziel")
-- "Spaeter" geht vor
r = H.Decide(Ctx(102), {}, {[102] = 1})
assert(r.keys[1] ~= "obj:102", "Spaeter: nicht festhalten")
-- KeepWork: wartet der Halt auf einen anderen, nicht vorziehen
local path = {{key = "accept:5"}, {key = "obj:5", pre = {"accept:5"}}}
assert(not H.KeepWork(path, 5) and path[1].key == "accept:5", "Bedingung bleibt erfuellt")

-- 3) Guide: ohne WorkLog-Eintrag haelt die oben stehende Quest, wenn sie angefangen ist
CreateFrame = function() return setmetatable({}, {__index = function() return function() end end}) end
UIParent = CreateFrame()
assert(loadfile(root .. "/ONE_Leveling/Guide.lua"))("ONE_Leveling", lev)
local G = lev.Guide
GetTime = function() return 200 end
local obj = {{numRequired = 12, numFulfilled = 4}}
C_QuestLog = {GetQuestObjectives = function(id) if id == 818 then return obj end end}
G.plan = {steps = {{kind = "obj", actions = {{id = 818}}}}}
assert(G:WorkOn() == 818, "oben stehende angefangene Quest bleibt")
obj[1].numFulfilled = 0
assert(G:WorkOn() == nil, "noch nicht angefangen: nicht festhalten")
obj[1].numFulfilled = 12
assert(G:WorkOn() == nil, "erfuellt: nicht festhalten")
G.plan = {steps = {{kind = "turnin", actions = {{id = 818}}}}}
obj[1].numFulfilled = 4
assert(G:WorkOn() == nil, "nur Ziel-Schritte")
-- WorkLog geht vor
Obs(195, {{id = 786, have = 1, need = 3}})
Obs(198, {{id = 786, have = 2, need = 3}})
G.plan = {steps = {{kind = "obj", actions = {{id = 818}}}}}
assert(G:WorkOn() == 786, "zuletzt weitergekommen geht vor")
local src = io.open(root .. "/ONE_Leveling/Guide.lua"):read("*a")
assert(src:find("workOn = self:WorkOn(),", 1, true), "Kontext bekommt workOn")
assert(src:find("function G:WorkOn()", 1, true))
local hubs = io.open(root .. "/ONE_Leveling/Hubs.lua"):read("*a")
assert(hubs:find("H.KeepWork(path, ctx.workOn, later)", 1, true) and hubs:find("H.KeepWork(path, ctx.workOn)", 1, true),
    "in Decide und Fokus eingehaengt")
print("OK test_workon_197")
