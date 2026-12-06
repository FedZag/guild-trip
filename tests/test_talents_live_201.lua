-- Offline-Test 0.9.6: Punkt im Talentfenster von WoW gesetzt (noch nicht bestaetigt) ->
-- Guild Trip liest den Baum sofort neu und schlaegt kein volles Talent mehr vor.
local root = arg[1] or "src"
local frames = {}
CreateFrame = function()
    local f = {events = {}}
    function f:RegisterEvent(e) self.events[e] = true end
    function f:SetScript(_, fn) self.onEvent = fn end
    frames[#frames + 1] = f
    return f
end
GetTime = function() return 100 end
UnitClass = function() return "Schurke", "ROGUE" end
UnitLevel = function() return 12 end
C_Spell = {GetSpellInfo = function(id) local n = ({[13732] = "Effiziente Schläge", [14162] = "Gnadenstoß"})[id]; return n and {name = n, iconID = id} end}
local nodes = {
    [1] = {spell = 13732, x = 5620, y = 2130, ranks = 1, max = 2},
    [2] = {spell = 14162, x = 5020, y = 2130, ranks = 1, max = 3},
}
local free = 1
C_ClassTalents = {GetActiveConfigID = function() return 77 end}
C_Traits = {
    GetConfigInfo = function() return {treeIDs = {5}} end,
    GetTreeNodes = function() return {1, 2} end,
    GetNodeInfo = function(_, id) local n = nodes[id]; return {entryIDs = {id * 10}, ranksPurchased = n.ranks, maxRanks = n.max,
        posX = n.x, posY = n.y, canPurchaseRank = free > 0 and n.ranks < n.max} end,
    GetEntryInfo = function(_, e) return {definitionID = e} end,
    GetDefinitionInfo = function(d) return {spellID = nodes[d / 10].spell} end,
    GetTreeCurrencyInfo = function() return {{quantity = free}} end,
}
local ONE = {db = {}}
_G.ProjectONE = ONE
local c = {}
for _, f in ipairs({"Data.lua", "Player.lua"}) do assert(loadfile(root .. "/ONE_Classes/" .. f))("ONE_Classes", c) end
local plan = {{13732, 2}, {14162, 3}}
local P = c.Player
local step = P.NextTalent(P:Read(1), plan)
assert(step[1] == 13732, "vorher: Effiziente Schlaege offen")
-- Spieler setzt den 2. Punkt im WoW-Fenster (vorgemerkt)
nodes[1].ranks, free = 2, 0
local watch
for _, f in ipairs(frames) do if f.events.TRAIT_NODE_CHANGED and f.events.TRAIT_CONFIG_UPDATED then watch = f end end
assert(watch, "Player hoert auf TRAIT_NODE_CHANGED")
watch.onEvent(watch, "TRAIT_NODE_CHANGED", 1)
local p = P:Read(1)
step = P.NextTalent(p, plan)
assert(step[1] == 14162 and p.talents[13732].ranks == 2 and p.free == 0, "nachher: Gnadenstoss, kein volles Talent")
-- Klasse-Seite zeichnet bei TRAIT_NODE_CHANGED neu
local init = io.open(root .. "/ONE_Classes/Init.lua"):read("*a")
assert(init:find('"TRAIT_NODE_CHANGED"', 1, true), "Seite hoert auf TRAIT_NODE_CHANGED")
print("OK test_talents_live_201")
