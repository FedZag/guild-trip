-- Offline-Test: Ziel an mehreren Stellen – die Stelle mit dem wenigsten Umweg (Spieltest 07.12.2026, Saiten St 16,
-- Brachland: "Raptorhoerner" – Raptoren gibt es an vielen Stellen, eine direkt bei den Harpyien-Offizieren; die
-- Fuehrung nahm die Stelle nahe der Stuetzpunkt-Mitte und plante die Hoerner als eigenen Weg. Nutzer: "so lassen sich
-- vielleicht mehrere quests gleichzeitig an fast ein und dem selben ort erledigen").
local root = arg[1] or "src"
GetLocale = function() return "deDE" end
local function Stub() return setmetatable({}, {__index = function() return function() end end}) end
CreateFrame = function() return Stub() end
UIParent = Stub()
local ONE = {db = {}, modules = {}, ns = {}}
_G.ProjectONE = ONE
-- Karte 1: 0.01 = 100 Yards. Stuetzpunkt (Geber/Abgabe) in der Mitte, Harpyien im Nordwesten,
-- Raptoren an zwei Stellen: etwas naeher am Stuetzpunkt und direkt neben den Harpyien
GuildTripQuestDB = {
    q = {
        [5] = {10, 8, 0, 0, false, {11}, {11}, {21}, false, false, 900, 0, 0, 1},
        [7] = {10, 8, 0, 0, false, {11}, {11}, {28}, false, false, 900, 0, 0, 1},
    },
    n = {
        [11] = {0, 1, 500, 500},
        [21] = {0, 1, 300, 200, 1, 310, 210},                  -- Harpyien (ein Gebiet)
        [28] = {0, 1, 420, 550, 1, 320, 220},                  -- Raptoren: bei der Mitte / bei den Harpyien
    },
    titles = {[5] = "Offiziere der Harpyien", [7] = "Raptorhörner"},
    names = {[21] = "Harpyien-Offizier", [28] = "Sichelklaue"},
}
GuildTripLeveling = {r = {}, i = {}, dz = {}}
local lev = {}
assert(loadfile(root .. "/ONE_Leveling/Planner.lua"))("ONE_Leveling", lev)
assert(loadfile(root .. "/ONE_Leveling/Guide.lua"))("ONE_Leveling", lev)
local P, G = lev.Planner, lev.Guide
local function World(m, x, y) return 1, x * 10000, y * 10000 end
local Q = GuildTripQuestDB

-- 1) Stellen: nur Ziele an auseinanderliegenden Stellen haben eine Wahl
local ref = {1, 5000, 5000}
assert(P.Spots(Q, {21}, World, ref) == nil, "Harpyien liegen beisammen: nichts zu waehlen")
assert(#P.Spots(Q, {21}, World, ref, true) == 2, "fuer den Pfeil trotzdem alle Stellen")
local sp = assert(P.Spots(Q, {28}, World, ref), "Raptoren an zwei Gebieten")
assert(#sp == 2 and sp[1][7] == 28, "Stelle merkt ihren Gegner")

-- 2) Wahl: neben einem anderen Halt, nicht nur nahe der Mitte
local harpy = {kind = "obj", id = 5}
local raptor = {kind = "obj", id = 7}
local anchors = {{{1, 3000, 2000}, harpy}, {{1, 3100, 2100}, harpy}, {{1, 5000, 5000}, false}}
for _, p in ipairs(sp) do anchors[#anchors + 1] = {p, raptor} end
local p, a, d = P.BestSpot(sp, anchors, raptor, ref)
assert(p[2] == 3200 and a == harpy and d < 200, "Raptoren bei den Harpyien")
-- wie im Planer (nur Ziele anderer Quests, hoechstens P.SPOT_NEAR daneben)
local function Use(x) return x and x.kind == "obj" and x.id ~= 7 end
p, a = P.BestSpot(sp, anchors, raptor, ref, nil, Use, P.SPOT_NEAR)
assert(p and p[2] == 3200 and a == harpy, "Planer-Regel: bei den Harpyien")
-- Harpyien weiter weg als P.SPOT_NEAR: nichts verlegen (Stelle bleibt nahe der Mitte)
local farAnchors = {{{1, 2500, 1500}, harpy}, {{1, 5000, 5000}, false}}
assert(P.BestSpot(sp, farAnchors, raptor, ref, nil, Use, P.SPOT_NEAR) == nil, "nicht gleich daneben: bleibt")

-- 3) Planer: Raptoren direkt vor/nach den Harpyien, Kasten sagt "gleich bei …", Pfeil kennt die gewaehlte Stelle
local function Plan()
    return assert(P:Plan({me = {level = 10, xp = 0, xpMax = 10000, class = 8, race = 2, faction = "Horde", mapID = 1, x = .5, y = .5},
        done = function() return false end, inLog = function() return true end, complete = function() return false end,
        world = World, tempo = "all", speed = 7, hubCenter = {1, 5000, 5000}}))
end
local plan = Plan()
local idx = {}
for i, s in ipairs(plan.steps) do
    for _, act in ipairs(s.actions or {}) do if act.kind == "obj" then idx[act.id] = i end end
end
assert(idx[5] and idx[7], "beide Ziele im Plan")
-- Raptoren bei den Harpyien: ein Schritt fuer beide (gleiche Gegend), Pfeil kennt die gewaehlte Raptor-Stelle
assert(idx[5] == idx[7], ("ein Schritt fuer beide Ziele (%d/%d)"):format(idx[5], idx[7]))
local s7 = plan.steps[idx[7]]
local has = false
for _, q in ipairs(s7.area or {}) do if q[2] == 3200 then has = true end end
assert(has, "Pfeil: Raptor-Stelle bei den Harpyien dabei")
-- beide im selben Schritt: kein "gleich bei" (steht ja schon da)
assert(not tostring(G:StepWho(s7)):find("gleich bei", 1, true), tostring(G:StepWho(s7)))
-- eigener Schritt neben dem Ziel einer anderen Quest: Hinweis im Kasten
local who = G:StepWho({kind = "obj", nr = 28, near = 5, actions = {{kind = "obj", id = 7}}})
assert(who and who:find("gleich bei Offiziere der Harpyien", 1, true), tostring(who))
-- Stuetzpunkt-Fuehrung: nie auf eine andere Karte verlegen (Nachstellung 09.12.2026, "A Noble Brew" Daemmerwald/Sumpfland:
-- endloses Hin-und-her-Fliegen zwischen Daemmerwald und Eisenschmiede)
do
    local spots = {{0, 100, 100, 1431, .78, .36, -321}, {0, 105, 100, 1431, .79, .36, -321}, {0, 5000, 5000, 1437, .64, .75, -2084}}
    local same = P.SameMap(spots, {0, 101, 100})
    assert(#same == 2 and same[1][4] == 1431 and same[2][4] == 1431, "nur Daemmerwald-Stellen")
    local other = P.SameMap(spots, {0, 4990, 5000})
    assert(#other == 1 and other[1][4] == 1437, "nur Sumpfland-Stelle")
    assert(#P.SameMap(spots, {1, 0, 0}) == 3, "anderer Kontinent: unveraendert")
    -- Anker im Sumpfland gleich neben der Sumpfland-Stelle: mit SameMap keine Verlegung dorthin
    local anchor = {{{0, 5001, 5001}, {kind = "obj", id = 98310}}}
    local p1 = P.BestSpot(spots, anchor, {}, nil, nil, nil, P.SPOT_NEAR)
    assert(p1 and p1[4] == 1437, "ohne Sperre: verlegt ins Sumpfland")
    local p2 = P.BestSpot(P.SameMap(spots, {0, 101, 100}), anchor, {}, nil, nil, nil, P.SPOT_NEAR)
    assert(p2 == nil, "mit Sperre: bleibt in Daemmerwald")
end
print("OK test_zielstelle_215")

-- 4) echte Daten (Questie-Datenbank): Raptorhoerner (Sonnenschuppen-Sichelklauen u. a.) und Offiziere der Harpyien
GuildTripQuestDB = nil
local okData = loadfile(root .. "/ONE_QuestDB/Data.lua")
if okData then
    okData()
    local D = GuildTripQuestDB
    -- Brachland wie im Spiel (Rahmen aus Shortest Path Data/Zones.lua: Kartenanteil -> Yards)
    local function Barrens(m, x, y)
        if m ~= 1413 then return nil end
        return 1, 1612 - y * (1612 + 5144), 2623 - x * (2623 + 7510)
    end
    local ctr = {Barrens(1413, .52, .30)}          -- Wegekreuz
    local rap = assert(P.Spots(D, D.q[865][8], Barrens, ctr), "Raptorhoerner: mehrere Gebiete")
    local an = {{ctr, false}}
    for _, q in ipairs(P.Spots(D, D.q[875][8], Barrens, ctr, true)) do an[#an + 1] = {q, harpy} end
    local best, near, dist = P.BestSpot(rap, an, raptor, ctr)
    assert(near == harpy and best[5] < .46 and best[6] < .2, ("echte Daten: Raptoren bei den Harpyien (%.2f/%.2f)"):format(best[5], best[6]))
    assert(dist <= P.SPOT_NEAR, ("gleich bei den Harpyien: %.0f Yards"):format(dist))
    print("OK test_zielstelle_215 (echte Daten)")
end
