-- Guild Trip: Leitfaden „Was Guild Trip kann“ (Nutzer 06.12.2026: „GT hat viele Funktionen und Einstellungen,
-- manche nicht gleich zu finden … ein kleiner Guide, was GT alles kann“).
-- Ein Fenster mit Kapiteln je Bereich; jeder Eintrag sagt in einem Satz, was es gibt, und „Zeig's mir“ springt
-- direkt hin (Reiter, Optionen-Bereich, Suche in den Optionen oder /trip-Befehl). Der Leitfaden verstellt nichts.
-- Oeffnen: /trip leitfaden (/trip guide), Minimap-Menue › Leitfaden, Optionen › Allgemein › „Leitfaden öffnen“.
-- Suchfeld oben filtert die Eintraege. Zahnrad beim Drueberfahren + Rechtsklick-Menue (WindowLook).
local _, ONE = ...
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end

local L = {W = 520, H = 600, PAD = 18, TOP = 76, BOTTOM = 46, BTN = 104}
ONE.Leitfaden = L

-- go: tab = Reiter/Ansicht, opt = Optionen-Bereich, search = Suche in den Optionen, slash = /trip-Befehl,
--     bug = Fehlerbericht. Ohne go: nur Erklaerung.
L.CHAPTERS = {
    {title = "Start", items = {
        {"Die Startseite zeigt die Termine des Tages, deine Gilde, Dungeons und den Navi-Pfeil auf einen Blick.", {tab = "home"}},
        {"Meine Figuren: Stufe, Gold, Erholt-EP und Ort aller deiner Figuren – der Gegenstands-Tooltip zeigt, wie viele davon sie in Tasche und Bank haben.", {slash = "figuren"}},
        {"Klassisch (Legacy): wie viele Legacy-Punkte du hast, welche Herausforderung dir als Nächstes einen bringt und deine drei Bäume – nur zum Nachsehen.", {tab = "legacy"}},
        {"Klassisch › Erkunden: welche Orte dir für „Azeroth entdecken“ noch fehlen (bringt einen Legacy-Punkt) – je Gebiet, Kontinent oder als Übersicht, mit Navi zum nächsten Ort.", {tab = "legacy-explore"}},
        {"Alle Tasten von Guild Trip (Zentrale, Quest-Kasten, Chat, Gildenkarte, Fertigkeiten, Klassisch, Hilferuf, Fehler melden) legst du unter Esc › Optionen › Tastaturbelegung › AddOns › Guild Trip fest."},
    }},
    {title = "Kalender & Gilde", items = {
        {"Kalender mit WoW-Events, Gildenterminen und Raid-Resets. „Termin erstellen“ plant Dungeon, Raid oder Treffen mit Anmeldung, Rollen und Erinnerung.", {tab = "calendar"}},
        {"Mitgliederliste mit Suche: wer online ist und wo. Wer seinen Standort teilt, erscheint auf deiner Weltkarte.", {tab = "guild"}},
        {"Gildenchronik: Stufen, Dungeons und Berufe deiner Gilde als Zeitleiste. Beim Einloggen zeigt „Während du weg warst“, was passiert ist.", {slash = "chronik"}},
        {"WoW-Forever-Arsenal: Rechtsklick auf einen Namen › „Im Arsenal ansehen“ zeigt den Link zur Webseite der Figur zum Kopieren; „Im Arsenal“ bei den Mitgliedern den deiner Gilde, /trip arsenal deinen eigenen.", {slash = "arsenal"}},
        {"In Not? /trip sos ruft Gildenmitglieder auf deinem Kontinent zu dir – eine eigene Taste gibt es unter Tastaturbelegung › AddOns › Guild Trip."},
    }},
    {title = "Navi", items = {
        {"Der Navi-Pfeil folgt echten Laufwegen zu Gildenmitgliedern, Lehrern, Händlern, Flugmeistern und Dungeon-Eingängen und sagt, ob Fliegen Zeit spart.", {tab = "nav"}},
        {"Alle Lehrer der Welt mit Suchfeld (Beruf, Waffe, Ort) – auch Waffenmeister, Reiten und Portale.", {tab = "nav-trainers"}},
        {"Sammeln: wo es Kräuter und Erze gibt – Sorte wählen, Gebiete mit Zahl der Fundstellen, Pfeil zur nächsten; auf Wunsch als Sammelrunde und mit Fundstellen auf der Weltkarte. Einsammeln tust du selbst.", {tab = "nav-gather"}},
        {"Aussehen des Pfeils, Wegpunkte auf Minimap und Karte und Koordinaten stellst du unter Optionen › Navi ein.", {opt = "nav"}},
    }},
    {title = "Leveln", items = {
        {"Quest-Führung: Stützpunkt für Stützpunkt nach deiner echten Stufe, mit dem Kasten unter der Minimap (JETZT und ALS NÄCHSTES).", {tab = "leveling"}},
        {"Rechtsklick auf eine Quest im Kasten wählt sie ab. Die Ansicht „Ausgelassen“ zeigt jede weggelassene Quest mit Grund."},
        {"Fährst du mit der Maus über den Kasten (oder ein anderes schwebendes Fenster), erscheint ein Zahnrad für sein Aussehen; Rechtsklick öffnet sein Menü. Ziehen an den Kanten macht ihn größer."},
        {"Im selben Reiter: dein Questlog mit EP je Quest, die beste Ausrüstung für deine Stufe und dein Tagebuch."},
        {"„Deine Reise“: ein Buch über deine ganze Levelreise – Route, Stufen, Dungeons und deine Zahlen.", {slash = "reise"}},
        {"Quests automatisch annehmen und abgeben, Questklänge und mehr: Optionen › Leveln (alles Eingreifende ist am Anfang aus).", {opt = "leveling"}},
    }},
    {title = "Dungeons", items = {
        {"Jeder Dungeon als Kachel mit Bild. Ein Klick öffnet seine Seite: Quests mit Vorquests, Bosse & Beute, empfohlene Stufen und Vorbereitung.", {tab = "dungeons"}},
        {"Gruppenfinder nur für deine Gilde, mit Rollen – ohne Pop-ups.", {tab = "groups"}},
        {"Gildenausflüge planen: Dungeon, Tag, Uhrzeit und Treffpunkt. Alle melden sich mit ihrer Rolle an, „Navi zum Treffpunkt“ führt hin.", {tab = "trips"}},
    }},
    {title = "Berufe", items = {
        {"Suchen, was deine Gilde herstellen kann. „Anfragen“ öffnet eine fertige Flüsternachricht – absenden tust du selbst.", {tab = "crafting"}},
        {"Fehlende Rezepte je Beruf mit Quelle und Navi; ein Hinweis kommt, wenn du an einem Händler mit Rezept für dich vorbeikommst.", {tab = "crafting"}},
        {"Fertigkeiten: Berufe und Waffen auf einen Blick, als Fenster oder als Randleiste (Rechtsklick › Anzeige).", {slash = "skills", rest = "zeigen"}},
    }},
    {title = "Klasse", items = {
        {"Klassen-Ratgeber: dein Kampfablauf, Talentplan mit „Nächsten Punkt setzen“ und „Talente bestätigen“, Vorbereitung für Dungeon und Raid.", {tab = "classes"}},
        {"„Leisten einrichten“ legt deine Zauber sinnvoll ab, „Rückgängig“ holt die alte Belegung zurück. Makros bleiben unangetastet.", {tab = "classes"}},
        {"Buff-Erinnerung, Ablauf-Leiste, Buffen in der Nähe und neue Ränge automatisch: Optionen › Klasse.", {opt = "classes"}},
    }},
    {title = "Chat", items = {
        {"Ein Chat wie ein Messenger – als Fenster oder schmale Randleiste, mit Gesprächsliste, Zitaten und klickbaren Dungeons und Orten. Freiwillig, am Anfang aus.", {opt = "chat"}},
    }},
    {title = "Handel & Komfort", items = {
        {"Auktionshaus-Preise im Tooltip, mit der Gilde geteilt. Beim Händler sagt Guild Trip, was im Auktionshaus mehr bringt.", {search = "Auktionshaus"}},
        {"Unter jeder Quest-Belohnung steht, ob sie besser für dich ist und was sie wert ist – wählen tust du immer selbst."},
        {"Automatisch reparieren und grauen Schrott verkaufen (am Anfang aus).", {search = "reparieren"}},
    }},
    {title = "Aussehen & Einstellungen", items = {
        {"Glas oder Blizzard-Look, Farben, Schrift und Fenstergröße: Optionen › Darstellung.", {opt = "look"}},
        {"„Für deinen Rechner“: passende Grafik und Bildraten-Grenze für deine Grafikkarte, mit „Wie vorher“ zum Zurücknehmen.", {opt = "graphics"}},
        {"Teilen mit der Gilde (Position, Rezepte, Quests …): jedes einzeln einschaltbar, am Anfang ist alles aus.", {opt = "sharing"}},
        {"Du suchst eine Einstellung? Das Suchfeld oben in den Optionen findet jede.", {opt = "general"}},
    }},
    {title = "Hilfe", items = {
        {"/trip hilfe zeigt alle Befehle im Chat."},
        {"Etwas geht nicht mehr? /trip bug sagt zuerst, ob seit dem Laden ein Fehler aus Guild Trip kam – oder aus welchem anderen Addon – und öffnet einen kurzen Bericht zum Kopieren, ohne Namen von Figur, Gilde oder Server.", {bug = true}},
        {"Stört dich ein Teil? Schalte nur ihn aus, statt Guild Trip zu entfernen: Optionen › Allgemein › Teile von Guild Trip.", {search = "Teile von Guild Trip"}},
        {"Ruckelt es? /trip leistung sagt, wie viel Guild Trip gerade rechnet – und welches Addon am meisten.", {slash = "leistung"}},
        {"Das Willkommensfenster vom ersten Start noch einmal sehen: /trip willkommen.", {slash = "willkommen"}},
        {"Wünsche und Ideen schickst du mit /trip feedback direkt an den Entwickler.", {slash = "feedback"}},
    }},
}

-- ===== Springen =====
local function UI() return ONE.UI end
function L.Available(go)
    if type(go) ~= "table" then return false end
    local ui = UI()
    if go.tab then
        return ui ~= nil and ((ui.tabs and ui.tabs[go.tab]) or (ui.views and ui.views[go.tab]) or (ui.aliases and ui.aliases[go.tab])) and true or false
    end
    if go.opt or go.search then return ui ~= nil and ui.OpenOptions ~= nil end
    if go.slash then return ONE.slashCommands ~= nil and ONE.slashCommands[go.slash] ~= nil end
    if go.bug then return ONE.BugReport ~= nil and ONE.BugReport.Slash ~= nil end
    return false
end

-- „Zeig's mir“: Ziel nach vorn, der Leitfaden tritt dahinter (beide sind DIALOG-Fenster; sonst verdeckte er das Ziel)
function L.Go(go)
    local ok = L.Jump(go)
    if ok then
        local f, ui = L.frame, UI()
        if f and f.Lower then pcall(f.Lower, f) end
        if (go.tab or go.opt or go.search) and ui and ui.frame and ui.frame.Raise then pcall(ui.frame.Raise, ui.frame) end
    end
    return ok
end
function L.Jump(go)
    if not L.Available(go) then return false end
    local ui = UI()
    if go.tab then
        if ui.Show and ui.frame and ui.frame.IsShown and not ui.frame:IsShown() then pcall(ui.Show, ui) end
        return ui:Navigate(go.tab) and true or false
    end
    if go.opt then
        local cat = go.opt
        if ui.categories and not ui.categories[cat] and ui.CategoryList then pcall(ui.CategoryList, ui) end
        if ui.categories and not ui.categories[cat] then cat = "general" end
        return ui:OpenOptions(cat) and true or false
    end
    if go.search then
        ui:OpenOptions()
        local text = T(go.search)
        ui.optionsSearch = text
        local box = ui.optionsSearchBox
        if box and box.SetText then pcall(box.SetText, box, text) end
        if ui.Refresh then pcall(ui.Refresh, ui) end
        return true
    end
    if go.slash then return ONE:RunSlash(go.slash, go.rest or "", go.rest or "") and true or false end
    if go.bug then pcall(ONE.BugReport.Slash, ONE.BugReport, "") return true end
    return false
end

-- Kapitel mit Eintraegen, gefiltert nach Suchtext (deutsch und englisch)
local function Fold(s) return tostring(s or ""):lower():gsub("Ä", "ä"):gsub("Ö", "ö"):gsub("Ü", "ü") end
function L:Model(query)
    local q = Fold(query):match("^%s*(.-)%s*$")
    local out = {}
    for _, ch in ipairs(self.CHAPTERS) do
        local items = {}
        local titleHit = q ~= "" and (Fold(ch.title):find(q, 1, true) or Fold(T(ch.title)):find(q, 1, true))
        for _, it in ipairs(ch.items) do
            local text = T(it[1])
            if q == "" or titleHit or Fold(it[1]):find(q, 1, true) or Fold(text):find(q, 1, true) then
                items[#items + 1] = {text = text, go = it[2], can = L.Available(it[2])}
            end
        end
        if #items > 0 then out[#out + 1] = {title = T(ch.title), items = items} end
    end
    return out
end

-- ===== Fenster =====
L.LOOK = {
    id = "leitfaden", title = "Leitfaden: Aussehen", key = "look",
    store = function() return L:Store() end,
    defaultBg = "dark",
    roles = {{key = "head", label = "Überschriften", default = {1, .82, 0}}, {key = "text", label = "Text", default = {.92, .92, .92}}},
    onChange = function() L:Render() end,
}
function L:Store()
    if not ONE.db then self.tmp = self.tmp or {} return self.tmp end
    ONE.db.leitfaden = type(ONE.db.leitfaden) == "table" and ONE.db.leitfaden or {}
    return ONE.db.leitfaden
end

local function Label(parent, font, width)
    local fs = parent:CreateFontString(nil, "OVERLAY", font)
    if fs.SetJustifyH then fs:SetJustifyH("LEFT") end
    if width then fs:SetWidth(width) end
    if fs.SetWordWrap then fs:SetWordWrap(true) end
    return fs
end

function L:Frame()
    if self.frame then return self.frame end
    local W, H, P = self.W, self.H, self.PAD
    local f = CreateFrame("Frame", "GuildTripLeitfaden", UIParent)
    f:SetSize(W, H)
    f:SetPoint("CENTER", UIParent, "CENTER", 0, 20)
    if f.SetFrameStrata then f:SetFrameStrata("DIALOG") end
    if f.SetToplevel then f:SetToplevel(true) end
    if f.SetMovable then f:SetMovable(true) end
    if f.SetClampedToScreen then f:SetClampedToScreen(true) end
    if f.EnableMouse then f:EnableMouse(true) end
    if f.RegisterForDrag then f:RegisterForDrag("LeftButton") end
    f:SetScript("OnDragStart", function(w) w:StartMoving() end)
    f:SetScript("OnDragStop", function(w) w:StopMovingOrSizing() end)
    local bg = f:CreateTexture(nil, "BACKGROUND", nil, -7)
    bg:SetPoint("TOPLEFT", f, "TOPLEFT", 4, -4)
    bg:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -4, 4)
    bg:SetColorTexture(.04, .08, .13, 1)
    f.bg = bg
    f.title = Label(f, "GTFont_GameFontNormal")
    f.title:SetPoint("TOPLEFT", f, "TOPLEFT", P, -14)
    f.title:SetText(T("WAS GUILD TRIP KANN"))
    if ONE.Widgets and ONE.Widgets.CloseButton then ONE.Widgets:CloseButton(f, "TOPRIGHT", -4, -4, function() f:Hide() end) end
    -- Suchfeld
    local ok, search = pcall(CreateFrame, "EditBox", nil, f, "SearchBoxTemplate")
    if not ok or not search then search = CreateFrame("EditBox", nil, f) end
    search:SetSize(260, 22)
    search:SetPoint("TOPLEFT", f, "TOPLEFT", P + 4, -38)
    if search.SetAutoFocus then search:SetAutoFocus(false) end
    if search.HookScript then
        search:HookScript("OnTextChanged", function(box)
            local text = box.GetText and box:GetText() or ""
            if text ~= (L.query or "") then L.query = text L:Render() end
        end)
    end
    f.search = search
    f.hint = Label(f, "GTFont_GameFontHighlightSmall", W - 300 - P)
    f.hint:SetPoint("LEFT", search, "RIGHT", 14, 0)
    f.hint:SetText(T("„Zeig's mir“ bringt dich hin."))
    f.hint:SetTextColor(.62, .62, .62)
    -- Inhalt zum Scrollen
    local ok2, scroll = pcall(CreateFrame, "ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
    if not ok2 or not scroll then scroll = CreateFrame("ScrollFrame", nil, f) end
    scroll:SetPoint("TOPLEFT", f, "TOPLEFT", P, -self.TOP)
    scroll:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -36, self.BOTTOM)
    local child = CreateFrame("Frame", nil, scroll)
    child:SetSize(W - P - 36, 10)
    if scroll.SetScrollChild then scroll:SetScrollChild(child) end
    f.scroll, f.child = scroll, child
    f.tint = f:CreateTexture(nil, "BACKGROUND", nil, 2)
    f.tint:SetPoint("TOPLEFT", scroll, "TOPLEFT", -6, 4)
    f.tint:SetPoint("BOTTOMRIGHT", scroll, "BOTTOMRIGHT", 26, -4)
    f.pool = {head = {}, text = {}, btn = {}}
    f.close = ONE.Widgets:Button(f, T("Schließen"), 100, 24, "BOTTOMRIGHT", -16, 14, function() f:Hide() end)
    f.foot = Label(f, "GTFont_GameFontHighlightSmall", W - 160)
    f.foot:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", P, 20)
    f.foot:SetText(T("Öffnen: /trip leitfaden oder Minimap-Menü › Leitfaden"))
    f.foot:SetTextColor(.62, .62, .62)
    -- Zahnrad links neben dem Schliessen-Kreuz (nur beim Drueberfahren), Rechtsklick-Menue
    local gear = CreateFrame("Button", nil, f)
    gear:SetSize(16, 16)
    gear:SetPoint("TOPRIGHT", f, "TOPRIGHT", -38, -12)
    local gi = gear:CreateTexture(nil, "OVERLAY")
    gi:SetAllPoints(gear)
    gi:SetTexture("Interface\\Buttons\\UI-OptionsButton")
    gear:SetScript("OnClick", function() if ONE.WindowLook then ONE.WindowLook:Toggle(L.LOOK, f) end end)
    f.gear = gear
    if ONE.WindowLook and ONE.WindowLook.Attach then
        self.attach = ONE.WindowLook:Attach(f, gear, {def = L.LOOK, frameClick = true, label = f.title, title = "Leitfaden"})
    end
    if UISpecialFrames then table.insert(UISpecialFrames, "GuildTripLeitfaden") end -- ESC schliesst
    if ONE.Themes and ONE.Themes.RegisterWindow then pcall(ONE.Themes.RegisterWindow, ONE.Themes, f, bg, f.title) end
    f:Hide()
    self.frame = f
    return f
end

local function Pooled(f, kind, make)
    f.used[kind] = f.used[kind] + 1
    local obj = f.pool[kind][f.used[kind]]
    if not obj then obj = make() f.pool[kind][f.used[kind]] = obj end
    return obj
end

function L:Render()
    local f = self.frame
    if not f then return nil end
    local WL = ONE.WindowLook
    if WL and WL.ApplyBg then pcall(WL.ApplyBg, L.LOOK, f.tint) end
    local hr, hg, hb, tr, tg, tb = 1, .82, 0, .92, .92, .92
    if WL and WL.Color then hr, hg, hb = WL.Color(L.LOOK, "head") tr, tg, tb = WL.Color(L.LOOK, "text") end
    if f.title.SetTextColor then f.title:SetTextColor(hr, hg, hb) end
    local width = self.W - self.PAD - 36
    local textW = width - self.BTN - 18
    f.used = {head = 0, text = 0, btn = 0}
    local y = 0
    local model = self:Model(self.query)
    for _, ch in ipairs(model) do
        local h = Pooled(f, "head", function() return Label(f.child, "GTFont_GameFontNormal", width) end)
        if y > 0 then y = y + 10 end
        h:ClearAllPoints()
        h:SetPoint("TOPLEFT", f.child, "TOPLEFT", 0, -y)
        h:SetText(ch.title)
        h:SetTextColor(hr, hg, hb)
        h:Show()
        y = y + 22
        for _, it in ipairs(ch.items) do
            local fs = Pooled(f, "text", function() return Label(f.child, "GTFont_GameFontHighlight", textW) end)
            fs:ClearAllPoints()
            fs:SetPoint("TOPLEFT", f.child, "TOPLEFT", 8, -y)
            fs:SetWidth(textW)
            fs:SetText(it.text)
            fs:SetTextColor(tr, tg, tb)
            fs:Show()
            local sh = fs.GetStringHeight and fs:GetStringHeight()
            local rowH = math.max(24, (type(sh) == "number" and math.ceil(sh) or 16) + 8)
            if it.can then
                local b = Pooled(f, "btn", function()
                    local btn = ONE.Widgets:Button(f.child, T("Zeig's mir"), self.BTN, 20, "TOPLEFT", 0, 0, function() end, "secondary")
                    return btn
                end)
                b:ClearAllPoints()
                b:SetPoint("TOPRIGHT", f.child, "TOPRIGHT", 0, -y)
                local go = it.go
                b:SetScript("OnClick", function() L.Go(go) end)
                b:Show()
            end
            y = y + rowH
        end
    end
    if #model == 0 then
        local fs = Pooled(f, "text", function() return Label(f.child, "GTFont_GameFontHighlight", textW) end)
        fs:ClearAllPoints()
        fs:SetPoint("TOPLEFT", f.child, "TOPLEFT", 8, -y)
        fs:SetText(T("Nichts gefunden – versuch ein anderes Wort oder das Suchfeld in den Optionen."))
        fs:SetTextColor(.62, .62, .62)
        fs:Show()
        y = y + 24
    end
    for kind, list in pairs(f.pool) do
        for i = f.used[kind] + 1, #list do list[i]:Hide() end
    end
    f.child:SetHeight(math.max(10, y))
    local viewH = (f.scroll.GetHeight and f.scroll:GetHeight()) or 0
    if ONE.Kit and ONE.Kit.ShowScrollBar then ONE.Kit.ShowScrollBar(f.scroll, type(viewH) == "number" and y > viewH) end
    return y
end

function L:IsShown() return self.frame and self.frame.IsShown and self.frame:IsShown() and true or false end
function L:Open()
    if not CreateFrame then return nil end
    local f = self:Frame()
    -- Fusszeile mit der Zahl der Gildenmitglieder, die Guild Trip nutzen (UpdateCheck, letzte 30 Tage)
    if f.foot and f.foot.SetText then
        local U = ONE.UpdateCheck
        local n = U and U.GuildCount and U:GuildCount()
        local base = T("Öffnen: /trip leitfaden oder Minimap-Menü › Leitfaden")
        -- (statt des Oeffnen-Hinweises – den kennt, wer den Leitfaden offen hat; beides passt nicht in eine Zeile)
        if type(n) == "number" and n > 0 then
            base = n == 1 and T("1 Spieler aus deiner Gilde nutzt Guild Trip schon.")
                or T("%d Spieler aus deiner Gilde nutzen Guild Trip schon.", n)
        end
        f.foot:SetText(base)
    end
    f:Show()
    self:Render()
    return f
end
function L:Toggle()
    if self:IsShown() then self.frame:Hide() return end
    self:Open()
end

function L:Initialize()
    if self.ready then return end
    self.ready = true
    if ONE.RegisterSlash then
        local function Go() L:Toggle() end
        ONE:RegisterSlash("leitfaden", Go, T("Leitfaden: was Guild Trip alles kann – mit „Zeig's mir“"))
        ONE:RegisterSlash("guide", Go, T("Leitfaden: was Guild Trip alles kann – mit „Zeig's mir“"))
    end
    local ui = UI()
    if ui and ui.AddSetting then
        pcall(ui.AddSetting, ui, {id = "leitfadenOpen", category = "general", section = "Hilfe", kind = "button",
            label = "Leitfaden öffnen", order = 2, tooltip = "Was Guild Trip alles kann – mit „Zeig's mir“ direkt zur richtigen Stelle.",
            onClick = function() L:Open() end})
    end
end
