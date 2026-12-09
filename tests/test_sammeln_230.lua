-- Navi › Sammeln (Nutzer 09.12.2026 „Ja, so bauen“): Fundstellen von Kraeutern und Erzen aus QuestieDB,
-- Auswahl nach Beruf, Gebietsliste nach Entfernung, Pfeil zur naechsten Fundstelle, Sammelrunde, Weltkarte.
local root = arg[1] or "src"

local printed = {}
local ONE = {db = {}, features = {}}
_G.ProjectONE = ONE
function ONE:Print(t) printed[#printed + 1] = t end
GetLocale = function() return "deDE" end
local prof = {}
GetProfessions = function() return prof.idx end
GetProfessionInfo = function(i) local p = prof[i] return p[1], 0, p[2], 300, 0, 0, p[3] end
C_Map = {GetMapInfo = function(m) return {name = ({[1411] = "Durotar", [1413] = "Brachland", [1446] = "Tanaris"})[m] or ("Karte " .. m)} end}

-- Spieler auf Kontinent 1, Karte = Welt (x, y * 1000 Yards); Karte 1446 liegt auf Kontinent 2
local player = {1411, .5, .5}
local started, stopped
local nav = {Travel = {
    World = function(m, x, y) if m == 1446 then return 2, x * 1000, y * 1000 end return 1, x * 1000, y * 1000 end,
    PlayerMapPosition = function() return player[1], player[2], player[3] end,
    PlayerWorld = function() return 1, player[2] * 1000, player[3] * 1000 end,
    Distance = function(ax, ay, bx, by) return math.sqrt((ax - bx) ^ 2 + (ay - by) ^ 2) end,
    FormatDistance = function(d) return ("%d m"):format(d) end,
}, Arrow = {
    StartPoint = function(_, name, m, x, y, opts) started = {name, m, x, y, opts} return true end,
    Stop = function(_, reason) stopped = reason if reason then ONE:Print(reason) end end,
}}
nav.Page = {Distance = function() end, SortByDistance = function(items)
    table.sort(items, function(a, b)
        if (a.first and 1 or 0) ~= (b.first and 1 or 0) then return a.first end
        if a.dist and b.dist then return a.dist < b.dist end
        if a.dist or b.dist then return a.dist ~= nil end
        return a.name < b.name
    end)
    return items
end}

-- 1) echte Daten: Sorten mit Namen, Fundstellen in 6-Ziffer-Gruppen, bekannte Gebiete
assert(loadfile(root .. "/ONE_Nav/GatherData.lua"))("ONE_Nav", nav)
local data = nav.GATHER
assert(type(data.source) == "string" and data.source:find("QuestieDB", 1, true))
local keys, herbs, ores, total = {}, 0, 0, 0
for _, n in ipairs(data) do
    assert(n.key and n.de and n.en and (n.kind == "herb" or n.kind == "ore"), tostring(n.key))
    assert(not keys[n.key], "doppelt: " .. n.key) keys[n.key] = n
    if n.kind == "herb" then herbs = herbs + 1 else ores = ores + 1 end
    for m, s in pairs(n.maps) do
        assert(type(m) == "number" and (m >= 1411 and m <= 1458 or m >= 2000), "nur offene Welt: " .. m)
        assert(#s > 0 and #s % 6 == 0 and not s:find("%D"), n.key .. " " .. m)
        total = total + #s / 6
    end
end
assert(herbs >= 25 and ores >= 12 and total > 20000, herbs .. " " .. ores .. " " .. total)
assert(keys["Peacebloom"].de == "Friedensblume" and keys["Peacebloom"].skill == 1 and keys["Peacebloom"].maps[1411], "Friedensblume in Durotar")
assert(keys["Kingsblood"].de == "Königsblut" and keys["Kingsblood"].skill == 125)
assert(keys["Copper Vein"].kind == "ore" and keys["Copper Vein"].maps[2521], "mageres Kupfer (Zephras) zaehlt zu Kupfer")
assert(keys["Heavy Thorium Vein"].skill == nil and keys["Heavy Thorium Vein"].maps[2482], "neu in Forever, Hyjal")
assert(not keys["Starsilver Vein"] and not keys["Wilted Peacebloom"], "fremde Erze raus, Abarten zur Grundsorte")

-- ab hier kleine, feste Daten
nav.GATHER = {source = "QuestieDB test",
    {key = "Peacebloom", kind = "herb", skill = 1, de = "Friedensblume", en = "Peacebloom",
        maps = {[1411] = "500600100100900900", [1413] = "500500"}},
    {key = "Kingsblood", kind = "herb", skill = 125, de = "Königsblut", en = "Kingsblood", maps = {[1413] = "100100", [1446] = "500500"}},
    {key = "Mageroyal", kind = "herb", skill = 50, de = "Maguskönigskraut", en = "Mageroyal", maps = {[1411] = "200200"}},
    {key = "Copper Vein", kind = "ore", skill = 1, de = "Kupfervorkommen", en = "Copper Vein", maps = {[1411] = "300300"}},
    {key = "Heavy Thorium Vein", kind = "ore", de = "Schweres Thoriumvorkommen", en = "Heavy Thorium Vein", maps = {[2482] = "100100"}},
}
assert(loadfile(root .. "/ONE_Nav/Gather.lua"))("ONE_Nav", nav)
local Gt = nav.Gather

-- 2) Punkte lesen
local pts = Gt.Points(nav.GATHER[1], 1411)
assert(#pts == 3 and pts[1][1] == .5 and pts[1][2] == .6 and pts[3][1] == .9)
assert(Gt.Count(nav.GATHER[1]) == 4)

-- 3) Auswahl ohne eigene Wahl: Beruf bestimmt Art und Sorte
assert(Gt:Kind() == "herb" and Gt.Skill("herb") == nil)
assert(Gt:Selected().key == "Peacebloom", "ohne Beruf: erste Sorte")
prof.idx, prof[1] = 1, {"Kräuterkunde", 130, 182}
assert(Gt.Skill("herb") == 130 and Gt:Selected().key == "Kingsblood", "beste Sorte, die der Beruf schafft")
prof[1] = {"Bergbau", 40, 186}
assert(Gt:Kind() == "ore" and Gt:Selected().key == "Copper Vein", "nur Bergbau: Erze")
local opts = Gt:NodeOptions()
assert(opts[1].value == Gt.AUTO and opts[1].text == "Vorschlag zum Punkten")
assert(opts[2].text == "|cffffff00Kupfervorkommen (ab 1)|r", "Bergbau 40 auf Kupfer: gelb")
assert(opts[3].text == "Schweres Thoriumvorkommen (neu in Forever)", "ohne Fertigkeit keine Farbe")
assert(Gt:OptionValue() == Gt.AUTO)
-- Punkte-Farben (Classic-Regeln) und Vorschlag: orange/gelb mit den meisten Fundstellen, nie seltene Vorkommen
local K = {skill = 100}
assert(Gt.Color(K, 99) == "red" and Gt.Color(K, 100) == "orange" and Gt.Color(K, 124) == "orange" and Gt.Color(K, 125) == "yellow"
    and Gt.Color(K, 150) == "green" and Gt.Color(K, 200) == "grey" and Gt.Color({}, 50) == nil and Gt.Color(K, nil) == nil)
table.insert(nav.GATHER, {key = "Silver Vein", kind = "ore", skill = 30, de = "Silbervorkommen", en = "Silver Vein",
    maps = {[1411] = "111111222222333333444444"}})
assert(Gt.Suggest("ore", 40).key == "Copper Vein", "Silber ist selten: kein Vorschlag")
assert(Gt.Suggest("ore", nil).key == "Copper Vein" and Gt.Suggest("ore", 500).key == "Copper Vein", "alles grau: hoechste nicht-seltene")
table.remove(nav.GATHER)
-- orange vor gelb, auch mit weniger Fundstellen (echte Daten: Kraeuterkunde 140)
local h = Gt.Suggest("herb", 140)
assert(Gt.Color(h, 140) == "orange", h.key)
-- eigene Wahl gilt und wechselt die Art mit
Gt:SetOption("Mageroyal")
assert(Gt:OptionValue() == "Mageroyal" and Gt:Kind() == "herb" and select(2, Gt:Selected()) == true and ONE.db.nav.gatherNode == "Mageroyal")
local hopts = Gt:NodeOptions()
assert(hopts[2].value == "Peacebloom" and hopts[3].value == "Mageroyal" and hopts[4].value == "Kingsblood", "nach Fertigkeit")
-- zurueck zum Vorschlag: eigene Wahl weg
Gt:SetOption(Gt.AUTO) assert(ONE.db.nav.gatherNode == nil and Gt:OptionValue() == Gt.AUTO)
Gt:SetOption("Mageroyal")
Gt:SetKind("ore") assert(ONE.db.nav.gatherNode == nil and Gt:Kind() == "ore", "Artwechsel loescht die Sorte")
Gt:SetKind("quatsch") assert(Gt:Kind() == "ore")

-- 4) Gebiete: eigenes zuerst, dann nach Entfernung; anderer Kontinent ohne Zahl
Gt:SetSelected("Peacebloom")
player = {1413, .5, .5}
local z = Gt:Zones(Gt:Selected())
assert(#z == 2 and z[1].name == "Brachland" and z[1].first and z[1].info == "1 Fundstelle" and z[2].info == "3 Fundstellen", z[1].name)
local i, d, text = Gt.Nearest(nav.GATHER[1], 1411)
assert(i == 1 and d and math.abs(d - 100) < .01 and text == "100 m", text)
Gt:SetSelected("Kingsblood")
z = Gt:Zones(Gt:Selected())
local tan
for _, r in ipairs(z) do if r.name == "Tanaris" then tan = r end end
assert(tan and tan.dist == nil and tan.distText == "anderer Kontinent")

-- 5) Pfeil: ohne Sammelrunde nur zur naechsten
Gt:SetSelected("Peacebloom")
player = {1411, .45, .55}
assert(Gt:Start(nav.GATHER[1], 1411))
assert(started[1] == "Friedensblume" and started[2] == 1411 and started[3] == .5 and started[4] == .6 and not started[5].onArrive)
-- mit Sammelrunde: nach jeder Ankunft die naechste noch nicht besuchte, am Ende Schluss
ONE.FeatureOn = function(_, id) return id == "nav.gatherRound" or id == "nav.gatherMap" end
assert(Gt:Start(nav.GATHER[1], 1411) and started[5].onArrive and printed[#printed]:find("3 Fundstellen", 1, true))
player = {1411, .5, .6}
started[5].onArrive()
assert(started[3] == .1 or started[3] == .9, "naechste Stelle")
local second = started[3]
started[5].onArrive()
assert(started[3] ~= second and started[3] ~= .5)
started[5].onArrive()
assert(stopped and stopped:find("alle 3 Fundstellen in Durotar", 1, true) and Gt.round == nil, tostring(stopped))

-- 6) Weltkarte: nur nach eigener Wahl, nur die gewaehlte Sorte der angezeigten Karte
ONE.db.nav.gatherNode = nil
assert(#Gt:MapPoints(1411) == 0, "ohne eigene Wahl nichts auf der Karte")
Gt:SetSelected("Peacebloom")
local mp = Gt:MapPoints(1411)
assert(#mp == 3 and mp[1].x == .5 and mp[1].node.key == "Peacebloom")
assert(#Gt:MapPoints(1446) == 0)

-- 7) Navi-Seite: Ansicht Sammeln liefert die Gebiete (Page.lua laedt mit echten Funktionen)
assert(loadfile(root .. "/ONE_Nav/Page.lua"))("ONE_Nav", nav)
nav.Gather = Gt
local rows = nav.Page:Targets("gather")
assert(#rows == 2 and rows[1].gather and rows[1].go, #rows)

-- 8) Pfeil kennt „angekommen -> weiter“ (Arrow.lua)
local arrow = assert(io.open(root .. "/ONE_Nav/Arrow.lua")):read("*a")
assert(arrow:find("onArrive = opts and opts.onArrive", 1, true) and arrow:find("pcall(onArrive)", 1, true))
print("OK test_sammeln_230")
