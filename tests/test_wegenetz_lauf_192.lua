-- Offline-Test: Laufwege der Quest-Fuehrung aus dem Wegenetz (Nutzer 29.11.2026: Brachland -> Donnerfels wurde als
-- Luftlinie x 1,3 viel zu kurz geschaetzt)
local root = arg[1] or "src"
_G.ProjectONE = {db = {}}
local nav = {}
assert(loadfile(root .. "/ONE_Nav/Routes.lua"))("ONE_Nav", nav)
assert(loadfile(root .. "/ONE_Routes/Data.lua"))()
local R = nav.Routes
local net = R:Net(1)
-- 1) Feld je Startpunkt wird gemerkt, Laenge ist >= Luftlinie
local a, b = 100, 1900
local ax, ay, bx, by = net.x[a] + 20, net.y[a] + 20, net.x[b] + 20, net.y[b] + 20
local ticks = 0
local d1 = R:WalkDist(1, ax, ay, bx, by, function() ticks = ticks + 1 end)
local straight = math.sqrt((ax - bx) ^ 2 + (ay - by) ^ 2)
assert(d1 and d1 >= straight * .99, "Weg nie kuerzer als Luftlinie")
assert(ticks > 0, "rechnet in Haeppchen (tick)")
local before = R.fieldCount
local d2 = R:WalkDist(1, ax + 5, ay + 5, bx, by)
assert(R.fieldCount == before and math.abs(d2 - d1) < 50, "gleiches Raster: gemerktes Feld")
-- 2) Planer: Gebiets-Umwege aus ZoneDetour.lua (vorab berechnet, im Spiel nur nachschlagen)
GuildTripLeveling = {r = {}, i = {}, dz = {}}
local lev = {}
assert(loadfile(root .. "/ONE_Leveling/ZoneDetour.lua"))("ONE_Leveling", lev)
assert(loadfile(root .. "/ONE_Leveling/Planner.lua"))("ONE_Leveling", lev)
local P = lev.Planner
assert(lev.ZONE_DETOUR[1413][1412] > 1.4, "Brachland <-> Mulgore: deutlicher Umweg")
assert(P.Factor({1, 0, 0, 1413}, {1, 0, 0, 1456}) == lev.ZONE_DETOUR[1413][1412], "Donnerfels zaehlt als Mulgore")
assert(P.Factor({1, 0, 0, 1413}, {1, 0, 0, 1413}) == P.DETOUR, "im selben Gebiet wie bisher")
assert(P.Factor({1, 0, 0}, {1, 0, 0, 1412}) == P.DETOUR, "ohne Gebiet wie bisher")
local toc = io.open(root .. "/ONE_Leveling/ONE_Leveling.toc"):read("*a")
assert(toc:find("ZoneDetour.lua", 1, true))
print("OK test_wegenetz_lauf_192")
