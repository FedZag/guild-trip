-- Guild Trip Gilde: Bankrechte-Übersicht (13.12.2026).
-- Blizzard zeigt die Rechte der Gildenbank immer nur für EINEN Rang und ein Fach nach dem
-- anderen. Diese Seite zeigt alle Ränge und alle Fächer als eine Tabelle.
--
-- Nur lesen, nie ändern: geändert wird weiter im Blizzard-Fenster (Gildenverwaltung).
-- Freie Abfragen: GetNumGuildBankTabs, GetGuildBankTabInfo, GuildControlGetNumRanks/-GetRankName,
-- C_GuildInfo.GuildControlGetRankFlags(rang), GetGuildBankTabPermissions, GetGuildBankWithdrawGoldLimit.
-- Die Fachdaten kennt das Spiel erst, wenn die Gildenbank einmal geöffnet war; deshalb wird
-- beim Öffnen gelesen und gespeichert (je Gilde).
--
-- GESPERRT: GuildControlSetRank („Rang zum Bearbeiten wählen“) darf seit Patch 7.3 nur Blizzards
-- eigene Oberfläche aufrufen – vom Addon aus kommt „ONE_Guild wurde geblockt“ (Spieltest 13.12.2026).
-- GetGuildBankTabPermissions/-WithdrawGoldLimit liefern aber nur den GEWÄHLTEN Rang. Deshalb lesen
-- wir still mit: hooksecurefunc auf GuildControlSetRank – immer wenn Blizzards Gildenverwaltung
-- einen Rang anzeigt (auch nach jeder Änderung), merken wir uns seine Rechte. Ränge, die dort
-- noch nie angezeigt wurden, stehen mit „?“ in der Tabelle.
local _, guild = ...
local ONE = _G.ProjectONE
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end

local B = {}
guild.BankRights = B

local function G(name) return rawget(_G, name) end
local function Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local r = {pcall(fn, ...)}
    if r[1] then return unpack(r, 2, math.max(2, table.maxn(r))) end return nil
end
local function Num(v) v = tonumber(v) return v end

-- Ab hier „beliebig viel“ (Gildenmeister liefert -1; sehr große Zahlen ebenso)
local UNLIMITED_STACKS, UNLIMITED_GOLD = 1000, 200000
B.MAX_TABS = 8

-- ===== Speicher =====
function B:Store()
    if not ONE.db then return {} end
    ONE.db.guildBankRights = type(ONE.db.guildBankRights) == "table" and ONE.db.guildBankRights or {}
    return ONE.db.guildBankRights
end

function B:GuildKey()
    if not (G("IsInGuild") and Call(G("IsInGuild"))) then return nil end
    local name, _, _, realm = Call(G("GetGuildInfo"), "player")
    if type(name) ~= "string" or name == "" then return nil end
    if type(realm) ~= "string" or realm == "" then realm = Call(G("GetRealmName")) or "" end
    return name .. "@" .. realm
end

function B:Record(create)
    local key = self:GuildKey()
    if not key then return nil end
    local store = self:Store()
    if create and type(store[key]) ~= "table" then store[key] = {} end
    return store[key]
end

local function Now()
    return tonumber(Call(G("GetServerTime"))) or tonumber(Call(G("time"))) or (os and os.time and os.time()) or 0
end

-- ===== Lesen =====
function B:BankEnabled()
    local gb = G("C_GuildBank")
    if type(gb) == "table" and type(gb.IsGuildBankEnabled) == "function" then
        local on = Call(gb.IsGuildBankEnabled)
        if on == false then return false end
    end
    return true
end

local function Tabs()
    local n = Num(Call(G("GetNumGuildBankTabs"))) or 0
    return math.max(0, math.min(n, B.MAX_TABS))
end

-- Rangflaggen (Blizzard GuildControlUI): 15 = Reparieren mit Gildengold, 16 = Gold abheben
local function RankFlags(rank)
    local gi = G("C_GuildInfo")
    local fn = type(gi) == "table" and gi.GuildControlGetRankFlags or G("GuildControlGetRankFlags")
    local flags = Call(fn, rank)
    if type(flags) ~= "table" then return nil, nil end
    return flags[15] and true or false, flags[16] and true or false
end

-- Eigene Rechte (jedes Mitglied): aus GetGuildBankTabInfo
function B:ReadOwn(numTabs)
    local _, rankName, rankIndex = Call(G("GetGuildInfo"), "player")
    local own = {rank = type(rankName) == "string" and rankName or "", order = (tonumber(rankIndex) or 0) + 1, tabs = {}}
    for i = 1, numTabs do
        local _, _, view, deposit, stacks = Call(G("GetGuildBankTabInfo"), i)
        own.tabs[i] = {v = view and true or false, d = deposit and true or false, n = Num(stacks) or 0}
    end
    own.repair = Call(G("CanGuildBankRepair")) and true or false
    own.withdraw = Call(G("CanWithdrawGuildBankMoney")) and true or false
    return own
end

-- Namen und Gold-Häkchen aller Ränge (nur Gildenmeister – nur er bekommt die Rechte aller Ränge).
-- GuildControlGetRankFlags nimmt den Rang als Argument, braucht also kein GuildControlSetRank.
function B:ReadRanks()
    if not Call(G("IsGuildLeader")) then return nil end
    local numRanks = Num(Call(G("GuildControlGetNumRanks"))) or 0
    if numRanks < 1 then return nil end
    local ranks = {}
    for r = 1, math.min(numRanks, 10) do
        local name = Call(G("GuildControlGetRankName"), r)
        local row = {name = type(name) == "string" and name or T("Rang %d", r), order = r}
        if r == 1 then row.leader = true else row.repair, row.withdraw = RankFlags(r) end
        ranks[#ranks + 1] = row
    end
    return ranks
end

-- Blizzards Gildenverwaltung hat gerade Rang „rank“ gewählt (Nachlauf von GuildControlSetRank):
-- jetzt gelten Fachrechte und Gold-Limit für genau diesen Rang.
function B:OnRankSelected(rank)
    self.hookCalls, self.lastRank = (self.hookCalls or 0) + 1, rank
    rank = tonumber(rank)
    if not rank or rank < 2 or not Call(G("IsGuildLeader")) then return end
    local rec = self:Record(true)
    if not rec then return end
    rec.seen = type(rec.seen) == "table" and rec.seen or {}
    local old = rec.seen[rank]
    local name = Call(G("GuildControlGetRankName"), rank)
    local entry = {name = type(name) == "string" and name or "", t = Now(),
        gold = Num(Call(G("GetGuildBankWithdrawGoldLimit")))}
    local numTabs = Tabs()
    if numTabs > 0 then
        entry.tabs = {}
        for i = 1, numTabs do
            local view, deposit, _, stacks = Call(G("GetGuildBankTabPermissions"), i)
            entry.tabs[i] = {v = view and true or false, d = deposit and true or false, n = Num(stacks) or 0}
        end
    elseif type(old) == "table" and old.name == entry.name then
        entry.tabs = old.tabs           -- Bank in dieser Sitzung noch zu: alte Fachdaten behalten
    end
    rec.seen[rank] = entry
    self:RefreshSoon()
end

function B:RefreshSoon()
    if self.refreshPending then return end
    self.refreshPending = true
    local timer = G("C_Timer")
    local function Go()
        self.refreshPending = false
        if ONE.UI and ONE.UI.Refresh then ONE.UI:Refresh() end
    end
    if type(timer) == "table" and type(timer.After) == "function" then timer.After(0.2, Go) else Go() end
end

function B:Scan()
    if not self:BankEnabled() then return false end
    local rec = self:Record(true)
    if not rec then return false end
    local ranks = self:ReadRanks()
    if ranks then rec.ranks = ranks end
    local numTabs = Tabs()
    if numTabs > 0 then
        local tabs = {}
        for i = 1, numTabs do
            local name, icon = Call(G("GetGuildBankTabInfo"), i)
            tabs[i] = {name = type(name) == "string" and name or "", icon = icon}
        end
        rec.tabs, rec.t = tabs, Now()
        rec.own = type(rec.own) == "table" and rec.own or {}
        local me = Call(G("UnitName"), "player") or "?"
        rec.own[me] = self:ReadOwn(numTabs)
    end
    self:RefreshSoon()
    return numTabs > 0 or ranks ~= nil
end

-- Mitlesen, wenn Blizzards Gildenverwaltung einen Rang wählt (siehe Kopf). Nur ein Nachlauf:
-- Blizzards Aufruf bleibt unberührt, wir rufen GuildControlSetRank selbst NIE auf.
function B:HookRankSelection()
    if self.hooked then return end
    local hook = G("hooksecurefunc")
    if type(hook) ~= "function" or type(G("GuildControlSetRank")) ~= "function" then return end
    self.hooked = true
    hook("GuildControlSetRank", function(rank) B:OnRankSelected(rank) end)
end

-- Mehrere Ereignisse kurz hintereinander: einmal lesen
function B:Schedule()
    if self.pending then return end
    self.pending = true
    local timer = G("C_Timer")
    local function Go() self.pending = false self:Scan() end
    if type(timer) == "table" and type(timer.After) == "function" then timer.After(0.5, Go) else Go() end
end

function B:Initialize()
    local f = CreateFrame("Frame")
    for _, ev in ipairs({"GUILDBANKFRAME_OPENED", "GUILDBANK_UPDATE_TABS", "GUILD_RANKS_UPDATE", "PLAYER_INTERACTION_MANAGER_FRAME_SHOW"}) do
        pcall(f.RegisterEvent, f, ev)
    end
    f:SetScript("OnEvent", function(_, event, kind)
        if event == "PLAYER_INTERACTION_MANAGER_FRAME_SHOW" then
            local e = G("Enum")
            local banker = type(e) == "table" and type(e.PlayerInteractionType) == "table" and e.PlayerInteractionType.GuildBanker or 10
            if kind ~= banker then return end
        end
        B:Schedule()
    end)
    self.events = f
    self:HookRankSelection()
    if ONE.RegisterSlash then
        local function Open(rest)
            rest = type(rest) == "string" and rest:lower() or ""
            if rest == "pruefen" or rest == "prüfen" or rest == "check" then B:Diagnose() else B:Open() end
        end
        ONE:RegisterSlash("bankrechte", Open, T("Rechte der Gildenbank (alle Ränge und Fächer) zeigen"))
        ONE:RegisterSlash("bankrights", Open, T("Rechte der Gildenbank (alle Ränge und Fächer) zeigen"))
    end
end

-- /trip bankrechte pruefen: Stand des Mitlesens (Fehlersuche im Spiel)
function B:Diagnose()
    local rec = self:Record(false)
    local seen = 0
    for _ in pairs(rec and type(rec.seen) == "table" and rec.seen or {}) do seen = seen + 1 end
    ONE:Print("Bankrechte: Mitlesen " .. (self.hooked and "AN" or "AUS")
        .. " | Gildenmeister: " .. tostring(Call(G("IsGuildLeader")) and true or false)
        .. " | Fächer jetzt: " .. Tabs()
        .. " | Rangwahl gesehen: " .. (self.hookCalls or 0) .. "x (zuletzt Rang " .. tostring(self.lastRank) .. ")"
        .. " | gemerkte Ränge: " .. seen
        .. " | Ränge: " .. (rec and type(rec.ranks) == "table" and #rec.ranks or 0))
end

function B:Open()
    if ONE.UI and ONE.UI.Navigate then ONE.UI:Navigate("guild-bank") end
end

-- ===== Texte =====
local function Stacks(n, short)
    if n < 0 or n >= UNLIMITED_STACKS then return T("beliebig") end
    return short and tostring(n) or T("%d Stapel", n)
end

-- Ein Feld der Tabelle. Rückgabe: Text, Farbrolle
function B.CellText(t, short)
    if type(t) ~= "table" or not t.v then return "–", "soft" end
    local n = tonumber(t.n) or 0
    if n == 0 then
        if t.d then return T("rein"), "text" end
        return T("sehen"), "soft"
    end
    if t.d then return T("rein") .. " · " .. Stacks(n, short), "text" end
    return Stacks(n, short), "text"
end

-- Ganzer Satz für den Tooltip
function B.CellSentence(t)
    if type(t) ~= "table" or not t.v then return T("sieht das Fach nicht") end
    local parts = {T("ansehen")}
    if t.d then parts[#parts + 1] = T("einlagern") end
    local n = tonumber(t.n) or 0
    if n < 0 or n >= UNLIMITED_STACKS then parts[#parts + 1] = T("beliebig viel herausnehmen")
    elseif n > 0 then parts[#parts + 1] = T("%d Stapel pro Tag herausnehmen", n) end
    return table.concat(parts, ", ")
end

function B.GoldText(gold)
    gold = tonumber(gold)
    if not gold then return "?" end
    if gold < 0 or gold >= UNLIMITED_GOLD then return T("beliebig") end
    return T("%d g", gold)
end

-- Spalten GOLD/TAG und REPARIEREN für einen Rang
function B.MoneyTexts(row)
    if row.leader then return T("beliebig"), T("ja") end
    if row.missing then return row.withdraw and "?" or "–", row.repair and T("ja") or "–" end
    if row.gold == nil then   -- eigene Zeile ohne Gildenmeister-Daten: nur ja/nein bekannt
        return row.withdraw and T("ja") or "–", row.repair and T("ja") or "–"
    end
    local g = B.GoldText(row.gold)
    local gold = row.withdraw and g or "–"
    local repair = row.repair and (row.withdraw and T("ja") or T("bis %s", g)) or "–"
    return gold, repair
end

-- ===== Seite (Gilde › Bankrechte) =====
local LEADER_CELL = {v = true, d = true, n = -1}

function B:Rows()
    local rec = self:Record(false)
    if not rec or type(rec.tabs) ~= "table" then return nil end
    local me = Call(G("UnitName"), "player") or "?"
    local _, _, myIndex = Call(G("GetGuildInfo"), "player")
    local myOrder = (tonumber(myIndex) or -1) + 1
    local rows = {}
    if type(rec.ranks) == "table" and #rec.ranks > 0 then
        local seen = type(rec.seen) == "table" and rec.seen or {}
        local missing = {}
        for _, r in ipairs(rec.ranks) do
            local row = {name = r.name, leader = r.leader, repair = r.repair, withdraw = r.withdraw, mine = r.order == myOrder}
            local s = seen[r.order]
            if not r.leader then
                -- nur übernehmen, wenn der Rang noch so heißt (Ränge können umbenannt/verschoben werden)
                if type(s) == "table" and s.name == r.name and type(s.tabs) == "table" then
                    row.tabs, row.gold = s.tabs, s.gold
                else
                    row.missing = true
                    missing[#missing + 1] = r.name
                end
            end
            rows[#rows + 1] = row
        end
        return rows, rec, true, missing
    end
    local own = type(rec.own) == "table" and rec.own[me]
    if own then
        rows[1] = {name = own.rank, repair = own.repair, withdraw = own.withdraw, tabs = own.tabs, mine = true}
    end
    return rows, rec, false, {}
end

function B:BuildView(panel)
    local Kit = ONE.Kit
    local W, PAD = Kit.page.width, Kit.card.pad
    local page = guild.UI.GuildPage(panel, "guild-bank", T("Bankrechte"))
    local Y0, CH = page.top, page.height
    local card = Kit:Card(panel, 0, Y0, W, CH, "RECHTE JE RANG UND FACH")
    local IW = W - 2 * PAD
    local legend = Kit:Text(card, "", "small", "soft", PAD, card.bodyY, IW, "wrap", 2)
    local RANKW, GOLDW, REPW, COLGAP, ROWH = 104, 62, 82, 8, 24
    local HEADY = card.bodyY - 36
    local TABX = RANKW + GOLDW + REPW + 3 * COLGAP
    local function Head(text, x, w, align)
        local fs = Kit:Text(card, text, "label", "accent", PAD + x, HEADY, w, "line")
        if align and fs.SetJustifyH then fs:SetJustifyH(align) end
        return fs
    end
    Head("RANG", 0, RANKW)
    Head("GOLD/TAG", RANKW + COLGAP, GOLDW)
    Head("REPARIEREN", RANKW + GOLDW + 2 * COLGAP, REPW)
    local tabHeads = {}
    for i = 1, B.MAX_TABS do tabHeads[i] = Head("", TABX, 60) end
    local rule = card:CreateTexture(nil, "ARTWORK")
    rule:SetPoint("TOPLEFT", card, "TOPLEFT", PAD, HEADY - 18)
    rule:SetSize(IW, 1)
    if ONE.Themes and ONE.Themes.RegisterRule then ONE.Themes:RegisterRule(rule, "border") end

    local ROWY = HEADY - 22
    local rows = {}
    for r = 1, 10 do
        local b = CreateFrame("Button", nil, card)
        b:SetSize(IW, ROWH)
        b:SetPoint("TOPLEFT", card, "TOPLEFT", PAD, ROWY - (r - 1) * ROWH)
        local stripe = b:CreateTexture(nil, "BACKGROUND")
        stripe:SetAllPoints(b)
        stripe:SetColorTexture(1, 1, 1, r % 2 == 0 and .04 or 0)
        if b.SetHighlightTexture then pcall(b.SetHighlightTexture, b, "Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD") end
        local function Cell(x, w, role)
            local fs = Kit:Text(b, "", "small", role or "text", x, 0, w, "line")
            if fs.ClearAllPoints then fs:ClearAllPoints() end
            fs:SetPoint("LEFT", b, "LEFT", x, 0)
            return fs
        end
        b.rank = Cell(4, RANKW - 4)
        b.gold = Cell(RANKW + COLGAP, GOLDW)
        b.repair = Cell(RANKW + GOLDW + 2 * COLGAP, REPW)
        b.cells = {}
        for i = 1, B.MAX_TABS do b.cells[i] = Cell(TABX, 60) end
        b:SetScript("OnEnter", function(self) B:RowTooltip(self) end)
        b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
        b:Hide()
        rows[r] = b
    end
    local note = Kit:Text(card, "", "small", "soft", PAD, ROWY, IW, "wrap", 0)
    local change = Kit:CardAction(card, T("Gildenfenster"), function()
        if guild.Roster then guild.Roster:OpenNativeGuildUI() end
    end)
    if change and change.SetScript then
        change:SetScript("OnEnter", function(self)
            if not GameTooltip then return end
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(T("Ändern geht nur im Blizzard-Fenster: Gildenfenster › Gildenverwaltung › Bankfachrechte (nur Gildenmeister)."), 1, 1, 1, 1, true)
            GameTooltip:Show()
        end)
        change:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    end
    local stamp = Kit:Text(card, "", "small", "soft", PAD + 190, -(CH - Kit.card.bottom - 20), IW - 190, "line")

    local function Color(fs, role)
        local th = ONE.Themes
        local pal = th and th.Current and th:Current() or {}
        local c = (Kit.TextColor and Kit:TextColor(pal, role)) or {1, 1, 1}
        if fs.SetTextColor then fs:SetTextColor(c[1], c[2], c[3]) end
    end

    return function()
        for _, b in ipairs(rows) do b:Hide() end
        for _, h in ipairs(tabHeads) do h:SetText("") end
        legend:SetText(T("rein = darf einlagern · Zahl = so viele Stapel darf der Rang pro Tag herausnehmen · sehen = darf nur hineinschauen · – = sieht das Fach nicht"))
        local inGuild = G("IsInGuild") and Call(G("IsInGuild"))
        local list, rec, full, missing
        if inGuild then list, rec, full, missing = B:Rows() end
        local sub
        if not inGuild then
            note:SetText(T("Du bist in keiner Gilde."))
            sub = T("Keine Gilde")
        elseif not B:BankEnabled() then
            note:SetText(T("Diese Gilde hat keine Gildenbank."))
            sub = ""
        elseif not list then
            note:SetText(T("Öffne einmal die Gildenbank beim Gildenbankier. Danach stehen die Rechte hier – auch wenn die Bank wieder zu ist."))
            sub = T("Noch keine Daten")
        else
            note:SetText("")
            local n = #rec.tabs
            local avail = IW - TABX
            local colW = math.min(150, math.floor((avail - (n - 1) * COLGAP) / math.max(1, n)))
            local short = colW < 112   -- „rein · 20 Stapel“ braucht gut 110
            for i = 1, n do
                local x = PAD + TABX + (i - 1) * (colW + COLGAP)
                local h = tabHeads[i]
                if h.ClearAllPoints then h:ClearAllPoints() end
                h:SetPoint("TOPLEFT", card, "TOPLEFT", x, HEADY)
                h:SetWidth(colW)
                local name = rec.tabs[i].name
                h:SetText(name ~= "" and name or T("Fach %d", i))
            end
            for r, row in ipairs(list) do
                local b = rows[r]
                if not b then break end
                b.data, b.tabNames = row, rec.tabs
                b.rank:SetText(row.name or "")
                Color(b.rank, row.mine and "accent" or "text")
                local gold, repair = B.MoneyTexts(row)
                b.gold:SetText(gold) Color(b.gold, gold == "–" and "soft" or "text")
                b.repair:SetText(repair) Color(b.repair, repair == "–" and "soft" or "text")
                for i, fs in ipairs(b.cells) do
                    if i <= n then
                        local text, role
                        if row.missing then text, role = "?", "soft"
                        else text, role = B.CellText(row.leader and LEADER_CELL or (row.tabs or {})[i], short) end
                        if fs.ClearAllPoints then fs:ClearAllPoints() end
                        fs:SetPoint("LEFT", b, "LEFT", TABX + (i - 1) * (colW + COLGAP), 0)
                        fs:SetWidth(colW)
                        fs:SetText(text)
                        Color(fs, role)
                        fs:Show()
                    else
                        fs:SetText("")
                        fs:Hide()
                    end
                end
                b:Show()
            end
            note:ClearAllPoints()
            note:SetPoint("TOPLEFT", card, "TOPLEFT", PAD, ROWY - #list * ROWH - 10)
            if not full then
                note:SetText(T("Die Rechte aller Ränge kann nur der Gildenmeister auslesen. Hier stehen die deines Rangs."))
            elseif #missing > 0 then
                -- Blizzard lässt Addons den Rang nicht selbst wählen: einmal je Rang dort anzeigen lassen
                note:SetText(T("? = noch nicht gelesen. Öffne bei offener Gildenbank: Gildenfenster › Gildenverwaltung › Bankfachrechte und wähle dort einmal jeden dieser Ränge: %s. Guild Trip merkt sich die Rechte.", table.concat(missing, ", ")))
            end
            local d = Call(G("date"), "%d.%m. %H:%M", rec.t)
            stamp:SetText(d and T("Stand: %s (neu gelesen beim Öffnen der Gildenbank)", d) or "")
            sub = full and T("%d Ränge · %d Fächer", #list, n) or T("Deine Rechte · %d Fächer", n)
        end
        if not list then
            note:ClearAllPoints()
            note:SetPoint("TOPLEFT", card, "TOPLEFT", PAD, ROWY)
            stamp:SetText("")
        end
        page.title:SetText(T("Bankrechte"))
        page.sub:SetText(sub or "")
        if page.lifted and ONE.UI.SetContext then ONE.UI:SetContext("guild-bank", sub or "") end
    end
end

function B:RowTooltip(b)
    local row = b.data
    if not (row and GameTooltip) then return end
    GameTooltip:SetOwner(b, "ANCHOR_RIGHT")
    GameTooltip:SetText(row.name or "")
    if row.leader then
        GameTooltip:AddLine(T("Der Gildenmeister darf in allen Fächern alles."), 1, 1, 1, true)
    elseif row.missing then
        GameTooltip:AddLine(T("Noch nicht gelesen: Wähle diesen Rang einmal in Gildenverwaltung › Bankfachrechte."), 1, 1, 1, true)
    else
        for i, tab in ipairs(b.tabNames or {}) do
            local name = tab.name ~= "" and tab.name or T("Fach %d", i)
            GameTooltip:AddDoubleLine(name, B.CellSentence((row.tabs or {})[i]), 1, .82, 0, 1, 1, 1)
        end
        if row.gold ~= nil and (row.withdraw or row.repair) then
            GameTooltip:AddLine(T("Gold abheben und Reparieren teilen sich ein Tageslimit von %s.", B.GoldText(row.gold)), .8, .8, .8, true)
        end
    end
    GameTooltip:Show()
end
