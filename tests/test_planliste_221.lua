-- Spieltest 08.12.2026 (Variante B): Plan-Liste „gequetscht“, Gebiete-Kopfzeile lief rechts aus dem Bild.
-- Listenzeile = Symbol + Questname, keine Verben, NPC grau hinten; Kopfzeilen: Zahlen in die rechte Spalte.
local root = arg[1] or "src"
_G.ProjectONE = {db = {}, Print = function() end}
CreateFrame = function() return {SetScript = function() end, RegisterEvent = function() end, HookScript = function() end} end
_G.GuildTripQuestDB = {titles = {[10] = "Ishamuhale", [11] = "Wasser holen"}, names = {[5] = "Jorn Skyseer"}}
local lev = {}
assert(loadfile(root .. "/ONE_Leveling/Planner.lua"))("ONE_Leveling", lev)
assert(loadfile(root .. "/ONE_Leveling/Hubs.lua"))("ONE_Leveling", lev)
assert(loadfile(root .. "/ONE_Leveling/Guide.lua"))("ONE_Leveling", lev)
local G = lev.Guide

-- zwei Handlungen beim selben Geber: keine Verben, kein gelbes „Bei …:“, Name grau dahinter
local step = {kind = "accept", nr = 5, actions = {{kind = "turnin", id = 10}, {kind = "accept", id = 11}}}
local t = G:ListText(step)
assert(t:find("Ishamuhale", 1, true) and t:find("Wasser holen", 1, true), t)
assert(not t:find("annehmen", 1, true) and not t:find("abgeben", 1, true) and not t:find("Bei ", 1, true), t)
assert(t:find("|cff9d9d9d· Jorn Skyseer|r", 1, true), t)
assert(t:find(G.ICON.turnin, 1, true) < t:find(G.ICON.accept, 1, true), "Reihenfolge wie im Schritt")
-- Ziel ohne Namen: nur Questname
t = G:ListText({kind = "obj", actions = {{kind = "obj", id = 10}}})
assert(t == G.ICON.obj .. " Ishamuhale", t)
-- andere Schritte: kurzer Text wie im Kasten
assert(G:ListText({kind = "vendor", actions = {}}) == G:StepText({kind = "vendor", actions = {}}, true, true))
assert(G:ListText(nil) == "")

-- Kopfzeile Plan: Minuten rechts
local plan = {blocks = {{steps = 12, minutes = 39.6}}}
local s = {mapID = 1, block = 1}
local title, tags = G.BlockTitle(plan, s), G.BlockTags(plan, s)
assert(title:find("12 Schritte", 1, true) and not title:find("Min", 1, true), title)
assert(tags:find("~40 Min.", 1, true), tags)
assert(G.BlockTags({}, s) == "")

-- Kopfzeile Gebiete: erledigt rechts, links nur Name + im Plan
G.Zones = function() return {{mapID = 7, done = 46, total = 184, plan = 28, open = 10, locked = 5, quests = {}}} end
local items = G:ZoneItems({}, {})
assert(items[1].header and items[1].tags:find("46/184 erledigt", 1, true), items[1].tags)
assert(items[1].text:find("28 im Plan", 1, true) and not items[1].text:find("erledigt", 1, true), items[1].text)

-- Einbindung in die Seite
local src = assert(io.open(root .. "/ONE_Leveling/Page.lua")):read("*a")
assert(src:find("text = G:ListText(s)", 1, true) and src:find("tags = G.BlockTags(plan, s)", 1, true))
print("OK test_planliste_221")

-- Spalten ragen nie rechts aus der Zeile (Spieltest 08.12.2026: „EP“ rutschte aus der Zeile)
do
    local ONE = {db = {}}
    CreateFont = function() return setmetatable({}, {__index = function() return function() end end}) end
    GameFontNormal = {GetFont = function() return "Fonts\\FRIZQT__.TTF", 12 end}
    assert(loadfile(root .. "/ONE_Core/Kit.lua"))("ONE_Core", ONE)
    local cols = ONE.Kit.FitColumns({{width = 400 - 24 - 8 - 110}, {width = 110}}, 400 - 24)
    local right = 6 + cols[1].width + 8 + cols[2].width
    assert(right == 400 - 24 - 6, "rechts 6 Luft, war " .. right)
    assert(cols[2].width == 110, "schmale Spalte bleibt")
    local ok = ONE.Kit.FitColumns({{width = 100}, {width = 50}}, 300)
    assert(ok[1].width == 100 and ok[2].width == 50, "passende Spalten bleiben")
end
