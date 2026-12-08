-- Project ONE Berufe: Reiter "Berufe".
-- Links: alles, was du oder deine Gilde herstellen kann (Suche, Beruf-Filter).
-- Rechts: Gegenstand, Rezept und wer es kann (online zuerst, sonst mit Stand)
-- mit "Anfragen": oeffnet das Fluesterfenster mit fertigem Text – absenden
-- tust du selbst mit Enter.
local _, crafting = ...
local ONE = _G.ProjectONE
-- Uebersetzung (ONE.T); ohne Sprachmodul bleibt der deutsche Text.
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end
local Page = {}
crafting.Page = Page


-- Gestaltung (06.12.2026, Seitenraster wie die Startseite): Werkzeugzeile oben (y = 0), darunter
-- Liste links und Karte rechts mit gleicher Oberkante und 12 Abstand. Beide Ansichten
-- ("Rezepte" und "Fehlt dir") teilen dieselbe Aufteilung (Page:Grid). Texte ueber Kit:Text
-- (Schriftstufe + Farbrolle), lange Angaben brechen um statt gekuerzt zu werden.
local GREEN = "|cff80e680"   -- inhaltliche Farbe: online bzw. jetzt lernbar
local NAMEW, PROFW, SLOTS = 196, 92, 8
local function Short(name) return type(name) == "string" and (name:match("^[^-]+") or name) or "" end

-- Farbrolle (text/soft/accent) aus der aktiven Palette, fuer Listenzellen, die je Zeile wechseln
local function Role(fs, role)
    local Th = ONE.Themes
    if not (fs and fs.SetTextColor and Th and Th.Current) then return end
    local p = Th:Current()
    if type(p) ~= "table" then return end
    local c = (ONE.Kit and ONE.Kit.TextColor and ONE.Kit:TextColor(p, role)) or p[role] or p.text
    if c then fs:SetTextColor(c[1], c[2], c[3]) end
end
local function Put(region, parent, point, x, y)
    region:ClearAllPoints()
    region:SetPoint(point, parent, point, x, y)
end
-- Zeilenhoehe einer Schriftstufe (wie Kit:Stack) und Hoehe eines (umbrochenen) Textes
local function LineHeight(level)
    local def = ONE.Kit.levels[level] or ONE.Kit.levels.body
    local scale = ONE.Kit.Settings and ONE.Kit.Settings().fontScale or 1
    return math.ceil(def.size * 1.3 * (scale or 1))
end
local function Height(fs, minimum)
    local h = fs.GetStringHeight and fs:GetStringHeight() or 0
    return math.max(minimum, math.ceil(tonumber(h) or 0))
end
local function HasText(fs)
    local t = fs.GetText and fs:GetText()
    return type(t) == "string" and t ~= ""
end

-- Wer ist gerade online? (Gildenliste, ohne ONE_Guild vorauszusetzen)
function Page:OnlineSet()
    local set = {}
    if not (IsInGuild and IsInGuild()) or type(GetNumGuildMembers) ~= "function" or type(GetGuildRosterInfo) ~= "function" then
        return set
    end
    local total = tonumber((GetNumGuildMembers())) or 0
    for i = 1, math.min(total, 1000) do
        local ok, name, _, _, _, _, _, _, _, online = pcall(GetGuildRosterInfo, i)
        if ok and type(name) == "string" and online then set[name:lower()] = true set[Short(name):lower()] = true end
    end
    return set
end

-- Tag.Monat. oder nil (dann laesst die Anzeige das Datum weg – kein "?")
function Page:Date(stamp)
    local fmt = _G.date or (os and os.date)
    if type(stamp) ~= "number" or stamp <= 0 or type(fmt) ~= "function" then return nil end
    local ok, text = pcall(fmt, "%d.%m.", stamp)
    return ok and type(text) == "string" and text or nil
end

function Page:RequestText(entry, crafter)
    local R = crafting.Recipes
    if entry.trade then
        return T("Hallo %s, ich habe deinen Link (%s) im Chat gesehen. Könntest du mir etwas herstellen?", Short(crafter.name), entry.prof)
    end
    local what = R:ItemLink(entry.itemID) or R:ItemName(entry.itemID) or R:Name(entry.recipeID)
    return T("Hallo %s, könntest du mir %s herstellen? Die Materialien bringe ich gern mit.", Short(crafter.name), what)
end

-- Fluesterfenster mit fertigem Text oeffnen (Spieler sendet selbst).
-- Vorher pruefen, ob du den Gegenstand nutzen kannst (Usable.lua); wenn nicht: erst nachfragen (Nutzer 08.12.2026)
function Page:Ask(entry, crafter)
    local function Go()
        local text = self:RequestText(entry, crafter)
        return ONE:Whisper(crafter.name, text)
    end
    local U = crafting.Usable
    if entry.trade or not (U and entry.itemID) then return Go() end
    return U.Confirm(entry.itemID, crafting.Recipes:ItemName(entry.itemID), Go)
end

-- Seitenraster beider Ansichten: 726 x 437, Werkzeugzeile 26 hoch, Spalten darunter ab y = -38.
function Page:Grid()
    local P = ONE.Kit.page
    local gap = P.gap
    local leftW = math.floor((P.width - gap) * .57)
    return {W = P.width, H = P.height, gap = gap, top = P.toolbarH + gap, leftW = leftW,
        rightX = leftW + gap, rightW = P.width - leftW - gap, infoH = 34}
end

-- Linke Spalte unten: Hinweiszeile (bis zwei Zeilen, bricht um)
local function LeftInfo(parent, g)
    return ONE.Kit:Text(parent, "", "small", "soft", 0, -(g.H - g.infoH), g.leftW, "wrap", 2)
end
-- Leere Liste: gemeinsamer Leer-Hinweis (Titel + Satz) unter den Spaltenkoepfen
local function LeftEmpty(parent, g)
    local region = {x = 0, y = -(g.top + 34), width = g.leftW, height = 140, parentWidth = g.W, parentHeight = g.H}
    local box = ONE.Widgets:EmptyState(parent, region, "", "")
    box:Hide()
    return box
end

-- Detailkarte rechts: Name gross, Unterzeile, Abschnitt, darunter Zeilen mit Knopf rechts
local function DetailCard(parent, g)
    local Kit = ONE.Kit
    local card = Kit:Card(parent, g.rightX, -g.top, g.rightW, g.H - g.top)
    local pad, inner = card.inner.x, card.inner.width
    card.name = Kit:Text(card, "", "heading", "text", pad, card.bodyY, inner, "wrap", 0)
    card.sub = Kit:Text(card, "", "small", "soft", pad, card.bodyY, inner, "wrap", 0)
    card.section, card.rule = Kit:Section(card, "", pad, card.bodyY, inner)
    card.more = Kit:Text(card, "", "small", "soft", pad, card.bodyY, inner, "line")
    card.limit = -(card.cardHeight - Kit.card.bottom - LineHeight("small") - 2)
    return card
end
-- Kopf der Karte setzen; liefert das y, ab dem die Zeilen beginnen
local function PlaceHead(card, title, sub, section)
    local pad = card.inner.x
    local y = card.bodyY
    card.name:SetText(title)
    y = y - Height(card.name, LineHeight("heading")) - 4
    Put(card.sub, card, "TOPLEFT", pad, y)
    card.sub:SetText(sub)
    y = y - Height(card.sub, LineHeight("small")) - 14
    Put(card.section, card, "TOPLEFT", pad, y)
    Put(card.rule, card, "TOPLEFT", pad, y - 21)
    card.section:SetText(section)
    card.rule:Show()
    return y - 30
end
local function ClearHead(card)
    card.name:SetText("") card.sub:SetText("") card.section:SetText("") card.more:SetText("")
    card.rule:Hide()
end
-- Eine Zeile: Haupttext links neben dem Knopf, Nebentext darunter ueber die volle Breite
local function RowSlot(card, mainMode, text, width, onClick)
    local pad, inner = card.inner.x, card.inner.width
    local slot = {}
    slot.main = ONE.Kit:Text(card, "", "body", "text", pad, 0, inner - width - 8, mainMode, 0)
    slot.sub = ONE.Kit:Text(card, "", "small", "soft", pad, 0, inner, "wrap", 0)
    slot.button = ONE.Widgets:Button(card, text, width, 22, "TOPRIGHT", -pad, 0, function() onClick(slot) end)
    slot.button:Hide()
    return slot
end
-- Zeile ab y setzen; liefert die Oberkante der naechsten Zeile
-- (Spielbild 08.12.2026 „sieht etwas gequetscht aus“: Zeilen standen 8 auseinander, Knopf klebte an der Namenszeile –
-- jetzt 3 zwischen Name und Unterzeile, 14 zwischen den Zeilen, Knopf mittig neben beiden)
local function PlaceRow(card, slot, y)
    local pad = card.inner.x
    Put(slot.main, card, "TOPLEFT", pad, y)
    local mainH = math.max(Height(slot.main, LineHeight("body")), 18)
    local subY = y - mainH - 3
    Put(slot.sub, card, "TOPLEFT", pad, subY)
    local subH = HasText(slot.sub) and Height(slot.sub, LineHeight("small")) or 0
    local blockH = mainH + (subH > 0 and (3 + subH) or 0)
    Put(slot.button, card, "TOPRIGHT", -pad, y - math.floor(math.max(0, blockH - 22) / 2))
    return y - blockH - 14
end
local function ClearRow(slot)
    slot.main:SetText("") slot.sub:SetText("") slot.button:Hide()
    if slot.pick then slot.pick:Hide() end
    slot.data = nil
end
-- Zeilen fuellen, so viele wie in die Karte passen; Rest als "+N weitere"
local function FillRows(card, slots, list, y, fill)
    for _, slot in ipairs(slots) do ClearRow(slot) end
    card.more:SetText("")
    local shown = 0
    for i, data in ipairs(list) do
        local slot = slots[i]
        if not slot then break end
        fill(slot, data)
        local nextY = PlaceRow(card, slot, y)
        if nextY < card.limit and i > 1 then ClearRow(slot) break end
        slot.data = data
        shown, y = i, nextY
    end
    if shown < #list then
        Put(card.more, card, "TOPLEFT", card.inner.x, y)
        card.more:SetText(T("+%d weitere", #list - shown))
    end
end

-- Angaben zu einer Person, die das Rezept kann (online zuerst, Datum nur wenn bekannt)
function Page:CrafterInfo(c)
    local when = self:Date(c.stamp)
    if c.chat then
        -- aus dem Chat: "hat verlinkt", nicht sicher; online nur bei Gildenmitgliedern bekannt
        local where = T(crafting.ChatLinks and crafting.ChatLinks.SOURCE_NAMES[c.src] or "Chat")
        local said = when and T("hat am %s im Chat verlinkt (%s)", when, where) or T("hat im Chat verlinkt (%s)", where)
        return (c.online and (GREEN .. T("online") .. "|r  ·  ") or "") .. said
    end
    local parts = {c.online and (GREEN .. T("online") .. "|r") or (when and T("offline · Stand %s", when) or T("offline"))}
    if c.skill then parts[#parts + 1] = T("Fertigkeit %s", tostring(c.skill)) end
    return table.concat(parts, "  ·  ")
end

function Page:Build(panel)
    local R, Kit = crafting.Recipes, ONE.Kit
    local g = self:Grid()
    local W, H, gap = g.W, g.H, g.gap
    local store = R:Store()
    local state = {}

    -- Rezepte (wer kann was herstellen). Die Lehrer stehen seit 23.11.2026 nur noch in Navi › Lehrer
    -- (Nutzer: "nur navi, aber mit suchfunktion"); hier fuehrt ein Knopf dorthin.
    local rv = CreateFrame("Frame", nil, panel)
    rv:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, 0)
    rv:SetSize(W, H)
    -- 29.11.2026: zweite Ansicht "Fehlt dir" (Rezepte, die du noch nicht kannst, mit Quelle und Navi)
    local mv = CreateFrame("Frame", nil, panel)
    mv:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, 0)
    mv:SetSize(W, H)
    local function SetView(key) store.view = key Page:Refresh() end
    -- Ansichten stehen in der Kopfzeile (Symbolleiste); ohne sie (Buch) rechts in der Werkzeugzeile
    if ONE.UI.SetViews and ONE.UI:SetViews("crafting", {{key = "recipes", label = "Rezepte", onClick = SetView},
        {key = "missing", label = "Fehlt dir", onClick = SetView}}, store.view == "missing" and "missing" or "recipes") then
        self.headerViews = true
    else
        self.headerViews = false
        ONE.Widgets:Button(rv, T("Fehlt dir"), 100, 22, "TOPRIGHT", -(150 + gap), -2, function() SetView("missing") end)
        ONE.Widgets:Button(mv, T("Rezepte"), 100, 22, "TOPRIGHT", 0, -2, function() SetView("recipes") end)
    end
    self:BuildMissing(mv, g)

    -- Werkzeugzeile (y = 0): Suche · Beruf · Person ... rechts "Lehrer im Navi"
    local narrow = not self.headerViews
    local searchW, profW, personW = narrow and 140 or 180, narrow and 140 or 150, narrow and 144 or 170
    local okSearch, search = pcall(CreateFrame, "EditBox", nil, rv, "SearchBoxTemplate")
    if not okSearch or not search then search = CreateFrame("EditBox", nil, rv) end
    search:SetSize(searchW, 22)
    search:SetPoint("TOPLEFT", rv, "TOPLEFT", 6, -2)
    if search.SetAutoFocus then search:SetAutoFocus(false) end
    -- An/Aus als Haekchen, Auswahl als Dropdown (Blizzard-Bausteine aus dem Kit)
    -- "Rezepte teilen" steht in Optionen › Teilen
    local profX = 6 + searchW + gap
    local filter = Kit:Dropdown(rv, {point = "TOPLEFT", x = profX, y = 0, width = profW,
        options = function()
            local out = {{value = nil, text = T("Alle Berufe")}}
            for _, prof in ipairs(Page:Professions()) do out[#out + 1] = {value = prof, text = prof} end
            return out
        end,
        get = function() return store.filter end, set = function(v) store.filter = v end,
        onChange = function() Page:Refresh() end})
    -- Rezepte einer Person (Nutzer 28.11.2026: "auf einen Namen klicken und sehen, was er gelernt hat"):
    -- Auswahl "Person" hier, Klick auf einen Namen rechts in der Karte setzt sie ebenfalls
    local person = Kit:Dropdown(rv, {point = "TOPLEFT", x = profX + profW + gap, y = 0, width = personW,
        options = function()
            local out = {{value = nil, text = T("Alle Personen")}}
            for _, p in ipairs(Page:People()) do
                out[#out + 1] = {value = p.name, text = (p.me and T("%s (du)", p.name) or p.name) .. "  (" .. p.count .. ")"}
            end
            return out
        end,
        get = function() return state.person end, set = function(v) state.person = v end,
        onChange = function() Page:Refresh() end})
    local toTrainers = ONE.Widgets:Button(rv, T("Lehrer im Navi"), 150, 22, "TOPRIGHT", 0, -2, function()
        Page:OpenTrainers(store.filter)
    end)
    if toTrainers.HookScript then
        toTrainers:HookScript("OnEnter", function(b)
            if not GameTooltip then return end
            GameTooltip:SetOwner(b, "ANCHOR_RIGHT")
            GameTooltip:AddLine(T("Zeigt in Navi › Lehrer die Lehrer für den gewählten Beruf – mit Suche und Navi-Pfeil."), 1, 1, 1, true)
            GameTooltip:Show()
        end)
        toTrainers:HookScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    end

    -- Links: Liste, darunter deine Berufe bzw. die Berufe der gewaehlten Person
    local list = Kit:List(rv, {x = 0, y = -g.top, width = g.leftW, height = H - g.top - g.infoH - 6, rowHeight = 22,
        columns = {
            {key = "item", title = "GEGENSTAND", width = NAMEW, indent = 20},
            {key = "prof", title = "BERUF", width = PROFW},
            {key = "who", title = "WER", width = g.leftW - 24 - 6 - NAMEW - PROFW - 16, align = "CENTER"},
        },
        render = function(row, e, cells)
            if not row.icon then
                row.icon = row:CreateTexture(nil, "ARTWORK")
                row.icon:SetSize(16, 16)
                row.icon:SetPoint("LEFT", row, "LEFT", 6, 0)
            end
            local icon = e.itemID and e.itemID > 0 and C_Item and type(C_Item.GetItemIconByID) == "function"
                and select(2, pcall(C_Item.GetItemIconByID, e.itemID))
            row.icon:SetTexture(type(icon) == "number" and icon or "Interface\\Icons\\INV_Misc_QuestionMark")
            if ONE.Glass and ONE.Glass.RoundIcon then ONE.Glass:RoundIcon(row, row.icon) end
            cells.item:SetText(e.label)
            Role(cells.item, "text")
            cells.prof:SetText(e.prof)
            Role(cells.prof, "soft")
            cells.who:SetText(e.online > 0 and (GREEN .. e.online .. "|r/" .. #e.crafters) or tostring(#e.crafters))
            Role(cells.who, "soft")
            row.selection = row.selection or Kit:Selection(row)
            row.selection:Set(state.entry and state.entry.recipeID == e.recipeID)
        end,
        onClick = function(_, e)
            -- Umschalt+Klick: Gegenstand in den Chat (GT-Chat oder WoW-Chat)
            if e.itemID and e.itemID > 0 and ONE.ItemClick and ONE:ItemClick(e.itemID) then return end
            state.entry = e Page:Refresh()
        end,
        onEnter = function(row, e)
            if not GameTooltip then return end
            GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
            local link = R:ItemLink(e.itemID)
            if link and pcall(GameTooltip.SetHyperlink, GameTooltip, link) then
                GameTooltip:Show()
                return
            end
            GameTooltip:SetText(e.label)
            GameTooltip:AddLine(e.prof, 1, 1, 1)
            GameTooltip:Show()
        end,
    })
    local mine = LeftInfo(rv, g)
    local empty = LeftEmpty(rv, g)

    -- Rechts: Detailkarte – Gegenstand, Rezept, wer es herstellen kann (je Zeile "Anfragen")
    local card = DetailCard(rv, g)
    local rows = {}
    for i = 1, SLOTS do
        local slot = RowSlot(card, "line", T("Anfragen"), 80, function(s)
            local c = s.data
            if c and state.entry then Page:Ask(state.entry, c) end
        end)
        -- "Ansehen" (fremdes Berufsfenster) entfernt 29.11.2026: Forever oeffnet fremde Berufsfenster nicht
        -- (Nutzer 22.11.: auch nicht ueber J / WoW-Gildenfenster)
        -- Name anklicken: alle Rezepte dieser Person links zeigen
        local pick = CreateFrame("Button", nil, card)
        pick:SetPoint("TOPLEFT", slot.main, "TOPLEFT", -2, 2)
        pick:SetPoint("BOTTOMRIGHT", slot.main, "BOTTOMRIGHT", 2, -2)
        pick:SetScript("OnClick", function()
            local c = slot.data
            if c then state.person = Short(c.name) Page:Refresh() end
        end)
        pick:SetScript("OnEnter", function(b)
            local c = slot.data
            if not (GameTooltip and c) then return end
            GameTooltip:SetOwner(b, "ANCHOR_RIGHT")
            GameTooltip:AddLine(T("Alle Rezepte von %s zeigen", Short(c.name)), 1, 1, 1)
            GameTooltip:Show()
        end)
        pick:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
        pick:Hide()
        slot.pick = pick
        rows[i] = slot
    end
    self.frames = self.frames or {}
    self.frames.recipes = {list = list.box, card = card, search = search, info = mine, empty = empty}

    local function Changed() Page:Refresh() end
    if search.HookScript then search:HookScript("OnTextChanged", Changed) end

    self.refresh = function()
        if store.view == "missing" then
            rv:Hide() mv:Show()
            if self.headerViews and ONE.UI.SetActiveView then ONE.UI:SetActiveView("crafting", "missing") end
            return Page:RefreshMissing()
        end
        mv:Hide()
        if self.headerViews and ONE.UI.SetActiveView then ONE.UI:SetActiveView("crafting", "recipes") end
        rv:Show()
        filter:Refresh()
        if state.person then
            local profs = Page:PersonProfessions(state.person)
            mine:SetText(T("Rezepte von %s", state.person)
                .. (#profs > 0 and ("  ·  " .. table.concat(profs, "  ·  ")) or "")
                .. "  " .. T("(Auswahl „Alle Personen“ zeigt wieder alle)"))
            Role(mine, "text")
        else
            local own = {}
            for prof, data in pairs(R:Mine()) do
                own[#own + 1] = prof .. (data.skill and (" " .. data.skill .. (data.max and ("/" .. data.max) or "")) or "")
            end
            table.sort(own)
            mine:SetText(#own > 0 and T("Deine Berufe: %s", table.concat(own, "  ·  "))
                or T("Öffne jedes deiner Berufsfenster einmal, dann kennt Guild Trip deine Rezepte."))
            Role(mine, "soft")
        end
        local online = Page:OnlineSet()
        local query = string.lower(search.GetText and search:GetText() or "")
        local items = {}
        person:Refresh()
        for _, e in ipairs(R:Catalog()) do
            if (not store.filter or e.prof == store.filter) and Page.HasCrafter(e, state.person) then
                e.label = e.trade and T("%s (ganzer Beruf)", e.prof) or R:ItemName(e.itemID) or R:Name(e.recipeID)
                -- Suche auch nach Namen: "Grimm" findet alles, was Grimm herstellen kann
                local names = {}
                for _, c in ipairs(e.crafters) do names[#names + 1] = Short(c.name) end
                local hay = string.lower(e.label .. " " .. (e.trade and e.prof or R:Name(e.recipeID)) .. " " .. table.concat(names, " "))
                if query == "" or hay:find(query, 1, true) then
                    e.online = 0
                    for _, c in ipairs(e.crafters) do
                        c.online = c.me or online[c.name:lower()] or online[Short(c.name):lower()] or false
                        if c.online and not c.me then e.online = e.online + 1 end
                    end
                    table.sort(e.crafters, function(a, b)
                        if a.online ~= b.online then return a.online end
                        if (a.chat or false) ~= (b.chat or false) then return not a.chat end
                        if a.chat then return (a.stamp or 0) > (b.stamp or 0) end
                        return (a.skill or 0) > (b.skill or 0)
                    end)
                    items[#items + 1] = e
                end
            end
        end
        table.sort(items, function(a, b)
            if a.prof ~= b.prof then return a.prof < b.prof end
            return a.label < b.label
        end)
        local still
        for _, e in ipairs(items) do if state.entry and e.recipeID == state.entry.recipeID then still = e end end
        state.entry = still or items[1]
        list:SetItems(items)
        if #items == 0 then
            if query ~= "" then
                empty:SetContent(T("Nichts gefunden"), T("Anderen Suchbegriff probieren oder Beruf und Person auf „Alle“ stellen."))
            else
                empty:SetContent(T("Noch keine Rezepte bekannt"),
                    T("Öffne deine Berufsfenster und bitte die Gilde, „Rezepte teilen“ einzuschalten."))
            end
            empty:Show()
        else
            empty:Hide()
        end
        local e = state.entry
        if not e then
            ClearHead(card)
            for _, slot in ipairs(rows) do ClearRow(slot) end
            return
        end
        local usable = not e.trade and crafting.Usable and crafting.Usable.Line(crafting.Usable.Check(e.itemID))
        local y = PlaceHead(card, e.label,
            e.trade and T("Im Chat verlinkt – frag per „Anfragen“, was er herstellen kann")
                or (R:Name(e.recipeID) .. "  ·  " .. e.prof .. (usable and ("\n" .. usable) or "")),
            e.trade and T("WER HAT DEN BERUF VERLINKT?") or T("WER KANN ES HERSTELLEN?"))
        FillRows(card, rows, e.crafters, y, function(slot, c)
            slot.main:SetText(c.me and T("%s (du)", Short(c.name)) or Short(c.name))
            Role(slot.main, c.online and "text" or "soft")
            slot.sub:SetText(Page:CrafterInfo(c))
            slot.pick:Show()
            if not c.me then slot.button:Show() end
        end)
    end
    return self.refresh
end

-- ===== Ansicht "Fehlt dir": Rezepte, die du noch nicht kannst (Finder.lua) =====
-- Gleiche Aufteilung wie "Rezepte": Auswahl oben, Liste links, Karte rechts.
function Page:BuildMissing(mv, g)
    local Fd, R, Kit, store = crafting.Finder, crafting.Recipes, ONE.Kit, crafting.Recipes:Store()
    if type(g) ~= "table" then g = self:Grid() end
    local H = g.H
    local state = {}
    local profDrop = Kit:Dropdown(mv, {point = "TOPLEFT", x = 0, y = 0, width = 200,
        options = function()
            local out = {{value = nil, text = T("Alle deine Berufe")}}
            for _, p in ipairs(Fd:MyProfessions()) do out[#out + 1] = {value = p.prof, text = p.prof .. " " .. p.skill} end
            return out
        end,
        get = function() return store.missFilter end, set = function(v) store.missFilter = v end,
        onChange = function() Page:RefreshMissing() end})
    local list = Kit:List(mv, {x = 0, y = -g.top, width = g.leftW, height = H - g.top - g.infoH - 6, rowHeight = 22,
        columns = {
            {key = "recipe", title = "REZEPT", width = NAMEW, indent = 20},
            {key = "prof", title = "BERUF", width = PROFW},
            {key = "rank", title = "LERNBAR", width = g.leftW - 24 - 6 - NAMEW - PROFW - 16, align = "CENTER"},
        },
        render = function(row, e, cells)
            if not row.icon then
                row.icon = row:CreateTexture(nil, "ARTWORK")
                row.icon:SetSize(16, 16)
                row.icon:SetPoint("LEFT", row, "LEFT", 6, 0)
            end
            local icon = C_Item and type(C_Item.GetItemIconByID) == "function" and select(2, pcall(C_Item.GetItemIconByID, e.item))
            row.icon:SetTexture(type(icon) == "number" and icon or "Interface\\Icons\\INV_Scroll_03")
            cells.recipe:SetText(e.label)
            -- gruen = jetzt lernbar (inhaltliche Farbe), sonst Nebentext
            if e.canLearn then cells.recipe:SetTextColor(.5, 1, .5) else Role(cells.recipe, "soft") end
            cells.prof:SetText(e.prof)
            Role(cells.prof, "soft")
            cells.rank:SetText(T("ab %d", e.rank))
            Role(cells.rank, "soft")
            row.selection = row.selection or Kit:Selection(row)
            row.selection:Set(state.entry and state.entry.spell == e.spell)
        end,
        onClick = function(_, e)
            if ONE.ItemClick and ONE:ItemClick(e.item) then return end -- Umschalt+Klick: Rezept in den Chat
            state.entry = e Page:RefreshMissing()
        end,
        onEnter = function(row, e)
            if not GameTooltip then return end
            GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
            local link = R:ItemLink(e.item)
            if link and pcall(GameTooltip.SetHyperlink, GameTooltip, link) then return GameTooltip:Show() end
            GameTooltip:SetText(e.label)
            GameTooltip:Show()
        end,
    })
    local head = LeftInfo(mv, g)
    local empty = LeftEmpty(mv, g)
    local card = DetailCard(mv, g)
    local rows = {}
    for i = 1, SLOTS do
        rows[i] = RowSlot(card, "wrap", T("Hinführen"), 90, function(s)
            local src = s.data
            local navi = ONE.modules and ONE.modules.nav
            if src and src.map and navi and navi.PointTo then navi:PointTo(src.name, src.map, src.x, src.y, {service = true}) end
        end)
    end
    local hide = Kit:CardAction(card, T("Nicht mehr anzeigen"), function()
        if state.entry then
            local _, f = Fd:Store()
            f.ignore[state.entry.spell] = true
            Fd:Rebuild()
            state.entry = nil
            Page:RefreshMissing()
        end
    end)
    -- Zeilen enden ueber dem Knopf unten in der Karte
    card.limit = card.limit + ONE.Geometry.tokens.actionHeights.compact + 8
    self.frames = self.frames or {}
    self.frames.missing = {list = list.box, card = card, info = head, empty = empty, toolbar = profDrop}
    self.refreshMissing = function()
        profDrop:Refresh()
        local items = Fd:Missing(store.missFilter)
        local now = 0
        for _, e in ipairs(items) do
            e.label = R:ItemName(e.item) or R:Name(e.spell)
            if e.canLearn then now = now + 1 end
        end
        local still
        for _, e in ipairs(items) do if state.entry and e.spell == state.entry.spell then still = e end end
        state.entry = still or items[1]
        list:SetItems(items)
        local profs = Fd:MyProfessions()
        if #profs == 0 then
            head:SetText("")
            empty:SetContent(T("Noch keine Berufe bekannt"),
                T("Öffne jedes deiner Berufsfenster einmal, dann weiß Guild Trip, was dir fehlt."))
            empty:Show()
        elseif #items == 0 then
            head:SetText("")
            empty:SetContent(T("Alles gelernt"), T("Dir fehlt kein Rezept mit bekannter Quelle."))
            empty:Show()
        else
            head:SetText(T("%d Rezepte fehlen dir, %d davon kannst du jetzt lernen (grün).", #items, now))
            empty:Hide()
        end
        local e = state.entry
        if not e then
            ClearHead(card)
            for _, slot in ipairs(rows) do ClearRow(slot) end
            hide:Hide()
            return
        end
        hide:Show()
        local skill = 0
        for _, p in ipairs(profs) do if p.prof == e.prof then skill = p.skill end end
        local y = PlaceHead(card, e.label,
            e.prof .. "  ·  " .. (e.canLearn and (GREEN .. T("kannst du jetzt lernen") .. "|r")
                or T("ab Fertigkeit %d (du hast %d)", e.rank, skill)),
            T("WO BEKOMMST DU ES?"))
        FillRows(card, rows, e.sources, y, function(slot, src)
            slot.main:SetText(Fd.SourceText(src))
            local area = Fd.AreaName(src.map)
            local extra = src.seen and (src.by and T("gesehen von %s", Short(src.by)) or T("von dir gesehen")) or nil
            slot.sub:SetText((area or "") .. (extra and ((area and "  ·  " or "") .. extra) or ""))
            if src.map and src.x then slot.button:Show() end
        end)
    end
end
function Page:RefreshMissing() if self.refreshMissing then self.refreshMissing() end end

-- Kann diese Person (Kurzname) das Rezept? nil = keine Auswahl -> alle
function Page.HasCrafter(e, person)
    if not person then return true end
    local want = person:lower()
    for _, c in ipairs(e.crafters or {}) do if Short(c.name):lower() == want then return true end end
    return false
end
-- Alle Personen mit Rezepten: {name, count, me}, du zuerst, dann nach Name
function Page:People()
    local by = {}
    for _, e in ipairs(crafting.Recipes:Catalog()) do
        for _, c in ipairs(e.crafters) do
            local n = Short(c.name)
            local p = by[n]
            if not p then p = {name = n, count = 0, me = c.me} by[n] = p end
            p.count = p.count + 1
            if c.me then p.me = true end
        end
    end
    local out = {}
    for _, p in pairs(by) do out[#out + 1] = p end
    table.sort(out, function(a, b)
        if (a.me or false) ~= (b.me or false) then return a.me end
        return a.name:lower() < b.name:lower()
    end)
    return out
end
-- Berufe einer Person mit Fertigkeit: {"Schneiderei 150", ...}
function Page:PersonProfessions(person)
    local R = crafting.Recipes
    local s, want, out = R:Store(), person:lower(), {}
    local function Add(profs)
        for prof, data in pairs(profs or {}) do
            -- ohne bekannte Fertigkeit nur der Beruf (kein "?")
            if type(data) == "table" then out[#out + 1] = prof .. (data.skill and (" " .. tostring(data.skill)) or "") end
        end
    end
    if Short(R.Me()):lower() == want then Add(R:Mine()) end
    for owner, profs in pairs(s.guild or {}) do
        if Short(owner):lower() == want then Add(profs) end
    end
    table.sort(out)
    return out
end

-- Navi › Lehrer oeffnen, passend zum gewaehlten Beruf (sonst alle Berufslehrer)
function Page:OpenTrainers(prof)
    local navi = ONE.modules and ONE.modules.nav
    if not (navi and navi.ShowTrainers and (not ONE.IsEnabled or ONE:IsEnabled("nav"))) then
        ONE:Print(T("Die Lehrer stehen im Navi – das Modul Navigation ist aus.")) return false
    end
    local filter = "profession"
    if prof then
        for _, e in ipairs(crafting.Trainers:All()) do
            if e.kind == "profession" and e.what == prof then filter = "p:" .. prof break end
        end
    end
    return navi:ShowTrainers(filter)
end

function Page:Professions()
    local seen, out = {}, {}
    for _, e in ipairs(crafting.Recipes:Catalog()) do
        if not seen[e.prof] then seen[e.prof] = true out[#out + 1] = e.prof end
    end
    table.sort(out)
    return out
end

function Page:Refresh() if self.refresh then self.refresh() end end

function Page:Register()
    if not (ONE.UI and ONE.UI.AddTab and ONE.Kit) then return false end
    -- Gilde-Seite "Was steht an": faellige Ausbildung beim Berufslehrer
    if ONE.UI.AddFeed then
        ONE.UI:AddFeed("crafting", function()
            local out = {}
            local level = type(UnitLevel) == "function" and UnitLevel("player") or 0
            for _, d in ipairs(crafting.Trainers:Due(crafting.Trainers:MyProfessions(), level)) do
                if d.ready then
                    local item = {icon = "Interface\\Icons\\Trade_BlackSmithing", link = "nav-trainers", sort = 30, text = d.text}
                    -- Navi zum naechsten Lehrer, der diese Stufe lehrt
                    local e = crafting.Trainers:BestFor(d.prof, d.rank)
                    local navi = ONE.modules and ONE.modules.nav
                    if e and navi and navi.PointTo then
                        item.naviTip = T("Zu %s (%s)", e.npc, T(e.area or ""))
                        item.navi = function() navi:PointTo(e.npc, e.map, e.x, e.y, {service = true}) end
                    end
                    out[#out + 1] = item
                end
            end
            return out
        end)
    end
    if ONE.UI.AddShareOption then
        ONE.UI:AddShareOption({id = "recipes", module = "crafting", order = 30, label = "Rezepte teilen",
            tooltip = "Deine Rezepte für die Gilde sichtbar machen (nur mit Guild Trip, jederzeit abschaltbar).",
            get = function() return crafting.Share:IsSharing() end, set = function(on) crafting.Share:SetSharing(on) end})
    end
    -- "!" an der Minimap und "Was steht an" (faellige Ausbildung) fuehren zu Navi › Lehrer (Berufe)
    if ONE.UI.AddAlias then
        ONE.UI:AddAlias("nav-trainers", "nav", function()
            local navi = ONE.modules and ONE.modules.nav
            if navi and navi.ShowTrainers then navi:ShowTrainers("profession", true) end
            if ONE.MinimapButton and ONE.MinimapButton.ClearAlert then ONE.MinimapButton:ClearAlert("crafting") end
        end)
    end
    return ONE.UI:AddTab("crafting", T("Berufe"), function(panel) return self:Build(panel) end)
end
