-- Offline-Test: Geber an mehreren Stellen (Spieltest 06.12.2026, Saiten St 13 vor Orgrimmar: erst 2 km ins
-- Brachland zu "Chens leeres Faesschen", per Ruhestein zurueck nach Durotar fuer "Veteran Uzzek", wieder hin).
--  * eine Quest, die an einem Objekt/Gegenstand beginnt, bildet keinen Stuetzpunkt (Mitte der Runde)
--  * Klassenquest mit Lehrern in mehreren Orten: der Lehrer nahe bei mir, nicht der erste der Liste
--  * Planer: Knoten mit mehreren Stellen -> die Stelle nahe der Rundenmitte
local root = arg[1] or "src"
GetLocale = function() return "deDE" end
local lev = {}
-- 1411 Durotar (x 0..5000), 1413 Brachland (x 20000..25000), alles ein Kontinent
local OFF = {[1411] = 0, [1413] = 20000}
local function World(m, x, y)
    if not OFF[m] then return nil end
    return 1, OFF[m] + x * 5000, y * 5000
end
local N = {
    [21] = {0, 1413, 500, 500}, [22] = {0, 1413, 504, 500}, [31] = {0, 1413, 600, 500},
    -- Faesschen: erste Stelle ganz im Norden, zweite nahe am Stuetzpunkt
    [-60] = {0, 1413, 50, 50, 1413, 520, 520},
    -- Lehrer: erster weit weg, zweiter nah bei mir
    [70] = {0, 1413, 950, 950}, [71] = {0, 1413, 110, 110},
    [72] = {0, 1413, 130, 110},
}
local function Q(giver, ender, objs, extra)
    local e = {10, 8, 0, 0, false, giver, {ender}, objs, false, false, 1000, 0, 0, 1413}
    for k, v in pairs(extra or {}) do e[k] = v end
    return e
end
local quests = {
    [201] = Q({21}, 21, {31}), [202] = Q({22}, 22, {31}),
    [210] = Q({-60}, 21, {}, {[16] = 4926}),
    [220] = Q({70, 71}, 72, {}, {[4] = 1}),
}
GuildTripQuestDB = {q = quests, n = N}
GuildTripLeveling = {r = {}, i = {}, dz = {}, sp = {[220] = true}}
assert(loadfile(root .. "/ONE_Leveling/Planner.lua"))("ONE_Leveling", lev)
assert(loadfile(root .. "/ONE_Leveling/Hubs.lua"))("ONE_Leveling", lev)
local P, H = lev.Planner, lev.Hubs

assert(H.ObjectStart({[6] = {-60}}), "nur Objekt-Geber: Objekt-Start")
assert(H.ObjectStart({[6] = {21}, [16] = 4926}), "Start-Gegenstand: Objekt-Start")
assert(not H.ObjectStart({[6] = {21}}), "Questgeber: kein Objekt-Start")

-- Halte der Runde mitschneiden
local stops
local o2 = H.Order2
H.Order2 = function(s, start) stops = s return o2(s, start) end
local function Ctx(x, y)
    return {me = {level = 10, xp = 0, xpMax = P.XP_NEED[10], race = 2, class = 1, faction = "Horde", mapID = 1413, x = x, y = y},
        done = function() return false end, inLog = function() return false end, complete = function() return false end,
        world = World}
end
-- Spieler steht im Norden direkt an der ersten Faesschen-Stelle
local st = {}
local r = H.Decide(Ctx(.06, .06), st)
assert(r.hubCenter, "Stuetzpunkt gewaehlt")
assert(math.abs(r.hubCenter[2] - (20000 + 2510)) < 100 and math.abs(r.hubCenter[3] - 2500) < 100,
    ("Stuetzpunkt = Questgeber, nicht die Faesschen-Stelle: %.0f/%.0f"):format(r.hubCenter[2], r.hubCenter[3]))
local at = {}
for _, s in ipairs(stops or {}) do at[s.key] = s.w end
assert(at["accept:220"], "Klassenquest als Abstecher dabei")
assert(math.abs(at["accept:220"][2] - (20000 + 550)) < 10, "Klassenquest beim nahen Lehrer, nicht beim ersten der Liste")
H.Order2 = o2

-- Planer: Faesschen an der Stelle nahe der Rundenmitte
local ctx = Ctx(.06, .06)
ctx.tempo, ctx.speed = "all", 7
ctx.hubCenter = {1, 20000 + 2500, 2500, 1413}
local plan = assert(P:Plan(ctx))
local acc
for _, s in ipairs(plan.steps) do
    for _, a in ipairs(s.actions or {}) do if a.kind == "accept" and a.id == 210 then acc = s end end
end
assert(acc, "Faesschen im Plan")
assert(acc.mapID == 1413 and math.abs(acc.x - .52) < .01 and math.abs(acc.y - .52) < .01,
    ("Faesschen an der Stelle nahe der Runde: %s %.2f/%.2f"):format(tostring(acc.mapID), acc.x or -1, acc.y or -1))
-- ohne Rundenmitte wie bisher (erste Stelle auf meiner Karte)
ctx.hubCenter = nil
plan = assert(P:Plan(ctx))
acc = nil
for _, s in ipairs(plan.steps) do
    for _, a in ipairs(s.actions or {}) do if a.kind == "accept" and a.id == 210 then acc = s end end
end
assert(not acc or math.abs(acc.x - .05) < .01, "ohne Rundenmitte: erste Stelle")
-- Runde und Pfeil zeigen dieselbe Stelle (Spieltest 06.12.2026, Saiten: Faesschen am Weg bei 56/27 aufgenommen, der
-- Pfeil zeigte aber die Stelle bei Ratschet, 1 km weiter – ein paar Schritte spaeter war die Quest wieder weg)
st = {}
r = H.Decide(Ctx(.06, .06), st)
local sp = r.spotAt and r.spotAt[-60]
assert(sp and math.abs(sp[2] - (20000 + 250)) < 10, "Runde merkt die Faesschen-Stelle am Weg (bei mir)")
ctx = Ctx(.06, .06)
ctx.tempo, ctx.speed = "all", 7
ctx.hubCenter, ctx.spotAt = r.hubCenter, r.spotAt
plan = assert(P:Plan(ctx))
acc = nil
for _, s in ipairs(plan.steps) do
    for _, a in ipairs(s.actions or {}) do if a.kind == "accept" and a.id == 210 then acc = s end end
end
assert(acc and math.abs(acc.x - .05) < .01, ("Pfeil zur selben Stelle wie die Runde: %.2f"):format(acc and acc.x or -1))
print("OK test_objektstart_201")
