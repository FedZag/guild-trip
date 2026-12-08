-- Nutzer 08.12.2026: „npc bei begleitquests automatisch folgen?“ – Folgen geht nicht (NPC, Laufen gesperrt);
-- stattdessen Begleiter markieren (Stern, nur freie NPCs, einmal je GUID) und Hinweis im Kasten inkl. Scheitern.
local root = arg[1] or "src"
_G.ProjectONE = {db = {}, Print = function() end}
CreateFrame = function() return {SetScript = function() end, RegisterEvent = function() end, HookScript = function() end} end
strsplit = function(sep, s)
    local out = {}
    for part in (s .. sep):gmatch("(.-)" .. sep:gsub("%-", "%%-")) do out[#out + 1] = part end
    return unpack(out)
end
GuildTripQuestDB = {q = {[435] = {11, 10, 178, 0, false, {1978}, {1950}}, [500] = {10, 8, 178, 0, false, {-5}, {7}}},
    names = {[1978] = "Todespirscher Erland"}, titles = {[435] = "Erland eskortieren", [500] = "Ohne NPC"}}
local log, tags, failed, complete = {435, 77}, {[435] = {tagID = 84}, [77] = {tagID = 1}}, {}, {}
C_QuestLog = {
    GetNumQuestLogEntries = function() return #log end,
    GetInfo = function(i) return log[i] and {questID = log[i]} end,
    GetQuestTagInfo = function(id) return tags[id] end,
    IsComplete = function(id) return complete[id] end,
    IsFailed = function(id) return failed[id] end,
}
local units, marks, raid = {}, {}, false
UnitGUID = function(u) return units[u] end
UnitIsDead = function() return false end
GetRaidTargetIndex = function(u) return marks[u] end
SetRaidTarget = function(u, i) marks[u] = i end
IsInRaid = function() return raid end
UnitIsGroupLeader = function() return false end
UnitIsGroupAssistant = function() return false end
local lev = {}
assert(loadfile(root .. "/ONE_Leveling/Planner.lua"))("ONE_Leveling", lev)
assert(loadfile(root .. "/ONE_Leveling/Hubs.lua"))("ONE_Leveling", lev)
assert(loadfile(root .. "/ONE_Leveling/Guide.lua"))("ONE_Leveling", lev)
assert(loadfile(root .. "/ONE_Leveling/Escort.lua"))("ONE_Leveling", lev)
local G, E = lev.Guide, lev.Escort

-- Erkennung: Kennzeichen 84, Begleiter = erster NPC unter den Questgebern (Objekte zaehlen nicht)
assert(E.Is(435) and not E.Is(77) and not E.Is(nil))
assert(E.Npc(435) == 1978 and E.Npc(500) == nil and E.NpcName(435) == "Todespirscher Erland")
assert(E.NpcFromGUID("Creature-0-1-2-3-1978-0000ABCD") == 1978 and E.NpcFromGUID("Player-1-0ABC") == nil)

-- Markieren: Stern auf den freien Begleiter, einmal je GUID
units.target = "Creature-0-1-2-3-1978-0000ABCD"
assert(E:Check("target") == true and marks.target == E.ICON, "Stern gesetzt")
marks.target = nil
assert(E:Check("target") == false and marks.target == nil, "weggenommen bleibt weg")
-- anderer NPC / schon markiert / Schalter aus / Schlachtzug ohne Rechte: nichts
units.mouseover = "Creature-0-1-2-3-9999-0000AAAA"
assert(E:Check("mouseover") == false)
units.mouseover, marks.mouseover = "Creature-0-1-2-3-1978-0000BBBB", 8
assert(E:Check("mouseover") == false and marks.mouseover == 8, "fremdes Zeichen bleibt")
marks.mouseover = nil
raid = true
assert(E:Check("mouseover") == false, "Schlachtzug: nur Leiter/Assistent")
raid = false
G:DB().escortMark = false
assert(E:Check("mouseover") == false, "Schalter aus")
G:DB().escortMark = nil
assert(E:On(), "Standard an")
-- geheime GUID (Forever im Kampf): nichts tun, kein Fehler
issecretvalue = function(v) return v == "Creature-0-1-2-3-1978-0000CCCC" end
units.nameplate1 = "Creature-0-1-2-3-1978-0000CCCC"
assert(E:Check("nameplate1") == false)
issecretvalue = nil

-- Hinweise im Kasten: bleiben; gescheitert = abbrechen + neu annehmen
local h = E:Hints()
assert(#h == 1 and not h[1].failed and h[1].text:find("Todespirscher Erland", 1, true), h[1] and h[1].text)
failed[435] = true E.dirty = true
h = E:Hints()
assert(h[1].failed and h[1].id == 435 and h[1].text:find("gescheitert", 1, true) and h[1].text:find("Erland eskortieren", 1, true))
units.target = "Creature-0-1-2-3-1978-0000DDDD"
assert(E:Check("target") == false, "gescheitert: nicht markieren")
failed[435] = nil complete[435] = true E.dirty = true
assert(#E:Hints() == 0, "fertig: kein Hinweis")

-- Einbindung
local function Read(p) return assert(io.open(root .. "/" .. p)):read("*a") end
assert(Read("ONE_Leveling/ONE_Leveling.toc"):find("Escort.lua\nTracker.lua", 1, true))
assert(Read("ONE_Leveling/Init.lua"):find("lev.Escort:Initialize()", 1, true))
assert(Read("ONE_Leveling/Tracker.lua"):find("lev.Escort.Hints", 1, true) and Read("ONE_Leveling/Tracker.lua"):find("G:AskAbandon({id})", 1, true))
assert(Read("ONE_Leveling/Settings.lua"):find('key = "escortMark"', 1, true))
assert(Read("ONE_Leveling/AutoQuest.lua"):find("lev.Escort.Is(id)", 1, true))
assert(Read("ONE_Leveling/Guide.lua"):find("QL.IsFailed", 1, true), "Scheitern aendert die Questlog-Signatur")
print("OK test_begleitquest_222")
