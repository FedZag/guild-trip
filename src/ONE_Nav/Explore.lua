-- Guild Trip Erkunden (09.12.2026, Nutzer: „Azeroth entdecken“ bringt einen Legacy-Punkt – zeigen, was fehlt).
-- Liest den Erfolg „Azeroth entdecken“ (62053) samt Kontinenten, Gebieten und Orten aus dem Spiel:
-- Teilziel Art 8 = weiterer Erfolg (Kontinent/Gebiet), Art 43 = Ort (Kartenteil). Ob ein Ort entdeckt ist, sagt
-- allein das Spiel; die Lage der Orte kommt aus ExploreData.lua (Forever-Spieldaten, scripts/build_explore_data.py).
-- Neuer Ort entdeckt: eine Chatzeile mit dem Stand des Gebiets (Schalter Optionen › Navi › Erkunden).
-- Die Ortsliste (E:Items) zeigt seit 09.12.2026 Klassisch › Erkunden (ONE_Core/Legacy.lua), nicht mehr das Navi.
local _, nav = ...
local ONE = _G.ProjectONE
-- Uebersetzung (ONE.T); ohne Sprachmodul bleibt der deutsche Text.
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end

local E = {ROOT = 62053, KIND_ACHIEVEMENT = 8, KIND_PLACE = 43, DELAY = 2}
nav.Explore = E

local function Available()
    return type(GetAchievementNumCriteria) == "function" and type(GetAchievementCriteriaInfo) == "function"
end
E.Available = Available

local function Criteria(id)
    local list = {}
    local ok, n = pcall(GetAchievementNumCriteria, id)
    for j = 1, (ok and tonumber(n)) or 0 do
        local okC, name, kind, done, _, _, _, _, asset = pcall(GetAchievementCriteriaInfo, id, j)
        if okC then list[#list + 1] = {name = type(name) == "string" and name or "", kind = kind, done = done == true, asset = asset} end
    end
    return list
end

local function AchievementName(id)
    if type(GetAchievementInfo) ~= "function" then return nil end
    local ok, _, name = pcall(GetAchievementInfo, id)
    return ok and type(name) == "string" and name or nil
end

-- Orte eines Gebiets (Teilziele Art 43) mit Lage
local function Places(id)
    local pos = nav.EXPLORE_POS or {}
    local out = {}
    for _, c in ipairs(Criteria(id)) do
        if c.kind == E.KIND_PLACE then
            local p = pos[tonumber(c.asset) or -1]
            out[#out + 1] = {name = c.name, overlay = c.asset, done = c.done,
                mapID = p and p[1], x = p and p[2], y = p and p[3]}
        end
    end
    return out
end

local function Count(zone)
    local n = 0
    for _, p in ipairs(zone.places) do if p.done then n = n + 1 end end
    zone.found, zone.total = n, #zone.places
    for _, p in ipairs(zone.places) do if not zone.mapID and p.mapID then zone.mapID = p.mapID end end
end

-- Ganzer Baum: {zones = {...}, byMap = {[UiMapID] = zone}, found, total, zonesDone}
-- zone = {id, name, continent, mapID, places = {{name, done, mapID, x, y}}, found, total}
function E:Scan()
    if not Available() then self.data = nil return nil end
    local data = {zones = {}, byMap = {}, byID = {}}
    local seen = {}
    local function Walk(id, label, continent, depth)
        if seen[id] or depth > 4 then return end
        seen[id] = true
        local crit = Criteria(id)
        local places = false
        for _, c in ipairs(crit) do if c.kind == E.KIND_PLACE then places = true break end end
        if places then
            local zone = {id = id, name = label or AchievementName(id) or "?", continent = continent, places = Places(id)}
            Count(zone)
            data.zones[#data.zones + 1] = zone
            data.byID[id] = zone
            if zone.mapID then data.byMap[zone.mapID] = zone end
            return
        end
        for _, c in ipairs(crit) do
            if c.kind == E.KIND_ACHIEVEMENT and tonumber(c.asset) then
                -- unter der Wurzel: Kontinente; darunter erben die Gebiete den Kontinent
                local name = c.name ~= "" and c.name or AchievementName(c.asset)
                Walk(tonumber(c.asset), name, depth == 0 and name or continent, depth + 1)
            end
        end
    end
    Walk(self.ROOT, nil, nil, 0)
    self.data = data
    self:Totals()
    return data
end

function E:Totals()
    local d = self.data
    if not d then return end
    d.found, d.total, d.zonesDone = 0, 0, 0
    for _, z in ipairs(d.zones) do
        d.found, d.total = d.found + z.found, d.total + z.total
        if z.total > 0 and z.found == z.total then d.zonesDone = d.zonesDone + 1 end
    end
end

function E:Data()
    if not self.data then self:Scan() end
    return self.data
end

-- Gebiet, in dem der Spieler steht (nur Gebiete aus dem Erfolg)
function E.PlayerMap()
    if not (C_Map and C_Map.GetBestMapForUnit) then return nil end
    local ok, id = pcall(C_Map.GetBestMapForUnit, "player")
    return ok and tonumber(id) or nil
end
function E:CurrentZone()
    local d = self:Data()
    local m = E.PlayerMap()
    if not (d and m) then return nil end
    if d.byMap[m] then return d.byMap[m] end
    -- Unterkarte (Hoehle, Stadt im Gebiet): Elternkarte versuchen
    local info = C_Map.GetMapInfo and select(2, pcall(C_Map.GetMapInfo, m))
    local parent = type(info) == "table" and info.parentMapID
    return parent and d.byMap[parent] or nil
end

-- Ein Gebiet neu lesen; gibt die neu entdeckten Orte zurueck
function E:RefreshZone(zone)
    if not (zone and Available()) then return {} end
    local before = {}
    for _, p in ipairs(zone.places) do before[p.name] = p.done end
    zone.places = Places(zone.id)
    Count(zone)
    local fresh = {}
    for _, p in ipairs(zone.places) do if p.done and before[p.name] == false then fresh[#fresh + 1] = p end end
    self:Totals()
    return fresh
end

-- Liste der fehlenden Orte (Klassisch › Erkunden, bis 09.12.2026 Navi › Erkunden).
-- Auswahl: "here" = dieses Gebiet, "continent" = dieser Kontinent, "zones" = je Gebiet eine Zeile.
function E:Filter()
    local db = ONE.db and type(ONE.db.nav) == "table" and ONE.db.nav
    local v = db and db.exploreFilter
    return (v == "continent" or v == "zones") and v or "here"
end
function E:SetFilter(value)
    if not ONE.db then return end
    ONE.db.nav = type(ONE.db.nav) == "table" and ONE.db.nav or {}
    ONE.db.nav.exploreFilter = value
end
function E.FilterOptions()
    return {{value = "here", text = "Fehlt: dieses Gebiet"}, {value = "continent", text = "Fehlt: dieser Kontinent"},
        {value = "zones", text = "Alle Gebiete"}}
end

-- Zeilen {name, info, dist, distText, go, zone, next}; nach Entfernung, das eigene Gebiet zuerst
function E:Items()
    local items = {}
    local data = self:Data()
    local Page = nav.Page
    if not (data and Page and Page.Distance) then return items end
    local here = self:CurrentZone()
    local filter = self:Filter()
    local function Place(p, zone)
        local item = {name = p.name, info = ("%s · %d/%d"):format(zone.name, zone.found, zone.total)}
        if p.mapID and p.x and p.y then
            item.dist, item.distText = Page.Distance(nav.Travel.World(p.mapID, p.x, p.y))
            item.go = function() nav.Arrow:StartPoint(p.name, p.mapID, p.x, p.y, {prefix = "Zu %s"}) end
        end
        return item
    end
    if filter == "zones" then
        for _, zone in ipairs(data.zones) do
            local best
            for _, p in ipairs(zone.places) do
                if not p.done then
                    local it = Place(p, zone)
                    if it.go and (not best or (it.dist and (not best.dist or it.dist < best.dist))) then best = it end
                end
            end
            local complete = zone.total > 0 and zone.found == zone.total
            local item = {name = zone.name, zone = zone, first = zone == here,
                info = complete and T("komplett erkundet") or T("%d/%d entdeckt", zone.found, zone.total)}
            if best then item.dist, item.distText, item.go, item.next = best.dist, best.distText, best.go, best.name end
            items[#items + 1] = item
        end
    else
        local continent = here and here.continent
        for _, zone in ipairs(data.zones) do
            if (filter == "here" and zone == here) or (filter == "continent" and (not continent or zone.continent == continent)) then
                for _, p in ipairs(zone.places) do
                    if not p.done then items[#items + 1] = Place(p, zone) end
                end
            end
        end
    end
    return Page.SortByDistance(items)
end

function E:ChatOn() return not ONE.FeatureOn or ONE:FeatureOn("nav.exploreChat") end

-- Nach einem Ortswechsel: Gebiet neu lesen und neue Orte melden
function E:Check()
    if not self.data then self:Scan() return end   -- erster Blick: nur merken, nichts melden
    local zone = self:CurrentZone()
    if not zone then return end
    local fresh = self:RefreshZone(zone)
    if #fresh == 0 then return end
    if self:ChatOn() then
        for _, p in ipairs(fresh) do
            ONE:Print(T("Erkundet: %s – %s %d/%d", p.name, zone.name, zone.found, zone.total))
        end
        if zone.found == zone.total then
            ONE:Print(T("%s ist komplett erkundet! Azeroth entdecken: %d/%d Gebiete.", zone.name, self.data.zonesDone, #self.data.zones))
        end
    end
    self:RefreshMap()
    if ONE.UI and ONE.UI.frame and ONE.UI.frame.IsShown and ONE.UI.frame:IsShown() and ONE.UI.Refresh then ONE.UI:Refresh() end
end

-- ===== Weltkarte: noch nicht entdeckte Orte (Nutzer 09.12.2026 „Ja, bauen“) =====
-- Nur auf der Karte des Gebiets selbst (auf dem Kontinent waeren es Hunderte). Klick: Navi hin.
-- Schalter: Optionen › Navi › Erkunden › „Fehlende Orte auf der Weltkarte“.
E.PIN_SIZE = 16
E.PIN_TEX = "Interface\\AddOns\\ONE_Nav\\Textures\\ExplorePlace"
E.pins = {}

function E:MapOn() return not ONE.FeatureOn or ONE:FeatureOn("nav.exploreMap") end

-- fehlende Orte mit Lage auf der Karte viewed: {{place, zone}}
function E:MapPoints(viewed)
    local d = viewed and self:Data()
    local zone = d and d.byMap[viewed]
    local out = {}
    if not zone then return out end
    for _, p in ipairs(zone.places) do
        if not p.done and p.mapID == viewed and p.x and p.y then out[#out + 1] = {place = p, zone = zone} end
    end
    return out
end

local function PinTooltip(pin)
    local pt = pin.point
    if not (GameTooltip and pt) then return end
    GameTooltip:SetOwner(pin, "ANCHOR_RIGHT")
    GameTooltip:SetText(pt.place.name, 1, .82, 0)
    GameTooltip:AddLine(T("Noch nicht entdeckt – %s %d/%d", pt.zone.name, pt.zone.found, pt.zone.total), 1, 1, 1, true)
    GameTooltip:AddLine(T("Zählt für „Azeroth entdecken“."), .7, .7, .7)
    GameTooltip:AddLine(T("Klick: Navi starten"), .6, .8, 1)
    GameTooltip:Show()
end

local function NewPin(parent)
    local pin = CreateFrame("Frame", nil, parent)
    pin:SetSize(E.PIN_SIZE, E.PIN_SIZE)
    pin:EnableMouse(true)
    pin.icon = pin:CreateTexture(nil, "ARTWORK")
    pin.icon:SetAllPoints()
    pin.icon:SetTexture(E.PIN_TEX)
    pin:SetScript("OnEnter", PinTooltip)
    pin:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    pin:SetScript("OnMouseUp", function(self, button)
        local pt = self.point
        if button == "LeftButton" and pt and nav.Arrow then
            nav.Arrow:StartPoint(pt.place.name, pt.place.mapID, pt.place.x, pt.place.y, {prefix = "Zu %s"})
        end
    end)
    return pin
end

function E:RefreshMap()
    local map = _G.WorldMapFrame
    local pool = self.pins
    local function HideAll() for _, pin in ipairs(pool) do pin:Hide() end end
    if not (map and map.IsShown and map:IsShown()) or not self:MapOn() or not Available()
        or (ONE.IsEnabled and not ONE:IsEnabled("nav")) then return HideAll() end
    local canvas = (map.GetCanvas and map:GetCanvas()) or (map.ScrollContainer and map.ScrollContainer.Child)
    local viewed = map.GetMapID and map:GetMapID() or map.mapID
    local w, h = canvas and canvas:GetWidth(), canvas and canvas:GetHeight()
    if not (canvas and viewed and w and h and w > 0 and h > 0) then return HideAll() end
    local n = 0
    for _, pt in ipairs(self:MapPoints(viewed)) do
        n = n + 1
        local pin = pool[n] or NewPin(canvas)
        pool[n] = pin
        if pin:GetParent() ~= canvas then pin:SetParent(canvas) end
        -- unter den Quest-Symbolen (+40), ueber der Karte
        pin:SetFrameLevel((canvas.GetFrameLevel and canvas:GetFrameLevel() or 1) + 35)
        pin:ClearAllPoints()
        pin:SetPoint("CENTER", canvas, "TOPLEFT", pt.place.x * w, -pt.place.y * h)
        pin.point = pt
        pin:Show()
    end
    for i = n + 1, #pool do pool[i]:Hide() end
end

function E:Schedule()
    if self.pending then return end
    self.pending = true
    local function Run() E.pending = nil E:Check() end
    if C_Timer and C_Timer.After then C_Timer.After(E.DELAY, Run) else Run() end
end

function E:Initialize()
    if self.events or not Available() then return end
    local f = CreateFrame("Frame")
    for _, ev in ipairs({"ZONE_CHANGED", "ZONE_CHANGED_INDOORS", "ZONE_CHANGED_NEW_AREA", "PLAYER_ENTERING_WORLD"}) do
        pcall(f.RegisterEvent, f, ev)
    end
    f:SetScript("OnEvent", function() E:Schedule() end)
    self.events = f
    local wm = _G.WorldMapFrame
    if wm and wm.HookScript then wm:HookScript("OnShow", function() E:RefreshMap() end) end
    if wm and type(hooksecurefunc) == "function" and type(wm.OnMapChanged) == "function" then
        hooksecurefunc(wm, "OnMapChanged", function() E:RefreshMap() end)
    end
end
