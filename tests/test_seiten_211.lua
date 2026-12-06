-- Offline-Test 06.12.2026: Seiten huebscher – gemeinsamer Kasten (Kit:Card/CardAction) und
-- Ausfluege-Karte (Teilnehmer bleiben in der Karte). Echte Optik nur im Spiel.
local root = arg[1] or "src"
local made = {}
local function Region(kind, parent)
    local r = {kind = kind, parent = parent, shown = true, scripts = {}}
    made[#made + 1] = r
    setmetatable(r, {__index = function(_, k)
        if type(k) == "string" and k:match("^%u") and not k:match("^Get") and not k:match("^Is") then
            return function() end
        end
    end})
    function r:SetSize(w, h) self.w, self.h = w, h end
    function r:SetWidth(w) self.w = w end
    function r:SetHeight(h) self.h = h end
    function r:SetPoint(...) self.point = {...} end
    function r:SetText(t) self.text = t end
    function r:GetText() return self.text or "" end
    function r:SetScript(e, fn) self.scripts[e] = fn end
    function r:HookScript(e, fn) self.scripts["hook:" .. e] = fn end
    function r:Show() self.shown = true end
    function r:Hide() self.shown = false end
    function r:IsShown() return self.shown end
    function r:GetVerticalScroll() return 0 end
    function r:GetStringHeight() return 16 end
    function r:CreateTexture() return Region("Texture", self) end
    function r:CreateFontString() return Region("FontString", self) end
    return r
end
CreateFrame = function(kind, _, parent) return Region(kind, parent) end
UIParent = Region("Frame")
GetServerTime = function() return 1 end
UnitName = function() return "Hordi" end
UnitLevel = function() return 20 end
UnitFactionGroup = function() return "Horde" end
UnitClass = function() return "Priester", "PRIEST" end
local ONE = {db = {}, modules = {}}
function ONE:Print() end
function ONE:IsEnabled() return true end
ONE.UI = {Layout = {width = 726}, frame = UIParent, sidebar = UIParent}
_G.ProjectONE = ONE
for _, f in ipairs({"Themes.lua", "Kit.lua", "Geometry.lua", "Fit.lua", "Widgets.lua"}) do
    assert(loadfile(root .. "/ONE_Core/" .. f))("ONE_Core", ONE)
end
ONE.Themes:Initialize()
local function Pos(r) return r.point[4], r.point[5] end

-- 1) Kit:Card: Titel, Linie, Inhalt und kompakter Knopf liegen in der Karte
local K = ONE.Kit
local card = K:Card(UIParent, 10, -20, 357, 135, "TERMINE")
assert(card.w == 357 and card.h == 135 and card.cardHeight == 135)
assert(card.title and card.title.text == "TERMINE" and card.rule, "Titel und Linie")
local tx, ty = Pos(card.title)
assert(tx == K.card.pad and ty == K.card.titleY)
local first = card.body:Text("Heute keine weiteren Termine", "body", "text")
local fx, fy = Pos(first)
assert(fx == K.card.pad and fy == K.card.bodyY, "Inhalt unter der Linie")
local b = K:CardAction(card, "Kalender öffnen", function() end)
local bx, by = Pos(b)
assert(bx == K.card.pad and b.w == 176 and b.h == ONE.Geometry.tokens.actionHeights.compact, "kompakter Knopf")
assert(-by + b.h + K.card.bottom == card.h, "Knopf unten in der Karte")
assert(b.__oneActionLayout and b.__oneActionLayout.profile == "compact", "gemeinsamer Aktionsvertrag")
local plain = K:Card(UIParent, 0, 0, 200, 80)
assert(not plain.title and plain.bodyY == -K.card.pad, "Karte ohne Titel: Inhalt ab Innenrand")

-- 2) Ausfluege: Liste oben, Karte darunter; Knoepfe links, Teilnehmer rechts – alles in der Karte
local d = {}
for _, f in ipairs({"QuestData", "Catalog", "Model", "Share", "Trips", "TripsPlanner", "TripsPage"}) do
    assert(loadfile(root .. "/ONE_Dungeons/" .. f .. ".lua"))("ONE_Dungeons", d)
end
made = {}
local panel = Region("Frame")
d.TripsPage:Build(panel)
local H = ONE.Geometry.tokens.contentHeight
local tripCard
for _, r in ipairs(made) do
    if r.kind == "Frame" and r.parent == panel and r.point and r.point[5] and r.point[5] < -100 and r.w == 726 then tripCard = r break end
end
assert(tripCard, "Ausflug-Karte gefunden")
local cardY = tripCard.point[5]
assert(-cardY + tripCard.h <= H, "Karte endet auf der Seite")
local rows, buttons, maxBtnRight, minRowX = 0, 0, 0, 999
for _, r in ipairs(made) do
    if r.parent == tripCard and r.kind == "FontString" and r.point and r.point[5] <= -118 then
        rows = rows + 1
        assert(-r.point[5] + 18 <= tripCard.h, "Teilnehmer-Zeile liegt in der Karte: " .. r.point[5])
        minRowX = math.min(minRowX, r.point[4])
    elseif r.parent == tripCard and r.kind == "Button" and r.w and r.w > 30 and (r.h or 0) >= 22 then
        buttons = buttons + 1
        maxBtnRight = math.max(maxBtnRight, r.point[4] + r.w)
        assert(-r.point[5] + r.h <= tripCard.h, "Knopf liegt in der Karte")
    end
end
assert(rows >= 6, "mindestens sechs Teilnehmer-Zeilen: " .. rows)
assert(buttons >= 5, "fuenf Knoepfe")
assert(maxBtnRight < minRowX, "Knoepfe links, Teilnehmer rechts (keine Ueberlappung)")
print("OK: 211 - Seiten: gemeinsamer Kasten, Ausfluege-Karte ohne Ueberlauf")

-- 2b) Ausfluege mit Inhalt: lange Zeilen brechen um und schieben Knoepfe/Teilnehmer nach unten,
--     die Teilnehmer bleiben in der Karte (Rest als "… und n weitere"), Auswahl im gemeinsamen Stil
local Tr = d.Trips
local fake = {id = "x", start = 100, key = "wc", leader = "Hordi", meet = {name = "Tal der Stärke", mapID = 1454, x = .5, y = .5}}
local people = {}
for i = 1, 14 do people[i] = {name = "Mitglied" .. i, class = "PRIEST", level = 20, role = "D", status = "yes"} end
Tr.List = function() return {fake} end
Tr.Counts = function() return {yes = 14, maybe = 0, T = 1, H = 1, D = 12} end
Tr.When = function() return "heute 20:00" end
Tr.Name = function() return "Höhlen des Wehklagens" end
Tr.IsLeader = function() return true end
Tr.InfoText = function() return "Wir machen alle Quests mit, bitte Vorquests vorher erledigen und Essen mitbringen" end
Tr.RoleText = function() return nil end
Tr.Mine = function() return {status = "yes", role = "D"} end
Tr.Signups = function() return people end
Tr.BoardActive = function() return false end
Tr.IsFree = function() return false end
Tr.Get = function() return fake end
d.TripsPage:Refresh()
local function Shown(r) while r do if r.shown == false then return false end r = r.parent end return true end
local leadLine
for _, r in ipairs(made) do if r.parent == tripCard and r.kind == "FontString" and type(r.text) == "string" and r.text:find("Leitung", 1, true) then leadLine = r end end
assert(leadLine, "Zeile Leitung")
leadLine.GetStringHeight = function() return 34 end   -- bricht auf zwei Zeilen um
d.TripsPage:Refresh()
local lastTextBottom, minBtnTop, shownRows, more = 0, 999, 0, false
for _, r in ipairs(made) do
    if r.parent == tripCard and r.kind == "FontString" and r.point and Shown(r) and type(r.text) == "string" and r.text ~= "" then
        if r.text:find("Leitung", 1, true) or r.text:find("Treffpunkt", 1, true) or r.text:find("Zusagen", 1, true) then
            lastTextBottom = math.max(lastTextBottom, -r.point[5] + (r.GetStringHeight and r:GetStringHeight() or 16))
        elseif r.text:find("Mitglied", 1, true) or r.text:find("weitere", 1, true) then
            shownRows = shownRows + 1
            more = more or r.text:find("weitere", 1, true) ~= nil
            assert(-r.point[5] + 18 <= tripCard.h, "Teilnehmer-Zeile in der Karte: " .. r.point[5])
        end
    elseif r.parent == tripCard and r.kind == "Button" and r.w and r.w > 30 and Shown(r) then
        minBtnTop = math.min(minBtnTop, -r.point[5])
        assert(-r.point[5] + r.h <= tripCard.h, "Knopf in der Karte")
    end
end
assert(minBtnTop >= lastTextBottom, "Knoepfe unter den Textzeilen: " .. minBtnTop .. " / " .. lastTextBottom)
assert(shownRows >= 5 and more, "Teilnehmer + Rest-Zeile: " .. shownRows)
-- Dungeons-Ansichten: Auswahl nur ueber Kit:Selection, keine eigene (1, .82, 0, .14)-Kopie mehr
for _, f in ipairs({"Page", "Groups", "TripsPage", "PassPage", "Bosses"}) do
    local src = assert(io.open(root .. "/ONE_Dungeons/" .. f .. ".lua")):read("*a")
    assert(not src:find("1, %.82, 0, %.14"), f .. ": eigene Auswahlfarbe statt Kit:Selection")
end
print("OK: 211 - Ausfluege: Umbruch schiebt Knoepfe, Teilnehmer bleiben in der Karte")

-- 3) Kit:Text / Section / Selection
local t1 = K:Text(UIParent, "Hallo", "small", "soft", 4, -8, 100, "line")
assert(t1.text == "Hallo" and t1.point[4] == 4 and t1.point[5] == -8 and t1.w == 100)
local sec, rule = K:Section(UIParent, "MITGLIEDER", 0, -40, 300)
assert(sec.text == "MITGLIEDER" and rule.point[5] == -61 and rule.w == 300)
local row = Region("Button")
local sel = K:Selection(row)
sel:Set(true) sel:Set(false)
print("OK: 211 - Kit:Text/Section/Selection")
