-- Project ONE Dungeons: Reiter "Gruppen" – der gildeninterne Gruppenfinder.
-- Oben: Einstellungen (Fortschritt teilen, Hinweise, eigene Rolle).
-- Mitte: alle offenen Gesuche der Gilde (passende zuerst).
-- Unten: Details zum gewaehlten Gesuch – "Ich bin dabei" oder, beim eigenen
-- Gesuch, die Meldungen mit "Einladen" und "Anfluestern".
local _, dungeons = ...
local ONE = _G.ProjectONE
-- Uebersetzung (ONE.T); ohne Sprachmodul bleibt der deutsche Text.
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end
local Groups = {}
dungeons.Groups = Groups

local function Age(seconds)
    seconds = math.max(0, math.floor(seconds or 0))
    if seconds < 60 then return T("gerade") end
    return T("%d Min.", math.floor(seconds / 60))
end

local function RoleNames(roles)
    local out = {}
    for key in tostring(roles or ""):gmatch("[THD]") do out[#out + 1] = dungeons.Share:RoleName(key) end
    return #out > 0 and table.concat(out, ", ") or T("alle")
end

-- Farben aus dem Aussehen (Blizzard oder Glas) statt fest verdrahtet
local function Palette()
    local p = ONE.Themes and ONE.Themes.Current and ONE.Themes:Current()
    return type(p) == "table" and p or {accent = {1, .82, 0}, text = {1, 1, 1}, soft = {.86, .84, .79}}
end
local function Color(fs, c) c = c or {1, 1, 1} fs:SetTextColor(c[1], c[2], c[3]) end

-- Seitenaufbau (06.12.2026 "aufgeraeumt"): oben eine Hinweiszeile, darunter die Gesuche der Gilde,
-- darunter eine Karte mit dem gewaehlten Gesuch (Knoepfe oben rechts, Angaben volle Breite, Meldungen).
Groups.LIST_ROWS, Groups.CARD_MIN = 6, 245
function Groups:Build(panel)
    local S, M = dungeons.Share, dungeons.Model
    local K = ONE.Kit
    local W, H = ONE.UI.Layout.width, ONE.Geometry.tokens.contentHeight
    local gap = K.page and K.page.gap or 12
    local state = {}
    local function Now() return type(GetTime) == "function" and GetTime() or 0 end

    -- mit Symbolleiste stehen Bereich und Ansicht in der Kopfzeile: Inhalt ab y = 0 (keine Luecke);
    -- ohne sie stehen oben die Umschalter (BuildCombined) bzw. der eigene Titel
    local top = (self.embedded and ONE.UI.sidebar) and 0 or 30
    if not self.embedded then K:Text(panel, "Gruppen", "heading", "accent", 0, -4, 180) end
    local intro = K:Text(panel, "Gildeninterner Gruppenfinder – nur für Mitglieder mit Guild Trip.", "small", "soft",
        0, -top, W, "line")
    self.intro = intro
    -- "Fortschritt teilen" steht in Optionen › Teilen
    -- Hinweise und Rolle: Optionen › Dungeons (Page:Register, Init.lua)

    local cols = {
            {key = "dungeon", title = "DUNGEON", width = 178},
            {key = "owner", title = "VON", width = 110},
            {key = "roles", title = "SUCHT", width = 150},
            {key = "size", title = "GRUPPE", width = 52, align = "CENTER"},
            {key = "age", title = "SEIT", width = 54, align = "CENTER"},
            {key = "fit", title = "FÜR DICH", width = W - 24 - 6 - 178 - 110 - 150 - 52 - 54 - 40},
        }
    local listY = -top - 22
    -- so viele Zeilen, dass die Karte darunter mit drei Meldungen Platz hat (mit Symbolleiste 6)
    local rows = math.max(3, math.min(Groups.LIST_ROWS, math.floor((H + listY - 22 - gap - Groups.CARD_MIN) / 22)))
    local listH = 22 + 22 * rows
    local list = K:List(panel, {x = 0, y = listY, width = W, height = listH, rowHeight = 22,
        columns = cols,
        render = function(row, ad, cells)
            local pal = Palette()
            local fits, open, over = S:Fit(ad)
            cells.dungeon:SetText(S:AdName(ad))
            Color(cells.dungeon, pal.accent)
            cells.owner:SetText(S.Short(ad.owner) .. (ad == S.myAd and (" (" .. T("du") .. ")") or ""))
            Color(cells.owner, pal.text)
            cells.roles:SetText(RoleNames(ad.roles))
            Color(cells.roles, pal.text)
            cells.size:SetText((ad.have or 1) .. "/" .. (ad.size or 5))
            Color(cells.size, pal.text)
            cells.age:SetText(Age(Now() - (ad.created or Now())))
            Color(cells.age, pal.soft)
            if not fits then
                cells.fit:SetText(T("Stufe zu niedrig"))
                Color(cells.fit, pal.soft)
            elseif open > 0 then
                cells.fit:SetText(T("%d Quests offen", open))
                cells.fit:SetTextColor(.5, .9, .5)
            else
                cells.fit:SetText(over and T("Ausrüstung/Helfen") or T("passt"))
                cells.fit:SetTextColor(.5, .9, .5)
            end
            row.sel = row.sel or K:Selection(row)
            row.sel:Set(state.ad == ad)
        end,
        onClick = function(_, ad) state.ad = ad Groups:Refresh() end,
    })
    self.list = list
    local empty = K:Text(panel, "", "body", "soft", 16, listY - 30, W - 32, "wrap")

    -- Karte unten: gewaehltes Gesuch
    local cardTop = listY - listH - gap
    local cardH = H + cardTop
    local card = K:Card(panel, 0, cardTop, W, cardH)
    self.card = card
    local pad = K.card.pad
    local TW = W - 2 * pad
    -- oben rechts die zwei Knoepfe, links daneben der Name des Gesuchs
    local BW = 170
    local headline = K:Text(card, "", "heading", "text", pad, -pad, TW - 2 * BW - 10 - 12, "line")
    -- darunter volle Breite: feste Zeilen, nichts kann sich ueberlappen (zu lang: voller Text beim Drueberfahren)
    local info = K:Text(card, "", "body", "text", pad, -46, TW, "line")
    local noteLine = K:Text(card, "", "body", "soft", pad, -66, TW, "line")
    local fitLine = K:Text(card, "", "body", "text", pad, -86, TW, "line")
    local guildChat = ONE.Widgets:Button(card, T("Im Gildenchat posten"), BW, 26, "TOPRIGHT", -(pad + BW + 10), -pad + 2, function()
        if S:PostToGuildChat() then ONE:Print(T("Gesuch im Gildenchat gepostet.")) end
    end)
    local primary = ONE.Widgets:Button(card, "", BW, 26, "TOPRIGHT", -pad, -pad + 2, function()
        local ad = state.ad
        if not ad then return end
        if ad == S.myAd then S:CloseAd() state.ad = nil
        else S:Join(ad.gid) ONE:Print(T("Du hast dich bei %s gemeldet.", S.Short(ad.owner))) end
        Groups:Refresh()
    end)
    -- Meldungen beim eigenen Gesuch: Abschnitt wie ein Kartentitel, darunter bis zu 3 Zeilen
    local appliedY = -112
    local appliedHead, appliedRule = K:Section(card, "MELDUNGEN", pad, appliedY, TW)
    local applicants = {}
    for i = 1, 3 do
        local y = appliedY - 30 - (i - 1) * 28
        local AW = 120
        local label = K:Text(card, "", "body", "text", pad, y - 4, TW - 2 * AW - 12 - 12, "line")
        local invite = ONE.Widgets:Button(card, T("Einladen"), AW, 24, "TOPRIGHT", -(pad + AW + 12), y, function()
            local a = applicants[i].who
            if a and not S:Invite(a.name) then ONE:Print(T("Einladen ging nicht – bitte per Rechtsklick einladen.")) end
        end)
        local whisper = ONE.Widgets:Button(card, T("Anflüstern"), AW, 24, "TOPRIGHT", -pad, y, function()
            local a = applicants[i].who
            if a then S:Whisper(a.name) end
        end)
        applicants[i] = {label = label, invite = invite, whisper = whisper}
    end
    local function ShowApplied(on)
        if on then appliedHead:Show() appliedRule:Show() else appliedHead:Hide() appliedRule:Hide() end
    end

    self.refresh = function()
        local s = S:Settings()
        local ads = S:Ads()
        list:SetItems(ads)
        local stillThere = false
        for _, ad in ipairs(ads) do if ad == state.ad then stillThere = true end end
        if not stillThere then state.ad = S.myAd or ads[1] end
        if #ads == 0 then
            -- Elite-Quests: eigener Reiter "Quests" nur ohne Quest-Fuehrung, sonst Leveln › Questlog
            local questPage = ONE.UI and ONE.UI.tabs and ONE.UI.tabs.quests and T("auf der Seite |cffffd100Quests|r")
                or T("unter |cffffd100Leveln › Questlog|r")
            empty:SetText(T("Gerade sucht niemand aus der Gilde eine Gruppe.\n\nEin Gesuch gibst du im Reiter "
                .. "|cffffd100Dungeons|r auf: Dungeon wählen und „Gruppe suchen“ klicken – für Elite-Quests %s.", questPage))
        else
            empty:SetText("")
        end
        local ad = state.ad
        for _, a in ipairs(applicants) do a.label:SetText("") a.invite:Hide() a.whisper:Hide() a.who = nil end
        noteLine:SetText("") fitLine:SetText("")
        ShowApplied(false)
        guildChat:Hide()
        if not ad then
            headline:SetText(T("Kein Gesuch ausgewählt"))
            info:SetText("")
            noteLine:SetText(S:IsSharing() and "" or T("Tipp: Mit „Fortschritt teilen“ sieht die Gilde, wo du noch Quests offen hast."))
            primary:Hide()
            return
        end
        local fits, open, over = S:Fit(ad)
        headline:SetText(S:AdName(ad) .. "  –  " .. S.Short(ad.owner))
        info:SetText(T("Sucht: %s   ·   Gruppe %d/%d", RoleNames(ad.roles), ad.have or 1, ad.size or 5))
        noteLine:SetText(ad.note and ad.note ~= "" and ("„" .. ad.note .. "“") or "")
        local quest = S:QuestOf(ad)
        local navi = ONE.modules and ONE.modules.nav
        local holders = quest and navi and navi.QuestHolders and navi:QuestHolders(quest) or ""
        if quest and ad ~= S.myAd and fits then
            fitLine:SetText("|cff80e680" .. T("Du hast diese Quest auch.") .. "|r")
        elseif quest and holders ~= "" then
            fitLine:SetText(T("Mit dieser Quest: %s", holders))
        elseif quest then
        elseif ad ~= S.myAd and fits and open > 0 then
            fitLine:SetText("|cff80e680" .. T("Du hast dort %d offene Quests.", open) .. "|r")
        elseif ad ~= S.myAd and fits and over then
            fitLine:SetText("|cff80e680" .. T("Du kannst mit – für Ausrüstung oder zum Helfen.") .. "|r")
        end
        primary:Show()
        if ad == S.myAd then
            primary:SetText(T("Gesuch schließen"))
            guildChat:Show()
            ShowApplied(true)
            local i = 0
            for _, a in pairs(S.applicants[ad.gid] or {}) do
                i = i + 1
                if i > #applicants then break end
                local row = applicants[i]
                row.who = a
                row.label:SetText(dungeons.Page:ClassName(a.class, S.Short(a.name)) .. " (" .. a.level .. ")  ·  "
                    .. S:RoleName(a.role))
                row.invite:Show() row.whisper:Show()
            end
            if i == 0 then applicants[1].label:SetText("|cff9d9d9d" .. T("Noch keine. Du bekommst einen Hinweis, sobald sich jemand meldet.") .. "|r") end
            -- mehr Meldungen als Zeilen: Hinweis in der Abschnittszeile
            local total = 0
            for _ in pairs(S.applicants[ad.gid] or {}) do total = total + 1 end
            appliedHead:SetText(total > #applicants and (T("MELDUNGEN") .. " · " .. T("%d insgesamt", total)) or T("MELDUNGEN"))
        else
            primary:SetText(ad.joined and T("Gemeldet") or T("Ich bin dabei (%s)", S:RoleName(s.role)))
            if primary.SetEnabled then primary:SetEnabled(not ad.joined) end
        end
    end
    return self.refresh
end

function Groups:Refresh() if self.refresh then self.refresh() end end

-- Kein eigener Reiter mehr: die Gruppen sind eine Ansicht im Reiter "Dungeons"
-- (siehe Page:BuildCombined). Bleibt fuer Aufrufer, die es noch erwarten.
function Groups:Register() return true end
