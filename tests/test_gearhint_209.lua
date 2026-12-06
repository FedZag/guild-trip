-- Offline-Test: Ausruestungs-Hinweis "Besser fuer dich" (Spielbild 06.12.2026, Saiten St 14: "Waltons zweitliebstes
-- Gewehr – lohnt sich, wenn du in der Naehe bist. Woran erkenne ich, dass ich in der Naehe bin?" – Reihe Stufe 18).
--  * erst, wenn die offene Reihe hoechstens 2 Stufen ueber dir liegt (Anfang und Belohnung)
--  * die Zeile nennt die Entfernung zum Questgeber des ersten offenen Teils (vorn, bleibt beim Abschneiden)
--  * anderes Gebiet: Gebietsname dazu
local root = arg[1] or "src"
GetLocale = function() return "deDE" end
local function Stub() return setmetatable({}, {__index = function() return function() end end}) end
CreateFrame = function() return Stub() end
UIParent = Stub()
local ONE = {db = {}, modules = {}, ns = {}}
_G.ProjectONE = ONE
-- Reihe 95495 -> 95621 -> 95508 (Belohnung), alle Stufe 18; Geber im Brachland (1413) bei 43.8/12.2 bzw. 42.0/11.5
GuildTripQuestDB = {q = {
    [95495] = {18, 14, 178, 0, false, {3682}, {261366}, {}, false, false, 135, 95621, 0, 1413},
    [95621] = {18, 14, 178, 0, {95495}, {261366}, {261366}, {}, false, false, 1000, 95508, 0, 1413},
    [95508] = {18, 14, 178, 0, {95621}, {261366}, {261366}, {}, false, false, 1350, 0, 0, 1413},
    [500] = {15, 10, 178, 0, false, {7}, {7}, {}, false, false, 900, 0, 0, 1411},
}, n = {[3682] = {0, 1413, 438, 122}, [261366] = {0, 1413, 420, 115}, [7] = {0, 1411, 500, 500}}}
GuildTripLeveling = {r = {}, i = {}, dz = {}}
local L = {}
for _, f in ipairs({"Planner", "Guide", "Way", "Tracker"}) do assert(loadfile(root .. "/ONE_Leveling/" .. f .. ".lua"))("ONE_Leveling", L) end
local G, Tr = L.Guide, L.Tracker
local db = {}
G.DB = function() return db end
local function Row(q, plus) return {slot = {name = "Fernkampf"}, upgrade = true, plus = plus,
    now = {item = {id = 269742}, sources = {{kind = "q", quest = q}}}} end
local done = {}
local function Done(id) return done[id] == true end

-- Stufe 14: Reihe Stufe 18 -> kein Hinweis
assert(#G.GearHints({Row(95508, 40)}, {}, {}, Done, 14, 1413) == 0, "St 14: Reihe St 18 zu hoch")
-- Stufe 16: geht; Anfang = erster Teil der Reihe, Ort = dessen Geber
local gh = G.GearHints({Row(95508, 40)}, {}, {}, Done, 16, 1413)
assert(#gh == 1 and gh[1].start == 95495, "St 16: Hinweis, Start beim ersten Teil")
assert(gh[1].mapID == 1413 and math.abs(gh[1].x - .438) < .001 and math.abs(gh[1].y - .122) < .001, "Ort des ersten Gebers")
-- erster Teil erledigt: Start beim zweiten Teil
done[95495] = true
gh = G.GearHints({Row(95508, 40)}, {}, {}, Done, 16, 1413)
assert(gh[1].start == 95621 and math.abs(gh[1].x - .420) < .001, "Start beim naechsten offenen Teil")
-- ohne Stufe (alte Aufrufe): wie bisher
assert(#G.GearHints({Row(95508, 40)}, {}, {}, Done) == 1, "ohne Stufe: kein Filter")
-- normale Quest knapp ueber mir: ok
assert(#G.GearHints({Row(500, 30)}, {}, {}, Done, 13, 1413) == 1, "2 Stufen drueber: ok")
assert(#G.GearHints({Row(500, 30)}, {}, {}, Done, 12, 1413) == 0, "3 Stufen drueber: nicht")

-- Zeile im Kasten: Entfernung vorn
Tr.ItemName = function() return "Waltons zweitliebstes Gewehr" end
G.ZoneName = function(m) return m == 1413 and "Brachland" or "Durotar" end
local dist = 1234
G.Distance = function() return dist end
local myMap = 1413
C_Map = {GetBestMapForUnit = function() return myMap end}
local function HintText(plan)
    for _, r in ipairs(Tr:Rows(plan)) do
        local t = (r.text or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
        if t:find("Besser für dich", 1, true) then return t, r end
    end
end
local tin = {kind = "turnin", nr = 7, mapID = 1413, x = .5, y = .5, actions = {{kind = "turnin", id = 500}}}
Tr.Objectives = function() return {} end
G.NodeName = function() return "NPC" end
G.Title = function() return "Quest" end
G.LevelTitle = function() return "[15] Quest" end
local t, r = HintText({steps = {tin}, gearHint = gh})
assert(t == "Besser für dich (1,2 km): Waltons zweitliebstes Gewehr", "Entfernung vorn: " .. tostring(t))
assert(r.tip:find("wie weit", 1, true) and r.tip:find("1,2 km", 1, true), "Tooltip erklaert die Klammer: " .. r.tip)
dist = 456
t = HintText({steps = {tin}, gearHint = gh})
assert(t == "Besser für dich (460 m): Waltons zweitliebstes Gewehr", tostring(t))
-- anderes Gebiet: Name dazu
myMap = 1411
t = HintText({steps = {tin}, gearHint = gh})
assert(t == "Besser für dich (Brachland, 460 m): Waltons zweitliebstes Gewehr", tostring(t))
-- Entfernung unbekannt (anderer Kontinent): nur Gebiet
dist = nil
t = HintText({steps = {tin}, gearHint = gh})
assert(t == "Besser für dich (Brachland): Waltons zweitliebstes Gewehr", tostring(t))
-- ohne Ort: wie bisher
t = HintText({steps = {tin}, gearHint = {{item = {id = 1}, src = {kind = "q", quest = 500}, plus = 20, slot = {name = "Waffe"}}}})
assert(t == "Besser für dich: Waltons zweitliebstes Gewehr", tostring(t))
-- englisch: Punkt statt Komma – nach der Guild-Trip-Sprache, nicht nach dem Spiel (Durchsicht 07.12.2026)
GetLocale = function() return "deDE" end
assert(Tr.DistShort(1234) == "1,2 km")
function ONE:Language() return "en" end
assert(Tr.DistShort(1234) == "1.2 km", "deutsches Spiel, Guild Trip auf Englisch")
ONE.Language = nil
print("OK test_gearhint_209")
