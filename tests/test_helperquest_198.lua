-- Offline-Test: Gegenstands-Ziel ist Belohnung einer Zwischenquest (Feld 18; Spieltest 06.12.2026 "Heilmittel
-- benoetigt" 812: das Gegengift gibt es erst fuer "Suche nach dem Gegengift" 813). Erwartet: Zwischenquest kommt mit
-- in die Runde (auch ohne eigene EP), Reihenfolge annehmen 813 < Ziel 813 < Abgabe 813 < Ziel 812 < Abgabe 812;
-- geht die Zwischenquest nicht, wartet die Quest; das Zeitlimit zieht nicht das Ziel vor, sondern die Zwischenquest.
local root = arg[1] or "src"
GetLocale = function() return "deDE" end
-- echte Daten: Feld 18
assert(loadfile(root .. "/ONE_QuestDB/Data.lua"))("ONE_QuestDB", {})
local REAL = GuildTripQuestDB
assert(REAL.q[812][18] and REAL.q[812][18][1] == 813, "Daten: 812 wartet auf 813")
assert(REAL.q[5441][17] == 16114, "Feld 17 bleibt")
local lev = {}
local OFF = {[1411] = 0, [1454] = 10500}
local function World(m, x, y) if not OFF[m] then return nil end return 1, OFF[m] + x * 5000, y * 5000 end
-- Rhinag (1) in Durotar, Kor'ghan (2) in Orgrimmar, Skorpione (3) in Durotar
local N = {[1] = {0, 1411, 400, 200}, [2] = {0, 1454, 470, 540}, [3] = {0, 1411, 450, 300}}
local function Q(lvl, giver, ender, objs, xp, extra)
    local e = {lvl, 7, 0, 0, false, {giver}, {ender}, objs, false, false, xp, 0, 0, 14}
    for k, v in pairs(extra or {}) do e[k] = v end
    return e
end
GuildTripQuestDB = {q = {[812] = Q(9, 1, 1, {2}, 980, {[18] = {813}}), [813] = Q(9, 2, 2, {3}, 0)}, n = N}
GuildTripLeveling = {r = {}, i = {}, dz = {}, sp = {}}
assert(loadfile(root .. "/ONE_Leveling/Planner.lua"))("ONE_Leveling", lev)
assert(loadfile(root .. "/ONE_Leveling/Hubs.lua"))("ONE_Leveling", lev)
local P, H = lev.Planner, lev.Hubs
local function Ctx(log, done, override)
    return {me = {level = 9, xp = 0, xpMax = P.XP_NEED[9], race = 2, class = 1, faction = "Horde", mapID = 1411, x = .40, y = .21},
        done = function(id) return done and done[id] == true end, inLog = function(id) return log[id] ~= nil end,
        complete = function(id) return log[id] == "done" end, world = World, override = override}
end
local r = H.Decide(Ctx({[812] = true}), {})
local f = r.follow
for _, k in ipairs({"accept:813", "obj:813", "turnin:813", "obj:812", "turnin:812"}) do assert(f[k], "im Plan: " .. k) end
assert(f["accept:813"] < f["obj:813"] and f["obj:813"] < f["turnin:813"] and f["turnin:813"] < f["obj:812"]
    and f["obj:812"] < f["turnin:812"], "Reihenfolge: 813 annehmen, Skorpide, abgeben, dann Gegengift, dann 812 abgeben")
-- 813 schon im Log
r = H.Decide(Ctx({[812] = true, [813] = true}), {})
assert(not r.follow["accept:813"] and r.follow["turnin:813"] < r.follow["obj:812"], "813 im Log: Abgabe vor 812-Ziel")
-- 813 abgegeben: 812 normal
r = H.Decide(Ctx({[812] = true}, {[813] = true}), {})
assert(not r.follow["accept:813"] and r.follow["obj:812"], "813 erledigt: 812 ganz normal")
-- 813 abgewaehlt: 812 wartet statt ein unerreichbares Ziel zu zeigen
r = H.Decide(Ctx({[812] = true}, nil, {[813] = "no"}), {})
assert(not r.follow["obj:812"] and r.waiting[812] == "helper", "Zwischenquest geht nicht: Quest wartet")

-- Ziel der Hauptquest in einem anderen Gebiet: keine Zwischenquest vorab (Warsongberichte: Spaeher in Eschental)
OFF[1440] = 60000
N[4] = {0, 1440, 500, 500}
GuildTripQuestDB.q[812][8] = {4}
GuildTripQuestDB.q[813][6], GuildTripQuestDB.q[813][7] = {4}, {4}
GuildTripQuestDB.q[900] = Q(9, 1, 1, {3}, 500)  -- weitere Arbeit in Durotar: Gebiet bleibt
r = H.Decide(Ctx({[812] = true, [900] = true}), {zone = 1411})
assert(not r.follow["accept:813"] and not r.follow["obj:812"] and r.waiting[812] == "zone", "Ziel woanders: nichts vorab")
-- Ziel hier, aber Abgabe der Zwischenquest ausserhalb: nichts halb (kein Annehmen ohne Abgabe)
GuildTripQuestDB.q[812][8] = {2}
GuildTripQuestDB.q[813][6], GuildTripQuestDB.q[813][7] = {2}, {4}
r = H.Decide(Ctx({[812] = true, [900] = true}), {zone = 1411})
assert(not r.follow["accept:813"] and not r.follow["obj:813"] and not r.follow["obj:812"] and r.waiting[812] == "helper",
    "Zwischenquest nicht ganz machbar: nichts davon im Plan")
GuildTripQuestDB.q[813][7] = {2}

-- Zeitlimit: nicht das Ziel von 812 vorziehen, sondern den ersten Schritt von 813
GuildTripQuestDB = REAL
local ONE = {db = {}, ns = {}, modules = {}}
_G.ProjectONE = ONE
CreateFrame = function() return setmetatable({}, {__index = function() return function() end end}) end
UIParent = CreateFrame()
assert(loadfile(root .. "/ONE_Leveling/Guide.lua"))("ONE_Leveling", lev)
local G = lev.Guide
local pl = {steps = {
    {kind = "obj", actions = {{id = 50, kind = "obj"}}},
    {kind = "accept", actions = {{id = 813, kind = "accept"}}},
    {kind = "obj", actions = {{id = 813, kind = "obj"}}},
    {kind = "turnin", actions = {{id = 813, kind = "turnin"}}},
    {kind = "obj", actions = {{id = 812, kind = "obj"}}},
}}
assert(G.TimedFirst(pl, {[812] = 1900}) and pl.steps[1].actions[1].id == 813 and pl.steps[1].kind == "accept",
    "Zeitlimit zieht 813 vor, nicht das Gegengift-Ziel")
-- Kasten: Zeitlimit auch an den Schritten der Zwischenquest (Spieltest 06.12.2026 "die zeiten fuer die
-- zeitkritische quest fehlen noch"), mit Namen der Zeitquest; an der Zeitquest selbst wie bisher
assert(loadfile(root .. "/ONE_Leveling/Tracker.lua"))("ONE_Leveling", lev)
local Tr = lev.Tracker
G.Title = function(id) return id == 812 and "Heilmittel benötigt" or tostring(id) end
local t1 = Tr.TimerText({actions = {{id = 813, kind = "turnin"}}}, {[812] = 1900})
assert(t1 and t1:find("Zeitlimit für Heilmittel benötigt: noch 31 min", 1, true), tostring(t1))
local t2 = Tr.TimerText({actions = {{id = 812, kind = "turnin"}}}, {[812] = 1900})
assert(t2 and t2:find("Zeitlimit: noch 31 min", 1, true), tostring(t2))
assert(Tr.TimerText({actions = {{id = 50, kind = "obj"}}}, {[812] = 1900}) == nil, "fremde Quest: nichts")
G.QuestTimers = function() return {[812] = 1900} end
local w, own = Tr.WithTimer("abgeben bei Rhinag", {actions = {{id = 812}}})
assert(w:find("abgeben bei Rhinag", 1, true) and w:find("noch 31 min", 1, true) and own == nil, "an die Zeile gehaengt")
w, own = Tr.WithTimer(nil, {actions = {{id = 812}}})
assert(w == nil and own:find("noch 31 min", 1, true), "ohne Zeile: eigene Zeile")
print("OK test_helperquest_198")
