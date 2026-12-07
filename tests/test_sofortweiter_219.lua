-- Spieltest 07.12.2026: „der navi-pfeil braucht etwas, bis er das naechste ziel anzeigt, sobald man eine quest
-- abgegeben hat“. G:QuickAdvance nimmt die erledigte Handlung sofort aus dem gemerkten Plan; Kasten und Pfeil
-- ruecken gleich weiter, die volle Neuplanung (in Haeppchen, 1,6–2,2 s) rechnet danach nach.
local root = arg[1] or "src"
_G.ProjectONE = {db = {}, Print = function() end}
CreateFrame = function() return {SetScript = function() end, RegisterEvent = function() end, HookScript = function() end} end
local lev = {}
assert(loadfile(root .. "/ONE_Leveling/Planner.lua"))("ONE_Leveling", lev)
assert(loadfile(root .. "/ONE_Leveling/Hubs.lua"))("ONE_Leveling", lev)
assert(loadfile(root .. "/ONE_Leveling/Guide.lua"))("ONE_Leveling", lev)
local G = lev.Guide

local shown, navied = 0, {}
G:OnChange(function() shown = shown + 1 end)
G.AutoNavi = function(self, plan) navied[#navied + 1] = plan.steps[1] and plan.steps[1].stopKey end

local function Plan()
    return {steps = {
        {kind = "turnin", stopKey = "turnin:10", actions = {{kind = "turnin", id = 10}}},
        {kind = "accept", stopKey = "accept:20", actions = {{kind = "accept", id = 20}, {kind = "accept", id = 21}}},
        {kind = "obj", stopKey = "obj:20", actions = {{kind = "obj", id = 20}}},
        {kind = "vendor", stopKey = "vendor", actions = {}},
    }}
end

-- Abgabe: erster Schritt faellt weg, Kasten + Pfeil sofort beim naechsten
G.plan = Plan()
assert(G:QuickAdvance("turnin", 10) == true)
assert(G.plan.steps[1].stopKey == "accept:20" and #G.plan.steps == 3)
assert(shown == 1 and navied[1] == "accept:20", "Kasten und Pfeil sofort weiter")
-- Annehmen von einer von zwei Quests am selben Geber: Schritt bleibt, Pfeil bleibt dort
assert(G:QuickAdvance("accept", 20) == true)
assert(G.plan.steps[1].stopKey == "accept:20" and #G.plan.steps[1].actions == 1)
assert(shown == 2 and #navied == 1, "gleicher Schritt: Pfeil nicht neu gesetzt")
-- zweite angenommen: weiter zum Ziel
assert(G:QuickAdvance("accept", 21) == true)
assert(G.plan.steps[1].stopKey == "obj:20" and #navied == 2 and navied[2] == "obj:20")
-- fremde Quest / falsche Art: nichts aendern
assert(G:QuickAdvance("turnin", 99) == false and G:QuickAdvance("accept", 20) == false)
assert(shown == 3)
-- Haendler-Schritt ohne Handlungen bleibt stehen
G.plan = {steps = {{kind = "vendor", stopKey = "vendor", actions = {}}}}
assert(G:QuickAdvance("turnin", 10) == false and #G.plan.steps == 1)
-- ohne Plan kein Fehler
G.plan = nil
assert(G:QuickAdvance("turnin", 10) == false)
assert(G:QuickAdvance("turnin", nil) == false)

-- Einbindung: die Ereignisse rufen es
local src = assert(io.open(root .. "/ONE_Leveling/Guide.lua")):read("*a")
assert(src:find('QuickAdvance, G, "turnin"', 1, true) and src:find('QuickAdvance, G, "accept"', 1, true))
print("OK test_sofortweiter_219")
