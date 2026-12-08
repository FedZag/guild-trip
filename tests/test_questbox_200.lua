-- Offline-Test: Aufbau der Quest-Box (Spieltest 06.12.2026: "Glatter Felsen 6/8 ist ziemlich klein", "die gelben
-- Hintergruende", "in eine sinnvolle Reihenfolge bringen"). JETZT: Name – Ziele (normale Schrift, Fortschritt
-- rechts, statt "Ziel: Smooth Boulder") – Ort – Entfernung/Zeit – Luecke – Hinweise (eigene ruhige Zeilenart);
-- alles ein Block. Der Fokus-Vorschlag steht bei den Hinweisen statt ganz oben.
local root = arg[1] or "src"
GetLocale = function() return "deDE" end
local function Stub() return setmetatable({}, {__index = function() return function() end end}) end
CreateFrame = function() return Stub() end
UIParent = Stub()
local ONE = {db = {}, modules = {}, ns = {}}
_G.ProjectONE = ONE
GuildTripQuestDB = {q = {[97326] = {15, 10, 0, 0, false, {1}, {1}, {2}, false, false, 900, 0, 0, 1454}}, n = {}}
GuildTripLeveling = {r = {}, i = {}, dz = {}}
local L = {}
for _, f in ipairs({"Planner", "Guide", "Tracker"}) do assert(loadfile(root .. "/ONE_Leveling/" .. f .. ".lua"))("ONE_Leveling", L) end
local G, Tr = L.Guide, L.Tracker
local db = {}
G.DB = function() return db end
G.NodeName = function(nr) return nr == 2 and "Smooth Boulder" or "Thra" end
G.Title = function() return "Felsen zum Faulenzen" end
G.LevelTitle = function(id) return "[15] " .. G.Title(id) end
G.ZoneName = function() return "Orgrimmar" end
G.Distance = function() return 60 end

-- Ziele aufteilen
local n, c = Tr.SplitGoal("Glatter Felsen: 6/8")
assert(n == "Glatter Felsen" and c == "6/8", "Name links, Fortschritt rechts")
n, c = Tr.SplitGoal("3/10 Kobolde")
assert(n == "Kobolde" and c == "3/10", "Fortschritt vorn")
n, c = Tr.SplitGoal("Sprecht mit Thrall")
assert(n == "Sprecht mit Thrall" and c == nil, "ohne Zahl: ganze Zeile")

Tr.Objectives = function() return {{text = "Glatter Felsen: 6/8"}, {text = "Alter Stein: 1/1", done = true}} end
local obj = {kind = "obj", nr = 2, mapID = 1454, x = .38, y = .27, actions = {{kind = "obj", id = 97326}}}
local tin = {kind = "turnin", nr = 1, mapID = 1454, x = .377, y = .286, actions = {{kind = "turnin", id = 97326}}}
local plan = {steps = {obj, tin}, focusOffer = {key = "rfc", name = "Ragefireabgrund"},
    gearHint = {{item = {id = 1}, slot = {name = "Waffe"}, plus = 20}}}
Tr.ItemName = function() return "Skorns Gewehr" end
local rows = Tr:Rows(plan)
local seq, idx = {}, {}
for i, r in ipairs(rows) do
    seq[#seq + 1] = r.kind
    local t = (r.text or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    if t:find("Felsen zum Faulenzen", 1, true) and r.kind == "now" then idx.title = i end
    if r.kind == "goal" and t == "Glatter Felsen" then idx.goal = i assert(r.right == "6/8", "Fortschritt rechts") end
    if r.kind == "goal" and t == "Alter Stein" then assert(r.right and r.right:find("ReadyCheck", 1, true), "erledigt: Haken") end
    if r.kind == "where" then idx.where = i end
    if r.kind == "eta" then idx.eta = i end
    if t:find("Vorquest für Ragefireabgrund", 1, true) then idx.focus = i assert(r.kind == "hint" and r.click and r.menu, "Fokus-Vorschlag als Hinweis mit Klick") end
    if t:find("Besser für dich", 1, true) then idx.gear = i assert(r.kind == "hint", "Ausruestung als Hinweis") end
    if r.kind == "label" and t == "ALS NÄCHSTES" then idx.next = i end
    assert(not t:find("Smooth Boulder", 1, true), "keine Zeile 'Ziel: Smooth Boulder' neben den Zielen")
end
local s = table.concat(seq, ",")
assert(idx.title and idx.goal and idx.where and idx.eta and idx.focus and idx.gear and idx.next, "alle Teile da: " .. s)
assert(idx.title < idx.goal and idx.goal < idx.where and idx.where < idx.eta and idx.eta < idx.focus
    and idx.focus < idx.gear and idx.gear < idx.next, "Reihenfolge: " .. s)
assert(rows[idx.eta + 1].kind == "nxGap", "Luecke vor den Hinweisen")
-- JETZT ist ein einziger Block (vorher eigener Kasten fuer jeden Hinweis)
for i = 1, idx.next - 2 do
    local r = rows[i]
    if r.kind == "label" then
        -- Ueberschriften stehen ueber dem Rahmen wie ALS NAECHSTES (Spieltest 08.12.2026)
        assert(r.block == nil, "JETZT-Ueberschrift ausserhalb des Rahmens")
    elseif r.kind ~= "zone" and r.kind ~= "zoneSub" and not (r.kind == "nxGap" and i < 4) then
        assert(r.block == "now", "Zeile " .. i .. " (" .. tostring(r.kind) .. ") gehoert zum JETZT-Block")
    end
end
-- ohne Ziele im Questlog bleibt "Ziel: …" als Ersatz
Tr.Objectives = function() return {} end
local found
for _, r in ipairs(Tr:Rows({steps = {obj, tin}})) do if r.text and r.text:find("Ziel: Smooth Boulder", 1, true) then found = true end end
assert(found, "ohne Questlog-Ziele: Zeile 'Ziel:' bleibt")
-- Hinweis-Stil in allen Vorlagen vorhanden
for k in pairs(Tr.PRESETS) do
    db.trackerLook = {preset = k}
    assert(Tr.St("goal")[5] and Tr.St("hint")[5], "Stil fuer goal/hint: " .. k)
end
print("OK test_questbox_200")
