-- Guild Trip Quest-Fuehrung: Kasten "Quest-Fuehrung" (0.6.9) – die naechsten Schritte als Liste
-- (Jetzt / Danach / Dann …) mit Zielfortschritt, Navi-Pfeil, Zahnrad fuer die Einstellungen.
-- Wahlweise ersetzt er die WoW-Questliste (rechts unter der Minimap): die WoW-Liste wird dann nur in ein
-- unsichtbares Fenster gehaengt (wie beim Chat) und beim Ausschalten zurueckgesetzt; weitere Quests aus
-- dem Questlog stehen dann unten im Kasten, damit nichts verloren geht.
local _, lev = ...
local ONE = _G.ProjectONE
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end

local Tr = {lines = {}, saved = {}}
lev.Tracker = Tr
local G = lev.Guide

Tr.WIDTH = 280            -- Standardgroesse (in Kasten-Einheiten, vor der Schriftgroesse)
Tr.HEIGHT = 220
Tr.MIN_W, Tr.MAX_W, Tr.MIN_H, Tr.MAX_H = 170, 520, 90, 700
Tr.NARROW = 260          -- schmaler als das: NPC-Spalte bei "Noch annehmen" nur im Tooltip
Tr.SCALE, Tr.MIN_SCALE, Tr.MAX_SCALE = 1.15, .8, 1.6
Tr.MAX_NEXT = 25
Tr.MAX_NEXT = 3          -- "Als nächstes": hoechstens so viele Schritte (Nutzer 18.11.2026)
Tr.BLOCK_LIFT = 3        -- Rahmen um so viel hoeher als die Zeilen (Luft ueber der ersten Zeile, Spieltest 08.12.2026)
Tr.TOP_PAD = 4           -- mehr Luft oben: Kopfzeile klebte am Rand (Spieltest 08.12.2026)
-- Aussehen (Nutzer 22.11.2026, Regel fuer alle Zusatzfenster): Zahnrad = eigene Optionen des Kastens –
-- Stil-Vorlage, Farben (vor allem Questgeber-Namen), Hintergrund. Gemeinsamer Baustein: ONE_Core/WindowLook.lua.
-- Vorlagen sind eigene Gestaltung (nichts von anderen Addons uebernommen); jede schlaegt einen Hintergrund vor.
Tr.PRESETS = {
    guildtrip = {maxNext = 3, bg = "dark"},
    -- wie die WoW-Questverfolgung: ohne Kasten, ohne Ueberschriften und Bloecke, Ziele eingerueckt
    wow = {maxNext = 3, bg = "none", noLabels = true, noBlocks = true, nextLines = {nxTitle = true, nxWho = true},
        style = {now = {"GTFont_GameFontNormal", 17, 10}, who = {"GTFont_GameFontHighlightSmall", 14, 22}, where = {"GTFont_GameFontHighlightSmall", 13, 22},
            eta = {"GTFont_GameFontHighlightSmall", 13, 22}, obj = {"GTFont_GameFontHighlightSmall", 14, 22}, obj2 = {"GTFont_GameFontHighlightSmall", 14, 22},
            goal = {"GTFont_GameFontHighlight", 16, 22}, hint = {"GTFont_GameFontHighlightSmall", 14, 22},
            nxTitle = {"GTFont_GameFontNormal", 16, 10}, nxWho = {"GTFont_GameFontHighlightSmall", 13, 22}, nxGap = {"GTFont_GameFontHighlightSmall", 6, 10},
            gap = {"GTFont_GameFontHighlightSmall", 10, 10}}},
    -- dicht: kleinere Schrift, mehr naechste Schritte (nur der Name je Schritt)
    compact = {maxNext = 6, bg = "glassLight", nextLines = {nxTitle = true},
        style = {now = {"GTFont_GameFontNormal", 16, 14}, who = {"GTFont_GameFontHighlightSmall", 13, 14}, where = {"GTFont_GameFontHighlightSmall", 12, 14},
            eta = {"GTFont_GameFontHighlightSmall", 13, 14}, label = {"GTFont_GameFontNormalSmall", 13, 10}, zone = {"GTFont_GameFontNormalSmall", 13, 10},
            zoneSub = {"GTFont_GameFontHighlightSmall", 12, 10}, nxTitle = {"GTFont_GameFontHighlightSmall", 14, 14}, nxGap = {"GTFont_GameFontHighlightSmall", 1, 10},
            obj = {"GTFont_GameFontHighlightSmall", 13, 24}, obj2 = {"GTFont_GameFontHighlightSmall", 14, 14},
            goal = {"GTFont_GameFontHighlightSmall", 14, 14}, hint = {"GTFont_GameFontHighlightSmall", 13, 14}, gap = {"GTFont_GameFontHighlightSmall", 4, 10}}},
    -- nur der naechste Schritt und seine Ziele, kein Kasten
    minimal = {maxNext = 0, bg = "none", noLabels = true, noBlocks = true, noZone = true,
        style = {now = {"GTFont_GameFontNormal", 17, 6}, who = {"GTFont_GameFontHighlightSmall", 14, 6}, where = {"GTFont_GameFontHighlightSmall", 13, 6},
            eta = {"GTFont_GameFontHighlightSmall", 13, 6}, obj = {"GTFont_GameFontHighlightSmall", 14, 14}, obj2 = {"GTFont_GameFontHighlightSmall", 14, 6},
            goal = {"GTFont_GameFontHighlight", 16, 6}, hint = {"GTFont_GameFontHighlightSmall", 14, 6}}},
}
Tr.LOOK = {
    id = "tracker", title = "Quest-Führung: Aussehen", key = "trackerLook",
    store = function() return G:DB() end,
    presets = {
        {value = "guildtrip", bg = "dark", text = "Guild Trip", tooltip = "Blöcke JETZT und ALS NÄCHSTES mit Gebiet, Ort und Zeit."},
        {value = "wow", bg = "none", text = "WoW-Look", tooltip = "Wie die Questverfolgung von WoW: ohne Kasten, Ziele eingerückt."},
        {value = "compact", bg = "glassLight", text = "Kompakt", tooltip = "Kleiner und dichter, bis zu 6 nächste Schritte als Liste."},
        {value = "minimal", bg = "none", text = "Minimal", tooltip = "Nur der nächste Schritt mit seinen Zielen, ohne Kasten."},
    },
    defaultPreset = "guildtrip",
    defaultBg = function()
        if G:DB().trackerBare then return "none" end
        local pr = Tr.PRESETS[Tr.Preset()]
        return pr and pr.bg or "dark"
    end,
    roles = {
        {key = "giver", label = "Questgeber-Namen", default = {.45, .8, 1}},
        {key = "title", label = "Questnamen", default = {1, .82, 0}},
        {key = "head", label = "Überschriften", default = {1, .82, 0}},
        {key = "text", label = "Text", default = {1, 1, 1}},
        {key = "place", label = "Orte", default = {.85, .85, .85}},
        {key = "dist", label = "Entfernung und Zeit", default = {.85, .85, .85}},
        {key = "hint", label = "Hinweise", default = {.62, .62, .62}},
    },
    scale = {get = function() return G:DB().trackerScale or Tr.SCALE end, set = function(v) Tr:SetScale(v) end, step = .05},
    extra = {{label = "Weitere Einstellungen der Quest-Führung …", onClick = function() lev.Settings:Open() end}},
    onChange = function()
        local db = G:DB()
        local WL = ONE.WindowLook
        if WL then db.trackerBare = WL.Bg(Tr.LOOK) == "none" end
        Tr:Update(G.plan)
    end,
}
function Tr.Preset()
    local look = G:DB().trackerLook
    local v = type(look) == "table" and look.preset
    return Tr.PRESETS[v] and v or "guildtrip"
end
function Tr.PresetDef() return Tr.PRESETS[Tr.Preset()] or Tr.PRESETS.guildtrip end
function Tr:Bare()
    local WL = ONE.WindowLook
    if WL then return WL.Bg(Tr.LOOK) == "none" end
    return G:DB().trackerBare and true or false
end
-- Farbe einer Rolle (WindowLook) bzw. Farbcode fuer Text
function Tr.RoleColor(role)
    local WL = ONE.WindowLook
    if WL then return WL.Color(Tr.LOOK, role) end
    for _, r in ipairs(Tr.LOOK.roles) do if r.key == role then return r.default[1], r.default[2], r.default[3] end end
    return 1, 1, 1
end
function Tr.Code(role)
    local r, g, b = Tr.RoleColor(role)
    return ("|cff%02x%02x%02x"):format(math.floor(r * 255 + .5), math.floor(g * 255 + .5), math.floor(b * 255 + .5))
end
function Tr.Giver(name)
    if not name or name == "" then return name end
    return Tr.Code("giver") .. name .. "|r"
end

-- WoW-Questliste (je nach Client heisst sie anders)
Tr.BLIZZARD = {"ObjectiveTrackerFrame", "QuestWatchFrame", "WatchFrame"}

local function Try(fn, ...)
    if type(fn) ~= "function" then return nil end
    -- alle Rueckgabewerte durchreichen (nicht nur die ersten paar: online ist bei GetGuildRosterInfo der 9.)
    local r = {pcall(fn, ...)}
    if r[1] then return unpack(r, 2, math.max(2, table.maxn(r))) end return nil
end

function Tr:Create()
    if self.frame then return self.frame end
    local f = CreateFrame("Frame", "GuildTripLevelingTracker", UIParent)
    local db = G:DB()
    f:SetSize(db.trackerWidth or Tr.WIDTH, db.trackerHeight or Tr.HEIGHT)
    f:SetScale(db.trackerScale or Tr.SCALE)
    f:SetResizable(true)
    if f.SetResizeBounds then f:SetResizeBounds(Tr.MIN_W, Tr.MIN_H, Tr.MAX_W, Tr.MAX_H)
    elseif f.SetMinResize then f:SetMinResize(Tr.MIN_W, Tr.MIN_H) f:SetMaxResize(Tr.MAX_W, Tr.MAX_H) end
    f:SetFrameStrata("MEDIUM")
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(self) self:StartMoving() end)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        Tr:SavePos()
    end)
    -- Groesse aendern an jeder Kante und Ecke (mehr Platz = mehr Schritte); Griff unten rechts als Zeichen
    local function StopSizing()
        Tr.sizing = false
        local d = G:DB()
        local w, h = f:GetWidth(), f:GetHeight()
        if type(w) == "number" and type(h) == "number" then
            d.trackerWidth, d.trackerHeight = math.floor(w + .5), math.floor(h + .5)
        end
        Tr:SavePos()
        Tr:Place()
        Tr:Update(G.plan)
    end
    f.resize = ONE.Widgets.ResizeHandles and ONE.Widgets:ResizeHandles(f, {size = 6,
        onStart = function() Tr.sizing = true end, onStop = StopSizing,
        onEnter = function(self)
            Tr:Frame(true)
            if GameTooltip then GameTooltip:SetOwner(self, "ANCHOR_CURSOR") GameTooltip:AddLine(T("Ziehen: Kasten größer/kleiner – mehr oder weniger Schritte"), 1, 1, 1) GameTooltip:Show() end
        end,
        onLeave = function() Tr:Frame(false) if GameTooltip then GameTooltip:Hide() end end})
    local grip = f:CreateTexture(nil, "OVERLAY")
    grip:SetSize(14, 14)
    grip:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -1, 1)
    grip:SetTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    f.grip = grip
    local pendingSize = false
    f:SetScript("OnSizeChanged", function()
        if not Tr.sizing or pendingSize then return end
        pendingSize = true
        local function Go() pendingSize = false Tr:Update(G.plan, true) end
        if C_Timer and C_Timer.After then C_Timer.After(.05, Go) else Go() end
    end)
    f.bg = f:CreateTexture(nil, "BACKGROUND")
    f.bg:SetAllPoints(f)
    f.bg:SetColorTexture(0, 0, 0, .72)
    f.border = {}
    for i, side in ipairs({{"TOPLEFT", "TOPRIGHT"}, {"BOTTOMLEFT", "BOTTOMRIGHT"}}) do
        local t = f:CreateTexture(nil, "BORDER")
        t:SetPoint(side[1], f, side[1], 0, 0)
        t:SetPoint(side[2], f, side[2], 0, 0)
        t:SetHeight(2)
        t:SetColorTexture(.36, .32, .25, 1)
        f.border[i] = t
    end
    f.head = f:CreateFontString(nil, "OVERLAY", "GTFont_GameFontNormalSmall")
    f.head:SetPoint("TOPLEFT", f, "TOPLEFT", 10, -7 - Tr.TOP_PAD)
    f.head:SetText(T("QUEST-FÜHRUNG"))
    -- Zahnrad: Einstellungen
    local gear = CreateFrame("Button", nil, f)
    gear:SetSize(14, 14)
    gear:SetPoint("TOPRIGHT", f, "TOPRIGHT", -8, -5 - Tr.TOP_PAD)
    gear.icon = gear:CreateTexture(nil, "ARTWORK")
    gear.icon:SetAllPoints(gear)
    gear.icon:SetTexture("Interface\\Buttons\\UI-OptionsButton")
    gear:SetScript("OnClick", function()
        if ONE.WindowLook then ONE.WindowLook:Toggle(Tr.LOOK, f) else lev.Settings:Toggle() end
    end)
    gear:SetScript("OnEnter", function(self)
        Tr:Frame(true)
        if GameTooltip then GameTooltip:SetOwner(self, "ANCHOR_LEFT") GameTooltip:AddLine(T("Aussehen und Einstellungen"), 1, .82, 0) GameTooltip:Show() end
    end)
    gear:SetScript("OnLeave", function() Tr:Frame(false) if GameTooltip then GameTooltip:Hide() end end)
    f.gear = gear
    f.arrow = ONE.Widgets:NaviArrow(f, 18, "TOPRIGHT", -28, -3 - Tr.TOP_PAD, function() if Tr.step then G:Navi(Tr.step) end end,
        function() return T("Navi zum nächsten Schritt"), Tr.step and G:StepText(Tr.step, true) or "" end)
    f.dist = f:CreateFontString(nil, "OVERLAY", "GTFont_GameFontHighlightSmall")
    f.dist:SetPoint("RIGHT", f.arrow, "LEFT", -4, 0)
    -- Zahnrad nur beim Drueberfahren; Rechtsklick -> Menue (Quest-Seite, Einstellungen, Aussehen) – 22.11.2026
    if ONE.WindowLook and ONE.WindowLook.Attach then
        ONE.WindowLook:Attach(f, gear, {def = Tr.LOOK, frameClick = true, title = "Quest-Führung", category = "leveling",
            settings = {"lev.trackerBare", "lev.replaceBlizzard", "lev.autoNavi", "lev.autoQuest", "lev.autoQuestAll", "lev.escortMark",
                "lev.dungeonView", "lev.dungeonPopup", "lev.recFirst", "lev.journal", "lev.tracker"}, menu = function()
            return {
                {text = "Quest-Seite öffnen", func = function() if ONE.UI then ONE.UI:Show() ONE.UI:OpenLink("leveling") end end},
                {text = "Einstellungen der Quest-Führung", func = function() lev.Settings:Toggle() end},
            }
        end})
    else
        f:SetScript("OnMouseUp", function(_, button)
            if button == "RightButton" and ONE.UI then ONE.UI:Show() ONE.UI:OpenLink("leveling") end
        end)
    end
    f:SetScript("OnEnter", function(self)
        Tr:Frame(true)
        if GameTooltip then
            GameTooltip:SetOwner(self, "ANCHOR_LEFT")
            GameTooltip:AddLine(T("Guild Trip: Quest-Führung"), 1, .82, 0)
            GameTooltip:AddLine(T("Ziehen = verschieben, Rechtsklick = Menü (Quest-Seite, Einstellungen, Aussehen), Pfeil = Navi."), 1, 1, 1, true)
            GameTooltip:Show()
        end
    end)
    f:SetScript("OnLeave", function() Tr:Frame(false) if GameTooltip then GameTooltip:Hide() end end)
    f:Hide()
    self.frame = f
    self:Place()
    local acc = 0
    f:SetScript("OnUpdate", function(_, dt)
        acc = acc + (dt or 0)
        if acc < 2 then return end
        acc = 0
        Tr:Distance()
    end)
    return f
end

-- Lage: eigene (verschoben) > Platz der WoW-Questliste > unter der Minimap
function Tr:Place()
    local f = self.frame
    if not f then return end
    f:ClearAllPoints()
    local pos = G:DB().trackerPos
    local scale = (f.GetScale and f:GetScale()) or 1
    if type(pos) == "table" and pos.left then
        -- linke obere Ecke in Bildschirm-Einheiten (unabhaengig von der Schriftgroesse)
        f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", pos.left / scale, pos.top / scale)
    elseif type(pos) == "table" and pos.right then
        f:SetPoint("TOPRIGHT", UIParent, "BOTTOMLEFT", pos.right / scale, pos.top / scale)
    elseif type(pos) == "table" and pos[1] then
        f:SetPoint(pos[1], UIParent, pos[2] or pos[1], pos[3] or 0, pos[4] or 0)
    elseif MinimapCluster then
        f:SetPoint("TOPRIGHT", MinimapCluster, "BOTTOMRIGHT", -10, -10)
    else
        f:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -20, -240)
    end
end

-- Lage merken: linke obere Ecke (bleibt beim Groesserziehen und bei anderer Schriftgroesse stehen)
function Tr:SavePos()
    local f = self.frame
    if not (f and f.GetRight) then return end
    local l, t = f:GetLeft(), f:GetTop()
    if not (l and t) then return end
    local scale = f:GetScale() or 1
    G:DB().trackerPos = {left = l * scale, top = t * scale}
    -- Quest-Gegenstand-Knoepfe mitnehmen
    if self.itemList and self.PlaceItems then self:PlaceItems(self.itemList) end
end

-- Schriftgroesse (ganzer Kasten wird skaliert, die Lage bleibt)
function Tr:SetScale(scale)
    local db = G:DB()
    scale = math.max(Tr.MIN_SCALE, math.min(Tr.MAX_SCALE, math.floor(scale * 20 + .5) / 20))
    if self.frame then self:SavePos() end
    db.trackerScale = scale
    if self.frame then self.frame:SetScale(scale) self:Place() end
    return scale
end

-- Zeile aus dem Vorrat (Schrift, Einrueckung, Farbe)
function Tr:Line(i)
    local fs = self.lines[i]
    if not fs then
        fs = self.frame:CreateFontString(nil, "OVERLAY", "GTFont_GameFontHighlightSmall")
        fs:SetJustifyH("LEFT")
        -- einzeilig, notfalls etwas enger; voller Text im Tooltip der Zeile (Tr:Hit)
        if ONE.Fit then ONE.Fit:Line(fs, false) end
        if fs.SetShadowOffset then fs:SetShadowOffset(1, -1) fs:SetShadowColor(0, 0, 0, 1) end
        self.lines[i] = fs
    end
    return fs
end

-- Ohne Rahmen liegt die Schrift direkt auf der Spielwelt. Scharfer schwarzer Rand aus 8 schwarzen Kopien,
-- je 1 Pixel versetzt (wie ein Aufkleber-Umriss): auf jedem Boden lesbar, ohne Hintergrund. Der eingebaute
-- OUTLINE wirkte bei kleiner Schrift verschwommen (Nutzer 19.11.2026)
Tr.STROKE = {{-1, 0}, {1, 0}, {0, 1}, {0, -1}, {-1, 1}, {1, 1}, {-1, -1}, {1, -1}}

-- Text fuer die schwarzen Kopien: Farbcodes raus, Symbole als schwarze Silhouette (gleiche Groesse)
function Tr.StrokeText(text)
    text = tostring(text or "")
    text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    -- Versatz des Symbols mitnehmen (Symbole 2 Pixel tiefer, Spieltest 08.12.2026), sonst sitzt der Umriss daneben
    text = text:gsub("|T([^:|]+):(%d+):(%d+)([^|]*)|t", function(path, h, w, rest)
        local ox, oy = rest:match("^:(%-?%d+):(%-?%d+)")
        return "|T" .. path .. ":" .. h .. ":" .. w .. ":" .. (ox or 0) .. ":" .. (oy or 0) .. ":64:64:0:64:0:64:0:0:0|t"
    end)
    return text
end

Tr.strokes = setmetatable({}, {__mode = "k"})
function Tr:Stroke(fs, on)
    local s = Tr.strokes[fs]
    on = on and fs.IsShown and fs:IsShown() and (fs.GetText and fs:GetText() or "") ~= ""
    if not on then
        if s then for _, c in ipairs(s) do c:Hide() end end
        return
    end
    if not s then
        s = {}
        for k in ipairs(Tr.STROKE) do
            local c = self.frame:CreateFontString(nil, "ARTWORK", "GTFont_GameFontHighlightSmall")
            if c.SetDrawLayer then c:SetDrawLayer("ARTWORK", 7) end
            if c.SetShadowOffset then c:SetShadowOffset(0, 0) end
            if c.SetMaxLines then c:SetMaxLines(1) end
            s[k] = c
        end
        Tr.strokes[fs] = s
    end
    local path, size, flags
    if fs.GetFont then path, size, flags = fs:GetFont() end
    local text = Tr.StrokeText(fs:GetText())
    local just = fs.GetJustifyH and fs:GetJustifyH() or "LEFT"
    for k, c in ipairs(s) do
        local o = Tr.STROKE[k]
        if path and c.SetFont then c:SetFont(path, size, flags) end
        c:SetJustifyH(just)
        c:ClearAllPoints()
        c:SetPoint("TOPLEFT", fs, "TOPLEFT", o[1], o[2])
        c:SetPoint("BOTTOMRIGHT", fs, "BOTTOMRIGHT", o[1], o[2])
        c:SetTextColor(0, 0, 0, 1)
        c:SetText(text)
        c:Show()
    end
end

-- alle Zeilen, Kopf und Entfernung: Rand nur ohne Rahmen
function Tr:StrokeAll()
    local f = self.frame
    if not f then return end
    local on = self:Bare()
    for _, fs in ipairs(self.lines or {}) do self:Stroke(fs, on) end
    for _, fs in ipairs(self.rights or {}) do self:Stroke(fs, on) end
    if f.head then self:Stroke(f.head, on) end
    if f.dist then self:Stroke(f.dist, on) end
end

-- Rahmen zeigen? (immer, ausser "nur Text" – dann nur beim Drueberfahren)
function Tr:Frame(hover)
    local f = self.frame
    if not f then return end
    if ONE.WindowLook then ONE.WindowLook.ApplyBg(Tr.LOOK, f.bg, f.border, hover) return end
    local show = not G:DB().trackerBare or hover
    f.bg:SetShown(show)
    for _, t in ipairs(f.border) do t:SetShown(show) end
end

-- Entfernung steht jetzt im JETZT-Block (alle 2 s neu); Kopf bleibt frei
function Tr:Distance()
    local f = self.frame
    if not (f and f:IsShown()) then return end
    f.dist:SetText("")
    local fs = self.etaLine and self.lines[self.etaLine]
    if fs and self.step then
        local eta = self:EtaText(self.stepPlan, self.step) or ""
        if self.etaNarrow then eta = self.etaNarrow .. (eta ~= "" and ("  ·  " .. eta) or "") end
        fs:SetText(eta)
    end
    self:StrokeAll()
end

-- leicht aufgehellter Hintergrund mit farbiger Kante links: JETZT gold, ALS NAECHSTES silbergrau
Tr.MAX_OFF = 5 -- so viele Quests unter NICHT IM PLAN, dann "(+n)"
Tr.BLOCK_COLOR = {now = {1, .82, 0}, next = {.75, .75, .75}}
function Tr:Blocks(list)
    local f = self.frame
    if not f.CreateTexture then return end
    if Tr.PresetDef().noBlocks then list = {} end
    self.blockTex = self.blockTex or {}
    for k, b in ipairs(list) do
        local t = self.blockTex[k]
        if not t then
            t = {bg = f:CreateTexture(nil, "BORDER"), bar = f:CreateTexture(nil, "ARTWORK")}
            t.bar:SetWidth(2)
            self.blockTex[k] = t
        end
        local c = Tr.BLOCK_COLOR[b.color] or Tr.BLOCK_COLOR.now
        -- Hintergrund neutral (Spieltest 06.12.2026: "die gelben Hintergruende"), Farbe nur an der Kante
        t.bg:SetColorTexture(1, 1, 1, b.color == "now" and .05 or .03)
        t.bar:SetColorTexture(c[1], c[2], c[3], b.color == "now" and .85 or .6)
        t.bg:ClearAllPoints()
        -- oben und unten gleich viel Luft (Spieltest 08.12.2026: Text klebte oben an der Kante, unten war doppelt so
        -- viel frei – die Zeilenhoehen lassen den Platz unter der Schrift): Rahmen etwas nach oben ruecken
        local lift = (b.rows or 2) > 1 and Tr.BLOCK_LIFT or 1
        t.bg:SetPoint("TOPLEFT", f, "TOPLEFT", 4, b.top + 2 + lift)
        t.bg:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT", -4, b.bottom - 1 + lift)
        t.bar:ClearAllPoints()
        t.bar:SetPoint("TOPLEFT", t.bg, "TOPLEFT", 0, 0)
        t.bar:SetPoint("BOTTOMLEFT", t.bg, "BOTTOMLEFT", 0, 0)
        t.bg:Show() t.bar:Show()
    end
    for k = #list + 1, #self.blockTex do self.blockTex[k].bg:Hide() self.blockTex[k].bar:Hide() end
end

function Tr:Enabled()
    local db = G:DB()
    return db.tracker and not (ONE.IsEnabled and not ONE:IsEnabled("leveling"))
end

-- Ziele einer Quest im Log: {"Raptor getötet: 3/8", …} (erledigte grau)
function Tr.Objectives(id)
    local out = {}
    local list = Try(C_QuestLog and C_QuestLog.GetQuestObjectives, id)
    for _, o in ipairs(type(list) == "table" and list or {}) do
        local text = o.text or ""
        if text == "" or text:match("^%s*:") then text = T("Ziel") .. ": " .. ("%d/%d"):format(o.numFulfilled or 0, o.numRequired or 0) end
        out[#out + 1] = {text = text, done = o.finished}
    end
    return out
end

-- Ziel aus dem Questlog aufteilen: Name links, Fortschritt rechts ("Glatter Felsen: 6/8" -> "Glatter Felsen", "6/8")
function Tr.SplitGoal(text)
    text = tostring(text or "")
    local name, n = text:match("^(.-):%s*(%d+%s*/%s*%d+)%s*$")
    if not name then n, name = text:match("^(%d+%s*/%s*%d+)%s+(.+)$") end
    if not name then name, n = text:match("^(.-):%s*(%d+%s*%%)%s*$") end
    if name and name ~= "" then return name, n end
    return text, nil
end

-- Zeilen fuer die Ziele einer Quest (Spieltest 06.12.2026: Fortschritt war zu klein und eingerueckt):
-- erledigte grau mit Haken
function Tr.GoalRows(id, kind, extra)
    local out = {}
    for _, o in ipairs(Tr.Objectives(id)) do
        local name, n = Tr.SplitGoal(o.text)
        local r = {kind = kind or "goal", block = "now"}
        if o.done then
            r.text = "|cff808080" .. name .. "|r"
            r.right = "|TInterface\\RaidFrame\\ReadyCheck-Ready:14:14|t"
        else
            r.text, r.right = name, n
        end
        for k, v in pairs(extra or {}) do r[k] = v end
        out[#out + 1] = r
    end
    return out
end

-- Gegenstandsname (kommt evtl. erst vom Server nach)
function Tr.ItemName(id)
    local name = (C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(id)) or (GetItemInfo and GetItemInfo(id))
    if not name and C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, id) end
    return name or ("#" .. id)
end

-- Inhalt als Zeilen {text, kind, right, nav, tip} – nach Quests aufgeteilt (Nutzer 17.11.2026):
--   JETZT          der eine Schritt, gross: Name, was/bei wem, Gebiet/Ort, Entfernung/Zeit
--   ALS NAECHSTES  die naechsten (hoechstens 3) Schritte, NPC rechts
--   (DEINE QUESTS entfallen 18.11.2026: alle Quests mit L im Spiel; Fortschritt der aktuellen unter JETZT)
-- Neue Forever-Gebiete ohne Questdaten (Nutzer 23.11.2026: "du darfst in diesen faellen gerne auf fehlende daten
-- hinweisen"). Karten-IDs: Zephras 2521, Flussauen 2548, Dunkelspeerinseln 2524, Shen'dralas 2652 – weder Questie
-- noch andere Quellen haben dort bisher Quests oder Questgeber.
Tr.NO_DATA = {[2521] = "zephras", [2548] = true, [2524] = true, [2652] = true}
function Tr.NoDataMap(mapID)
    local seen = 0
    while type(mapID) == "number" and seen < 6 do
        if Tr.NO_DATA[mapID] then return mapID end
        local ok, info = pcall(function() return C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(mapID) end)
        mapID = ok and type(info) == "table" and info.parentMapID or nil
        seen = seen + 1
    end
end
function Tr.NoDataHint(mapID, faction)
    local m = Tr.NoDataMap(mapID)
    if not m then return nil end
    if Tr.NO_DATA[m] == "zephras" then
        if faction == "Horde" then
            return T("Für Zephras hat Guild Trip noch keine Questdaten. Danach geht es mit dem Zeppelin nach Donnerfels weiter.")
        end
        return T("Für Zephras hat Guild Trip noch keine Questdaten. Danach geht es mit dem Luftschiff aufs Festland weiter.")
    end
    return T("Für dieses Gebiet hat Guild Trip noch keine Questdaten.")
end
function Tr.PlayerMap()
    local ok, m = pcall(function() return C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player") end)
    return ok and m or nil
end
function Tr:Rows(plan, budget)
    -- im Dungeon nur dessen Quests (Inside.lua, Nutzer 13.12.2026); die Fuehrung macht nach dem Verlassen weiter
    if lev.Inside then
        local ok, inside = pcall(lev.Inside.Rows, lev.Inside, Tr)
        if ok and inside then Tr.inside = true return inside, 0 end
    end
    Tr.inside = nil
    local db = G:DB()
    local rows = {}
    local s1 = plan.steps[1]
    -- UEBER ALLEM (Nutzer 18.11.2026): Gebiet · Quests im Plan · Zeit · Stufe beim Verlassen,
    -- darunter die naechste Stufe (stand frueher unten)
    local zone, sub = Tr.ZoneLine(plan)
    local preset = Tr.PresetDef()
    if zone and not preset.noZone then
        rows[#rows + 1] = {text = zone, kind = "zone"}
        if sub then rows[#rows + 1] = {text = sub, kind = "zoneSub"} end
        rows[#rows + 1] = {kind = "nxGap"}
    end
    -- Dungeon-Fokus (Nutzer 30.11.2026): Zeile oben, Klick beendet ihn; Pause (Rest erst ab Stufe X); Vorschlag nach
    -- dem Annehmen einer Vorquest (Klick: Fokus an, Rechtsklick: nicht mehr fragen)
    Tr.focusHigh = plan.focus and plan.focus.high or nil
    if plan.focus then
        rows[#rows + 1] = {text = Tr.Code("hint") .. T("Dungeon-Fokus: %s", plan.focus.name or "?") .. "|r  |cffaaaaaa" .. T("(Klick: beenden)") .. "|r",
            kind = "who", block = "ask", click = function() G:EndFocus() end,
            tip = T("Die Führung zeigt nur die Vorquests und Dungeon-Quests dieses Dungeons, alles andere wartet. Rot markiert: Quest liegt deutlich über deiner Stufe. Der Fokus endet von selbst, wenn alle Vorquests abgegeben und die Dungeon-Quests im Questlog sind. Klicken: jetzt beenden.")}
        rows[#rows + 1] = {kind = "nxGap"}
    elseif plan.focusPause then
        local fp = plan.focusPause
        rows[#rows + 1] = {text = Tr.Code("hint") .. T("Dungeon-Fokus %s: weiter ab Stufe %d", fp.name or "?", fp.level or 0) .. "|r",
            kind = "who", block = "ask", click = function() G:EndFocus() end,
            tip = T("Die übrigen Schritte gehen erst ab dieser Stufe – bis dahin führt dich die normale Quest-Führung. Klicken: Fokus beenden.")}
        rows[#rows + 1] = {kind = "nxGap"}
    end
    -- Frage zur sehr empfohlenen Reihe (Schlafsack): jetzt mit Vorrang oder weiter schnell leveln?
    local rq = G.RecQuestion and G:RecQuestion(plan)
    if rq then
        rows[#rows + 1] = {text = "|cffffd100" .. T("Sehr empfohlen: %s.", T(rq.reason)) .. "|r", kind = "who", block = "ask"}
        rows[#rows + 1] = {text = T("Questreihe jetzt erledigen oder weiter schnell leveln?"), kind = "who", block = "ask"}
        rows[#rows + 1] = {text = "|TInterface\\RaidFrame\\ReadyCheck-Ready:12:12|t " .. T("Jetzt erledigen (hat Vorrang)"), kind = "who", block = "ask",
            click = function() G:SetRecChoice(rq.key, "now") end, tip = T("Die Schritte der Reihe kommen zuerst. Ändern: Optionen › Leveln.")}
        rows[#rows + 1] = {text = "|TInterface\\RaidFrame\\ReadyCheck-Waiting:12:12|t " .. T("Später – weiter schnell leveln"), kind = "who", block = "ask",
            click = function() G:SetRecChoice(rq.key, "later") end, tip = T("Die Reihe läuft ohne Vorrang mit. Ändern: Optionen › Leveln.")}
        rows[#rows + 1] = {kind = "nxGap"}
    end
    local fok, fac = pcall(UnitFactionGroup, "player")
    local nd = Tr.NoDataHint(Tr.PlayerMap(), fok and fac or nil)
    if nd then
        rows[#rows + 1] = {text = Tr.Code("hint") .. nd .. "|r", kind = "who", block = "now",
            tip = T("Guild Trip zeigt hier Quests, sobald es Daten dafür gibt.")}
        rows[#rows + 1] = {kind = "nxGap"}
    end
    local bundle, bundleIdx, bundleLast = Tr.Bundle(plan)
    -- zusammengehoerige Quests als eine Gruppe (Nutzer 06.12.2026 "quests und dazugehoerige quests einfach
    -- buendeln"): ihre Schritte stehen in JETZT unter der Hauptquest, nicht noch einmal im Buendel/ALS NAECHSTES
    local group = Tr.Group(plan)
    Tr.groupActive = group ~= nil
    if group then
        local nb = {}
        for _, st in ipairs(bundle) do if not group.has[st] then nb[#nb + 1] = st end end
        bundle = nb
        for i in pairs(group.idx) do bundleIdx[i] = true end
    end
    if not s1 then
        -- kein Schritt: Hinweis statt eines leeren Kastens mit nur der Ueberschrift (Spieltest 26.11.2026)
        rows[#rows + 1] = {text = T("Gerade kein nächster Schritt."), kind = "now", block = "now",
            tip = T("Die Führung findet hier gerade nichts Passendes. Sie rechnet nach jeder Quest, jeder neuen Stufe und jedem Gebietswechsel neu – sofort mit /reload.")}
        local hz = plan.hub and plan.hub.zone and G.ZoneName(plan.hub.zone)
        if hz then rows[#rows + 1] = {text = T("Questgebiet: %s", hz), kind = "who", block = "now"} end
    end
    if s1 then
        -- grosser Block (Nutzer 18.11.2026): Name gross, darunter was/bei wem, wo, wie weit/wie lange
        -- Ueberschriften stehen ueber dem Rahmen, wie bei ALS NAECHSTES (Spieltest 08.12.2026)
        if not preset.noLabels then rows[#rows + 1] = {text = T("JETZT"), kind = "label"} end
        local multi = not group and s1.kind == "obj" and #(s1.actions or {}) > 1
        if multi then
            -- mehrere Quests an einem Ort (Nutzer 21.11.2026: ein Schritt = ein Ort). Nach Quest gruppiert
            -- (Nutzer 22.11.2026 "nicht uebersichtlich": Quest rechts wiederholt, Ziele abgeschnitten): je Quest
            -- der Name einmal in Questnamen-Farbe, darunter ihre Teilziele eingerueckt in voller Breite
            local tip = Tr.StepTip(plan, 1)
            for _, a in ipairs(s1.actions) do
                local nav = {step = s1, qid = a.id}
                local high = Tr.focusHigh and Tr.focusHigh[a.id] and (" |cffff4040" .. T("(zu hoch)") .. "|r") or ""
                rows[#rows + 1] = {text = Tr.Code("title") .. G.Title(a.id) .. "|r" .. high, kind = "obj2", nav = nav, block = "now", tip = tip}
                for _, r in ipairs(Tr.GoalRows(a.id, "obj", {nav = nav, tip = tip})) do rows[#rows + 1] = r end
            end
            if s1.levelUp then rows[#rows + 1] = {text = T("danach Stufe %d", s1.levelUp), kind = "who", block = "now"} end
        else
            -- Reihenfolge (Spieltest 06.12.2026 "Glatter Felsen 6/8 ziemlich klein", "sinnvolle Reihenfolge"):
            -- Name – was zu tun ist (Ziele mit Fortschritt rechts, in normaler Schrift) – wo/wie weit – Hinweise.
            -- Bei einer Ziel-Quest ersetzen die Ziele aus dem Questlog die Zeile "Ziel: …" (die kam aus den
            -- Questdaten und war oft englisch, z. B. "Smooth Boulder")
            if group then
                for _, r in ipairs(Tr.GroupRows(plan, group)) do rows[#rows + 1] = r end
            else
                rows[#rows + 1] = {text = Tr.NowTitle(s1), kind = "now", nav = {step = s1}, block = "now", tip = Tr.StepTip(plan, 1)}
            end
            local goals = {}
            if s1.kind == "obj" then
                for _, a in ipairs(s1.actions) do
                    for _, r in ipairs(Tr.GoalRows(a.id, "goal")) do goals[#goals + 1] = r end
                end
            end
            if not group then
                local who = Tr.NowWho(s1, #goals > 0)
                if who then rows[#rows + 1] = {text = who, kind = "who", block = "now"} end
            end
            for _, r in ipairs(goals) do rows[#rows + 1] = r end
        end
        local where = Tr.NowWhere(s1)
        if where then rows[#rows + 1] = {text = where, kind = "where", block = "now"} end
        rows[#rows + 1] = {text = Tr:EtaText(plan, s1) or "", kind = "eta", block = "now"}
        -- Quests in derselben Gegend, die direkt danach kommen (Nutzer 23.11.2026: "gemeinsam im Kasten", wie die
        -- erste Quest, nur ohne Weg und Zeit – die Zeit steht fuer alle zusammen oben)
        for _, st in ipairs(bundle) do
            local tip
            for i, x in ipairs(plan.steps) do if x == st then tip = Tr.StepTip(plan, i) break end end
            rows[#rows + 1] = {kind = "nxGap", block = "now"}
            rows[#rows + 1] = {text = Tr.NowTitle(st), kind = "now", nav = {step = st}, block = "now", tip = tip}
            local who, timer = Tr.WithTimer(Tr.NowWho(st), st)
            if who then rows[#rows + 1] = {text = who, kind = "who", block = "now"} end
            if timer then rows[#rows + 1] = {text = timer, kind = "who", block = "now"} end
            for _, a in ipairs(st.actions or {}) do
                for _, r in ipairs(Tr.GoalRows(a.id, "goal")) do rows[#rows + 1] = r end
            end
        end
        local warn = Tr.Warning(s1)
        if warn then rows[#rows + 1] = {text = warn, kind = "who", block = "now"} end
        -- Elite-Quests (Nutzer 24.11.2026): "Gruppe" und Knopf "Spaeter" – erstes Mal ans Ende der Runde, zweites Mal
        -- faellt sie aus dem Plan
        if plan.route and G.IsElite then
            local seen = {}
            for _, st in ipairs({s1, unpack(bundle)}) do
                for _, a in ipairs(st.actions or {}) do
                    if a.id and not seen[a.id] and a.kind ~= "turnin" and G.IsElite(a.id) then
                        seen[a.id] = true
                        local again = (G:LaterTable()[a.id] or 0) >= 1
                        rows[#rows + 1] = {text = "|cffff5a4a" .. T("GRUPPE") .. "|r " .. T("%s – keine Gruppe? Klick: später", G.Title(a.id)),
                            kind = "who", block = "now", click = function() G:LaterQuest(a.id) end,
                            tip = again and T("Schon einmal verschoben: noch ein Klick, dann fällt die Quest aus dem Plan.")
                                or T("Elite-Quest: allein schwer. Klick schiebt sie ans Ende der Runde; wird sie dann wieder nicht gemacht, fällt sie aus dem Plan.")}
                    end
                end
            end
        end
        -- HINWEISE (Spieltest 06.12.2026): alles, was nicht zum Schritt selbst gehoert, unter einer kleinen Luecke
        -- in eigener, ruhiger Schrift – im selben Block wie JETZT (vorher je Hinweis ein eigener gelber Kasten)
        local hintStart = #rows
        -- Begleitquest (Escort.lua, Nutzer 08.12.2026): bei wem bleiben; gescheitert = Klick bricht ab (mit Rueckfrage)
        if lev.Escort then
            local ok, hints = pcall(lev.Escort.Hints, lev.Escort)
            for _, h in ipairs(ok and hints or {}) do
                local id = h.id
                rows[#rows + 1] = h.failed and {text = "|cffff7f3f" .. h.text .. "|r", kind = "who", block = "now",
                    tip = T("Die Begleitung ist gescheitert. Quest abbrechen (mit Rückfrage) und beim Begleiter neu annehmen – er steht nach kurzer Zeit wieder am Anfang."),
                    click = function() G:AskAbandon({id}) end}
                    or {text = "|cffffd100" .. h.text .. "|r", kind = "who", block = "now",
                    tip = T("Begleitquest: Der Begleiter läuft selbst los – bleib in seiner Nähe und halte Gegner von ihm fern. Er trägt einen Stern über dem Kopf (Optionen › Leveln).")}
            end
        end
        -- Vorschlag Dungeon-Fokus (stand frueher ganz oben ueber JETZT und lenkte ab)
        if plan.focusOffer and not plan.focus and not plan.focusPause then
            local fo = plan.focusOffer
            rows[#rows + 1] = {text = Tr.Code("hint") .. T("Vorquest für %s – Fokus? (Klick)", fo.name or "?") .. "|r",
                kind = "who", block = "now", click = function() G:SetFocus(fo.key) end, menu = function() G:DismissFocusOffer() end,
                tip = T("Klicken: Die Führung zeigt nur noch die Vorquests und Dungeon-Quests dieses Dungeons, mit dem kürzesten Weg. Rechtsklick: nicht mehr fragen.")}
        end
        -- Abkuerzungen: Ruhestein benutzen/setzen, Geistheiler (Hearth.lua)
        if lev.Hearth then
            local ok, lines = pcall(lev.Hearth.Lines, lev.Hearth, plan)
            for _, l in ipairs(ok and lines or {}) do
                rows[#rows + 1] = {text = "|cffffd100" .. l .. "|r", kind = "who", block = "now"}
            end
        end
        -- Quests im Log, die nicht mehr lohnen (nur Hinweis, nie automatisch)
        local ab = plan.abandon or {}
        if #ab > 0 then
            local names = {}
            for i = 1, math.min(2, #ab) do names[#names + 1] = G.Title(ab[i].id) end
            local more = #ab > 2 and (" " .. T("(+%d)", #ab - 2)) or ""
            local abIDs = {}
            for _, o in ipairs(ab) do abIDs[#abIDs + 1] = o.id end
            rows[#rows + 1] = {text = Tr.Code("hint") .. T("Abbrechen lohnt: %s", table.concat(names, ", ")) .. more .. "|r", kind = "who", block = "now",
                tip = T("Bringt kaum noch etwas (grau, nur mit Gruppe oder sehr viel Aufwand). Klicken: abbrechen – mit Rückfrage, Guild Trip bricht nie von selbst ab."),
                click = function() G:AskAbandon(abIDs) end}
        end
        -- feste Route: neue Zauber beim Lehrer nur als Hinweis (kein Routen-Schritt), Klick = Navi zum Lehrer
        local th = plan.trainHint
        if th then
            local spot = th.spots and th.spots[1]
            rows[#rows + 1] = {text = Tr.Code("hint") .. T("Neue Zauber beim Lehrer (%d)", th.n) .. "|r", kind = "who", block = "now",
                tip = T("Kein Teil der Route – lerne sie, wenn du ohnehin in der Stadt bist. Klicken: Navi zum Lehrer."),
                click = spot and function()
                    local nav = ONE.modules and ONE.modules.nav
                    if nav and nav.PointTo then nav:PointTo(spot.name or T("Lehrer"), spot.mapID, spot.x, spot.y) end
                end or nil}
        end
        local vh = plan.vendorHint
        if vh then
            -- Taschen voll / fast voll / Haendler am Weg (Planer: kleinster Umweg zum naechsten Schritt, Nutzer 23.11.2026)
            local name = vh.name or "?"
            local text = vh.kind == "full" and T("Taschen voll – Händler: %s", name)
                or vh.kind == "way" and T("Händler am Weg: %s – Taschen leeren", name)
                or T("Taschen fast voll – Händler: %s", name)
            if (vh.detour or 0) >= 1 then text = text .. " " .. T("(+%d min)", math.floor(vh.detour + .5)) end
            rows[#rows + 1] = {text = Tr.Code("hint") .. text .. "|r", kind = "who", block = "now",
                tip = T("Verkaufen machst du selbst (oder der Plunder-Verkauf von Guild Trip). Klicken: Navi zum Händler."),
                click = function()
                    local nav = ONE.modules and ONE.modules.nav
                    if nav and nav.PointTo then nav:PointTo(vh.name or T("Händler"), vh.mapID, vh.x, vh.y) end
                end}
        end
        -- Dungeon-Quest oder Vorquest dorthin am Weg (Nutzer 23.11.2026): nur Hinweis, Klick = Navi zum Questgeber
        local dh = plan.dungeonHint
        if dh then
            local c = dh.dungeon and G.Catalog and G.Catalog(dh.dungeon)
            local text = c and c.name and T("Für %s am Weg: %s", c.name, G.Title(dh.id)) or T("Dungeon-Quest am Weg: %s", G.Title(dh.id))
            if (dh.more or 0) > 0 then text = text .. " " .. T("(+%d)", dh.more) end
            rows[#rows + 1] = {text = Tr.Code("hint") .. text .. "|r", kind = "who", block = "now",
                tip = T("Nicht in der Route – Dungeons planst du selbst (Dungeon-Seite). Liegt hier am Weg, falls du später hingehst. Klicken: Navi zum Questgeber."),
                click = function()
                    local nav = ONE.modules and ONE.modules.nav
                    if nav and nav.PointTo then nav:PointTo(G.Title(dh.id), dh.mapID, dh.x, dh.y) end
                end}
        end
        -- bessere Ausruestung aus einer Quest ausserhalb der Route (Nutzer 22.11.2026), Klick = Navi zum Questgeber
        local gh = plan.gearHint
        if gh and gh[1] then
            local h = gh[1]
            local more = #gh > 1 and (" " .. T("(+%d)", #gh - 1)) or ""
            local tip = {T("Nicht in deiner Route – lohnt sich, wenn du in der Nähe bist. In Klammern: wie weit der Questgeber weg ist. Klicken: Navi zum Questgeber.")}
            for _, x in ipairs(gh) do
                local at = Tr.GearWhere(x)
                tip[#tip + 1] = "• " .. T("%s: %s – %s", T(x.slot and x.slot.name or "?"), Tr.ItemName(x.item.id),
                    lev.Way and lev.Way.SourceText(x.src, true) or "") .. " (" .. (x.plus >= 100 and T("neu") or ("+" .. x.plus .. " %")) .. ")"
                    .. (at and (" – " .. at) or "")
            end
            -- wie weit? (Spielbild 06.12.2026: "woran erkenne ich, dass ich in der Naehe bin?") – vorn, damit es beim
            -- Abschneiden der Zeile bleibt
            local where = Tr.GearWhere(h)
            local label = where and T("Besser für dich (%s): %s", where, Tr.ItemName(h.item.id)) or T("Besser für dich: %s", Tr.ItemName(h.item.id))
            rows[#rows + 1] = {text = Tr.Code("hint") .. label .. more .. "|r", kind = "who", block = "now",
                tip = table.concat(tip, "\n"),
                click = function() if lev.Way then lev.Way:Get(h.src, h.item.id) end end}
        end
        if #rows > hintStart then
            for i = hintStart + 1, #rows do rows[i].kind = "hint" end
            table.insert(rows, hintStart + 1, {kind = "nxGap", block = "now"})
        end
    end
    -- ALS NAECHSTES (Nutzer 18.11.2026, statt "Noch annehmen"): die naechsten hoechstens MAX_NEXT
    -- Schritte der Fuehrung, wie sie kommen – aktualisiert sich mit dem Plan.
    local nexts = {}
    local nextIdx = {}
    for i = 2, #plan.steps do
        if #nexts >= (preset.maxNext or Tr.MAX_NEXT) then break end
        if not bundleIdx[i] then
            local st, prev = plan.steps[i], nexts[#nexts]
            if prev and Tr.SameNpc(prev, st) and nextIdx[#nexts] and i - nextIdx[#nexts] > 1 then
                -- zwei Besuche beim selben Questgeber direkt hintereinander (was dazwischen lag, steht im
                -- JETZT-Buendel): eine Zeile mit allen Quests (Nutzer 23.11.2026)
                local merged = setmetatable({actions = {}}, {__index = prev})
                for _, a in ipairs(prev.actions or {}) do merged.actions[#merged.actions + 1] = a end
                for _, a in ipairs(st.actions or {}) do merged.actions[#merged.actions + 1] = a end
                nexts[#nexts] = merged
                nextIdx[#nexts] = i
            else
                nexts[#nexts + 1] = st
                nextIdx[#nexts] = i
            end
        end
    end
    -- ALS NAECHSTES: so viele, wie in die Hoehe passen (mindestens einer); je Schritt ein kleiner Block
    -- wie JETZT (Name, was/bei wem, Ort · Zeit), blau statt gold (Nutzer 18.11.2026)
    -- NICHT IM PLAN (Nutzer 23.11.2026: "ganz runter als separate Spalte"): eigener Abschnitt unten, je
    -- angenommener Quest ausserhalb der Route eine Zeile. Klick = Abstecher (mit Rueckfrage), Rechtsklick = Menue
    local offRows = {}
    local off = (s1 and preset.maxNext ~= 0) and plan.offRoute or {}
    if #off > 0 then
        offRows[1] = {kind = "gap"}
        if not preset.noLabels then offRows[2] = {text = T("NICHT IM PLAN"), kind = "label"} end
        local tip = T("Gehört nicht zur Route – du kannst sie nebenbei machen. Klick: Abstecher dorthin (mit Rückfrage), danach führt der Pfeil zurück zum Plan. Rechtsklick: Menü (Navi oder abbrechen, beides mit Rückfrage).")
        for i, o in ipairs(off) do
            if i > Tr.MAX_OFF and #off > Tr.MAX_OFF + 1 then
                offRows[#offRows + 1] = {text = Tr.Code("hint") .. T("(+%d)", #off - Tr.MAX_OFF) .. "|r", kind = "nxWho", block = "off", blockColor = "next", tip = tip}
                break
            end
            local id = o.id
            offRows[#offRows + 1] = {text = Tr.Code("hint") .. G.Title(id) .. "|r", kind = "nxWho", block = "off", blockColor = "next", off = id,
                tip = tip, click = function() Tr:AskDetour(id) end, menu = function(owner) Tr:OffMenu(owner, {id}) end}
        end
    end
    -- SPAETER (Stuetzpunkt-Fuehrung 26.11.2026): Quests im Log, die mit Absicht warten – zu hoch oder Ziel in einem
    -- anderen Gebiet. Eine Zeile, Gruende im Mouseover (kein Abbrechen-Vorschlag: sie kommen von selbst dran)
    -- (Dungeon-Fokus: alles andere bleibt ausgeblendet – auch die wartenden Quests)
    local wait = (preset.maxNext ~= 0 and not plan.focus) and plan.waiting or {}
    if #wait > 0 then
        if #offRows == 0 then offRows[1] = {kind = "gap"} end
        local lines = {T("Angenommen, kommt später dran:")}
        for i, w in ipairs(wait) do
            if i > 12 then lines[#lines + 1] = T("(+%d)", #wait - 12) break end
            lines[#lines + 1] = G.Title(w.id) .. " – " .. Tr.WaitText(w, plan)
        end
        offRows[#offRows + 1] = {text = Tr.Code("hint") .. (#wait == 1 and T("Später: 1 Quest") or T("Später: %d Quests", #wait)) .. "|r",
            kind = "nxWho", block = "off", blockColor = "next", tip = table.concat(lines, "\n")}
    end
    local used = 0
    for _, r in ipairs(offRows) do used = used + Tr.St(r.kind)[5] end
    for _, r in ipairs(rows) do used = used + Tr.St(r.kind)[5] end
    local nl = preset.nextLines
    local per = Tr.St("nxTitle")[5] + ((not nl or nl.nxWho) and Tr.St("nxWho")[5] or 0)
        + ((not nl or nl.nxWhere) and Tr.St("nxWhere")[5] or 0) + Tr.St("nxGap")[5]
    local fit = #nexts
    if budget then
        local head = Tr.St("gap")[5] + (preset.noLabels and 0 or Tr.St("label")[5])
        fit = math.max(1, math.floor((budget - used - head) / per))
    end
    fit = math.min(fit, #nexts)
    if fit > 0 then
        local ins = {{kind = "gap"}}
        if not preset.noLabels then ins[2] = {text = T("ALS NÄCHSTES"), kind = "label"} end
        for k = 1, fit do
            local st = nexts[k]
            local id = "next" .. k
            if k > 1 then ins[#ins + 1] = {kind = "nxGap"} end
            ins[#ins + 1] = {text = Tr.NowTitle(st), kind = "nxTitle", nav = {step = st}, block = id, blockColor = "next", tip = Tr.StepTip(plan, nextIdx[k])}
            -- Zeitlimit immer zeigen (auch wenn "bei wem" in dieser Ansicht aus ist)
            local who = Tr.NowWho(st)
            if not (not nl or nl.nxWho) then who = nil end
            local line, timer = Tr.WithTimer(who, st)
            line = line or timer
            if line then ins[#ins + 1] = {text = line, kind = "nxWho", block = id, blockColor = "next"} end
            local where = Tr.NextWhere(st)
            if where and (not nl or nl.nxWhere) then ins[#ins + 1] = {text = where, kind = "nxWhere", block = id, blockColor = "next"} end
        end
        for _, r in ipairs(ins) do rows[#rows + 1] = r end
    end
    for _, r in ipairs(offRows) do rows[#rows + 1] = r end
    return rows, fit
end

-- Erklaerung nur im Mouseover (Nutzer 20.11.2026: "Kasten nur der naechste Schritt, Erklaerung im Mouseover"):
-- in welcher Runde (Schleife um einen Stuetzpunkt) der Schritt steht, was in der Runde noch kommt, wo abgegeben wird
function Tr.StepTip(plan, i)
    local step = plan and plan.steps[i]
    if not step then return nil end
    local lines = {}
    if step.kind == "grind" and step.hub then
        lines[#lines + 1] = T("Mit Stufe %d gibt es hier neue Quests – kurz Monster hauen spart den Weg hierher zurück.", step.lvl or 0)
    elseif step.kind == "grind" then
        lines[#lines + 1] = T("Die nächsten lohnenden Quests brauchen Stufe %d.", step.lvl or 0)
    elseif step.kind == "vendor" then
        lines[#lines + 1] = (step.free or 1) <= 0
            and T("Taschen voll – erst verkaufen, dann nimmst du die Beute der nächsten Gegner mit. Verkaufen machst du selbst (oder der Plunder-Verkauf von Guild Trip).")
            or T("Taschen fast voll – der Händler liegt am Weg. Verkaufen machst du selbst (oder der Plunder-Verkauf von Guild Trip).")
    end
    if step.onWay then
        lines[#lines + 1] = T("Liegt am Weg – jetzt mitnehmen spart später den Rückweg.")
    end
    local hub = plan.hub
    if hub and hub.zone then
        local at = hub.at and Tr.NearName(hub.at[1], hub.at[2], hub.at[3])
        local zn = G.ZoneName(hub.zone)
        lines[#lines + 1] = at and T("Stützpunkt: %s (%s)", at, zn) or T("Gebiet: %s", zn)
        local normal = (lev.Hubs and lev.Hubs.AHEAD) or 2
        if (hub.ahead or normal) > normal then
            lines[#lines + 1] = T("Hier gibt es gerade nichts bis %d Stufen über dir – ausnahmsweise bis %d Stufen drüber.", normal, hub.ahead)
        end
    end
    local loop = step.loop
    if loop and loop > 0 then
        local objs, turnins, last = 0, 0, nil
        for k = i, #plan.steps do
            local st = plan.steps[k]
            if st.loop ~= loop and st.kind ~= "travel" then break end
            if st.kind == "obj" then objs = objs + math.max(1, #(st.actions or {})) end
            for _, a in ipairs(st.actions or {}) do if a.kind == "turnin" then turnins = turnins + 1 last = st end end
        end
        local where = last and last.mapID and last.x and Tr.NearName(last.mapID, last.x, last.y)
        local text
        if objs > 0 and turnins > 0 then
            text = where and T("Runde %d: noch %d Ziele, dann %d Abgaben bei %s.", loop, objs, turnins, where)
                or T("Runde %d: noch %d Ziele, dann %d Abgaben.", loop, objs, turnins)
        elseif turnins > 0 then
            text = T("Runde %d: noch %d Abgaben, dann geht es weiter.", loop, turnins)
        elseif objs > 0 then
            text = T("Runde %d: noch %d Ziele.", loop, objs)
        end
        if text then lines[#lines + 1] = text end
    end
    if #lines == 0 then return nil end
    return table.concat(lines, "\n")
end

-- ===== JETZT-Block =====
-- Zeile 1: nur Questname(n), gross
-- Sehr empfohlene Reihen: Gefahr auf dem Weg (umkaempft, Gebiet der anderen Fraktion, hohe Gegner)
function Tr.Warning(step)
    local P = lev.Planner
    if not (P and P.RecHint) then return nil end
    local faction = UnitFactionGroup and UnitFactionGroup("player")
    for _, a in ipairs(step.actions or {}) do
        local h = P.RecHint(a.id, faction)
        if h then return "|cffff9a2e" .. T("Achtung: %s", T(h)) .. "|r" end
    end
end

-- mehrere Abgaben/Annahmen beim selben NPC: "Abgeben bei X", die Quests in Zeile 2 (Nutzer 21.11.2026)
function Tr.AtNPC(step)
    if not (step.kind == "accept" or step.kind == "turnin") or #(step.actions or {}) < 2 then return nil end
    local who = G.NodeName(step.nr)
    if not who then return nil end
    local acc, tin = false, false
    for _, a in ipairs(step.actions) do
        if a.kind == "accept" then acc = true elseif a.kind == "turnin" then tin = true end
    end
    -- Name zuerst (Spieltest 22.11.2026: am Ende abgeschnitten, die Questgeber-Farbe war nicht zu sehen)
    who = Tr.Giver(who)
    if acc and tin then return G.ICON.turnin .. " " .. T("%s: abgeben + annehmen", who) end
    if tin then return G.ICON.turnin .. " " .. T("%s: abgeben", who) end
    return G.ICON.accept .. " " .. T("%s: annehmen", who)
end
-- ===== Gruppe zusammengehoeriger Quests (Nutzer 06.12.2026) =====
-- Hauptquest mit Zwischenquests (Feld 18: deren Belohnung ist ein Gegenstands-Ziel, z. B. "Heilmittel benoetigt" und
-- "Suche nach dem Gegengift"): steht ein Schritt davon oben, zeigt JETZT die Hauptquest als Ueberschrift (mit
-- Zeitlimit), darunter alle Schritte der Gruppe der Reihe nach; erledigte Zwischenquests grau mit Haken.
Tr.GROUP_MAX = 4
local helperOf
local function HelperParents()
    if helperOf then return helperOf end
    helperOf = {}
    local Q = rawget(_G, "GuildTripQuestDB")
    for id, e in pairs(Q and Q.q or {}) do
        if type(e[18]) == "table" then
            for _, h in ipairs(e[18]) do helperOf[h] = helperOf[h] or {} table.insert(helperOf[h], id) end
        end
    end
    return helperOf
end
local function TurnedIn(id)
    if G.TurnedIn and G.TurnedIn(id) then return true end
    local QL = rawget(_G, "C_QuestLog")
    if QL and type(QL.IsQuestFlaggedCompleted) == "function" then
        local ok, v = pcall(QL.IsQuestFlaggedCompleted, id)
        return ok and v == true
    end
    return false
end
-- {parent, helpers = {…}, ids = {[id] = true}, idx = {[Schritt-Nr] = true}, list = {Schritte}, has = {[Schritt] = true}}
function Tr.Group(plan)
    local steps = plan and plan.steps or {}
    local s1 = steps[1]
    if not (s1 and (s1.kind == "accept" or s1.kind == "obj" or s1.kind == "turnin")) then return nil end
    local Q = rawget(_G, "GuildTripQuestDB")
    if not (Q and Q.q) then return nil end
    local parents = HelperParents()
    local parent
    for _, a in ipairs(s1.actions or {}) do
        local e = a.id and Q.q[a.id]
        if e and type(e[18]) == "table" then parent = a.id break end
        if a.id and parents[a.id] then
            -- Hauptquest, die im Plan vorkommt
            for _, pid in ipairs(parents[a.id]) do
                for _, st in ipairs(steps) do
                    for _, b in ipairs(st.actions or {}) do if b.id == pid then parent = pid end end
                end
                if parent then break end
            end
            if parent then break end
        end
    end
    if not parent then return nil end
    local g = {parent = parent, helpers = {}, ids = {[parent] = true}, idx = {}, list = {}, has = {}}
    for _, h in ipairs(Q.q[parent][18]) do g.helpers[#g.helpers + 1] = h g.ids[h] = true end
    for i, st in ipairs(steps) do
        if #g.list >= Tr.GROUP_MAX then break end
        for _, a in ipairs(st.actions or {}) do
            if a.id and g.ids[a.id] then
                g.idx[i], g.has[st] = true, true
                g.list[#g.list + 1] = st
                break
            end
        end
    end
    -- nur sinnvoll, wenn ausser der Hauptquest noch etwas dazugehoert (offen im Plan oder schon erledigt)
    local other = false
    for _, h in ipairs(g.helpers) do
        if TurnedIn(h) then other = true end
        for _, st in ipairs(g.list) do for _, a in ipairs(st.actions or {}) do if a.id == h then other = true end end end
    end
    if not other then return nil end
    return g
end
-- nur die Teile eines Schritts, die zur Gruppe gehoeren (am selben NPC kann mehr passieren – das steht weiter im Plan)
local function Part(st, ids)
    local p = setmetatable({actions = {}}, {__index = st})
    for _, a in ipairs(st.actions or {}) do if a.id and ids[a.id] then p.actions[#p.actions + 1] = a end end
    return p
end
function Tr.GroupRows(plan, g)
    local rows = {}
    local tip = Tr.StepTip(plan, 1)
    rows[#rows + 1] = {text = Tr.Code("title") .. G.LevelTitle(g.parent) .. "|r", kind = "now", nav = {step = plan.steps[1]},
        block = "now", tip = tip}
    local timers = G.QuestTimers and G.QuestTimers() or {}
    local timer = Tr.TimerText({actions = {{id = g.parent}}}, timers)
    if timer then rows[#rows + 1] = {text = timer, kind = "who", block = "now"} end
    local n = 0
    for _, h in ipairs(g.helpers) do
        local inPlan = false
        for _, st in ipairs(g.list) do for _, a in ipairs(st.actions or {}) do if a.id == h then inPlan = true end end end
        if not inPlan and TurnedIn(h) then
            n = n + 1
            rows[#rows + 1] = {text = "|cff808080" .. n .. ". |TInterface\\RaidFrame\\ReadyCheck-Ready:12:12|t " .. G.Title(h) .. "|r",
                kind = "obj", block = "now"}
        end
    end
    for k, st in ipairs(g.list) do
        n = n + 1
        local p = Part(st, g.ids)
        local names = {}
        for _, a in ipairs(p.actions) do names[#names + 1] = G.Title(a.id) end
        local who = Tr.NowWhoBase(p)
        if k == 1 then
            rows[#rows + 1] = {text = n .. ". " .. Tr.Code("title") .. table.concat(names, " · ") .. "|r", kind = "obj2",
                nav = {step = st}, block = "now", tip = tip}
            if who then rows[#rows + 1] = {text = who, kind = "who", block = "now"} end
        else
            local i
            for x, y in ipairs(plan.steps) do if y == st then i = x break end end
            local plain = (who or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
            rows[#rows + 1] = {text = "|cff9a9a9a" .. n .. ". " .. table.concat(names, " · ") .. (plain ~= "" and (" – " .. plain) or "") .. "|r",
                kind = "obj", nav = {step = st}, block = "now", tip = i and Tr.StepTip(plan, i) or nil}
        end
    end
    return rows
end

function Tr.NowTitle(step)
    if step.kind == "travel" or step.kind == "dungeon" or #(step.actions or {}) == 0 then return G:StepText(step, false, true) end
    local at = Tr.AtNPC(step)
    if at then return at end
    local icon, names = nil, {}
    for _, a in ipairs(step.actions or {}) do
        icon = icon or G.ICON[a.kind] or G.ICON.obj
        local name = G.LevelTitle(a.id)
        -- Dungeon-Fokus: zu hohe Vorquest deutlich markiert (bleibt trotzdem drin)
        if Tr.focusHigh and Tr.focusHigh[a.id] then name = name .. " |cffff4040" .. T("(zu hoch)") .. "|r" end
        names[#names + 1] = name
    end
    return (icon and (icon .. " ") or "") .. table.concat(names, "  ·  ")
end

-- Start durch einen Gegenstand an festen Stellen (Questdaten Feld 16 = Gegenstand, Geber = die Fundstellen)
function Tr.PickupStart(id)
    local Q = rawget(_G, "GuildTripQuestDB")
    local e = Q and Q.q and Q.q[id]
    return e and e[16] and type(e[6]) == "table" and #e[6] > 0 or false
end
-- Zeile 2: was zu tun ist und bei wem ("annehmen bei Tonga Runetotem")
Tr.VERB = {accept = "annehmen", turnin = "abgeben", obj = "erledigen"}
-- zweite Zeile + Hinweis, wenn dieser Schritt den Aufstieg bringt (Nutzer 20.11.2026)
function Tr.NowWho(step, noBase)
    local who = not noBase and Tr.NowWhoBase(step) or nil
    -- Dungeonquest: warum sie im Log landet (Dungeon selbst ueber den Dungeon-Finder, Nutzer 20.11.2026)
    if step and step.dungeon then
        local c = G.Catalog and G.Catalog(step.dungeon)
        local d = T("Dungeonquest – %s", c and c.name or step.dungeon)
        who = who and (who .. " · " .. d) or d
    end
    if step and step.levelUp and step.kind ~= "grind" then
        local up = T("danach Stufe %d", step.levelUp)
        return who and (who .. " · " .. up) or up
    end
    return who
end
function Tr.NowWhoBase(step)
    if step.kind ~= "accept" and step.kind ~= "turnin" and step.kind ~= "obj" then return G:StepWho(step) end
    if Tr.AtNPC(step) then
        local names = {}
        -- Questnamen in ihrer eigenen Farbe (Nutzer 22.11.2026), Trenner in Textfarbe
        for _, a in ipairs(step.actions) do names[#names + 1] = Tr.Code("title") .. G.Title(a.id) .. "|r" end
        return table.concat(names, " · ")
    end
    local verbs, seen = {}, {}
    for _, a in ipairs(step.actions or {}) do
        local v = Tr.VERB[a.kind]
        if v and not seen[v] then seen[v] = true verbs[#verbs + 1] = T(v) end
    end
    local verb = table.concat(verbs, " + ")
    local who = G.NodeName(step.nr)
    -- Quest beginnt mit einem Gegenstand, der dort liegt (z. B. Chens leeres Faesschen im Brachland, Nutzer 22.11.2026):
    -- aufheben, dann im Rucksack anklicken
    if step.kind == "accept" and who and #(step.actions or {}) == 1 and Tr.PickupStart(step.actions[1].id) then
        return T("%s aufheben, im Rucksack anklicken", who)
    end
    if step.kind == "obj" then return who and T("Ziel: %s", who) or (verb ~= "" and verb or nil) end
    if not who then return verb ~= "" and verb or nil end
    return verb .. " " .. T("bei %s", Tr.Giver(who))
end

-- naechster bekannter Ortsname (Flugpunkt/Stadt) zu einem Kartenpunkt; WoW nennt Ortsnamen
-- nur fuer die eigene Stelle, darum "nahe …"
Tr.NEAR = 900   -- Yards
-- Grund, warum eine angenommene Quest wartet (Stuetzpunkt-Fuehrung)
function Tr.WaitText(w, plan)
    local Q = rawget(_G, "GuildTripQuestDB")
    local e = Q and Q.q and Q.q[w.id]
    if w.why == "high" and e then return T("ab Stufe %d", math.max(1, (e[1] or 0) - ((plan.hub and plan.hub.ahead) or 1))) end
    if w.why == "zone" then return T("Ziel in einem anderen Gebiet") end
    if w.why == "turnin" then return T("Abgabe in einem anderen Gebiet") end
    if w.why == "class" then return T("Klassenquest – machst du selbst") end
    if w.why == "dungeon" then return T("Dungeon-Quest – nicht in der Führung") end
    return T("nächste Runde")
end
function Tr.NearName(mapID, x, y)
    local nv = ONE.ns and ONE.ns.nav
    local tr, F = nv and nv.Travel, nv and nv.Flights
    if not (tr and tr.World and F and F.Nodes) then return nil end
    local c, wx, wy = tr.World(mapID, x, y)
    if not c then return nil end
    -- nur Orte im selben Gebiet (Spieltest 20.11.2026: Brachland-Ort als "nahe Brackenwall" – liegt in den
    -- Duestermarschen). Gebiet je Flugpunkt aus ONE_Leveling/FlightMasters.lua (7. Wert).
    local function SameZone(n)
        local zone, zd
        for _, f in ipairs(lev.FLIGHTMASTERS or {}) do
            if f[2] == c then
                local d = math.sqrt((f[3] - n.x) ^ 2 + (f[4] - n.y) ^ 2)
                if d < 80 and (not zd or d < zd) then zone, zd = f[7], d end
            end
        end
        return zone == nil or zone == mapID
    end
    local best, bd
    local ok, nodes = pcall(F.Nodes, F)
    for _, n in pairs(ok and nodes or {}) do
        if type(n) == "table" and n.continent == c and type(n.x) == "number" then
            local d = math.sqrt((n.x - wx) ^ 2 + (n.y - wy) ^ 2)
            if d <= Tr.NEAR and (not bd or d < bd) and SameZone(n) then best, bd = n, d end
        end
    end
    return best and tr.ShortName and tr.ShortName(best.name) or (best and best.name)
end

-- Zeile 3: Gebiet · nahe Ort (x, y)
function Tr.NowWhere(step)
    if not (step.mapID and step.x) then return nil end
    local zone = G.ZoneName(step.mapID)
    local function C(x, y) return ("(%d, %d)"):format(math.floor(x * 100 + .5), math.floor(y * 100 + .5)) end
    -- wandernder Questgeber (Spieltest 28.11.2026, Gann Stonespire): beide Enden seines Laufwegs statt nur Startpunkt
    local qdb = ONE.ns and ONE.ns.nav and ONE.ns.nav.QuestDB
    local walker = qdb and qdb.PatrolAt and qdb.PatrolAt(step.mapID, step.x, step.y)
    local m, x1, y1, x2, y2
    if walker then m, x1, y1, x2, y2 = qdb.PatrolEnds(walker) end
    if m == step.mapID then return zone .. "  ·  " .. T("unterwegs zwischen %s und %s", C(x1, y1), C(x2, y2)) end
    local near = Tr.NearName(step.mapID, step.x, step.y)
    return zone .. (near and ("  ·  " .. T("nahe %s", near)) or "") .. "  " .. C(step.x, step.y)
end

-- Kopfzeile: "BRACHLAND · 12 Quests · ca. 1 h 40 min · bis Stufe 17" + "nächste Stufe: 6 Abgaben · ~40 min"
local function Minutes(m)
    m = math.max(1, math.floor(m + .5))
    if m < 60 then return T("ca. %d min", m) end
    return T("ca. %d h %d min", math.floor(m / 60), m % 60)
end
function Tr.ZoneLine(plan)
    local s1 = plan.steps[1]
    local b = s1 and plan.blocks and s1.block and plan.blocks[s1.block]
    if not (b and b.mapID and b.first and b.last) then return nil end
    local ids, n = {}, 0
    for i = b.first, b.last do
        local st = plan.steps[i] or {}
        for _, a in ipairs(st.actions or {}) do if not ids[a.id] then ids[a.id] = true n = n + 1 end end
        for _, id in ipairs(st.kind == "dungeon" and st.ids or {}) do if not ids[id] then ids[id] = true n = n + 1 end end
    end
    local parts = {}
    local name = G.ZoneName(b.mapID) or ""
    if name ~= "" then parts[1] = name:upper() end
    parts[#parts + 1] = n == 1 and T("1 Quest") or T("%d Quests", n)
    parts[#parts + 1] = Minutes(b.minutes or 0)
    local max = (UnitXPMax and UnitXPMax("player")) or 0
    if plan.level and max > 0 then
        local out = lev.Planner.LevelAfter(plan.level, (UnitXP and UnitXP("player")) or 0, max, b.xp or 0)
        if out > plan.level then parts[#parts + 1] = T("bis Stufe %d", out) end
    end
    local sub
    local k, minutes = G:ToNextLevel()
    if k and k > 0 then
        sub = (k == 1 and T("nächste Stufe: 1 Abgabe") or T("nächste Stufe: %d Abgaben", k)) .. "  ·  ~" .. math.max(1, math.floor(minutes + .5)) .. " " .. T("min")
    end
    return table.concat(parts, "  ·  "), sub
end

-- ALS NAECHSTES, Zeile 3: nur Gebiet (· nahe Ort) – ohne Weg, Koordinaten und Zeit (Nutzer 18.11.2026)
function Tr.NextWhere(step)
    if not step.mapID then return nil end
    local near = step.x and Tr.NearName(step.mapID, step.x, step.y)
    return G.ZoneName(step.mapID) .. (near and ("  ·  " .. T("nahe %s", near)) or "")
end

-- Zeile 4: Entfernung · ca. Zeit (zu Fuss / reitend / mit Flug oder Schiff laut Plan)
-- Buendel (Nutzer 23.11.2026): Ziel-Schritte (toeten/sammeln) der naechsten Schritte in derselben Gegend (hoechstens
-- BUNDLE_YD vom ersten Ziel). Abgaben/Annahmen dazwischen in der Gegend bleiben unter ALS NAECHSTES und beenden das
-- Buendel nicht (Spieltest: "Vrangs Spiel" abgeben lag zwischen zwei Zielen). Reise, Monster hauen u. a. beenden es.
-- Rueckgabe: Liste der Schritte, Menge der Indizes, letzter Index
Tr.BUNDLE_YD, Tr.BUNDLE_MAX, Tr.BUNDLE_LOOK = 350, 4, 8
function Tr.Bundle(plan)
    local out, idx, last = {}, {}, 1
    local steps = plan and plan.steps or {}
    local s1 = steps[1]
    local p1 = s1 and s1.pos
    -- auch wenn gerade eine Abgabe/Annahme dran ist (Spieltest 23.11.2026: "dann sollte ich die direkt abgeben,
    -- seitdem ist nichts mehr gebuendelt")
    if not (s1 and p1 and (s1.kind == "obj" or s1.kind == "turnin" or s1.kind == "accept")) then return out, idx, last end
    local function Near(c, x, y) return c == p1[1] and (x - p1[2]) ^ 2 + (y - p1[3]) ^ 2 <= Tr.BUNDLE_YD * Tr.BUNDLE_YD end
    local seen = {}
    for _, a in ipairs(s1.actions or {}) do if a.id then seen[a.id] = true end end
    local accepted = {}
    for i = 2, math.min(#steps, 1 + Tr.BUNDLE_LOOK) do
        local st = steps[i]
        local p = st.pos
        for _, a in ipairs(st.actions or {}) do if a.kind == "accept" and a.id then accepted[a.id] = true end end
        if #out >= Tr.BUNDLE_MAX or st.via or not p or p[1] ~= p1[1]
            or not (st.kind == "obj" or st.kind == "turnin" or st.kind == "accept")
            or (p[2] - p1[2]) ^ 2 + (p[3] - p1[3]) ^ 2 > Tr.BUNDLE_YD * Tr.BUNDLE_YD then break end
        if st.kind == "obj" then
            -- nur Quests, die schon im Log sind: wird sie vorher im Plan erst angenommen, gehoert sie nicht in JETZT
            -- (Spieltest 23.11.2026: "Aerger im Tal" stand in JETZT, obwohl Walton sie erst noch vergibt)
            local again = false
            for _, a in ipairs(st.actions or {}) do if a.id and (seen[a.id] or accepted[a.id]) then again = true end end
            if not again then
                for _, a in ipairs(st.actions or {}) do if a.id then seen[a.id] = true end end
                out[#out + 1], idx[i], last = st, true, i
            end
        end
    end
    -- Quests im Log, die der Plan erst spaeter vorsieht, deren Gegner aber hier stehen (Spieltest 23.11.2026:
    -- "Raptorhoerner" – Raptoren genau hier, Plan erst kurz vor Ratschet): mit in JETZT; erledigt faellt der
    -- spaetere Schritt dann von selbst weg
    local acceptedBefore = {}
    for i = 2, #steps do
        if #out >= Tr.BUNDLE_MAX then break end
        local st = steps[i]
        if st.kind == "obj" and not idx[i] then
            local fresh = true
            for _, a in ipairs(st.actions or {}) do
                if not a.id or seen[a.id] or acceptedBefore[a.id] or not Tr.LevelOK(a.id) then fresh = false end
            end
            local near = fresh and st.pos and Near(st.pos[1], st.pos[2], st.pos[3])
            if fresh and not near then
                for _, q in ipairs(st.area or {}) do if Near(q[1], q[2], q[3]) then near = true break end end
            end
            if near then
                for _, a in ipairs(st.actions or {}) do seen[a.id] = true end
                out[#out + 1], idx[i] = st, true
            end
        end
        for _, a in ipairs(st.actions or {}) do if a.kind == "accept" and a.id then acceptedBefore[a.id] = true end end
    end
    return out, idx, last
end
-- Gegner nicht zu stark (wie der Planer: Queststufe hoechstens OBJ_AHEAD ueber der eigenen)
function Tr.LevelOK(id)
    local q = GuildTripQuestDB and GuildTripQuestDB.q and GuildTripQuestDB.q[id]
    local me = type(UnitLevel) == "function" and UnitLevel("player") or nil
    if not (q and type(q[1]) == "number" and type(me) == "number") then return true end
    local P = lev.Planner
    return q[1] <= me + (P and P.OBJ_AHEAD or 2)
end
-- gleicher Questgeber, beides nur Abgeben/Annehmen (kein Ziel, keine Reise dazwischen)
function Tr.SameNpc(a, b)
    if not (a and b and a.nr and a.nr == b.nr) or b.via then return false end
    local ok = {turnin = true, accept = true}
    return ok[a.kind] and ok[b.kind] and true or false
end
-- Zeile Entfernung/Zeit unter JETZT: mit Buendel eine Zeit fuer alle, sonst wie bisher (auch beim 2-s-Auffrischen)
function Tr:EtaText(plan, s1)
    local text
    if plan and plan.steps and plan.steps[1] == s1 then
        local bundle, idx, last = Tr.Bundle(plan)
        if #bundle > 0 then text = self:BundleEta(plan, s1, idx, last) end
    end
    text = text or self:NowEta(s1)
    local timer = not Tr.groupActive and Tr.TimerText(s1) or nil
    if timer then text = timer .. (text and text ~= "" and ("  ·  " .. text) or "") end
    return text
end
-- Zeitquest (23.11.2026): Restzeit vorn in der Zeile, unter 5 min rot – frisch aus dem Spiel bei jedem Auffrischen
-- Auch an Schritten einer Zwischenquest, auf die eine Zeitquest wartet (Feld 18, Spieltest 06.12.2026: "die zeiten
-- fuer die zeitkritische quest fehlen noch" – oben stand "Suche nach dem Gegengift", die Uhr laeuft fuer
-- "Heilmittel benoetigt"): dann mit dem Namen der Zeitquest.
function Tr.TimerText(step, timers)
    if not step then return nil end
    timers = timers or (G.QuestTimers and G.QuestTimers()) or {}
    if next(timers) == nil then return nil end
    local Q = rawget(_G, "GuildTripQuestDB")
    local left, via
    for _, a in ipairs(step.actions or {}) do
        local t = a.id and timers[a.id]
        if t and (not left or t < left) then left, via = t, nil end
        if a.id and not t and Q and Q.q then
            for tid, tl in pairs(timers) do
                local help = (Q.q[tid] or {})[18]
                for _, h in ipairs(type(help) == "table" and help or {}) do
                    if h == a.id and (not left or tl < left) then left, via = tl, tid end
                end
            end
        end
    end
    if not left then return nil end
    local m = math.floor(left / 60)
    local text
    if via then
        text = m >= 1 and T("Zeitlimit für %s: noch %d min", G.Title(via), m) or T("Zeitlimit für %s: noch %d s", G.Title(via), math.floor(left))
    else
        text = m >= 1 and T("Zeitlimit: noch %d min", m) or T("Zeitlimit: noch %d s", math.floor(left))
    end
    return (left < 300 and "|cffff3030" or "|cffffd100") .. text .. "|r"
end
-- Zeitlimit an eine Zeile haengen (Gebuendelte Schritte, ALS NAECHSTES): an "bei wem", sonst eigene Zeile
function Tr.WithTimer(who, step)
    local timer = Tr.TimerText(step)
    if not timer then return who, nil end
    if who then return who .. "  ·  " .. timer, nil end
    return nil, timer
end
-- Zeit fuer alle Quests im Buendel: Weg zum ersten Ziel + Wege dazwischen + Toeten/Sammeln (aus dem Plan)
function Tr:BundleEta(plan, s1, bundleIdx, last)
    local d = G:Distance(s1)
    local mounted = IsMounted and IsMounted()
    local min = d and d / (mounted and 11 or 7) / 60 or 0
    local P, info = lev.Planner, plan.info or {}
    local kill = P and P.KILL_SEC or 22
    local n = 0
    for k = 1, last or 1 do
        local st = plan.steps[k]
        if k > 1 then min = min + (st.walk or 0) end
        for _, a in ipairs(st.actions or {}) do
            local o = info[a.id]
            if a.kind == "obj" and (k == 1 or bundleIdx[k]) then n = n + 1 if o and o.work then min = min + o.work * kill / 60 end end
            if a.kind ~= "obj" then min = min + (P and P.TALK_MIN or 0) end
        end
    end
    -- spaeter geplante, hier mitgenommene Quests: nur ihre Zeit fuer Toeten/Sammeln
    for k in pairs(bundleIdx) do
        if k > (last or 1) then
            for _, a in ipairs(plan.steps[k].actions or {}) do
                local o = info[a.id]
                if a.kind == "obj" then n = n + 1 if o and o.work then min = min + o.work * kill / 60 end end
            end
        end
    end
    local parts = {}
    if d then parts[1] = math.floor(d + .5) .. " " .. T("m") end
    parts[#parts + 1] = T("ca. %d min für alle %d Quests", math.max(1, math.floor(min + .5)), n)
    return table.concat(parts, "  ·  ")
end
function Tr:NowEta(step)
    local d = G:Distance(step)
    local parts = {}
    if d then parts[#parts + 1] = math.floor(d + .5) .. " " .. T("m") end
    local via = step.via
    if via and via.kind == "hearth" and via.port and via.port ~= "hearth" then
        return T("ca. %d min mit %s", math.max(1, math.floor((step.walk or 0) + .5)), via.name or "?")
    end
    if via and via.kind == "hearth" then
        return T("ca. %d min mit Ruhestein", math.max(1, math.floor((step.walk or 0) + .5)))
    end
    if step.kind == "grind" and step.toXP then
        local now = type(UnitXP) == "function" and UnitXP("player") or nil
        local target = math.min(step.toXP, step.maxXP or step.toXP)
        if now then return T("noch %d EP", math.max(0, target - now)) end
    end
    if step.kind == "grind" then
        return T("ca. %d min", math.max(1, math.floor((step.work or 0) + .5)))
    end
    if via and via.kind == "flight" and step.walk then
        local S = ONE.ns and ONE.ns.nav and ONE.ns.nav.Travel and ONE.ns.nav.Travel.ShortName or function(n) return n end
        parts[#parts + 1] = T("ca. %d min mit Flug ab %s", math.max(1, math.floor(step.walk + .5)), S(via.from and via.from.name or "?"))
    elseif via and step.walk then
        parts[#parts + 1] = T("ca. %d min mit Schiff", math.max(1, math.floor(step.walk + .5)))
    elseif d then
        local mounted = IsMounted and IsMounted()
        local min = d / (mounted and 11 or 7) / 60
        parts[#parts + 1] = min < 1 and T("unter 1 min") or T(mounted and "ca. %d min reitend" or "ca. %d min zu Fuß", math.floor(min + .5))
    end
    if #parts == 0 then return nil end
    return table.concat(parts, "  ·  ")
end

-- Schrift, Farbe, Zeilenhoehe, Einrueckung – Farben wie in WoW selbst: Namen/Ueberschriften gold, Angaben
-- weiss/hellgrau. Lesbar auf hellem Boden ohne Rahmen durch den schwarzen Rand (Tr:Stroke), nicht durch
-- Sonderfarben (Nutzer 19.11.2026: keine Farbe passt zum Spiel)
Tr.STYLE = {
    now = {"GTFont_GameFontNormalLarge", 1, .82, 0, 21, 14},
    who = {"GTFont_GameFontHighlight", 1, 1, 1, 16, 14},
    where = {"GTFont_GameFontHighlightSmall", .85, .85, .85, 14, 14},
    eta = {"GTFont_GameFontHighlightSmall", .85, .85, .85, 15, 14},
    zone = {"GTFont_GameFontNormalSmall", 1, .82, 0, 14, 10},
    zoneSub = {"GTFont_GameFontHighlightSmall", .8, .8, .8, 13, 10},
    nxTitle = {"GTFont_GameFontHighlight", 1, .82, 0, 16, 14},
    nxWho = {"GTFont_GameFontHighlightSmall", .9, .9, .9, 13, 14},
    nxWhere = {"GTFont_GameFontHighlightSmall", .75, .75, .75, 14, 14},
    nxGap = {"GTFont_GameFontHighlightSmall", 0, 0, 0, 4, 10},
    obj = {"GTFont_GameFontHighlightSmall", .9, .9, .9, 14, 24},
    goal = {"GTFont_GameFontHighlight", 1, 1, 1, 17, 14},
    hint = {"GTFont_GameFontHighlightSmall", .62, .62, .62, 15, 14},
    obj2 = {"GTFont_GameFontHighlight", 1, 1, 1, 16, 14},
    next = {"GTFont_GameFontHighlightSmall", .9, .9, .9, 15, 10},
    label = {"GTFont_GameFontNormalSmall", 1, .82, 0, 15, 10},
    log = {"GTFont_GameFontHighlightSmall", .9, .9, .9, 15, 10},
    dim = {"GTFont_GameFontHighlightSmall", .6, .6, .6, 15, 10},
    foot = {"GTFont_GameFontDisableSmall", .6, .6, .6, 14, 10},
    gap = {"GTFont_GameFontHighlightSmall", 0, 0, 0, 6, 10},
}

-- Farbe je Zeilenart (Rollen in Tr.LOOK, frei waehlbar ueber das Zahnrad)
Tr.KIND_ROLE = {now = "title", nxTitle = "title", who = "text", nxWho = "text", obj = "text", goal = "text", hint = "hint", obj2 = "text", next = "text",
    log = "text", where = "place", nxWhere = "place", eta = "dist", zone = "head", label = "head", zoneSub = "hint", dim = "hint", foot = "hint"}
-- Schrift/Hoehe/Einrueckung einer Zeilenart: Vorlage ueberschreibt {Schrift, Hoehe, Einrueckung}
function Tr.St(kind)
    local base = Tr.STYLE[kind] or Tr.STYLE.next
    local o = Tr.PresetDef().style
    o = o and o[kind]
    if not o then return base end
    return {o[1], base[2], base[3], base[4], o[2], o[3]}
end

-- rechte Spalte (Fortschritt im Questlog)
function Tr:Right(i)
    self.rights = self.rights or {}
    local fs = self.rights[i]
    if not fs then
        fs = self.frame:CreateFontString(nil, "OVERLAY", "GTFont_GameFontHighlightSmall")
        fs:SetJustifyH("RIGHT")
        if fs.SetShadowOffset then fs:SetShadowOffset(1, -1) fs:SetShadowColor(0, 0, 0, 1) end
        self.rights[i] = fs
    end
    return fs
end

-- Klickflaeche je Zeile: Navi zur Quest/zum Schritt, Tooltip; Ziehen verschiebt weiter den Kasten
function Tr.NaviTo(nav)
    if not nav then return end
    if nav.step then return G:Navi(nav.step) end
    local nv = ONE.ns and ONE.ns.nav
    if nav.qid and nv and nv.Quests and nv.Quests.Navi then return nv.Quests:Navi({id = nav.qid, title = nav.title or G.Title(nav.qid)}) end
end

-- ===== Abstecher zu einer Quest ausserhalb des Plans (Nutzer 22.11.2026) =====
-- Pfeil zur Quest (offene Ziele, fertig: Abgabe); ist sie abgegeben oder abgebrochen, zurueck zum Plan.
-- Der Plan selbst bleibt unveraendert.
local function InLog(id)
    local QL = C_QuestLog
    if QL and type(QL.GetLogIndexForQuestID) == "function" then
        local ok, idx = pcall(QL.GetLogIndexForQuestID, id)
        return ok and type(idx) == "number" and idx > 0
    end
    return true
end
local function Complete(id)
    local QL = C_QuestLog
    if QL and type(QL.IsComplete) == "function" then local ok, v = pcall(QL.IsComplete, id) return ok and v == true end
    return false
end
function Tr:Detour(id)
    if not id then return false end
    local nv = ONE.ns and ONE.ns.nav
    if not (nv and nv.Quests and nv.Quests.Navi) then return false end
    local title = G.Title(id)
    local done = Complete(id)
    local ok = nv.Quests:Navi({id = id, title = title, complete = done})
    if ok then
        local A = nv.Arrow
        self.detour = {id = id, complete = done, label = A and A.target or title}
        ONE:Print(T("Abstecher: %s – danach führt der Pfeil zurück zum Plan.", title))
    end
    return ok
end
-- mit Rueckfrage (Nutzer 22.11.2026: "vor dem Abstecher auch eine Rueckfrage"); ohne Rueckfrage-Fenster direkt
function Tr:AskDetour(id)
    if not id then return false end
    if type(StaticPopupDialogs) ~= "table" or type(StaticPopup_Show) ~= "function" then return self:Detour(id) end
    StaticPopupDialogs.GUILDTRIP_DETOUR = {
        text = T("Abstecher zu „%s“?", G.Title(id)) .. "\n\n" .. T("Der Plan bleibt, wie er ist. Wenn du die Quest abgegeben hast, führt der Pfeil zurück zum Plan."),
        button1 = T("Ja"), button2 = T("Nein"),
        OnAccept = function() Tr:Detour(id) end,
        timeout = 0, whileDead = 1, hideOnEscape = 1, preferredIndex = 3,
    }
    ONE:ShowPopup("GUILDTRIP_DETOUR")
    return true
end
-- bei jedem Neuplanen: Abstecher weiterfuehren (fertig -> zur Abgabe) oder beenden (abgegeben -> zurueck zum Plan)
function Tr:CheckDetour(plan)
    local d = self.detour
    if not d then return end
    local nv = ONE.ns and ONE.ns.nav
    local A = nv and nv.Arrow
    -- Spieler hat inzwischen selbst ein anderes Ziel gewaehlt: Abstecher vergessen
    if A and A.active and A.target ~= d.label then self.detour = nil return end
    if not InLog(d.id) then
        self.detour = nil
        local s1 = plan and plan.steps and plan.steps[1]
        if s1 then
            G.autoKey = nil
            G:Navi(s1, true)
            ONE:Print(T("Abstecher erledigt – weiter mit dem Plan."))
        end
        return "back"
    end
    if not d.complete and Complete(d.id) then
        d.complete = true
        if nv.Quests and nv.Quests.Navi and nv.Quests:Navi({id = d.id, title = G.Title(d.id), complete = true}) then
            d.label = A and A.target or d.label
        end
        return "turnin"
    end
end
-- Rechtsklick-Menue: je Quest "Navi hierhin" und "Abbrechen …" (Abbrechen immer mit Rueckfrage)
function Tr:OffMenu(owner, ids)
    if type(MenuUtil) == "table" and type(MenuUtil.CreateContextMenu) == "function" then
        local ok = pcall(MenuUtil.CreateContextMenu, owner, function(_, root)
            if root.CreateTitle then root:CreateTitle(T("Nicht im Plan")) end
            for _, id in ipairs(ids) do
                local title = G.Title(id)
                root:CreateButton(T("Navi hierhin: %s", title), function() Tr:AskDetour(id) end)
                root:CreateButton(T("Abbrechen: %s …", title), function() G:AskAbandon({id}) end)
            end
        end)
        if ok then return true end
    end
    -- ohne Menue: wie bisher abbrechen mit Rueckfrage
    return G:AskAbandon(ids)
end

-- Quests einer Zeile (zum Abwaehlen)
function Tr.QuestIDs(nav)
    local out = {}
    if not nav then return out end
    -- Zeile einer einzelnen Quest (Teilziel bei mehreren Quests an einem Ort): nur diese
    if nav.qid then out[1] = nav.qid return out end
    for _, a in ipairs(nav.step and nav.step.actions or {}) do if a.id then out[#out + 1] = a.id end end
    return out
end

-- Questtext aus dem Questlog fuer den Tooltip (Nutzer 25.11.2026: "beim drueberfahren den kompletten text",
-- statt das Questlog zu oeffnen). Forever: GetQuestLogQuestText(index) liefert Beschreibung und Questziel ohne
-- Auswahl im Questlog. Nur fuer angenommene Quests – vorher gibt WoW den Text nicht heraus.
Tr.qtextCache = {}
-- Spieltest 29.11.2026 ("questbeschreibungen im kasten beim drueberhovern nicht mehr angezeigt"): Questlog-Platz auch
-- ueber C_QuestLog.GetInfo suchen, und liefert der Aufruf mit Platz nichts, wie pfQuest den Eintrag kurz auswaehlen,
-- Text lesen, alte Auswahl zurueck.
function Tr.LogIndex(id)
    local QL = rawget(_G, "C_QuestLog")
    if not QL then return nil end
    if type(QL.GetLogIndexForQuestID) == "function" then
        local ok, idx = pcall(QL.GetLogIndexForQuestID, id)
        if ok and type(idx) == "number" and idx > 0 then return idx end
    end
    if type(QL.GetNumQuestLogEntries) == "function" and type(QL.GetInfo) == "function" then
        local ok, n = pcall(QL.GetNumQuestLogEntries)
        for i = 1, ok and type(n) == "number" and n or 0 do
            local ok2, info = pcall(QL.GetInfo, i)
            if ok2 and type(info) == "table" and info.questID == id and not info.isHeader then return i end
        end
    end
    return nil
end
local function Clean(s) return type(s) == "string" and s:gsub("^%s+", ""):gsub("%s+$", "") or "" end
function Tr.QuestText(id)
    if type(id) ~= "number" then return nil end
    local c = Tr.qtextCache[id]
    if c then return c[1], c[2] end
    local get = rawget(_G, "GetQuestLogQuestText")
    if type(get) ~= "function" then return nil end
    local idx = Tr.LogIndex(id)
    if not idx then return nil end
    local ok, desc, obj = pcall(get, idx)
    desc, obj = ok and Clean(desc) or "", ok and Clean(obj) or ""
    if desc == "" and obj == "" then
        -- Rueckfall: Eintrag auswaehlen, Text der Auswahl lesen, vorige Auswahl wiederherstellen
        local QL = rawget(_G, "C_QuestLog")
        local sel, getSel = rawget(_G, "SelectQuestLogEntry"), rawget(_G, "GetQuestLogSelection")
        if QL and type(QL.SetSelectedQuest) == "function" and type(QL.GetSelectedQuest) == "function" then
            local okOld, old = pcall(QL.GetSelectedQuest)
            pcall(QL.SetSelectedQuest, id)
            local ok2, d2, o2 = pcall(get)
            if okOld and old then pcall(QL.SetSelectedQuest, old) end
            if ok2 then desc, obj = Clean(d2), Clean(o2) end
        elseif type(sel) == "function" then
            local okOld, old = pcall(getSel or function() return 0 end)
            pcall(sel, idx)
            local ok2, d2, o2 = pcall(get)
            pcall(sel, okOld and old or 0)
            if ok2 then desc, obj = Clean(d2), Clean(o2) end
        end
    end
    if desc == "" and obj == "" then return nil end
    Tr.qtextCache[id] = {desc, obj}
    return desc, obj
end
-- Zeilen, die eine Quest benennen (Titel), bekommen den Questtext in den Tooltip
Tr.QTEXT_KIND = {now = true, nxTitle = true, obj2 = true}
function Tr.TextQuests(r)
    if r.off then return {r.off} end
    if not Tr.QTEXT_KIND[r.kind] then return {} end
    return Tr.QuestIDs(r.nav)
end
function Tr.AddQuestText(tt, ids)
    local shown = 0
    for _, id in ipairs(ids or {}) do
        local desc, obj = Tr.QuestText(id)
        -- noch nicht angenommen: WoW gibt den Text erst danach heraus – Hinweis statt nichts
        if not desc and shown < 3 and not Tr.LogIndex(id) then
            shown = shown + 1
            tt:AddLine(" ")
            if #ids > 1 then tt:AddLine(G.Title(id), 1, .82, 0) end
            tt:AddLine(T("Questtext nach dem Annehmen"), .6, .6, .6)
        end
        if desc and shown < 3 then
            shown = shown + 1
            tt:AddLine(" ")
            if #ids > 1 then tt:AddLine(G.Title(id), 1, .82, 0) end
            if obj ~= "" then
                tt:AddLine(T("Questziel"), 1, .82, 0)
                tt:AddLine(obj, 1, 1, 1, true)
            end
            if desc ~= "" then
                tt:AddLine(T("Beschreibung"), 1, .82, 0)
                tt:AddLine(desc, .85, .85, .85, true)
            end
        end
    end
    return shown
end

function Tr:Hit(i, r, st, y, W)
    self.hits = self.hits or {}
    local b = self.hits[i]
    -- gekuerzte Zeile: Flaeche fuer den Tooltip mit dem ganzen Text (22.11.2026: nichts abgeschnitten lassen)
    local fs, right = self.lines[i], self.rights and self.rights[i]
    local Cut = ONE.Fit and ONE.Fit.Truncated
    local cut = Cut and ((fs and fs:IsShown() and Cut(fs)) or (right and right:IsShown() and Cut(right)))
    if not (r.nav or r.tip or r.click or cut) then if b then b:Hide() end return end
    if not b then
        b = CreateFrame("Button", nil, self.frame)
        b:RegisterForDrag("LeftButton")
        b:SetScript("OnDragStart", function() Tr.frame:StartMoving() end)
        b:SetScript("OnDragStop", function() Tr.frame:StopMovingOrSizing() Tr:SavePos() end)
        if b.RegisterForClicks then b:RegisterForClicks("LeftButtonUp", "RightButtonUp") end
        b:SetScript("OnClick", function(self, button)
            if button == "RightButton" then
                if self.menu then self.menu(self) return end
                if self.noSkip then return end
                -- Quest(s) dieser Zeile abwaehlen (mit Rueckfrage); ohne Quest: Quest-Seite wie am Rand
                local ids = Tr.QuestIDs(self.nav)
                if #ids > 0 then G:AskSkip(ids) elseif ONE.UI then ONE.UI:Show() ONE.UI:OpenLink("leveling") end
                return
            end
            -- Umschalt+Klick: Quest(s) der Zeile in den Chat (Nutzer 23.11.2026)
            if ONE.ChatLinkClick and ONE:ChatLinkClick() and G.LinkQuests and G.LinkQuests(Tr.QuestIDs(self.nav)) then return end
            if self.click then self.click() else Tr.NaviTo(self.nav) end
        end)
        b:SetScript("OnEnter", function(self)
            Tr:Frame(true)
            if not GameTooltip then return end
            GameTooltip:SetOwner(self, "ANCHOR_LEFT")
            if (self.title or "") ~= "" then GameTooltip:AddLine(self.title, 1, .82, 0) end
            if self.tip then GameTooltip:AddLine(self.tip, 1, 1, 1, true) end
            if Tr.AddQuestText(GameTooltip, self.qids) > 0 then GameTooltip:AddLine(" ") end
            if self.nav then GameTooltip:AddLine(T("Klick: Navi dorthin"), .6, .6, .6) end
            if #Tr.QuestIDs(self.nav) > 0 then GameTooltip:AddLine(T("Umschalt+Klick: Quest in den Chat"), .6, .6, .6) end
            if #Tr.QuestIDs(self.nav) > 0 and not self.noSkip then GameTooltip:AddLine(T("Rechtsklick: Quest abwählen"), .6, .6, .6) end
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function() Tr:Frame(false) if GameTooltip then GameTooltip:Hide() end end)
        self.hits[i] = b
    end
    b.nav, b.tip, b.click, b.menu, b.noSkip = r.nav, r.tip, r.click, r.menu, r.noSkip
    b.qids = Tr.TextQuests(r)
    if ONE.Fit then
        b.__fitTexts = {fs, right}
        if not b.__fitHooked then ONE.Fit:Line(fs, b) end
    end
    b.title = r.nav and r.nav.qid and G.Title(r.nav.qid) or (r.nav and r.nav.step and G:StepText(r.nav.step, true, true)) or ""
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", self.frame, "TOPLEFT", 4, y + 1)
    b:SetSize(W - 8, st[5])
    b:Show()
end

-- ===== Quest-Gegenstand benutzen (Spieltest 05.12.2026: "da fehlt der button um die peons aufzuwecken") =====
-- Quests, die einen Gegenstand zum Benutzen mitgeben (Faule Peons: Knueppel des Vorarbeiters), bekommen neben
-- ihrer Zeile im Kasten einen Knopf mit dem Gegenstand. Woher: WoWs eigener Quest-Gegenstand im Questlog, sonst
-- der Startgegenstand aus der Questdatenbank (Questie-Feld sourceItemId), wenn er in der Tasche liegt und eine
-- Benutzen-Wirkung hat. Blizzard-Knopf (SecureActionButtonTemplate): du klickst selbst, also erlaubt; im Kampf
-- bleibt er wie er ist (WoW verbietet dort Aendern/Verschieben), nach dem Kampf wird nachgezogen.
Tr.ITEM_MAX, Tr.ITEM_SIZE = 3, 28
local function InCombat() return type(InCombatLockdown) == "function" and InCombatLockdown() == true end
local function HasUse(item)
    local CI = rawget(_G, "C_Item")
    local fn = (CI and type(CI.GetItemSpell) == "function" and CI.GetItemSpell) or rawget(_G, "GetItemSpell")
    if type(fn) ~= "function" then return true end
    local ok, name = pcall(fn, item)
    return ok and name ~= nil
end
local function ItemCount(item)
    local H = lev.Hearth
    if H and H.ItemCount then return H.ItemCount(item) or 0 end
    local fn = rawget(_G, "GetItemCount")
    local ok, n = pcall(fn or function() return 0 end, item)
    return ok and tonumber(n) or 0
end
function Tr.QuestItem(id)
    if not id then return nil end
    local idx = Tr.LogIndex(id)
    if not idx or Complete(id) then return nil end
    local special = rawget(_G, "GetQuestLogSpecialItemInfo")
    if type(special) == "function" then
        local ok, link = pcall(special, idx)
        local item = ok and type(link) == "string" and tonumber(link:match("item:(%d+)"))
        if item then return item end
    end
    local Q = rawget(_G, "GuildTripQuestDB")
    local q = Q and Q.q and Q.q[id]
    local item = q and tonumber(q[17])
    if item and ItemCount(item) > 0 and HasUse(item) then return item end
    return nil
end
-- erste Quest einer Zeile, die einen Gegenstand braucht
function Tr.RowItem(r)
    if not r.nav or not (r.kind == "now" or r.kind == "obj2") then return nil end
    for _, id in ipairs(Tr.QuestIDs(r.nav)) do
        local item = Tr.QuestItem(id)
        if item then return item, id end
    end
    return nil
end

function Tr:ItemButton(i)
    self.items = self.items or {}
    if self.items[i] then return self.items[i] end
    if InCombat() then return nil end
    local ok, b = pcall(CreateFrame, "Button", "GuildTripQuestItem" .. i, UIParent, "SecureActionButtonTemplate")
    if not ok or not b then return nil end
    b:SetSize(Tr.ITEM_SIZE, Tr.ITEM_SIZE)
    if b.SetFrameStrata then b:SetFrameStrata("MEDIUM") end
    if b.RegisterForClicks then b:RegisterForClicks("AnyUp", "AnyDown") end
    b.tex = b:CreateTexture(nil, "ARTWORK")
    b.tex:SetAllPoints(b)
    if b.tex.SetTexCoord then b.tex:SetTexCoord(.07, .93, .07, .93) end
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints(b)
    if hl.SetTexture then hl:SetTexture("Interface\\Buttons\\ButtonHilight-Square") end
    if hl.SetBlendMode then hl:SetBlendMode("ADD") end
    b.count = b:CreateFontString(nil, "OVERLAY", "GTFont_NumberFontNormalSmall")
    b.count:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -1, 1)
    b:SetScript("OnEnter", function(self)
        if not GameTooltip or not self.itemID then return end
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        if not pcall(GameTooltip.SetItemByID, GameTooltip, self.itemID) then GameTooltip:SetText(T("Quest-Gegenstand")) end
        if self.qid then GameTooltip:AddLine(T("Für: %s", G.Title(self.qid)), 1, .82, 0) end
        GameTooltip:AddLine(T("Klicken: Gegenstand benutzen"), .6, .6, .6)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    b:Hide()
    self.items[i] = b
    return b
end

-- Knoepfe an die Zeilen haengen: links ausserhalb des Kastens, am linken Bildschirmrand rechts daneben
function Tr:PlaceItems(list)
    self.itemList = list
    if InCombat() then self.itemsDirty = true return end
    self.itemsDirty = nil
    local f = self.frame
    local shown = f and f.IsShown and f:IsShown()
    local left, top = f and f.GetLeft and f:GetLeft(), f and f.GetTop and f:GetTop()
    local fs = (f and f.GetEffectiveScale and f:GetEffectiveScale()) or 1
    local us = (UIParent and UIParent.GetEffectiveScale and UIParent:GetEffectiveScale()) or 1
    local k = fs / us
    for i = 1, Tr.ITEM_MAX do
        local e = shown and left and top and list[i]
        local b = (e or (self.items and self.items[i])) and self:ItemButton(i)
        if b then
            if e then
                b.itemID, b.qid = e.item, e.qid
                b:SetAttribute("type", "item")
                b:SetAttribute("item", "item:" .. e.item)
                local CI = rawget(_G, "C_Item")
                local icon = CI and type(CI.GetItemIconByID) == "function" and select(2, pcall(CI.GetItemIconByID, e.item))
                if b.tex.SetTexture then b.tex:SetTexture(icon or "Interface\\Icons\\INV_Misc_QuestionMark") end
                local n = ItemCount(e.item)
                b.count:SetText(n > 1 and n or "")
                local x = (left - Tr.ITEM_SIZE / k - 4) * k
                if x < 0 then x = ((f.GetRight and f:GetRight() or left) + 4) * k end
                b:ClearAllPoints()
                b:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x, (top + e.y) * k)
                b:SetScale(1)
                b:Show()
            else
                b.itemID, b.qid = nil, nil
                b:Hide()
            end
        end
    end
end

function Tr:Update(plan, resizing)
    local f = self:Create()
    self:ApplyReplace()
    -- im Dungeon auch ohne Plan (Inside.lua)
    local inside = lev.Inside and lev.Inside.Detect and lev.Inside.Detect() ~= nil
    if not self:Enabled() or not (plan or inside) then
        self.step = nil
        f:Hide()
        self:PlaceItems({})
        return
    end
    plan = plan or {steps = {}}
    self.step, self.stepPlan = plan.steps[1], plan
    if not resizing and not inside then pcall(self.CheckDetour, self, plan) end
    local W = (f.GetWidth and f:GetWidth()) or G:DB().trackerWidth or Tr.WIDTH
    -- gezogene Hoehe = so viel Platz darf der Kasten nehmen; gezeichnet wird er so hoch wie sein Inhalt
    -- (Spieltest 08.12.2026: alles klebte oben, darunter ein leeres Stueck). Beim Ziehen zaehlt die Zieh-Hoehe.
    local H = (not resizing and G:DB().trackerHeight) or (f.GetHeight and f:GetHeight()) or G:DB().trackerHeight or Tr.HEIGHT
    if type(W) ~= "number" or W <= 0 then W = G:DB().trackerWidth or Tr.WIDTH end
    if type(H) ~= "number" or H <= 0 then H = G:DB().trackerHeight or Tr.HEIGHT end
    -- Kopfzeile: Titel kuerzen, damit er im schmalen Kasten nicht unter Entfernung/Pfeil/Zahnrad laeuft
    if f.head.SetWidth then f.head:SetWidth(math.max(40, W - 110)) end
    if ONE.Fit and not f.head.__fitLine then ONE.Fit:Line(f.head, false) end
    local rows = self:Rows(plan, H - 24 - Tr.TOP_PAD - 10)
    -- Dungeon-Ansicht: kein Schritt der Fuehrung (Pfeil, Entfernung, WoW-Markierung ruhen)
    if Tr.inside then self.step = nil end
    -- schmaler Kasten: Ort und Entfernung in eine Zeile
    if W < Tr.NARROW then
        for i, r in ipairs(rows) do
            if r.kind == "where" and rows[i + 1] and rows[i + 1].kind == "eta" then
                local zone = G.ZoneName(plan.steps[1].mapID)
                r.text, r.kind = zone, "eta"
                table.remove(rows, i + 1)
                r.narrow = true
                break
            end
        end
    end
    local y = -24 - Tr.TOP_PAD
    local blocks, lastBlock = {}, nil
    local items, itemSeen = {}, {}
    self.etaLine, self.etaNarrow = nil, nil
    for i, r in ipairs(rows) do
        local fs = self:Line(i)
        local right = self:Right(i)
        local st = Tr.St(r.kind)
        if fs.SetFontObject and _G[st[1]] then fs:SetFontObject(_G[st[1]]) end
        if right.SetFontObject and _G[st[1]] then right:SetFontObject(_G[st[1]]) end
        fs:ClearAllPoints()
        fs:SetPoint("TOPLEFT", f, "TOPLEFT", st[6], y)
        right:ClearAllPoints()
        right:SetPoint("TOPRIGHT", f, "TOPRIGHT", -10, y)
        -- rechte Spalte: so breit wie noetig, hoechstens 45 %
        -- rechte Spalte: einzeilig, notfalls mit "…" gekuerzt; im schmalen Kasten faellt die NPC-Spalte
        -- bei "Noch annehmen" weg (steht dann im Tooltip) – nie umbrechen/ueberlappen (Nutzer 18.11.2026)
        local rw = 0
        if ONE.Fit and not right.__fitLine then ONE.Fit:Line(right, false) end
        if right.SetMaxLines then right:SetMaxLines(1) end
        local showRight = r.right and r.right ~= "" and not (r.kind == "next" and W < Tr.NARROW)
        if showRight then
            right:SetWidth(0)
            right:SetText(r.right)
            local sw = right.GetStringWidth and right:GetStringWidth()
            rw = math.min(math.floor(W * (r.kind == "next" and .4 or .45)), (type(sw) == "number" and sw > 0) and (sw + 8) or 60)
            right:SetWidth(rw)
        elseif r.right and r.right ~= "" and r.kind == "next" then
            r.tip = r.tip or (T("bei %s", r.right))
        end
        fs:SetWidth(W - st[6] - 10 - rw)
        if fs.SetMaxLines then fs:SetMaxLines(1) end
        local role = Tr.KIND_ROLE[r.kind]
        if role then fs:SetTextColor(Tr.RoleColor(role)) else fs:SetTextColor(st[2], st[3], st[4]) end
        fs:SetText(r.text or "")
        fs:Show()
        if rw > 0 then right:Show() else right:SetText("") right:Hide() end
        self:Hit(i, r, st, y, W)
        if r.block then
            if r.block ~= lastBlock then blocks[#blocks + 1] = {top = y, color = r.blockColor or "now", rows = 0} lastBlock = r.block end
            blocks[#blocks].bottom = y - st[5]
            blocks[#blocks].rows = blocks[#blocks].rows + 1
        else lastBlock = nil end
        if r.kind == "eta" then self.etaLine, self.etaNarrow = i, r.narrow and r.text or nil end
        local item, qid = Tr.RowItem(r)
        if item and not itemSeen[item] and #items < Tr.ITEM_MAX then
            itemSeen[item] = true
            items[#items + 1] = {item = item, qid = qid, y = y + 2}
        end
        y = y - st[5]
    end
    self:Blocks(blocks)
    -- Klickflaechen gibt es nur fuer Zeilen mit Klick/Tooltip (Luecken): nie per # zaehlen (Spieltest 24.11.2026,
    -- Lua-Fehler "attempt to index field '?'")
    for _, list in ipairs({self.lines, self.rights or {}, self.hits or {}}) do
        for i, w in pairs(list) do if type(i) == "number" and i > #rows and w.Hide then w:Hide() end end
    end
    -- so hoch wie der Inhalt: nie abgeschnitten, nie ein leeres Stueck unten (nicht waehrend des Ziehens)
    if not resizing and f.SetHeight then f:SetHeight(math.max(Tr.MIN_H, -y + 8 + Tr.TOP_PAD)) end
    if self.step and self.step.mapID then f.arrow:Enable() else f.arrow:Disable() end
    self:Frame(false)
    f:Show()
    self:Distance()
    self:StrokeAll()
    self:PlaceItems(items)
    if not Tr.inside then self:SyncWowTrack(plan) end
end

-- ===== WoW-Questliste ersetzen =====
function Tr:Replacing() return G:DB().replaceBlizzard == true and self:Enabled() end

function Tr:ApplyReplace()
    if InCombatLockdown and InCombatLockdown() then self.wantReplace = true return end
    local on = self:Replacing()
    if on and not self.holder then
        self.holder = CreateFrame("Frame", "GuildTripHiddenQuestTracker", UIParent)
        self.holder:Hide()
    end
    for _, name in ipairs(Tr.BLIZZARD) do
        local w = rawget(_G, name)
        if type(w) == "table" and w.SetParent and w.GetParent then
            -- WoW haengt die Liste spaeter (z. B. nach /reload) wieder ein: jedes Mal pruefen
            -- (Spieltest 19.11.2026), Original-Eltern nur beim ersten Mal merken
            if on and w:GetParent() ~= self.holder then
                if not self.saved[name] then self.saved[name] = w:GetParent() or UIParent end
                w:SetParent(self.holder)
            elseif not on and self.saved[name] then
                w:SetParent(self.saved[name])
                self.saved[name] = nil
            end
        end
    end
end

-- ===== WoW-Questmarkierung folgt JETZT (Nutzer 06.12.2026: "wow markiert andere Quests als das Fenster – dadurch
-- 2 verschiedene Navi-Pfeile") =====
-- Ziel oder Abgabe einer Quest im Log: genau diese Quest markieren (WoWs Pfeil an der Minimap zeigt dann dorthin).
-- Sonst (annehmen, Flugpunkt, Reise …): WoWs Questmarkierung weg, nur der Guild-Trip-Pfeil bleibt. Klickt der Spieler
-- selbst eine Quest in WoWs Liste an, gilt seine Wahl, bis JETZT eine andere Quest zeigt. Ein eigener Wegpunkt des
-- Spielers (und unsere Abbiegungs-Markierung) bleibt unberuehrt: solange WoW einen Wegpunkt verfolgt, aendern wir nichts.
-- Entfernung kurz: "450 m", "1,2 km"
function Tr.DistShort(d)
    if not d then return nil end
    if d < 1000 then return math.floor(d / 10 + .5) * 10 .. " " .. T("m") end
    local km = ("%.1f"):format(d / 1000)
    -- Komma nach der Guild-Trip-Sprache, nicht nach der Sprache des Spiels
    if not (ONE.Language and ONE:Language() == "en") then km = km:gsub("%.", ",") end
    return km .. " " .. T("km")
end
-- Wo beginnt die Ausruestungs-Reihe? Entfernung (gleiches Gebiet/Kontinent), sonst Gebietsname
function Tr.GearWhere(h)
    if not (h and h.mapID) then return nil end
    local d = G.Distance and G:Distance({mapID = h.mapID, x = h.x, y = h.y})
    local zone = G.ZoneName and G.ZoneName(h.mapID)
    if d then
        local me = Try(C_Map and C_Map.GetBestMapForUnit, "player")
        if zone and me and me ~= h.mapID and (G.ZoneName(me) or "") ~= zone then return T("%s, %s", zone, Tr.DistShort(d)) end
        return Tr.DistShort(d)
    end
    return zone
end

function Tr.WowTrackID(plan)
    local s1 = plan and plan.steps and plan.steps[1]
    if not (s1 and (s1.kind == "obj" or s1.kind == "turnin")) then return 0 end
    for _, a in ipairs(s1.actions or {}) do
        if (a.kind == "obj" or a.kind == "turnin") and a.id and InLog(a.id) then return a.id end
    end
    return 0
end
local function SuperTrack() local cs = rawget(_G, "C_SuperTrack") return type(cs) == "table" and cs or nil end
function Tr.WowTrackOn() return not (ONE.FeatureOn and not ONE:FeatureOn("nav.wowTrack")) end
-- Verfolgt WoW gerade einen Wegpunkt (Kartennadel des Spielers oder unsere Abbiegung)? Dann Finger weg: eine
-- Questmarkierung wuerde ihn abloesen (Pruefung 06.12.2026). Ohne die Abfrage: Wegpunkt da und keine Quest markiert.
function Tr.WaypointTracked(cs, cur)
    if type(cs.IsSuperTrackingUserWaypoint) == "function" then
        local ok, on = pcall(function() return cs.IsSuperTrackingUserWaypoint() == true end)
        if ok then return on end
    end
    local m = rawget(_G, "C_Map")
    if type(m) == "table" and type(m.HasUserWaypoint) == "function" then
        local ok, has = pcall(function() return m.HasUserWaypoint() == true end)
        return ok and has and (cur or 0) == 0 or false
    end
    return false
end
function Tr:SyncWowTrack(plan, force)
    local cs = SuperTrack()
    if not (cs and type(cs.SetSuperTrackedQuestID) == "function" and type(cs.GetSuperTrackedQuestID) == "function") then return end
    if not Tr.WowTrackOn() then self.wowWant = nil return end
    local want = Tr.WowTrackID(plan)
    -- eigene Wahl des Spielers gilt, solange JETZT bei derselben Quest bleibt
    if self.wowUser and self.wowUser == self.wowWant and want == self.wowWant and not force then return end
    if want ~= self.wowWant then self.wowUser = nil end
    self.wowWant = want
    local ok, cur = pcall(cs.GetSuperTrackedQuestID)
    cur = ok and cur or 0
    if cur == want or Tr.WaypointTracked(cs, cur) then return end
    self.wowSetting = true
    pcall(cs.SetSuperTrackedQuestID, want)
    self.wowSetting = false
end
-- WoW hat die Markierung geaendert: vom Spieler angeklickt -> gilt; von WoW selbst (z. B. neue Quest angenommen) ->
-- zurueck auf JETZT
function Tr:OnSuperTrack()
    if self.wowSetting or not Tr.WowTrackOn() then return end
    local navns = ONE.ns and ONE.ns.nav
    local wp = navns and navns.Waypoints
    local byUser = wp and wp.FocusIsQuestButton and wp.FocusIsQuestButton()
    if byUser then self.wowUser = self.wowWant return end
    if C_Timer and C_Timer.After then
        C_Timer.After(.1, function() if G.plan then Tr:SyncWowTrack(G.plan, true) end end)
    elseif G.plan then
        self:SyncWowTrack(G.plan, true)
    end
end

function Tr:Initialize()
    G:OnChange(function(plan) Tr:Update(plan) end)
    -- Fortschritt (Ziele) ohne Neuplanung auffrischen; nach dem Kampf ggf. WoW-Liste umhaengen
    local ev = CreateFrame("Frame")
    for _, e in ipairs({"QUEST_LOG_UPDATE", "PLAYER_REGEN_ENABLED", "PLAYER_ENTERING_WORLD", "BAG_UPDATE_DELAYED", "SUPER_TRACKING_CHANGED"}) do pcall(ev.RegisterEvent, ev, e) end
    -- WoW meldet QUEST_LOG_UPDATE oft mehrmals hintereinander (jeder Questgegner): einmal je Schwung neu aufbauen
    -- (Leistung, 28.11.2026)
    local pending = false
    local function Run() pending = false if G.plan or Tr.inside then Tr:Update(G.plan) end end
    ev:SetScript("OnEvent", function(_, event)
        if event == "SUPER_TRACKING_CHANGED" then return Tr:OnSuperTrack() end
        if (event == "PLAYER_REGEN_ENABLED" and Tr.wantReplace) or event == "PLAYER_ENTERING_WORLD" then Tr.wantReplace = nil Tr:ApplyReplace() end
        -- Quest-Gegenstand kommt in die Tasche / Kampf vorbei: Knoepfe nachziehen
        if (event ~= "QUEST_LOG_UPDATE" and event ~= "BAG_UPDATE_DELAYED") or not (C_Timer and C_Timer.After) then return Run() end
        if pending then return end
        pending = true
        C_Timer.After(.2, Run)
    end)
end
