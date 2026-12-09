-- Project ONE Navigation: eigene Seite im ONE-Fenster und Kachel fuer die Startseite.
-- Links: wer gerade live teilt (mit Ort, Entfernung, Navi-Knopf).
-- Rechts: Pfeil-Einstellungen, die bisher nur als Chatbefehle existierten.
local _, nav = ...
local ONE = _G.ProjectONE
-- Uebersetzung (ONE.T); ohne Sprachmodul bleibt der deutsche Text.
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end
local Page = {}
nav.Page = Page

local function ShortName(name) return type(name) == "string" and (name:match("^[^-]+") or name) or "" end

local function GuildModule()
    local g = ONE.modules and ONE.modules.guild
    if g and type(g.LivePeers) == "function" then return g end
end

-- Entfernung und Ort eines Mitglieds aus Sicht des Spielers (nur Luftlinie).
function Page:Describe(peer)
    local Travel = nav.Travel
    local g = GuildModule()
    local where = ""
    if g and g.DescribePeer then
        local d = g:DescribePeer(peer)
        where = d.place or d.region or d.map or ""
    end
    if where == "" then where = T("Ort unbekannt") end
    local pc, px, py = Travel.PlayerWorld()
    local tc, tx, ty = Travel.World(peer.mapID, peer.x, peer.y)
    local distance
    if pc and tc and pc == tc then
        distance = Travel.FormatDistance(Travel.Distance(px, py, tx, ty))
    elseif pc and tc then
        distance = T("anderer Kontinent")
    end
    return where, distance
end

-- Deutsche Klassennamen der Lehrer-Liste -> Klassenkennung
local CLASS_OF = {Krieger = "WARRIOR", ["Jäger"] = "HUNTER", Schurke = "ROGUE", Hexenmeister = "WARLOCK",
    Schamane = "SHAMAN", Magier = "MAGE", Priester = "PRIEST", Paladin = "PALADIN", Druide = "DRUID"}

-- Lehrer-Filter (Navi › Lehrer): "all", "class", "profession", "p:<Beruf>", "weapon", "other"
function Page:TrainerFilter()
    local db = ONE.db and type(ONE.db.nav) == "table" and ONE.db.nav
    return db and db.trainerFilter or "all"
end
function Page:SetTrainerFilter(value)
    if not ONE.db then return end
    ONE.db.nav = type(ONE.db.nav) == "table" and ONE.db.nav or {}
    ONE.db.nav.trainerFilter = value
end
function Page.TrainerMatches(filter, e)
    if filter == nil or filter == "all" then return true end
    -- "r:Experte" = Berufslehrer, die diese Stufe nachweislich lehren
    if filter:sub(1, 2) == "r:" then return e.kind == "profession" and type(e.teaches) == "table" and e.teaches[filter:sub(3)] == true end
    if filter:sub(1, 2) == "p:" then return e.kind == "profession" and e.what == filter:sub(3) end
    if filter == "other" then return e.kind ~= "class" and e.kind ~= "profession" and e.kind ~= "weapon" end
    return e.kind == filter
end
-- Suche in Navi › Lehrer (23.11.2026, Lehrer stehen nur noch hier): Name, Fach, Waffen, Ort. Nicht gespeichert.
Page.trainerSearch = ""
local function Fold(text)
    text = tostring(text or ""):lower()
    return (text:gsub("Ä", "ä"):gsub("Ö", "ö"):gsub("Ü", "ü"))
end
Page.Fold = Fold
function Page.SearchMatches(search, ...)
    local words = Fold(search)
    if words:match("^%s*$") then return true end
    local hay = Fold(table.concat({...}, " "))
    for word in words:gmatch("%S+") do
        if not hay:find(word, 1, true) then return false end
    end
    return true
end
-- Beschreibung eines Lehrers: Fach (Waffenarten), Stufen, Ort, neutral
function Page.TrainerInfo(e)
    local crafting = ONE.modules and ONE.modules.crafting
    local what = crafting and crafting.WhatName and crafting.WhatName(e) or e.what or ""
    local parts = {T(what)}
    local ws = e.kind == "weapon" and crafting and crafting.WeaponsOf and crafting.WeaponsOf(e)
    if ws and ONE.Weapons and ONE.Weapons.types then
        local names = {}
        for _, w in ipairs(ONE.Weapons.types) do if ws[w.key] then names[#names + 1] = T(w.name) end end
        if #names > 0 then parts[1] = parts[1] .. ": " .. table.concat(names, ", ") end
    end
    local teach = crafting and crafting.TeachText and crafting.TeachText(e) or ""
    if teach ~= "" then parts[#parts + 1] = teach end
    if e.area then parts[#parts + 1] = T(e.area) .. (e.neutral and (" (" .. T("neutral") .. ")") or "") end
    return table.concat(parts, " · ")
end

-- Auswahl: feste Arten + jeder bekannte Beruf einzeln
function Page:TrainerFilterOptions()
    local out = {{value = "all", text = "Alle Lehrer"}, {value = "class", text = "Klassenlehrer"},
        {value = "weapon", text = "Waffenlehrer"}, {value = "profession", text = "Berufe: alle"}}
    local crafting = ONE.modules and ONE.modules.crafting
    local seen, profs, other = {}, {}, false
    for _, e in ipairs(crafting and crafting.AllTrainers and crafting:AllTrainers() or {}) do
        if e.kind == "profession" and e.what and not seen[e.what] then seen[e.what] = true profs[#profs + 1] = e.what end
        if e.kind ~= "class" and e.kind ~= "profession" and e.kind ~= "weapon" then other = true end
    end
    table.sort(profs, function(a, b) return T(a) < T(b) end)
    for _, prof in ipairs(profs) do out[#out + 1] = {value = "p:" .. prof, text = "› " .. T(prof)} end
    for _, rank in ipairs({"Geselle", "Experte", "Fachmann"}) do
        out[#out + 1] = {value = "r:" .. rank, text = T("Lehrt %s (bekannt)", T(rank))}
    end
    if other then out[#out + 1] = {value = "other", text = "Sonstige"} end
    return out
end

-- Entfernung (Zahl) und Text zu einem Ziel in Weltkoordinaten
local function Distance(tc, tx, ty)
    local Travel = nav.Travel
    local pc, px, py = Travel.PlayerWorld()
    if not (pc and tc) then return nil, "" end
    if pc ~= tc then return nil, T("anderer Kontinent") end
    local d = Travel.Distance(px, py, tx, ty)
    return d, Travel.FormatDistance(d)
end

Page.Distance = Distance          -- auch fuer Klassisch › Erkunden (Explore:Items)

local function SortByDistance(items)
    table.sort(items, function(a, b)
        if (a.first and 1 or 0) ~= (b.first and 1 or 0) then return a.first end
        if a.dist and b.dist then return a.dist < b.dist end
        if a.dist or b.dist then return a.dist ~= nil end
        return a.name < b.name
    end)
    return items
end

-- Ziele je Ansicht: {name, info, distText, dist, go = function()}
function Page:Targets(view)
    local items = {}
    if view == "guild" then
        local g = GuildModule()
        local me = type(UnitName) == "function" and UnitName("player") or nil
        for _, peer in ipairs(g and g:LivePeers() or {}) do
          -- sich selbst nicht als Ziel anbieten
          if not (me and (peer.name or ""):match("^[^%s%-]+") == me) then
            local where = self:Describe(peer)
            local dist, text = Distance(nav.Travel.World(peer.mapID, peer.x, peer.y))
            items[#items + 1] = {name = ShortName(peer.name), info = where, dist = dist, distText = text, member = peer.name,
                go = function() nav.Arrow:Start(peer.name) end}
          end
        end
    elseif view == "trainers" then
        local crafting = ONE.modules and ONE.modules.crafting
        local myClass = type(UnitClass) == "function" and select(2, UnitClass("player")) or nil
        local filter = self:TrainerFilter()
        for _, e in ipairs(crafting and crafting.AllTrainers and crafting:AllTrainers() or {}) do
            local cls = e.kind == "class" and CLASS_OF[e.what]
            local info = (e.map and e.x and e.y) and Page.TrainerInfo(e)
            if info and (e.kind ~= "class" or cls == myClass) and Page.TrainerMatches(filter, e)
                and Page.SearchMatches(self.trainerSearch, e.npc, info, e.what) then
                local dist, text = Distance(nav.Travel.World(e.map, e.x, e.y))
                items[#items + 1] = {name = e.npc, info = info, trainer = e,
                    dist = dist, distText = text, first = cls and true or false,
                    go = function() nav.Arrow:StartPoint(e.npc, e.map, e.x, e.y, {service = true, prefix = "Zu %s"}) end}
            end
        end
    elseif view == "merchants" then
        local M = nav.Merchants
        for _, m in ipairs(M and M:List(M:Filter()) or {}) do
            local dist, text = Distance(nav.Travel.World(m.mapID, m.x, m.y))
            items[#items + 1] = {name = m.name, info = M.CatText(m.cats, 3), dist = dist, distText = text, merchant = m,
                go = function() nav.Arrow:StartPoint(m.name, m.mapID, m.x, m.y, {service = true, prefix = "Zu %s"}) end}
        end
    elseif view == "gather" then
        -- Sammeln (Gather.lua): eine Zeile je Gebiet der gewaehlten Sorte
        local Gt = nav.Gather
        if Gt and Gt.Available() then return Gt:Zones((Gt:Selected())) end
    elseif view == "flights" then
        local nodes, known = nav.Flights:Nodes(), nav.Flights:Known()
        for id, node in pairs(nodes) do
            if known[id] and node.continent and node.x and node.y then
                local dist, text = Distance(node.continent, node.x, node.y)
                local short = node.name:match("^([^,]+)") or node.name
                items[#items + 1] = {name = short, info = node.name:match(",%s*(.+)$") or T("Flugmeister"),
                    dist = dist, distText = text,
                    go = function() nav.Arrow:StartWorld(short, node.continent, node.x, node.y, {service = true, prefix = "Nach %s"}) end}
            end
        end
    end
    return SortByDistance(items)
end
Page.SortByDistance = SortByDistance

-- Textfarbe aus der Farbrolle (text/soft/accent) – fuer Listenzellen, die je Zeile neu befuellt werden
local function RoleColor(fs, role)
    local Th = ONE.Themes
    if not (fs and fs.SetTextColor and Th and Th.Current) then return end
    local p = Th:Current()
    local c = (ONE.Kit and ONE.Kit.TextColor and ONE.Kit:TextColor(p, role)) or p[role] or p.text
    if c then fs:SetTextColor(c[1], c[2], c[3]) end
end
Page.RoleColor = RoleColor

local EMPTY = {
    guild = {"Gerade teilt niemand seine Position.",
        "Positionen erscheinen, wenn Mitglieder mit Guild Trip „Position teilen“ einschalten (Optionen › Teilen)."},
    trainers = {"Keine Lehrer bekannt.", "Das Lehrer-Verzeichnis kommt aus dem Modul Berufe. Oben rechts lässt sich wählen, welche Lehrer gezeigt werden."},
    merchants = {"Noch keine Händler bekannt.", "Guild Trip merkt sich jeden Händler, den du öffnest – mit Ort und Angebot. Mit „Händler-Funde teilen“ (Optionen › Teilen) füllt die Gilde das Verzeichnis gemeinsam."},
    gather = {"Keine Fundstellen bekannt.", "Für diese Sorte haben die Daten keine Fundstellen. Oben rechts eine andere wählen."},
    flights = {"Noch keine Flugpunkte gemerkt.", "Öffne einmal eine Flugkarte beim Flugmeister, dann kennt Guild Trip deine Flugpunkte."},
}

-- Aufteilung (06.12.2026, Gestaltungsregeln): oben die Karte "Aktuelles Ziel", darunter je Ansicht
-- eine Werkzeugzeile NUR wenn noetig (Lehrer: Suche + Art, Haendler: Angebot), sonst beginnt die
-- Liste direkt unter der Karte und reicht bis zum unteren Rand. Ohne Symbolleiste (Buch) stehen die
-- Ansichts-Knoepfe in einer eigenen Zeile ueber der Werkzeugzeile.
Page.LAYOUT = {cardH = 108, iconSize = 36, stopW = 140, dropW = 200, rowH = 24}

function Page:Build(panel)
    local Kit = ONE.Kit
    local L = Page.LAYOUT
    local W = ONE.UI.Layout.width
    local H = ONE.Geometry.tokens.contentHeight
    local GAP, TB, PAD = Kit.page.gap, Kit.page.toolbarH, Kit.card.pad
    self.view = self.view or "guild"

    -- Oben: aktuelles Ziel mit Entfernung und Reisetipp
    local top = Kit:Card(panel, 0, 0, W, L.cardH, "AKTUELLES ZIEL")
    local BY = top.bodyY
    local bodyH = L.cardH - Kit.card.bottom + BY            -- Hoehe des Inhaltsbereichs (unter der Linie)
    local icon = top:CreateTexture(nil, "ARTWORK")
    icon:SetSize(L.iconSize, L.iconSize)
    icon:SetPoint("TOPLEFT", top, "TOPLEFT", PAD, BY - math.floor((bodyH - L.iconSize) / 2))
    icon:SetTexture("Interface\\AddOns\\ONE_Nav\\Textures\\Arrow")
    if icon.SetVertexColor then icon:SetVertexColor(1, .82, 0) end
    local textX = PAD + L.iconSize + GAP
    local textW = W - textX - PAD - L.stopW - GAP
    local goal = Kit:Text(top, "", "heading", "text", textX, BY, textW, "line")
    local tip = Kit:Text(top, "", "small", "soft", textX, BY - 24, textW, "wrap", 2)
    local stop = ONE.Widgets:Button(top, T("Navi beenden"), L.stopW, 26, "TOPRIGHT",
        -PAD, BY - math.floor((bodyH - 26) / 2), function()
        nav.Arrow:Stop(T("Navi beendet.")) ONE.UI:Refresh()
    end, "primary")
    Page.goalCard = top

    -- Zeilen unter der Karte
    local rowY = -(L.cardH + GAP)
    -- Umschalter: Gilde | Lehrer | Flugmeister | Haendler (nur ohne Symbolleiste sichtbar)
    local tabs = {}
    local function Tab(id, x, width)
        tabs[id] = ONE.Widgets:Button(panel, "", width, TB, "TOPLEFT", x, rowY, function()
            Page.view = id ONE.UI:Refresh()
        end)
    end
    Tab("guild", 0, 120)
    Tab("trainers", 126, 110)
    Tab("flights", 242, 120)
    Tab("merchants", 368, 100)
    Tab("gather", 474, 100)
    -- 0.6.8: mit Symbolleiste stehen die Zielarten oben in der Kopfzeile – ihr Platz wird nicht freigehalten
    local headerViews = ONE.UI.SetViews and ONE.UI:SetViews("nav", {}) or false
    if headerViews then ONE.UI:RetireButtons(tabs.guild, tabs.trainers, tabs.flights, tabs.merchants, tabs.gather) end
    local toolY = headerViews and rowY or (rowY - TB - GAP)
    Page.toolY = toolY

    -- Werkzeugzeile: links Suche bzw. Hinweis, rechts die Auswahl (Lehrer-Art / Haendler-Angebot)
    local dropX = W - L.dropW
    local trainerFilter = Kit:Dropdown(panel, {point = "TOPLEFT", x = dropX, y = toolY,
        width = L.dropW,
        options = function() return Page:TrainerFilterOptions() end,
        get = function() return Page:TrainerFilter() end, set = function(v) Page:SetTrainerFilter(v) end,
        onChange = function() ONE.UI:Refresh() end})

    local okSearch, search = pcall(CreateFrame, "EditBox", nil, panel, "SearchBoxTemplate")
    if not okSearch or not search then
        search = CreateFrame("EditBox", nil, panel)
        if search.SetFontObject and GameFontHighlight then search:SetFontObject(GTFont_GameFontHighlight) end
    end
    -- SearchBoxTemplate hat links einen Rand: 6 einruecken, damit die Kante buendig mit der Karte ist
    search:SetSize(dropX - GAP - 6, 22)
    search:SetPoint("TOPLEFT", panel, "TOPLEFT", 6, toolY - 2)
    if search.SetAutoFocus then search:SetAutoFocus(false) end
    if search.HookScript then
        search:HookScript("OnTextChanged", function(box)
            local text = box.GetText and box:GetText() or ""
            if text ~= Page.trainerSearch then Page.trainerSearch = text ONE.UI:Refresh() end
        end)
        search:HookScript("OnEnter", function(box)
            if not GameTooltip then return end
            GameTooltip:SetOwner(box, "ANCHOR_BOTTOM")
            GameTooltip:AddLine(T("Lehrer suchen: Name, Beruf, Waffe oder Ort – z. B. „Dolche“, „Reiten“ oder „Orgrimmar“."), 1, 1, 1, true)
            GameTooltip:Show()
        end)
        search:HookScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    end
    Page.searchBox = search

    local merchantFilter = Kit:Dropdown(panel, {point = "TOPLEFT", x = dropX, y = toolY,
        width = L.dropW,
        options = function() return nav.Merchants:FilterOptions() end,
        get = function() return nav.Merchants:Filter() end, set = function(v) nav.Merchants:SetFilter(v) end,
        onChange = function() ONE.UI:Refresh() end})
    -- Haendler: links in der Werkzeugzeile, wie viele zum gewaehlten Angebot passen
    local toolInfo = Kit:Text(panel, "", "small", "soft", 0, toolY - 6, dropX - GAP, "line")
    -- Sammeln: rechts Sorte, davor die Art (Kraeuter/Erze), links Stand und eigene Fertigkeit
    local kindW = 120
    local gatherNode = Kit:Dropdown(panel, {point = "TOPLEFT", x = dropX, y = toolY, width = L.dropW,
        options = function() return nav.Gather and nav.Gather:NodeOptions() or {} end,
        get = function() return nav.Gather and nav.Gather:OptionValue() end,
        set = function(v) if nav.Gather then nav.Gather:SetOption(v) end end,
        onChange = function() ONE.UI:Refresh() end})
    local gatherKind = Kit:Dropdown(panel, {point = "TOPLEFT", x = dropX - GAP - kindW, y = toolY, width = kindW,
        options = function() return nav.Gather and nav.Gather.KindOptions() or {} end,
        get = function() return nav.Gather and nav.Gather:Kind() end,
        set = function(v) if nav.Gather then nav.Gather:SetKind(v) end end,
        onChange = function() ONE.UI:Refresh() end})
    local gatherInfo = Kit:Text(panel, "", "small", "soft", 0, toolY - 6, dropX - 2 * GAP - kindW, "line")

    -- Liste in voller Hoehe: eine fuer Ansichten ohne, eine fuer Ansichten mit Werkzeugzeile
    local NAMEW, DISTW, GOW = 200, 110, 36
    local function Render(row, it, cells)
        cells.name:SetText(it.name)
        RoleColor(cells.name, "accent")
        cells.info:SetText((it.info or ""))
        RoleColor(cells.info, "soft")
        cells.dist:SetText(it.distText or "")
        RoleColor(cells.dist, "text")
        -- kleiner Navi-Pfeil; nur er startet das Navi (Zeilenklick nicht mehr, Nutzer-Wunsch)
        cells.go:SetText("")
        if not row.navi then
            row.navi = ONE.Widgets:NaviArrow(row, 16, "CENTER", 0, 0, function(self)
                if self.item and self.item.go then self.item.go() ONE.UI:Refresh() end
            end, function(self) return self.item and T("Navi zu %s", self.item.name) or nil end)
            if row.navi.ClearAllPoints then row.navi:ClearAllPoints() end
            row.navi:SetPoint("CENTER", cells.go, "CENTER", 0, 0)
        end
        row.navi.item = it
        if it.go then row.navi:Show() else row.navi:Hide() end
    end
    local function OnEnter(row, it)
        if not GameTooltip then return end
        GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
        GameTooltip:SetText(it.name)
        if it.info and it.info ~= "" then GameTooltip:AddLine(it.info, 1, 1, 1) end
        local m = it.merchant
        if m then
            GameTooltip:AddLine(nav.Merchants.CatText(m.cats), .9, .9, .9, true)
            for _, c in ipairs(nav.Merchants.CATEGORIES) do
                local list = m.items and m.items[c[1]]
                if list and #list > 0 and c[1] ~= "misc" then
                    GameTooltip:AddLine(T(c[2]) .. ": " .. table.concat(list, ", "), .7, .7, .7, true)
                end
            end
        end
        local e = it.trainer
        if e then
            local crafting = ONE.modules and ONE.modules.crafting
            local fac = crafting and crafting.FactionText and crafting.FactionText(e, (UnitFactionGroup and UnitFactionGroup("player")))
            if fac then GameTooltip:AddLine(T("Fraktion: %s", fac), .56, .70, 1) end
            if e.confirmed then
                GameTooltip:AddLine(T("Position bestätigt") .. (e.by and (" " .. T("von %s", (e.by:match("^[^-]+")) or e.by)) or ""), .5, .9, .5)
            else
                GameTooltip:AddLine(T("Position ungefähr – wird bestätigt, sobald jemand aus der Gilde den Lehrer anspricht."), 1, .67, .2, true)
            end
        end
        if it.gather then
            local roundOn = nav.Gather:RoundOn()
            GameTooltip:AddLine(T("Grüner Pfeil: zur nächsten Fundstelle in diesem Gebiet"), .4, 1, .6, true)
            GameTooltip:AddLine(roundOn and T("Sammelrunde an: danach weiter zur nächsten (Optionen › Navi › Sammeln).")
                or T("Sammelrunde aus: nur zu dieser einen (an unter Optionen › Navi › Sammeln)."), .8, .8, .8, true)
            GameTooltip:AddLine(T("Fundstellen sind Orte, an denen es wachsen bzw. vorkommen kann – nicht immer ist gerade etwas da."), .7, .7, .7, true)
            GameTooltip:Show()
            return
        end
        GameTooltip:AddLine(T("Grüner Pfeil: Navi dorthin"), .4, 1, .6)
        if it.member then GameTooltip:AddLine(T("Klick: Navi, Flüstern, Einladen …"), .8, .8, .8) end
        GameTooltip:Show()
    end
    local function MakeList(y)
        return Kit:List(panel, {x = 0, y = y, width = W, height = H + y, rowHeight = L.rowH,
            columns = {
                {key = "name", title = "ZIEL", width = NAMEW, indent = 8},
                {key = "info", title = "WO", width = math.max(4, W - 24 - NAMEW - DISTW - GOW - 36)},
                {key = "dist", title = "ENTFERNUNG", width = DISTW, align = "RIGHT"},
                {key = "go", title = "", width = GOW, align = "CENTER"},
            },
            render = Render,
            -- Gildenmitglied: Klick oeffnet das Namens-Menue (Navi, Fluestern, Einladen …)
            onClick = function(row, it)
                if it.member and ONE.PlayerMenu then ONE.PlayerMenu:Open(row, it.member) end
            end,
            onEnter = OnEnter,
        })
    end
    local lists = {plain = MakeList(toolY), tools = MakeList(toolY - TB - GAP)}
    Page.lists = lists
    -- Leere Liste: Hinweis unter den Spaltenkoepfen (bei Ansichten mit Werkzeugzeile tiefer)
    local emptyH = 130
    local empty = ONE.Widgets:EmptyState(panel, {x = 24, y = lists.tools.opts.y - 30, width = W - 48,
        height = emptyH, parentWidth = W, parentHeight = H}, "", "")
    Page.empty = empty

    -- Pfeil-Einstellungen stehen in Optionen › Navi (Page:Register)

    return function()
        local arrow = nav.Arrow
        if arrow.active then
            local s = arrow.state or {}
            local adv = s.advice or {}
            local dist = adv.distance and nav.Travel.FormatDistance(adv.distance) or ""
            goal:SetText(T("Zu %s", ShortName(arrow.target)) .. (dist ~= "" and ("  ·  " .. dist) or ""))
            tip:SetText(T(adv.text or "") .. (adv.tip and ("  ·  " .. adv.tip) or ""))
            stop:Show()
            icon:SetAlpha(1)
        else
            goal:SetText(T("Kein Navi aktiv."))
            local routesOn = not ONE.FeatureOn or ONE:FeatureOn("nav.routes")
            tip:SetText(routesOn and T("Wähle unten ein Ziel – der Pfeil führt dich über Straßen und Wege hin.")
                or T("Wähle unten ein Ziel – der Pfeil zeigt die Richtung, keine Straßen."))
            stop:Hide()
            icon:SetAlpha(.35)
        end
        local g = GuildModule()
        local counts = {guild = g and #g:LivePeers() or 0}
        tabs.guild:SetText(T("Gilde (%d)", counts.guild))
        tabs.trainers:SetText(T("Lehrer"))
        tabs.flights:SetText(T("Flugmeister"))
        tabs.merchants:SetText(T("Händler"))
        tabs.gather:SetText(T("Sammeln"))
        local gatherOn = nav.Gather and nav.Gather.Available()
        if gatherOn then tabs.gather:Show() else tabs.gather:Hide() if self.view == "gather" then self.view = "guild" end end
        if self.view == "explore" then self.view = "guild" end   -- Erkunden steht seit 09.12.2026 in Klassisch
        local merchantsOn = not ONE.FeatureOn or ONE:FeatureOn("nav.merchants")
        if merchantsOn then tabs.merchants:Show() else tabs.merchants:Hide() if self.view == "merchants" then self.view = "guild" end end
        if headerViews then
            local function Go(key) Page.view = key ONE.UI:Refresh() end
            local items = {{key = "guild", label = T("Gilde (%d)", counts.guild), onClick = Go},
                {key = "trainers", label = "Lehrer", onClick = Go}, {key = "flights", label = "Flugmeister", onClick = Go}}
            if merchantsOn then items[#items + 1] = {key = "merchants", label = "Händler", onClick = Go} end
            if gatherOn then items[#items + 1] = {key = "gather", label = "Sammeln", onClick = Go} end
            ONE.UI:SetViews("nav", items, self.view)
        end
        for id, b in pairs(tabs) do
            if id == self.view then if b.LockHighlight then b:LockHighlight() end
            elseif b.UnlockHighlight then b:UnlockHighlight() end
        end
        -- Werkzeugzeile nur bei Lehrern und Haendlern
        local view = self.view
        local withTools = view == "trainers" or view == "merchants" or view == "gather"
        for _, d in ipairs({gatherNode, gatherKind}) do
            if d.frame then if view == "gather" then d.frame:Show() d:Refresh() else d.frame:Hide() end end
        end
        if trainerFilter.frame then
            if view == "trainers" then trainerFilter.frame:Show() trainerFilter:Refresh() else trainerFilter.frame:Hide() end
        end
        if merchantFilter.frame then
            if view == "merchants" then merchantFilter.frame:Show() merchantFilter:Refresh() else merchantFilter.frame:Hide() end
        end
        if view == "trainers" then search:Show() else search:Hide() end
        local items = self:Targets(view)
        local list = withTools and lists.tools or lists.plain
        local other = withTools and lists.plain or lists.tools
        other.box:Hide()
        list.box:Show()
        -- Spaltenkoepfe: bei Sammeln Gebiet/Fundstellen statt Ziel/Wo
        for _, l in ipairs({lists.plain, lists.tools}) do
            if l.headers.name then l.headers.name:SetText(view == "gather" and T("GEBIET") or T("ZIEL")) end
            if l.headers.info then l.headers.info:SetText(view == "gather" and T("FUNDSTELLEN") or T("WO")) end
        end
        list:SetItems(items)
        Page.activeList = list
        if view == "merchants" then
            toolInfo:SetText(T("Gefunden: %d", #items)) toolInfo:Show()
        else
            toolInfo:Hide()
        end
        if view == "gather" then
            local Gt = nav.Gather
            local node, chosen = Gt:Selected()
            local n = node and Gt.Count(node) or 0
            local skill = Gt.Skill(Gt:Kind())
            local prof = Gt:Kind() == "ore" and T("Bergbau") or T("Kräuterkunde")
            local c = Gt.Color(node, skill)
            local parts = {}
            if node then
                local name = c and ("|cff" .. Gt.COLORS[c] .. Gt.Name(node) .. "|r") or Gt.Name(node)
                parts[1] = chosen and T("%s: %d Fundstellen in %d Gebieten", name, n, #items) or T("Vorschlag zum Punkten: %s", name)
            end
            if c then parts[#parts + 1] = T(Gt.COLOR_TEXT[c]) end
            parts[#parts + 1] = skill and T("dein %s: %d", prof, skill) or T("%s nicht gelernt", prof)
            gatherInfo:SetText(table.concat(parts, "  ·  "))
            gatherInfo:Show()
        else
            gatherInfo:Hide()
        end
        if #items == 0 then
            local e = EMPTY[view]
            local title, hint = T(e[1]), T(e[2])
            if view == "guild" and not g then title = T("Das Gildenmodul ist nicht installiert.") end
            if view == "merchants" and nav.Merchants:Filter() ~= "all" and next(nav.Merchants:Store()) then
                title = T("Kein Händler mit diesem Angebot bekannt.")
                hint = T("Oben rechts eine andere Gruppe wählen. Jeder Händler, den du (oder die Gilde) öffnest, kommt dazu.")
            end
            if view == "trainers" and self:TrainerFilter() ~= "all" then
                title = T("Keine passenden Lehrer bekannt.")
                hint = T("Oben rechts eine andere Lehrer-Art wählen. Neue Lehrer merkt sich Guild Trip, sobald du einen ansprichst.")
            end
            if view == "trainers" and not tostring(self.trainerSearch or ""):match("^%s*$") then
                title = T("Kein Lehrer passt zu „%s“.", self.trainerSearch)
                hint = T("Anders schreiben oder oben rechts „Alle Lehrer“ wählen.")
            end
            empty:SetContent(title, hint)
            if empty.ClearAllPoints then empty:ClearAllPoints() end
            empty:SetPoint("TOPLEFT", panel, "TOPLEFT", 24, list.opts.y - 30)
            empty:Show()
        else
            empty:Hide()
        end
    end
end

-- Kachel: wie viele Mitglieder live teilen, Sprung zur Navi-Seite.
local function NaviTile(card, body)
    local count = body:Text("", "body", "text")
    local hint = body:Text(T("Pfeil und Reisetipp zu Mitgliedern"), "small", "soft")
    body:Action(T("Navi öffnen"), function() ONE.UI:OpenLink("nav") end)
    return function()
        local g = GuildModule()
        local n = g and #g:LivePeers() or 0
        count:SetText(n == 1 and T("1 Mitglied live") or T("%d Mitglieder live", n))
        hint:SetText(nav.Arrow.active and T("Navi-Ziel: %s", ShortName(nav.Arrow.target)) or T("Pfeil und Reisetipp zu Mitgliedern"))
    end
end

function Page:Register()
    if not (ONE.UI and ONE.UI.AddTab and ONE.Kit) then return false end
    ONE.Kit:RegisterTile("navi", {title = "NAVI", order = 30, build = NaviTile})
    -- Optionen › Navi (die Funktionen "nav.*" aus Init.lua stehen dort mit)
    if ONE.UI.AddSetting then
        local opt = function(o) o.category = "nav" ONE.UI:AddSetting(o) end
        opt({id = "navStyle", section = "Pfeil", order = 10, kind = "dropdown", width = 200, label = "Aussehen des Pfeils",
            options = function()
                return {{value = "one", text = "Guild Trip (gold)"}, {value = "glass", text = "Glas"}, {value = "blizzard", text = "Blizzard"}}
            end,
            get = function() local st = nav.Arrow:Settings().style return nav.Arrow.STYLES[st or ""] and st or "one" end,
            set = function(v) nav.Arrow:Create() nav.Arrow:SetStyle(v) end})
        -- Weg auf Minimap/Weltkarte: goldene Punkte (Standard) oder Fussspuren
        opt({id = "navRouteStyle", section = "Wegführung", order = 22, kind = "dropdown", width = 200, label = "Weg zeigen als",
            options = function()
                return {{value = "dots", text = "Goldene Punkte"}, {value = "feet", text = "Fußspuren"}}
            end,
            get = function() return nav.RouteDots and nav.RouteDots:Style() or "dots" end,
            set = function(v) if nav.RouteDots then nav.RouteDots:SetStyle(v) end end})
        opt({id = "navLock", section = "Pfeil", order = 11, label = "Festsetzen", tooltip = "Der Pfeil lässt sich dann nicht mehr verschieben.",
            get = function() return nav.Arrow:Settings().locked end,
            set = function(on) nav.Arrow:Create() nav.Arrow:SetLocked(on) end})
        opt({id = "navPlayer", section = "Pfeil", order = 12, label = "Goldener Spielerpfeil",
            tooltip = "Ersetzt dein Spieler-Symbol auf der Minimap durch den goldenen Guild-Trip-Pfeil. Die große Karte behält ihren eigenen Pfeil.",
            get = function() return nav.PlayerArrow:Enabled() end, set = function(on) nav.PlayerArrow:SetEnabled(on) end})
        opt({id = "navReset", section = "Pfeil", order = 13, kind = "button", label = "Pfeil über die Figur setzen",
            onClick = function() nav.Arrow:Create() nav.Arrow:ResetPosition() end})
    end
    if ONE.UI.AddAlias then ONE.UI:AddAlias("nav-gather", "nav", function() Page.view = "gather" end) end
    return ONE.UI:AddTab("nav", T("Navi"), function(panel) return self:Build(panel) end)
end
