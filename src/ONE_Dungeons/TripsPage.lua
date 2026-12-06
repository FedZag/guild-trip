-- Guild Trip Dungeons: Ansicht "Ausfluege" im Reiter Dungeons.
-- Links (bzw. oben) die geplanten Ausfluege der Gilde, rechts (bzw. unten) die
-- Karte: Details und Anmeldungen – oder das Formular "Ausflug planen".
local _, dungeons = ...
local ONE = _G.ProjectONE
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end
local TripsPage = {}
dungeons.TripsPage = TripsPage

-- Farben aus dem Aussehen (Blizzard oder Glas) statt fest verdrahtet
local function Palette()
    local p = ONE.Themes and ONE.Themes.Current and ONE.Themes:Current()
    return type(p) == "table" and p or {accent = {1, .82, 0}, text = {1, 1, 1}, soft = {.86, .84, .79}}
end
local function Color(fs, c) c = c or {1, 1, 1} fs:SetTextColor(c[1], c[2], c[3]) end
local function Height(fs) return math.max(14, math.floor((fs.GetStringHeight and fs:GetStringHeight() or 14) + .5)) end

function TripsPage:Build(panel)
    local Tr, S = dungeons.Trips, dungeons.Share
    local K = ONE.Kit
    local W, H = ONE.UI.Layout.width, ONE.Geometry.tokens.contentHeight
    local state = {form = false, day = 0, minutes = 20 * 60}

    local listW = W
    local cols = {
        {key = "when", title = "WANN", width = 130},
        {key = "dungeon", title = "ZIEL", width = 220},
        {key = "count", title = "DABEI", width = 44, align = "CENTER"},
    }
    cols[#cols + 1] = {key = "leader", title = "VON", width = W - 24 - 6 - 130 - 220 - 44 - 20}
    local listH = (22 * 6 + 22)
    -- mit Symbolleiste stehen die Ansichten in der Kopfzeile: Liste ganz oben (wie die Uebersicht)
    local top = ONE.UI.sidebar and 0 or 30
    local list = ONE.Kit:List(panel, {x = 0, y = -top, width = listW, height = listH, rowHeight = 22, columns = cols,
        render = function(row, trip, cells)
            local c = Tr:Counts(trip)
            local pal = Palette()
            cells.when:SetText(Tr:When(trip.start))
            Color(cells.when, pal.text)
            cells.dungeon:SetText(Tr:Name(trip))
            Color(cells.dungeon, pal.accent)
            cells.count:SetText(tostring(c.yes))
            Color(cells.count, pal.text)
            if cells.leader then
                cells.leader:SetText(Tr.Short(trip.leader) .. (Tr:IsLeader(trip) and " (" .. T("du") .. ")" or ""))
                Color(cells.leader, pal.text)
            end
            row.sel = row.sel or K:Selection(row)
            row.sel:Set(state.trip == trip and not state.form)
        end,
        onClick = function(_, trip) state.trip, state.form, state.prep = trip, false, false TripsPage:Refresh() end,
    })
    local empty = K:Text(panel, "", "body", "soft", 16, -top - 44, listW - 32, "wrap")

    -- Karte (gemeinsamer Kasten Kit:Card, 12 unter der Liste)
    local gap = K.page and K.page.gap or 12
    local cardTop, CW = -top - listH - gap, W
    local cardH = H + cardTop
    local card = K:Card(panel, 0, cardTop, CW, cardH)
    local pad = K.card.pad
    local TW = CW - 2 * pad
    -- unter den drei Textzeilen: links die Knoepfe, rechts die Teilnehmer (bis 06.12.2026
    -- standen die Teilnehmer unter den Knoepfen und liefen unter die Karte)
    local LW = math.floor((TW - 16) / 2)
    local RX, RW = pad + LW + 16, CW - (pad + LW + 16) - pad
    -- Name + Zeit als Ueberschrift; "Leitung" und "Zusagen" duerfen auf zwei Zeilen umbrechen (vorher gekuerzt)
    local headline = K:Text(card, "", "heading", "text", pad, -14, TW, "line")
    local line1 = K:Text(card, "", "body", "text", pad, -40, TW, "wrap", 2)
    local line2 = K:Text(card, "", "body", "soft", pad, -58, TW - 26, "line")
    local line3 = K:Text(card, "", "body", "text", pad, -76, TW, "wrap", 2)
    local BTN_TOP = -100   -- Oberkante der Knoepfe/Teilnehmer, wenn alle Zeilen einzeilig sind

    -- Knoepfe: zwei Reihen mit je zwei Knoepfen
    local BW = math.floor((LW - 10) / 2)
    local buttons = {}
    local function Btn(label, col, rowN, fn)
        local b = ONE.Widgets:Button(card, label, BW, 26, "TOPLEFT", pad + col * (BW + 10), BTN_TOP - rowN * 32, fn)
        buttons[#buttons + 1] = {b = b, col = col, row = rowN}
        return b
    end
    local function Selected() return state.trip and Tr:Get(state.trip.id) end
    local bYes = Btn("", 0, 0, function()
        local t = Selected() if t then Tr:SignUp(t.id, "yes") TripsPage:Refresh() end
    end)
    local bMaybe = Btn(T("Vielleicht"), 1, 0, function()
        local t = Selected() if t then Tr:SignUp(t.id, "maybe") TripsPage:Refresh() end
    end)
    local bNo = Btn(T("Abmelden"), 0, 1, function()
        local t = Selected()
        if not t then return end
        if Tr:IsLeader(t) then Tr:Cancel(t.id) state.trip = nil ONE:Print(T("Ausflug abgesagt."))
        else Tr:SignUp(t.id, "no") end
        TripsPage:Refresh()
    end)
    -- kleiner Navi-Pfeil hinter der Zeile "Treffpunkt" (wie ueberall im Addon)
    local bNavi = ONE.Widgets:NaviArrow(card, 18, "TOPRIGHT", -16, -52, function()
        local t = Selected()
        local m = t and t.meet
        local navi = ONE.modules and ONE.modules.nav
        if m and m.mapID and navi and navi.PointTo then navi:PointTo(T("Treffpunkt"), m.mapID, m.x, m.y) end
    end, function()
        local t = Selected()
        local m = t and t.meet
        return T("Navi zum Treffpunkt"), m and m.name ~= "" and m.name or nil
    end)
    local bPrep = Btn(T("Reisevorbereitung"), 1, 1, function() state.prep = true TripsPage:Refresh() end)
    local bPlan = Btn(T("Ausflug planen"), 0, 2, function() state.form = true TripsPage:Refresh() end)

    -- Reisevorbereitung: je Quest Traeger / holen / Vorquest fehlt; Klick = Navi zum Questgeber
    local prep = CreateFrame("Frame", nil, card)
    prep:SetPoint("TOPLEFT", card, "TOPLEFT", 0, -40)
    prep:SetSize(CW, cardH - 40)
    local prepInfo = K:Text(prep, "", "body", "soft", pad, 0, TW, "wrap")
    local QW = 200
    local prepList = K:List(prep, {x = pad - 4, y = -44, width = CW - 2 * pad + 8, height = cardH - 40 - 44 - 42, rowHeight = 22,
        columns = {
            {key = "quest", title = "QUEST", width = QW},
            {key = "state", title = "STAND", width = CW - 8 - 24 - 6 - QW - 24},
            {key = "go", title = "", width = 22},
        },
        render = function(frame, row, cells)
            local title = dungeons.Model:Title(row.quest)
            cells.quest:SetText(dungeons.Page and dungeons.Page.Known and dungeons.Page.Known(title) or title)
            Color(cells.quest, Palette().accent)
            cells.state:SetText(Tr:PrepText(row))
            local color = ({fetch = {1, .5, .25}, locked = {1, .35, .35}, self = {.4, .8, 1}, carried = {.5, .9, .5}})[row.state]
            cells.state:SetTextColor(color[1], color[2], color[3])
            cells.go:SetText("")
            -- kleiner Navi-Pfeil zum Questgeber (Zeilenklick startet nichts, wie ueberall)
            if not frame.navi then
                frame.navi = ONE.Widgets:NaviArrow(frame, 16, "RIGHT", -6, 0, function(self)
                    local q, M = self.row and self.row.quest, dungeons.Model
                    local mapID = q and M:MapFor(q)
                    local navi = ONE.modules and ONE.modules.nav
                    if mapID and q.x and navi and navi.PointTo then navi:PointTo(q.giver or M:Title(q), mapID, q.x, q.y) end
                end, function(self)
                    local q = self.row and self.row.quest
                    return q and T("Navi zu %s", q.giver or dungeons.Model:Title(q)) or nil, q and q.location or nil
                end)
            end
            frame.navi.row = row
            local q = row.quest
            if dungeons.Model:MapFor(q) and q.x then frame.navi:Show() else frame.navi:Hide() end
        end,
    })
    local bPrepBack = ONE.Widgets:Button(prep, T("‹ zurück"), 120, 24, "BOTTOMLEFT", pad, 12, function()
        state.prep = false TripsPage:Refresh()
    end)

    -- Teilnehmer rechts neben den Knoepfen: Abschnitt wie ein Kartentitel, darunter so viele Zeilen,
    -- wie in die Karte passen (hoechstens 8)
    local whoHead, whoRule = K:Section(card, "", RX, BTN_TOP, RW)
    local who = {}
    local ROW0 = 30   -- erste Zeile unter der Abschnittszeile
    local rowsFit = math.max(1, math.min(8, math.floor((cardH + BTN_TOP - ROW0 - K.card.bottom) / 18)))
    for i = 1, rowsFit do
        who[i] = K:Text(card, "", "body", "text", RX, BTN_TOP - ROW0 - (i - 1) * 18, RW, "line")
        -- Klickflaeche ueber der Zeile: Namens-Menue (Navi, Fluestern, Einladen …)
        local hit = CreateFrame("Button", nil, card)
        hit:SetPoint("TOPLEFT", card, "TOPLEFT", RX, BTN_TOP - ROW0 + 2 - (i - 1) * 18)
        hit:SetSize(RW, 18)
        if hit.RegisterForClicks then hit:RegisterForClicks("LeftButtonUp", "RightButtonUp") end
        hit:SetScript("OnClick", function(self) if self.name and ONE.PlayerMenu then ONE.PlayerMenu:Open(self, self.name) end end)
        hit:SetScript("OnEnter", function(self)
            if not (self.name and GameTooltip) then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(self.name)
            GameTooltip:AddLine(T("Klick: Navi, Flüstern, Einladen …"), .8, .8, .8)
            GameTooltip:Show()
        end)
        hit:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
        who[i].hit = hit
    end

    -- Termin-Fenster (TripsPlanner.lua): ueberdeckt Liste und Karte, solange es offen ist
    local planner = dungeons.TripsPlanner and dungeons.TripsPlanner:Build(panel, function(trip)
        state.form = false
        if trip then state.trip = trip end
        TripsPage:Refresh()
    end)

    -- Textzeilen untereinander (umbrochene Zeilen schieben den Rest nach unten); darunter Knoepfe und Teilnehmer.
    -- Liefert, wie viele Teilnehmer-Zeilen noch in die Karte passen.
    local function Arrange()
        local y = -40
        for _, fs in ipairs({line1, line2, line3}) do
            fs:ClearAllPoints()
            fs:SetPoint("TOPLEFT", card, "TOPLEFT", pad, y)
            if fs == line2 then
                bNavi:ClearAllPoints()
                bNavi:SetPoint("TOPRIGHT", card, "TOPRIGHT", -pad, y + 2)
            end
            y = y - ((fs.GetText and fs:GetText() or "") ~= "" and Height(fs) + 4 or 18)
        end
        local top = math.min(BTN_TOP, y - 6)
        for _, e in ipairs(buttons) do
            e.b:ClearAllPoints()
            e.b:SetPoint("TOPLEFT", card, "TOPLEFT", pad + e.col * (BW + 10), top - e.row * 32)
        end
        whoHead:ClearAllPoints()
        whoHead:SetPoint("TOPLEFT", card, "TOPLEFT", RX, top)
        whoRule:ClearAllPoints()
        whoRule:SetPoint("TOPLEFT", card, "TOPLEFT", RX, top - 21)
        local fit = 0
        for i, fs in ipairs(who) do
            local ry = top - ROW0 - (i - 1) * 18
            fs:ClearAllPoints()
            fs:SetPoint("TOPLEFT", card, "TOPLEFT", RX, ry)
            fs.hit:ClearAllPoints()
            fs.hit:SetPoint("TOPLEFT", card, "TOPLEFT", RX, ry + 2)
            if -ry + 18 <= cardH - K.card.bottom then fit = i end
        end
        return fit
    end

    local details = {line1, line2, line3, bYes, bMaybe, bNo, bNavi, whoHead, whoRule}
    for _, fs in ipairs(who) do details[#details + 1] = fs details[#details + 1] = fs.hit end

    self.refresh = function()
        local trips = Tr:List()
        list:SetItems(trips)
        if TripsPage.openForm then
            state.form, state.prep, TripsPage.openForm = true, false, nil
            if planner then planner:Hide() end -- neu oeffnen = frische Werte
        end
        if TripsPage.selectId then
            for _, t in ipairs(trips) do
                if t.id == TripsPage.selectId then state.trip, state.form, state.prep = t, false, false end
            end
            TripsPage.selectId = nil
        end
        local still = false
        for _, t in ipairs(trips) do if t == state.trip then still = true end end
        if not still then state.trip = trips[1] end
        empty:SetText(#trips == 0 and T("Noch kein Ausflug geplant.\n\nPlane einen mit „Ausflug planen“: Dungeon, Tag und Uhrzeit wählen – "
            .. "die Gilde sieht ihn sofort und kann sich anmelden.") or "")

        if state.prep and state.trip and not state.form then
            for _, w in ipairs(details) do w:Hide() end
            bPlan:Hide() bPrep:Hide()
            prep:Show()
            local trip = state.trip
            local rows, unknown, members = Tr:Prep(trip)
            headline:SetText(T("Reisevorbereitung") .. "  –  " .. Tr:Name(trip))
            local info = T("Eine Quest reicht pro Gruppe: der Träger teilt sie im Dungeon. Vorquests braucht jeder selbst.")
            if #unknown > 0 then
                info = info .. "\n|cff9d9d9d" .. T("Ohne geteilten Fortschritt: %s", table.concat(unknown, ", ")) .. "|r"
            end
            prepInfo:SetText(info)
            prepList:SetItems(rows)
            if #rows == 0 and #members > 0 then prepInfo:SetText(info .. "\n|cff80e680" .. T("Alles erledigt – niemand braucht hier noch eine Quest.") .. "|r") end
            if bPrepBack.Show then bPrepBack:Show() end
            return
        end
        prep:Hide()
        -- Termin-Fenster offen: Liste und Karte ausblenden
        if state.form and planner then
            list.box:Hide() empty:Hide() card:Hide()
            if not planner:IsShown() then dungeons.TripsPlanner:Open(TripsPage.planKind) TripsPage.planKind = nil end
            return
        end
        if planner and planner:IsShown() then planner:Hide() end
        list.box:Show() empty:Show() card:Show()
        for _, w in ipairs(details) do w:Show() end
        bPlan:Show()
        -- Reisevorbereitung nur bei Dungeons (eigene Ziele haben keine Dungeon-Quests)
        if state.trip and not Tr.IsFree(state.trip) then bPrep:Show() else bPrep:Hide() end
        local trip = state.trip
        for _, fs in ipairs(who) do fs:SetText("") fs.hit.name = nil fs.hit:Hide() end
        if not trip then
            headline:SetText(T("Kein Ausflug ausgewählt"))
            line1:SetText("") line2:SetText("") line3:SetText("") whoHead:SetText("") whoRule:Hide()
            bYes:Hide() bMaybe:Hide() bNo:Hide() bNavi:Hide()
            Arrange()
            return
        end
        local c = Tr:Counts(trip)
        local leader = Tr:IsLeader(trip)
        -- Zeitraum mit Ende, wenn eine Dauer geplant ist
        local when = Tr:When(trip.start)
        if (trip.dur or 0) > 0 and type(date) == "function" then when = when .. "–" .. date("%H:%M", trip.start + trip.dur * 60) end
        headline:SetText(Tr:Name(trip) .. "  –  " .. when)
        local info = Tr:InfoText(trip)
        line1:SetText(T("Leitung: %s", Tr.Short(trip.leader)) .. (leader and " (" .. T("du") .. ")" or "")
            .. (info ~= "" and ("  ·  " .. info) or ""))
        local m = trip.meet or {}
        line2:SetText(T("Treffpunkt: %s", (m.name and m.name ~= "") and m.name or T("noch offen")))
        -- geplante Rollen: "T 1/1 · H 0/1 · DD 2/3" (zeigt, was noch fehlt), sonst Zusagen je Rolle
        local roles = Tr:RoleText(trip)
        line3:SetText((roles and (T("Zusagen: %d", c.yes) .. "  ·  " .. roles)
            or T("Zusagen: %d  (%s %d · %s %d · %s %d)", c.yes, S:RoleName("T"), c.T, S:RoleName("H"), c.H, S:RoleName("D"), c.D))
            .. (c.maybe > 0 and ("  ·  " .. T("vielleicht: %d", c.maybe)) or "")
            .. (trip.note and ("  ·  " .. trip.note) or ""))
        local mine = Tr:Mine(trip)
        local role = S:RoleName(S:Settings().role)
        bYes:Show() bMaybe:Show() bNo:Show()
        bYes:SetText(mine and mine.status == "yes" and T("Du kommst (%s)", role) or T("Ich komme (%s)", role))
        if bYes.SetEnabled then bYes:SetEnabled(not (mine and mine.status == "yes" and mine.role == S:Settings().role)) end
        if bMaybe.SetEnabled then bMaybe:SetEnabled(not (mine and mine.status == "maybe")) end
        bNo:SetText(leader and T("Ausflug absagen") or T("Abmelden"))
        if bNo.SetEnabled then bNo:SetEnabled(leader or (mine ~= nil and mine.status ~= "no")) end
        if m.mapID then bNavi:Show() else bNavi:Hide() end
        -- Ab 30 Minuten vor dem Start: Ankunftstafel (Entfernung, Ankunft) statt Rolle allein
        local people = Tr:Signups(trip)
        local board = Tr:BoardActive(trip) and m.mapID and Tr:Board(trip) or nil
        local head = #people > 0 and T("DABEI") or ""
        if board then
            head = T("ANKUNFT AM TREFFPUNKT")
            local summon = Tr:SummonList(board)
            if #summon > 0 then head = head .. "  ·  " .. T("Beschwören: %s", table.concat(summon, ", ")) end
        end
        whoHead:SetText(head)
        if head ~= "" then whoRule:Show() else whoRule:Hide() end
        local fit = Arrange()
        for i, s in ipairs(people) do
            if i > fit then break end
            local name = dungeons.Page and dungeons.Page.ClassName and dungeons.Page:ClassName(s.class, s.name) or s.name
            local text = name .. " (" .. (s.level or 0) .. ")  ·  " .. S:RoleName(s.role)
            if board and board[i] then
                local e = board[i]
                local color = ({here = "|cff80e680", away = "|cffffd100", continent = "|cffff8040"})[e.state] or "|cff9d9d9d"
                -- Rolle weglassen, damit die Zeile auch im Buch passt
                text = name .. " (" .. (s.level or 0) .. ")  ·  " .. color .. Tr:BoardText(e) .. "|r"
            end
            who[i]:SetText(s.status == "maybe" and ("|cff9d9d9d" .. text .. "  ·  " .. T("vielleicht") .. "|r") or text)
            who[i].hit.name = s.name
            who[i].hit:Show()
        end
        -- mehr Anmeldungen als Zeilen: letzte Zeile fasst den Rest zusammen
        if #people > fit and fit > 0 then
            local last = who[fit]
            last:SetText("|cff9d9d9d" .. T("… und %d weitere", #people - fit + 1) .. "|r")
            last.hit.name = nil
            last.hit:Hide()
        end
    end
    return self.refresh
end

function TripsPage:Refresh() if self.refresh then self.refresh() end end
