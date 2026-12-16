-- Guild Trip Quest-Fuehrung: im Dungeon (Nutzer 13.12.2026: „wenn ich einen dungeon betrete, wünsche ich mir, dass
-- die dort benötigten quests im kasten stehen … dazu hätte ich gerne eine meldung, die aufploppt, wenn ich einen
-- dungeon betrete und die vorquests nicht, bzw. nicht komplett habe“):
--   1. Kasten: im Dungeon nur dessen Quests aus deinem Questlog, mit Fortschritt; fertige mit Abgabe-NPC.
--      Die normale Fuehrung pausiert so lange und kommt beim Verlassen von selbst zurueck.
--   2. Meldung beim Betreten (einmal je Besuch): welche Dungeon-Quests dir fehlen und warum (Vorquest offen,
--      nicht angenommen). Nur Quests, die du machen kannst: Fraktion/Klasse, Stufe reicht, nicht grau, nicht erledigt.
-- Welcher Dungeon: Instanzname -> Dungeon-Katalog (wie Dungeon-Pass); Quests und Vorquests aus dem Dungeon-Modul.
local _, lev = ...
local ONE = _G.ProjectONE
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end

local I = {}
lev.Inside = I
local G = lev.Guide

I.POPUP_LINES = 8          -- so viele fehlende Quests im Fenster, Rest als (+n)
I.SEEN_SECS = 4 * 3600     -- gleicher Dungeon innerhalb dieser Zeit (z. B. /reload drin) = gleicher Besuch
I.DELAY = 3                -- Sekunden nach dem Ladebildschirm

local function Try(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b = pcall(fn, ...)
    if not ok then return nil end
    return a, b
end
local function Dungeons() return ONE.ns and ONE.ns.dungeons end
local function Who() return Try(UnitName, "player") or "?" end
local function Now() return (type(time) == "function" and time()) or 0 end

-- Schalter (Optionen › Leveln), beide Standard an
function I.On(key)
    if ONE.IsEnabled and not ONE:IsEnabled("leveling") then return false end
    local v = G:DB()[key]
    return v == nil or v == true
end

-- Welcher Dungeon? -> Liste der Katalog-Eintraege (Duesterbruch/Stratholme: mehrere Fluegel, gleicher Name), Name
function I.Detect()
    local inside, kind = Try(IsInInstance)
    if not inside or (kind ~= "party" and kind ~= "raid") then return nil end
    local dg = Dungeons()
    local E = dg and dg.Entrances
    local name = Try(GetInstanceInfo)
    if not (E and E.Match and type(name) == "string" and name ~= "") then return nil end
    local cands = E.Match(name)
    if #cands == 0 then return nil end
    return cands, name
end

local function QuestLevels(q)
    local Q = rawget(_G, "GuildTripQuestDB")
    for _, id in ipairs(q.ids or {}) do
        local e = Q and Q.q and Q.q[id]
        if type(e) == "table" and tonumber(e[1]) then return e[1], tonumber(e[2]) end
    end
    return tonumber(q.level), nil
end

-- Titel: Spiel/Questdatenbank (deutsch) vor dem Namen aus den Dungeon-Questdaten (englisch)
local function Title(M, q)
    local t = M:Title(q)
    if t == q.name and q.ids and q.ids[1] and G.Title then t = G.Title(q.ids[1]) or t end
    return t
end
function I.Title(M, q) return Title(M, q) end

local function InLogID(ids)
    for _, id in ipairs(ids or {}) do
        local idx = Try(C_QuestLog and C_QuestLog.GetLogIndexForQuestID, id)
        if type(idx) == "number" and idx > 0 then return id end
    end
    return nil
end

-- Kann der Spieler die Quest jetzt machen? (Stufe reicht, nicht grau)
function I.Doable(q, level)
    local qlvl, min = QuestLevels(q)
    if not qlvl or qlvl <= 0 then return true end
    if level < (min and min > 0 and min or qlvl - 4) then return false end
    local P = lev.Planner
    if P and P.GreyBelow and qlvl <= P.GreyBelow(level) then return false end
    return true
end

-- NPC-Name und Gebiet zu einer Knoten-Nummer
local function Place(nr)
    local Q = rawget(_G, "GuildTripQuestDB")
    if not (Q and nr) then return nil end
    local name = Q.names and Q.names[nr]
    local P = lev.Planner
    local m
    if P and P.NodePoint then m = P.NodePoint(Q, nr) end
    local zone = m and G.ZoneName and G.ZoneName(m) or nil
    if zone == "" then zone = nil end
    if name and zone then return T("%s (%s)", name, zone) end
    return name or zone
end
function I.Ender(id)
    local Q = rawget(_G, "GuildTripQuestDB")
    local e = Q and Q.q and Q.q[id]
    local nr = type(e) == "table" and type(e[7]) == "table" and e[7][1]
    return nr and Place(nr) or nil
end

-- Warum fehlt die Quest? Text fuer Meldung und Mouseover
function I.Why(M, q)
    if M:Status(q) == "locked" then
        local step = M:NextStep(q)
        if step then
            local zone = step.map and G.ZoneName and G.ZoneName(step.map) or nil
            local where = step.npc and zone and zone ~= "" and T("%s (%s)", step.npc, zone) or step.npc
            if step.turnIn then
                return where and T("Vorquest abgeben: %s bei %s", step.title, where) or T("Vorquest abgeben: %s", step.title)
            elseif step.dungeon then
                return T("Vorquest startet durch Beute: %s", step.title)
            end
            return where and T("Vorquest fehlt: %s, bei %s", step.title, where) or T("Vorquest fehlt: %s", step.title)
        end
        return T("Vorquest fehlt")
    end
    local g = G.GiverOf and G.GiverOf(q.ids[1])
    local who = g and (g.zone and g.zone ~= "" and T("%s (%s)", g.name, g.zone) or g.name) or q.giver
    return who and T("nicht angenommen, bei %s", who) or T("nicht angenommen")
end

-- Lage im Dungeon: {name, keys, have = {{id, title, complete}}, drop = {{title}}, missing = {{title, why}}, total}
function I:Info(cands, name)
    local dg = Dungeons()
    local M = dg and dg.Model
    if not (M and cands) then return nil end
    local level = M:PlayerLevel()
    local out = {name = name, keys = {}, have = {}, drop = {}, missing = {}, total = 0}
    local seen = {}
    for _, c in ipairs(cands) do
        out.keys[#out.keys + 1] = c.key
        local data = c.quests and M:QuestTable(c.quests)
        for _, q in ipairs(data and data.quests or {}) do
            local k = q.ids and q.ids[1]
            if k and not seen[k] and M:Visible(q) then
                seen[k] = true
                if not M:IsDone(q.ids) then
                    local id = InLogID(q.ids)
                    if id then
                        out.total = out.total + 1
                        out.have[#out.have + 1] = {id = id, title = G.Title and G.Title(id) or M:Title(q),
                            complete = Try(C_QuestLog and C_QuestLog.IsComplete, id) == true}
                    elseif q.dungeonDrop then
                        if I.Doable(q, level) then out.drop[#out.drop + 1] = {title = Title(M, q)} end
                    elseif I.Doable(q, level) then
                        out.total = out.total + 1
                        out.missing[#out.missing + 1] = {title = Title(M, q), why = I.Why(M, q)}
                    end
                end
            end
        end
    end
    return out
end

-- aktuelle Lage (nil = nicht in einem bekannten Dungeon oder Ansicht aus)
function I:Current()
    local cands, name = I.Detect()
    if not cands then return nil end
    local ok, info = pcall(self.Info, self, cands, name)
    return ok and info or nil
end

-- ===== Kasten =====
-- Zeilen fuer Tracker:Rows (gleiche Zeilenarten wie die Fuehrung); nil = normale Fuehrung zeigen
function I:Rows(Tr)
    if not I.On("dungeonView") then return nil end
    local info = self:Current()
    if not info then return nil end
    local preset = Tr.PresetDef()
    local rows = {}
    rows[#rows + 1] = {text = T("Dungeon: %s", info.name or "?"), kind = "zone"}
    local sub = #info.missing > 0 and T("%d von %d Dungeon-Quests im Questlog", #info.have, info.total)
        or (#info.have > 0 and T("Alle Dungeon-Quests im Questlog") or nil)
    if sub then rows[#rows + 1] = {text = sub, kind = "zoneSub"} end
    rows[#rows + 1] = {kind = "nxGap"}
    if not preset.noLabels then rows[#rows + 1] = {text = T("DUNGEON-QUESTS"), kind = "label"} end
    local tip = T("Im Dungeon zeigt der Kasten nur die Quests dieses Dungeons aus deinem Questlog. Die Quest-Führung macht danach weiter, sobald du den Dungeon verlässt. Abschalten: Optionen › Leveln.")
    if #info.have == 0 then
        rows[#rows + 1] = {text = T("Keine Quests für diesen Dungeon im Questlog."), kind = "who", block = "now", tip = tip}
    end
    for i, h in ipairs(info.have) do
        if i > 1 then rows[#rows + 1] = {kind = "nxGap", block = "now"} end
        rows[#rows + 1] = {text = Tr.Code("title") .. h.title .. "|r", kind = "now", nav = {qid = h.id}, noSkip = true, block = "now", tip = tip}
        if h.complete then
            local who = I.Ender(h.id)
            rows[#rows + 1] = {text = "|cff20ff20" .. T("fertig") .. "|r" .. (who and (" – " .. T("abgeben bei %s", who)) or ""), kind = "who", block = "now"}
        else
            for _, r in ipairs(Tr.GoalRows(h.id, "goal")) do rows[#rows + 1] = r end
        end
    end
    for _, d in ipairs(info.drop) do
        rows[#rows + 1] = {text = Tr.Code("hint") .. T("Beute startet hier: %s", d.title) .. "|r", kind = "who", block = "now",
            tip = T("Diese Quest beginnt mit einem Gegenstand, den ein Gegner hier im Dungeon fallen lässt.")}
    end
    if #info.missing > 0 then
        local lines = {}
        for i, m in ipairs(info.missing) do
            if i > 12 then lines[#lines + 1] = T("(+%d)", #info.missing - 12) break end
            lines[#lines + 1] = m.title .. ": " .. m.why
        end
        rows[#rows + 1] = {text = Tr.Code("hint") .. (#info.missing == 1 and T("Fehlt: 1 Quest") or T("Fehlt: %d Quests", #info.missing)) .. "|r",
            kind = "who", block = "now", tip = table.concat(lines, "\n") .. "\n\n" .. T("Klicken: Meldung noch einmal zeigen."),
            click = function() I:Popup(info, true) end}
    end
    return rows
end

-- ===== Meldung beim Betreten =====
function I.PopupText(info)
    local lines = {}
    lines[1] = T("%s: Dir fehlen %d von %d Dungeon-Quests.", info.name or "?", #info.missing, info.total)
    lines[2] = ""
    for i, m in ipairs(info.missing) do
        if i > I.POPUP_LINES then lines[#lines + 1] = T("(+%d)", #info.missing - I.POPUP_LINES) break end
        lines[#lines + 1] = "|cffffd100" .. m.title .. ":|r " .. m.why
    end
    if #info.have > 0 then
        local names = {}
        for _, h in ipairs(info.have) do names[#names + 1] = h.title end
        lines[#lines + 1] = ""
        lines[#lines + 1] = T("Im Questlog: %s", table.concat(names, ", "))
    end
    return table.concat(lines, "\n")
end

function I:Popup(info, force)
    if not (info and #info.missing > 0) then return false end
    if not force and not I.On("dungeonPopup") then return false end
    if type(StaticPopupDialogs) ~= "table" or not ONE.ShowPopup then return false end
    StaticPopupDialogs.GUILDTRIP_DUNGEON_MISSING = {
        text = I.PopupText(info),
        button1 = T("OK"), button2 = T("Nicht mehr zeigen"),
        OnCancel = function(_, _, reason)
            if reason ~= "clicked" then return end
            G:DB().dungeonPopup = false
            if ONE.Print then ONE:Print(T("Meldung beim Betreten eines Dungeons aus – wieder an: Optionen › Leveln.")) end
        end,
        timeout = 0, whileDead = 1, hideOnEscape = 1, preferredIndex = 3,
    }
    ONE:ShowPopup("GUILDTRIP_DUNGEON_MISSING")
    return true
end

-- Betreten/Verlassen: Meldung einmal je Besuch; drin nach /reload nicht noch einmal
function I:Check()
    local db = G:DB()
    db.insideSeen = type(db.insideSeen) == "table" and db.insideSeen or {}
    local cands, name = I.Detect()
    if not cands then db.insideSeen[Who()] = nil return nil end
    local key = cands[1].key
    local seen = db.insideSeen[Who()]
    if type(seen) == "table" and seen.key == key and Now() - (seen.t or 0) < I.SEEN_SECS then return false end
    db.insideSeen[Who()] = {key = key, t = Now()}
    local ok, info = pcall(self.Info, self, cands, name)
    return ok and self:Popup(info) or false
end

function I:Initialize()
    if self.frame or type(CreateFrame) ~= "function" then return end
    local f = CreateFrame("Frame")
    self.frame = f
    for _, e in ipairs({"PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA"}) do pcall(f.RegisterEvent, f, e) end
    f:SetScript("OnEvent", function()
        local function Go()
            pcall(I.Check, I)
            if lev.Tracker then pcall(lev.Tracker.Update, lev.Tracker, G.plan) end
        end
        if C_Timer and C_Timer.After then C_Timer.After(I.DELAY, Go) else Go() end
    end)
end
