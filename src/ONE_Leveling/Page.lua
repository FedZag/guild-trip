-- Guild Trip Quest-Fuehrung: Reiter "Leveln" (0.6.9) mit den Ansichten Plan | Ausgelassen | Questlog.
-- Plan/Ausgelassen: Page:Build; Questlog: ONE_Nav Quests:Build (eingebettet). Einstellungen: Optionen › Leveln (Settings.lua).
-- Links der Plan (Schritte), rechts "Warum diese Quest?" mit Zahlen, Belohnung und Knoepfen.
local _, lev = ...
local ONE = _G.ProjectONE
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end

local Page = {}
lev.Page = Page
local G = lev.Guide

local function Text(parent, font, x, y, width, role, text)
    local fs = parent:CreateFontString(nil, "OVERLAY", font)
    fs:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    fs:SetWidth(width)
    fs:SetJustifyH("LEFT")
    if text then fs:SetText(T(text)) end
    if ONE.Themes then ONE.Themes:RegisterText(fs, role or "text") end
    return fs
end

-- parent: Flaeche unter der Kopfzeile der Quest-Seite; mode: "guide" | "skipped"
-- Aufbau (06.12.2026, einheitlich mit den anderen Seiten): links die Liste, rechts die Karte „Warum?“
-- (Kit:Card), beide ab y = 0 mit gleicher Ober- und Unterkante, 12 Abstand. In der Karte werden die
-- Zeilen untereinander gestapelt (nichts ueberlappt, wenn ein Text umbricht); Knoepfe unten.
local function Role(fs, role)
    local p = ONE.Themes and ONE.Themes:Current()
    local c = p and (ONE.Kit and ONE.Kit:TextColor(p, role) or p[role])
    if c then fs:SetTextColor(c[1], c[2], c[3]) end
end
Page.LEFT_W, Page.GAP = 400, 12
function Page:Build(parent, W, H, getMode)
    local K = ONE.Kit
    local leftW, gap = Page.LEFT_W, Page.GAP
    local rightX, rightW = leftW + gap, W - leftW - gap
    local state = {}

    local function Selected(item) return state.sel and item and state.sel.key == item.key end
    local listCfg
    listCfg = {x = 0, y = 0, width = leftW, height = H, rowHeight = 22,
        columns = {
            {key = "text", title = "SCHRITT", width = leftW - 24 - 8 - 110, indent = 4},
            {key = "tags", title = "", width = 110, align = "RIGHT"},
        },
        render = function(row, item, cells)
            cells.text:SetText(item.text)
            cells.tags:SetText(item.tags or "")
            Role(cells.text, item.header and "accent" or item.dim and "soft" or "text")
            row.sel = row.sel or K:Selection(row)
            row.sel:Set(Selected(item) or (item.current and not state.sel))
        end,
        onClick = function(_, item)
            -- Umschalt+Klick: Quest(s) der Zeile in den Chat (wie im WoW-Questlog)
            if not item.header and ONE.ChatLinkClick and ONE:ChatLinkClick()
                and G.LinkQuests(G.StepQuestIDs(item.step, not item.step and item.qid or nil)) then return end
            -- Gebietsuebersicht: Ueberschrift klappt auf/zu
            if item.header and item.zone then
                state.zoneOpen = state.zoneOpen or {}
                state.zoneOpen[item.zone] = not G.ZoneOpen(state, item.zone)
                ONE.UI:Refresh()
            elseif not item.header then state.sel = item ONE.UI:Refresh() end
        end,
    }
    local list = K:List(parent, listCfg)
    -- Ausgelassen / Abgebrochen: Suchfeld oben (Werkzeugzeile), Liste darunter (Nutzer 29.11.2026)
    local toolH = K.page.toolbarH + gap
    local slistCfg = {}
    for k, v in pairs(listCfg) do slistCfg[k] = v end
    slistCfg.y, slistCfg.height = -toolH, H - toolH
    local slist = K:List(parent, slistCfg)
    local okSearch, search = pcall(CreateFrame, "EditBox", nil, parent, "SearchBoxTemplate")
    if not okSearch or not search then search = CreateFrame("EditBox", nil, parent) end
    search:SetSize(leftW - 8, 22)
    search:SetPoint("TOPLEFT", parent, "TOPLEFT", 6, -2)
    if search.SetAutoFocus then search:SetAutoFocus(false) end
    if search.HookScript then search:HookScript("OnTextChanged", function() if ONE.UI then ONE.UI:Refresh() end end) end
    local function Query()
        local t = search.GetText and search:GetText()
        return type(t) == "string" and t:lower() or ""
    end
    -- Tagebuch: Werkzeugzeile mit „Deine Reise“ rechts, darunter die Liste ueber die ganze Breite
    local jlist = K:List(parent, {x = 0, y = -toolH, width = W, height = H - toolH, rowHeight = 22,
        columns = {{key = "text", title = "ERLEBT", width = W - 24 - 8, indent = 4}},
        render = function(_, item, cells)
            cells.text:SetText(item.text)
            Role(cells.text, item.header and "accent" or "text")
        end,
    })
    local journalHint = K:Text(parent, "Alles, was du erlebt hast – nur bei dir gespeichert.", "small", "soft", 4, -6, W - 180, "line")
    -- Buch „Deine Reise“ (06.12.2026)
    local reise = ONE.Widgets:Button(parent, T("Deine Reise"), 160, K.page.toolbarH, "TOPRIGHT", 0, 0, function()
        if lev.Reise then lev.Reise:Open() end
    end)
    reise:Hide() journalHint:Hide()
    Page.COL_TITLE = {guide = "SCHRITT", zones = "GEBIET", skipped = "AUSGELASSEN", abandoned = "ABGEBROCHEN"}
    local empty = K:Text(parent, "", "body", "soft", 12, -40, leftW - 24, "wrap")

    -- rechts: Warum?
    local card = K:Card(parent, rightX, 0, rightW, H)
    local pad, inner = K.card.pad, card.inner.width
    local title = K:Text(card, "", "heading", "accent", pad, -14, inner, "wrap", 2)
    local sub = K:Text(card, "", "small", "soft", pad, 0, inner, "wrap", 2)
    local rows = {}
    for i = 1, 6 do
        local a = K:Text(card, "", "small", "text", pad, 0, inner - 86, "line")
        local b = K:Text(card, "", "small", "text", 0, 0, 80, "line")
        b:SetJustifyH("RIGHT")
        rows[i] = {a, b}
    end
    local verdict = K:Text(card, "", "body", "text", pad, 0, inner, "wrap", 5)
    local valueHead = K:Text(card, "BELOHNUNG", "label", "accent", pad, 0, inner, "line")
    local valueText = K:Text(card, "", "small", "text", pad, 0, inner, "wrap", 6)
    -- untereinander stapeln; leere Zeilen fallen weg
    local function Restack()
        local prev = nil
        local function Put(fs, dy)
            fs:ClearAllPoints()
            if prev then fs:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", 0, -dy)
            else fs:SetPoint("TOPLEFT", card, "TOPLEFT", pad, -14) end
            prev = fs
        end
        Put(title, 0)
        if (sub:GetText() or "") ~= "" then sub:Show() Put(sub, 4) else sub:Hide() end
        local first = true
        for _, r in ipairs(rows) do
            local on = (r[1]:GetText() or "") ~= ""
            r[1]:SetShown(on) r[2]:SetShown(on)
            if on then
                Put(r[1], first and 12 or 3)
                first = false
                r[2]:ClearAllPoints()
                r[2]:SetPoint("TOP", r[1], "TOP", 0, 0)
                r[2]:SetPoint("RIGHT", card, "RIGHT", -pad, 0)
            end
        end
        if (verdict:GetText() or "") ~= "" then verdict:Show() Put(verdict, 12) else verdict:Hide() end
        Put(valueHead, 14)
        Put(valueText, 4)
    end
    -- Knoepfe unten: Navi-Pfeil, dann zwei gleich breite Knoepfe
    local BH = ONE.Geometry.tokens.actionHeights.compact
    local go = ONE.Widgets:NaviArrow(card, 22, "BOTTOMLEFT", pad, K.card.bottom + 2, function()
            if state.abandonedID then G.NaviGiver(state.abandonedID) elseif state.step then G:Navi(state.step) end
        end,
        function() return T("Navi zum Schritt"), state.step and G:StepText(state.step, true) or "" end)
    local BW = math.floor((inner - 30 - gap) / 2)
    local toggle = ONE.Widgets:Button(card, T("Nicht machen"), BW, BH, "BOTTOMLEFT", pad + 30, K.card.bottom, function()
        -- abgebrochene Quest: aus der Liste nehmen
        if state.abandonedID then G.AbandonStore()[state.abandonedID] = nil state.sel = nil ONE.UI:Refresh() return end
        if not state.qid then return end
        local o = G.plan and G.plan.info[state.qid]
        G:SetOverride(state.qid, (o and o.why) and "no" or "yes")
    end)
    local group = ONE.Widgets:Button(card, T("Gruppe suchen"), BW, BH, "BOTTOMLEFT", pad + 30 + BW + gap, K.card.bottom, function()
        if state.qid then G:FindGroup(state.qid) end
    end)

    local function Items(plan, mode)
        local out = {}
        if mode == "journal" then
            local J = lev.Journal
            local out = {}
            if J then
                -- Steckbrief oben (Nutzer 18.11.2026: Seite wirkte leer)
                local l1, l2, l3 = J:Profile()
                out[1] = {key = "jp1", header = true, text = l1}
                out[2] = {key = "jp2", text = l2}
                out[3] = {key = "jp3", text = l3}
                out[4] = {key = "js", text = "|cff9d9d9d" .. J:Summary() .. "|r"}
                for _, it in ipairs(J:Items(300)) do out[#out + 1] = it end
            end
            return out
        end
        if mode == "zones" then return G:ZoneItems(plan, state) end
        if mode == "skipped" then
            local q = Query()
            for _, o in ipairs(plan.skipped) do
                local why = lev.Planner.SkipText(o, plan, T) or ""
                local title = G.Title(o.id)
                if q == "" or (title .. " " .. why):lower():find(q, 1, true) then
                    out[#out + 1] = {key = "s" .. o.id, qid = o.id, dim = true, text = title .. "  |cff9d9d9d" .. why .. "|r"}
                end
            end
            return out
        end
        if mode == "abandoned" then
            for _, a in ipairs(G.AbandonedItems(Query())) do
                local g = a.giver
                out[#out + 1] = {key = "a" .. a.id, qid = a.id, abandoned = a,
                    text = (a.level and ("[" .. a.level .. "] ") or "") .. a.title,
                    tags = g and g.zone and ("|cff9d9d9d" .. g.zone .. "|r") or ""}
            end
            return out
        end
        local lastMap
        for i, s in ipairs(plan.steps) do
            if s.mapID and s.mapID ~= lastMap then
                lastMap = s.mapID
                out[#out + 1] = {key = "h" .. i, header = true, text = G.BlockTitle(plan, s), tags = G.BlockTags(plan, s)}
            end
            local first = s.kind == "dungeon" and s.ids[1] or (s.actions[1] and s.actions[1].id)
            out[#out + 1] = {key = s.stopKey, step = s, qid = first, current = i == 1, text = G:ListText(s), tags = G:StepTags(s)}
        end
        return out
    end

    return function()
        local plan = G.plan or G:Replan()
        local mode = getMode and getMode() or "guide"
        local db = G:DB()
        if not plan then
            list:SetItems({})
            empty:SetText(G:Available() and T("Die Führung rechnet noch …") or T("Für die Führung fehlen die Questdaten (Guild Trip | Questdaten)."))
            empty:Show() card:Hide() reise:Hide() journalHint:Hide()
            return
        end
        local n, minutes = G:ToNextLevel()
        local nextText = ""
        if n then
            local m = math.max(1, math.floor(minutes + .5))
            nextText = "  ·  " .. ((n == 0 and T("nächste Stufe: ~%d min", m))
                or (n == 1 and T("nächste Stufe: 1 Abgabe, ~%d min", m))
                or T("nächste Stufe: %d Abgaben, ~%d min", n, m))
        end
        G.goalText = T("Stufe %d von 60", plan.level) .. nextText
        local items = Items(plan, mode)
        local journal = mode == "journal"
        -- Kit:List ist eine Tabelle; sichtbar/unsichtbar ist ihr Rahmen .box (Spieltest 19.11.2026: beide Listen
        -- lagen uebereinander)
        local searching = mode == "skipped" or mode == "abandoned"
        if list.box and list.box.SetShown then list.box:SetShown(not journal and not searching) end
        if slist.box and slist.box.SetShown then slist.box:SetShown(searching) end
        search:SetShown(searching)
        if jlist.box and jlist.box.SetShown then jlist.box:SetShown(journal) end
        reise:SetShown(journal and lev.Reise ~= nil)
        journalHint:SetShown(journal)
        if list.headers and list.headers.text and list.headers.text.SetText then list.headers.text:SetText(T(Page.COL_TITLE[mode] or "")) end
        if slist.headers and slist.headers.text and slist.headers.text.SetText then slist.headers.text:SetText(T(Page.COL_TITLE[mode] or "")) end
        if journal then
            jlist:SetItems(items) list:SetItems({}) card:Hide()
            if #items == 0 then empty:SetText(T("Noch nichts erlebt – gib eine Quest ab, dann geht dein Tagebuch los.")) empty:Show() else empty:Hide() end
            return
        end
        if searching then slist:SetItems(items) list:SetItems({}) else list:SetItems(items) slist:SetItems({}) end
        if #items == 0 then
            -- mit Suchfeld steht die Liste 38 tiefer: Leertext unter ihre Spaltenueberschrift (Spielbild 08.12.2026:
            -- „Keine abgebrochenen Quests“ lag ueber „ABGEBROCHEN“)
            if empty.ClearAllPoints then
                empty:ClearAllPoints()
                empty:SetPoint("TOPLEFT", parent, "TOPLEFT", 12, searching and -(toolH + 40) or -40)
            end
            empty:SetText((searching and Query() ~= "") and T("Nichts gefunden. Anderen Suchbegriff probieren.")
                or mode == "abandoned" and T("Keine abgebrochenen Quests. Brichst du eine Quest ab, steht sie hier – mit dem Ort, wo du sie wieder bekommst.")
                or mode == "skipped" and T("Nichts ausgelassen.") or mode == "zones" and T("Keine offenen Quests in deiner Nähe.") or mode == "journal" and T("Noch nichts erlebt – gib eine Quest ab, dann geht dein Tagebuch los.") or T("Gerade nichts zu tun – alle passenden Quests sind erledigt. Monster hauen oder ein Gebiet weiter."))
            empty:Show()
        else empty:Hide() end
        -- Auswahl halten, sonst der aktuelle Schritt
        local pick
        for _, it in ipairs(items) do if not it.header and state.sel and it.key == state.sel.key then pick = it end end
        -- ohne Auswahl: der aktuelle Schritt (nicht der Farm-Hinweis darueber)
        if not pick and not state.sel then for _, it in ipairs(items) do if it.current then pick = it break end end end
        if not pick then for _, it in ipairs(items) do if not it.header then pick = it break end end end
        state.sel, state.step, state.qid = pick, pick and pick.step, pick and pick.qid
        if not (pick and pick.qid) then card:Hide() return end
        card:Show()
        if pick.abandoned then
            local a, g = pick.abandoned, pick.abandoned.giver
            title:SetText(a.title)
            sub:SetText((a.level and T("Stufe %d", a.level) or "") .. (g and g.zone and ("  ·  " .. g.zone) or ""))
            for _, r in ipairs(rows) do r[1]:SetText("") r[2]:SetText("") end
            local when = (type(date) == "function" and a.t and a.t > 0) and date("%d.%m. %H:%M", a.t) or nil
            verdict:SetText((when and T("Abgebrochen am %s.", when) or T("Abgebrochen.")) .. "\n" .. (g and (g.item
                and T("Neu starten mit: %s", g.name) or T("Wieder annehmen bei: %s", g.name)) or T("Wo man sie wieder bekommt, ist unbekannt.")))
            valueText:SetText(T("Pfeil: Navi dorthin. Hast du sie wieder angenommen, verschwindet sie aus der Liste."))
            go:Enable()
            state.abandonedID = a.id
            toggle:SetText(T("Entfernen"))
            group:Hide()
            Restack()
            return
        end
        state.abandonedID = nil
        local lines, why, values, o = G:Why(pick.qid)
        title:SetText(G.Title(pick.qid))
        local e = o and o.e
        sub:SetText(e and (T("Stufe %d", e[1]) .. (o.giver and ("  ·  " .. G.ZoneName(o.giver.w[4])) or "")) or "")
        for i, r in ipairs(rows) do
            local l = lines and lines[i]
            r[1]:SetText(l and l[1] or "") r[2]:SetText(l and l[2] or "")
        end
        verdict:SetText(why or "")
        local hasValue = values and #values > 0
        valueText:SetText(hasValue and table.concat(values, "\n") or T("Nichts Besonderes für dich."))
        if state.step then go:Enable() else go:Disable() end
        toggle:SetText(o and o.why and T("Nicht machen") or T("Doch machen"))
        if o and o.group then group:Show() else group:Hide() end
        Restack()
    end
end

-- ===== Reiter "Leveln" =====
Page.VIEWS = {{"guide", "Plan"}, {"zones", "Gebiete"}, {"skipped", "Ausgelassen"}, {"abandoned", "Abgebrochen"}, {"gear", "Ausrüstung"}, {"journal", "Tagebuch"}, {"log", "Questlog"}}
Page.SUBTITLE = {
    guide = "Nur die Quests, die sich lohnen – Dungeon-, Klassen- und Vorquests immer.",
    skipped = "Was die Führung auslässt und warum.",
    abandoned = "Abgebrochene Quests – und wo du sie wieder bekommst.",
    zones = "Alle Quests je Gebiet – nur zur Übersicht, der Plan bleibt die schnellste Route.",
    journal = "Deine Reise: Quests, Stufen, neue Gebiete und Dungeons – nur bei dir gespeichert.",
    log = "Deine Quests mit Fortschritt – „Navi“ zeigt die Richtung zum Ziel.",
    gear = "Das Beste je Platz aus Quests, Dungeons und Herstellung – und wie lange es hält.",
}

-- ===== Ausrüstung auf deinem Weg (Way.lua) =====
-- Neu 06.12.2026 (Spielbild Schurke 15, Nutzer: „lass dir was nettes einfallen“): statt einer engen Tabelle mit
-- abgeschnittenen Texten und „#12345“ ein Charakterbild – je Platz eine Karte (Symbol mit Qualitaetsrahmen, Name,
-- Herkunft, Schild „+27 %“ / „neu“ / „bald ab 20“) in zwei Spalten wie das WoW-Charakterfenster, rechts „Wohin lohnt
-- es sich?“ (Verbesserungen nach Ziel gebuendelt, Klick = Navi). Passt ohne Scrollen auf die Seite.
local QUALITY = {[0] = "9d9d9d", [1] = "ffffff", [2] = "1eff00", [3] = "0070dd", [4] = "a335ee", [5] = "ff8000"}
local QUALITY_RGB = {[0] = {.62, .62, .62}, [1] = {1, 1, 1}, [2] = {.12, 1, 0}, [3] = {0, .44, .87}, [4] = {.64, .21, .93}, [5] = {1, .5, 0}}
-- leere Plaetze: die bekannten Platz-Symbole aus dem Charakterfenster
Page.SLOT_ICON = {head = "Head", neck = "Neck", shoulder = "Shoulder", back = "Chest", chest = "Chest", wrist = "Wrists",
    hands = "Hands", waist = "Waist", legs = "Legs", feet = "Feet", finger = "Finger", trinket = "Trinket",
    weapon = "MainHand", offhand = "SecondaryHand", ranged = "Ranged"}
-- Anordnung wie im Charakterfenster: links Kopf … Handgelenke, rechts Haende … Schmuck, unten die Waffen
Page.GEAR_GRID = {{"head", "hands"}, {"neck", "waist"}, {"shoulder", "legs"}, {"back", "feet"}, {"chest", "finger"},
    {"wrist", "trinket"}, {"weapon", "offhand"}, {"ranged", "summary"}}
Page.GEAR_SIDE_W = 206 -- rechte Spalte „Wohin lohnt es sich?“
local function Edges(frame, layer)
    local e = {}
    for i, p in ipairs({{"TOPLEFT", "TOPRIGHT"}, {"BOTTOMLEFT", "BOTTOMRIGHT"}, {"TOPLEFT", "BOTTOMLEFT"}, {"TOPRIGHT", "BOTTOMRIGHT"}}) do
        local t = frame:CreateTexture(nil, layer or "OVERLAY", nil, 1)
        t:SetPoint(p[1], frame, p[1], 0, 0)
        t:SetPoint(p[2], frame, p[2], 0, 0)
        if i <= 2 then t:SetHeight(1) else t:SetWidth(1) end
        e[i] = t
    end
    function e.Color(r, g, b, a) for i = 1, 4 do e[i]:SetColorTexture(r, g, b, a) end end
    function e.Shown(on) for i = 1, 4 do e[i]:SetShown(on) end end
    return e
end
-- Flaeche einer Karte: Glas-Karte, sonst dunkles Feld
local function CardBack(f)
    if ONE.Glass and ONE.Glass.Active and ONE.Glass:Active() and ONE.Glass.Surface and ONE.Glass:Surface(f, "card") then return end
    local bg = f:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints(f)
    bg:SetColorTexture(0, 0, 0, .32)
end
local function Line(parent, font, width, justify)
    local fs = parent:CreateFontString(nil, "OVERLAY", font)
    fs:SetWidth(width)
    fs:SetJustifyH(justify or "LEFT")
    -- einzeilig ueber Fit (etwas enger statt abgeschnitten); den vollen Text zeigt der Karten-Tooltip
    if ONE.Fit and ONE.Fit.Line then ONE.Fit:Line(fs, false) end
    return fs
end

function Page:BuildGear(parent, W, H)
    local Way = lev.Way
    local head = Text(parent, "GTFont_GameFontHighlightSmall", 4, 0, W - 8, "soft")
    local plan, stamp, level = nil, 0, nil
    local function Name(id)
        local name = (C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(id)) or (GetItemInfo and GetItemInfo(id))
        if not name and C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, id) end
        return name or T("wird geladen …")
    end
    local function Icon(id)
        local ok, tex = false, nil
        if C_Item and type(C_Item.GetItemIconByID) == "function" then ok, tex = pcall(C_Item.GetItemIconByID, id) end
        return ok and tex or nil
    end
    local function Color(it, text) return "|cff" .. (QUALITY[it.quality] or "ffffff") .. text .. "|r" end

    -- Tooltip einer Karte (wie bisher: Gegenstand, alle Quellen, haelt bis, bald)
    local function Tip(self, row)
        if not (GameTooltip and row) then return end
        local show = row.now or row.next
        if not show then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if GameTooltip.SetHyperlink then pcall(GameTooltip.SetHyperlink, GameTooltip, "item:" .. show.item.id) end
        GameTooltip:AddLine(" ")
        if not row.now then
            local n = row.next
            GameTooltip:AddLine(T("Für diesen Platz gibt es auf deiner Stufe noch nichts – das hier kommt ab Stufe %d.", n.at or Way.ReqLevel(n.item)), .7, .9, 1, true)
            for _, src in ipairs(n.all or n.sources) do
                GameTooltip:AddLine("• " .. Way.SourceText(src), src.sure and 1 or .6, src.sure and 1 or .6, src.sure and 1 or .6, true)
            end
            GameTooltip:AddLine(T("Klick: Navi zur Quelle mit Anleitung"), .3, 1, .3, true) GameTooltip:AddLine(T("Umschalt+Klick: in den Chat"), .6, .8, 1, true)
            GameTooltip:Show()
            return
        end
        GameTooltip:AddLine(T("Guild Trip – so bekommst du es:"), 1, .82, 0)
        for _, src in ipairs(row.now.all) do
            GameTooltip:AddLine("• " .. Way.SourceText(src), src.sure and 1 or .6, src.sure and 1 or .6, src.sure and 1 or .6, true)
            if src.kind == "c" and (src.status == "learn" or src.status == "soon") then
                for i, l in ipairs(src.learn) do
                    if i > 3 then break end
                    GameTooltip:AddLine("    " .. Way.LearnText(l), .75, .75, .75, true)
                end
            elseif src.kind == "c" and src.status == "guild" then
                for i, g in ipairs(src.guild) do
                    if i > 4 then break end
                    GameTooltip:AddLine("    " .. (g.name:match("^[^%-]+") or g.name) .. (g.online and (" |cff40ff40" .. T("(online)") .. "|r") or ""), .8, .8, .8)
                end
            end
        end
        if row.holdsTo then GameTooltip:AddLine(T("Hält, bis ab Stufe %d etwas deutlich Besseres kommt.", row.holdsTo), .7, .9, 1, true)
        else GameTooltip:AddLine(T("Hält lange – nichts deutlich Besseres in Sicht."), .7, .9, 1, true) end
        if row.next then
            local n = row.next
            GameTooltip:AddLine(T("Bald: %s ab Stufe %d – %s", Color(n.item, Name(n.item.id)), n.at or Way.ReqLevel(n.item), Way.SourceText(n.sources[1], true)), .9, .9, .9, true)
        end
        GameTooltip:AddLine(T("Klick: Navi zur Quelle mit Anleitung – bei Questreihen zum ersten offenen Teil (Herstellung durch die Gilde: Anfrage im Flüsterchat)"), .3, 1, .3, true) GameTooltip:AddLine(T("Umschalt+Klick: in den Chat"), .6, .8, 1, true)
        GameTooltip:Show()
    end

    -- ===== Karten =====
    local grid = CreateFrame("Frame", nil, parent)
    grid:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, -22)
    local cards = {}
    local function Card(key)
        local c = CreateFrame("Button", nil, grid)
        CardBack(c)
        c.edges = Edges(c)
        c.edges.Color(1, .82, 0, .9)
        c.edges.Shown(false)
        -- Streifen links: gruen = jetzt besser
        c.accent = c:CreateTexture(nil, "ARTWORK")
        c.accent:SetPoint("TOPLEFT", c, "TOPLEFT", 0, -3)
        c.accent:SetPoint("BOTTOMLEFT", c, "BOTTOMLEFT", 0, 3)
        c.accent:SetWidth(3)
        c.accent:SetColorTexture(.25, 1, .25, .85)
        c.icon = c:CreateTexture(nil, "ARTWORK")
        c.iconEdges = Edges(c)
        c.slot = Line(c, "GTFont_GameFontDisableSmall", 100)
        c.badge = Line(c, "GTFont_GameFontHighlightSmall", 90, "RIGHT")
        c.name = Line(c, "GTFont_GameFontHighlightSmall", 100)
        c.src = Line(c, "GTFont_GameFontDisableSmall", 100)
        c.key = key
        c:SetScript("OnEnter", function(self)
            self.edges.Shown(true)
            if self.row then Tip(self, self.row) end
        end)
        c:SetScript("OnLeave", function(self)
            self.edges.Shown(false)
            if GameTooltip then GameTooltip:Hide() end
        end)
        c:SetScript("OnClick", function(self)
            local row = self.row
            local show = row and (row.now or row.next)
            -- Umschalt+Klick: Gegenstand in den Chat (GT-Chat oder WoW-Chat), sonst Navi + Anleitung
            if show and ONE.ItemClick and ONE:ItemClick(show.item.id) then return end
            if show and Way then Way:Get(show.sources[1], show.item.id) end
        end)
        cards[key] = c
        return c
    end
    for _, pair in ipairs(Page.GEAR_GRID) do for _, key in ipairs(pair) do Card(key) end end
    local sum = cards.summary
    sum:SetScript("OnClick", nil)
    sum.icon:SetTexture("Interface\\PaperDoll\\UI-Backpack-EmptySlot")

    -- Karte fuellen
    local function Fill(c, row)
        c.row = row
        local slotName = T(row.slot.name)
        c.slot:SetText(slotName)
        c.accent:SetShown(row.now and row.upgrade and true or false)
        if c.icon.SetDesaturated then c.icon:SetDesaturated(false) end
        c.icon:SetAlpha(1)
        c:SetAlpha(1)
        local q
        if row.coveredBy2H then
            c.icon:SetTexture("Interface\\PaperDoll\\UI-PaperDoll-Slot-SecondaryHand")
            c.icon:SetAlpha(.6)
            c.name:SetText("|cff808080" .. T("belegt durch deinen Zweihänder") .. "|r")
            c.src:SetText("")
            c.badge:SetText("")
        elseif row.now then
            local it = row.now.item
            q = QUALITY_RGB[it.quality]
            c.icon:SetTexture(Icon(it.id) or ("Interface\\PaperDoll\\UI-PaperDoll-Slot-" .. (Page.SLOT_ICON[row.slot.key] or "Chest")))
            c.name:SetText(Color(it, Name(it.id)))
            local src = Way.SourceText(row.now.sources[1], true)
            c.src:SetText(src .. (row.holdsTo and ("  ·  " .. T("bis %d", row.holdsTo)) or ""))
            if row.upgrade then
                c.badge:SetText(row.plus and row.plus >= 100 and "|cff40ff40" .. T("neu") .. "|r" or ("|cff40ff40+" .. (row.plus or 0) .. " %|r"))
            else
                c.badge:SetText("|cff9d9d9d" .. T("hast du") .. "|r")
                c:SetAlpha(.8)
            end
        elseif row.next then
            local n = row.next
            c.icon:SetTexture(Icon(n.item.id) or ("Interface\\PaperDoll\\UI-PaperDoll-Slot-" .. (Page.SLOT_ICON[row.slot.key] or "Chest")))
            if c.icon.SetDesaturated then c.icon:SetDesaturated(true) end
            c.name:SetText("|cff9d9d9d" .. Name(n.item.id) .. "|r")
            c.src:SetText(Way.SourceText(n.sources[1], true))
            c.badge:SetText("|cff8fb8e0" .. T("bald ab %d", n.at or Way.ReqLevel(n.item)) .. "|r")
        else
            c.icon:SetTexture("Interface\\PaperDoll\\UI-PaperDoll-Slot-" .. (Page.SLOT_ICON[row.slot.key] or "Chest"))
            c.name:SetText("|cff808080" .. T("nichts Passendes gefunden") .. "|r")
            c.src:SetText("")
            c.badge:SetText("")
        end
        if q then c.iconEdges.Color(q[1], q[2], q[3], .9) else c.iconEdges.Color(.35, .35, .35, .8) end
    end

    -- ===== rechte Spalte: Wohin lohnt es sich? =====
    local side = CreateFrame("Frame", nil, parent)
    side:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, -22)
    side:SetWidth(Page.GEAR_SIDE_W)
    CardBack(side)
    local sideTitle = Line(side, "GTFont_GameFontNormal", Page.GEAR_SIDE_W - 20)
    sideTitle:SetPoint("TOPLEFT", side, "TOPLEFT", 10, -9)
    sideTitle:SetText(T("Wohin lohnt es sich?"))
    local sideHint = side:CreateFontString(nil, "OVERLAY", "GTFont_GameFontDisableSmall")
    sideHint:SetPoint("TOPLEFT", side, "TOPLEFT", 10, -28)
    sideHint:SetWidth(Page.GEAR_SIDE_W - 20)
    sideHint:SetJustifyH("LEFT")
    local targets = {}
    local function Target(i)
        local t = targets[i]
        if t then return t end
        t = CreateFrame("Button", nil, side)
        t:SetSize(Page.GEAR_SIDE_W - 12, 40)
        t.hl = t:CreateTexture(nil, "BACKGROUND")
        t.hl:SetAllPoints(t)
        t.hl:SetColorTexture(1, .82, 0, .08)
        t.hl:Hide()
        t.title = Line(t, "GTFont_GameFontHighlightSmall", Page.GEAR_SIDE_W - 60)
        t.title:SetPoint("TOPLEFT", t, "TOPLEFT", 6, -4)
        t.count = Line(t, "GTFont_GameFontNormalSmall", 50, "RIGHT")
        t.count:SetPoint("TOPRIGHT", t, "TOPRIGHT", -6, -4)
        t.detail = t:CreateFontString(nil, "OVERLAY", "GTFont_GameFontDisableSmall")
        t.detail:SetPoint("TOPLEFT", t, "TOPLEFT", 6, -18)
        t.detail:SetWidth(Page.GEAR_SIDE_W - 24)
        t.detail:SetJustifyH("LEFT")
        if t.detail.SetMaxLines then t.detail:SetMaxLines(2) end
        t:SetScript("OnEnter", function(self)
            self.hl:Show()
            if not (GameTooltip and self.target) then return end
            GameTooltip:SetOwner(self, "ANCHOR_LEFT")
            GameTooltip:AddLine(self.target.label, 1, .82, 0, true)
            for _, row in ipairs(self.target.rows) do
                local it = row.now.item
                GameTooltip:AddLine(T(row.slot.name) .. ": " .. Color(it, Name(it.id)), 1, 1, 1, true)
            end
            GameTooltip:AddLine(Way.SourceText(self.target.src), .8, .8, .8, true)
            GameTooltip:AddLine(T("Klick: Navi und Anleitung"), .3, 1, .3, true) GameTooltip:AddLine(T("Umschalt+Klick: in den Chat"), .6, .8, 1, true)
            GameTooltip:Show()
        end)
        t:SetScript("OnLeave", function(self) self.hl:Hide() if GameTooltip then GameTooltip:Hide() end end)
        t:SetScript("OnClick", function(self)
            -- Umschalt+Klick: alle Teile dieses Ortes in den Chat (hoechstens 3, Chat-Laenge)
            if self.target and ONE.ChatLinkClick and ONE:ChatLinkClick() then
                local parts = {}
                for _, row in ipairs(self.target.rows or {}) do
                    local l = #parts < 3 and ONE:ItemLink(row.now.item.id)
                    if l then parts[#parts + 1] = l end
                end
                if #parts > 0 then ONE:LinkToChat(table.concat(parts, " ")) end
                return
            end
            if self.target and Way then Way:Get(self.target.src, self.target.item) end
        end)
        targets[i] = t
        return t
    end

    -- ===== Masse: Karten fuellen die Hoehe, die die Seite gerade hat =====
    local foot = Text(parent, "GTFont_GameFontDisableSmall", 4, 0, W - 8, "soft",
        "Klick auf eine Karte: Navi und Anleitung, Umschalt+Klick: in den Chat. Bewertet wie im Tooltip „besser für dich“.")
    local function Layout()
        local h = (parent.GetHeight and parent:GetHeight()) or H
        if not h or h < 200 then h = H end
        local gridH = h - 22 - 20
        local gap = 5
        local rows = #Page.GEAR_GRID
        local ch = math.floor((gridH - (rows - 1) * gap) / rows)
        ch = math.max(38, math.min(ch, 54))
        local gw = W - Page.GEAR_SIDE_W - 10
        local cw = math.floor((gw - 6) / 2)
        grid:SetSize(gw, rows * ch + (rows - 1) * gap)
        side:SetHeight(rows * ch + (rows - 1) * gap)
        local isz = ch - 10
        for r, pair in ipairs(Page.GEAR_GRID) do
            for col, key in ipairs(pair) do
                local c = cards[key]
                c:ClearAllPoints()
                c:SetPoint("TOPLEFT", grid, "TOPLEFT", (col - 1) * (cw + 6), -(r - 1) * (ch + gap))
                c:SetSize(cw, ch)
                c.icon:ClearAllPoints()
                c.icon:SetPoint("LEFT", c, "LEFT", 8, 0)
                c.icon:SetSize(isz, isz)
                for i = 1, 4 do c.iconEdges[i]:ClearAllPoints() end
                c.iconEdges[1]:SetPoint("BOTTOMLEFT", c.icon, "TOPLEFT", -1, 0) c.iconEdges[1]:SetPoint("BOTTOMRIGHT", c.icon, "TOPRIGHT", 1, 0)
                c.iconEdges[2]:SetPoint("TOPLEFT", c.icon, "BOTTOMLEFT", -1, 0) c.iconEdges[2]:SetPoint("TOPRIGHT", c.icon, "BOTTOMRIGHT", 1, 0)
                c.iconEdges[3]:SetPoint("TOPRIGHT", c.icon, "TOPLEFT", 0, 1) c.iconEdges[3]:SetPoint("BOTTOMRIGHT", c.icon, "BOTTOMLEFT", 0, -1)
                c.iconEdges[4]:SetPoint("TOPLEFT", c.icon, "TOPRIGHT", 0, 1) c.iconEdges[4]:SetPoint("BOTTOMLEFT", c.icon, "BOTTOMRIGHT", 0, -1)
                local tx = 8 + isz + 8
                local tw = cw - tx - 6
                local three = ch >= 46
                c.slot:ClearAllPoints() c.badge:ClearAllPoints() c.name:ClearAllPoints() c.src:ClearAllPoints()
                c.badge:SetPoint("TOPRIGHT", c, "TOPRIGHT", -6, three and -5 or -4)
                if three then
                    c.slot:SetPoint("TOPLEFT", c, "TOPLEFT", tx, -5) c.slot:SetWidth(tw - 90) c.slot:Show()
                    c.name:SetPoint("TOPLEFT", c, "TOPLEFT", tx, -18) c.name:SetWidth(tw)
                    c.src:SetPoint("TOPLEFT", c, "TOPLEFT", tx, -31) c.src:SetWidth(tw)
                else
                    -- wenig Hoehe: Name oben (Platz steht im Tooltip und am Symbol), Herkunft darunter
                    c.slot:Hide()
                    c.name:SetPoint("TOPLEFT", c, "TOPLEFT", tx, -5) c.name:SetWidth(tw - 70)
                    c.src:SetPoint("TOPLEFT", c, "TOPLEFT", tx, -20) c.src:SetWidth(tw)
                end
            end
        end
        foot:ClearAllPoints()
        foot:SetPoint("TOPLEFT", parent, "TOPLEFT", 4, -(22 + rows * ch + (rows - 1) * gap + 6))
        return rows * ch + (rows - 1) * gap
    end

    -- Gegenstandsnamen kommen vom Server nach: dann neu zeichnen (gebremst; beide Ereignisse, je nach Spielversion)
    local refresh
    local ev = CreateFrame("Frame", nil, parent)
    local pendingAt
    for _, e in ipairs({"GET_ITEM_INFO_RECEIVED", "ITEM_DATA_LOAD_RESULT"}) do
        if ev.RegisterEvent then pcall(ev.RegisterEvent, ev, e) end
    end
    ev:SetScript("OnEvent", function()
        if not (parent.IsVisible and parent:IsVisible()) or pendingAt then return end
        pendingAt = true
        if C_Timer and C_Timer.After then
            C_Timer.After(.3, function() pendingAt = nil if parent:IsVisible() and refresh then refresh(true) end end)
        else pendingAt = nil if refresh then refresh(true) end end
    end)

    refresh = function(namesOnly)
        local L = (UnitLevel and UnitLevel("player")) or 1
        local now = (GetTime and GetTime()) or 0
        Way = Way or lev.Way
        if not (Way and Way.Data()) then
            head:SetText(T("Ausrüstungsdaten fehlen – ONE_Leveling vollständig installieren."))
            grid:Hide() side:Hide() foot:Hide()
            return
        end
        grid:Show() side:Show() foot:Show()
        local gridH = Layout()
        if not namesOnly and (not plan or level ~= L or now - stamp > 10) then
            local ctx = Way:Context()
            plan, stamp, level = Way:Plan(ctx), now, L
            local ranks = ctx.ranks and #ctx.ranks > 0 and table.concat(ctx.ranks, " › ") or nil
            local text = T("Stufe %d", L) .. (ctx.spec ~= "" and (" · " .. T(ctx.spec)) or "")
                .. (ranks and (" · " .. T("wichtig: %s", ranks)) or "")
            -- ab 60: Raid-Vorbereitung (Nutzer 19.11.2026)
            if L >= 60 then
                text = T("Raid-Vorbereitung: das Beste vor dem ersten Raid") .. (ctx.spec ~= "" and (" · " .. T(ctx.spec)) or "")
            end
            head:SetText(text)
        end
        -- Karten
        local up, soon, have = 0, 0, 0
        for _, row in ipairs(plan or {}) do
            local c = cards[row.slot.key]
            if c then Fill(c, row) end
            if row.now and row.upgrade then up = up + 1 elseif row.next then soon = soon + 1 elseif row.now then have = have + 1 end
        end
        -- Zusammenfassung (letzte Karte)
        sum.row = nil
        sum.accent:Hide()
        sum.iconEdges.Color(.35, .35, .35, .8)
        sum.slot:SetText(T("Überblick"))
        sum.badge:SetText("")
        sum.name:SetText(up > 0 and ("|cff40ff40" .. T("%d Plätze jetzt verbessern", up) .. "|r") or T("Alles auf dem besten Stand"))
        sum.src:SetText(T("%d bald · %d passen schon", soon, have))
        -- Ziele
        local list = Way.Targets(plan)
        sideHint:SetText(#list > 0 and T("Mehrere Teile an einem Ort:") or T("Gerade gibt es nichts Besseres in deiner Reichweite – schau ab und zu wieder rein."))
        -- Liste beginnt unter dem Hinweis, auch wenn er umbricht (Spielbild 06.12.: Zeile lag darueber)
        local hintH = (sideHint.GetStringHeight and sideHint:GetStringHeight()) or 12
        if type(hintH) ~= "number" or hintH < 10 then hintH = 12 end
        local top = 28 + math.ceil(hintH) + 6
        local room = math.max(1, math.floor((gridH - top) / 44))
        for i, t in ipairs(targets) do t:Hide() t.target = nil end
        for i = 1, math.min(#list, room) do
            local tgt = list[i]
            local b = Target(i)
            b.target = tgt
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", side, "TOPLEFT", 6, -top - (i - 1) * 44)
            b.title:SetText(tgt.label)
            b.count:SetText(#tgt.rows > 1 and T("%d Teile", #tgt.rows) or T("1 Teil"))
            b.detail:SetText(Way.TargetDetail(tgt))
            b:Show()
        end
    end
    return function() refresh(false) end
end

function Page:BuildTab(panel)
    local W, H = ONE.UI.Layout.width, ONE.Geometry.tokens.contentHeight
    local L
    local header = {ONE.Widgets:PageHeader(panel, T("Leveln"), T(Page.SUBTITLE.guide), L and L.width or W)}
    local sub = header[2]
    local function Mode()
        local v = G:DB().view
        for _, d in ipairs(Page.VIEWS) do if d[1] == v then return v end end
        return "guide"
    end
    -- Ansichten oben rechts (wie auf den anderen Seiten)
    local buttons, right = {}, 0
    for k = #Page.VIEWS, 1, -1 do
        local d = Page.VIEWS[k]
        local b = ONE.Widgets:Button(panel, T(d[2]), 88, 20, "TOPRIGHT", right, -4, function()
            G:DB().view = d[1]
            ONE.UI:Refresh()
        end)
        right = right - 90
        buttons[d[1]] = b
    end
    -- Glas: Ansichten in der mittleren Spalte statt Knoepfe oben rechts
    local glassViews = ONE.Glass and ONE.Glass:Active() and ONE.UI.SetViews
    if glassViews then
        local items = {}
        for _, d in ipairs(Page.VIEWS) do
            items[#items + 1] = {key = d[1], label = d[2], onClick = function(key) G:DB().view = key ONE.UI:Refresh() end}
        end
        ONE.UI:SetViews("leveling", items, Mode())
        for _, b in pairs(buttons) do b:Hide() b.Show = function() end end
    end
    local function Box(top)
        local box = CreateFrame("Frame", nil, panel)
        box:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, top)
        box:SetSize(W, H + top)
        return box
    end
    -- einheitlicher Seitenanfang (06.12.2026): Inhalt beginnt auf Hoehe der ersten Ansicht in Spalte 2
    -- (angehobene Seite: y = -Anhebung), reicht bis unten. Die Ausruestung behaelt ihre abgenommene Lage.
    local lift = tonumber(rawget(panel, "__oneLifted")) or 0
    local top = -lift
    local guideBox = Box(top)
    guideBox:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", 0, 0)
    local guide = self:Build(guideBox, W, H + lift + top, function() local m = Mode() return (m == "skipped" or m == "zones" or m == "journal" or m == "abandoned") and m or "guide" end)
    local gearBox = Box(-36)
    gearBox:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", 0, 0)
    local gear = self:BuildGear(gearBox, W, H - 36)
    local logBox = Box(top)
    logBox:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", 0, 0)
    local nav = ONE.ns and ONE.ns.nav
    local log = nav and nav.Quests and nav.Quests:Build(logBox, true)
    return function()
        local mode = Mode()
        if glassViews then ONE.UI:SetActiveView("leveling", mode) end
        for k, b in pairs(buttons) do
            if b.LockHighlight then if k == mode then b:LockHighlight() else b:UnlockHighlight() end end
        end
        if sub and sub.SetText then sub:SetText(T(Page.SUBTITLE[mode] or "")) end
        guideBox:SetShown(mode ~= "log" and mode ~= "gear")
        logBox:SetShown(mode == "log")
        gearBox:SetShown(mode == "gear")
        if mode == "log" then if log then log() end
        elseif mode == "gear" then gear()
        else guide() end
        local name = ({guide = "Plan", zones = "Gebiete", skipped = "Ausgelassen", abandoned = "Abgebrochen", journal = "Tagebuch", log = "Questlog", gear = "Ausrüstung"})[mode]
        if mode == "gear" and ((UnitLevel and UnitLevel("player")) or 1) >= 60 then name = "Raid-Vorbereitung" end
        -- Kopfzeile: Seitenname steht schon links (Glas), daneben Stufe/Tempo/naechste Stufe
        local glass = ONE.Glass and ONE.Glass:Active()
        local rested = Page.RestedText()
        local goal = (G.goalText or "") .. ((rested ~= "" and (G.goalText or "") ~= "") and "  ·  " or "") .. rested
        if ONE.UI.SetContext then ONE.UI:SetContext("leveling", (glass and "" or (T(name) .. "  ·  ")) .. goal) end
    end
end

-- Erholt-EP (Gesamtpruefung 23.11.2026): "Erholt: 4.500 EP (45 %)" oder "" (keine / Stufe 60)
function Page.RestedText()
    local ex, mx = rawget(_G, "GetXPExhaustion"), rawget(_G, "UnitXPMax")
    local okR, rested = pcall(ex or function() end)
    rested = okR and tonumber(rested) or 0
    if rested <= 0 then return "" end
    local okM, max = pcall(mx or function() end, "player")
    max = okM and tonumber(max) or 0
    local n = tostring(math.floor(rested)):reverse():gsub("(%d%d%d)", "%1."):reverse():gsub("^%.", "")
    if ONE.Language and ONE:Language() == "en" then n = n:gsub("%.", ",") end
    if max > 0 then return T("Erholt: %s EP (%d %%)", n, math.floor(rested * 100 / max + .5)) end
    return T("Erholt: %s EP", n)
end

function Page:Register()
    if not (ONE.UI and ONE.UI.AddTab and ONE.Kit) then return false end
    lev.Settings:Register()
    return ONE.UI:AddTab("leveling", T("Leveln"), function(panel) return self:BuildTab(panel) end)
end
