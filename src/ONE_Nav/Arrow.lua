-- Project ONE Navigation, Stufe 1: eigener, frei verschiebbarer Richtungspfeil.
-- Standardplatz: ueber der Spielfigur (Bildschirmmitte, etwas hoeher).
-- Zeigt Luftlinie + Reisehinweis, ausdruecklich KEINE Wegfuehrung.
local _, nav = ...
local ONE = _G.ProjectONE
-- Uebersetzung (ONE.T); ohne Sprachmodul bleibt der deutsche Text.
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end
-- rotateEvery 0 = jedes Bild; smoothRate: wie schnell der gezeigte Winkel dem Zielwinkel folgt (je Sekunde),
-- damit der Pfeil fliessend dreht statt in Stufen zu springen (Nutzer 17.11.2026: "hakelig").
local Arrow = {active = false, rotateEvery = 0, refreshEvery = 1, staleAfter = 20, keepLost = 300, smoothRate = 14}
nav.Arrow = Arrow

local TEXTURE = "Interface\\AddOns\\ONE_Nav\\Textures\\Arrow.tga"
-- Glas-Pfeil (25.11.2026): durchsichtig mit hellem Rand, passt zum Glas-Aussehen
local TEXTURE_GLASS = "Interface\\AddOns\\ONE_Nav\\Textures\\ArrowGlass.tga"
-- Blizzard-Navigationspfeil aus dem Spielclient (nur referenziert, nicht kopiert).
local BLIZZARD_ATLAS = "Navigation-Tracked-Arrow"
local DEFAULT_POINT = {x = 0, y = 150}
local ARROW_SIZE = 44

local function Clock() return type(GetTime) == "function" and GetTime() or 0 end
local function ShortName(name) return type(name) == "string" and (name:match("^[^-]+") or name) or "?" end
-- Ueberschrift am Pfeil (Nutzer 24.11.2026: "Zu Von Hass zerfressen" klang falsch): Spieler "Zu Name", Orte "Nach Ort"
-- (opts.prefix), Quests, Leiche und Wegpunkte ohne Zusatz. Feste Ziele nie kuerzen – ShortName schneidet am Bindestrich
-- (Realm), Quest- und Ortsnamen haben aber oft einen.
local function TitleOf(probe, name)
    if probe then return probe.prefix and T(probe.prefix, probe.name or "?") or (probe.name or "?") end
    return T("Zu %s", ShortName(name))
end
Arrow.TitleOf = TitleOf

function Arrow:Settings()
    if not ONE.db then return {} end
    ONE.db.nav = type(ONE.db.nav) == "table" and ONE.db.nav or {}
    local s = type(ONE.db.nav.arrow) == "table" and ONE.db.nav.arrow or {}
    ONE.db.nav.arrow = s
    if type(s.x) ~= "number" or type(s.y) ~= "number" then s.x, s.y = DEFAULT_POINT.x, DEFAULT_POINT.y end
    return s
end

function Arrow:ApplyPosition()
    local s = self:Settings()
    self.frame:ClearAllPoints()
    local scale = self.frame.GetScale and self.frame:GetScale() or 1
    if type(scale) ~= "number" or scale <= 0 then scale = 1 end
    self.frame:SetPoint("CENTER", UIParent, "CENTER", s.x / scale, s.y / scale)
end

-- ===== Aussehen (Zahnrad am Pfeil, Nutzer 22.11.2026: eigene Optionen je Zusatzfenster) =====
Arrow.LOOK_PRESETS = {
    standard = {},
    compact = {hide = {hint = true, tip = true, companion = true}},
    minimal = {hide = {title = true, hint = true, tip = true, companion = true}},
}
Arrow.LOOK = {
    id = "arrow", title = "Navi-Pfeil: Aussehen", key = "look",
    store = function() return Arrow:Settings() end,
    presets = {
        {value = "standard", bg = "none", text = "Standard", tooltip = "Pfeil mit Ziel, Entfernung und Hinweisen."},
        {value = "compact", bg = "none", text = "Kompakt", tooltip = "Pfeil mit Ziel und Entfernung."},
        {value = "minimal", bg = "none", text = "Minimal", tooltip = "Nur Pfeil und Entfernung."},
    },
    defaultPreset = "standard", defaultBg = "none",
    roles = {
        {key = "title", label = "Ziel", default = {1, .82, 0}},
        {key = "dist", label = "Entfernung", default = {1, 1, 1}},
        {key = "text", label = "Hinweise", default = {.85, .85, .85}},
    },
    scale = {get = function() return Arrow:Settings().scale or 1 end,
        set = function(v) Arrow:SetScale(v) end, step = .05},
    onChange = function() Arrow:ApplyLook() end,
}
function Arrow:SetScale(v)
    v = math.max(.6, math.min(1.8, math.floor((v or 1) * 20 + .5) / 20))
    self:Settings().scale = v
    if self.frame then self.frame:SetScale(v) self:ApplyPosition() end
end
Arrow.LOOK_FIELDS = {{"title", "title"}, {"distance", "dist"}, {"hint", "text"}, {"tip", "text"}, {"companion", "text"}}
function Arrow:ApplyLook()
    local f = self.frame
    local WL = ONE.WindowLook
    if not (f and WL) then return end
    local s = self:Settings()
    if f.SetScale then f:SetScale(s.scale or 1) self:ApplyPosition() end
    WL.ApplyBg(self.LOOK, f.bg, f.edges)
    local pr = self.LOOK_PRESETS[WL.Preset(self.LOOK)] or self.LOOK_PRESETS.standard
    local hide = pr.hide or {}
    for _, pair in ipairs(Arrow.LOOK_FIELDS) do
        local key, role = pair[1], pair[2]
        local fs = self[key]
        if fs then
            if fs.SetTextColor then fs:SetTextColor(WL.Color(self.LOOK, role)) end
            if fs.SetAlpha then fs:SetAlpha(hide[key] and 0 or 1) end
        end
    end
end

function Arrow:SavePosition()
    local f = self.frame
    if not (f.GetCenter and UIParent.GetCenter) then return end
    local fx, fy = f:GetCenter()
    local ux, uy = UIParent:GetCenter()
    if not (fx and ux) then return end
    local scale = (f.GetEffectiveScale and f:GetEffectiveScale() or 1)
        / (UIParent.GetEffectiveScale and UIParent:GetEffectiveScale() or 1)
    local s = self:Settings()
    s.x = math.floor((fx * scale - ux) + .5)
    s.y = math.floor((fy * scale - uy) + .5)
    self:ApplyPosition()
end

function Arrow:SetLocked(locked)
    local s = self:Settings()
    s.locked = locked and true or false
end

function Arrow.BlizzardArrowAvailable()
    if not (C_Texture and type(C_Texture.GetAtlasInfo) == "function") then return false end
    local ok, info = pcall(C_Texture.GetAtlasInfo, BLIZZARD_ATLAS)
    return ok and type(info) == "table"
end

-- Stil "one" = eigener goldener Pfeil, "glass" = Glas-Pfeil, "blizzard" = Pfeil aus dem Spielclient.
Arrow.STYLES = {one = true, glass = true, blizzard = true}
function Arrow:ApplyStyle()
    if not self.arrow then return end
    local style = self:Settings().style
    if style == "blizzard" and self.BlizzardArrowAvailable() and type(self.arrow.SetAtlas) == "function"
        and pcall(self.arrow.SetAtlas, self.arrow, BLIZZARD_ATLAS, false) then
        self.styleInUse = "blizzard"
    elseif style == "glass" then
        self.arrow:SetTexture(TEXTURE_GLASS)
        self.styleInUse = "glass"
    else
        self.arrow:SetTexture(TEXTURE)
        self.styleInUse = "one"
    end
    self.arrow:SetSize(ARROW_SIZE, ARROW_SIZE)
end

-- Reihum: gold -> Glas -> Blizzard (falls vorhanden) -> gold
function Arrow:ToggleStyle()
    local s = self:Settings()
    if s.style == "glass" then
        s.style = self.BlizzardArrowAvailable() and "blizzard" or "one"
    elseif s.style == "blizzard" then
        s.style = "one"
    else
        s.style = "glass"
    end
    self:ApplyStyle()
    return self.styleInUse
end

-- Fuer das Dropdown: Stil direkt setzen ("one" oder "blizzard").
function Arrow:SetStyle(style)
    local s = self:Settings()
    if style == "blizzard" and not self.BlizzardArrowAvailable() then
        ONE:Print(T("Der Blizzard-Pfeil ist in diesem Client nicht verfügbar."))
        return self.styleInUse or "one"
    end
    s.style = Arrow.STYLES[style] and style or "one"
    self:ApplyStyle()
    return self.styleInUse
end

function Arrow:ShowTooltip(owner)
    if not GameTooltip then return end
    GameTooltip:SetOwner(owner, "ANCHOR_BOTTOM")
    GameTooltip:SetText(T("Guild Trip Navi"))
    -- Wegfuehrung an: der Pfeil folgt dem Wegenetz (frueher stand hier "keine Wegfuehrung")
    local routesOn = not ONE.FeatureOn or ONE:FeatureOn("nav.routes")
    GameTooltip:AddLine(routesOn and T("Folgt dem Weg über Straßen, Brücken und Pässe; abseits davon zeigt er die Richtung.")
        or T("Zeigt die Richtung (Luftlinie), keine Wegführung."), 1, 1, 1, true)
    if not self:Settings().locked then
        GameTooltip:AddLine(T("Linke Maustaste ziehen: verschieben"), .7, .7, .7)
    end
    GameTooltip:AddLine(T("Rechtsklick: Festsetzen, Navi beenden, Aussehen"), .7, .7, .7)
    GameTooltip:AddLine(T("/trip navi stil: Pfeil-Aussehen wechseln"), .7, .7, .7)
    GameTooltip:Show()
end

function Arrow:ResetPosition()
    local s = self:Settings()
    s.x, s.y = DEFAULT_POINT.x, DEFAULT_POINT.y
    if self.frame then self:ApplyPosition() end
end

-- Zeilen unter dem Pfeil: jede haengt unter der vorigen (lange Namen duerfen
-- umbrechen, ohne die Entfernung zu ueberdecken); schwarzer Rand + Schatten,
-- damit die Schrift auf hellem Boden, Schnee und Sand lesbar bleibt.
local function Text(parent, font, y, width, below, maxLines)
    local t = parent:CreateFontString(nil, "OVERLAY", font)
    if below then t:SetPoint("TOP", below, "BOTTOM", 0, -2)
    else t:SetPoint("TOP", parent, "TOP", 0, y) end
    t:SetWidth(width)
    t:SetJustifyH("CENTER")
    if t.SetWordWrap then t:SetWordWrap(true) end
    if t.SetMaxLines then t:SetMaxLines(maxLines or 2) end
    if t.GetFont and t.SetFont then
        local file, size = t:GetFont()
        if file then pcall(t.SetFont, t, file, size or 12, "OUTLINE") end
    end
    if t.SetShadowOffset then t:SetShadowOffset(1, -1) end
    if t.SetShadowColor then t:SetShadowColor(0, 0, 0, 1) end
    return t
end

function Arrow:Create()
    if self.frame then return end
    local f = CreateFrame("Frame", "ProjectONENavArrow", UIParent)
    f:SetSize(240, 108)
    f:SetFrameStrata("MEDIUM")
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(frame)
        if self:Settings().locked then return end
        if type(InCombatLockdown) == "function" and InCombatLockdown() then return end
        frame:StartMoving()
    end)
    f:SetScript("OnDragStop", function(frame)
        frame:StopMovingOrSizing()
        self:SavePosition()
    end)
    f:SetScript("OnEnter", function(frame) self:ShowTooltip(frame) end)
    f:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    local arrow = f:CreateTexture(nil, "ARTWORK")
    arrow:SetPoint("TOP", f, "TOP", 0, 0)
    self.arrow = arrow
    self:ApplyStyle()
    self.title = Text(f, "GTFont_GameFontNormal", -ARROW_SIZE - 4, 236, nil, 2)
    self.distance = Text(f, "GTFont_GameFontHighlight", nil, 236, self.title, 1)
    self.hint = Text(f, "GTFont_GameFontHighlightSmall", nil, 236, self.distance, 2)
    self.tip = Text(f, "GTFont_GameFontHighlightSmall", nil, 236, self.hint, 3)
    if self.tip.SetTextColor then self.tip:SetTextColor(.85, .85, .85) end
    -- Begleitzeile: Gilde in der Naehe, naechster Ausflug (Companion.lua)
    self.companion = Text(f, "GTFont_GameFontHighlightSmall", nil, 236, self.tip, 2)
    -- Hintergrund (Standard unsichtbar) und Zahnrad: eigenes Aussehen
    f.bg = f:CreateTexture(nil, "BACKGROUND")
    f.bg:SetAllPoints(f)
    f.edges = {}
    for i, side in ipairs({{"TOPLEFT", "TOPRIGHT"}, {"BOTTOMLEFT", "BOTTOMRIGHT"}}) do
        local t = f:CreateTexture(nil, "BORDER")
        t:SetPoint(side[1], f, side[1], 0, 0)
        t:SetPoint(side[2], f, side[2], 0, 0)
        if t.SetHeight then t:SetHeight(1) end
        f.edges[i] = t
    end
    local gear = CreateFrame("Button", nil, f)
    gear:SetSize(16, 16)
    gear:SetPoint("TOPRIGHT", f, "TOP", -(ARROW_SIZE / 2 + 6), -3)
    local gi = gear:CreateTexture(nil, "OVERLAY")
    gi:SetAllPoints()
    gi:SetTexture("Interface\\Buttons\\UI-OptionsButton")
    gear:SetScript("OnClick", function() if ONE.WindowLook then ONE.WindowLook:Toggle(Arrow.LOOK, f) end end)
    gear:SetScript("OnEnter", function(b)
        if not GameTooltip then return end
        GameTooltip:SetOwner(b, "ANCHOR_LEFT")
        GameTooltip:AddLine(T("Aussehen des Pfeils"), 1, .82, 0)
        GameTooltip:Show()
    end)
    gear:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    self.gear = gear
    -- Zahnrad nur beim Drueberfahren; Rechtsklick -> Menue (Festsetzen, Navi beenden, Aussehen) – 22.11.2026
    if ONE.WindowLook and ONE.WindowLook.Attach then
        ONE.WindowLook:Attach(f, gear, {def = Arrow.LOOK, frameClick = true, title = "Navi-Pfeil", category = "nav",
            settings = {"navStyle", "nav.arrowCompanion", "nav.routes", "navRouteStyle", "nav.routeDots", "nav.routeWaypoint",
                "nav.arriveSound", "nav.corpse", "navPlayer"}, menu = function()
            return {
                {text = "Festsetzen", checked = function() return self:Settings().locked end,
                    func = function() self:SetLocked(not self:Settings().locked) end},
                {text = "Navi beenden", func = function() self:Stop() end},
            }
        end})
    end
    local close = CreateFrame("Button", nil, f)
    close:SetSize(18, 18)
    close:SetPoint("TOPLEFT", f, "TOP", ARROW_SIZE / 2 + 6, -2)
    -- Symbol statt "×" (Spielschrift kennt "×" nicht)
    local cross = close:CreateTexture(nil, "OVERLAY")
    cross:SetAllPoints()
    cross:SetTexture("Interface\\AddOns\\ONE_Core\\Textures\\Common\\CloseGlyph.tga")
    close:SetScript("OnClick", function() self:Stop() end)
    self.close = close
    f:Hide()
    self.frame = f
    self.rotateElapsed, self.refreshElapsed = 0, 0
    f:SetScript("OnUpdate", function(_, elapsed) self:OnUpdate(elapsed or 0) end)
    self:ApplyLook()
    self:ApplyPosition()
    self:SetLocked(self:Settings().locked)
end

function Arrow:Start(name)
    local guildModule = ONE.modules and ONE.modules.guild
    if not (guildModule and type(guildModule.GetPeer) == "function") then
        ONE:Print(T("Die Navi braucht das Gildenmodul."))
        return false
    end
    local peer = guildModule:GetPeer(name)
    if not peer then
        ONE:Print(T("Von %s kommt gerade keine Guild-Trip-Position (Freigabe aus oder offline).", ShortName(name)))
        return false
    end
    self:Create()
    self.probe = nil
    self.target = peer.name
    self.arrivedAt, self.peerSent = nil, nil
    self:CancelDelegate()
    self.lastPeer = peer
    self.lastPeerAt = Clock()
    self.active = true
    self.title:SetText(TitleOf(nil, peer.name))
    self.frame:Show()
    self:Refresh()
    self:Rotate()
    if self.RoutesOn() and not self.SPF() then ONE:Print(T("Navi zu %s gestartet – der Pfeil folgt dem Weg. Beenden: Kreuz am Pfeil oder /trip navi aus", ShortName(peer.name)))
    else ONE:Print(T("Navi zu %s gestartet. Richtung, keine Wegführung. Beenden: Kreuz am Pfeil oder /trip navi aus", ShortName(peer.name))) end
    return true
end

-- Probe ohne zweiten Spieler: fester Testpunkt in der Mitte der aktuellen Zone.
function Arrow:StartProbe()
    local mapID = nav.Travel.PlayerMapPosition()
    if not mapID then
        ONE:Print(T("Probe nicht möglich: eigene Position hier nicht verfügbar."))
        return false
    end
    self:Create()
    self.probe = {name = T("Testpunkt (Zonenmitte)"), mapID = mapID, x = .5, y = .5}
    self.target = self.probe.name
    self.active = true
    self.frame:Show()
    self:Refresh()
    self:Rotate()
    ONE:Print(T("Navi-Probe: Der Pfeil zeigt zur Mitte dieser Zone. Beenden: Kreuz am Pfeil oder /trip navi aus"))
    return true
end

-- Fester Zielpunkt (z. B. Questgeber aus ONE Dungeons). Kein Zeitlimit.
-- opts: service = kurzer Abstecher (Haendler, Lehrer, Flugmeister …) – danach geht es zum vorherigen Ziel weiter;
-- corpse = Leichenlauf; quiet = keine Chatmeldung
function Arrow:StartPoint(label, mapID, x, y, opts)
    if type(mapID) ~= "number" or type(x) ~= "number" or type(y) ~= "number" then return false end
    self:Create()
    self:RememberForReturn(opts)
    -- wandernder Questgeber an diesem Punkt: sein ganzer Laufweg ist das Ziel (Pfeil zum naechsten Wegpunkt)
    local area, patrol = opts and opts.area, nil
    local walker = nav.QuestDB and nav.QuestDB.PatrolAt and nav.QuestDB.PatrolAt(mapID, x, y)
    if walker then
        area = area or nav.QuestDB.PatrolWorld(walker)
        patrol = area and true or nil
    end
    self.probe = {name = label or T("Ziel"), mapID = mapID, x = x, y = y, service = opts and opts.service, corpse = opts and opts.corpse,
        area = area, patrol = patrol, arrive = opts and opts.arrive, prefix = opts and opts.prefix,
        onArrive = opts and opts.onArrive}   -- Sammelrunde (Gather.lua): angekommen -> naechste Fundstelle
    self.arrivedAt, self.leftAfterArrival = nil, nil
    self:SetDelegated(self:Delegate(mapID, x, y, self.probe.name))
    self.target = self.probe.name
    self.active = true
    self.frame:Show()
    self:Refresh()
    self:Rotate()
    local routed = not self.delegated and self.RoutesOn()
    if not (opts and opts.quiet) then
        if self.delegated then ONE:Print(T("Navi zu %s – Wegführung über Shortest Path Forever.", self.probe.name))
        elseif routed then ONE:Print(T("Navi zu %s – der Pfeil folgt dem Weg. Beenden: Kreuz am Pfeil oder /trip navi aus", self.probe.name))
        else ONE:Print(T("Navi zu %s. Richtung, keine Wegführung. Beenden: Kreuz am Pfeil oder /trip navi aus", self.probe.name)) end
    end
    return true
end

-- Ziel in Weltkoordinaten (z. B. gemerkter Flugmeister)
function Arrow:StartWorld(label, continent, x, y, opts)
    if type(continent) ~= "number" or type(x) ~= "number" or type(y) ~= "number" then return false end
    self:Create()
    self:RememberForReturn(opts)
    self.probe = {name = label or T("Ziel"), world = {continent, x, y}, service = opts and opts.service, area = opts and opts.area,
        arrive = opts and opts.arrive, prefix = opts and opts.prefix}
    self.arrivedAt, self.leftAfterArrival = nil, nil
    self:CancelDelegate() -- Weltkoordinaten (ohne Karte) kann Shortest Path Forever nicht annehmen
    self.target = self.probe.name
    self.active = true
    self.frame:Show()
    self:Refresh()
    self:Rotate()
    if opts and opts.quiet then return true end -- Quest-Fuehrung: Pfeil springt still weiter
    if self.RoutesOn() then ONE:Print(T("Navi zu %s – der Pfeil folgt dem Weg. Beenden: Kreuz am Pfeil oder /trip navi aus", self.probe.name))
    else ONE:Print(T("Navi zu %s. Richtung, keine Wegführung. Beenden: Kreuz am Pfeil oder /trip navi aus", self.probe.name)) end
    return true
end

-- ===== Wegfuehrung ueber Shortest Path Forever (eigenes Addon, GPL, github.com/cjber/shortest-path-forever) =====
-- Ist es installiert, geben wir feste Ziele per offizieller Schnittstelle weiter: Es plant echte Wege (Strassen,
-- Flugrouten, Schiffe) und zeigt seinen eigenen Pfeil + Route auf den Karten. Unser Pfeil wird dann unsichtbar,
-- rechnet aber weiter (Ankunft, hin und zurueck, Gildenmitglied bewegt sich).
Arrow.spfOwner = "GuildTrip"
-- Wegenetz 2 (19.11.2026): Guild Trip fuehrt selbst (eigenes Wegenetz + Flugzeiten); die Weitergabe an
-- Shortest Path Forever und sein Schalter sind entfallen. SPF() bleibt als "nie", damit alte Pfade ruhen.
function Arrow.SPF() return nil end
function Arrow:Delegate(mapID, x, y, label)
    local api = self.SPF()
    if not (api and type(mapID) == "number" and type(x) == "number" and type(y) == "number") then return false end
    local ok, started = pcall(api.Navigate, self.spfOwner, mapID, x, y, label)
    return ok and started == true
end
function Arrow:SetDelegated(on)
    self.delegated = on and true or false
    if self.frame then
        if self.frame.SetAlpha then self.frame:SetAlpha(on and 0 or 1) end
        if self.frame.EnableMouse then self.frame:EnableMouse(not on) end
    end
end
function Arrow:CancelDelegate()
    if not self.delegated then return end
    local api = self.SPF()
    if api and type(api.Cancel) == "function" then pcall(api.Cancel, self.spfOwner) end
    self:SetDelegated(false)
end
-- Hat der Spieler die Reise in Shortest Path Forever beendet oder eine andere gestartet?
function Arrow:DelegateEnded()
    local api = self.delegated and self.SPF()
    if not (api and type(api.Ended) == "function") then return nil end
    local ok, why = pcall(api.Ended, self.spfOwner)
    if ok and (why == "cleared" or why == "replaced") then return why end
end

-- ===== Wegenetz (ONE_Routes, vorab berechnete Laufwege, kein Zusatz-Addon) =====
-- Liefert den naechsten Punkt auf dem Weg zum Ziel (bzw. zum empfohlenen Flugmeister) oder nil (Luftlinie).
function Arrow.RoutesOn()
    local Routes = nav.Routes
    if not (Routes and Routes:Available()) then return false end
    return not (ONE.FeatureOn and not ONE:FeatureOn("nav.routes"))
end
function Arrow:SteerRoute(player, target, advice)
    if self.delegated or not (player and target) or player.continent ~= target.continent or not self.RoutesOn() then
        self.route = nil
        return
    end
    local goal = target
    if advice and advice.kind == "flight" and advice.from and nav.Flights then
        local node = nav.Flights:Nodes()[advice.from]
        if node and node.continent == player.continent and node.x and node.y then goal = node end
    end
    local p, rest, last = nav.Routes:Steer(self, player.continent, player.x, player.y, goal.x, goal.y, Clock())
    if not p then return end
    return {x = p.x, y = p.y, rest = rest, last = last}
end

-- Hin und zurueck: laeuft gerade ein "richtiges" Ziel und kommt ein Abstecher dazu, merken wir das alte Ziel
function Arrow:RememberForReturn(opts)
    if not (opts and (opts.service or opts.corpse) and self.active) then
        if not (opts and (opts.service or opts.corpse)) then self.resume = nil end
        return
    end
    if self.probe and (self.probe.service or self.probe.corpse) then return end -- Abstecher vom Abstecher: altes Ziel bleibt
    if self.probe then
        local p = self.probe
        self.resume = {name = p.name, mapID = p.mapID, x = p.x, y = p.y, world = p.world, area = p.area, arrive = p.arrive}
    elseif self.target then
        self.resume = {peer = self.target}
    end
end
function Arrow:Resume()
    local r = self.resume
    self.resume = nil
    if not r then self:Stop() return false end
    ONE:Print(T("Weiter zu %s.", r.peer and ShortName(r.peer) or r.name))
    if r.peer then return self:Start(r.peer) end
    if r.world then return self:StartWorld(r.name, r.world[1], r.world[2], r.world[3], {quiet = true, area = r.area, arrive = r.arrive}) end
    return self:StartPoint(r.name, r.mapID, r.x, r.y, {quiet = true, area = r.area, arrive = r.arrive})
end

-- Ankunft: einmal melden (Ton + Chat), Abstecher -> nach dem Weggehen zurueck zum alten Ziel,
-- feste Ziele ohne Rueckweg -> nach einer Weile ausblenden. Gildenmitglieder bewegen sich: kein Ende.
Arrow.arrivedHold, Arrow.leaveDistance, Arrow.pointMin = 15, 30, 3
-- Ankunftsklang je Ziel-Art (22.11.2026, statt Muenz-Klingeln): Questgeber, Abgabe, Zielgebiet, sonst neutral
function Arrow.ArriveSound(probe)
    local k = probe and probe.arrive
    if k == "accept" then return "arriveGiver" end
    if k == "turnin" then return "arriveTurnin" end
    if k == "obj" or (probe and probe.area) then return "arriveArea" end
    return "arriveService"
end
function Arrow:CheckArrival(advice, distance)
    local now = Clock()
    if advice and advice.kind == "arrived" then
        -- eigenes Weiter (Sammelrunde): ohne Chatzeile, das naechste Ziel setzt der Aufrufer
        local onArrive = not self.arrivedAt and self.probe and self.probe.onArrive
        if onArrive then
            self.arrivedAt = now
            if ONE.Sound and ONE.Sound.PlayAlert and not (ONE.FeatureOn and not ONE:FeatureOn("nav.arriveSound")) then
                pcall(ONE.Sound.PlayAlert, ONE.Sound, "arriveArea")
            end
            pcall(onArrive)
            return
        end
        if not self.arrivedAt then
            self.arrivedAt = now
            if self.probe and not self.probe.corpse then
                ONE:Print(T("Angekommen: %s", self.probe.name))
                if ONE.Sound and ONE.Sound.PlayAlert and not (ONE.FeatureOn and not ONE:FeatureOn("nav.arriveSound")) then
                    pcall(ONE.Sound.PlayAlert, ONE.Sound, Arrow.ArriveSound(self.probe))
                end
            end
        end
    end
    if not (self.arrivedAt and self.probe) or self.probe.corpse then return end
    -- Quest-Ziele der Fuehrung (arrive gesetzt): nie von selbst ausblenden – die Fuehrung schaltet nach Abgeben/
    -- Annehmen weiter (Spieltest 07.12.2026: „wenn er denkt, dass man am ziel ist (questgeber) verschwindet er ganz“;
    -- danach kam er fuer denselben Schritt nie wieder). Wieder weggegangen: Ankunft gilt nicht mehr.
    if self.probe.arrive then
        if distance and distance > self.leaveDistance then self.arrivedAt = nil end
        return
    end
    if self.probe.service and self.resume then
        -- erst zurueck, wenn man den Abstecher wieder verlaesst (fertig eingekauft, gelernt …)
        if distance and distance > self.leaveDistance then self:Resume() end
        return
    end
    if now - self.arrivedAt >= self.arrivedHold then self:Stop() end
end

-- Zielgebiet (Quest-Ziele): naechster Spawnpunkt {c, x, y} auf dem Kontinent des Spielers und seine Entfernung
Arrow.areaRadius = 100
function Arrow.AreaNearest(area, pc, px, py)
    if type(area) ~= "table" or not pc then return nil end
    local best, bd
    for _, a in ipairs(area) do
        if a[1] == pc then
            local d = (a[2] - px) ^ 2 + (a[3] - py) ^ 2
            if not bd or d < bd then best, bd = a, d end
        end
    end
    if best then return best, math.sqrt(bd) end
end

-- Farbe: je naeher, desto gruener (die letzten 100 Yards)
function Arrow.NearColor(distance)
    if type(distance) ~= "number" or distance >= 100 then return 1, 1, 1 end
    local t = 1 - math.max(0, distance) / 100
    return 1 - .65 * t, 1, 1 - .65 * t
end

function Arrow:Stop(reason)
    self:CancelDelegate()
    self.active = false
    self.target, self.lastPeer, self.state, self.probe = nil, nil, nil, nil
    self.route, self.routeTried = nil, nil
    self.arrivedAt, self.resume = nil, nil
    if self.frame then self.frame:Hide() end
    if reason then ONE:Print(reason) end
end

function Arrow:CurrentPeer()
    local now = Clock()
    if self.probe then
        self.probe.seen = now
        return self.probe, 0
    end
    local guildModule = ONE.modules and ONE.modules.guild
    local peer = guildModule and guildModule.GetPeer and guildModule:GetPeer(self.target)
    if peer then
        self.lastPeer, self.lastPeerAt = peer, now
        return peer, now - (peer.seen or now)
    end
    -- Letzte Position nur im Arbeitsspeicher, hoechstens 5 Minuten.
    if self.lastPeer and now - (self.lastPeer.seen or self.lastPeerAt) <= self.keepLost then
        return self.lastPeer, now - (self.lastPeer.seen or self.lastPeerAt), true
    end
end

function Arrow:Refresh()
    if not self.active then return end
    local Travel = nav.Travel
    local ended = self:DelegateEnded()
    if ended then
        -- In Shortest Path Forever beendet/ersetzt: unser (unsichtbarer) Pfeil hoert auch auf
        self:SetDelegated(false) -- dort schon beendet: nicht nochmal abbrechen, Pfeil fuer spaeter wieder sichtbar
        self.resume = nil
        self:Stop()
        return
    end
    local peer, age, lost = self:CurrentPeer()
    -- Gildenmitglied: Weg alle paar Sekunden neu planen lassen, wenn es sich deutlich bewegt hat
    if not self.probe and peer and peer.mapID and self.SPF() then
        local now, sent = Clock(), self.peerSent
        local moved = not sent or sent.mapID ~= peer.mapID or math.abs((sent.x or 0) - (peer.x or 0)) + math.abs((sent.y or 0) - (peer.y or 0)) > .01
        if moved and (not sent or now - sent.at >= 5) then
            self.peerSent = {mapID = peer.mapID, x = peer.x, y = peer.y, at = now}
            self:SetDelegated(self:Delegate(peer.mapID, peer.x, peer.y, T("Zu %s", ShortName(peer.name))))
        end
    end
    if not peer then
        self:Stop(T("Navi beendet: keine Position von %s seit über 5 Minuten.", ShortName(self.target)))
        return
    end
    local pc, px, py = Travel.PlayerWorld()
    local tc, tx, ty
    if peer.world then tc, tx, ty = peer.world[1], peer.world[2], peer.world[3]
    else tc, tx, ty = Travel.World(peer.mapID, peer.x, peer.y) end
    local player = pc and {continent = pc, x = px, y = py} or nil
    -- Quest-Ziel als Gebiet: zum naechsten Spawnpunkt; mittendrin keine Wegfuehrung mehr
    local spot, spotDist = self.AreaNearest(self.probe and self.probe.area, pc, px, py)
    if spot then tc, tx, ty = spot[1], spot[2], spot[3] end
    local target = tc and {continent = tc, x = tx, y = ty} or nil
    if spot and spotDist <= self.areaRadius then
        self.route = nil
        self.state = {player = player, target = target, advice = {kind = "area", distance = spotDist}}
        self.title:SetText(TitleOf(self.probe, peer.name))
        self.distance:SetText(Travel.FormatDistance(spotDist))
        if self.arrow and self.arrow.SetVertexColor then self.arrow:SetVertexColor(Arrow.NearColor(spotDist)) end
        if self.probe and self.probe.patrol then
            self.hint:SetText(T("Auf seinem Laufweg"))
            self.tip:SetText(T("Läuft hier hin und her · halte Ausschau"))
        else
            self.hint:SetText(T("Im Zielgebiet"))
            self.tip:SetText(T("Ziele sind hier in der Nähe · Richtung zum nächsten"))
        end
        return
    end
    -- echter Laufweg (Wegenetz), wenn der gemerkte Weg zu diesem Ziel fuehrt
    local walk
    local r = self.route
    if r and target and r.length and r.tx and math.abs(r.tx - target.x) < 60 and math.abs(r.ty - target.y) < 60 then walk = r.length end
    local advice = Travel.Advice(player, target, nav.Flights:Nodes(), nav.Flights:Known(), walk)
    -- Anderer Kontinent: erst zum Zeppelin/Schiff (Etappe 1), drueben automatisch weiter
    local leg = Travel.Departure and Travel.Departure(player, target)
    if leg then
        target = {continent = leg.continent, x = leg.x, y = leg.y}
        advice = {kind = "leg", distance = leg.distance,
            text = leg.distance < 40 and T("Am Abflugort – warte auf Zeppelin oder Schiff.") or T("Etappe 1: %s", T(leg.name)),
            tip = T("Drüben zeigt der Pfeil weiter zum Ziel.")}
    end
    -- Wegenetz (ONE_Routes): dem vorab berechneten Laufweg folgen – zum Ziel bzw. zum Flugmeister/Abflugort.
    -- Der Pfeil zeigt dann auf die nächste Abbiegung, die Entfernung ist der Restweg.
    local steer = self:SteerRoute(player, target, advice)
    if steer then
        target = {continent = player.continent, x = steer.x, y = steer.y}
        advice = {kind = advice.kind, text = advice.text, tip = advice.tip, from = advice.from, to = advice.to,
            distance = steer.rest, routed = true, final = advice}
    end
    self.state = {player = player, target = target, advice = advice}
    local where = ""
    local guildModule = ONE.modules.guild
    if not self.probe and guildModule and guildModule.DescribePeer then
        local d = guildModule:DescribePeer(peer)
        where = d.place or d.region or d.map or ""
    end
    self.title:SetText(TitleOf(self.probe, peer.name) .. (where ~= "" and (" · " .. where) or ""))
    if advice.distance then
        self.distance:SetText(Travel.FormatDistance(advice.distance))
    elseif player and target and player.continent == target.continent then
        self.distance:SetText(Travel.FormatDistance(Travel.Distance(px, py, tx, ty)))
    else
        self.distance:SetText("")
    end
    local dist = advice.distance
    if not dist and player and target and player.continent == target.continent then dist = Travel.Distance(px, py, tx, ty) end
    if self.arrow and self.arrow.SetVertexColor then self.arrow:SetVertexColor(Arrow.NearColor(dist)) end
    self.hint:SetText(T(advice.text or ""))
    local tip = advice.tip
    if lost or (age and age > self.staleAfter) then
        tip = (lost and T("Position vor %d s (zuletzt gesehen)", math.floor(age or 0)) or T("Position vor %d s", math.floor(age or 0)))
            .. (tip and (" · " .. tip) or "")
    end
    if self.resume and self.probe and self.probe.service then
        tip = T("Danach weiter zu %s", self.resume.peer and ShortName(self.resume.peer) or self.resume.name) .. (tip and (" · " .. tip) or "")
    end
    self.tip:SetText((tip and (tip .. " · ") or "") .. (advice.routed and T("Folge dem Weg") or T("Richtung, keine Wegführung")))
    self:CheckArrival(advice, dist)
end

function Arrow:Rotate(elapsed)
    local s = self.state
    -- am Ziel zeigt die Spitze weiter auf die Stelle (Questgeber stehen nicht immer genau auf dem Punkt), nur ganz nah
    -- (Arrow.pointMin Yards) nicht mehr – da dreht die Richtung sonst wild
    local adv = s and s.advice
    if not (s and s.player and s.target and s.player.continent == s.target.continent)
        or (adv and adv.kind == "arrived" and not (self.probe and self.probe.arrive and (adv.distance or 0) > self.pointMin)) then
        self.arrow:Hide() self.shownAngle = nil
        return
    end
    local facing = nav.Travel.Facing()
    local pc, px, py = nav.Travel.PlayerWorld()
    if not facing or not pc then
        self.arrow:Hide() self.shownAngle = nil
        return
    end
    s.player.x, s.player.y = px, py
    -- Wegenetz: zwischen zwei Refresh-Läufen schon zur nächsten Abbiegung weiterschalten
    if s.advice and s.advice.routed and self.route and nav.Routes then
        local p = nav.Routes:Next(self.route, px, py, true)
        if p then s.target.x, s.target.y = p.x, p.y end
    end
    local angle = nav.Travel.ArrowAngle(px, py, s.target.x, s.target.y, facing)
    self.shownAngle = Arrow.Smooth(self.shownAngle, angle, elapsed, self.smoothRate)
    if self.arrow.SetRotation then self.arrow:SetRotation(self.shownAngle) end
    self.arrow:Show()
end

-- Gezeigten Winkel weich zum Ziel fuehren (kuerzester Weg ueber +-pi); ohne elapsed (Start) sofort springen
function Arrow.Smooth(shown, target, elapsed, rate)
    if not shown or not elapsed or elapsed <= 0 or elapsed > .5 then return target end
    local tau = math.pi * 2
    local d = (target - shown) % tau
    if d > math.pi then d = d - tau end
    local k = 1 - math.exp(-(rate or 14) * elapsed)
    local a = shown + d * k
    a = a % tau
    if a > math.pi then a = a - tau end
    return a
end

function Arrow:OnUpdate(elapsed)
    if not self.active then return end
    self.refreshElapsed = self.refreshElapsed + elapsed
    self.rotateElapsed = self.rotateElapsed + elapsed
    if self.refreshElapsed >= self.refreshEvery then
        self.refreshElapsed = 0
        self:Refresh()
        if not self.active then return end
        if nav.Companion then nav.Companion:Update(self.companion, Clock()) end
    end
    if self.rotateElapsed >= self.rotateEvery then
        local dt = self.rotateElapsed
        self.rotateElapsed = 0
        self:Rotate(dt)
    end
end
