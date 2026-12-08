-- Guild Trip Quest-Fuehrung: Begleitquests (Nutzer 08.12.2026: „npc bei begleitquests automatisch folgen?“ –
-- Folgen geht fuer NPCs nicht und Laufen per Addon sperrt das Spiel; stattdessen):
--   1. den Begleiter markieren (Stern ueber dem Kopf), sobald du ihn anklickst, mit der Maus drueberfaehrst oder
--      seine Namensplakette erscheint – nur wenn er noch kein Zeichen hat, nie ein fremdes Zeichen ueberschreiben;
--   2. Hinweis im Quest-Kasten: „bleib bei …“, und wenn die Begleitung scheitert, wo du sie neu annimmst.
-- Begleitquest erkennt das Spiel selbst (Quest-Kennzeichen 84 = Begleitung); der Begleiter ist der Questgeber
-- aus den Questdaten.
local _, lev = ...
local ONE = _G.ProjectONE
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end

local E = {}
lev.Escort = E
local G = lev.Guide

E.TAG = 84          -- Enum.QuestTag.Escort
E.ICON = 1          -- Stern
E.marked = {}       -- je Begleiter-GUID nur einmal (nimmst du das Zeichen weg, bleibt es weg)

local function Try(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b = pcall(fn, ...)
    if not ok then return nil end
    -- geheime Werte (Forever, z. B. im Kampf) gelten als unbekannt
    if type(issecretvalue) == "function" then
        local okA, sA = pcall(issecretvalue, a)
        if not okA or sA then a = nil end
        local okB, sB = pcall(issecretvalue, b)
        if not okB or sB then b = nil end
    end
    return a, b
end

-- Begleitquest? (Kennzeichen vom Spiel, auch als Tabelle {tagID = …})
function E.Is(id)
    if not id then return false end
    local tag = Try(C_QuestLog and C_QuestLog.GetQuestTagInfo, id)
    local tid = type(tag) == "table" and tag.tagID or tag
    return tid == E.TAG
end

-- Begleiter = erster NPC unter den Questgebern (Questdaten Feld 6)
function E.Npc(id)
    local d = rawget(_G, "GuildTripQuestDB")
    local q = d and d.q and d.q[id]
    for _, npc in ipairs(type(q) == "table" and type(q[6]) == "table" and q[6] or {}) do
        if type(npc) == "number" and npc > 0 then return npc end
    end
end
function E.NpcName(id)
    local npc = E.Npc(id)
    return npc and G.NodeName(npc) or nil
end

-- Begleitquests im Questlog: {{id, npc, failed}}; fertige zaehlen nicht mehr
function E.Active()
    local out = {}
    local QL = C_QuestLog
    for _, id in ipairs(G.LogIDs and G.LogIDs() or {}) do
        if E.Is(id) and not Try(QL and QL.IsComplete, id) then
            out[#out + 1] = {id = id, npc = E.Npc(id), failed = Try(QL and QL.IsFailed, id) == true}
        end
    end
    return out
end
function E:List()
    if self.dirty ~= false or not self.list then
        self.list, self.dirty = E.Active(), false
    end
    return self.list
end

function E:On()
    if ONE.IsEnabled and not ONE:IsEnabled("leveling") then return false end
    local v = G:DB().escortMark
    return v == nil or v == true      -- Standard an (harmlos, setzt nur ein Zeichen auf einen freien NPC)
end

-- NPC-Nummer aus der GUID ("Creature-0-…-NPCID-…")
function E.NpcFromGUID(guid)
    if type(guid) ~= "string" or not strsplit then return nil end
    local kind, _, _, _, _, id = strsplit("-", guid)
    if kind ~= "Creature" then return nil end
    return tonumber(id)
end

-- darfst du gerade markieren? Allein und in der Gruppe ja, im Schlachtzug nur als Leiter/Assistent
function E.MayMark()
    if Try(IsInRaid) and not (Try(UnitIsGroupLeader, "player") or Try(UnitIsGroupAssistant, "player")) then return false end
    return true
end

-- Einheit anschauen: ist es ein Begleiter einer laufenden Begleitquest ohne Zeichen? Dann Stern drauf.
function E:Check(unit)
    if not (unit and self:On()) then return false end
    local list = self:List()
    if #list == 0 then return false end
    local guid = Try(UnitGUID, unit)
    local npc = E.NpcFromGUID(guid)
    if not npc or self.marked[guid] then return false end
    local hit
    for _, e in ipairs(list) do if e.npc == npc and not e.failed then hit = e end end
    if not hit then return false end
    if Try(UnitIsDead, unit) or Try(GetRaidTargetIndex, unit) or not E.MayMark() then return false end
    if type(SetRaidTarget) ~= "function" then return false end
    self.marked[guid] = true
    pcall(SetRaidTarget, unit, E.ICON)
    return true
end

-- Hinweiszeilen fuer den Quest-Kasten: {{text, failed, id}}
function E:Hints()
    local out = {}
    for _, e in ipairs(self:List()) do
        local who = e.npc and G.NodeName(e.npc) or nil
        if e.failed then
            out[#out + 1] = {failed = true, id = e.id, text = who
                and T("Begleitung gescheitert: %s – abbrechen und bei %s neu annehmen (Klick)", G.Title(e.id), who)
                or T("Begleitung gescheitert: %s – abbrechen und neu annehmen (Klick)", G.Title(e.id))}
        else
            out[#out + 1] = {id = e.id, text = who
                and T("Begleitung: bei %s bleiben, nicht zu weit weglaufen", who)
                or T("Begleitung: beim Begleiter bleiben, nicht zu weit weglaufen")}
        end
    end
    return out
end

function E:Initialize()
    if self.frame or type(CreateFrame) ~= "function" then return end
    local f = CreateFrame("Frame")
    self.frame = f
    for _, e in ipairs({"QUEST_LOG_UPDATE", "QUEST_ACCEPTED", "QUEST_REMOVED", "PLAYER_TARGET_CHANGED",
        "UPDATE_MOUSEOVER_UNIT", "NAME_PLATE_UNIT_ADDED"}) do pcall(f.RegisterEvent, f, e) end
    f:SetScript("OnEvent", function(_, event, unit)
        if event == "QUEST_LOG_UPDATE" or event == "QUEST_ACCEPTED" or event == "QUEST_REMOVED" then
            E.dirty = true
            -- gerade angenommen: Begleiter steht meist als Ziel vor dir
            if event == "QUEST_ACCEPTED" then pcall(E.Check, E, "target") end
        elseif event == "PLAYER_TARGET_CHANGED" then pcall(E.Check, E, "target")
        elseif event == "UPDATE_MOUSEOVER_UNIT" then pcall(E.Check, E, "mouseover")
        elseif event == "NAME_PLATE_UNIT_ADDED" then pcall(E.Check, E, unit) end
    end)
end
