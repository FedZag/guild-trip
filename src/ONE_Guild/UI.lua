local _, guild = ...
local ONE = _G.ProjectONE
local function Paint(tex, r, g, b, a) tex:SetColorTexture(r, g, b, a) end
-- Uebersetzung (ONE.T); ohne Sprachmodul bleibt der deutsche Text.
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end

-- "Was steht an": kleiner Navi-Knopf rechts in der Zeile (nur wenn der Eintrag ein Ziel hat,
-- z. B. "Angeln: Geselle jetzt lernbar" -> naechster Lehrer, der Geselle lehrt)
-- Seit 15.11.2026 ein kleiner Navi-Pfeil (wie ueberall), Ziel im Tooltip.
local function FeedNavi(row, w, h)
    local size = math.min(h or 16, 18)
    local nb = ONE.Widgets:NaviArrow(row, size, "RIGHT", -2, 0, function(self)
        if self.go then self.go() ONE.UI:Refresh() end
    end, function(self) return self.naviTip end)
    nb:Hide()
    return nb
end
local function SetFeedNavi(row, it, textW)
    local nb = row.navi
    if not nb then return end
    if it and it.navi then
        nb.go, nb.naviTip = it.navi, it.naviTip
        nb:Show()
        if row.text and row.text.SetWidth then row.text:SetWidth(textW - (nb.GetWidth and nb:GetWidth() or 50) - 6) end
    else
        nb.go, nb.naviTip = nil, nil
        nb:Hide()
        if row.text and row.text.SetWidth then row.text:SetWidth(textW) end
    end
end
local UI = {}
guild.UI = UI

-- Textfarbe aus der Rolle des aktiven Aussehens (text/soft/accent), optional abgeblendet –
-- statt fest verdrahteter Grau-/Goldwerte (Gestaltungsregeln 06.12.2026)
local function RoleColor(role, dim)
    local th = ONE.Themes
    local p = th and th.Current and th:Current() or {}
    local c = (ONE.Kit and ONE.Kit.TextColor and ONE.Kit:TextColor(p, role)) or p[role] or p.text or {1, 1, 1}
    dim = dim or 1
    return c[1] * dim, c[2] * dim, c[3] * dim
end
local function Tint(fs, role, dim) if fs and fs.SetTextColor then fs:SetTextColor(RoleColor(role, dim)) end end
UI.Tint = Tint

-- ===== Datumsrechnung fuer die Monatsansicht (Mo = 1 ... So = 7, ISO-Kalenderwochen) =====
local Dates = {}
UI.Dates = Dates
Dates.months = {"Januar", "Februar", "März", "April", "Mai", "Juni", "Juli", "August",
    "September", "Oktober", "November", "Dezember"}
Dates.weekdaysShort = {"Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"}
Dates.weekdaysLong = {"Montag", "Dienstag", "Mittwoch", "Donnerstag", "Freitag", "Samstag", "Sonntag"}
local monthLengths = {31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31}
local monthStart = {0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334}
local function IsLeap(y) return y % 4 == 0 and (y % 100 ~= 0 or y % 400 == 0) end
function Dates.DaysInMonth(y, m) return (m == 2 and IsLeap(y)) and 29 or monthLengths[m] end
function Dates.DayNumber(y, m, d)
    local p = y - 1
    return p * 365 + math.floor(p / 4) - math.floor(p / 100) + math.floor(p / 400)
        + monthStart[m] + ((m > 2 and IsLeap(y)) and 1 or 0) + d
end
function Dates.Weekday(y, m, d) return (Dates.DayNumber(y, m, d) - 1) % 7 + 1 end
function Dates.IsoWeek(y, m, d)
    local thursday = Dates.DayNumber(y, m, d) - Dates.Weekday(y, m, d) + 4
    local wy = y
    if thursday < Dates.DayNumber(y, 1, 1) then wy = y - 1
    elseif thursday > Dates.DayNumber(y, 12, 31) then wy = y + 1 end
    return math.floor((thursday - Dates.DayNumber(wy, 1, 1)) / 7) + 1, wy
end
function Dates.Shift(y, m, delta)
    local i = y * 12 + (m - 1) + delta
    return math.floor(i / 12), i % 12 + 1
end
-- 6 Wochen x 7 Tage, beginnend mit dem Montag vor (oder am) Monatsersten.
function Dates.MonthGrid(y, m)
    local first = Dates.Weekday(y, m, 1)
    local cy, cm, cd = y, m, 1
    if first > 1 then
        cy, cm = Dates.Shift(y, m, -1)
        cd = Dates.DaysInMonth(cy, cm) - first + 2
    end
    local weeks = {}
    for w = 1, 6 do
        local week = {days = {}}
        for i = 1, 7 do
            week.days[i] = {year = cy, month = cm, day = cd, weekday = i, inMonth = cy == y and cm == m}
            cd = cd + 1
            if cd > Dates.DaysInMonth(cy, cm) then cd = 1 cy, cm = Dates.Shift(cy, cm, 1) end
        end
        week.kw = Dates.IsoWeek(week.days[1].year, week.days[1].month, week.days[1].day)
        weeks[w] = week
    end
    return weeks
end
function Dates.Today(calendar)
    local now = calendar and type(calendar.GetCurrentTime) == "function" and calendar:GetCurrentTime()
    if type(now) == "table" and now.year then return {year = now.year, month = now.month, day = now.monthDay} end
    local d = (type(date) == "function" and date("*t")) or (os and os.date and os.date("*t"))
    if type(d) == "table" then return {year = d.year, month = d.month, day = d.day} end
    return {year = 2026, month = 1, day = 1}
end

-- Farben je Eintragsart (WoW-Events orange, Gilde gruen, eigene/Community blau, Resets grau)
local TYPE_COLOR = {
    HOLIDAY = {1, .62, .2}, GUILD_EVENT = {.45, .95, .45}, GUILD_ANNOUNCEMENT = {.45, .95, .45},
    PLAYER = {.55, .8, 1}, COMMUNITY_EVENT = {.55, .8, 1}, RAID_RESET = {.7, .7, .7}, GUILDTRIP = {.45, .95, .45},
}
local TYPE_NAME = {HOLIDAY = "WoW-Event", GUILD_EVENT = "Gildentermin", GUILD_ANNOUNCEMENT = "Gildenankündigung",
    PLAYER = "Eigener Termin", COMMUNITY_EVENT = "Community", RAID_RESET = "Schlachtzug-Reset", GUILDTRIP = "Gildenausflug"}
local function TypeColor(entry) return TYPE_COLOR[entry.calendarType] or {1, .82, 0} end

local function EntryTime(entry)
    local t = entry.startTime or {}
    if entry.holiday then
        if entry.sequenceType == "START" then return string.format(T("ab %02d:%02d"), t.hour or 0, t.minute or 0) end
        if entry.sequenceType == "END" and entry.endTime then
            return string.format(T("bis %02d:%02d"), entry.endTime.hour or 0, entry.endTime.minute or 0)
        end
        return T("ganztags")
    end
    return string.format("%02d:%02d", t.hour or 0, t.minute or 0)
end

-- Filter (Legende unten): welche Arten im Kalender erscheinen
local TYPE_GROUP = {HOLIDAY = "holiday", GUILD_EVENT = "guild", GUILD_ANNOUNCEMENT = "guild",
    PLAYER = "own", COMMUNITY_EVENT = "own", RAID_RESET = "reset", GUILDTRIP = "guild"}
local fallbackFilter = {}
local function Filters()
    if not ONE.db then return fallbackFilter end
    ONE.db.guild = ONE.db.guild or {}
    ONE.db.guild.calendarFilter = type(ONE.db.guild.calendarFilter) == "table" and ONE.db.guild.calendarFilter or {}
    return ONE.db.guild.calendarFilter
end
local function Visible(entry) return Filters()[TYPE_GROUP[entry.calendarType] or "own"] ~= false end

-- Symbol eines Eintrags: Blizzards Event-Bild, sonst nach Art
local TYPE_ICON = {
    GUILD_EVENT = "Interface\\Icons\\INV_Shirt_GuildTabard_01", GUILD_ANNOUNCEMENT = "Interface\\Icons\\INV_Shirt_GuildTabard_01",
    PLAYER = "Interface\\Icons\\INV_Misc_Note_01", COMMUNITY_EVENT = "Interface\\Icons\\INV_Misc_Note_01",
    RAID_RESET = "Interface\\Icons\\INV_Misc_PocketWatch_01", HOLIDAY = "Interface\\Icons\\INV_Misc_Rune_01",
    GUILDTRIP = "Interface\\Icons\\INV_Misc_Map_01",
}
local function EntryIcon(entry) return entry.icon or TYPE_ICON[entry.calendarType] or "Interface\\Icons\\INV_Misc_QuestionMark" end

-- Gildenausfluege (ONE_Dungeons) als Kalendereintraege; Klick oeffnet den Ausflug.
-- Nur zur Anzeige – sie stehen nicht in Calendar.events, damit die Termin-
-- Erinnerungen nicht doppelt zu den Ausflugs-Erinnerungen kommen.
local STATUS_TEXT = {yes = "du kommst", maybe = "du kommst vielleicht"}
function UI.TripEntries()
    local dm = ONE.modules and ONE.modules.dungeons
    if not (dm and dm.CalendarTrips and type(date) == "function") then return {} end
    local ok, trips = pcall(dm.CalendarTrips, dm)
    if not ok or type(trips) ~= "table" then return {} end
    local out = {}
    for _, t in ipairs(trips) do
        local d = date("*t", t.start)
        -- keine Platzhalter: ohne bekannte Leitung bzw. Ziel faellt die Angabe weg
        local info = {}
        if t.info and t.info ~= "" then info[#info + 1] = t.info end
        if t.leader and t.leader ~= "" then info[#info + 1] = T("Leitung: %s", t.leader) end
        info[#info + 1] = t.roles or T("Zusagen: %d", t.coming or 0)
        if t.note then info[#info + 1] = t.note end
        if t.meet and t.meet ~= "" then info[#info + 1] = T("Treffpunkt: %s", t.meet) end
        if STATUS_TEXT[t.mine] then info[#info + 1] = T(STATUS_TEXT[t.mine]) end
        out[#out + 1] = {title = (t.name and t.name ~= "") and T("Ausflug: %s", t.name) or T("Gildenausflug"), calendarType = "GUILDTRIP", trip = t.id, tripData = t,
            startTime = {year = d.year, month = d.month, monthDay = d.day, hour = d.hour, minute = d.min},
            description = table.concat(info, " · ")}
    end
    return out
end
local function OpenTrip(entry)
    local dm = ONE.modules and ONE.modules.dungeons
    if dm and dm.OpenTrip then dm:OpenTrip(entry.trip) end
end

local function GetDay(y, m, d, all)
    local C = guild.Calendar
    local list = (C and type(C.GetDay) == "function" and C:GetDay(y, m, d)) or {}
    local trips = {}
    for _, e in ipairs(UI.TripEntries()) do
        local t = e.startTime
        if t.year == y and t.month == m and t.monthDay == d then trips[#trips + 1] = e end
    end
    if #trips > 0 then
        local merged = {}
        for _, e in ipairs(list) do merged[#merged + 1] = e end
        for _, e in ipairs(trips) do merged[#merged + 1] = e end
        list = merged
    end
    if all then return list end
    local out = {}
    for _, e in ipairs(list) do if Visible(e) then out[#out + 1] = e end end
    return out
end

-- Kalender (Neuaufbau 06.12.2026, Gestaltungsregeln): oben eine Werkzeugzeile (Filter = Legende
-- links, "Termin erstellen"/"Jetzt aktualisieren" rechts), darunter links das Monatsraster als
-- grosse Karte, rechts zwei Karten: der ausgewaehlte Tag und "Demnaechst" mit "Was steht an".
-- Ein Termin oeffnet die Detailansicht; zurueck geht es mit dem "Zurück"-Knopf des Fensters.
function UI:BuildCalendar(panel)
    local Kit = ONE.Kit
    local P = Kit.page
    local W, H, GAP, PAD = P.width, P.height, P.gap, Kit.card.pad
    local TOOL = P.toolbarH
    -- Zwei Ansichten: Monatsuebersicht und Detailseite eines Eintrags.
    local list = CreateFrame("Frame", nil, panel)
    list:SetAllPoints(panel)
    local detail = CreateFrame("Frame", nil, panel)
    detail:SetAllPoints(panel)
    detail:Hide()

    local today = Dates.Today(guild.Calendar)
    local view = {year = today.year, month = today.month}
    local selected = {year = today.year, month = today.month, day = today.day}
    local selectedEvent, selectedDetails, selectedError
    local showingDetails = false
    local refreshView

    local function OpenEvent(event)
        if event.trip then return OpenTrip(event) end
        selectedEvent, selectedDetails, selectedError = event, nil, nil
        showingDetails = true
        refreshView()
        ONE.UI:UpdateBackButton()
        if event.holiday or event.description then
            selectedDetails = {description = event.description or "", creator = ""}
            refreshView()
            return
        end
        if type(guild.Calendar.LoadDescription) ~= "function" then return end
        guild.Calendar:LoadDescription(event, function(details, err)
            if selectedEvent ~= event then return end
            selectedDetails, selectedError = details, err
            refreshView()
        end)
    end
    -- "Was steht an": Termin direkt in der Detailansicht oeffnen
    UI.OpenCalendarEvent = OpenEvent

    -- Raster: links Monatskarte (KW-Spalte + 7 Tage), rechts Tag und Demnaechst
    local CARDY, CARDH = -(TOOL + GAP), H - TOOL - GAP
    local KWW, CW = 24, 50
    local LW = 2 * PAD + KWW + 7 * CW
    local RX, RW = LW + GAP, W - LW - GAP
    local IW = RW - 2 * PAD
    local ICON, STEP = 14, 15

    -- ===== Werkzeugzeile =====
    local filterDefs = {
        {key = "holiday", label = "WoW-Events", color = TYPE_COLOR.HOLIDAY},
        {key = "guild", label = "Gilde", color = TYPE_COLOR.GUILD_EVENT},
        {key = "own", label = "Eigene", color = TYPE_COLOR.PLAYER},
        {key = "reset", label = "Resets", color = TYPE_COLOR.RAID_RESET},
    }
    local filterChecks = {}
    for _, f in ipairs(filterDefs) do
        local box = Kit:Check(list, {point = "TOPLEFT", x = 0, y = -1, label = f.label,
            tooltip = "Diese Art im Kalender zeigen oder ausblenden.",
            get = function() return Filters()[f.key] ~= false end,
            set = function(on) Filters()[f.key] = on and true or false end,
            onChange = function() refreshView() end})
        -- Beschriftung in der Farbe der Art: die Haekchen sind zugleich die Legende
        if box.label and box.label.SetTextColor then box.label:SetTextColor(f.color[1], f.color[2], f.color[3]) end
        filterChecks[#filterChecks + 1] = box
    end
    -- Termine entstehen nur im Addon (Nutzer-Wunsch 15.11.2026): "Termin erstellen" oeffnet
    -- das Formular fuer einen Gildenausflug (eigenes Ziel vorgewaehlt). Der WoW-Kalender
    -- wird nie geoeffnet.
    local BW = 140
    local createButton = ONE.Widgets:Button(list, T("Termin erstellen"), BW, TOOL, "TOPLEFT", W - 2 * BW - 8, 0, function()
        local dm = ONE.modules and ONE.modules.dungeons
        if dm and dm.PlanTrip then dm:PlanTrip()
        else ONE:Print(T("Termine planst du mit dem Modul Dungeons (Optionen › Dungeons).")) end
    end)
    local refreshButton = ONE.Widgets:Button(list, T("Jetzt aktualisieren"), BW, TOOL, "TOPLEFT", W - BW, 0, function()
        guild.Calendar:RequestRefresh()
    end)
    -- Status (z. B. "6 WoW-Events in diesem Monat") im Tooltip
    if refreshButton and refreshButton.SetScript then
        refreshButton:SetScript("OnEnter", function(self)
            if not GameTooltip then return end
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(guild.Calendar.status or T("Kalender wird geladen ..."))
            GameTooltip:Show()
        end)
        refreshButton:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    end
    -- Haekchen nach ihrer echten Textbreite nebeneinander (grosse Schrift / Englisch laufen nicht ineinander)
    local filterRoom = W - 2 * BW - 8 - GAP
    local function PlaceFilters()
        local widths, total = {}, 0
        for i, box in ipairs(filterChecks) do
            local label = box.label
            local w = label and label.GetStringWidth and label:GetStringWidth()
            if type(w) ~= "number" or w <= 0 then w = #(label and label.GetText and label:GetText() or "") * 7 end
            widths[i] = 26 + math.ceil(w)
            total = total + widths[i]
        end
        local space = math.max(4, math.min(16, math.floor((filterRoom - total) / math.max(1, #filterChecks - 1))))
        local x = 0
        for i, box in ipairs(filterChecks) do
            if box.ClearAllPoints then box:ClearAllPoints() end
            box:SetPoint("TOPLEFT", list, "TOPLEFT", x, -1)
            x = x + widths[i] + space
        end
    end
    PlaceFilters()

    -- ===== Monatskarte =====
    local monthCard = Kit:Card(list, 0, CARDY, LW, CARDH)
    local GX = PAD
    local gridRight = GX + KWW + 7 * CW
    local NAVY = -12
    -- Monat wechseln (der Client haelt Vormonat bis naechsten Monat vor).
    local function Move(delta)
        local y, m = Dates.Shift(view.year, view.month, delta)
        local now = Dates.Today(guild.Calendar)
        local distance = (y * 12 + m) - (now.year * 12 + now.month)
        if math.abs(distance) > 1 then return end
        view.year, view.month = y, m
        if selected.year ~= y or selected.month ~= m then
            selected.year, selected.month = y, m
            selected.day = (y == now.year and m == now.month) and now.day or 1
        end
        refreshView()
    end
    local prev = ONE.Widgets:Button(monthCard, "<", 26, 22, "TOPLEFT", GX, NAVY, function() Move(-1) end)
    local nextButton = ONE.Widgets:Button(monthCard, ">", 26, 22, "TOPLEFT", gridRight - 26, NAVY, function() Move(1) end)
    ONE.Widgets:Button(monthCard, T("Heute"), 64, 22, "TOPLEFT", gridRight - 26 - 6 - 64, NAVY, function()
        local now = Dates.Today(guild.Calendar)
        view.year, view.month = now.year, now.month
        selected.year, selected.month, selected.day = now.year, now.month, now.day
        refreshView()
    end)
    local monthLabel = Kit:Text(monthCard, "", "heading", "text", GX + 34, NAVY - 2, gridRight - GX - 34 - 100, "line")

    -- Kopfzeile: KW, Mo ... So (Wochenende in Nebentext-Farbe)
    local HEADY = -44
    local kwHead = Kit:Text(monthCard, "KW", "small", "soft", GX, HEADY, KWW)
    kwHead:SetJustifyH("CENTER")
    for i, name in ipairs(Dates.weekdaysShort) do
        local head = Kit:Text(monthCard, name, "label", i >= 6 and "soft" or "accent", GX + KWW + (i - 1) * CW, HEADY, CW - 2)
        head:SetJustifyH("CENTER")
    end

    local TOP = -64
    local CH = math.floor((CARDH + TOP - Kit.card.bottom) / 6)
    local kwLabels, cells = {}, {}
    for w = 1, 6 do
        local y = TOP - (w - 1) * CH
        local kw = Kit:Text(monthCard, "", "small", "soft", GX, y - math.floor(CH / 2) + 7, KWW)
        kw:SetJustifyH("CENTER")
        kwLabels[w] = kw
        cells[w] = {}
        for i = 1, 7 do
            local cell = CreateFrame("Button", nil, monthCard)
            cell:SetPoint("TOPLEFT", monthCard, "TOPLEFT", GX + KWW + (i - 1) * CW, y)
            cell:SetSize(CW - 2, CH - 2)
            cell.bg = cell:CreateTexture(nil, "BACKGROUND")
            cell.bg:SetAllPoints(cell)
            cell.sel = Kit:Selection(cell)
            cell.todayLine = cell:CreateTexture(nil, "ARTWORK")
            cell.todayLine:SetPoint("TOPLEFT", cell, "TOPLEFT", 0, 0)
            cell.todayLine:SetSize(CW - 2, 2)
            if ONE.Themes and ONE.Themes.RegisterRule then ONE.Themes:RegisterRule(cell.todayLine, "accent") end
            -- Tageszahl oben links, "+n" oben rechts, Symbole unten ueber dem Event-Streifen
            cell.num = Kit:Text(cell, "", "small", "text", 4, -3, CW - 30)
            cell.more = Kit:Text(cell, "", "small", "soft", 0, 0, 24)
            if cell.more.ClearAllPoints then cell.more:ClearAllPoints() end
            cell.more:SetPoint("TOPRIGHT", cell, "TOPRIGHT", -3, -3)
            cell.more:SetJustifyH("RIGHT")
            -- bis zu drei Symbole (Gildentermine zuerst), "+n" fuer mehr
            cell.icons = {}
            for l = 1, 3 do
                local icon = cell:CreateTexture(nil, "ARTWORK")
                icon:SetSize(ICON, ICON)
                icon:SetPoint("BOTTOMLEFT", cell, "BOTTOMLEFT", 3 + (l - 1) * STEP, 6)
                if icon.SetTexCoord then icon:SetTexCoord(.07, .93, .07, .93) end
                cell.icons[l] = icon
            end
            -- duenner Streifen: an diesem Tag laeuft ein WoW-Event
            cell.span = cell:CreateTexture(nil, "ARTWORK")
            cell.span:SetPoint("BOTTOMLEFT", cell, "BOTTOMLEFT", 0, 0)
            cell.span:SetSize(CW - 2, 3)
            cell:SetScript("OnClick", function(self)
                local d = self.date
                if not d then return end
                selected.year, selected.month, selected.day = d.year, d.month, d.day
                if not d.inMonth then
                    local now = Dates.Today(guild.Calendar)
                    if math.abs((d.year * 12 + d.month) - (now.year * 12 + now.month)) <= 1 then
                        view.year, view.month = d.year, d.month
                    end
                end
                refreshView()
            end)
            cell:SetScript("OnEnter", function(self)
                local d = self.date
                if not (d and GameTooltip) then return end
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText(string.format("%s, %d. %s %d", T(Dates.weekdaysLong[d.weekday]), d.day,
                    T(Dates.months[d.month]), d.year))
                GameTooltip:AddLine(T("Kalenderwoche %d", Dates.IsoWeek(d.year, d.month, d.day)), .8, .8, .8)
                for _, e in ipairs(GetDay(d.year, d.month, d.day)) do
                    local c = TypeColor(e)
                    GameTooltip:AddLine("|T" .. tostring(EntryIcon(e)) .. ":14|t " .. EntryTime(e) .. "  " .. e.title, c[1], c[2], c[3])
                end
                GameTooltip:Show()
            end)
            cell:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
            cells[w][i] = cell
        end
    end

    -- ===== Rechts oben: der ausgewaehlte Tag =====
    local DAYH = 158
    local dayCard = Kit:Card(list, RX, CARDY, RW, DAYH)
    local dayTitle = Kit:Text(dayCard, "", "heading", "text", PAD, -14, IW, "line")
    local daySub = Kit:Text(dayCard, "", "small", "soft", PAD, -36, IW, "line")
    local LISTY = -56
    local dayEntries = {}
    local TIMEW = 64
    local dayList = ONE.Kit:List(dayCard, {x = PAD, y = LISTY, width = IW, height = DAYH + LISTY - 10, rowHeight = 22,
        columns = {
            {key = "time", title = "ZEIT", width = TIMEW},
            {key = "title", title = "EINTRAG", width = IW - 24 - 6 - TIMEW - 8, indent = 20},
        },
        render = function(row, entry, c)
            if not row.icon then
                row.icon = row:CreateTexture(nil, "ARTWORK")
                row.icon:SetSize(16, 16)
                row.icon:SetPoint("LEFT", row, "LEFT", 6 + TIMEW + 8, 0)
                if row.icon.SetTexCoord then row.icon:SetTexCoord(.07, .93, .07, .93) end
            end
            row.icon:SetTexture(EntryIcon(entry))
            -- einzeilig; der volle Name steht im Tooltip der Zeile
            c.time:SetText(EntryTime(entry))
            Tint(c.time, "soft")
            c.title:SetText(entry.title)
            local col = TypeColor(entry)
            c.title:SetTextColor(col[1], col[2], col[3])
        end,
        onClick = function(_, entry) OpenEvent(entry) end,
        onEnter = function(row, entry)
            if not GameTooltip then return end
            GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
            GameTooltip:SetText(entry.title)
            GameTooltip:AddLine(EntryTime(entry) .. " · " .. T(TYPE_NAME[entry.calendarType] or "Termin"), .8, .8, .8)
            if entry.trip then
                GameTooltip:AddLine(entry.description or "", 1, 1, 1, true)
                GameTooltip:AddLine(T("Klicken: Ausflug öffnen (anmelden, Reisevorbereitung)"), .8, .8, .8)
            else
                GameTooltip:AddLine(T("Klicken für die Beschreibung"), .8, .8, .8)
            end
            GameTooltip:Show()
        end,
    })
    local empty = ONE.Widgets:EmptyState(dayCard,
        {x = PAD, y = LISTY, width = IW, height = 96, parentWidth = RW, parentHeight = DAYH},
        T("Kein Eintrag"),
        T("An diesem Tag steht nichts im Kalender."))

    -- ===== Rechts unten: Demnaechst und Was steht an =====
    local INFOH = CARDH - DAYH - GAP
    local info = Kit:Card(list, RX, CARDY - DAYH - GAP, RW, INFOH, "DEMNÄCHST")
    local okLH, smallH = pcall(info.body.LineHeight, info.body, "small")
    local lh = math.max(18, (okLH and type(smallH) == "number" and smallH or 16) + 2)
    local upcoming = {}
    for i = 1, 4 do upcoming[i] = Kit:Text(info, "", "small", "text", PAD, info.bodyY - (i - 1) * lh, IW, "line") end
    local secY = info.bodyY - 4 * lh - 8
    Kit:Section(info, "WAS STEHT AN", PAD, secY, IW)
    local feedRows = {}
    local ROWH = 20
    for i = 1, 3 do
        local ry = secY - 30 - (i - 1) * (ROWH + 1)
        if -ry + ROWH > INFOH - 8 then break end   -- nur Zeilen, die ganz in die Karte passen
        local b = CreateFrame("Button", nil, info)
        b:SetSize(IW, ROWH)
        b:SetPoint("TOPLEFT", info, "TOPLEFT", PAD, ry)
        b.icon = b:CreateTexture(nil, "ARTWORK")
        b.icon:SetSize(14, 14)
        b.icon:SetPoint("LEFT", b, "LEFT", 0, 0)
        if b.icon.SetTexCoord then b.icon:SetTexCoord(.07, .93, .07, .93) end
        b.text = Kit:Text(b, "", "small", "text", 20, -3, IW - 20)
        if ONE.Fit then ONE.Fit:Line(b.text, b) end
        if b.SetHighlightTexture then pcall(b.SetHighlightTexture, b, "Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD") end
        -- Eintrag mit eigener Oeffnen-Funktion (Termin, Ausflug) direkt dorthin, sonst Seite
        b:SetScript("OnClick", function(self) if self.open then self.open() elseif self.link then ONE.UI:OpenLink(self.link) end end)
        b.navi = FeedNavi(b, 46, 16)
        feedRows[#feedRows + 1] = b
    end

    -- ===== Detailansicht eines Termins (zurueck ueber den Fenster-Knopf "Zurück") =====
    local dcard = Kit:Card(detail, 0, 0, W, H)
    local DIW = W - 2 * PAD
    local detailTitle = Kit:Text(dcard, "", "heading", "text", PAD, -16, DIW, "line")
    local detailDate = Kit:Text(dcard, "", "small", "soft", PAD, -42, DIW, "wrap", 2)
    Kit:Section(dcard, "BESCHREIBUNG", PAD, -80, DIW)
    local ANSY = -(H - Kit.card.bottom - TOOL)
    local SCROLLY = -110
    local scrollH = -ANSY + SCROLLY - GAP
    -- Scrollbarer Beschreibungstext, damit auch lange Gildentermine passen.
    local scroll = CreateFrame("ScrollFrame", nil, dcard, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", dcard, "TOPLEFT", PAD, SCROLLY)
    scroll:SetSize(DIW - 24, scrollH)
    local child = CreateFrame("Frame", nil, scroll)
    child:SetSize(DIW - 32, scrollH)
    scroll:SetScrollChild(child)
    local description = Kit:Text(child, "", "body", "text", 0, 0, DIW - 32, "wrap", 0)

    -- Antworten (15.11.2026): Zusagen / Vielleicht / Absagen direkt hier statt im WoW-Kalender;
    -- eigener Stand links neben den Knoepfen
    local ABW = 120
    local answerButtons = {}
    local function Answer(kind)
        local event = selectedEvent
        if not event then return end
        guild.Calendar:Respond(event, kind, function(ok, msg)
            if not ok and msg then ONE:Print(msg) end
            refreshView()
        end)
    end
    for i, a in ipairs({{"yes", "Zusagen"}, {"maybe", "Vielleicht"}, {"no", "Absagen"}}) do
        local ax = W - PAD - (4 - i) * (ABW + 8) + 8
        answerButtons[i] = ONE.Widgets:Button(dcard, T(a[2]), ABW, TOOL, "TOPLEFT", ax, ANSY,
            function() Answer(a[1]) end, a[1] == "yes" and "primary" or nil)
    end
    local answerW = (W - PAD - 3 * (ABW + 8) + 8) - PAD - GAP
    local answerLine = Kit:Text(dcard, "", "small", "soft", PAD, ANSY, answerW, "wrap", 2)
    if answerLine.ClearAllPoints then answerLine:ClearAllPoints() end
    answerLine:SetPoint("LEFT", dcard, "TOPLEFT", PAD, ANSY - TOOL / 2)

    local function RefreshDetail()
        local event = selectedEvent
        if not event then
            detailTitle:SetText(T("Termin nicht mehr vorhanden"))
            detailDate:SetText(T("Bitte zur Übersicht zurückkehren."))
            description:SetText("")
        else
            local t = event.startTime
            detailTitle:SetText(event.title)
            if event.holiday then
                local e = event.endTime
                detailDate:SetText(string.format(T("WoW-Event · %02d.%02d.%04d, %02d:%02d Uhr"), t.monthDay, t.month, t.year, t.hour, t.minute)
                    .. (e and string.format(T(" bis %02d.%02d.%04d, %02d:%02d Uhr"), e.monthDay, e.month, e.year, e.hour, e.minute) or ""))
            else
                detailDate:SetText(string.format(T("%s · %02d.%02d.%04d um %02d:%02d Uhr"),
                    T(TYPE_NAME[event.calendarType] or "Termin"), t.monthDay, t.month, t.year, t.hour, t.minute))
            end
            local content
            if selectedError then
                content = selectedError
            elseif selectedDetails then
                local body = selectedDetails.description or ""
                content = body ~= "" and body or T("Für diesen Eintrag wurde keine Beschreibung hinterlegt.")
                if (selectedDetails.creator or "") ~= "" then
                    content = content .. "\n\n" .. T("Erstellt von: %s", selectedDetails.creator)
                end
            else
                content = T("Beschreibung wird geladen ...")
            end
            description:SetText(content)
        end
        local canAnswer = event and guild.Calendar.CanAnswer and guild.Calendar.CanAnswer(event)
        for _, b in ipairs(answerButtons) do if canAnswer then b:Show() else b:Hide() end end
        local status = canAnswer and guild.Calendar.StatusText(event)
        answerLine:SetText(canAnswer and (status and T("Dein Stand: %s", status) or T("Noch nicht geantwortet")) or "")
        local textH = description.GetStringHeight and description:GetStringHeight()
        child:SetHeight(math.max(scrollH, (type(textH) == "number" and textH or 0) + 10))
        scroll:SetVerticalScroll(0)
    end

    local function RefreshMonth()
        local now = Dates.Today(guild.Calendar)
        local distance = (view.year * 12 + view.month) - (now.year * 12 + now.month)
        if math.abs(distance) > 1 then
            view.year, view.month = now.year, now.month
            selected.year, selected.month, selected.day = now.year, now.month, now.day
        end
        PlaceFilters()
        monthLabel:SetText(T(Dates.months[view.month]) .. " " .. view.year)
        if distance <= -1 then prev:Hide() else prev:Show() end
        if distance >= 1 then nextButton:Hide() else nextButton:Show() end
        local weeks = Dates.MonthGrid(view.year, view.month)
        for w, week in ipairs(weeks) do
            kwLabels[w]:SetText(tostring(week.kw))
            for i, d in ipairs(week.days) do
                local cell = cells[w][i]
                cell.date = d
                local isToday = d.year == now.year and d.month == now.month and d.day == now.day
                local isSelected = d.year == selected.year and d.month == selected.month and d.day == selected.day
                cell.num:SetText(tostring(d.day))
                if isToday then Tint(cell.num, "accent")
                elseif d.inMonth then Tint(cell.num, "text")
                else Tint(cell.num, "soft", .55) end
                local shade = d.inMonth and (i >= 6 and .07 or .045) or .015
                Paint(cell.bg, 1, 1, 1, shade)
                cell.sel:Set(isSelected)
                if isToday then cell.todayLine:Show() else cell.todayLine:Hide() end
                local entries = GetDay(d.year, d.month, d.day)
                -- Symbole: Gildentermine, eigene, Resets und Beginn/Ende von WoW-Events;
                -- an Tagen dazwischen nur der Streifen
                local shown, running = {}, false
                for _, e in ipairs(entries) do
                    if e.holiday then running = true end
                    if not e.holiday or e.sequenceType ~= "ONGOING" then
                        if e.holiday then table.insert(shown, e) else table.insert(shown, 1, e) end
                    end
                end
                local dim = d.inMonth and 1 or .45
                for l, icon in ipairs(cell.icons) do
                    local e = shown[l]
                    if e then
                        icon:SetTexture(EntryIcon(e))
                        if icon.SetVertexColor then icon:SetVertexColor(dim, dim, dim) end
                        icon:Show()
                    else
                        icon:Hide()
                    end
                end
                cell.more:SetText(#shown > 3 and ("+" .. (#shown - 3)) or "")
                if running then
                    local c = TYPE_COLOR.HOLIDAY
                    cell.span:SetColorTexture(c[1], c[2], c[3], d.inMonth and .8 or .35)
                    cell.span:Show()
                else
                    cell.span:Hide()
                end
            end
        end

        -- Tagesansicht
        local sy, sm, sd = selected.year, selected.month, selected.day
        local wd = Dates.Weekday(sy, sm, sd)
        dayTitle:SetText(string.format("%s, %d. %s", T(Dates.weekdaysLong[wd]), sd, T(Dates.months[sm])))
        local isToday = sy == now.year and sm == now.month and sd == now.day
        daySub:SetText(isToday and T("KW %d · heute", Dates.IsoWeek(sy, sm, sd)) or T("KW %d", Dates.IsoWeek(sy, sm, sd)))
        dayEntries = GetDay(sy, sm, sd)
        dayList:SetItems(dayEntries)
        -- leerer Tag: Hinweis statt leerer Spaltenkoepfe
        if #dayEntries == 0 then empty:Show() dayList.box:Hide() else empty:Hide() dayList.box:Show() end

        -- Demnaechst: Gildentermine (14 Tage) und Beginn/Ende von WoW-Events (7 Tage)
        local items = {}
        if Filters().guild ~= false or Filters().own ~= false then
            for _, e in ipairs(guild.Calendar.events or {}) do
                local t = e.startTime
                local ewd = (t.year and Dates.Weekday(t.year, t.month, t.monthDay)) or nil
                items[#items + 1] = {sort = Dates.DayNumber(t.year or now.year, t.month, t.monthDay) * 10000 + (t.hour or 0) * 100 + (t.minute or 0),
                    text = string.format("%s %02d.%02d. %02d:%02d  %s", ewd and T(Dates.weekdaysShort[ewd]) or "",
                        t.monthDay, t.month, t.hour or 0, t.minute or 0, e.title)}
            end
        end
        if Filters().guild ~= false then
            for _, e in ipairs(UI.TripEntries()) do
                local t = e.startTime
                local ewd = Dates.Weekday(t.year, t.month, t.monthDay)
                items[#items + 1] = {sort = Dates.DayNumber(t.year, t.month, t.monthDay) * 10000 + t.hour * 100 + t.minute,
                    text = string.format("%s %02d.%02d. %02d:%02d  |cff73f273%s|r", T(Dates.weekdaysShort[ewd]),
                        t.monthDay, t.month, t.hour, t.minute, e.title)}
            end
        end
        if Filters().holiday ~= false then
            local base = Dates.DayNumber(now.year, now.month, now.day)
            for offset = 0, 7 do
                local y, m, dd = now.year, now.month, now.day + offset
                while dd > Dates.DaysInMonth(y, m) do dd = dd - Dates.DaysInMonth(y, m); y, m = Dates.Shift(y, m, 1) end
                for _, e in ipairs(GetDay(y, m, dd, true)) do
                    local word = e.holiday and ((e.sequenceType == "START" and offset > 0 and "beginnt")
                        or (e.sequenceType == "END" and "endet"))
                    if word then
                        local when = offset == 0 and T("heute") or offset == 1 and T("morgen")
                            or T(Dates.weekdaysShort[Dates.Weekday(y, m, dd)])
                        items[#items + 1] = {sort = (base + offset) * 10000 + 1,
                            text = "|cffff9e33" .. (word == "beginnt" and T("%s beginnt %s", e.title, when)
                                or T("%s endet %s", e.title, when)) .. "|r"}
                    end
                end
            end
        end
        table.sort(items, function(a, b) return a.sort < b.sort end)
        for i, line in ipairs(upcoming) do
            local it = items[i]
            if it then
                line:SetText(it.text)
            elseif i == 1 then
                line:SetText(T("Keine Gildentermine in den nächsten 14 Tagen."))
            else
                line:SetText("")
            end
        end
        for i, box in ipairs(filterChecks) do
            if box.Refresh then box:Refresh() end
            -- Legendenfarbe erneut setzen (ein Wechsel von Aussehen/Kontrast faerbt Texte nach Rolle um)
            local col = filterDefs[i].color
            if box.label and box.label.SetTextColor then box.label:SetTextColor(col[1], col[2], col[3]) end
        end
        local feed = ONE.UI.FeedItems and ONE.UI:FeedItems() or {}
        for i, row in ipairs(feedRows) do
            local it = feed[i]
            if it then
                row.icon:SetTexture(it.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
                row.icon:Show()
                row.text:SetText(it.text)
                row.link, row.open = it.link, it.open
                SetFeedNavi(row, it, IW - 20)
            elseif i == 1 then
                row.icon:Hide()
                row.text:SetText(T("Gerade steht nichts an."))
                row.link, row.open = nil, nil
                SetFeedNavi(row, nil, IW - 20)
            else
                row.icon:Hide() row.text:SetText("") row.link, row.open = nil, nil
                SetFeedNavi(row, nil, IW - 20)
            end
        end
    end

    refreshView = function()
        if showingDetails then
            list:Hide()
            detail:Show()
            RefreshDetail()
            return
        end
        detail:Hide()
        list:Show()
        RefreshMonth()
    end
    ONE.UI:RegisterBackHandler("calendar", function()
        return showingDetails
    end, function()
        showingDetails, selectedEvent = false, nil
        refreshView()
    end)
    UI.calendarLayout = {list = list, detail = detail, cards = {monthCard, dayCard, info}, detailCard = dcard,
        create = createButton, refresh = refreshButton}
    return refreshView
end

-- Klassensymbol aus Blizzards Klassen-Atlas (falls vorhanden)
local CLASS_ATLAS = "Interface\\GLUES\\CHARACTERCREATE\\UI-CHARACTERCREATE-CLASSES"
local function SetClassIcon(tex, class)
    local c = CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[class]
    if c then
        tex:SetTexture(CLASS_ATLAS)
        if tex.SetTexCoord then tex:SetTexCoord(c[1], c[2], c[3], c[4]) end
        tex:Show()
    else
        tex:Hide()
    end
end
UI.SetClassIcon = SetClassIcon

local function GuildMotd()
    if type(GetGuildRosterMOTD) ~= "function" then return "" end
    local ok, text = pcall(GetGuildRosterMOTD)
    return ok and type(text) == "string" and text or ""
end

-- Seitenanfang der Gilde-Seiten: mit Symbolleiste steht Name/Zahlen in der Kopfzeile und die
-- Seite ist um 46 angehoben (Inhalt ab y = -46, wie y = 0 einer normalen Seite). Ohne Leiste
-- stehen Titel und Zahlen oben, die Karten darunter.
local GUILD_LIFT, HEAD_H = 46, 52
local function GuildPage(panel, id, title, sub)
    local Kit = ONE.Kit
    local W = Kit.page.width
    local titleText = Kit:Text(panel, title or "", "heading", "text", 0, -4, W, "line")
    local subText = Kit:Text(panel, "", "small", "soft", 0, -30, W, "line")
    local lifted = ONE.UI.LiftPage and ONE.UI:LiftPage(panel, GUILD_LIFT)
    if lifted then
        ONE.UI:RetireButtons(titleText, subText)
        return {lifted = true, top = -GUILD_LIFT, height = Kit.page.height, title = titleText, sub = subText}
    end
    return {lifted = false, top = -HEAD_H, height = Kit.page.height - HEAD_H, title = titleText, sub = subText}
end
UI.GuildPage = GuildPage

-- Gildenuebersicht (Neuaufbau 06.12.2026): links "Jetzt online" als grosse Karte mit Liste
-- (Klasse, Stufe, Gebiet, Navi-Pfeil) und den Knoepfen Weltkarte/Gildenfenster, rechts die
-- Nachricht des Tages (nur wenn es eine gibt) und "In der Gilde los".
function UI:BuildGuild(panel)
    local Kit = ONE.Kit
    local W, GAP, PAD = Kit.page.width, Kit.page.gap, Kit.card.pad
    local page = GuildPage(panel, "guild")
    local sidebar = page.lifted
    if sidebar then
        local views={{key="guild",label="Übersicht"},{key="guild-members",label="Mitglieder"}}
        -- Gildenchronik (Chronicle.lua) als dritte Ansicht
        if guild.Chronicle and guild.Chronicle.BuildView then views[#views+1]={key="guild-chronicle",label="Chronik"} end
        -- Bankrechte (BankRights.lua): alle Raenge und Faecher als eine Tabelle
        if guild.BankRights then views[#views+1]={key="guild-bank",label="Bankrechte"} end
        ONE.UI:SetViews("guild",views,"guild")
        for _,it in ipairs(ONE.UI.viewSets.guild.items) do
            it.onClick=function(key)
                if key=="guild-members" and guild.Roster then guild.Roster:Request() end
                ONE.UI:Navigate(key)
            end
        end
    end
    local Y0, CH = page.top, page.height
    local LW = 430
    local RX, RW = LW + GAP, W - LW - GAP

    -- ===== Links: Jetzt online =====
    local left = Kit:Card(panel, 0, Y0, LW, CH, "JETZT ONLINE")
    local IW = LW - 2 * PAD
    local ACTY = -(CH - Kit.card.bottom - ONE.Geometry.tokens.actionHeights.compact)
    local NAMEW, LVW, NAVW = 140, 36, 28
    local ZONEW = IW - 24 - 6 - NAMEW - LVW - NAVW - 3 * 8
    local listOpts={x=PAD,y=left.bodyY,width=IW,height=-ACTY-8+left.bodyY,rowHeight=24,
        columns={
            {key="name",title="NAME",width=NAMEW,indent=22},
            {key="level",title="STUFE",width=LVW,align="CENTER"},
            {key="zone",title="GEBIET",width=ZONEW},
            {key="live",title="NAVI",width=NAVW,align="CENTER"},
        },
        render=function(row,m,cells)
            if not row.classIcon then
                row.classIcon=row:CreateTexture(nil,"ARTWORK")
                row.classIcon:SetSize(18,18)
                row.classIcon:SetPoint("LEFT",row,"LEFT",4,0)
            end
            SetClassIcon(row.classIcon,m.class)
            cells.name:SetText(m.name:match("^[^-]+") or m.name)
            local r,g,b=UI.ClassColor(m.class)
            cells.name:SetTextColor(r,g,b)
            cells.level:SetText(m.level>0 and m.level or "")
            Tint(cells.level,"text")
            cells.zone:SetText(m.zone~="" and m.zone or "–")
            Tint(cells.zone,"soft")
            -- kleiner Navi-Pfeil (Klick nur auf den Pfeil startet das Navi)
            local live=guild.Pins and guild.Pins:GetPeer(m.name)
            cells.live:SetText("")
            if not row.navi then
                row.navi=ONE.Widgets:NaviArrow(row,16,"CENTER",0,0,function(self)
                    local navi=ONE.modules and ONE.modules.nav
                    if self.member and navi and navi.StartTo then navi:StartTo(self.member) ONE.UI:Refresh() end
                end,function(self) return T("Navi zu %s",(self.member or ""):match("^[^-]+") or "") end)
                if row.navi.ClearAllPoints then row.navi:ClearAllPoints() end
                row.navi:SetPoint("CENTER",cells.live,"CENTER",0,0)
            end
            row.navi.member=m.name
            if live then row.navi:Show() else row.navi:Hide() end
        end,
        -- Klick (links oder rechts) auf ein Mitglied: Namens-Menue (Navi, Fluestern, Einladen …)
        onClick=function(row,m)
            if ONE.PlayerMenu then ONE.PlayerMenu:Open(row,m.name,{online=m.online~=false}) end
        end,
        onEnter=function(row,m)
            if not GameTooltip then return end
            GameTooltip:SetOwner(row,"ANCHOR_RIGHT")
            GameTooltip:SetText(m.name:match("^[^-]+") or m.name)
            GameTooltip:AddLine(m.level.." "..m.classLabel.." · "..m.rank,1,1,1)
            if m.zone~="" then GameTooltip:AddLine(m.zone,1,1,1) end
            if guild.Pins and guild.Pins:GetPeer(m.name) then
                GameTooltip:AddLine(T("Pfeil: Navi zu diesem Mitglied"),.4,1,.6)
            end
            GameTooltip:AddLine(T("Klick: Navi, Flüstern, Einladen …"),.8,.8,.8)
            GameTooltip:Show()
        end,
    }
    local list=ONE.Kit:List(left,listOpts)
    local noneOnline=Kit:Text(left,"","small","soft",PAD+6,left.bodyY-30,IW-12,"wrap",3)
    -- Knoepfe unten in der Karte; ohne Symbolleiste zusaetzlich "Alle Mitglieder"
    local actions={{T("Weltkarte"),function() if guild.Pins then guild.Pins:OpenMap() end end}}
    if not sidebar then
        actions[#actions+1]={T("Alle Mitglieder"),function()
            if guild.Roster then guild.Roster:Request() end
            ONE.UI:Navigate("guild-members")
        end}
    end
    actions[#actions+1]={T("Gildenfenster"),function() if guild.Roster then guild.Roster:OpenNativeGuildUI() end end}
    local ABW=math.min(ONE.Geometry.tokens.actionWidths.compact,math.floor((IW-(#actions-1)*8)/#actions))
    for i,a in ipairs(actions) do
        ONE.Widgets:ActionButton(left,a[1],{x=PAD+(i-1)*(ABW+8),y=ACTY,width=ABW},a[2],"secondary","compact","left")
    end
    -- "Meine Position teilen" steht in Optionen › Teilen

    -- ===== Rechts: Nachricht des Tages (nur wenn vorhanden) und In der Gilde los =====
    local RIW = RW - 2 * PAD
    local motdCard = Kit:Card(panel, RX, Y0, RW, 100, "NACHRICHT DES TAGES")
    local MOTD_LINES = 4
    local motdText = Kit:Text(motdCard, "", "body", "soft", PAD, motdCard.bodyY, RIW, "wrap", MOTD_LINES)
    local motdFull = ""
    -- sehr lange Nachricht: ganzer Text im Tooltip
    if motdCard.EnableMouse then motdCard:EnableMouse(true) end
    motdCard:SetScript("OnEnter", function(self)
        if not GameTooltip or motdFull == "" then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(T("Nachricht des Tages"))
        GameTooltip:AddLine(motdFull, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    motdCard:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    motdCard:Hide()

    local feedCard = Kit:Card(panel, RX, Y0, RW, CH, "IN DER GILDE LOS")
    local FEEDH = 38
    local feedRows={}
    for i=1,math.floor((CH+feedCard.bodyY-Kit.card.bottom)/FEEDH) do
        local b=CreateFrame("Button",nil,feedCard)
        b:SetSize(RIW,FEEDH-2)
        b:SetPoint("TOPLEFT",feedCard,"TOPLEFT",PAD,feedCard.bodyY-(i-1)*FEEDH)
        b.icon=b:CreateTexture(nil,"ARTWORK")
        b.icon:SetSize(24,24)
        b.icon:SetPoint("LEFT",b,"LEFT",0,0)
        if b.icon.SetTexCoord then b.icon:SetTexCoord(.07,.93,.07,.93) end
        -- bis zu zwei Zeilen, senkrecht mittig neben dem Symbol; der ganze Text im Tooltip
        b.text=Kit:Text(b,"","small","text",30,0,RIW-30)
        if b.text.ClearAllPoints then b.text:ClearAllPoints() end
        b.text:SetPoint("LEFT",b,"LEFT",30,0)
        if b.text.SetWordWrap then b.text:SetWordWrap(true) end
        if b.text.SetMaxLines then b.text:SetMaxLines(2) end
        if b.SetHighlightTexture then pcall(b.SetHighlightTexture,b,"Interface\\QuestFrame\\UI-QuestTitleHighlight","ADD") end
        b:SetScript("OnClick",function(self) if self.open then self.open() elseif self.link then ONE.UI:OpenLink(self.link) end end)
        b:SetScript("OnEnter",function(self)
            if not (GameTooltip and self.full) then return end
            GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
            GameTooltip:SetText(self.full,1,1,1,1,true)
            if self.open or self.link then GameTooltip:AddLine(T("Klicken zum Öffnen"),.8,.8,.8) end
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave",function() if GameTooltip then GameTooltip:Hide() end end)
        b.navi=FeedNavi(b,56,22)
        feedRows[i]=b
    end
    local quiet=Kit:Text(feedCard,"Gerade steht nichts an. Gildentermine, Gruppengesuche und fällige Lehrerbesuche erscheinen hier.",
        "small","soft",PAD,feedCard.bodyY,RIW,"wrap",0)

    -- Rechte Spalte anordnen: mit Nachricht des Tages oben eine passende Karte, der Rest fuer die Neuigkeiten
    local function PlaceRight(motd)
        local fy, fh = Y0, CH
        if motd ~= "" then
            local okLH, lh = pcall(motdCard.body.LineHeight, motdCard.body, "body")
            if not okLH or type(lh) ~= "number" then lh = 18 end
            local th = motdText.GetStringHeight and motdText:GetStringHeight()
            if type(th) ~= "number" or th <= 0 then th = lh end
            local mh = math.ceil(-motdCard.bodyY + math.min(th, MOTD_LINES * lh) + 14)
            motdCard:SetHeight(mh)
            motdCard:Show()
            fy, fh = Y0 - mh - GAP, CH - mh - GAP
        else
            motdCard:Hide()
        end
        feedCard:ClearAllPoints()
        feedCard:SetPoint("TOPLEFT", panel, "TOPLEFT", RX, fy)
        feedCard:SetHeight(fh)
        feedCard.cardHeight = fh
        return math.floor((fh + feedCard.bodyY - Kit.card.bottom) / FEEDH)
    end

    UI.guildLayout = {panel = panel, top = Y0, height = CH, cards = {left, motdCard, feedCard}}
    return function()
        local info = guild.Guild:GetInfo()
        local online = guild.Roster and guild.Roster:OnlineCount() or 0
        local live = guild.Presence and #guild.Presence:ActivePeers() or 0
        page.title:SetText(info.name ~= "" and info.name or T("Keine Gilde"))
        local parts = {}
        if info.rank ~= "" then parts[#parts+1] = info.rank end
        parts[#parts+1] = T("%s Mitglieder", tostring(info.members or "–"))
        parts[#parts+1] = T("%d online", online)
        if live > 0 then parts[#parts+1] = T("%d teilen Position", live) end
        page.sub:SetText(table.concat(parts, "  ·  "))
        if sidebar then ONE.UI:SetContext("guild", (info.name ~= "" and (info.name .. "  ·  ") or "") .. table.concat(parts, "  ·  ")) end
        motdFull = GuildMotd()
        motdText:SetText(motdFull)
        local fit = PlaceRight(motdFull)
        -- Online-Liste: wer Position teilt zuerst, dann nach Name
        local items = {}
        for _, member in ipairs(guild.Roster and guild.Roster:Members() or {}) do
            if member.online then items[#items+1] = member end
        end
        local function Live(x) return guild.Pins and guild.Pins:GetPeer(x.name) and 1 or 0 end
        table.sort(items, function(a, b)
            local la, lb = Live(a), Live(b)
            if la ~= lb then return la > lb end
            return string.lower(a.name) < string.lower(b.name)
        end)
        if left.title then left.title:SetText(T("JETZT ONLINE (%d)", #items)) end
        list:SetItems(items)
        noneOnline:SetText(#items == 0 and T("Gerade ist niemand aus der Gilde online.") or "")
        -- Neuigkeiten (so viele, wie in die Karte passen)
        local feed = ONE.UI.FeedItems and ONE.UI:FeedItems() or {}
        for i, row in ipairs(feedRows) do
            local it = i <= fit and feed[i] or nil
            if it then
                row.icon:SetTexture(it.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
                row.text:SetText(it.text)
                row.full = it.text
                row.link, row.open = it.link, it.open
                SetFeedNavi(row, it, RIW - 30)
                row:Show()
            else
                SetFeedNavi(row, nil, RIW - 30)
                row.full = nil
                row:Hide()
            end
        end
        if #feed == 0 then quiet:Show() else quiet:Hide() end
    end
end

-- Eigene Unterseite statt einer weiteren Registerkarte: uebersichtliche Zentrale.

-- Komplettes Gildenverzeichnis: echte Serverdaten, keine Demo-Zeilen.
function UI.ClassColor(class)
    if C_ClassColor and type(C_ClassColor.GetClassColor)=="function" and class and class~="" then
        local ok,color=pcall(C_ClassColor.GetClassColor,class)
        if ok and color and color.GetRGB then return color:GetRGB() end
    end
    local c=RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    if c then return c.r,c.g,c.b end
    return 1,1,1
end

-- Mitgliederverzeichnis: oben Suche, "Nur online" und Gildenfenster, darunter eine Karte mit der
-- Tabelle (Sortierung per Klick auf die Spaltenkoepfe, Scrollleiste statt Blaettern).
function UI:BuildGuildMembers(panel)
    local Kit = ONE.Kit
    local W, GAP, PAD = Kit.page.width, Kit.page.gap, Kit.card.pad
    local TOOL = Kit.page.toolbarH
    local page = GuildPage(panel, "guild-members", "Gildenmitglieder")
    local Y0, CH = page.top, page.height
    -- Werkzeugzeile: Suche, Filter, Blizzard-Gildenfenster
    local okSearch,search=pcall(CreateFrame,"EditBox",nil,panel,"SearchBoxTemplate")
    if not okSearch or not search then
        search=CreateFrame("EditBox",nil,panel)
        if search.SetFontObject and GameFontHighlight then search:SetFontObject(GTFont_GameFontHighlight) end
    end
    search:SetSize(220,22)
    search:SetPoint("TOPLEFT",panel,"TOPLEFT",6,Y0-2)
    search:SetAutoFocus(false)
    local onlineOnly=false
    local function Changed() ONE.UI:Refresh() end
    local check=Kit:Check(panel,{point="TOPLEFT",x=240,y=Y0-1,label="Nur online",
        get=function() return onlineOnly end,
        set=function(on) onlineOnly=on and true or false end,
        onChange=Changed})
    local manage=ONE.Widgets:ActionButton(panel,T("Gildenfenster"),{x=0,y=Y0,width=W},function()
        if guild.Roster then guild.Roster:OpenNativeGuildUI() end
    end,"secondary","compact","right")
    if manage.SetScript then
        manage:SetScript("OnEnter",function(self)
            if not GameTooltip then return end
            GameTooltip:SetOwner(self,"ANCHOR_TOP")
            GameTooltip:SetText(T("Öffne die Blizzard-Gildenverwaltung mit J. Geschützte Rang- und Rechteaktionen bleiben dort."),1,1,1,1,true)
            GameTooltip:Show()
        end)
        manage:SetScript("OnLeave",function() if GameTooltip then GameTooltip:Hide() end end)
    end
    -- Gilde im WoW-Forever-Arsenal (07.12.2026): Link zum Kopieren, links neben „Gildenfenster“
    if ONE.Armory then
        local cw=ONE.Geometry.tokens.actionWidths.compact or 176
        local arsenal=ONE.Widgets:ActionButton(panel,T("Im Arsenal"),{x=0,y=Y0,width=W-cw-GAP},function()
            ONE.Armory:ShowGuild()
        end,"secondary","compact","right")
        if arsenal and arsenal.SetScript then
            arsenal:SetScript("OnEnter",function(self)
                if not GameTooltip then return end
                GameTooltip:SetOwner(self,"ANCHOR_TOP")
                GameTooltip:SetText(T("Link zur Seite deiner Gilde auf armorywowforever.com (zum Kopieren). Einzelne Mitglieder: Rechtsklick auf den Namen."),1,1,1,1,true)
                GameTooltip:Show()
            end)
            arsenal:SetScript("OnLeave",function() if GameTooltip then GameTooltip:Hide() end end)
        end
        page.arsenal=arsenal
    end
    -- ohne Symbolleiste: Zahlen stehen oben unter dem Titel (page.sub)
    local cardY,cardH=Y0-TOOL-GAP,CH-TOOL-GAP
    local card=Kit:Card(panel,0,cardY,W,cardH)
    local IW=W-2*PAD
    local usable=IW-24
    local NAMEW,LVW,CLASSW,RANKW=150,40,110,150
    local sortKey,ascending="name",true
    local list
    list=ONE.Kit:List(card,{x=PAD,y=-12,width=IW,height=cardH-24,rowHeight=22,
        columns={
            {key="name",title="NAME",width=NAMEW,indent=16},
            {key="level",title="STUFE",width=LVW,align="CENTER"},
            {key="class",title="KLASSE",width=CLASSW},
            {key="rank",title="RANG",width=RANKW},
            {key="zone",title="GEBIET",width=usable-6-NAMEW-LVW-CLASSW-RANKW-4*8},
        },
        render=function(row,m,cells)
            if not row.dot then
                row.dot=row:CreateTexture(nil,"ARTWORK")
                row.dot:SetSize(10,10)
                row.dot:SetPoint("LEFT",row,"LEFT",6,0)
            end
            local ok=pcall(row.dot.SetTexture,row.dot,m.online and "Interface\\FriendsFrame\\StatusIcon-Online"
                or "Interface\\FriendsFrame\\StatusIcon-Offline")
            if not ok then row.dot:SetColorTexture(m.online and .3 or .4,m.online and .9 or .4,m.online and .4 or .4,1) end
            cells.name:SetText(m.name:match("^[^-]+") or m.name)
            cells.level:SetText(m.level>0 and m.level or "")
            cells.class:SetText(m.classLabel)
            cells.rank:SetText(m.rank)
            cells.zone:SetText(m.online and (m.zone~="" and m.zone or "–") or T("offline"))
            local r,g,b=UI.ClassColor(m.class)
            local dim=m.online and 1 or .55
            cells.name:SetTextColor(r*dim,g*dim,b*dim)
            -- online: normale Schrift, offline: abgeblendeter Nebentext
            for _,key in ipairs({"level","class","rank","zone"}) do
                if m.online then Tint(cells[key],"text") else Tint(cells[key],"soft",.65) end
            end
        end,
        onSort=function(key,asc) sortKey,ascending=key,asc ONE.UI:Refresh() end,
        onEnter=function(row,m)
            if not GameTooltip then return end
            GameTooltip:SetOwner(row,"ANCHOR_RIGHT")
            GameTooltip:SetText(m.name:match("^[^-]+") or m.name)
            GameTooltip:AddLine(m.level.." "..m.classLabel.." · "..m.rank,1,1,1)
            GameTooltip:AddLine(m.online and T("Online · %s", m.zone~="" and m.zone or T("Ort unbekannt")) or T("Offline"),.8,.8,.8)
            local peer=guild.Pins and guild.Pins:GetPeer(m.name)
            if peer then GameTooltip:AddLine(T("Guild Trip: Live-Position geteilt"),.4,1,.6) end
            GameTooltip:AddLine(T("Klick: Navi, Flüstern, Einladen …"),.8,.8,.8)
            GameTooltip:Show()
        end,
        onClick=function(row,m)
            if ONE.PlayerMenu then ONE.PlayerMenu:Open(row,m.name,{online=m.online}) end
        end,
    })
    if search.HookScript then search:HookScript("OnTextChanged",Changed) end
    local function Value(m,key)
        if key=="level" then return m.level or 0 end
        return string.lower(tostring(m[key=="class" and "classLabel" or key] or ""))
    end
    UI.membersLayout={panel=panel,top=Y0,height=CH,cards={card},manage=manage}
    return function()
        local all=guild.Roster:Members()
        local query=string.lower(search.GetText and search:GetText() or "")
        local items,online={},0
        for _,m in ipairs(all) do
            if m.online then online=online+1 end
            local hay=string.lower(m.name.." "..m.zone.." "..m.classLabel.." "..m.rank)
            if (not onlineOnly or m.online) and (query=="" or hay:find(query,1,true)) then
                items[#items+1]=m
            end
        end
        table.sort(items,function(a,b)
            if sortKey=="name" and a.online~=b.online then return a.online end
            local va,vb=Value(a,sortKey),Value(b,sortKey)
            if va==vb then return string.lower(a.name)<string.lower(b.name) end
            if ascending then return va<vb else return va>vb end
        end)
        list:SetItems(items)
        if check.Refresh then check:Refresh() end
        page.sub:SetText((query~="" or onlineOnly) and T("%d Mitglieder · %d online · %d angezeigt", #all, online, #items)
            or T("%d Mitglieder · %d online", #all, online))
        if page.lifted then ONE.UI:SetContext("guild-members", page.sub:GetText()) end
    end
end

-- Erinnerungszeiten: Baustein in Optionen › Erinnerungen (0.6.9, frueher eigene Unterseite).
-- Optionen-Raster (06.12.2026): links Beschriftung mit Erklaerung und Stand (waechst mit), rechts ab
-- controlX die Bedienelemente untereinander – Schnellauswahl, eigene Minuten, aktive Zeiten (zwei
-- Spalten, Klick entfernt), "Standard wiederherstellen" und die Rueckmeldung. Knoepfe 26 hoch, 12 Abstand.
function UI:BuildReminderSettings(panel, W)
    local Kit = ONE.Kit
    W = W or 520
    local c = (ONE.UI and ONE.UI.OptionColumns) and ONE.UI.OptionColumns(W)
        or {labelX = 4, labelW = math.floor(W * .5) - 20, controlX = math.floor(W * .5), controlW = W - math.floor(W * .5) - 4}
    local G = (ONE.UI and ONE.UI.OPTION_GRID) or {buttonH = 26, buttonGap = 12, labelY = 5}
    local BH, VGAP, HGAP, CAP = G.buttonH or 26, G.buttonGap or 12, 8, 18
    local CX, CWD = c.controlX, c.controlW
    panel.cols = c
    panel.label = Kit:Text(panel, "Erinnerungszeiten", "body", "text", c.labelX, -(G.labelY or 5), c.labelW, "wrap")
    -- Erklaerung und Stand als Nebentext unter der Beschriftung (das Raster setzt ihn darunter)
    panel.note = Kit:Text(panel, "", "small", "soft", c.labelX, -24, c.labelW, "wrap")
    local hint = T("Wähle bis zu acht Zeitpunkte (0 = Terminbeginn, maximal 1440 Minuten).")

    local refreshView
    local function Relayout()
        if ONE.UI and ONE.UI.Refresh and ONE.UI.optionsCategory then ONE.UI:Refresh() else refreshView() end
    end
    local feedbackText = ""
    local function Feedback(text) feedbackText = text or "" end
    local function AddValue(value)
        local success, err = guild.Reminders:AddThreshold(value)
        Feedback(success and T("Erinnerung bei %d Minuten hinzugefügt.", value) or T(err or T("Ungültige Eingabe.")))
        Relayout()
        return success
    end
    local function Caption(text, y) return Kit:Text(panel, text, "small", "soft", CX, y, CWD, "line") end

    -- 1) Schnellauswahl (Minuten vorher)
    local y = 0
    Caption("Schnellauswahl (Minuten vorher):", y)
    y = y - CAP
    local quick = {60, 30, 15, 5, 0}
    local QW = math.floor((CWD - (#quick - 1) * HGAP) / #quick)
    for i, minutes in ipairs(quick) do
        local b = ONE.Widgets:Button(panel, tostring(minutes), QW, BH, "TOPLEFT", CX + (i - 1) * (QW + HGAP), y, function() AddValue(minutes) end)
        if b.SetScript then
            b:SetScript("OnEnter", function(self)
                if not GameTooltip then return end
                GameTooltip:SetOwner(self, "ANCHOR_TOP")
                GameTooltip:SetText(minutes == 0 and T("Zum Terminbeginn") or T("%d Minuten vorher", minutes))
                GameTooltip:Show()
            end)
            b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
        end
    end
    y = y - BH - VGAP

    -- 2) Eigene Minuten
    Caption("Eigene Minuten:", y)
    y = y - CAP
    local entry = CreateFrame("EditBox", nil, panel, "InputBoxTemplate")
    entry:SetSize(64, BH)
    entry:SetPoint("TOPLEFT", panel, "TOPLEFT", CX + 6, y)
    entry:SetAutoFocus(false)
    entry:SetNumeric(true)
    entry:SetMaxLetters(4)
    local function ApplyEntry()
        local raw = entry:GetText() or ""
        local number = tonumber(raw)
        if raw == "" or not number then
            Feedback(T("Bitte eine Minutenanzahl eingeben."))
            Relayout()
            return
        end
        if AddValue(number) then
            entry:SetText("")
            entry:ClearFocus()
        end
    end
    entry:SetScript("OnEnterPressed", ApplyEntry)
    entry:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    ONE.Widgets:Button(panel, T("Hinzufügen"), CWD - 70 - HGAP, BH, "TOPLEFT", CX + 70 + HGAP, y, ApplyEntry)
    y = y - BH - VGAP

    -- 3) Aktive Zeiten: zwei Spalten, Klick entfernt
    Caption("Aktive Zeiten – zum Entfernen anklicken:", y)
    local activeTop = y - CAP
    local AW = math.floor((CWD - HGAP) / 2)
    local rows = {}
    for i = 1, 8 do
        local col, line = (i - 1) % 2, math.floor((i - 1) / 2)
        rows[i] = ONE.Widgets:Button(panel, "", AW, BH, "TOPLEFT", CX + col * (AW + HGAP), activeTop - line * (BH + HGAP), function()
            local value = guild.Reminders:GetThresholds()[i]
            if value ~= nil then
                guild.Reminders:RemoveThreshold(value)
                Feedback(T("Erinnerung bei %d Minuten entfernt.", value))
                Relayout()
            end
        end)
        if rows[i].SetScript then
            rows[i]:SetScript("OnEnter", function(self)
                if not GameTooltip then return end
                GameTooltip:SetOwner(self, "ANCHOR_TOP")
                GameTooltip:SetText(T("Klicken: diese Erinnerung entfernen"))
                GameTooltip:Show()
            end)
            rows[i]:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
        end
    end

    -- 4) Standard und Rueckmeldung: ruecken unter die letzte aktive Zeile
    local reset = ONE.Widgets:Button(panel, T("Standard wiederherstellen"), math.min(240, CWD), BH, "TOPLEFT", CX, activeTop, function()
        guild.Reminders:ResetThresholds()
        Feedback(T("Standardzeiten (60, 15, 5, 0) wiederhergestellt."))
        Relayout()
    end)
    local feedback = Kit:Text(panel, "", "small", "soft", CX, activeTop, CWD, "wrap", 2)

    refreshView = function()
        local values = guild.Reminders:GetThresholds()
        for i, button in ipairs(rows) do
            local value = values[i]
            if value ~= nil then
                button:SetText(value == 0 and T("Zum Terminbeginn") or T("%d Min. vorher", value))
                button:Show()
            else
                button:Hide()
            end
        end
        local lines = math.ceil(math.min(#values, 8) / 2)
        local ry = activeTop - lines * (BH + HGAP) - (lines > 0 and (VGAP - HGAP) or 0)
        if reset.ClearAllPoints then reset:ClearAllPoints() end
        reset:SetPoint("TOPLEFT", panel, "TOPLEFT", CX, ry)
        local fy = ry - BH - 6
        if feedback.ClearAllPoints then feedback:ClearAllPoints() end
        feedback:SetPoint("TOPLEFT", panel, "TOPLEFT", CX, fy)
        feedback:SetText(feedbackText)
        local fh = 0
        if feedbackText ~= "" then
            fh = feedback.GetStringHeight and feedback:GetStringHeight()
            if type(fh) ~= "number" or fh <= 0 then fh = 16 end
        end
        panel.controlH = math.ceil(-fy + fh)
        panel.note:SetText(hint .. "\n\n" .. (#values == 0 and T("Keine Zeiten ausgewählt: Es werden keine Kalendererinnerungen gesendet.")
            or T("Aktiv: %d von 8 möglichen Erinnerungszeiten.", #values)))
    end
    return refreshView
end

-- Kachel fuer die ONE-Startseite: Gildenname, wer online ist, wer live teilt.
local function GuildTile(card, body)
    local name = body:Text("", "body", "text")
    local status = body:Text("", "small", "soft")
    body:Action(T("Gildenübersicht"), function()
        if not ONE.UI:OpenLink("guild") then ONE:Print(T("Das Gildenmodul ist nicht installiert.")) end
    end)
    return function()
        if IsInGuild and IsInGuild() then
            local guildName = (GetGuildInfo and GetGuildInfo("player")) or nil
            name:SetText(guildName or T("Gildeninformationen werden geladen ..."))
            local online = guild.Roster and guild.Roster:OnlineCount() or 0
            local live = guild.Presence and #guild.Presence:ActivePeers() or 0
            status:SetText(T("%d online · %d mit Live-Position", online, live))
        else
            name:SetText(T("Noch keine Gilde"))
            status:SetText(T("Hier erscheinen deine Gildendaten."))
        end
    end
end

function UI:RegisterTabs()
    if ONE.UI and ONE.UI.AddFeed then
        ONE.UI:AddFeed("calendar", function()
            local now = guild.Calendar:GetCurrentTime()
            if not now then return {} end
            local today = Dates.DayNumber(now.year, now.month, now.monthDay)
            local out = {}
            for _, e in ipairs(guild.Calendar.events or {}) do
                local t = e.startTime or {}
                local day = t.month and Dates.DayNumber(t.year or now.year, t.month, t.monthDay) or nil
                if day and day >= today and day - today <= 7 then
                    local when = day == today and T("heute") or day == today + 1 and T("morgen")
                        or T(Dates.weekdaysShort[Dates.Weekday(t.year or now.year, t.month, t.monthDay)])
                    out[#out + 1] = {icon = e.icon or "Interface\\Icons\\INV_Misc_PocketWatch_01", link = "calendar",
                        open = function()
                            ONE.UI:OpenLink("calendar")
                            if UI.OpenCalendarEvent then UI.OpenCalendarEvent(e) end
                        end,
                        sort = 10 + (day - today) / 10, text = string.format("%s %02d:%02d  %s", when, t.hour or 0, t.minute or 0, e.title or "")}
                end
            end
            -- Gildenausfluege der naechsten 7 Tage, mit Navi zum Treffpunkt
            for _, e in ipairs(UI.TripEntries()) do
                local t, trip = e.startTime, e.tripData
                local day = Dates.DayNumber(t.year, t.month, t.monthDay)
                if day >= today and day - today <= 7 then
                    local when = day == today and T("heute") or day == today + 1 and T("morgen")
                        or T(Dates.weekdaysShort[Dates.Weekday(t.year, t.month, t.monthDay)])
                    local item = {icon = TYPE_ICON.GUILDTRIP, link = "trips", open = function() OpenTrip(e) end, sort = 10 + (day - today) / 10,
                        text = string.format("%s %02d:%02d  %s", when, t.hour, t.minute, e.title)}
                    local nav = ONE.modules and ONE.modules.nav
                    if trip.mapID and nav and nav.PointTo then
                        item.navi = function() nav:PointTo(T("Treffpunkt"), trip.mapID, trip.x, trip.y) end
                        item.naviTip = T("Navi zum Treffpunkt: %s", trip.meet or "")
                    end
                    out[#out + 1] = item
                end
            end
            return out
        end)
    end
    if ONE.UI and ONE.UI.AddShareOption then
        ONE.UI:AddShareOption({id = "position", module = "guild", order = 10, label = "Position mit Gilde teilen",
            tooltip = "Gildenmitglieder mit Guild Trip sehen dich live auf der Karte und können sich zu dir führen lassen. Kein Verlauf wird gespeichert.",
            get = function() return guild.Presence and guild.Presence:IsSharing() or false end,
            set = function(on) if guild.Presence then guild.Presence:SetSharing(on) end end})
    end
    if ONE.Kit and ONE.Kit.RegisterTile then
        ONE.Kit:RegisterTile("gilde", {title = "GILDE", order = 20, build = GuildTile})
    end
    ONE.UI:AddTab("guild", T("Gilde"), function(panel) return self:BuildGuild(panel) end)
    ONE.UI:AddTab("calendar", T("Kalender"), function(panel) return self:BuildCalendar(panel) end)
    ONE.UI:RegisterView("guild-members", function(panel) return self:BuildGuildMembers(panel) end)
    -- Gildenchronik: eigene Ansicht unter Gilde (Leiste markiert „Gilde“)
    if guild.Chronicle then
        if ONE.UI.VIEW_PARENT then ONE.UI.VIEW_PARENT["guild-chronicle"] = "guild" end
        ONE.UI:RegisterView("guild-chronicle", function(panel) return guild.Chronicle:BuildView(panel) end)
        if ONE.UI.AddFeed then ONE.UI:AddFeed("chronicle", function() return guild.Chronicle:FeedItems() end) end
    end
    if guild.BankRights then
        if ONE.UI.VIEW_PARENT then ONE.UI.VIEW_PARENT["guild-bank"] = "guild" end
        ONE.UI:RegisterView("guild-bank", function(panel) return guild.BankRights:BuildView(panel) end)
    end
    if ONE.UI.AddSetting then
        ONE.UI:AddSetting({id = "reminderTimes", category = "reminders", section = "Gildentermine", kind = "custom", order = 11, searchText = {"Erinnerungszeiten", "Minuten vorher"},
            module = "guild", visible = function() return ONE.db.remindersEnabled and true or false end,
            build = function(row, w) return self:BuildReminderSettings(row, w) end})
    end
end
