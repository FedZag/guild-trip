-- Guild Trip Sammeln (Nutzer 09.12.2026 „Ja, so bauen“): wo es Kraeuter und Erze gibt – Navi › Sammeln.
-- Fundstellen aus GatherData.lua (QuestieDB Forever, scripts/build_gather_data.lua). Guild Trip sammelt nie selbst:
-- es zeigt Gebiete und Fundstellen, der Pfeil fuehrt hin, einsammeln tust du per Klick.
-- * Auswahl: Art (Kraeuter/Erze) und Sorte; ohne eigene Wahl die beste Sorte, die dein Beruf schon schafft.
-- * Liste: eine Zeile je Gebiet mit Zahl der Fundstellen und Entfernung zur naechsten.
-- * Sammelrunde (Schalter nav.gatherRound, Standard aus): nach jeder Fundstelle zeigt der Pfeil zur naechsten.
-- * Weltkarte (Schalter nav.gatherMap): Fundstellen der gewaehlten Sorte, sobald du selbst eine Sorte gewaehlt hast.
local _, nav = ...
local ONE = _G.ProjectONE
-- Uebersetzung (ONE.T); ohne Sprachmodul bleibt der deutsche Text.
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end

local G = {PIN_SIZE = 14, KINDS = {"herb", "ore"}}
nav.Gather = G
G.TEX = {herb = "Interface\\AddOns\\ONE_Nav\\Textures\\GatherHerb", ore = "Interface\\AddOns\\ONE_Nav\\Textures\\GatherOre"}
G.KIND_LABEL = {herb = "Kräuter", ore = "Erze"}
-- Berufe: Fertigkeitslinie (GetProfessionInfo, 7. Wert) bzw. Name
G.SKILL_LINE = {herb = 182, ore = 186}
G.PROF_NAMES = {herb = {["Kräuterkunde"] = true, ["Herbalism"] = true}, ore = {["Bergbau"] = true, ["Mining"] = true}}

local function Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local r = {pcall(fn, ...)}
    if r[1] then return unpack(r, 2, math.max(2, table.maxn(r))) end return nil
end
local function Secret(v) return type(issecretvalue) == "function" and issecretvalue(v) or false end

function G.Nodes() return nav.GATHER or {} end
function G.Available() return #G.Nodes() > 0 end

-- Name in der Spielsprache (Deutsch oder Englisch)
function G.Name(node)
    local loc = type(GetLocale) == "function" and GetLocale() or "deDE"
    return (loc == "deDE" and node.de) or node.en or node.de or "?"
end

local function DB()
    if not ONE.db then G.tmp = G.tmp or {} return G.tmp end
    ONE.db.nav = type(ONE.db.nav) == "table" and ONE.db.nav or {}
    return ONE.db.nav
end

-- Fertigkeit im passenden Beruf (nil = Beruf nicht gelernt oder nicht lesbar)
function G.Skill(kind)
    local list = {Call(_G.GetProfessions)}
    for i = 1, math.max(1, table.maxn(list)) do
        local index = list[i]
        if type(index) == "number" and not Secret(index) then
            local name, _, rank, _, _, _, line = Call(_G.GetProfessionInfo, index)
            if not (Secret(name) or Secret(rank) or Secret(line)) and type(rank) == "number"
                and (line == G.SKILL_LINE[kind] or G.PROF_NAMES[kind][name or ""]) then
                return rank
            end
        end
    end
    return nil
end

-- Sorten einer Art, nach noetiger Fertigkeit (neue Forever-Sorten zuletzt)
function G.List(kind)
    local out = {}
    for _, n in ipairs(G.Nodes()) do if n.kind == kind then out[#out + 1] = n end end
    table.sort(out, function(a, b)
        if (a.skill ~= nil) ~= (b.skill ~= nil) then return a.skill ~= nil end
        if a.skill and b.skill and a.skill ~= b.skill then return a.skill < b.skill end
        return G.Name(a) < G.Name(b)
    end)
    return out
end
function G.ByKey(key)
    for _, n in ipairs(G.Nodes()) do if n.key == key then return n end end
end

function G:Kind()
    local k = DB().gatherKind
    if k == "herb" or k == "ore" then return k end
    -- ohne Wahl: der Beruf, den die Figur hat (Bergbau, sonst Kraeuter)
    if not G.Skill("herb") and G.Skill("ore") then return "ore" end
    return "herb"
end
function G:SetKind(kind)
    if kind ~= "herb" and kind ~= "ore" then return end
    local db = DB()
    if db.gatherKind ~= kind then db.gatherKind = kind db.gatherNode = nil end
    self:RefreshMap()
end

-- Punkte-Farbe wie im Spiel (Classic-Regeln fuer Sammelberufe): rot = Fertigkeit zu niedrig, orange = sicherer
-- Punkt (bis +25), gelb = meist (bis +50), gruen = selten (bis +100), grau = keine Punkte mehr
G.COLORS = {red = "ff2020", orange = "ff8040", yellow = "ffff00", green = "40c040", grey = "808080"}
G.COLOR_TEXT = {red = "rot: Fertigkeit zu niedrig", orange = "orange: sicherer Punkt", yellow = "gelb: meist ein Punkt",
    green = "grün: selten ein Punkt", grey = "grau: keine Punkte mehr"}
function G.Color(node, skill)
    if not (node and node.skill and skill) then return nil end
    local d = skill - node.skill
    if d < 0 then return "red" end
    if d < 25 then return "orange" end
    if d < 50 then return "yellow" end
    if d < 100 then return "green" end
    return "grey"
end
-- seltene Vorkommen (erscheinen nur ab und zu an den Stellen anderer): nie als Vorschlag zum Punkten
G.RARE = {["Silver Vein"] = true, ["Gold Vein"] = true, ["Truesilver Deposit"] = true, ["Black Lotus"] = true}

-- Vorschlag zum Punkten: zuerst orange (sicherer Punkt), sonst gelb – jeweils die Sorte mit den meisten
-- Fundstellen; sonst die hoechste, die der Beruf schafft
function G.Suggest(kind, skill)
    local list = G.List(kind)
    if not skill then return list[1] end
    local best, top = {}, nil
    for _, x in ipairs(list) do
        local c = G.Color(x, skill)
        if c and c ~= "red" and not G.RARE[x.key] then
            top = x
            if c == "orange" or c == "yellow" then
                local n = G.Count(x)
                if not best[c] or n > best[c][2] then best[c] = {x, n} end
            end
        end
    end
    return (best.orange or best.yellow or {})[1] or top or list[1]
end

-- gewaehlte Sorte; ohne eigene Wahl der Vorschlag zum Punkten (G.Suggest)
function G:Selected()
    local kind = self:Kind()
    local n = G.ByKey(DB().gatherNode)
    if n and n.kind == kind then return n, true end
    return G.Suggest(kind, G.Skill(kind)), false
end
-- zurueck zum Vorschlag (eigene Wahl vergessen, Karte ohne Marken)
function G:ClearSelected()
    DB().gatherNode = nil
    self:RefreshMap()
end
function G:SetSelected(key)
    local n = G.ByKey(key)
    if not n then return end
    local db = DB()
    db.gatherNode, db.gatherKind = n.key, n.kind
    self:RefreshMap()
end

-- Auswahl-Listen (Kit:Dropdown)
function G.KindOptions()
    return {{value = "herb", text = T("Kräuter")}, {value = "ore", text = T("Erze")}}
end
-- Sorten mit Punkte-Farbe zur eigenen Fertigkeit; zuerst „Vorschlag zum Punkten“
G.AUTO = "__suggest"
function G:NodeOptions()
    local kind = self:Kind()
    local skill = G.Skill(kind)
    local out = {{value = G.AUTO, text = T("Vorschlag zum Punkten")}}
    for _, n in ipairs(G.List(kind)) do
        local text = n.skill and T("%s (ab %d)", G.Name(n), n.skill) or T("%s (neu in Forever)", G.Name(n))
        local c = G.Color(n, skill)
        if c then text = "|cff" .. G.COLORS[c] .. text .. "|r" end
        out[#out + 1] = {value = n.key, text = text}
    end
    return out
end
-- Wert der Auswahl: die eigene Wahl oder „Vorschlag“
function G:OptionValue()
    local n, chosen = self:Selected()
    return chosen and n and n.key or G.AUTO
end
function G:SetOption(v)
    if v == G.AUTO then self:ClearSelected() else self:SetSelected(v) end
end

-- Fundstellen einer Karte {{x, y}, …} (0–1), zwischengespeichert
G.cache = setmetatable({}, {__mode = "k"})
function G.Points(node, mapID)
    local s = node and node.maps and node.maps[mapID]
    if not s then return {} end
    local c = G.cache[node]
    if not c then c = {} G.cache[node] = c end
    if c[mapID] then return c[mapID] end
    local pts = {}
    for i = 1, #s - 5, 6 do
        pts[#pts + 1] = {tonumber(s:sub(i, i + 2)) / 1000, tonumber(s:sub(i + 3, i + 5)) / 1000}
    end
    c[mapID] = pts
    return pts
end
function G.Count(node)
    local n, maps = 0, 0
    for _, s in pairs(node and node.maps or {}) do n = n + math.floor(#s / 6) maps = maps + 1 end
    return n, maps
end

local function MapName(mapID)
    local info = _G.C_Map and Call(_G.C_Map.GetMapInfo, mapID)
    return type(info) == "table" and type(info.name) == "string" and info.name or ("#" .. mapID)
end
G.MapName = MapName

-- Weltlage einer Fundstelle (einmal je Stelle gerechnet; false = keine)
local function World(p, mapID)
    if p.wc == nil then
        local c, x, y = nav.Travel.World(mapID, p[1], p[2])
        p.wc, p.wx, p.wy = c or false, x, y
    end
    return p.wc, p.wx, p.wy
end

-- naechste Fundstelle einer Karte zum Spieler: Nummer, Abstand (nil = anderer Kontinent/unbekannt), Text.
-- skip = schon besuchte Stellen (Sammelrunde)
function G.Nearest(node, mapID, skip)
    local Travel = nav.Travel
    local pc, px, py = Travel.PlayerWorld()
    local best, bestD, other
    for i, p in ipairs(G.Points(node, mapID)) do
        if not (skip and skip[i]) then
            local c, x, y = World(p, mapID)
            local d = (c and pc and c == pc) and Travel.Distance(px, py, x, y) or nil
            if c and pc and c ~= pc then other = true end
            if not best or (d and (not bestD or d < bestD)) then best, bestD = i, d end
        end
    end
    local text = bestD and Travel.FormatDistance(bestD) or (other and T("anderer Kontinent")) or ""
    return best, bestD, text
end

-- Gebiete der Sorte: {name, info, dist, distText, go, mapID, count, first}
function G:Zones(node)
    local items = {}
    if not node then return items end
    local Page, Travel = nav.Page, nav.Travel
    local here = Travel.PlayerMapPosition and Travel.PlayerMapPosition()
    for mapID in pairs(node.maps) do
        local count = #G.Points(node, mapID)
        local _, d, text = G.Nearest(node, mapID)
        items[#items + 1] = {name = MapName(mapID), mapID = mapID, count = count, first = mapID == here,
            info = count == 1 and T("1 Fundstelle") or T("%d Fundstellen", count), dist = d, distText = text,
            gather = node, go = function() G:Start(node, mapID) end}
    end
    if Page and Page.SortByDistance then return Page.SortByDistance(items) end
    return items
end

-- ===== Pfeil: zur naechsten Fundstelle, mit Sammelrunde weiter von Stelle zu Stelle =====
function G:RoundOn() return ONE.FeatureOn and ONE:FeatureOn("nav.gatherRound") or false end

function G:Go(node, mapID, i, round)
    local p = G.Points(node, mapID)[i]
    if not (p and nav.Arrow) then return false end
    local opts = {prefix = "Zu %s"}
    if round then opts.onArrive = function() G:Next() end end
    return nav.Arrow:StartPoint(G.Name(node), mapID, p[1], p[2], opts)
end

function G:Start(node, mapID)
    local i = G.Nearest(node, mapID)
    if not i then return false end
    if self:RoundOn() then
        self.round = {node = node, mapID = mapID, visited = {[i] = true}, total = #G.Points(node, mapID)}
        ONE:Print(T("Sammelrunde: %s in %s – %d Fundstellen. Der Pfeil zeigt nach jeder zur nächsten.",
            G.Name(node), MapName(mapID), self.round.total))
        return self:Go(node, mapID, i, true)
    end
    self.round = nil
    return self:Go(node, mapID, i, false)
end

-- Sammelrunde: angekommen -> naechste noch nicht besuchte Fundstelle im selben Gebiet
function G:Next()
    local r = self.round
    if not r then return end
    local i = G.Nearest(r.node, r.mapID, r.visited)
    if not i then
        self.round = nil
        if nav.Arrow then nav.Arrow:Stop(T("Sammelrunde fertig: alle %d Fundstellen in %s abgelaufen.", r.total, MapName(r.mapID))) end
        return
    end
    r.visited[i] = true
    self:Go(r.node, r.mapID, i, true)
end

-- ===== Weltkarte: Fundstellen der gewaehlten Sorte =====
G.pins = {}
function G:MapOn() return not ONE.FeatureOn or ONE:FeatureOn("nav.gatherMap") end

-- nur nach eigener Wahl (sonst stuende auf jeder Karte etwas, das niemand bestellt hat)
function G:MapPoints(viewed)
    local node, chosen = self:Selected()
    if not (node and chosen and viewed) then return {} end
    local out = {}
    for i, p in ipairs(G.Points(node, viewed)) do out[#out + 1] = {node = node, mapID = viewed, index = i, x = p[1], y = p[2]} end
    return out
end

local function PinTooltip(pin)
    local pt = pin.point
    if not (GameTooltip and pt) then return end
    GameTooltip:SetOwner(pin, "ANCHOR_RIGHT")
    GameTooltip:SetText(G.Name(pt.node), 1, .82, 0)
    GameTooltip:AddLine(T("Fundstelle – hier kann es wachsen bzw. vorkommen, nicht immer ist gerade etwas da."), 1, 1, 1, true)
    GameTooltip:AddLine(T("Klick: Navi starten"), .6, .8, 1)
    GameTooltip:Show()
end

local function NewPin(parent)
    local pin = CreateFrame("Frame", nil, parent)
    pin:SetSize(G.PIN_SIZE, G.PIN_SIZE)
    pin:EnableMouse(true)
    pin.icon = pin:CreateTexture(nil, "ARTWORK")
    pin.icon:SetAllPoints()
    pin:SetScript("OnEnter", PinTooltip)
    pin:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    pin:SetScript("OnMouseUp", function(self, button)
        local pt = self.point
        if button == "LeftButton" and pt then G:Go(pt.node, pt.mapID, pt.index, false) end
    end)
    return pin
end

function G:RefreshMap()
    local map = _G.WorldMapFrame
    local pool = self.pins
    local function HideAll() for _, pin in ipairs(pool) do pin:Hide() end end
    if not (map and map.IsShown and map:IsShown()) or not self:MapOn() or not G.Available()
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
        -- unter den Erkunden-Ringen (+35) und Quest-Symbolen (+40), ueber der Karte
        pin:SetFrameLevel((canvas.GetFrameLevel and canvas:GetFrameLevel() or 1) + 30)
        pin.icon:SetTexture(G.TEX[pt.node.kind] or G.TEX.herb)
        pin:ClearAllPoints()
        pin:SetPoint("CENTER", canvas, "TOPLEFT", pt.x * w, -pt.y * h)
        pin.point = pt
        pin:Show()
    end
    for i = n + 1, #pool do pool[i]:Hide() end
end

function G:Initialize()
    if self.ready or not G.Available() then return end
    self.ready = true
    local wm = _G.WorldMapFrame
    if wm and wm.HookScript then wm:HookScript("OnShow", function() G:RefreshMap() end) end
    if wm and type(hooksecurefunc) == "function" and type(wm.OnMapChanged) == "function" then
        hooksecurefunc(wm, "OnMapChanged", function() G:RefreshMap() end)
    end
end
