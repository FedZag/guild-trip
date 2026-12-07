-- Offline-Test (Spieltest 24.11.2026, Brachland -> Unterstadt): "jetzt muesste ich nach Orgrimmar laufen um mit dem
-- Zeppelin nach UC zu fliegen und das obwohl ich easy den Flug von Crossroads nach OG nehmen koennte".
-- 1) P.Travel zu einem anderen Kontinent: Weg zur Abfahrt mit Flug, wenn der lohnt – erster Schritt ist der Flug.
local root = arg[1] or "src"
GetLocale = function() return "deDE" end
local function Stub() return setmetatable({}, {__index = function() return function() end end}) end
CreateFrame = function() return Stub() end
UIParent = Stub()
_G.ProjectONE = {db = {}, modules = {}, ns = {}}
GuildTripQuestDB = {q = {}, n = {}}
GuildTripLeveling = {r = {}, i = {}, dz = {}}
local lev = {}
assert(loadfile(root .. "/ONE_Leveling/Planner.lua"))("ONE_Leveling", lev)
assert(loadfile(root .. "/ONE_Leveling/Guide.lua"))("ONE_Leveling", lev)
local P, G = lev.Planner, lev.Guide

-- Welt-Yards wie Forever: Regthar (westlich vom Wegekreuz), Flugpunkte Wegekreuz/Orgrimmar, Zeppelin vor Orgrimmar
local regthar = {1, -275, -2280}
local crossroads = {1, -441.8, -2596.1, name = "Crossroads"}
local org = {1, 1677.6, -4315.7, name = "Orgrimmar"}
local zep = {1, 1340, -4640, from = 1, to = 0, name = "Zeppelin ab Orgrimmar nach Unterstadt", arrive = {0, 2066, 288}}
local silverpine = {0, 900, 1000}
local net = {speed = 7, flights = {crossroads, org}, departures = {zep}}
local m, via = P.Travel(regthar, silverpine, net)
assert(via and via.kind == "flight", "Weg zum Zeppelin soll mit Flug beginnen, war " .. tostring(via and via.kind))
assert(via.from == crossroads and via.to == org, "Flug Wegekreuz -> Orgrimmar erwartet")
assert(via.boat and via.boat.kind == "boat" and via.boat.dep == zep, "danach der Zeppelin")
local walkOnly = P.Travel(regthar, silverpine, {speed = 7, flights = {}, departures = {zep}})
assert(m < walkOnly, ("mit Flug schneller als zu Fuss (%.1f < %.1f)"):format(m, walkOnly))
-- direkt vor Orgrimmar: kein Flug, zu Fuss zum Zeppelin
local _, v2 = P.Travel({1, 1300, -4500}, silverpine, net)
assert(v2 and v2.kind == "boat", "neben dem Zeppelin kein Flug")

print("OK abfahrt_flug")
