-- Offline-Test: Zielgebiet einer Quest (Hubs.ObjZones) – jedes Quest-Ziel zaehlt EINMAL, verteilt auf die Gebiete
-- seiner Fundorte (Nachstellung 09.12.2026: "Caught!" 4449 – Geologen nur in der Sengenden Schlucht, der Gegenstand
-- laut Daten aus zwoelf Truhenarten in der ganzen Welt; nach Knoten gezaehlt galt die Schlucht nicht als Zielgebiet
-- und die Fuehrung ging mit offener Quest weiter). Die Nachstellung prueft "Gebiet verlassen" mit derselben Regel.
local root = arg[1] or "src"
ProjectONE = {}
GuildTripLeveling = GuildTripLeveling or {r = {}, i = {}, dz = {}, sp = {}}
local lev = {}
assert(loadfile(root .. "/ONE_Leveling/Planner.lua"))("ONE_Leveling", lev)
assert(loadfile(root .. "/ONE_Leveling/Hubs.lua"))("ONE_Leveling", lev)
local H = lev.Hubs
-- Welt: Karte = Kontinent 0, Koordinaten 1:1
local function World(m, x, y) return 0, m * 10000 + x * 1000, y * 1000 end

-- 1) gestellte Daten: Toetungsziel nur in Karte 1, Gegenstandsziel aus Truhen in den Karten 2–9 (und eine in 1)
local Q = {q = {}, n = {
    [10] = {0, 1, 100, 100, 1, 120, 130},
    [-21] = {0, 2, 500, 500, 3, 500, 500}, [-22] = {0, 4, 500, 500, 5, 500, 500},
    [-23] = {0, 6, 500, 500, 7, 500, 500}, [-24] = {0, 8, 500, 500, 9, 500, 500, 1, 900, 900},
}, obj = {[1] = {m = {{10}}, i = {{-21, -22, -23, -24}}}}}
local set = H.ObjZones(Q, World, {10, -21, -22, -23, -24}, 1)
assert(set[1] ~= nil, "Karte der Gegner ist Zielgebiet")
for m = 2, 9 do assert(set[m] == nil, "Truhen-Karte " .. m .. " ist kein Zielgebiet") end
-- ohne Zieltabelle: alte Zaehlung nach Knoten (Karte 1 hat zwei Knoten, die anderen je einen)
local old = H.ObjZones({q = {}, n = Q.n}, World, {10, -21, -22, -23, -24}, 1)
assert(old[1] and not old[2], "ohne Zieltabelle: nach Knoten")
-- zwei Ziele in je einem anderen Gebiet: beide zaehlen
local Q2 = {q = {}, n = {[31] = {0, 1, 1, 1}, [32] = {0, 2, 1, 1}}, obj = {[2] = {m = {{31}, {32}}}}}
local s2 = H.ObjZones(Q2, World, {31, 32}, 2)
assert(s2[1] and s2[2], "zwei Ziele, zwei Gebiete")
-- ein Ziel in zwei Gebieten (halb/halb), ein zweites nur im ersten: erstes Gebiet voll, zweites unter 3/4
local Q3 = {q = {}, n = {[41] = {0, 1, 1, 1, 2, 1, 1}, [42] = {0, 1, 5, 5}}, obj = {[3] = {m = {{41}, {42}}}}}
local s3 = H.ObjZones(Q3, World, {41, 42}, 3)
assert(s3[1] and not s3[2], "Nebengebiet mit halbem Ziel zaehlt nicht")

-- 2) echte Daten: "Caught!" (4449) gehoert in die Sengende Schlucht (1427), Bartolos Yetifellumhang (565) nicht ins Sumpfland
assert(loadfile(root .. "/ONE_QuestDB/Data.lua"))()
assert(loadfile(root .. "/ONE_QuestDB/Objectives.lua"))()
local QD = GuildTripQuestDB
local c = H.ObjZones(QD, World, QD.q[4449][8], 4449)
assert(c[1427], "Caught!: Sengende Schlucht")
local b = H.ObjZones(QD, World, QD.q[565][8], 565)
assert(b[1424] and not b[1437], "Bartolo: Huegelland ja, Sumpfland nein")
print("OK test_zielgebiet_231")
