-- Project ONE Berufe: Reiter "Berufe".
-- Links: alles, was du oder deine Gilde herstellen kann (Suche, Beruf-Filter).
-- Rechts: Gegenstand, Rezept und wer es kann (online zuerst, sonst mit Stand)
-- mit "Anfragen": oeffnet das Fluesterfenster mit fertigem Text – absenden
-- tust du selbst mit Enter.
local _, crafting = ...
local ONE = _G.ProjectONE
local function Paint(tex, r, g, b, a) tex:SetColorTexture(r, g, b, a) end
-- Uebersetzung (ONE.T); ohne Sprachmodul bleibt der deutsche Text.
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end
local Page = {rows = 6}
crafting.Page = Page

local function Text(parent, font, x, y, width, role, text)
    local fs = parent:CreateFontString(nil, "OVERLAY", font)
    fs:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    fs:SetWidth(width)
    fs:SetJustifyH("LEFT")
    if ONE.Fit then ONE.Fit:Line(fs) end
    fs:SetText(T(text or ""))
    if ONE.Themes then ONE.Themes:RegisterText(fs, role or "text") end
    return fs
end
local function Short(name) return type(name) == "string" and (name:match("^[^-]+") or name) or "?" end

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

function Page:Date(stamp)
    if type(stamp) ~= "number" or stamp <= 0 or type(date) ~= "function" then return "?" end
    local ok, text = pcall(date, "%d.%m.", stamp)
    return ok and text or "?"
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
function Page:Ask(entry, crafter)
    local text = self:RequestText(entry, crafter)
    return ONE:Whisper(crafter.name, text)
end

function Page:Build(panel)
    local R, S = crafting.Recipes, crafting.Share
    local W, H = ONE.UI.Layout.width, ONE.Geometry.tokens.contentHeight
    local leftW, gap = 430, 12
    local rightX, rightW = leftW + gap, W - leftW - gap
    local store = R:Store()
    local state = {}

    local pageTitle = Text(panel, "GTFont_GameFontNormalLarge", 0, -4, 80, "accent", T("Berufe"))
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
    if ONE.UI.SetViews and ONE.UI:SetViews("crafting", {{key = "recipes", label = "Rezepte", onClick = SetView},
        {key = "missing", label = "Fehlt dir", onClick = SetView}}, store.view == "missing" and "missing" or "recipes") then
        ONE.UI:RetireButtons(pageTitle)
        self.headerViews = true
    else
        ONE.Widgets:Button(rv, T("Fehlt dir"), 100, 22, "TOPRIGHT", -334, -2, function() SetView("missing") end)
        ONE.Widgets:Button(mv, T("Rezepte"), 100, 22, "TOPRIGHT", -178, -2, function() SetView("recipes") end)
    end
    self:BuildMissing(mv, W, H)
    local toTrainers = ONE.Widgets:Button(rv, T("Lehrer in der Navi"), 150, 22, "TOPRIGHT", -178, -2, function()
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
    -- An/Aus als Haekchen, Auswahl als Dropdown (Blizzard-Bausteine aus dem Kit)
    -- "Rezepte teilen" steht in Optionen › Teilen
    local filter = ONE.Kit:Dropdown(rv, {point = "TOPRIGHT", x = 0, y = -2, width = 170,
        options = function()
            local out = {{value = nil, text = T("Alle Berufe")}}
            for _, prof in ipairs(Page:Professions()) do out[#out + 1] = {value = prof, text = prof} end
            return out
        end,
        get = function() return store.filter end, set = function(v) store.filter = v end,
        onChange = function() Page:Refresh() end})
    local mine = Text(rv, "GTFont_GameFontHighlightSmall", 0, -30, W, "soft")
    -- Buch: eigene Berufe rechts unter dem Auswahlfeld (zweizeilig), nicht ueber die Falz
    local okSearch, search = pcall(CreateFrame, "EditBox", nil, rv, "SearchBoxTemplate")
    if not okSearch or not search then search = CreateFrame("EditBox", nil, rv) end
    search:SetSize(leftW - 8, 22)
    search:SetPoint("TOPLEFT", rv, "TOPLEFT", 6, -50)
    if search.SetAutoFocus then search:SetAutoFocus(false) end
    -- Rezepte einer Person (Nutzer 28.11.2026: "auf einen Namen klicken und sehen, was er gelernt hat"):
    -- Auswahl "Person" hier, Klick auf einen Namen rechts in der Karte setzt sie ebenfalls
    local person = ONE.Kit:Dropdown(rv, {point = "TOPLEFT", x = rightX, y = -48, width = math.min(220, rightW),
        options = function()
            local out = {{value = nil, text = T("Alle Personen")}}
            for _, p in ipairs(Page:People()) do
                out[#out + 1] = {value = p.name, text = (p.me and T("%s (du)", p.name) or p.name) .. "  (" .. p.count .. ")"}
            end
            return out
        end,
        get = function() return state.person end, set = function(v) state.person = v end,
        onChange = function() Page:Refresh() end})

    local list = ONE.Kit:List(rv, {x = 0, y = -80, width = leftW, height = H - 80, rowHeight = 22,
        columns = {
            {key = "item", title = "GEGENSTAND", width = leftW < 400 and 168 or 236, indent = 20},
            {key = "prof", title = "BERUF", width = leftW < 400 and 84 or 96},
            {key = "who", title = "WER", width = leftW - 24 - 6 - (leftW < 400 and 168 or 236) - (leftW < 400 and 84 or 96) - 16, align = "CENTER"},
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
            cells.item:SetTextColor(1, .82, 0)
            cells.prof:SetText(e.prof)
            cells.prof:SetTextColor(.85, .85, .85)
            cells.who:SetText(e.online > 0 and ("|cff80e680" .. e.online .. "|r/" .. #e.crafters) or tostring(#e.crafters))
            cells.who:SetTextColor(.85, .85, .85)
            if not row.selection then
                row.selection = row:CreateTexture(nil, "BACKGROUND", nil, 1)
                row.selection:SetAllPoints(row)
                Paint(row.selection, 1, .82, 0, .14)
            end
            if state.entry and state.entry.recipeID == e.recipeID then row.selection:Show() else row.selection:Hide() end
        end,
        onClick = function(_, e) state.entry = e Page:Refresh() end,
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
    local empty = Text(rv, "GTFont_GameFontHighlight", 16, -120, leftW - 32, "soft")
    if empty.SetWordWrap then empty:SetWordWrap(true) end

    -- Detailkarte rechts
    local card = CreateFrame("Frame", nil, rv)
    card:SetPoint("TOPLEFT", rv, "TOPLEFT", rightX, -80)
    card:SetSize(rightW, H - 80)
    if ONE.Themes then ONE.Themes:RegisterPanel(card) end
    local inner = rightW - 28
    local title = Text(card, "GTFont_GameFontNormal", 14, -12, inner, "accent")
    local recipe = Text(card, "GTFont_GameFontHighlightSmall", 14, -32, inner, "soft")
    local head = Text(card, "GTFont_GameFontNormalSmall", 14, -56, inner, "accent")
    local rows = {}
    for i = 1, self.rows do
        local y = -74 - (i - 1) * 40
        local name = Text(card, "GTFont_GameFontHighlight", 14, y, inner - 86, "text")
        local info = Text(card, "GTFont_GameFontHighlightSmall", 14, y - 17, inner - 86, "soft")
        local ask = ONE.Widgets:Button(card, T("Anfragen"), 80, 22, "TOPRIGHT", -10, y + 2, function()
            local c = rows[i].crafter
            if c and state.entry then Page:Ask(state.entry, c) end
        end)
        -- "Ansehen" (fremdes Berufsfenster) entfernt 29.11.2026: Forever oeffnet fremde Berufsfenster nicht
        -- (Nutzer 22.11.: auch nicht ueber J / WoW-Gildenfenster)
        local view = {Show = function() end, Hide = function() end}
        -- Name anklicken: alle Rezepte dieser Person links zeigen
        local pick = CreateFrame("Button", nil, card)
        pick:SetPoint("TOPLEFT", name, "TOPLEFT", -2, 2)
        pick:SetPoint("BOTTOMRIGHT", name, "BOTTOMRIGHT", 2, -2)
        pick:SetScript("OnClick", function()
            local c = rows[i].crafter
            if c then state.person = Short(c.name) Page:Refresh() end
        end)
        pick:SetScript("OnEnter", function(b)
            local c = rows[i].crafter
            if not (GameTooltip and c) then return end
            GameTooltip:SetOwner(b, "ANCHOR_RIGHT")
            GameTooltip:AddLine(T("Alle Rezepte von %s zeigen", Short(c.name)), 1, 1, 1)
            GameTooltip:Show()
        end)
        pick:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
        rows[i] = {name = name, info = info, ask = ask, view = view, pick = pick}
    end
    local more = Text(card, "GTFont_GameFontDisableSmall", 14, -74 - self.rows * 40, inner, "soft")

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
        local own = {}
        for prof, data in pairs(R:Mine()) do own[#own + 1] = prof .. " " .. (data.skill or 0) .. "/" .. (data.max or 0) end
        table.sort(own)
        mine:SetText(#own > 0 and T("Deine Berufe: %s", table.concat(own, "  ·  "))
            or T("Öffne jedes deiner Berufsfenster einmal, dann kennt Guild Trip deine Rezepte."))
        if state.person then
            local profs = Page:PersonProfessions(state.person)
            mine:SetText("|cffffd100" .. T("Rezepte von %s", state.person) .. "|r"
                .. (#profs > 0 and ("  ·  " .. table.concat(profs, "  ·  ")) or "")
                .. "  |cffaaaaaa" .. T("(Auswahl „Alle Personen“ zeigt wieder alle)") .. "|r")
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
        list:SetItems(items)
        if #items == 0 then
            empty:SetText(query ~= "" and T("Nichts gefunden. Anderen Suchbegriff probieren.")
                or T("Noch keine Rezepte bekannt. Öffne deine Berufsfenster und bitte die Gilde, "
                .. "„Rezepte teilen“ einzuschalten."))
        else
            empty:SetText("")
        end
        local still
        for _, e in ipairs(items) do if state.entry and e.recipeID == state.entry.recipeID then still = e end end
        state.entry = still or items[1]
        local e = state.entry
        for _, r in ipairs(rows) do r.name:SetText("") r.info:SetText("") r.ask:Hide() r.view:Hide() r.pick:Hide() r.crafter = nil end
        more:SetText("")
        if not e then title:SetText("") recipe:SetText("") head:SetText("") return end
        title:SetText(e.label)
        recipe:SetText(e.trade and T("Im Chat verlinkt – frag per „Anfragen“, was er herstellen kann")
            or (R:Name(e.recipeID) .. "  ·  " .. e.prof))
        head:SetText(e.trade and T("WER HAT DEN BERUF VERLINKT?") or T("WER KANN ES HERSTELLEN?"))
        for i, c in ipairs(e.crafters) do
            if i > #rows then more:SetText(T("+%d weitere", #e.crafters - #rows)) break end
            local row = rows[i]
            row.crafter = c
            row.pick:Show()
            row.name:SetText(c.me and T("%s (du)", Short(c.name)) or Short(c.name))
            row.name:SetTextColor(c.online and 1 or .6, c.online and 1 or .6, c.online and 1 or .6)
            if c.chat then
                -- aus dem Chat: "hat verlinkt", nicht sicher; online nur bei Gildenmitgliedern bekannt
                local where = T(crafting.ChatLinks.SOURCE_NAMES[c.src] or "Chat")
                row.info:SetText((c.online and ("|cff80e680" .. T("online") .. "|r  ·  ") or "")
                    .. T("hat am %s im Chat verlinkt (%s)", Page:Date(c.stamp), where))
                row.name:SetTextColor(c.online and 1 or .8, c.online and 1 or .8, c.online and 1 or .8)
            else
                row.info:SetText((c.online and ("|cff80e680" .. T("online") .. "|r") or T("offline · Stand %s", Page:Date(c.stamp)))
                    .. "  ·  " .. T("Fertigkeit %s", tostring(c.skill or "?")))
            end
            if not c.me then row.ask:Show() end
            row.name:SetWidth(inner - 86)
        end
    end
    return self.refresh
end

-- ===== Ansicht "Fehlt dir": Rezepte, die du noch nicht kannst (Finder.lua) =====
function Page:BuildMissing(mv, W, H)
    local Fd, R, store = crafting.Finder, crafting.Recipes, crafting.Recipes:Store()
    local leftW, cardX = 430, 442
    local state = {}
    local head = Text(mv, "GTFont_GameFontHighlightSmall", 0, -30, W - 190, "soft")
    local profDrop = ONE.Kit:Dropdown(mv, {point = "TOPRIGHT", x = 0, y = -2, width = 170,
        options = function()
            local out = {{value = nil, text = T("Alle deine Berufe")}}
            for _, p in ipairs(Fd:MyProfessions()) do out[#out + 1] = {value = p.prof, text = p.prof .. " " .. p.skill} end
            return out
        end,
        get = function() return store.missFilter end, set = function(v) store.missFilter = v end,
        onChange = function() Page:RefreshMissing() end})
    local NAMEW, PROFW = 236, 96
    local list = ONE.Kit:List(mv, {x = 0, y = -56, width = leftW, height = H - 56, rowHeight = 22,
        columns = {
            {key = "recipe", title = "REZEPT", width = NAMEW, indent = 20},
            {key = "prof", title = "BERUF", width = PROFW},
            {key = "rank", title = "AB", width = leftW - 24 - 6 - NAMEW - PROFW - 16, align = "CENTER"},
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
            if e.canLearn then cells.recipe:SetTextColor(.5, 1, .5) else cells.recipe:SetTextColor(.7, .7, .7) end
            cells.prof:SetText(e.prof)
            cells.prof:SetTextColor(.85, .85, .85)
            cells.rank:SetText(tostring(e.rank))
            cells.rank:SetTextColor(.85, .85, .85)
            if not row.selection then
                row.selection = row:CreateTexture(nil, "BACKGROUND", nil, 1)
                row.selection:SetAllPoints(row)
                Paint(row.selection, 1, .82, 0, .14)
            end
            if state.entry and state.entry.spell == e.spell then row.selection:Show() else row.selection:Hide() end
        end,
        onClick = function(_, e) state.entry = e Page:RefreshMissing() end,
        onEnter = function(row, e)
            if not GameTooltip then return end
            GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
            local link = R:ItemLink(e.item)
            if link and pcall(GameTooltip.SetHyperlink, GameTooltip, link) then return GameTooltip:Show() end
            GameTooltip:SetText(e.label)
            GameTooltip:Show()
        end,
    })
    local empty = Text(mv, "GTFont_GameFontHighlight", 16, -100, leftW - 32, "soft")
    if empty.SetWordWrap then empty:SetWordWrap(true) end
    local card = CreateFrame("Frame", nil, mv)
    card:SetPoint("TOPLEFT", mv, "TOPLEFT", cardX, -56)
    card:SetSize(W - cardX, H - 56)
    if ONE.Themes then ONE.Themes:RegisterPanel(card) end
    local inner = W - cardX - 28
    local title = Text(card, "GTFont_GameFontNormal", 14, -12, inner, "accent")
    local status = Text(card, "GTFont_GameFontHighlightSmall", 14, -32, inner, "soft")
    local whereHead = Text(card, "GTFont_GameFontNormalSmall", 14, -56, inner, "accent")
    local rows = {}
    for i = 1, 6 do
        local y = -74 - (i - 1) * 38
        local what = Text(card, "GTFont_GameFontHighlight", 14, y, inner - 96, "text")
        local where = Text(card, "GTFont_GameFontHighlightSmall", 14, y - 16, inner - 96, "soft")
        local go = ONE.Widgets:Button(card, T("Hinführen"), 90, 22, "TOPRIGHT", -10, y + 2, function()
            local src = rows[i].src
            local navi = ONE.modules and ONE.modules.nav
            if src and src.map and navi and navi.PointTo then navi:PointTo(src.name, src.map, src.x, src.y, {service = true}) end
        end)
        rows[i] = {what = what, where = where, go = go}
    end
    local hide = ONE.Widgets:Button(card, T("Nicht mehr anzeigen"), 150, 22, "BOTTOMRIGHT", -12, 12, function()
        if state.entry then
            local _, f = Fd:Store()
            f.ignore[state.entry.spell] = true
            Fd:Rebuild()
            state.entry = nil
            Page:RefreshMissing()
        end
    end)
    self.refreshMissing = function()
        profDrop:Refresh()
        local items = Fd:Missing(store.missFilter)
        local now = 0
        for _, e in ipairs(items) do
            e.label = R:ItemName(e.item) or R:Name(e.spell)
            if e.canLearn then now = now + 1 end
        end
        list:SetItems(items)
        local profs = Fd:MyProfessions()
        head:SetText(#profs == 0 and T("Öffne jedes deiner Berufsfenster einmal, dann weiß Guild Trip, was dir fehlt.")
            or T("%d Rezepte fehlen dir, %d davon kannst du jetzt lernen (grün).", #items, now))
        empty:SetText(#items == 0 and #profs > 0 and T("Dir fehlt kein Rezept mit bekannter Quelle.") or "")
        local still
        for _, e in ipairs(items) do if state.entry and e.spell == state.entry.spell then still = e end end
        state.entry = still or items[1]
        local e = state.entry
        for _, r in ipairs(rows) do r.what:SetText("") r.where:SetText("") r.go:Hide() r.src = nil end
        if not e then title:SetText("") status:SetText("") whereHead:SetText("") hide:Hide() return end
        hide:Show()
        title:SetText(e.label)
        local skill = 0
        for _, p in ipairs(profs) do if p.prof == e.prof then skill = p.skill end end
        status:SetText(e.prof .. "  ·  " .. (e.canLearn and ("|cff80e680" .. T("kannst du jetzt lernen") .. "|r")
            or T("ab Fertigkeit %d (du hast %d)", e.rank, skill)))
        whereHead:SetText(T("WO BEKOMMST DU ES?"))
        for i, src in ipairs(e.sources) do
            if i > #rows then break end
            local r = rows[i]
            r.src = src
            r.what:SetText(Fd.SourceText(src))
            local area = Fd.AreaName(src.map)
            local extra = src.seen and (src.by and T("gesehen von %s", Short(src.by)) or T("von dir gesehen")) or nil
            r.where:SetText((area or "") .. (extra and ((area and "  ·  " or "") .. extra) or ""))
            if src.map and src.x then r.go:Show() end
        end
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
            if type(data) == "table" then out[#out + 1] = prof .. " " .. tostring(data.skill or "?") end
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
        ONE:Print(T("Die Lehrer stehen in der Navi – das Modul Navigation ist aus.")) return false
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
