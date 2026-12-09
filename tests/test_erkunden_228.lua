-- Erkunden (Nutzer 09.12.2026: „Azeroth entdecken“ bringt einen Legacy-Punkt – zeigen, was fehlt, mit Navi):
-- Baum aus dem Erfolg lesen (Kontinent -> Gebiet -> Orte), Lage aus ExploreData.lua, neue Orte im Chat,
-- Ortsliste (seit 09.12.2026 Klassisch › Erkunden, vorher Navi) mit „dieses Gebiet“, „dieser Kontinent“ und „Alle Gebiete“.
local root = arg[1] or "src"

-- Spiel: Azeroth entdecken (62053) -> Kalimdor (62355) -> Tanaris (851, Orte 650/658/641), Durotar (728, Ort 300)
--                                  -> Oestliche Koenigreiche (62353) -> Flusslande (62354, Ort 5074)
local ACH = {
    [62053] = {name = "Azeroth entdecken", crit = {{"Kalimdor", 8, 62355}, {"Östliche Königreiche", 8, 62353}}},
    [62355] = {name = "Erkundet Kalimdor", crit = {{"Tanaris", 8, 851}, {"Durotar", 8, 728}}},
    [62353] = {name = "Erkundet die Östlichen Königreiche", crit = {{"Flusslande", 8, 62354}}},
    [851] = {name = "Erkundet Tanaris", crit = {{"Gadgetzan", 43, 658}, {"Zerbrochene Säule", 43, 650}, {"Disteltal", 43, 641}}},
    [728] = {name = "Erkundet Durotar", crit = {{"Klingenhügel", 43, 999999}}},
    [62354] = {name = "Erkundet die Flusslande", crit = {{"Bolder'ok", 43, 5074}}},
}
local done = {[658] = true}
GetAchievementInfo = function(id) local a = ACH[id] return id, a and a.name, 10, false end
GetAchievementNumCriteria = function(id) return ACH[id] and #ACH[id].crit or 0 end
GetAchievementCriteriaInfo = function(id, j)
    local c = ACH[id].crit[j]
    return c[1], c[2], done[c[3]] == true, 0, 1, nil, 0, c[3]
end
local playerMap = 1446
C_Map = {GetBestMapForUnit = function() return playerMap end,
    GetMapInfo = function(m) if m == 9001 then return {parentMapID = 1446} end return {} end}
C_Timer = {After = function(_, fn) fn() end}
CreateFrame = function()
    local f = {events = {}}
    function f:RegisterEvent(e) self.events[e] = true end
    function f:SetScript(_, fn) self.fn = fn end
    return f
end

local printed = {}
local ONE = {db = {}, modules = {}}
_G.ProjectONE = ONE
function ONE:Print(t) printed[#printed + 1] = t end
local started
local nav = {Travel = {
    -- Welt = Karte, alles auf einem Kontinent; Spieler bei (0.5, 0.3) in Tanaris
    PlayerWorld = function() return 1, 0.5, 0.3 end,
    World = function(m, x, y) if m == 1446 then return 1, x, y end if m then return 2, x, y end end,
    Distance = function(ax, ay, bx, by) return math.sqrt((ax - bx) ^ 2 + (ay - by) ^ 2) * 1000 end,
    FormatDistance = function(d) return ("%d m"):format(d) end,
}, Arrow = {StartPoint = function(_, name, m, x, y) started = {name, m, x, y} end}}
assert(loadfile(root .. "/ONE_Nav/ExploreData.lua"))("ONE_Nav", nav)
assert(loadfile(root .. "/ONE_Nav/Explore.lua"))("ONE_Nav", nav)
assert(loadfile(root .. "/ONE_Nav/Page.lua"))("ONE_Nav", nav)
local X, Page = nav.Explore, nav.Page

-- 1) Lage-Daten: Tanaris-Orte (alte Kartenteile, Forever hat das Kartenbild neu) und neue Forever-Gebiete
assert(nav.EXPLORE_POS[650][1] == 1446 and nav.EXPLORE_POS[658][1] == 1446, "Tanaris")
assert(nav.EXPLORE_POS[5074] and nav.EXPLORE_POS[4988] and nav.EXPLORE_POS[5029], "Flusslande, Hyjal, Shen'dralas")
local n = 0
for _, p in pairs(nav.EXPLORE_POS) do
    n = n + 1
    assert(p[2] >= 0 and p[2] <= 1 and p[3] >= 0 and p[3] <= 1)
end
assert(n == 549, n)

-- 2) Baum lesen
local d = X:Scan()
assert(#d.zones == 3 and d.found == 1 and d.total == 5 and d.zonesDone == 0, d.total)
local tanaris = d.byID[851]
assert(tanaris.name == "Tanaris" and tanaris.continent == "Kalimdor" and tanaris.mapID == 1446 and tanaris.found == 1 and tanaris.total == 3)
assert(d.byID[62354].continent == "Östliche Königreiche" and d.byID[62354].mapID == 2548)
assert(d.byID[728].mapID == nil, "Ort ohne Lage: Gebiet ohne Karte")
assert(X:CurrentZone() == tanaris)
playerMap = 9001 assert(X:CurrentZone() == tanaris, "Hoehle im Gebiet: Elternkarte") playerMap = 1446

-- 3) Ortsliste: dieses Gebiet = fehlende Orte, nach Entfernung
local items = X:Items()
assert(X:Filter() == "here" and #items == 2, #items)
local p650 = nav.EXPLORE_POS[650]
assert(items[1].name == "Zerbrochene Säule" and items[1].distText ~= "" and items[1].info == "Tanaris · 1/3", items[1].info)
items[1].go()
assert(started[1] == "Zerbrochene Säule" and started[2] == 1446 and started[3] == p650[2] and started[4] == p650[3])
-- dieser Kontinent: Tanaris + Durotar (Ort ohne Lage: ohne Pfeil), nicht die Flusslande
X:SetFilter("continent")
items = X:Items()
assert(#items == 3 and ONE.db.nav.exploreFilter == "continent")
local noGo = 0
for _, it in ipairs(items) do assert(it.name ~= "Bolder'ok") if not it.go then noGo = noGo + 1 end end
assert(noGo == 1)
-- Alle Gebiete: eine Zeile je Gebiet, das eigene zuerst, Pfeil zum naechsten fehlenden Ort
X:SetFilter("zones")
items = X:Items()
assert(#items == 3 and items[1].zone == tanaris and items[1].info == "1/3 entdeckt" and items[1].next == "Zerbrochene Säule", items[1].info)
-- unbekannte Auswahl -> dieses Gebiet
X:SetFilter("quatsch") assert(X:Filter() == "here")
-- ausserhalb (Hauptstadt): „dieses Gebiet“ leer
playerMap = 1454
assert(#X:Items() == 0)
playerMap = 1446

-- 4) Neuer Ort: eine Chatzeile mit Stand; Gebiet fertig: noch eine
X:Initialize()
assert(X.events.events.ZONE_CHANGED and X.events.events.ZONE_CHANGED_NEW_AREA)
X.events.fn()
assert(#printed == 0, "nichts Neues")
done[650] = true
X.events.fn()
assert(#printed == 1 and printed[1] == "Erkundet: Zerbrochene Säule – Tanaris 2/3", printed[1])
X.events.fn() assert(#printed == 1, "nur einmal")
done[641] = true
X.events.fn()
assert(#printed == 3 and printed[3]:find("Tanaris ist komplett erkundet", 1, true) and printed[3]:find("1/3 Gebiete", 1, true), printed[3])
assert(X.data.found == 3 and X.data.zonesDone == 1)
-- Schalter aus: still mitzaehlen
ONE.FeatureOn = function(_, id) return id ~= "nav.exploreChat" end
done[5074] = true
playerMap = 2548
X.events.fn()
assert(#printed == 3 and X.data.zonesDone == 2)
ONE.FeatureOn = nil

-- 5) erster Blick nach dem Einloggen: nur merken, nichts melden
X.data = nil
X:Check()
assert(#printed == 3 and X.data)

-- 7) Weltkarte: fehlende Orte nur auf der Karte des Gebiets, Klick = Navi, Schalter aus = keine Symbole
local function Region()
    local r = {shown = false, scripts = {}, points = {}}
    function r:SetSize(w, h) self.w, self.h = w, h end
    function r:EnableMouse() end
    function r:SetAllPoints() end
    function r:SetTexture(t) self.tex = t end
    function r:CreateTexture() return Region() end
    function r:SetScript(e, fn) self.scripts[e] = fn end
    function r:GetParent() return self.parent end
    function r:SetParent(p) self.parent = p end
    function r:SetFrameLevel(l) self.level = l end
    function r:GetFrameLevel() return self.level or 1 end
    function r:ClearAllPoints() self.points = {} end
    function r:SetPoint(...) self.points = {...} end
    function r:Show() self.shown = true end
    function r:Hide() self.shown = false end
    function r:IsShown() return self.shown end
    return r
end
CreateFrame = function(_, _, parent) local r = Region() r.parent = parent return r end
local canvas = Region()
canvas.GetWidth, canvas.GetHeight = function() return 1000 end, function() return 600 end
local viewed = 1446
WorldMapFrame = Region()
WorldMapFrame.shown = true
WorldMapFrame.GetCanvas = function() return canvas end
WorldMapFrame.GetMapID = function() return viewed end
done = {[658] = true}
X.data = nil
X:RefreshMap()
local shownPins = {}
for _, pin in ipairs(X.pins) do if pin.shown then shownPins[#shownPins + 1] = pin end end
assert(#shownPins == 2, #shownPins)   -- Zerbrochene Saeule, Disteltal (Gadgetzan schon entdeckt)
local pin = shownPins[1]
assert(pin.icon.tex:find("ExplorePlace", 1, true) and pin.points[2] == canvas)
local pos = nav.EXPLORE_POS[pin.point.place.overlay]
assert(math.abs(pin.points[4] - pos[2] * 1000) < 1e-6 and math.abs(pin.points[5] + pos[3] * 600) < 1e-6, "Lage auf der Karte")
started = nil
pin.scripts.OnMouseUp(pin, "LeftButton")
assert(started and started[1] == pin.point.place.name and started[2] == 1446)
local tipLines = {}
GameTooltip = {SetOwner = function() end, SetText = function(_, t) tipLines[#tipLines + 1] = t end,
    AddLine = function(_, t) tipLines[#tipLines + 1] = t end, Show = function() end, Hide = function() end}
pin.scripts.OnEnter(pin)
assert(tipLines[2]:find("Tanaris 1/3", 1, true), tipLines[2])
-- Kontinentkarte: keine Symbole (waeren Hunderte)
viewed = 1414
X:RefreshMap()
for _, p in ipairs(X.pins) do assert(not p.shown) end
-- neu entdeckt: Symbol verschwindet
viewed, playerMap = 1446, 1446
done[650] = true
X:Check()
local count = 0
for _, p in ipairs(X.pins) do if p.shown then count = count + 1 end end
assert(count == 1, count)
-- Schalter aus
ONE.FeatureOn = function(_, id) return id ~= "nav.exploreMap" end
X:RefreshMap()
for _, p in ipairs(X.pins) do assert(not p.shown) end
ONE.FeatureOn = nil
-- Karte zu: nichts zeigen
WorldMapFrame.shown = false
X:RefreshMap()
for _, p in ipairs(X.pins) do assert(not p.shown) end

-- 6) ohne Erfolgs-Funktionen: Ansicht leer, kein Fehler
GetAchievementCriteriaInfo = nil
X.data = nil
assert(not X.Available() and X:Scan() == nil and #X:Items() == 0)
print("OK test_erkunden_228")
