local _, ONE = ...

-- Namens-Menue (Nutzer-Wunsch 15.11.2026): Klick auf einen Charakternamen, egal wo,
-- oeffnet ein kleines Menue mit allem, was man mit dieser Person tun kann.
-- Grundeintraege hier (Fluestern, Einladen, Anstupsen, Freund); Module melden eigene
-- an (z. B. ONE_Guild "Navi zu …", wenn die Person ihre Position teilt):
--   ONE.PlayerMenu:Register{id, label, order, available = function(name, ctx) end, run = function(name, ctx) end}
-- Blizzards Kontextmenue (MenuUtil),
-- (ohne Kontextmenue kein Menue).
local PlayerMenu = {actions = {}}
ONE.PlayerMenu = PlayerMenu

local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end
local function Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    -- alle Rueckgabewerte durchreichen (nicht nur die ersten paar: online ist bei GetGuildRosterInfo der 9.)
    local r = {pcall(fn, ...)}
    if r[1] then return unpack(r, 2, math.max(2, table.maxn(r))) end return nil
end
local function Short(name) return type(name) == "string" and (name:match("^[^-]+") or name) or "" end
PlayerMenu.Short = Short

function PlayerMenu.IsMe(name)
    local me = Call(UnitName, "player")
    return me ~= nil and Short(name) == me
end

function PlayerMenu:Register(def)
    if type(def) ~= "table" or type(def.id) ~= "string" or type(def.run) ~= "function" then return false end
    for i, a in ipairs(self.actions) do
        if a.id == def.id then self.actions[i] = def return true end
    end
    self.actions[#self.actions + 1] = def
    table.sort(self.actions, function(a, b) return (a.order or 50) < (b.order or 50) end)
    return true
end

-- Eintraege fuer diese Person (nur, was gerade moeglich ist)
function PlayerMenu:Items(name, ctx)
    local out = {}
    if type(name) ~= "string" or name == "" or self.IsMe(name) then return out end
    for _, a in ipairs(self.actions) do
        local ok, can = true, true
        if a.available then ok, can = pcall(a.available, name, ctx) end
        if ok and can then
            local label = type(a.label) == "function" and a.label(name, ctx) or T(a.label)
            out[#out + 1] = {id = a.id, text = label, tooltip = a.tooltip and T(a.tooltip) or nil, action = a}
        end
    end
    return out
end

function PlayerMenu:Run(item, name, ctx)
    if not item then return false end
    local ok = pcall(item.action.run, name, ctx)
    if ONE.UI and ONE.UI.Refresh then pcall(ONE.UI.Refresh, ONE.UI) end
    return ok
end

-- Menue an owner (Zeile oder Text) oeffnen. ctx: freie Zusatzinfos fuer die Eintraege.
function PlayerMenu:Open(owner, name, ctx)
    local items = self:Items(name, ctx)
    if #items == 0 or not owner then return false end
    if type(MenuUtil) == "table" and type(MenuUtil.CreateContextMenu) == "function" then
        local ok = pcall(MenuUtil.CreateContextMenu, owner, function(_, root)
            if root.CreateTitle then root:CreateTitle(Short(name)) end
            for _, it in ipairs(items) do
                local button = root:CreateButton(it.text, function() PlayerMenu:Run(it, name, ctx) end)
                if it.tooltip and button and type(button.SetTooltip) == "function" then
                    pcall(button.SetTooltip, button, function(tooltip)
                        if tooltip.SetText then tooltip:SetText(it.text, 1, .82, 0) end
                        if tooltip.AddLine then tooltip:AddLine(it.tooltip, 1, 1, 1, true) end
                    end)
                end
            end
        end)
        if ok then return true end
    end
    return false
end

-- ===== Fluestern (gemeinsam fuer alle Knoepfe, 22.11.2026) =====
-- Im Guild-Trip-Chat, wenn er an ist und "Fluestern hier" gilt oder der WoW-Chat ersetzt ist; sonst WoW-Chat.
-- Vorher oeffneten Knoepfe wie "Anfragen" die versteckte WoW-Eingabezeile – es passierte scheinbar nichts.
function ONE:Whisper(name, text)
    if not name or name == "" then return false end
    local c = self.modules and self.modules.chat
    if c and c.Compose then
        local ok, done = pcall(c.Compose, c, name, text)
        if ok and done then return true end
    end
    if text and text ~= "" and type(ChatFrame_OpenChat) == "function" then
        return pcall(ChatFrame_OpenChat, "/w " .. name .. " " .. text) == true
    end
    if type(ChatFrame_SendTell) == "function" then return pcall(ChatFrame_SendTell, name) == true end
    if type(ChatFrame_OpenChat) == "function" then return pcall(ChatFrame_OpenChat, "/w " .. name .. " ") == true end
    return false
end

-- ===== Links in den Chat (Umschalt+Klick auf Quests im Planer/Kasten, Nutzer 23.11.2026) =====
-- Reihenfolge: Guild-Trip-Chat (aktiv/offen/ersetzt) -> offenes WoW-Eingabefeld -> WoW-Chat oeffnen.
function ONE:LinkToChat(text)
    if type(text) ~= "string" or text == "" then return false end
    local c = self.modules and self.modules.chat
    if c and c.InsertLink then
        local ok, done = pcall(c.InsertLink, c, text)
        if ok and done then return true end
    end
    local util = rawget(_G, "ChatFrameUtil")
    local insert = (type(util) == "table" and util.InsertLink) or rawget(_G, "ChatEdit_InsertLink")
    if type(insert) == "function" then
        local ok, done = pcall(insert, text)
        if ok and done then return true end
    end
    local open = (type(util) == "table" and util.OpenChat) or rawget(_G, "ChatFrame_OpenChat")
    if type(open) == "function" then return pcall(open, text) == true end
    return false
end
-- Quest-Link: vom Spiel, sonst selbst gebaut |cffffff00|Hquest:ID:STUFE|h[Titel]|h|r (wie WoW-Questlinks)
function ONE:QuestLink(id, title, level)
    id = tonumber(id)
    if not id then return nil end
    local get = rawget(_G, "GetQuestLink")
    if type(get) == "function" then
        local ok, link = pcall(get, id)
        if ok and type(link) == "string" and link:find("|Hquest:", 1, true) then return link end
    end
    title = tostring(title or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("[|%[%]]", "")
    if title == "" or title:match("^#%d+$") then return nil end
    return ("|cffffff00|Hquest:%d:%d|h[%s]|h|r"):format(id, tonumber(level) or -1, title)
end
-- Umschalt gedrueckt (wie WoW: "Link in den Chat")
function ONE:ChatLinkClick()
    local mod = rawget(_G, "IsModifiedClick")
    if type(mod) == "function" then
        local ok, on = pcall(mod, "CHATLINK")
        if ok and on then return true end
    end
    local shift = rawget(_G, "IsShiftKeyDown")
    return type(shift) == "function" and shift() and true or false
end
-- Gegenstands-Link (Nutzer 07.12.2026: Umschalt+Klick auf Gegenstaende in GT-Seiten, ueberall wie in WoW):
-- vom Spiel (C_Item.GetItemInfo / GetItemInfo), sonst selbst gebaut mit Qualitaetsfarbe. nil, solange das Spiel
-- den Gegenstand noch nicht kennt (dann wird er nachgeladen – zweiter Klick klappt).
ONE.ITEM_QUALITY_COLOR = {[0] = "ff9d9d9d", "ffffffff", "ff1eff00", "ff0070dd", "ffa335ee", "ffff8000", "ffe6cc80", "ff00ccff"}
function ONE:ItemLink(item)
    if type(item) == "string" and item:find("|Hitem:", 1, true) then return item end
    local id = tonumber(item) or (type(item) == "string" and tonumber(item:match("item:(%d+)")))
    if not id then return nil end
    local info = (rawget(_G, "C_Item") and C_Item.GetItemInfo) or rawget(_G, "GetItemInfo")
    if type(info) == "function" then
        local ok, name, link, quality = pcall(info, id)
        if ok and type(link) == "string" and link:find("|Hitem:", 1, true) then return link end
        if ok and type(name) == "string" and name ~= "" then
            return ("|c%s|Hitem:%d::::::::|h[%s]|h|r"):format(self.ITEM_QUALITY_COLOR[tonumber(quality) or 1] or "ffffffff", id, name)
        end
    end
    local ci = rawget(_G, "C_Item")
    if ci and type(ci.RequestLoadItemDataByID) == "function" then pcall(ci.RequestLoadItemDataByID, id) end
    return nil
end
-- Gegenstand in den Chat (GT-Chat oder WoW-Chat, wie Quests); true = erledigt
function ONE:LinkItem(item)
    local link = self:ItemLink(item)
    if not link then
        if self.Print then self:Print(self.T and self.T("Gegenstand wird noch geladen – bitte gleich noch einmal klicken.")
            or "Gegenstand wird noch geladen – bitte gleich noch einmal klicken.") end
        return false
    end
    return self:LinkToChat(link)
end
-- Umschalt+Klick-Helfer fuer Karten/Listen: true, wenn verlinkt (dann normalen Klick auslassen)
function ONE:ItemClick(item)
    if not self:ChatLinkClick() then return false end
    self:LinkItem(item)
    return true
end

-- Quests einer Zeile in den Chat (mehrere hintereinander)
function ONE:LinkQuests(ids, titleOf, levelOf)
    local parts = {}
    for _, id in ipairs(ids or {}) do
        local link = self:QuestLink(id, titleOf and titleOf(id), levelOf and levelOf(id))
        if link then parts[#parts + 1] = link end
    end
    if #parts == 0 then return false end
    return self:LinkToChat(table.concat(parts, " "))
end

-- ===== Grundeintraege =====
-- ctx.online == false (Mitgliederliste, offline): nur, was auch offline geht
local function Online(_, ctx) return not (type(ctx) == "table" and ctx.online == false) end
PlayerMenu:Register({id = "whisper", order = 10, label = "Flüstern", available = Online,
    run = function(name)
        return ONE:Whisper(name)
    end})
PlayerMenu:Register({id = "invite", order = 20, label = "In Gruppe einladen",
    available = function(name, ctx)
        if not Online(name, ctx) then return false end
        return (C_PartyInfo and type(C_PartyInfo.InviteUnit) == "function") or type(InviteUnit) == "function"
    end,
    run = function(name)
        if C_PartyInfo and type(C_PartyInfo.InviteUnit) == "function" then return C_PartyInfo.InviteUnit(name) end
        return InviteUnit(name)
    end})
-- Emotes: C_ChatInfo.PerformEmote (das alte DoEmote sperrt der Forever-Client, Spieltest 19.11.2026)
function PlayerMenu.EmoteFn()
    local ci = rawget(_G, "C_ChatInfo")
    -- kein Rueckfall auf DoEmote: das ist gesperrt ("wurde geblockt") – ohne PerformEmote kein Anstupsen
    if type(ci) == "table" and type(ci.PerformEmote) == "function" then return ci.PerformEmote end
end
PlayerMenu:Register({id = "poke", order = 30, label = "Anstupsen",
    tooltip = "Das Spiel-Emote /anstupsen – wirkt nur, wenn ihr nah beieinander seid.",
    available = function(name, ctx) return Online(name, ctx) and PlayerMenu.EmoteFn() ~= nil end,
    run = function(name)
        -- ist die Person dein Ziel, sicher ueber "target"; sonst ueber den Namen (Gruppe/Naehe)
        local target = Call(UnitName, "target")
        return PlayerMenu.EmoteFn()("POKE", target and target == Short(name) and "target" or name)
    end})
PlayerMenu:Register({id = "friend", order = 40, label = "Als Freund hinzufügen",
    available = function(name)
        if not (C_FriendList and type(C_FriendList.AddFriend) == "function") then return false end
        -- schon Freund? GetFriendInfo liefert dann einen Eintrag
        local info = type(C_FriendList.GetFriendInfo) == "function" and Call(C_FriendList.GetFriendInfo, Short(name))
        return info == nil
    end,
    run = function(name) return C_FriendList.AddFriend(Short(name)) end})
-- Blizzard erwartet in jedem Chat: Ignorieren und Melden (15.11.2026, Guild-Trip-Chat)
PlayerMenu:Register({id = "ignore", order = 45, label = "Ignorieren",
    tooltip = "Du siehst keine Nachrichten mehr von dieser Person (Blizzards Ignorierliste).",
    available = function(name)
        if not (C_FriendList and type(C_FriendList.AddIgnore) == "function") then return false end
        return not (type(C_FriendList.IsIgnored) == "function" and Call(C_FriendList.IsIgnored, Short(name)))
    end,
    run = function(name) return C_FriendList.AddIgnore(Short(name)) end})
-- Melden: Blizzards Meldefenster fuer genau diese Chatzeile (nur, wo die Zeile bekannt ist)
PlayerMenu:Register({id = "report", order = 50, label = "Melden",
    tooltip = "Öffnet Blizzards Meldefenster für diese Nachricht.",
    available = function(_, ctx)
        return type(ctx) == "table" and type(ctx.lineID) == "number" and ctx.lineID > 0
            and type(ReportFrame) == "table" and type(ReportInfo) == "table" and type(PlayerLocation) == "table"
    end,
    run = function(name, ctx)
        local info = ReportInfo:CreateReportInfoFromType(Enum.ReportType.Chat)
        local location = PlayerLocation:CreateFromChatLineID(ctx.lineID)
        ReportFrame:InitiateReport(info, Short(name), location)
    end})
