-- Offline-Test: am Stuetzpunkt und an anderen Stuetzpunkten am Weg ALLES annehmen (Nutzer 06.12.2026: "ALLES annehmen,
-- was geht, erledigen was geht und trotzdem eine vernuenftige Schleife – da koennen auch Quests aus Crossroads mit rein,
-- wenn sie in die Schleife passen"; vorher nur bis 3 Stufen ueber dir und andere Orte nur einzeln am Weg)
local root = arg[1] or "src"
GetLocale = function() return "deDE" end
local lev = {}
local OFF = {[1411] = 0, [1413] = 20000}
local function World(m, x, y)
    if not OFF[m] then return nil end
    return 1, OFF[m] + x * 5000, y * 5000
end
-- A (Stuetzpunkt) bei .50, Ziele im Westen bei .10; B liegt dazwischen bei .30 (am Weg); C weit ab im Sueden
local N = {
    [21] = {0, 1413, 500, 500}, [22] = {0, 1413, 504, 500}, [31] = {0, 1413, 100, 500},
    [41] = {0, 1413, 300, 502}, [42] = {0, 1413, 120, 500},
    [51] = {0, 1413, 300, 950},
}
local function Q(lvl, minL, giver, ender, objs)
    return {lvl, minL, 0, 0, false, giver, {ender}, objs, false, false, 1000, 0, 0, 1413}
end
local quests = {
    [201] = Q(10, 8, {21}, 21, {31}), [202] = Q(10, 8, {22}, 22, {31}),
    [203] = Q(19, 8, {21}, 21, {31}),          -- A: 9 Stufen drueber, Spiel gibt sie schon (Mindeststufe 8)
    [204] = Q(19, 15, {22}, 22, {31}),         -- A: Spiel gibt sie erst ab 15
    [301] = Q(10, 8, {41}, 41, {42}),          -- B: machbar, Ziel bei denen von A
    [302] = Q(20, 8, {41}, 41, {42}),          -- B: zu hoch zum Erledigen, aber annehmbar
    [401] = Q(10, 8, {51}, 51, {51}),          -- C: nicht am Weg
}
GuildTripQuestDB = {q = quests, n = N}
GuildTripLeveling = {r = {}, i = {}, dz = {}}
assert(loadfile(root .. "/ONE_Leveling/Planner.lua"))("ONE_Leveling", lev)
assert(loadfile(root .. "/ONE_Leveling/Hubs.lua"))("ONE_Leveling", lev)
local P, H = lev.Planner, lev.Hubs
local function Ctx(x, y)
    return {me = {level = 10, xp = 0, xpMax = P.XP_NEED[10], race = 2, class = 1, faction = "Horde", mapID = 1413, x = x, y = y},
        done = function() return false end, inLog = function() return false end, complete = function() return false end,
        world = World}
end
local r = H.Decide(Ctx(.55, .50), {})
local f = r.follow
assert(r.hubCenter and math.abs(r.hubCenter[2] - (20000 + 2510)) < 100, "Stuetzpunkt A")
assert(f["accept:201"] and f["accept:202"] and f["obj:201"], "A: machbare annehmen und erledigen")
assert(f["accept:203"] and not f["obj:203"], "A: viel hoehere Quest annehmen (keine Stufengrenze), noch nicht erledigen")
assert(not f["accept:204"], "A: Mindeststufe nicht erreicht – gibt das Spiel nicht")
assert(f["accept:301"] and f["obj:301"] and f["turnin:301"], "B am Weg: machbare annehmen und in die Runde")
assert(f["accept:302"] and not f["obj:302"], "B am Weg: hohe annehmen, spaeter erledigen")
assert(not f["accept:401"], "C nicht am Weg: nichts")
-- Questlog schon recht voll: hohe Quests nicht mehr (Platz fuer Machbares)
local n = 0
local full = Ctx(.55, .50)
full.inLog = function(id) return id >= 9000 and id < 9000 + 26 end
for i = 0, 25 do quests[9000 + i] = Q(10, 8, {51}, 51, {51}) end
r = H.Decide(full, {})
assert(r.follow["accept:201"] and not r.follow["accept:203"] and not r.follow["accept:302"], "Log voll: nur Machbares")
-- Ziele in zwei Gebieten: die Quest gehoert dorthin, wo die meisten Ziel-Teile liegen (Nachstellung 06.12.2026:
-- "Bartolos Yetifellumhang" galt im Huegelland UND im Sumpfland als machbar -> endlos hin und her geflogen)
for i = 0, 25 do quests[9000 + i] = nil end
N[81] = {0, 1411, 500, 500}
N[82] = {0, 1411, 200, 500, 1413, 200, 500}   -- gibt es in beiden Gebieten
N[83] = {0, 1413, 700, 500}                    -- nur im Brachland
N[84] = {0, 1413, 720, 500}
quests[701] = Q(10, 8, {81}, 81, {82, 83, 84})  -- im Log, Ziele meist im Brachland
quests[702] = Q(10, 8, {81}, 81, {82})          -- Durotar-Arbeit (Teil gibt es auch in Durotar)
local dur = Ctx(.52, .50)
dur.me.mapID = 1411
dur.inLog = function(id) return id == 701 end
r = H.Decide(dur, {zone = 1411})
assert(r.zone == 1411, "in Durotar geblieben")
assert(not r.follow["obj:701"] and r.waiting[701] == "zone", "Ziele meist im Brachland: wartet in Durotar")
assert(r.follow["accept:702"] and r.follow["obj:702"], "Quest mit Ziel nur dieses Teils: geht in Durotar")
print("OK test_hubpass_210")
