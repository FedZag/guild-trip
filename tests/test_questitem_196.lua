-- Offline-Test: Knopf zum Benutzen des Quest-Gegenstands im Kasten (Spieltest 05.12.2026: "da fehlt der button um
-- die peons aufzuwecken"). Daten: Feld 17 = Startgegenstand (Questie sourceItemId); Knopf nur, wenn die Quest
-- angenommen, nicht fertig, der Gegenstand in der Tasche ist und eine Benutzen-Wirkung hat.
local root = arg[1] or "src"
local function Stub() return setmetatable({}, {__index = function() return function() end end}) end
CreateFrame = function() return Stub() end
UIParent = Stub()
GetLocale = function() return "deDE" end
local ONE = {modules = {}, ns = {}, db = {}}
_G.ProjectONE = ONE
-- Daten: Faule Peons (5441) bringt den Knueppel des Vorarbeiters (16114) mit
assert(loadfile(root .. "/ONE_QuestDB/Data.lua"))("ONE_QuestDB", {})
local Q = rawget(_G, "GuildTripQuestDB")
assert(Q and Q.q[5441] and Q.q[5441][17] == 16114, "Feld 17: Faule Peons -> Knueppel 16114")
assert(Q.q[5441][14] and Q.q[5441][1] == 4, "uebrige Felder unveraendert")
local lev = {}
for _, f in ipairs({"Planner", "Guide", "Hearth", "Tracker"}) do assert(loadfile(root .. "/ONE_Leveling/" .. f .. ".lua"))("ONE_Leveling", lev) end
local Tr = lev.Tracker
local log, done, bags, spell = {[5441] = 4}, {}, {}, {[16114] = "Peon wecken"}
C_QuestLog = {GetLogIndexForQuestID = function(id) return log[id] end, IsComplete = function(id) return done[id] == true end}
C_Item = {GetItemCount = function(id) return bags[id] or 0 end, GetItemSpell = function(id) return spell[id] end}
assert(Tr.QuestItem(5441) == nil, "Gegenstand nicht in der Tasche: kein Knopf")
bags[16114] = 1
assert(Tr.QuestItem(5441) == 16114, "angenommen + in der Tasche: Knopf")
done[5441] = true
assert(Tr.QuestItem(5441) == nil, "Quest fertig: kein Knopf")
done[5441] = nil
log[5441] = nil
assert(Tr.QuestItem(5441) == nil, "nicht angenommen: kein Knopf")
log[5441] = 4
spell[16114] = nil
assert(Tr.QuestItem(5441) == nil, "ohne Benutzen-Wirkung (z. B. Brief): kein Knopf")
spell[16114] = "Peon wecken"
-- WoWs eigener Quest-Gegenstand im Questlog geht vor
GetQuestLogSpecialItemInfo = function(i) if i == 4 then return "|cffffffff|Hitem:99999::::|h[X]|h|r", 1 end end
assert(Tr.QuestItem(5441) == 99999, "Quest-Gegenstand aus dem Questlog")
GetQuestLogSpecialItemInfo = nil
-- welche Zeilen
local step = {kind = "obj", actions = {{id = 5441, kind = "obj"}}}
assert(Tr.RowItem({kind = "now", nav = {step = step}}) == 16114, "JETZT-Zeile")
assert(Tr.RowItem({kind = "obj2", nav = {step = step, qid = 5441}}) == 16114, "Questname bei mehreren Quests")
assert(Tr.RowItem({kind = "obj", nav = {step = step, qid = 5441}}) == nil, "Teilziel-Zeile ohne eigenen Knopf")
assert(Tr.RowItem({kind = "now"}) == nil, "Zeile ohne Quest")
-- im Kampf nichts anlegen/aendern, danach nachziehen
InCombatLockdown = function() return true end
Tr.items, Tr.itemsDirty = nil, nil
Tr:PlaceItems({{item = 16114, qid = 5441, y = -40}})
assert(Tr.itemsDirty and not Tr.items, "im Kampf: vormerken statt aendern")
InCombatLockdown = function() return false end
local src = io.open(root .. "/ONE_Leveling/Tracker.lua"):read("*a")
assert(src:find('"SecureActionButtonTemplate"', 1, true) and src:find('SetAttribute("type", "item")', 1, true), "Blizzard-Knopf benutzt Gegenstand")
assert(src:find("self:PlaceItems(items)", 1, true), "in Tr:Update eingehaengt")
assert(src:find('"BAG_UPDATE_DELAYED"', 1, true), "neu in der Tasche: auffrischen")
print("OK test_questitem_196")
