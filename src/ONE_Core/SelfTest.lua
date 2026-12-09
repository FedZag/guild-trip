-- Guild Trip: Selbsttest nach Spiel-Updates (Verbesserung 2, Nutzer 08.12.2026: "1, 2, 4 und 5 bitte bauen").
-- Forever aendert mit Patches manchmal Spielfunktionen (umbenannt, entfernt, fuer Addons gesperrt). Dann bricht still
-- ein Teil von Guild Trip. Beim ersten Einloggen mit einer neuen Spielversion prueft Guild Trip, ob alles da ist,
-- was es braucht, und sagt EINMAL im Chat, welche Teile betroffen sind. Der Fehlerbericht (/trip bug) nennt es immer.
-- Nur Nachsehen, ob es die Funktion gibt – nichts wird aufgerufen.
local _, ONE = ...
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end

local S = {}
ONE.SelfTest = S

-- {Bereich, {Funktionen}}; "A|B" = eins von beiden reicht (alte und neue Schreibweise)
S.CHECKS = {
    {"Quest-Führung", {"C_QuestLog.GetNumQuestLogEntries", "C_QuestLog.GetInfo", "C_QuestLog.IsQuestFlaggedCompleted",
        "C_QuestLog.GetLogIndexForQuestID", "C_QuestLog.GetQuestObjectives", "C_QuestLog.IsComplete",
        "C_QuestLog.GetTitleForQuestID", "UnitLevel", "UnitXP", "UnitXPMax"}},
    {"Quest-Automatik", {"AcceptQuest", "CompleteQuest", "GetQuestReward", "GetNumQuestChoices", "GetQuestID",
        "IsQuestCompletable", "GetNumAvailableQuests", "SelectAvailableQuest", "SelectActiveQuest"}},
    {"Begleitquests", {"SetRaidTarget", "GetRaidTargetIndex", "UnitGUID", "C_QuestLog.GetQuestTagInfo"}},
    {"Navi", {"C_Map.GetBestMapForUnit", "C_Map.GetPlayerMapPosition", "C_Map.GetMapInfo", "C_Map.GetWorldPosFromMapPos"}},
    {"Erkunden", {"GetAchievementNumCriteria", "GetAchievementCriteriaInfo"}},
    {"Gilde", {"GetGuildRosterInfo", "GetNumGuildMembers", "IsInGuild", "C_GuildInfo.GuildRoster|GuildRoster"}},
    {"Addon-Nachrichten", {"C_ChatInfo.SendAddonMessage", "C_ChatInfo.RegisterAddonMessagePrefix"}},
    {"Chat", {"ChatFrame_AddMessageEventFilter|ChatFrameUtil.AddMessageEventFilter"}},
    {"Gegenstände", {"C_Item.GetItemInfo|GetItemInfo", "C_Item.GetItemInfoInstant|GetItemInfoInstant",
        "C_Container.GetContainerNumSlots|GetContainerNumSlots", "C_Container.GetContainerItemInfo|GetContainerItemInfo"}},
    {"Zeitgeber", {"C_Timer.After", "C_Timer.NewTicker"}},
}
-- Spielmeldungen, die Guild Trip liest (Vorlagen des Spiels, GameMessages.lua): fehlt eine, faellt nur dieser
-- eine Hinweis weg. Die Liste fuellt GameMessages selbst.
S.MESSAGES = {}

-- "C_Map.GetMapInfo" -> Funktion oder nil (rawget: keine Fehler bei fehlenden Tabellen)
function S.Lookup(path)
    local t = _G
    for part in path:gmatch("[^%.]+") do
        if type(t) ~= "table" then return nil end
        t = rawget(t, part)
    end
    return t
end
local function Has(path)
    for alt in path:gmatch("[^|]+") do
        if type(S.Lookup(alt)) == "function" then return true end
    end
    return false
end

-- {{area, name}, …} was fehlt
function S.Missing()
    local out = {}
    for _, c in ipairs(S.CHECKS) do
        for _, path in ipairs(c[2]) do
            if not Has(path) then out[#out + 1] = {c[1], path} end
        end
    end
    for _, name in ipairs(S.MESSAGES) do
        if type(rawget(_G, name)) ~= "string" then out[#out + 1] = {"Spielmeldungen", name} end
    end
    return out
end

-- betroffene Bereiche, uebersetzt, in Reihenfolge
function S.Areas(missing)
    local seen, out = {}, {}
    for _, m in ipairs(missing or {}) do
        if not seen[m[1]] then seen[m[1]] = true out[#out + 1] = T(m[1]) end
    end
    return out
end

function S.Build()
    local ok, version, build = pcall(rawget(_G, "GetBuildInfo") or error)
    if not ok then return "?" end
    return tostring(version or "?") .. "." .. tostring(build or "?")
end

-- Zeile fuer den Fehlerbericht
function S:ReportLine()
    local missing = S.Missing()
    if #missing == 0 then return "Self-test: OK (" .. S.Build() .. ")" end
    local names = {}
    for _, m in ipairs(missing) do names[#names + 1] = m[2] end
    return ("Self-test (%s): missing %s"):format(S.Build(), table.concat(names, ", "))
end

-- beim Einloggen: neue Spielversion? dann pruefen und einmal Bescheid sagen. Gemeldet wird nur, was SEIT DER
-- LETZTEN Spielversion fehlt (db.selfTestMissing): gab es eine Funktion in Forever nie, ist das kein Patch-Schaden.
function S:Run()
    local db = ONE.db
    if not db then return nil end
    local build = S.Build()
    local before = db.selfTestBuild
    local missing = S.Missing()
    self.missing = missing
    if before == build then return {} end
    local known = type(db.selfTestMissing) == "table" and db.selfTestMissing or {}
    local now, fresh = {}, {}
    for _, m in ipairs(missing) do
        now[m[2]] = true
        if not known[m[2]] then fresh[#fresh + 1] = m end
    end
    db.selfTestBuild, db.selfTestMissing = build, now
    if not before then return {} end   -- erstes Einloggen mit Guild Trip: Ausgangsstand merken, still
    local all = missing
    missing = fresh
    if #missing > 0 then
        if ONE.Print then
            ONE:Print(T("Spiel-Update erkannt: %d Spielfunktionen fehlen, betroffen: %s. Bitte mit /trip bug melden.",
                #missing, table.concat(S.Areas(missing), ", ")))
        end
    elseif #all == 0 and ONE.Print then
        ONE:Print(T("Spiel-Update erkannt – Guild Trip hat sich geprüft: alles da."))
    end
    return missing
end

function S:Initialize()
    pcall(self.Run, self)
end
