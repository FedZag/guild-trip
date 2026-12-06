local _, classes = ...
local ONE = _G.ProjectONE
-- Uebersetzung (ONE.T); ohne Sprachmodul bleibt der deutsche Text.
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end

-- Reiter "Klasse" (neu aufgebaut 06.12.2026 nach den Gestaltungsregeln, Kit-Bausteine):
--   Werkzeugzeile oben (26 hoch): links die Spielstil-Auswahl, rechts die Aktionen der Ansicht
--   (Leisten: "Leisten einrichten"/"Rueckgaengig", Talente: "Naechsten Punkt setzen"/"Talente bestaetigen").
--   Darunter ab y = -38 nur Kit:Card-Karten, 12 Abstand, alles innerhalb 726 x 437:
--   Leisten  – links eine Karte mit den drei Leisten als Abschnitten (Kit:Section), Ablauf-Symbolreihe,
--              nicht eingeplante Zauber und Tipp; rechts Karten Talentpunkt, Lehrer, Werte.
--   Talente  – je Talentbaum eine Karte (echter Baumname), Legende darunter.
--   Bewaffnung – Karte mit der Waffenliste, darunter Karte mit den Hinweisen (Hoehe je nach Zeilenzahl).
-- Seitentitel und Ansichten stehen in Kopfzeile/Spalte 2 (UI:SetViews); die alten Knoepfe bleiben versteckt.
local Page = {}
classes.Page = Page

local W, H = 726, 437               -- Seitenraster (Kit.page)
local GAP = 12                      -- Abstand zwischen Karten (Kit.page.gap)
local TOOL_H = 26                   -- Werkzeugzeile
local TOP = TOOL_H + GAP            -- Karten beginnen bei y = -38
local BODY_H = H - TOP              -- 399
local LEFT_W = 470
local RIGHT_X = LEFT_W + GAP
local RIGHT_W = W - RIGHT_X         -- 244
local PAD = 16                      -- Innenrand der Karten (Kit.card.pad)
local BODY_Y = -42                  -- Inhalt unter dem Kartentitel (Kit.card.bodyY)
local INNER_L = LEFT_W - 2 * PAD    -- 438
local LINE = 16                     -- Zeilenhoehe kleine Schrift
local SPEC_W = 200                  -- Spielstil-Auswahl
-- Leisten-Abschnitte: Ueberschrift (Kit:Section, 30), Symbole, Beschriftung darunter
local SECTION = 30
local BAR = {{size = 38, maxSpacing = 56}, {size = 32, maxSpacing = 64}, {size = 32, maxSpacing = 64}}
local FLOW_Y = -(SECTION + BAR[1].size + 3 + LINE + 4)      -- Ablauf-Reihe in Leiste 1
local function BarHeight(i) return SECTION + BAR[i].size + 3 + LINE + (i == 1 and (4 + LINE) or 0) end
-- unten in der Leisten-Karte: Tipp (2 Zeilen) und darueber die nicht eingeplanten Zauber
local TIP_Y = -(BODY_H - 12 - 2 * LINE)                       -- -355
local UNUSED_Y = TIP_Y + 12 + 22                              -- -321
-- rechte Spalte: Talent, Lehrer, Werte fuellen die Hoehe ganz
local TALENT_H = 128
local TRAINER_H = math.floor((BODY_H - TALENT_H - 2 * GAP) / 2)
local GEAR_H = BODY_H - TALENT_H - TRAINER_H - 2 * GAP
Page.layout = {width = W, height = H, top = TOP, gap = GAP, leftWidth = LEFT_W, rightX = RIGHT_X}

local function Store()
    ONE.db.classGuide = type(ONE.db.classGuide) == "table" and ONE.db.classGuide or {}
    return ONE.db.classGuide
end

-- Grossbuchstaben fuer Karten- und Abschnittstitel (Umlaute mit; string.upper kennt nur ASCII)
local function Upper(s)
    s = tostring(s or ""):upper()
    return (s:gsub("ä", "Ä"):gsub("ö", "Ö"):gsub("ü", "Ü"))
end
Page.Upper = Upper

local function Width(fs, fallback)
    local w = fs and fs.GetStringWidth and fs:GetStringWidth()
    return (type(w) == "number" and w > 0) and w or fallback
end

-- Zauber-Symbol mit Blizzard-Tooltip (echte Werte des eigenen Rangs).
local function NewIcon(parent, size, labelWidth)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(size, size)
    b.tex = b:CreateTexture(nil, "ARTWORK")
    b.tex:SetAllPoints(b)
    if b.tex.SetTexCoord then b.tex:SetTexCoord(.07, .93, .07, .93) end
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints(b)
    if hl.SetTexture then hl:SetTexture("Interface\\Buttons\\ButtonHilight-Square") end
    if hl.SetBlendMode then hl:SetBlendMode("ADD") end
    b.key = b:CreateFontString(nil, "OVERLAY", "GTFont_NumberFontNormalSmall")
    b.key:SetPoint("TOPLEFT", b, "TOPLEFT", 2, -2)
    b.macro = b:CreateFontString(nil, "OVERLAY", "GTFont_NumberFontNormalSmall")
    b.macro:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -1, 2)
    b.label = b:CreateFontString(nil, "OVERLAY", "GTFont_GameFontHighlightSmall")
    b.label:SetPoint("TOP", b, "BOTTOM", 0, -3)
    b.label:SetWidth(labelWidth or (size + 14))
    b.label:SetJustifyH("CENTER")
    if ONE.Themes and ONE.Themes.RegisterText then ONE.Themes:RegisterText(b.label, "text") end
    if ONE.Fit then ONE.Fit:Line(b.label, b) end
    b:SetScript("OnEnter", function(self)
        if not self.spellID or not GameTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if not pcall(GameTooltip.SetSpellByID, GameTooltip, self.spellID) then GameTooltip:SetText(self.name or T("Zauber")) end
        if self.later and GameTooltip.AddLine then GameTooltip:AddLine(T("Noch nicht gelernt – der Platz bleibt frei."), 1, .5, .5) end
        if self.blocked and GameTooltip.AddLine then GameTooltip:AddLine(T(self.blocked), 1, .5, .5, true) end
        if self.macroSlot and GameTooltip.AddLine then
            GameTooltip:AddLine(T("Liegt schon als Makro auf deiner Leiste – das Makro bleibt und wird genutzt."), .4, 1, .4, true)
        end
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    return b
end

local function SetIcon(icon, spell, label, key)
    icon.tex:SetTexture(spell.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
    local usable = spell.known and not spell.blocked
    if icon.tex.SetDesaturated then icon.tex:SetDesaturated(not usable) end
    if icon.SetAlpha then icon:SetAlpha(usable and 1 or .45) end
    icon.spellID, icon.name, icon.later = spell.spellID or spell.id, spell.name, not spell.known
    icon.blocked = spell.known and spell.blocked or nil
    icon.label:SetText(T(label or ""))
    icon.key:SetText(key or "")
    icon.macroSlot = spell.known and spell.macroSlot or nil
    icon.macro:SetText(icon.macroSlot and "|cffffd100M|r" or "")
    icon:Show()
end

-- Eine Aktionsleiste als Abschnitt der Leisten-Karte: Ueberschrift mit Linie (wie ein Kartentitel),
-- rechts daneben der Hinweis (Tasten / ausgeblendet), darunter feste Plaetze, Ungelerntes ausgegraut.
local function BarBlock(card, index)
    local def = BAR[index]
    local block = CreateFrame("Frame", nil, card)
    block:SetPoint("TOPLEFT", card, "TOPLEFT", PAD, -PAD)
    block:SetSize(INNER_L, BarHeight(index))
    block.icons, block.size, block.maxSpacing = {}, def.size, def.maxSpacing
    block.title = ONE.Kit:Section(block, "", 0, 0, INNER_L)
    block.note = ONE.Kit:Text(block, "", "small", "soft", 0, 0, INNER_L, "line")
    block.note:SetJustifyH("RIGHT")
    -- Ueberschrift und Hinweis teilen sich die Zeile: der Hinweis bekommt, was die Ueberschrift frei laesst
    function block:SetHead(title, note)
        self.title:SetText(Upper(title))
        self.note:SetText(note or "")
        local tw = math.min(Width(self.title, INNER_L / 2), INNER_L * .6)
        self.title:SetWidth(tw + 4)
        self.note:ClearAllPoints()
        self.note:SetPoint("TOPRIGHT", self, "TOPRIGHT", 0, 0)
        self.note:SetWidth(INNER_L - tw - 16)
    end
    function block:Set(entries, showKeys)
        local spacing = math.min(self.maxSpacing, math.floor(INNER_L / math.max(1, #entries)))
        for i, e in ipairs(entries) do
            local icon = self.icons[i] or NewIcon(self, self.size)
            self.icons[i] = icon
            local size = math.min(self.size, spacing - 3)
            icon:SetSize(size, size)
            icon.label:SetWidth(spacing - 2)
            icon:ClearAllPoints()
            icon:SetPoint("TOPLEFT", self, "TOPLEFT", (i - 1) * spacing + math.floor((spacing - size) / 2), -SECTION)
            SetIcon(icon, e, e.label, showKeys and tostring(e.pos) or nil)
        end
        for i = #entries + 1, #self.icons do self.icons[i]:Hide() end
    end
    return block
end

-- Text in einer Karte, der beim Drueberfahren die Karte (mit eigenem Tooltip) nicht verdeckt
local function CardLine(card, level, role, x, y, width)
    local fs = ONE.Kit:Text(card, "", level, role, x, y, width)
    if ONE.Fit then ONE.Fit:Line(fs, card) end
    return fs
end
local function CardWrap(card, level, role, x, y, width, lines)
    local fs = ONE.Kit:Text(card, "", level, role, x, y, width)
    if ONE.Fit then ONE.Fit:Wrap(fs, lines) elseif fs.SetWordWrap then fs:SetWordWrap(true) end
    return fs
end

function Page:Build(panel)
    self.panel = panel
    local Kit = ONE.Kit
    local _, sub
    -- versteckter Kopf: liefert nur den Text fuer die Kopfzeile (UI:SetContext), kein eigener Seitentitel
    self.heading, sub = ONE.Widgets:PageHeader(panel, "", "", 290, true)
    self.sub = sub

    local content = CreateFrame("Frame", nil, panel)
    content:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, 0)
    content:SetSize(W, H)
    self.content = content

    -- Situation, Buff-Erinnerung und Talent-Automatik: Optionen › Klasse
    -- Ansichten: Leisten (auch Druiden-Gestalten), Talente, Bewaffnung
    local bv = CreateFrame("Frame", nil, content)
    bv:SetPoint("TOPLEFT", content, "TOPLEFT", 0, 0)
    bv:SetSize(W, H)
    self.barView = bv
    self.treeView = self:BuildTree(content)
    self.weaponView = self:BuildWeapons(content)

    -- Werkzeugzeile links: Spielstil waehlen (nur hier, nicht doppelt in den Optionen);
    -- Vor-/Nachteile erscheinen beim Drueberfahren ueber einen Eintrag
    self.specPick = Kit:Dropdown(content, {point = "TOPLEFT", x = 0, y = -1, width = SPEC_W,
        options = function() return Page:SpecOptions() end,
        get = function() return Store().spec end, set = function(v) Store().spec = v end,
        onChange = function() Page:Refresh() if classes.Rotation then classes.Rotation:Update() end end})
    -- Alte Ansichts-Knoepfe: mit Symbolleiste versteckt (Ansichten in der Kopfzeile), sonst in der
    -- Werkzeugzeile hinter der Auswahl (Page:LayoutViews)
    local function View(text, width, key)
        local b = ONE.Widgets:Button(content, text, width, TOOL_H, "TOPLEFT", SPEC_W + GAP, 0, function()
            Store().view = key Page:Refresh() end)
        b.__oneWidth = width
        return b
    end
    self.viewBars = View("Leisten", 72, "bars")
    self.viewTree = View("Talente", 72, "talents")
    self.viewWeapons = View("Bewaffnung", 84, "weapons")
    -- Druide: Katzen- und Baerenleiste (nur sichtbar, wenn der Bauplan Gestalten hat)
    self.viewForms = View("Gestalten", 88, "forms")

    -- Werkzeugzeile rechts (Leisten): ueber der rechten Spalte, buendig mit ihren Kanten.
    -- Breiten so, dass beide Texte in voller Groesse passen (Nutzer 06.12.2026)
    self.applyButton = ONE.Widgets:Button(bv, "Leisten einrichten", 144, TOOL_H, "TOPLEFT", RIGHT_X, 0, function() Page:ApplyBars() end)
    self.undoButton = ONE.Widgets:Button(bv, "Rückgängig", RIGHT_W - 152, TOOL_H, "TOPLEFT", RIGHT_X + 152, 0, function() Page:UndoBars() end)

    -- Links: eine Karte mit den drei Leisten als Abschnitten, unten nicht eingeplante Zauber und Tipp
    local barsCard = Kit:Card(bv, 0, -TOP, LEFT_W, BODY_H)
    self.barsCard = barsCard
    self.bars = {BarBlock(barsCard, 1), BarBlock(barsCard, 2), BarBlock(barsCard, 3)}
    -- Ablauf als Symbolreihe: [Symbol] Stichwort › [Symbol] Stichwort …
    self.flow = Kit:Text(self.bars[1], "", "small", "soft", 0, FLOW_Y, INNER_L)
    self.flowRow = {icons = {}, texts = {}}

    -- Nicht eingeplante Klassenzauber (bleiben im Zauberbuch, zum Ausprobieren)
    self.unusedLabel = Kit:Text(barsCard, "Im Zauberbuch, nicht eingeplant:", "small", "soft", PAD, UNUSED_Y - 3)
    self.unused = {}
    self.unusedMore = Kit:Text(barsCard, "", "small", "soft", PAD, UNUSED_Y - 3)

    -- Tipp: hoechstens zwei Zeilen; der ganze Text erscheint beim Drueberfahren
    self.tip = Kit:Text(barsCard, "", "small", "text", PAD, TIP_Y, INNER_L, "wrap", 2)
    local tipHit = CreateFrame("Frame", nil, barsCard)
    tipHit:SetPoint("TOPLEFT", barsCard, "TOPLEFT", PAD, TIP_Y)
    tipHit:SetSize(INNER_L, 2 * LINE)
    if tipHit.EnableMouse then tipHit:EnableMouse(true) end
    tipHit:SetScript("OnEnter", function(f)
        local full = self.tip.GetText and self.tip:GetText()
        if not (GameTooltip and full and full ~= "") then return end
        GameTooltip:SetOwner(f, "ANCHOR_TOP")
        GameTooltip:SetText(full, 1, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    tipHit:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    self.tipHit = tipHit

    -- Rechts: Talent, Lehrer, Werte (gleiche Oberkante wie die Leisten-Karte, zusammen gleich hoch)
    local inner = RIGHT_W - 2 * PAD
    local talent = Kit:Card(bv, RIGHT_X, -TOP, RIGHT_W, TALENT_H, "NÄCHSTER TALENTPUNKT")
    self.talentCard = talent
    self.talentIcon = NewIcon(talent, 36)
    self.talentIcon:SetPoint("TOPLEFT", talent, "TOPLEFT", PAD, BODY_Y)
    -- lange Namen (z. B. „Verbessertes Schattenwort: Schmerz“) einzeilig, voller Name im Tooltip
    self.talentName = CardLine(talent, "body", "text", PAD + 44, BODY_Y, inner - 44)
    self.talentRank = CardLine(talent, "small", "soft", PAD + 44, BODY_Y - 20, inner - 44)
    -- Hinweis unter dem Symbol (bis 2 Zeilen); steht ein Knopf da, kommt der Hinweis in dessen Tooltip
    self.talentNote = CardWrap(talent, "small", "soft", PAD, BODY_Y - 44, inner, 2)
    -- Einen Punkt nach Plan setzen (mit Rueckfrage); nur sichtbar, wenn ein Punkt frei ist
    self.spendButton = Kit:CardAction(talent, "Nächsten Punkt setzen",
        function() classes.Talents:AskAndSpend(function() Page:Refresh() end) end)
    -- Gesetzte, noch nicht uebernommene Punkte bestaetigen (wie "Bestaetigen" im Talentfenster)
    self.commitButton = Kit:CardAction(talent, "Talente bestätigen",
        function() classes.Talents:Commit() Page:Refresh() end)
    -- Knopf und Hinweis teilen sich die unterste Zeile: steht ein Knopf da, kommt der Hinweis
    -- in dessen Tooltip (bis 06.12.2026 lagen beide uebereinander)
    for _, b in ipairs({self.spendButton, self.commitButton}) do
        if b.HookScript then
            b:HookScript("OnEnter", function(btn)
                if not (GameTooltip and Page.talentHint and Page.talentHint ~= "") then return end
                GameTooltip:SetOwner(btn, "ANCHOR_RIGHT")
                GameTooltip:SetText(Page.talentHint, 1, 1, 1, 1, true)
                GameTooltip:Show()
            end)
            b:HookScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
        end
    end

    local trainer = Kit:Card(bv, RIGHT_X, -(TOP + TALENT_H + GAP), RIGHT_W, TRAINER_H, "LEHRER")
    self.trainerCard = trainer
    -- Maus drueber: alle kommenden Zauber nach Stufe (vom letzten Lehrerbesuch)
    if trainer.EnableMouse then trainer:EnableMouse(true) end
    trainer:SetScript("OnEnter", function(card)
        local list = Page.trainerList
        if not GameTooltip then return end
        if not (list and #list > 0) then
            -- noch kein Lehrerbesuch: erklaeren, warum hier noch nichts steht
            GameTooltip:SetOwner(card, "ANCHOR_LEFT")
            GameTooltip:SetText(T("Lehrer"), 1, .82, 0)
            GameTooltip:AddLine(T("Welche Zauber ab welcher Stufe kommen, zeigt Forever nur im Lehrerfenster. Sprich einmal deinen Klassenlehrer an – danach steht hier, was als Nächstes dran ist."), 1, 1, 1, true)
            GameTooltip:Show()
            return
        end
        GameTooltip:SetOwner(card, "ANCHOR_LEFT")
        GameTooltip:SetText(T("Kommt beim Klassenlehrer"), 1, .82, 0)
        local shown = 0
        for _, s in ipairs(list) do
            shown = shown + 1
            if shown > 18 then GameTooltip:AddLine("…", .7, .7, .7) break end
            local rank = (type(s.rank) == "string" and s.rank ~= "") and (" (" .. s.rank .. ")") or ""
            GameTooltip:AddDoubleLine(s.name .. rank, T("Stufe %d", s.level), s.planned and 1 or .75, s.planned and 1 or .75, s.planned and 1 or .75, 1, .82, 0)
        end
        GameTooltip:AddLine(T("Weiß = in deinem Leisten-Plan."), .6, .6, .6)
        GameTooltip:Show()
    end)
    trainer:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    -- grosse Angabe (Stufe / "Jetzt beim Lehrer") und darunter bis zu zwei Zeilen Zaubernamen (alle im Tooltip)
    self.trainer = CardLine(trainer, "heading", "text", PAD, BODY_Y, inner)
    self.trainerNote = CardWrap(trainer, "small", "soft", PAD, BODY_Y - 26, inner, 2)

    local gear = Kit:Card(bv, RIGHT_X, -(TOP + TALENT_H + TRAINER_H + 2 * GAP), RIGHT_W, GEAR_H, "WERTE")
    self.gearCard = gear
    if gear.EnableMouse then gear:EnableMouse(true) end
    gear:SetScript("OnEnter", function(card)
        local prep, weapons = Page.prepInfo, Page.weaponInfo
        if not (GameTooltip and (prep or weapons)) then return end
        GameTooltip:SetOwner(card, "ANCHOR_LEFT")
        -- Waffen passend zum Plan (06.12.2026): Empfehlung, bei Abweichung der Hinweis in Rot
        if weapons then
            GameTooltip:SetText(T("Waffen für diesen Plan"), 1, .82, 0)
            GameTooltip:AddLine(T(weapons.text), 1, 1, 1, true)
            for _, line in ipairs(Page.WeaponLines(weapons)) do GameTooltip:AddLine(line, 1, 1, 1, true) end
        end
        if prep then
            if weapons then GameTooltip:AddLine(" ") GameTooltip:AddLine(T("Vorbereitung für Dungeon und Raid"), 1, .82, 0)
            else GameTooltip:SetText(T("Vorbereitung für Dungeon und Raid"), 1, .82, 0) end
            GameTooltip:AddDoubleLine(T("Essen"), T(prep.food), 1, .82, 0, 1, 1, 1)
            GameTooltip:AddDoubleLine(T("Elixier"), T(prep.elixir), 1, .82, 0, 1, 1, 1)
            GameTooltip:AddDoubleLine(T("Trank"), T(prep.potion), 1, .82, 0, 1, 1, 1)
            GameTooltip:AddLine(T("Passend zu deiner Stufe kaufen oder herstellen lassen – die Gilde hilft (Berufe)."), .7, .7, .7, true)
        end
        GameTooltip:Show()
    end)
    gear:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    -- Werte-Reihenfolge darf umbrechen (2 Zeilen), der Hinweis haengt direkt darunter
    self.stats = CardWrap(gear, "body", "text", PAD, BODY_Y, inner, 2)
    self.gearNote = CardWrap(gear, "small", "soft", PAD, BODY_Y - 24, inner, 2)
    if self.gearNote.ClearAllPoints then
        self.gearNote:ClearAllPoints()
        self.gearNote:SetPoint("TOPLEFT", self.stats, "BOTTOMLEFT", 0, -6)
    end

    self.empty = ONE.Widgets:EmptyState(panel,
        {x = 24, y = -152, width = 678, height = 114, parentWidth = 726, parentHeight = 437},
        "Bald für deine Klasse", "Der Klassen-Ratgeber startet mit dem Priester. Weitere Klassen folgen.")
    return function() Page:Refresh() end
end

-- ===== Talentbaum =====
-- je Baum eine Karte; Raster passt sich der Zahl der Reihen/Spalten an (hoechstens 46 Abstand)
local TREE = {icon = 32, dx = 46, dy = 46, legendH = LINE}
TREE.cardH = BODY_H - GAP - TREE.legendH                      -- 371
TREE.legendY = -(H - TREE.legendH)                            -- -421

local function NewNode(parent)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(TREE.icon, TREE.icon)
    b.border = b:CreateTexture(nil, "BACKGROUND")
    b.border:SetPoint("TOPLEFT", b, "TOPLEFT", -2, 2)
    b.border:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 2, -2)
    b.tex = b:CreateTexture(nil, "ARTWORK")
    b.tex:SetAllPoints(b)
    if b.tex.SetTexCoord then b.tex:SetTexCoord(.07, .93, .07, .93) end
    b.rank = b:CreateFontString(nil, "OVERLAY", "GTFont_NumberFontNormalSmall")
    b.rank:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 2, -2)
    b.order = b:CreateFontString(nil, "OVERLAY", "GTFont_NumberFontNormalSmall")
    b.order:SetPoint("TOPLEFT", b, "TOPLEFT", 1, -1)
    b:SetScript("OnEnter", function(self)
        if not GameTooltip or not self.talent then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if not pcall(GameTooltip.SetSpellByID, GameTooltip, self.talent.spell) then GameTooltip:SetText(self.talent.name or T("Talent")) end
        if GameTooltip.AddLine then
            GameTooltip:AddLine(T("Rang %d / %d", self.talent.ranks, self.talent.max), 1, .82, 0)
            if self.planText then GameTooltip:AddLine(self.planText, .4, 1, .4) end
        end
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    return b
end

function Page:BuildTree(parent)
    local tv = CreateFrame("Frame", nil, parent)
    tv:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    tv:SetSize(W, H)
    tv.nodes, tv.headers, tv.cards = {}, {}, {}
    -- Talente setzen: Knopf rechts in der Werkzeugzeile (ein Punkt, Rueckfrage) bzw. bestaetigen
    local bw = ONE.Geometry and ONE.Geometry.tokens.actionWidths.compact or 176
    tv.spend = ONE.Widgets:Button(tv, "Nächsten Punkt setzen", bw, TOOL_H, "TOPLEFT", W - bw, 0,
        function() classes.Talents:AskAndSpend(function() Page:Refresh() end) end)
    tv.commit = ONE.Widgets:Button(tv, "Talente bestätigen", bw, TOOL_H, "TOPLEFT", W - bw, 0,
        function() classes.Talents:Commit() Page:Refresh() end)
    tv.legend = ONE.Kit:Text(tv,
        "|cff40e040Grün|r = gesetzt · |cffffd100Gold|r = nächster Punkt · Zahl oben links = Reihenfolge im Plan · grau = noch gesperrt",
        "small", "soft", 0, TREE.legendY, W, "line")
    tv.legend:SetJustifyH("CENTER")
    return tv
end

-- Echter Name eines Talentbaums: Spielstil aus dem Bauplan, sonst vom Spiel (GetTalentTabInfo), sonst nil
function Page.TreeName(def, g)
    local name = def and def.specs and def.specs[g]
    if type(name) == "string" and name ~= "" then return T(name) end
    if type(GetTalentTabInfo) == "function" then
        local ok, a, b = pcall(GetTalentTabInfo, g)
        if ok then
            -- je nach Spielversion zuerst Name oder zuerst Nummer
            if type(a) == "string" and a ~= "" then return a end
            if type(b) == "string" and b ~= "" then return b end
        end
    end
    return nil
end

-- Ohne Symbolleiste: Ansichts-Knoepfe in der Werkzeugzeile hinter der Spielstil-Auswahl,
-- notfalls etwas schmaler, damit sie nicht in die Knoepfe der rechten Spalte laufen
function Page:LayoutViews(forms)
    local order = {self.viewBars, self.viewTree, self.viewWeapons}
    if forms then order[#order + 1] = self.viewForms end
    local x, room, total = SPEC_W + GAP, RIGHT_X - GAP - (SPEC_W + GAP), 0
    for _, b in ipairs(order) do total = total + (b.__oneWidth or 72) + 2 end
    local scale = math.min(1, room / total)
    for _, b in ipairs(order) do
        local w = math.floor((b.__oneWidth or 72) * scale)
        if b.SetWidth then b:SetWidth(w) end
        if b.ClearAllPoints then b:ClearAllPoints() end
        b:SetPoint("TOPLEFT", self.content, "TOPLEFT", x, 0)
        x = x + w + 2
    end
end

-- Ansicht "Bewaffnung": je Waffe Stand und naechster Waffenmeister, Navi-Knopf je Zeile.
-- Oben die Karte mit der Liste, darunter die Karte mit den Hinweisen (Page:RefreshWeapons teilt die Hoehe).
-- Hinweis-Karte mindestens 6 Zeilen hoch (Plan-Empfehlung, Waffen-Tipp, offene Waffen, Hinweise)
local WEAPON = {header = 24, row = 22, infoMin = -BODY_Y + 6 * LINE + 12}
function Page:BuildWeapons(parent)
    local wv = CreateFrame("Frame", nil, parent)
    wv:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    wv:SetSize(W, H)
    local NAVI_W = 26
    local maxCard = BODY_H - GAP - WEAPON.infoMin
    local listCard = ONE.Kit:Card(wv, 0, -TOP, W, maxCard, "WAFFENKUNDE")
    local listW = W - 2 * PAD
    local listH = maxCard + BODY_Y - 12
    local nameW, stateW = 180, 180
    local columns = {
        {key = "name", title = "WAFFE", width = nameW},
        {key = "state", title = "STAND", width = stateW},
    }
    columns[#columns + 1] = {key = "trainer", title = "LEHRER", width = listW - 24 - 18 - nameW - stateW - NAVI_W}
    wv.list = ONE.Kit:List(listCard, {x = PAD, y = BODY_Y, width = listW, height = listH, rowHeight = WEAPON.row, columns = columns,
        render = function(frame, row, cells)
            cells.name:SetText(T(row.weapon.name))
            cells.state:SetText(classes.Weapons.StateText(row))
            if cells.trainer then cells.trainer:SetText(classes.Weapons.TrainerText(row)) end
            -- kleiner Navi-Pfeil hinter dem Lehrer (nur wenn ein Lehrer mit Kartenposition bekannt ist)
            if not frame.navi then
                frame.navi = ONE.Widgets:NaviArrow(frame, 16, "RIGHT", -6, 0,
                    function(self) if self.row then classes.Weapons.Navi(self.row) end end,
                    function(self)
                        local e = self.row and self.row.trainer
                        if not e then return nil end
                        return T("Navi zu %s", e.npc), e.area and T(e.area) or nil
                    end)
            end
            frame.navi.row = row
            if row.trainer and row.trainer.map then frame.navi:Show() else frame.navi:Hide() end
        end,
        onEnter = function(frame, row)
            if not GameTooltip then return end
            GameTooltip:SetOwner(frame, "ANCHOR_RIGHT")
            GameTooltip:SetText(T(row.weapon.name))
            local e = row.trainer
            if e then
                GameTooltip:AddLine(T("Waffenmeister: %s", e.npc), 1, 1, 1)
                if e.area then GameTooltip:AddLine(T(e.area), .8, .8, .8) end
                GameTooltip:AddLine(row.sure and T("Im Spiel bestätigt.") or T("Laut Classic – in Forever noch nicht bestätigt."), .6, .6, .6, true)
            else
                GameTooltip:AddLine(classes.Weapons.TrainerText(row), 1, 1, 1, true)
            end
            GameTooltip:Show()
        end,
    })
    local infoCard = ONE.Kit:Card(wv, 0, -(TOP + maxCard + GAP), W, BODY_H - maxCard - GAP, "HINWEISE")
    wv.info = CardWrap(infoCard, "small", "soft", PAD, BODY_Y, W - 2 * PAD, 0)
    -- ganzer Text beim Drueberfahren (falls die Karte bei vielen Waffen zu flach ist)
    if infoCard.EnableMouse then infoCard:EnableMouse(true) end
    infoCard:SetScript("OnEnter", function(card)
        local full = wv.info.GetText and wv.info:GetText()
        if not (GameTooltip and full and full ~= "") then return end
        GameTooltip:SetOwner(card, "ANCHOR_TOP")
        GameTooltip:SetText(T("Hinweise"), 1, .82, 0)
        GameTooltip:AddLine(full, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    infoCard:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    wv.listCard, wv.infoCard, wv.maxCard = listCard, infoCard, maxCard
    return wv
end

-- Zeilen zur Waffe (Tooltip der Werte-Karte und Ansicht Bewaffnung): info = {wrong, advice} (Gear.WeaponAdvice)
function Page.WeaponLines(info)
    local out, a = {}, info and info.advice
    if not a then return out end
    if a.state == "better" then
        local name = classes.Gear.ItemName(a.link) or T("eine Waffe")
        out[#out + 1] = "|cffff9060" .. T("In deiner Tasche: %s – %.1f statt %.1f Schaden pro Sekunde, passt besser zum Plan.",
            name, a.dps or 0, a.worn or 0) .. "|r"
    else
        if info.wrong then out[#out + 1] = "|cffaaaaaa" .. T(info.wrong) .. "|r" end
        out[#out + 1] = "|cffaaaaaa" .. T("Im Moment ist deine Waffe die beste, die du dabeihast – behalte sie, bis du etwas Passendes mit mehr Schaden findest.") .. "|r"
    end
    return out
end

-- Karte auf neue Hoehe/Lage setzen (Kit:Card merkt sich die Hoehe in cardHeight)
local function PlaceCard(card, parent, x, y, height)
    if card.ClearAllPoints then card:ClearAllPoints() end
    card:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    card:SetHeight(height)
    card.cardHeight = height
end

function Page:RefreshWeapons(p, build)
    local wv = self.weaponView
    local rows = classes.Weapons:Rows(p.classFile)
    wv.list:SetItems(rows)
    local open, unknown, guess = 0, 0, false
    for _, r in ipairs(rows) do
        if r.known == false and not r.weapon.free then open = open + 1 end
        if r.known == nil then unknown = unknown + 1 end
        if r.trainer and not r.sure then guess = true end
    end
    local parts = {}
    -- Empfehlung zum gewaehlten Plan zuerst (Nutzer 06.12.2026: „welche waffen besser zum build passen“)
    if build and build.weapons then
        local specName = self.def and self.def.specs[p.spec]
        parts[#parts + 1] = (specName and ("|cffffd100" .. T("Für %s:", T(specName)) .. "|r ") or "") .. T(build.weapons.text)
        local info = {wrong = build.weapons.wrong, advice = classes.Gear and classes.Gear.WeaponAdvice(build, p)}
        for _, line in ipairs(Page.WeaponLines(info)) do parts[#parts + 1] = line end
    end
    parts[#parts + 1] = open > 0 and T("%d Waffenarten kannst du noch beim Waffenmeister lernen.", open)
        or T("Du beherrschst alle Waffen, die deine Klasse tragen kann.")
    if unknown > 0 then parts[#parts + 1] = T("Ob du eine Waffe schon kannst, verrät das Spiel hier nicht.") end
    if guess then parts[#parts + 1] = T("* = laut Classic, in Forever noch nicht bestätigt – sprich den Waffenmeister einmal an.") end
    wv.info:SetText(table.concat(parts, "\n"))
    -- Hoehe teilen: die Liste so hoch wie ihre Zeilen (hoechstens maxCard, dann scrollt sie),
    -- die Hinweis-Karte nimmt den Rest bis zur Unterkante; was dort nicht hinpasst, zeigt ihr Tooltip
    local listNeed = -BODY_Y + WEAPON.header + math.max(1, #rows) * WEAPON.row + 12
    local listH = math.min(listNeed, wv.maxCard)
    local infoH = BODY_H - listH - GAP
    PlaceCard(wv.listCard, wv, 0, -TOP, listH)
    PlaceCard(wv.infoCard, wv, 0, -(TOP + listH + GAP), infoH)
    if wv.info.SetMaxLines then pcall(wv.info.SetMaxLines, wv.info, math.floor((infoH + BODY_Y - 12) / LINE)) end
end

-- Zeichnet je Talentbaum eine Karte; Plan-Reihenfolge und naechster Punkt markiert.
function Page:RefreshTree(p, def, build)
    local tv = self.treeView
    local order, target = {}, {}
    for i, step in ipairs(build.talents or {}) do order[step[1]] = i; target[step[1]] = step[2] end
    local nextStep = classes.Player.NextTalent(p, build.talents)
    local nextSpell = p.level >= 10 and nextStep and nextStep[1] or nil
    -- Spalten und Reihen je Baum
    local cols, maxRow = {}, 0
    for _, t in pairs(p.talents) do
        cols[t.group] = math.max(cols[t.group] or 0, t.col + 1)
        maxRow = math.max(maxRow, t.row or 0)
    end
    local n = #p.points
    local cardW = n > 0 and math.floor((W - (n - 1) * GAP) / n) or W
    -- Raster: Abstand hoechstens 46, sonst so eng, dass alles in die Karte passt
    local maxCols = 1
    for g = 1, n do maxCols = math.max(maxCols, cols[g] or 1) end
    local dx = math.min(TREE.dx, maxCols > 1 and math.floor((cardW - 2 * PAD - TREE.icon) / (maxCols - 1)) or TREE.dx)
    local gridTop = -TOP + BODY_Y - 4
    local dy = math.min(TREE.dy, maxRow > 0 and math.floor((TREE.cardH + BODY_Y - 4 - 12 - TREE.icon) / maxRow) or TREE.dy)
    local starts = {}
    for g = 1, n do
        local x = (g - 1) * (cardW + GAP)
        local w = (g == n) and (W - x) or cardW
        local card = tv.cards[g]
        if not card then
            card = ONE.Kit:Card(tv, x, -TOP, w, TREE.cardH, " ")
            card.selection = ONE.Kit:Selection(card)
            tv.cards[g] = card
        end
        PlaceCard(card, tv, x, -TOP, TREE.cardH)
        card:SetWidth(w)
        local gridW = ((cols[g] or 1) - 1) * dx + TREE.icon
        starts[g] = x + math.floor((w - gridW) / 2)
        -- Ueberschrift: echter Baumname · Punkte; der eigene Spielstil ist hervorgehoben
        local name = Page.TreeName(def, g)
        local points = p.points[g] or 0
        card.title:SetText(name and (Upper(name) .. " · " .. points) or Upper(T("%d Punkte", points)))
        card.selection:Set(g == p.spec)
        tv.headers[g] = card.title
        card:Show()
    end
    for g = n + 1, #tv.cards do tv.cards[g]:Hide() end
    -- Talente (liegen ueber den Karten)
    local list = {}
    for _, t in pairs(p.talents) do list[#list + 1] = t end
    table.sort(list, function(a, b) return a.spell < b.spell end)
    for i, t in ipairs(list) do
        local node = tv.nodes[i] or NewNode(tv)
        tv.nodes[i] = node
        node.talent = t
        local card = tv.cards[t.group]
        if card and node.SetFrameLevel and card.GetFrameLevel then node:SetFrameLevel(card:GetFrameLevel() + 3) end
        node:ClearAllPoints()
        node:SetPoint("TOPLEFT", tv, "TOPLEFT", (starts[t.group] or 0) + t.col * dx, gridTop - t.row * dy)
        node.tex:SetTexture(t.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
        local locked = t.ranks == 0 and t.canBuy == false
        if node.tex.SetDesaturated then node.tex:SetDesaturated(locked) end
        if node.SetAlpha then node:SetAlpha(locked and .55 or 1) end
        -- Rahmen nach Legende: Gold = naechster Punkt, Gruen = gesetzt, sonst dezent dunkel
        if t.spell == nextSpell then node.border:SetColorTexture(1, .82, 0, 1)
        elseif t.ranks > 0 then node.border:SetColorTexture(.25, .85, .25, 1)
        else node.border:SetColorTexture(0, 0, 0, .55) end
        node.rank:SetText(t.ranks .. "/" .. t.max)
        node.order:SetText(order[t.spell] and ("|cff80ff80" .. order[t.spell] .. "|r") or "")
        node.planText = order[t.spell] and T("Plan: Schritt %d, bis Rang %d", order[t.spell], target[t.spell]) or nil
        node:Show()
    end
    for i = #list + 1, #tv.nodes do tv.nodes[i]:Hide() end
    if #list == 0 then
        tv.legend:SetText(T("Keine Talente gefunden – ab Stufe 10 gibt es Talentpunkte."))
    else
        tv.legend:SetText(T("|cff40e040Grün|r = gesetzt · |cffffd100Gold|r = nächster Punkt · Zahl oben links = Reihenfolge im Plan · grau = noch gesperrt"))
    end
end

-- ===== Ablauf als Symbolreihe =====
-- Ein Ablauf-Schritt ist durch " · " getrennt. Zahlen am Anfang ("1 Start",
-- "6 oder 5 von hinten", "1 und 2 vorher") oder nach einem Doppelpunkt
-- ("Mana knapp: 5", "nah: 7 und 8") meinen Plätze auf Leiste 1 und werden als
-- Symbol gezeigt; der Rest bleibt als kurzes Stichwort stehen.
local CONNECT = {["und"] = true, ["oder"] = true, ["and"] = true, ["or"] = true}
function Page.ParseStep(token, maxPos)
    local pos, rest = {}, token
    local function ok(n) n = tonumber(n) return n and n >= 1 and n <= (maxPos or 8) and n end
    -- Platznummern ein- oder zweistellig (Talent-Plaetze 9-11)
    local a, sep, b, tail = rest:match("^(%d%d?)%s+(%S+)%s+(%d%d?)%f[%D](.*)$")
    if a and CONNECT[sep] and ok(a) and ok(b) then
        pos, rest = {ok(a), ok(b)}, tail
    else
        local x, t = rest:match("^(%d%d?)%f[%D](.*)$")
        if x and ok(x) then pos, rest = {ok(x)}, t end
    end
    local head, c, sep2, d = rest:match("^(.-):%s*(%d%d?)%s+(%S+)%s+(%d%d?)%s*$")
    if head and CONNECT[sep2] and ok(c) and ok(d) then
        pos[#pos + 1], pos[#pos + 2], rest = ok(c), ok(d), head
    else
        local h, e = rest:match("^(.-):%s*(%d%d?)%s*$")
        if h and ok(e) then pos[#pos + 1], rest = ok(e), h end
    end
    rest = rest:gsub("^%s+", ""):gsub("%s+$", "")
    return pos, rest
end

function Page:RenderFlow(flow, bar1)
    local row = self.flowRow
    local card = self.bars[1]
    self.flow:SetText("")
    self.flowFull = flow
    -- "Vorher: Buffs ..." steht nicht in der Symbolzeile (zu lang, Symbole passen sonst nicht);
    -- der ganze Ablauf samt Vorher-Teil erscheint beim Drueberfahren ueber die Kampf-Leiste
    local before
    local head, rest = flow:match("^([^·]-)%s*·%s*(.*)$")
    if head and (head:find("^Vorher:") or head:find("^Before:")) then before, flow = head, rest end
    self.flowBefore = before
    if not card.flowTip and card.EnableMouse and card.SetScript then
        card.flowTip = true
        card:EnableMouse(true)
        card:SetScript("OnEnter", function(f)
            if not (GameTooltip and Page.flowFull and Page.flowFull ~= "") then return end
            GameTooltip:SetOwner(f, "ANCHOR_RIGHT")
            GameTooltip:SetText(T("Ablauf"), 1, .82, 0)
            for part in (Page.flowFull .. " · "):gmatch("(.-)%s*·%s*") do
                if part ~= "" then GameTooltip:AddLine(part, 1, 1, 1, true) end
            end
            GameTooltip:Show()
        end)
        card:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    end
    local x, maxX = 0, INNER_L
    local iconN, textN = 0, 0
    local maxPos = 0
    for k in pairs(bar1) do if k > maxPos then maxPos = k end end
    local function Width(fs, text)
        local w = fs.GetStringWidth and fs:GetStringWidth()
        return (type(w) == "number" and w > 0) and w or (#text * 5.5)
    end
    local function AddText(text, role)
        textN = textN + 1
        local fs = row.texts[textN] or ONE.Kit:Text(card, "", "small", role or "soft", 0, 0, 200)
        row.texts[textN] = fs
        fs:SetWidth(0)
        fs:SetText(text)
        local w = math.min(Width(fs, text), math.max(0, maxX - x))
        fs:SetWidth(w)
        fs:ClearAllPoints()
        fs:SetPoint("TOPLEFT", card, "TOPLEFT", x, FLOW_Y - 2)
        fs:Show()
        x = x + w + 4
    end
    local function AddIcon(e)
        iconN = iconN + 1
        local icon = row.icons[iconN] or NewIcon(card, 16, 1)
        row.icons[iconN] = icon
        icon:ClearAllPoints()
        icon:SetPoint("TOPLEFT", card, "TOPLEFT", x, FLOW_Y + 1)
        SetIcon(icon, e, "")
        x = x + 16 + 3
    end
    -- Buffs vorab als kleine Symbole (nur gelernte; voller Text im Tooltip der Leiste)
    local p, def = self.player, self.def
    if before and p and def then
        local shown = 0
        for _, b in ipairs(def.buffs or {}) do
            if (not b.spec or b.spec == p.spec) and b.ids and b.ids[1] then
                local sp = p:Spell(b.ids)
                if sp.known then
                    if shown == 0 then AddText(T("Buffs:"), "accent") end
                    shown = shown + 1
                    AddIcon(sp)
                end
            end
        end
        if shown > 0 then AddText("|", "soft") end
    end
    if flow ~= "" then AddText(T("Ablauf:"), "accent") end
    -- Erst ganz versuchen; passt es nicht in die Zeile, kompakt: nur Schritte mit Symbol,
    -- Stichworte bis 10 Zeichen (der ganze Ablauf steht im Tooltip der Kampf-Leiste)
    local startX, startIcons, startTexts = x, iconN, textN
    local function Steps(compact)
        local first, cut = true, false
        for token in (flow .. " · "):gmatch("(.-)%s*·%s*") do
            if token ~= "" then
                local pos, label = Page.ParseStep(token, maxPos)
                if compact and #pos == 0 then
                    -- reiner Text-Schritt: im Kompakt-Modus weglassen
                elseif x >= maxX - 20 then
                    cut = true
                else
                    if not first then AddText("›", "accent") end
                    first = false
                    -- Tastennummer in Gold statt kleiner Symbole (die stehen groß auf der Leiste
                    -- darueber; Symbole hier wirkten ueberladen – Nutzer-Rueckmeldung 15.11.)
                    for i, n in ipairs(pos) do
                        if i > 1 then AddText("/", "soft") end
                        AddText(tostring(n), "accent")
                    end
                    if label ~= "" and (not compact or #label <= 10) then AddText(label, "text") end
                end
            end
        end
        return cut
    end
    if Steps(false) then
        x, iconN, textN = startX, startIcons, startTexts
        Steps(true)
    end
    for i = iconN + 1, #row.icons do row.icons[i]:Hide() end
    for i = textN + 1, #row.texts do row.texts[i]:Hide() end
    row.used = {icons = iconN, texts = textN}
end

-- Hat der Spieler einen Zauberstab (Fernkampfplatz 18) angelegt?
function Page:HasWand()
    if type(GetInventoryItemID) ~= "function" then return nil end
    local ok, id = pcall(GetInventoryItemID, "player", 18)
    return ok and id ~= nil
end

function Page:CurrentBuild(p, def)
    return classes.Data:Build(def, p.spec, p.situation, p.level)
end

-- Auswahl der Spielstile (Ausrichtungen) mit Vor-/Nachteilen als Tooltip je Eintrag
function Page:SpecOptions()
    local file = UnitClass and select(2, UnitClass("player"))
    local def = classes.Data.classes[file or ""] or {}
    local out = {{value = nil, text = "Spielstil: automatisch",
        tooltip = "Guild Trip wählt nach deinen Talentpunkten."}}
    for i, name in ipairs(def.specs or {}) do
        out[#out + 1] = {value = i, text = name, tooltip = def.specNotes and def.specNotes[i] or nil}
    end
    return out
end

-- Haekchen nur zeigen, wenn ein Entwickler online ist (oder es schon gesetzt ist).
function Page:RefreshShare()
    local box = self.shareCheck
    if not box then return end
    local Share = classes.Share
    if Share and (Share:DevOnline() or Share:IsEnabled()) then
        if box.Refresh then box:Refresh() end
        box:Show()
    else
        box:Hide()
    end
end

function Page:ApplyBars()
    local p, def = self.player, self.def
    if not (p and def) then return end
    local build = self:CurrentBuild(p, def)
    classes.Bars:Confirm(T("Guild Trip legt deine gelernten Zauber auf Leiste 1 bis 3.\n"
        .. "Nicht eingeplante Klassenzauber nimmt Guild Trip von den Leisten (sie bleiben im Zauberbuch). "
        .. "Makros bleiben liegen. Deine bisherige Belegung wird gemerkt und lässt sich mit „Rückgängig“ zurückholen."), function()
        local n, macros, used, removed, duplicates, moved = classes.Bars:Apply(p, build)
        ONE:Print(n > 0 and T("%d Zauber auf die Leisten gelegt.", n) or T("Die Leisten sind schon eingerichtet."))
        if moved and moved > 0 then
            ONE:Print(T("%d Makros auf den Platz ihres Zaubers verschoben.", moved))
        end
        if duplicates and duplicates > 0 then
            ONE:Print(T("%d doppelte Zauber von Leiste 1 bis 3 genommen.", duplicates))
        end
        if removed and removed > 0 then
            ONE:Print(T("%d nicht eingeplante Zauber von den Leisten genommen – sie liegen weiter im Zauberbuch.", removed))
        end
        if used and used > 0 then
            ONE:Print(used == 1 and T("1 Zauber nutzt dein vorhandenes Makro.") or T("%d Zauber nutzen dein vorhandenes Makro.", used))
        end
        if macros and macros > 0 then
            ONE:Print(macros == 1 and T("1 Platz hat ein Makro – das bleibt liegen.") or T("%d Plätze haben ein Makro – das bleibt liegen.", macros))
            -- welches Makro, und welcher Zauber dort eingeplant waere
            for _, k in ipairs(classes.Bars.keptMacros or {}) do
                ONE:Print(T("Makro „%s“ (Taste/Platz %d) bleibt – geplant wäre dort %s. Gehört sein Zauber nicht in den Plan, kannst du es selbst verschieben.", k.name, k.slot, k.spell or T("ein anderer Zauber")))
            end
        end
        Page:Refresh()
    end)
end

function Page:UndoBars()
    if not classes.Bars:HasBackup() then ONE:Print(T("Es gibt keine gemerkte Belegung.")) return end
    classes.Bars:Confirm(T("Vorherige Belegung der Leisten wiederherstellen?"), function()
        local n = classes.Bars:Undo()
        ONE:Print(T("%d Plätze wiederhergestellt.", n))
        Page:Refresh()
    end)
end

function Page:Refresh()
    if not self.content then return end
    local store = Store()
    local p = classes.Player:Read(store.spec)
    local def = classes.Data.classes[p.classFile or ""]
    self.def, self.player = def, p
    if not def then
        self.content:Hide()
        self.empty:Show()
        self.heading:SetText(T("Klasse"))
        self.sub:SetText(T("Stufe %d", p.level))
        return p
    end
    self.empty:Hide()
    self.content:Show()
    if self.autoRank and self.autoRank.Refresh then self.autoRank:Refresh() end
    if self.specPick and self.specPick.Refresh then self.specPick:Refresh() end
    if self.buffCheck and self.buffCheck.Refresh then self.buffCheck:Refresh() end
    self:RefreshShare()
    local build = self:CurrentBuild(p, def)
    local showTree = store.view == "talents"
    local showWeapons = store.view == "weapons"
    local showForms = store.view == "forms" and build.forms ~= nil
    if build.forms then self.viewForms:Show() else self.viewForms:Hide() end
    self:LayoutViews(build.forms ~= nil)
    -- 0.6.8: mit Symbolleiste stehen die Ansichten oben in der Kopfzeile
    if not self.headerTried then
        self.headerTried = true
        self.headerViews = ONE.UI.SetViews and ONE.UI:SetViews("classes", {}) or false
        if self.headerViews then ONE.UI:RetireButtons(self.viewBars, self.viewTree, self.viewWeapons, self.viewForms) end
    end
    if self.headerViews then
        local function Go(key) Store().view = key Page:Refresh() end
        local items = {{key = "bars", label = "Leisten", onClick = Go}, {key = "talents", label = "Talente", onClick = Go},
            {key = "weapons", label = "Bewaffnung", onClick = Go}}
        if build.forms then items[#items + 1] = {key = "forms", label = "Gestalten", onClick = Go} end
        ONE.UI:SetViews("classes", items, showTree and "talents" or showWeapons and "weapons" or showForms and "forms" or "bars")
    end
    self.barView:Hide() self.treeView:Hide() self.weaponView:Hide()
    if showTree then self.treeView:Show() elseif showWeapons then self.weaponView:Show() else self.barView:Show() end
    -- aktiven Knopf hervorheben
    local active = showTree and self.viewTree or showWeapons and self.viewWeapons or showForms and self.viewForms or self.viewBars
    for _, b in ipairs({self.viewBars, self.viewTree, self.viewWeapons, self.viewForms}) do
        if b == active then if b.LockHighlight then b:LockHighlight() end
        elseif b.UnlockHighlight then b:UnlockHighlight() end
    end
    -- ohne bekannten Spielstil keine Platzhalter: dann nur die Situation
    local specName = def.specs[p.spec]
    self.heading:SetText(T("%s · Stufe %d", T(def.name), p.level))
    local situationName = T(classes.Data.situationNames[p.situation] or "Leveln")
    if specName then
        self.sub:SetText(p.spent > 0 and T("%s · %s · %d Talentpunkte", T(specName), situationName, p.points[p.spec] or 0)
            or T("%s · %s", T(specName), situationName))
    else
        self.sub:SetText(situationName)
    end
    if ONE.UI.SetContext then ONE.UI:SetContext("classes", (self.heading:GetText() or "") .. "  ·  " .. (self.sub:GetText() or "")) end

    if showTree then self:RefreshTree(p, def, build) end
    if showWeapons then self:RefreshWeapons(p, build) end

    -- Leisten
    local plan = classes.Bars:Plan(p, build)
    local shownBars = showForms and build.forms or build.bars or {}
    -- Abschnitte untereinander (Gestalten haben nur zwei Leisten)
    local barY = -PAD
    for i, bar in ipairs(shownBars) do
        local card = self.bars[i]
        if card then
            card:ClearAllPoints()
            card:SetPoint("TOPLEFT", self.barsCard, "TOPLEFT", PAD, barY)
            barY = barY - BarHeight(i) - GAP
            local entries = {}
            local lastKey = 0
            for _, e in ipairs(plan) do
                if e.bar == bar.bar then entries[#entries + 1] = e; lastKey = math.max(lastKey, e.pos) end
            end
            local form = classes.Data.formBars[bar.bar]
            local shown = classes.Bars:IsBarShown(bar.bar)
            card:SetHead(form and T(bar.title) or T("Leiste %d · %s", bar.bar, T(bar.title)),
                shown == false and ("|cffff8060" .. T("Leiste ausgeblendet – in den Optionen einschalten") .. "|r")
                or ((bar.bar == 1 or form) and T("Tasten 1–%d", lastKey) or ""))
            card:Set(entries, bar.bar == 1 or form)
            card:Show()
        end
    end
    for i = #shownBars + 1, #self.bars do self.bars[i]:Hide() end
    local first = shownBars[1] and shownBars[1].bar or 1
    local flow = showForms and shownBars[1].flow or build.flow
    local bar1 = {}
    for _, e in ipairs(plan) do if e.bar == first then bar1[e.pos] = e end end
    -- Leiste 1 ist in Ablauf-Reihenfolge umsortiert: Platznummern im (uebersetzten) Text anpassen
    local text = flow and T(flow) or ""
    if not showForms and classes.Data.RemapFlow then text = classes.Data.RemapFlow(text, build.slotMap, build.slotFixed) end
    self:RenderFlow(text, bar1)
    -- Nicht eingeplant
    -- Symbole direkt hinter der Beschriftung; passt nicht alles, steht dahinter "+N"
    local unused = classes.Bars:Unused(p, build)
    local startX = PAD + math.ceil(Width(self.unusedLabel, 190)) + 8
    local maxIcons = math.floor((PAD + INNER_L - startX) / 26)
    if #unused > maxIcons then maxIcons = maxIcons - 1 end
    for i, u in ipairs(unused) do
        if i > maxIcons then break end
        local icon = self.unused[i] or NewIcon(self.barsCard, 22, 1)
        self.unused[i] = icon
        icon:ClearAllPoints()
        icon:SetPoint("TOPLEFT", self.barsCard, "TOPLEFT", startX + (i - 1) * 26, UNUSED_Y)
        SetIcon(icon, u, "")
    end
    for i = math.min(#unused, maxIcons) + 1, #self.unused do self.unused[i]:Hide() end
    if #unused > 0 then self.unusedLabel:Show() else self.unusedLabel:Hide() end
    self.unusedMore:ClearAllPoints()
    self.unusedMore:SetPoint("TOPLEFT", self.barsCard, "TOPLEFT", startX + maxIcons * 26 + 2, UNUSED_Y - 3)
    self.unusedMore:SetText(#unused > maxIcons and ("+" .. (#unused - maxIcons)) or "")

    -- Talent
    local step, t = classes.Player.NextTalent(p, build.talents)
    self.talentIcon:Hide()
    self.talentRank:SetText("")
    self.talentNote:SetText("")
    if p.level < 10 then
        self.talentName:SetText(T("Ab Stufe 10"))
    elseif not build.talents then
        self.talentName:SetText(T("Plan folgt"))
        self.talentRank:SetText(specName and T("für %s", T(specName)) or "")
    elseif not step then
        self.talentName:SetText(T("Plan erfüllt"))
    else
        local s = p:Spell(step[1], step.exact)
        SetIcon(self.talentIcon, {id = step[1], icon = s.icon, name = s.name, known = true}, "")
        self.talentName:SetText(s.name or T("wird geladen …"))
        self.talentRank:SetText((p.free or 0) > 0 and T("Rang %d / %d · %d frei", t.ranks, step[2], p.free)
            or T("Rang %d / %d", t.ranks, step[2]))
        self.talentNote:SetText(t.canBuy == false and T("Noch gesperrt – erst weiter oben Punkte setzen.")
            or (build.talentsNote and T(build.talentsNote)) or "")
    end
    -- Offene (noch nicht bestaetigte) Punkte gehen vor: erst bestaetigen, dann der naechste
    local pendingCommit = classes.Talents and classes.Talents:Pending()
    local canSpend = not pendingCommit and classes.Talents and classes.Talents:CanSpend(p, step, t) and p.level >= 10
    for _, button in ipairs({self.spendButton, self.treeView and self.treeView.spend}) do
        if canSpend then button:Show() else button:Hide() end
    end
    for _, button in ipairs({self.commitButton, self.treeView and self.treeView.commit}) do
        if pendingCommit then button:Show() else button:Hide() end
    end
    Page.talentHint = self.talentNote.GetText and self.talentNote:GetText() or nil
    if pendingCommit or canSpend then self.talentNote:SetText("") end
    if self.treeView and self.treeView.auto and self.treeView.auto.Refresh then self.treeView.auto:Refresh() end

    -- Lehrer
    -- Was als Naechstes dran ist (gemerkt beim letzten Besuch beim Klassenlehrer)
    local now, upLevel, upList, all = classes.Trainer:Upcoming(p)
    self.trainerList = all
    if now and #now > 0 then
        self.trainer:SetText(T("Jetzt beim Lehrer"))
        self.trainerNote:SetText(classes.Trainer.Names(now, 2))
    elseif upLevel then
        self.trainer:SetText(T("Stufe %d", upLevel))
        self.trainerNote:SetText(T("Dann: %s", classes.Trainer.Names(upList, 2)))
    else
        local nextLevel = classes.Data:NextTrainerLevel(p.level)
        self.trainer:SetText(nextLevel and T("Stufe %d", nextLevel) or T("Alles gelernt"))
        self.trainerNote:SetText(nextLevel and (all and T("Dann gibt es neue Ränge.")
            or T("Nach dem nächsten Lehrerbesuch mehr.")) or "")
    end

    -- Werte
    local stats = {}
    for i, stat in ipairs(build.stats or {}) do stats[i] = T(stat) end
    self.stats:SetText(table.concat(stats, " › "))
    self.gearNote:SetText(self:HasWand() == false and ("|cffff6060" .. T("Kein Zauberstab angelegt.") .. "|r") or "")
    -- Dungeon/Raid: Essen, Elixier, Trank je Rolle (Maus drauf fuer Einzelheiten)
    local role = def.roles and def.roles[p.spec] or "caster"
    local prep = classes.Data.prep[role]
    self.prepInfo = (p.situation == "dungeon" or p.situation == "raid") and prep or nil
    -- Waffen: Empfehlung zum Plan; passt die getragene Waffe nicht, steht der Hinweis unter den Werten
    -- 06.12.2026: Warnfarbe nur, wenn eine passendere Waffe mit mehr Schaden in der Tasche liegt;
    -- sonst ruhiger Tipp fuer spaeter (ein guter Dolch schlaegt ein schwaches Schwert)
    local advice = build.weapons and classes.Gear and classes.Gear.WeaponAdvice(build, p)
    self.weaponInfo = build.weapons and {text = build.weapons.text, wrong = build.weapons.wrong, advice = advice} or nil
    if self:HasWand() == false then
        -- Zauberstab-Hinweis bleibt vorn
    elseif advice and advice.state == "better" then
        self.gearNote:SetText("|cffff9060" .. T("Bessere Waffe in der Tasche – Maus drauf") .. "|r")
    elseif self.prepInfo then
        self.gearNote:SetText("|cff80e680" .. T("Essen, Elixier, Trank: Maus drauf") .. "|r")
    elseif advice then
        self.gearNote:SetText(T("Waffen-Tipp für später: Maus drauf"))
    end

    -- Tipp
    -- erster passender Klassen-Tipp und passende Volks-Tipps wechseln sich ab
    -- (jede Minute), damit beides zu sehen ist, ohne die Seite voller zu machen
    local tips = {}
    -- alle passenden Klassen-Tipps (frueher nur der erste)
    for _, tip in ipairs(def.tips or {}) do
        local ok, yes = pcall(tip[1], p)
        if ok and yes then tips[#tips + 1] = tip[2] end
    end
    -- Volk: zuerst ueber UnitRace (alle Voelker, auch Allianz), sonst am Volkszauber erkannt
    local raceName, raceFile
    if type(UnitRace) == "function" then local ok, a, b = pcall(UnitRace, "player") if ok then raceName, raceFile = a, b end end
    local byRace = classes.Data.RaceTipsFor and classes.Data.RaceTipsFor(raceName, raceFile, p.classFile) or {}
    if #byRace > 0 then
        for _, text in ipairs(byRace) do tips[#tips + 1] = text end
    else
        for _, tip in ipairs(classes.Data.raceTips or {}) do
            if (not tip[3] or tip[3][p.classFile or ""]) and p:Knows(tip[1]) then tips[#tips + 1] = tip[2] end
        end
    end
    local now = type(time) == "function" and time() or 0
    local tipText = #tips > 0 and tips[math.floor(now / 60) % #tips + 1] or ""
    self.tip:SetText(tipText ~= "" and ("|cffffd100" .. T("Tipp:") .. "|r " .. T(tipText)) or "")
    -- Gestalten: Ablauf der zweiten Leiste (Baer) statt Tipp
    if showForms and shownBars[2] and shownBars[2].flow then
        self.tip:SetText("|cffffd100" .. T(shownBars[2].title) .. ":|r " .. T(shownBars[2].flow))
    end
    return p
end

function Page:Register()
    if not (ONE.UI and ONE.UI.AddTab and ONE.Kit) then return false end
    -- nur sichtbar, wenn ein Entwickler online ist (oder es schon an ist)
    if ONE.UI.AddShareOption then
        ONE.UI:AddShareOption({id = "spells", module = "classes", order = 40, label = "Zauberdaten teilen",
            tooltip = "Hilft beim Klassen-Ratgeber und Startpaket: Zauber, Talente und Funde (Lehrer, Händler, Questgeber, Eingänge) gehen ohne Namen an den Guild-Trip-Entwickler deiner Gilde.",
            get = function() return classes.Share:IsEnabled() end, set = function(on) classes.Share:SetEnabled(on) end,
            visible = function() return classes.Share:DevOnline() ~= nil or classes.Share:IsEnabled() end})
    end
    -- Optionen › Klasse (Spielstil waehlt man auf der Klassen-Seite; Buffs/Leisten sind Funktionen in Init.lua)
    if ONE.UI.AddSetting then
        local function Changed() if Page.content then Page:Refresh() end if classes.Rotation then classes.Rotation:Update() end end
        ONE.UI:AddSetting({id = "classSituation", category = "classes", section = "Ratgeber", order = 10, kind = "dropdown", width = 220,
            label = "Situation",
            options = function()
                local auto = classes.Player:DetectSituation()
                local out = {{value = nil, text = T("Automatisch (%s)", T(classes.Data.situationNames[auto]))}}
                for _, key in ipairs(classes.Data.situations) do out[#out + 1] = {value = key, text = classes.Data.situationNames[key]} end
                return out
            end,
            get = function() return Store().situation end, set = function(v) Store().situation = v Changed() end})
        ONE.UI:AddSetting({id = "classTalentAuto", category = "classes", section = "Talente", order = 30, label = "Talente automatisch nach Plan setzen",
            tooltip = "Setzt freie Talentpunkte selbst nach dem Plan, einen nach dem anderen (außerhalb des Kampfes). Zurücksetzen kostet beim Lehrer Gold – deshalb standardmäßig aus.",
            get = function() return classes.Talents:AutoEnabled() end, set = function(on) classes.Talents:SetAutoEnabled(on) Changed() end})
    end
    return ONE.UI:AddTab("classes", "Klasse", function(panel) return self:Build(panel) end)
end
