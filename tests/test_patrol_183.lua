-- Offline-Test: wandernde Questgeber (Spieltest 28.11.2026: "ich finde ganns nicht" – Gann Stonespire laeuft im
-- suedlichen Brachland die Strasse 46,75–46,85 auf und ab, Kasten und Pfeil zeigten nur den Startpunkt 46,77).
-- Erwartet: Laufweg in den Questdaten, Pfeil/Entfernung zum naechsten Wegpunkt, Kasten nennt beide Enden.
local root = arg[1] or "src"
local function Stub() return setmetatable({}, {__index = function() return function() end end}) end
CreateFrame = function() return Stub() end
UIParent = Stub()
GetLocale = function() return "deDE" end
local ONE = {modules = {}, ns = {}, db = {}}
_G.ProjectONE = ONE
local function Read(p) local f = assert(io.open(root .. p)) local s = f:read("*a") f:close() return s end

-- 1) Daten: Gann (3341) wandert, Laufweg spannt mehr als 7 % der Karte nach Sueden
assert(loadfile(root .. "/ONE_QuestDB/Data.lua"))()
local D = assert(rawget(_G, "GuildTripQuestDB"))
assert(type(D.w) == "table", "D.w fehlt")
local w = assert(D.w[3341], "Gann Stonespire ohne Laufweg")
assert(w[1] == 1413, "Laufweg auf der Brachland-Karte")
local minY, maxY = 1000, 0
for i = 3, #w, 2 do minY, maxY = math.min(minY, w[i]), math.max(maxY, w[i]) end
assert(minY <= 765 and maxY >= 840, ("Laufweg %d–%d zu kurz"):format(minY, maxY))
local n = 0
for nr, v in pairs(D.w) do
    n = n + 1
    assert(D.n[nr], "Laufweg ohne Ort: " .. nr)
    assert(#v >= 5 and #v % 2 == 1 and #v <= 1 + 2 * 48, "Laufweg-Format " .. nr)
end
assert(n >= 20 and n <= 400, "Anzahl wandernder Quest-NPCs unplausibel: " .. n)
assert(not D.w[3337], "stehender Questgeber hat keinen Laufweg")

-- 2) Navi-Questdaten: Startpunkt -> Wanderer, Enden des Laufwegs, Weltpunkte
local nav = {}
-- Brachland (1413) wie SPF Data/Zones.lua: Welt = maxX - y*(maxX-minX), maxY - x*(maxY-minY)
nav.Travel = {World = function(m, x, y)
    if m ~= 1413 then return nil end
    return 1, 1612 - y * (1612 + 5144), 2623 - x * (2623 + 7510)
end}
assert(loadfile(root .. "/ONE_Nav/QuestDB.lua"))("ONE_Nav", nav)
local Q = nav.QuestDB
assert(Q.PatrolAt(1413, .459, .770) == 3341, "Startpunkt von Gann erkannt")
assert(Q.PatrolAt(1413, .623, .194) == nil, "stehender Questgeber ist kein Wanderer")
assert(Q.PatrolAt(1413, .460, .770) == nil, "nur der genaue Startpunkt")
local m, x1, y1, x2, y2 = Q.PatrolEnds(3341)
assert(m == 1413 and y1 < y2 and y1 <= .765 and y2 >= .84, "Enden Nord/Sued")
assert(math.abs(x1 - .46) < .02 and math.abs(x2 - .46) < .02, "Strasse bei x 46")
local area = assert(Q.PatrolWorld(3341), "Laufweg in Weltkoordinaten")
assert(#area >= 10, "genug Wegpunkte")

-- 3) Pfeil: am Suedende steht man auf dem Laufweg (statt ~500 Yards vom Startpunkt)
assert(loadfile(root .. "/ONE_Nav/Arrow.lua"))("ONE_Nav", nav)
local _, wxS, wyS = nav.Travel.World(1413, x2, y2)
local _, dS = nav.Arrow.AreaNearest(area, 1, wxS, wyS)
assert(dS and dS < 20, "Suedende liegt auf dem Laufweg")
local _, hx, hy = nav.Travel.World(1413, .459, .770)
assert(math.sqrt((hx - wxS) ^ 2 + (hy - wyS) ^ 2) > 400, "Suedende weit weg vom Startpunkt")
local arrow = Read("/ONE_Nav/Arrow.lua")
assert(arrow:find("PatrolAt%(mapID, x, y%)") and arrow:find("patrol = patrol"), "Pfeil nimmt den Laufweg als Ziel")
assert(arrow:find('T%("Auf seinem Laufweg"%)'), "eigener Hinweis am Pfeil")
assert(Read("/ONE_Nav/Init.lua"):find("PatrolAt%(mapID, x, y%)"), "Entfernung im Kasten zum Laufweg")
assert(Read("/ONE_Nav/Locale_enUS.lua"):find('EN%["Auf seinem Laufweg"%]'), "englisch: Pfeil")

-- 4) Kasten: Zeile 3 nennt beide Enden
local tr = Read("/ONE_Leveling/Tracker.lua")
assert(tr:find('T%("unterwegs zwischen %%s und %%s"'), "Kasten nennt den Laufweg")
assert(Read("/ONE_Leveling/Locale_enUS.lua"):find('EN%["unterwegs zwischen %%s und %%s"%]'), "englisch: Kasten")
print(("OK test_patrol_183 (%d wandernde Quest-NPCs)"):format(n))
