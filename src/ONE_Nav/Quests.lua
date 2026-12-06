-- Guild Trip: Quest-Seite (0.6.4, Etappe 1 von "Quests wie Questie").
-- Daten kommen nur aus dem Spiel selbst (keine fremden Datenbanken):
--  * Questlog: C_QuestLog.GetInfo / GetQuestLogTitle
--  * Ziele + Fortschritt: C_QuestLog.GetQuestObjectives
--  * Ort je Quest: C_QuestLog.GetQuestsOnMap(mapID) – liefert fuer jede Log-Quest
--    einen Punkt (Zielgebiet, Abgabe wenn fertig, sonst Rand Richtung Zielzone).
--    Fuer Quests ausserhalb der aktuellen Zone werden die Zonen des Kontinents
--    abgefragt; ein Punkt am Zonenrand zaehlt weniger als einer mitten in der Zone.
--  * Gilden-Abgleich (QuestShare.lua): wer in der Gilde dieselbe Quest hat;
--    deren Orte fuellen Luecken, wenn das Spiel uns keinen liefert.
-- Spaeter: Elite-Gruppensuche, Symbole auf der Karte, gesammelte Questgeber.
local _, nav = ...
local ONE = _G.ProjectONE
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end

local Q = {cache = {}, cacheAt = 0}
nav.Quests = Q

local function Try(fn, ...)
    if type(fn) ~= "function" then return nil end
    -- alle Rueckgabewerte durchreichen (nicht nur die ersten paar: online ist bei GetGuildRosterInfo der 9.)
    local r = {pcall(fn, ...)}
    if r[1] then return unpack(r, 2, math.max(2, table.maxn(r))) end return nil
end

-- Alle Quests im Log (ohne Ueberschriften)
function Q:Log()
    local list, CQ = {}, C_QuestLog
    if CQ and CQ.GetNumQuestLogEntries and CQ.GetInfo then
        for i = 1, Try(CQ.GetNumQuestLogEntries) or 0 do
            local info = Try(CQ.GetInfo, i)
            if type(info) == "table" and not info.isHeader and not info.isHidden and info.questID then
                list[#list + 1] = {id = info.questID, title = info.title or T("Quest wird geladen …"), level = info.level or 0,
                    complete = info.isComplete == 1 or info.isComplete == true, group = info.suggestedGroup or 0}
            end
        end
    elseif GetNumQuestLogEntries and GetQuestLogTitle then
        for i = 1, Try(GetNumQuestLogEntries) or 0 do
            local title, level, group, isHeader, _, complete, _, questID = Try(GetQuestLogTitle, i)
            if title and not isHeader and questID then
                list[#list + 1] = {id = questID, title = title, level = level or 0, complete = complete == 1, group = group or 0}
            end
        end
    end
    for _, q in ipairs(list) do
        q.objectives = Try(CQ and CQ.GetQuestObjectives, q.id) or {}
        local tag = Try(CQ and CQ.GetQuestTagInfo, q.id)
        q.tag = type(tag) == "table" and tag.tagName or nil
        q.elite = (q.group or 0) > 1 or (type(tag) == "table" and (tag.isElite or tag.tagID == 1 or tag.tagID == 81)) or false
    end
    table.sort(list, function(a, b)
        if a.complete ~= b.complete then return a.complete end
        if a.level ~= b.level then return a.level < b.level end
        return a.title < b.title
    end)
    return list
end

-- Kurzer Fortschritt: erstes unerledigtes Ziel, sonst "fertig"
function Q:Progress(q)
    if q.complete then return T("fertig – abgeben") end
    for _, o in ipairs(q.objectives or {}) do
        if not o.finished then
            local text = o.text or ""
            if text:match("^%s*:") or text == "" then text = ("%d/%d"):format(o.numFulfilled or 0, o.numRequired or 0) end
            return text
        end
    end
    return ""
end

-- Zonen, die nach Quest-Orten abgefragt werden: aktuelle Zone zuerst, dann alle
-- Zonen des Kontinents
local function Zones()
    local here = Try(C_Map and C_Map.GetBestMapForUnit, "player")
    local list, seen = {}, {}
    local function Add(id) if id and not seen[id] then seen[id] = true list[#list + 1] = id end end
    Add(here)
    local info = here and Try(C_Map.GetMapInfo, here)
    local continent = here
    while info and info.parentMapID and info.parentMapID > 0 and info.mapType and Enum and Enum.UIMapType
        and info.mapType > Enum.UIMapType.Continent do
        continent = info.parentMapID
        info = Try(C_Map.GetMapInfo, continent)
    end
    local zoneType = Enum and Enum.UIMapType and Enum.UIMapType.Zone
    local children = continent and Try(C_Map.GetMapChildrenInfo, continent, zoneType, true)
    for _, child in ipairs(type(children) == "table" and children or {}) do Add(child.mapID) end
    -- danach die anderen Kontinente (Quest liegt z. B. in den Oestlichen Koenigreichen)
    local world = continent and Try(C_Map.GetMapInfo, continent)
    local worldID = world and world.parentMapID or 947
    local continents = Try(C_Map.GetMapChildrenInfo, worldID, Enum and Enum.UIMapType and Enum.UIMapType.Continent)
    for _, c in ipairs(type(continents) == "table" and continents or {}) do
        if c.mapID ~= continent then
            local zones = Try(C_Map.GetMapChildrenInfo, c.mapID, zoneType, true)
            for _, z in ipairs(type(zones) == "table" and zones or {}) do Add(z.mapID) end
        end
    end
    return list, here
end

-- Orte aller Log-Quests (Ergebnis 5 Sekunden zwischengespeichert)
function Q:Locations()
    local now = type(GetTime) == "function" and GetTime() or 0
    -- Zwischenspeicher: Quest-Ereignisse kommen im Kampf sehr oft (jeder Kill). Neu
    -- gesucht wird hoechstens alle 3 s, ohne Aenderung erst nach 30 s.
    local age = now - self.cacheAt
    if next(self.cache) and age >= 0 and (age < 3 or (age < 30 and not self.dirty)) then return self.cache end
    self.dirty = false
    -- Welche Quests brauchen noch einen Ort? Sobald alle einen Punkt mitten in einer
    -- Zone haben, hoert die Suche auf (sonst ~100 Zonen je Durchlauf).
    local open, missing = {}, 0
    for _, q in ipairs(self:Log()) do if not open[q.id] then open[q.id] = true missing = missing + 1 end end
    local best = {}
    local zones, here = Zones()
    for _, mapID in ipairs(zones) do
        if missing <= 0 then break end
        local list = Try(C_QuestLog and C_QuestLog.GetQuestsOnMap, mapID)
        for _, p in ipairs(type(list) == "table" and list or {}) do
            if p.questID and p.x and p.y then
                -- Punkte am Zonenrand sind meist nur "Richtung andere Zone"
                local edge = math.min(p.x, p.y, 1 - p.x, 1 - p.y) < .06
                local score = (edge and 1 or 3) + (mapID == here and .5 or 0)
                local old = best[p.questID]
                if not old or score > old.score then
                    best[p.questID] = {mapID = mapID, x = p.x, y = p.y, score = score, edge = edge}
                    if not edge and open[p.questID] and (not old or old.edge) then missing = missing - 1 end
                end
            end
        end
    end
    self.cache, self.cacheAt = best, now
    return best
end

function Q:ZoneName(mapID)
    local info = mapID and Try(C_Map and C_Map.GetMapInfo, mapID)
    return type(info) == "table" and info.name or ""
end

-- Eigener Ort, sonst der eines Gildenmitglieds mit derselben Quest
function Q:Where(q)
    local loc = self:Locations()[q.id]
    if loc then return loc end
    local shared = nav.QuestShare and nav.QuestShare:Location(q.id) or nil
    if shared then return shared end
    -- Questdatenbank (QuestieDB Forever): Ziel bzw. Abgabe
    if nav.QuestDB and nav.QuestDB:Available() then
        local here = nav.Travel and nav.Travel.PlayerMapPosition and nav.Travel.PlayerMapPosition()
        return nav.QuestDB:Location(q, here)
    end
end

function Q:Navi(q)
    local loc = self:Where(q)
    local navi = ONE.modules and ONE.modules.nav
    if not loc then ONE:Print(T("Für „%s“ kennt das Spiel gerade keinen Ort.", q.title)) return false end
    if navi and navi.PointTo then return navi:PointTo(q.title, loc.mapID, loc.x, loc.y, {arrive = q.complete and "turnin" or "obj"}) end
end

-- Gruppe fuer eine Elite-Quest suchen: Gesuch an die Gilde (nur Mitglieder mit
-- derselben Quest bekommen einen Hinweis im Chat + "!"), dann Gruppen-Ansicht
function Q:FindGroup(q)
    local dungeons = ONE.modules and ONE.modules.dungeons
    if not (dungeons and dungeons.PostQuestAd) then return false end
    if not (dungeons.MyQuestAd and dungeons:MyQuestAd() == q.id) then
        local size = (q.group or 0) > 1 and q.group or 5
        if not dungeons:PostQuestAd(q.id, q.title, size) then return false end
        local _, n = "", 0
        if nav.QuestShare then _, n = nav.QuestShare:HoldersText(q.id) end
        ONE:Print(n > 0 and T("Gesuch für „%s“ aufgegeben – %d aus der Gilde haben die Quest auch.", q.title, n)
            or T("Gesuch für „%s“ aufgegeben.", q.title))
    end
    if ONE.UI.OpenLink then ONE.UI:OpenLink("groups") end
    return true
end

-- ===== Seite =====
-- Textfarbe aus der Farbrolle (text/soft/accent) fuer Listenzellen, die je Zeile neu befuellt werden
local function RoleColor(fs, role)
    local Th = ONE.Themes
    if not (fs and fs.SetTextColor and Th and Th.Current) then return end
    local p = Th:Current()
    local c = (ONE.Kit and ONE.Kit.TextColor and ONE.Kit:TextColor(p, role)) or p[role] or p.text
    if c then fs:SetTextColor(c[1], c[2], c[3]) end
end
local ELITE_COLOR = "|cffff8040"

-- Aufteilung (06.12.2026, Gestaltungsregeln): Liste links, Detail-Karte rechts, gleiche Oberkante,
-- beide bis zum unteren Rand. Im Detail stehen Titel, Ziele, Hinweis und Gildenblock UNTEREINANDER
-- (jeder Text haengt an der Unterkante des vorigen), umgebrochene Ziele schieben den Rest nach unten.
Q.LAYOUT = {leftW = 392, rowH = 24, maxObjectives = 8, bottomH = 42}

-- embedded = true oder {top = y}: als Ansicht "Questlog" im Reiter "Leveln" (ONE_Leveling) – ohne eigene
-- Kopfzeile, Inhalt ab y = 0 der Box (bzw. top) und in voller Box-Hoehe
function Q:Build(panel, embedded)
    local Kit = ONE.Kit
    local LAY = Q.LAYOUT
    local W, H = ONE.UI.Layout.width, ONE.Geometry.tokens.contentHeight
    local GAP, PAD = Kit.page.gap, Kit.card.pad
    local top, height
    if embedded then
        top = type(embedded) == "table" and type(embedded.top) == "number" and math.abs(embedded.top) or 0
        height = H - top
    else
        ONE.Widgets:PageHeader(panel, T("Quests"), T("Deine Quests mit Fortschritt – „Navi“ zeigt die Richtung zum Ziel."), W)
        -- mit Symbolleiste: Titel steht in der Kopfzeile, die Seite ist angehoben -> Inhalt ab -lift
        local lift = panel.__oneLifted
        if lift then top, height = lift, H else top, height = 62, H - 62 end
    end
    Q.layoutTop, Q.layoutHeight = top, height
    local leftW = LAY.leftW
    local rightX, rightW = leftW + GAP, W - leftW - GAP
    local state = {}
    local list = Kit:List(panel, {x = 0, y = -top, width = leftW, height = height, rowHeight = LAY.rowH,
        columns = {
            -- Titel einzeilig (enger + voller Text im Tooltip); Elite steht als "+" bei der Stufe
            {key = "title", title = "QUEST", width = leftW - 24 - 6 - (40 + 8) - (56 + 8) - (40 + 8), indent = 4},
            {key = "level", title = "STUFE", width = 40, align = "CENTER"},
            {key = "xp", title = "EP", width = 56, align = "RIGHT"},
            {key = "guild", title = "GILDE", width = 40, align = "CENTER"},
        },
        render = function(row, q, cells)
            cells.title:SetText(q.title)
            if q.complete then cells.title:SetTextColor(.4, 1, .4) else RoleColor(cells.title, "accent") end
            cells.level:SetText(q.level > 0 and (q.level .. (q.elite and "+" or "")) or (q.elite and "+" or ""))
            if q.elite then cells.level:SetTextColor(1, .5, .25) else RoleColor(cells.level, "text") end
            -- EP fuer diese Quest auf deiner Stufe (~ = geschaetzt), gedaempft wenn kaum noch etwas
            local xpText, xp
            if nav.QuestLevels then xpText, xp = nav.QuestLevels.XPText(q.id) end
            cells.xp:SetText(xpText and (xpText:gsub(" [EX]P$", "")) or "")
            local maxFn = rawget(_G, "UnitXPMax")
            local maxXP = type(maxFn) == "function" and tonumber((maxFn("player"))) or 0
            if xp and maxXP > 0 and xp < maxXP * .02 then RoleColor(cells.xp, "soft") else cells.xp:SetTextColor(.55, .9, .55) end
            local n = nav.QuestShare and #nav.QuestShare:Holders(q.id) or 0
            cells.guild:SetText(n > 0 and n or "")
            RoleColor(cells.guild, "text")
            if not row.selection then row.selection = Kit:Selection(row) end
            row.selection:Set(state.q and state.q.id == q.id)
        end,
        onClick = function(_, q) state.q = q ONE.UI:Refresh() end,
        onEnter = function(row, q)
            if not GameTooltip then return end
            GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
            GameTooltip:SetText(q.title)
            if q.level > 0 then GameTooltip:AddLine(T("Stufe %d", q.level), 1, 1, 1) end
            if q.elite then GameTooltip:AddLine(T("(Elite)") .. " – " .. T("am besten mit Gruppe"), 1, .5, .25) end
            local QL = nav.QuestLevels
            local xpText = QL and QL.XPText(q.id, true)
            if xpText then
                GameTooltip:AddLine(T("Belohnung: %s", xpText), .55, .9, .55)
                if xpText:sub(1, 1) == "~" then GameTooltip:AddLine(T("~ = geschätzt aus der Questdatenbank"), .7, .7, .7, true) end
            end
            GameTooltip:Show()
        end,
    })
    Q.list = list
    local empty = ONE.Widgets:EmptyState(panel, {x = 12, y = -top - 30, width = leftW - 24, height = 110,
        parentWidth = W, parentHeight = top + height}, "Dein Questlog ist leer.", "")

    -- rechts: Details der gewaehlten Quest (Karte ohne Titel, Inhalt ab Innenrand)
    local card = Kit:Card(panel, rightX, -top, rightW, height)
    Q.card = card
    local inner = card.inner.width
    local title = Kit:Text(card, "", "heading", "accent", PAD, card.bodyY, inner, "wrap", 2)
    local where = Kit:Text(card, "", "small", "soft", PAD, 0, inner, "wrap", 2)
    local goalHead, goalRule = Kit:Section(card, "ZIELE", PAD, 0, inner)
    local lines = {}
    for i = 1, LAY.maxObjectives do lines[i] = Kit:Text(card, "", "body", "text", PAD, 0, inner, "wrap", 2) end
    local hint = Kit:Text(card, "", "small", "soft", PAD, 0, inner, "wrap", 2)
    local guildHead, guildRule = Kit:Section(card, "IN DER GILDE", PAD, 0, inner)
    local guildText = Kit:Text(card, "", "small", "text", PAD, 0, inner, "wrap", 3)
    -- kleiner Navi-Pfeil (wie ueberall), Ziel im Tooltip
    local go = ONE.Widgets:NaviArrow(card, 22, "BOTTOMLEFT", PAD, 16, function() if state.q then Q:Navi(state.q) end end,
        function(self)
            if not state.q then return nil end
            if self.IsEnabled and not self:IsEnabled() then return T("Navi zur Quest"), T("Für diese Quest kennt Guild Trip noch keinen Ort.") end
            return T("Navi zur Quest"), state.q.title
        end)
    -- Elite-/Gruppenquest: Gesuch im Gruppenfinder (Reiter Dungeons › Gruppen)
    local group = ONE.Widgets:Button(card, T("Gruppe suchen"), 140, 26, "BOTTOMLEFT", PAD + 34, 14, function()
        if state.q then Q:FindGroup(state.q) end
    end)

    -- Untereinander haengen: {fs, gap, rule} – Abschnitte (rule) tragen den naechsten Text an ihrer Linie
    local function Height(fs)
        local h = fs.GetStringHeight and fs:GetStringHeight()
        return type(h) == "number" and h or 0
    end
    local function Chain(items)
        local prev, used = nil, -card.bodyY
        for _, it in ipairs(items) do
            local fs = it[1]
            if prev then
                fs:ClearAllPoints()
                fs:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", 0, -it[2])
                used = used + it[2]
            end
            if it[3] then
                it[3]:ClearAllPoints()
                it[3]:SetPoint("TOPLEFT", fs, "TOPLEFT", 0, -21)
                prev, used = it[3], used + 22
            else
                prev, used = fs, used + Height(fs)
            end
        end
        return used
    end
    Q.Chain = Chain

    return function()
        local log = self:Log()
        local locs = self:Locations()
        list:SetItems(log)
        if #log == 0 then empty:Show() else empty:Hide() end
        -- Auswahl halten (nach Quest-ID), sonst erste Quest
        local pick
        for _, q in ipairs(log) do if state.q and q.id == state.q.id then pick = q end end
        state.q = pick or log[1]
        local q = state.q
        if not q then
            card:Hide() return
        end
        card:Show()
        title:SetText(q.title .. (q.elite and ("  " .. ELITE_COLOR .. T("(Elite)") .. "|r") or ""))
        local loc = locs[q.id] or (nav.QuestShare and nav.QuestShare:Location(q.id))
        local xpText = nav.QuestLevels and nav.QuestLevels.XPText(q.id, true)
        where:SetText(T("Stufe %d", q.level) .. (xpText and ("  ·  " .. xpText) or "") .. (q.tag and ("  ·  " .. q.tag) or "") ..
            (loc and ("  ·  " .. self:ZoneName(loc.mapID) .. (loc.edge and T(" (Richtung)") or "")) or ""))
        local i = 0
        if q.complete then i = 1 lines[1]:SetText("|cff66ff66" .. T("Erledigt – zurück zum Questgeber.") .. "|r") end
        for _, o in ipairs(q.objectives or {}) do
            if i < #lines then
                i = i + 1
                local text = o.text or ""
                if text:match("^%s*:") or text == "" then text = T("Ziel") .. ": " .. ("%d/%d"):format(o.numFulfilled or 0, o.numRequired or 0) end
                lines[i]:SetText((o.finished and "|TInterface\\RaidFrame\\ReadyCheck-Ready:12:12|t  " or "•  ") .. text)
            end
        end
        for k = 1, #lines do
            if k > i then lines[k]:SetText("") lines[k]:Hide() else lines[k]:Show() end
        end
        hint:SetText(loc and (loc.from and T("Ort von %s (Gilde).", loc.from) or "")
            or T("Für diese Quest liefert das Spiel gerade keinen Ort – zum Beispiel, wenn sie auf einem anderen Kontinent liegt."))
        local QS = nav.QuestShare
        local who, n = "", 0
        if QS then who, n = QS:HoldersText(q.id) end
        guildHead:SetText(n > 0 and T("IN DER GILDE (%d)", n) or T("IN DER GILDE"))
        if n > 0 then guildText:SetText(who)
        elseif QS and not QS:IsSharing() then guildText:SetText(T("Niemand bekannt. Tipp: „Quests teilen“ in Optionen › Teilen einschalten – dann seht ihr gegenseitig, wer dieselbe Quest hat."))
        else guildText:SetText(T("Gerade hat niemand mit Guild Trip diese Quest.")) end
        if guildText.SetMaxLines then guildText:SetMaxLines(3) end
        -- Reihenfolge: Titel, Ort/Stufe, ZIELE, Ziele, Hinweis, IN DER GILDE, Gildentext
        local showGoals = i > 0
        local showHint = (hint:GetText() or "") ~= ""
        local function Items(withHint, withGuild)
            local items = {{title}, {where, 4}}
            if showGoals then
                items[#items + 1] = {goalHead, 12, goalRule}
                for k = 1, i do items[#items + 1] = {lines[k], k == 1 and 8 or 4} end
            end
            if withHint then items[#items + 1] = {hint, 8} end
            if withGuild then
                items[#items + 1] = {guildHead, 12, guildRule}
                items[#items + 1] = {guildText, 8}
            end
            return items
        end
        -- Platz bis zu den Knoepfen unten: reicht er nicht, faellt zuerst der Hinweis, dann werden
        -- die Gildenzeilen knapper, zuletzt entfaellt der Gildenblock (nie ueberlappen)
        local room = height - LAY.bottomH - 8
        local withHint, withGuild = showHint, true
        local used = Chain(Items(withHint, withGuild))
        if used > room and withHint then withHint = false used = Chain(Items(withHint, withGuild)) end
        if used > room and guildText.SetMaxLines then guildText:SetMaxLines(1) used = Chain(Items(withHint, withGuild)) end
        if used > room then withGuild = false used = Chain(Items(withHint, withGuild)) end
        Q.detailUsed, Q.detailRoom = used, room
        if showGoals then goalHead:Show() goalRule:Show() else goalHead:Hide() goalRule:Hide() end
        if withHint then hint:Show() else hint:Hide() end
        if withGuild then guildHead:Show() guildRule:Show() guildText:Show() else guildHead:Hide() guildRule:Hide() guildText:Hide() end
        if loc then go:Enable() else go:Disable() end
        local dungeons = ONE.modules and ONE.modules.dungeons
        if q.elite and dungeons and dungeons.PostQuestAd and ONE:IsEnabled("dungeons") then
            group:Show()
            group:SetText(dungeons.MyQuestAd and dungeons:MyQuestAd() == q.id and T("Gesuch ansehen") or T("Gruppe suchen"))
        else
            group:Hide()
        end
    end
end

-- Wird die Quest-Fuehrung (ONE_Leveling) fuer diesen Charakter noch geladen und ist sie an?
function Q.LevelingComing()
    if ONE.IsEnabled and not ONE:IsEnabled("leveling") then return false end
    local who = type(UnitName) == "function" and UnitName("player") or nil
    local C = rawget(_G, "C_AddOns")
    local ok, state
    if C and C.GetAddOnEnableState then ok, state = pcall(C.GetAddOnEnableState, "ONE_Leveling", who)
    elseif type(rawget(_G, "GetAddOnEnableState")) == "function" then ok, state = pcall(GetAddOnEnableState, who, "ONE_Leveling") end
    if not ok then return false end
    if type(state) == "boolean" then return state end
    return type(state) == "number" and state > 0
end

function Q:Register()
    if not (ONE.UI and ONE.UI.AddTab and ONE.Kit) then return false end
    -- Seite bei Quest-Aenderungen auffrischen (nur wenn sie offen ist)
    local f = CreateFrame("Frame")
    for _, e in ipairs({"QUEST_LOG_UPDATE", "QUEST_ACCEPTED", "QUEST_REMOVED", "ZONE_CHANGED_NEW_AREA"}) do pcall(f.RegisterEvent, f, e) end
    local last = 0
    f:SetScript("OnEvent", function()
        Q.dirty = true
        Q.Changed()
    end)
    if nav.QuestShare then nav.QuestShare.onChange = function() Q.Changed() end end
    function Q.Changed()
        local now = type(GetTime) == "function" and GetTime() or 0
        if now - last < 1 then return end
        last = now
        local tab = ONE.UI.activeTab
        if ONE.UI.frame and ONE.UI.frame:IsShown() and (tab == "quests" or tab == "leveling") then ONE.UI:Refresh() end
    end
    -- Quest-Fuehrung an: der Questlog ist dort eine Ansicht (Reiter "Leveln"), kein eigener Reiter
    -- Das Navi kann VOR der Fuehrung laden (Spieltest 18.11.2026: "Quests" statt "Leveln", danach war
    -- kein Platz mehr fuer den Reiter). Darum auch fragen, ob ONE_Leveling noch geladen wird.
    local lev = ONE.modules and ONE.modules.leveling
    if lev and lev.OwnsQuestTab and lev:OwnsQuestTab() then return true end
    if not lev and Q.LevelingComing() then return true end
    return ONE.UI:AddTab("quests", T("Quests"), function(panel) return self:Build(panel) end)
end
