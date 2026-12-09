-- Guild Trip: versteckte Grafik-Einstellungen von WoW Forever (Optionen › Grafik).
-- Nutzer 22.11.2026: "lass uns da doch was schönes bauen" – Konsolenbefehle (CVars), die das
-- WoW-Menue nicht anbietet, als Regler und Vorlagen. Quellen (Werte/Grenzen, 22.11.2026):
-- kami-labs.fr, botwowforever.com, undying.app, conquestcapped.com, vgtimes.com und die Seiten
-- der Addons Forever Visuals / Panorama Forever (nur Ideen, kein Code).
--  * Gezeigt wird nur, was es im Client wirklich gibt (GetCVar ~= nil).
--  * Vor der ersten Aenderung einer Einstellung merkt sich Guild Trip den alten Wert ("Wie vorher").
--  * Sichere Grenzen: Wasserdetail hoechstens 2 und Lichtqualitaet hoechstens 4 (hoeher stuerzt ab),
--    "Nebel aus" gibt es in Forever nicht mehr (Beta 24.09.2026) – deshalb nicht dabei.
--  * Das WoW-Grafikmenue ueberschreibt Gras und Wetter: wahlweise beim Einloggen neu setzen (Standard aus).
local _, ONE = ...
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end

local G = {}
ONE.Graphics = G

local function Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    -- alle Rueckgabewerte durchreichen (nicht nur die ersten paar: online ist bei GetGuildRosterInfo der 9.)
    local r = {pcall(fn, ...)}
    if r[1] then return unpack(r, 2, math.max(2, table.maxn(r))) end return nil
end

-- {cvar, Beschriftung, Bereich, min, max, Schritt, Tooltip}; Schritt nil = Schalter (0/1)
G.SETTINGS = {
    {"cameraDistanceMaxZoomFactor", "Kamera-Entfernung", "Kamera", 1, 2.6, .1,
        "Wie weit du herauszoomen kannst. WoW-Standard 1,9. Bei etwa 39 Metern ist trotzdem Schluss."},
    {"groundEffectDensity", "Grasdichte", "Gras und Umgebung", 16, 256, 16,
        "Wie dicht Gras und kleine Pflanzen wachsen. Das WoW-Menü geht nur bis 48. Viel Gras kostet Bilder pro Sekunde und versteckt Kräuter."},
    {"groundEffectDist", "Grasweite", "Gras und Umgebung", 40, 500, 10,
        "Bis wohin Gras gezeichnet wird."},
    {"lodObjectFadeScale", "Weite Objekte", "Gras und Umgebung", 50, 300, 10,
        "Wie lange Bäume, Felsen und Zäune in der Ferne ihre volle Form behalten."},
    {"lodObjectCullSize", "Kleine Objekte ausblenden ab", "Gras und Umgebung", 1, 30, 1,
        "Ab welcher Größe weit entfernte Kleinigkeiten verschwinden. Kleiner = mehr bleibt sichtbar."},
    {"terrainLodDist", "Gelände in voller Form", "Gras und Umgebung", 200, 1500, 50,
        "Bis wohin Hügel und Boden ihre volle Form behalten."},
    {"horizonStart", "Horizont beginnt", "Gras und Umgebung", 400, 6000, 100,
        "Wo der ferne Horizont anfängt."},
    {"weatherDensity", "Wetter", "Wetter, Licht und Wasser", 0, 3, 1,
        "Regen und Schnee: 0 = aus, 3 = voll. WoW-Standard 2."},
    {"sunshafts", "Lichtstrahlen", "Wetter, Licht und Wasser", 0, 2, 1,
        "Lichtstrahlen durch Bäume und Wolken: 0 = aus, 2 = am schönsten."},
    {"giQuality", "Indirektes Licht", "Wetter, Licht und Wasser", 0, 4, 1,
        "Wie gut Licht von Flächen zurückstrahlt. Höher als 4 kann das Spiel abstürzen lassen – deshalb geht der Regler nur bis 4."},
    {"reflectionMode", "Spiegelung im Wasser", "Wetter, Licht und Wasser", 0, 3, 1,
        "Wie viel von der Welt sich im Wasser spiegelt."},
    {"rippleDetail", "Wellen im Wasser", "Wetter, Licht und Wasser", 0, 3, 1,
        "Wellen, wenn du durchs Wasser läufst."},
    {"waterDetail", "Wasserdetail", "Wetter, Licht und Wasser", 0, 2, 1,
        "Höchstens 2 – Stufe 3 lässt Forever abstürzen."},
    {"ResampleAlwaysSharpen", "Bild immer nachschärfen", "Bild"},
    {"ResampleSharpness", "Stärke des Nachschärfens", "Bild", 0, 2, .1,
        "Kleiner = schärfer (0 ist am schärfsten)."},
    {"textureFilteringMode", "Texturfilter", "Bild", 0, 5, 1,
        "Schärfe schräger Böden und Wände: 0 = einfach, 5 = 16-fach."},
    {"projectedTextures", "Zauberkreise auf dem Boden", "Bild"},
    {"useMaxFPS", "Bilder pro Sekunde begrenzen", "Bildrate"},
    {"maxFPS", "Höchstens", "Bildrate", 30, 240, 5, "Bilder pro Sekunde im Vordergrund."},
    {"useMaxFPSBk", "Im Hintergrund begrenzen", "Bildrate"},
    {"maxFPSBk", "Im Hintergrund höchstens", "Bildrate", 8, 60, 1,
        "Bilder pro Sekunde, wenn WoW nicht im Vordergrund ist – schont Laptop und Lüfter."},
    -- nur fuer „Für deinen Rechner“ (stehen schon im WoW-Grafikmenue, daher kein eigener Regler):
    -- zurueck geht es immer auf den eigenen alten Wert, nie auf den WoW-Standard
    -- WoW zaehlt die Stufe intern 0..9, das Menue zeigt 1..10 (Blizzard_SettingsDefinitions_Shared/Graphics.lua)
    {"graphicsQuality", "Grafikqualität", "Bild", 0, 9, 1, auto = true, shown = 1},
    {"raidGraphicsQuality", "Grafikqualität in Schlachtzügen", "Bild", 0, 9, 1, auto = true, shown = 1},
}
-- Unterpunkte der Grafikqualitaet: WoWs Regler setzt jeden einzeln (Spieltest 06.12.2026: nur die Stufe per
-- SetCVar zu setzen aendert Schatten, Sichtweite usw. NICHT). Werte je Stufe liefert das Spiel selbst.
G.QUALITY_SUBS = {"ShadowQuality", "LiquidDetail", "PBRLiquidDetail", "ParticleDensity", "SSAO", "DepthEffects",
    "ComputeEffects", "OutlineMode", "TextureResolution", "SpellDensity", "ProjectedTextures", "LightMode",
    "ViewDistance", "EnvironmentDetail", "GroundClutter"}
G.SUB_MIN = {graphicsParticleDensity = 1}   -- wie WoW: Partikel nie ganz aus
for _, sub in ipairs(G.QUALITY_SUBS) do
    for _, prefix in ipairs({"graphics", "raidGraphics"}) do
        G.SETTINGS[#G.SETTINGS + 1] = {prefix .. sub, sub, "Bild", 0, 9, 1, auto = true, sub = true}
    end
end
G.byCVar = {}
for i, s in ipairs(G.SETTINGS) do s.order = i G.byCVar[s[1]] = s end

-- Vorlagen: nur Werte, die vom WoW-Standard abweichen sollen
G.PRESETS = {
    {id = "schoen", name = "Schön", tip = "Dichtes Gras, weite Sicht, volles Wetter, Lichtstrahlen, schöne Spiegelung.",
        values = {cameraDistanceMaxZoomFactor = 2.6, groundEffectDensity = 128, groundEffectDist = 400,
            lodObjectFadeScale = 200, lodObjectCullSize = 8, terrainLodDist = 1000, horizonStart = 4000,
            weatherDensity = 3, sunshafts = 2, reflectionMode = 3, rippleDetail = 3, ResampleAlwaysSharpen = 1,
            textureFilteringMode = 5}},
    {id = "klar", name = "Klare Sicht", tip = "Wenig Gras (Kräuter und Gegner gut zu sehen), kein Wetter, keine Lichtstrahlen, scharfes Bild, weit herauszoomen.",
        values = {cameraDistanceMaxZoomFactor = 2.6, groundEffectDensity = 16, groundEffectDist = 120,
            weatherDensity = 0, sunshafts = 0, ResampleAlwaysSharpen = 1, textureFilteringMode = 5}},
    {id = "fps", name = "Mehr FPS", tip = "Wenig Gras, kein Wetter, keine Lichtstrahlen, einfaches Wasser, im Hintergrund höchstens 30 Bilder.",
        values = {groundEffectDensity = 16, groundEffectDist = 80, weatherDensity = 0, sunshafts = 0,
            reflectionMode = 0, rippleDetail = 0, waterDetail = 1, useMaxFPSBk = 1, maxFPSBk = 30}},
}

-- ===== Speicher und Zugriff =====
function G:Store()
    ONE.db = ONE.db or {}
    local s = type(ONE.db.graphics) == "table" and ONE.db.graphics or {}
    ONE.db.graphics = s
    s.values = type(s.values) == "table" and s.values or {}
    s.backup = type(s.backup) == "table" and s.backup or {}
    return s
end

function G.Get(cvar)
    local cv = rawget(_G, "C_CVar")
    local v = cv and Call(cv.GetCVar, cvar)
    if v == nil then v = Call(rawget(_G, "GetCVar"), cvar) end
    if v == nil then return nil end
    return tostring(v)
end
function G.Default(cvar)
    local cv = rawget(_G, "C_CVar")
    local v = cv and Call(cv.GetCVarDefault, cvar)
    if v == nil then v = Call(rawget(_G, "GetCVarDefault"), cvar) end
    return v ~= nil and tostring(v) or nil
end
local function Raw(cvar, value)
    local cv = rawget(_G, "C_CVar")
    if cv and type(cv.SetCVar) == "function" then return Call(cv.SetCVar, cvar, tostring(value)) end
    return Call(rawget(_G, "SetCVar"), cvar, tostring(value))
end

-- Gibt es die Einstellung in diesem Client?
function G:Has(cvar) return G.Get(cvar) ~= nil end

-- Wert in die sicheren Grenzen bringen (Schalter: 0/1)
function G.Clamp(cvar, value)
    local s = G.byCVar[cvar]
    local n = tonumber(value)
    if not s or not n then return nil end
    if not s[6] then return n ~= 0 and 1 or 0 end
    if n < s[4] then n = s[4] elseif n > s[5] then n = s[5] end
    local step = s[6]
    n = s[4] + math.floor((n - s[4]) / step + .5) * step
    if step < 1 then n = math.floor(n * 100 + .5) / 100 end
    return n
end

-- Setzen: alten Wert einmal merken, Wert speichern (fuer "beim Einloggen neu setzen")
function G:Set(cvar, value)
    if not G.byCVar[cvar] or not self:Has(cvar) then return false end
    local n = G.Clamp(cvar, value)
    if n == nil then return false end
    local store = self:Store()
    if store.backup[cvar] == nil then store.backup[cvar] = G.Get(cvar) end
    store.values[cvar] = n
    Raw(cvar, n)
    return true
end

-- Auf WoW-Standard (bzw. "Wie vorher"): Guild Trip vergisst die Einstellung
function G:Reset(cvar, toBackup)
    if not G.byCVar[cvar] or not self:Has(cvar) then return false end
    local store = self:Store()
    local auto = G.byCVar[cvar].auto
    local target = (toBackup or auto) and store.backup[cvar] or G.Default(cvar)
    if target == nil and not toBackup then
        -- kein Standard bekannt: alten Wert nehmen
        target = store.backup[cvar]
    end
    store.values[cvar] = nil
    if target ~= nil then Raw(cvar, target) end
    if toBackup then store.backup[cvar] = nil end
    return true
end
function G:ResetAll(toBackup, keepAuto)
    for _, s in ipairs(G.SETTINGS) do
        local store = self:Store()
        if not (keepAuto and s.auto) and (store.values[s[1]] ~= nil or (toBackup and store.backup[s[1]] ~= nil)) then
            self:Reset(s[1], toBackup)
        end
    end
end
function G:HasBackup() return next(self:Store().backup) ~= nil end

-- Vorlage: erst alles Bisherige von Guild Trip zuruecknehmen, dann die Werte der Vorlage
function G:ApplyPreset(id)
    local preset
    for _, p in ipairs(G.PRESETS) do if p.id == id then preset = p end end
    if not preset then return false end
    self:ResetAll(false, true) -- die Grafikqualitaet von „Für deinen Rechner“ bleibt
    for cvar, v in pairs(preset.values) do self:Set(cvar, v) end
    self:Store().preset = id
    return true
end

-- Beim Einloggen neu setzen (WoW-Grafikmenue ueberschreibt Gras/Wetter). Standard aus.
function G:Reapply()
    local store = self:Store()
    if not store.reapply then return 0 end
    local n = 0
    for cvar, v in pairs(store.values) do
        -- die Grafikqualitaet nicht: die darf man im WoW-Menue jederzeit selbst aendern
        local s = G.byCVar[cvar]
        if s and not s.auto and self:Has(cvar) and G.Get(cvar) ~= tostring(v) then Raw(cvar, v) n = n + 1 end
    end
    return n
end

-- Anzeige des Werts
function G.Format(cvar, v)
    local s = G.byCVar[cvar]
    local n = tonumber(v)
    if not n then return "–" end
    if s and s[6] and s[6] < 1 then return (("%.1f"):format(n):gsub("%.", ",")) end
    return tostring(math.floor(n + .5))
end

-- ===== Optionen › Grafik =====
function G:RegisterSettings(ui)
    if not (ui and ui.AddSetting and ui.AddCategory) or self.registered then return end
    self.registered = true
    ui:AddCategory("graphics", {title = "Grafik", order = 2.5})
    local function Set(section, o) o.category, o.section = "graphics", section ui:AddSetting(o) end
    Set(nil, {id = "gfxHint", kind = "text", order = 1,
        label = "Versteckte Grafik-Einstellungen von WoW, die das Spielmenü nicht anbietet. Es erscheint nur, was es in deinem Spiel gibt. Vor der ersten Änderung merkt sich Guild Trip deine bisherigen Werte."})
    -- Für deinen Rechner (Nutzer 06.12.2026: „ein button für optimale einstellungen für dein system“)
    Set("Vorlagen", {id = "gfxAuto", kind = "button", label = "Für deinen Rechner", width = 200, order = 10,
        tooltip = "Guild Trip schaut, welche Grafikkarte du hast, misst 5 Sekunden lang, wie flüssig das Spiel läuft, und schlägt passende Einstellungen vor: Grafikqualität und eine Grenze für die Bilder pro Sekunde (schont Laptop und Lüfter). Erst nach deinem OK wird etwas geändert, „Wie vorher“ nimmt es zurück.",
        onClick = function() G:AutoStart() end})
    -- Vorlagen
    for i, p in ipairs(G.PRESETS) do
        Set("Vorlagen", {id = "gfxPreset_" .. p.id, kind = "button", label = p.name, tooltip = p.tip, width = 200, order = 10 + i,
            onClick = function() G:ApplyPreset(p.id) ONE:Print(T("Grafik-Vorlage „%s“ gesetzt.", T(p.name))) end})
    end
    Set("Vorlagen", {id = "gfxDefault", kind = "button", label = "WoW-Standard", width = 200, order = 18,
        tooltip = "Alle Einstellungen, die Guild Trip geändert hat, zurück auf den WoW-Standard.",
        onClick = function() G:ResetAll(false) G:Store().preset = nil ONE:Print(T("Grafik: zurück auf WoW-Standard.")) end})
    Set("Vorlagen", {id = "gfxBackup", kind = "button", label = "Wie vorher", width = 200, order = 19,
        tooltip = "Alles so, wie es vor Guild Trip war.",
        visible = function() return G:HasBackup() end,
        onClick = function() G:ResetAll(true) G:Store().preset = nil ONE:Print(T("Grafik: alles wie vorher.")) end})
    Set("Vorlagen", {id = "gfxReapply", label = "Beim Einloggen neu setzen", order = 20,
        tooltip = "Das WoW-Grafikmenü setzt Gras und Wetter manchmal zurück. Damit setzt Guild Trip deine Werte bei jedem Einloggen wieder.",
        get = function() return G:Store().reapply == true end,
        set = function(on) G:Store().reapply = on and true or nil if on then G:Reapply() end end})
    -- Einzelne Einstellungen
    for _, s in ipairs(G.SETTINGS) do
        local cvar = s[1]
        local visible = function() return G:Has(cvar) end
        if s.auto then
            -- kein eigener Regler (steht im WoW-Grafikmenue)
        elseif not s[6] then
            Set(s[3], {id = "gfx_" .. cvar, label = s[2], tooltip = s[7], order = 100 + s.order, visible = visible,
                get = function() return tonumber(G.Get(cvar) or 0) == 1 end,
                set = function(on) G:Set(cvar, on and 1 or 0) end})
        else
            Set(s[3], {id = "gfx_" .. cvar, kind = "custom", order = 100 + s.order, visible = visible, searchText = {s[2], s[7]}, build = function(row, w)
                return G:BuildSlider(row, w, s)
            end})
        end
    end
end

function G:BuildSlider(row, w, s)
    local ui = ONE.UI
    local cvar = s[1]
    -- im Raster der Optionen (06.12.2026): Beschriftung links, rechts Regler · Standard · Wert
    local slider, value, stdX, stdY
    local sw = math.min(w - 110, 300)
    if ui.OptionSliderRow then
        slider, value = ui.OptionSliderRow(row, w, s[2])
        local c, valueW = row.cols, (ui.OPTION_GRID and ui.OPTION_GRID.valueW) or 48
        local slW = math.max(60, c.controlW - valueW - 8 - 80 - 8)
        if slider.SetWidth then slider:SetWidth(slW) end
        stdX, stdY = c.controlX + slW + 8, -1
    else
        ui.OptionLabel(row, T(s[2]), "GTFont_GameFontHighlight", 4, -2, sw - 60, "text")
        value = ui.OptionLabel(row, "", "GTFont_GameFontHighlight", sw - 56, -2, 60, "text")
        if value.SetJustifyH then value:SetJustifyH("RIGHT") end
        slider = ui.OptionSlider(row, 4, -22, sw)
        stdX, stdY = sw + 16, -18
    end
    slider:SetMinMaxValues(s[4], s[5])
    slider:SetValueStep(s[6])
    local updating
    slider:SetScript("OnValueChanged", function(_, v)
        if updating then return end
        local n = G.Clamp(cvar, v)
        value:SetText(G.Format(cvar, n))
        if n and tostring(n) ~= G.Get(cvar) and tonumber(G.Get(cvar)) ~= n then G:Set(cvar, n) end
    end)
    if s[7] and slider.HookScript then
        local function Tip(self)
            if not GameTooltip then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:AddLine(T(s[2]), 1, .82, 0)
            GameTooltip:AddLine(T(s[7]), 1, 1, 1, true)
            local d = G.Default(cvar)
            if d then GameTooltip:AddLine(T("WoW-Standard: %s", G.Format(cvar, d)), .7, .7, .7) end
            GameTooltip:Show()
        end
        slider:HookScript("OnEnter", Tip)
        slider:HookScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    end
    if ONE.Widgets and ONE.Widgets.Button then
        ONE.Widgets:Button(row, T("Standard"), 80, 22, "TOPLEFT", stdX, stdY, function()
            G:Reset(cvar, false)
            if ui.Refresh then ui:Refresh() end
        end)
    end
    return function()
        local n = tonumber(G.Get(cvar))
        updating = true
        if n and slider.SetValue then slider:SetValue(n) end
        updating = nil
        value:SetText(G.Format(cvar, n))
    end, (not ui.OptionSliderRow) and 48 or nil
end

-- ===== Für deinen Rechner =====
-- Grafikkarte (Name, Stromspar-/Laptop-Chip) – WoW nennt sie ueber C_VideoOptions (Probe 06.12.2026: ja)
function G.Adapter()
    local vo = rawget(_G, "C_VideoOptions")
    local list = vo and Call(vo.GetGxAdapterInfo)
    local name, low
    if type(list) == "table" and type(list[1]) == "table" then
        -- die gerade benutzte Karte: Name wie gxAdapter, sonst die erste
        local used = G.Get("gxAdapter")
        local pick = list[1]
        for _, a in ipairs(list) do if used and a.name == used then pick = a end end
        name, low = pick.name, pick.isLowPower == true
    end
    name = name or G.Get("gxAdapter")
    return name, low
end

-- Leistungsklasse 1 (schwach) .. 4 (stark), nil = unbekannt; zweiter Wert: Laptop
function G.Tier(name, lowPower)
    local n = tostring(name or "")
    local u = n:upper()
    local laptop = lowPower == true or u:find("LAPTOP", 1, true) ~= nil or u:find("MOBILE", 1, true) ~= nil
        or u:find("MAX%-Q") ~= nil
    if n == "" then return nil, laptop end
    if lowPower or u:find("INTEL") and not u:find("ARC", 1, true) or u:find("VEGA", 1, true)
        or u:find("RADEON%(TM%) GRAPHICS") or u:find("^AMD RADEON GRAPHICS") then
        return 1, true
    end
    local num = tonumber(u:match("RTX%s*(%d%d%d%d)") or u:match("GTX%s*(%d%d%d%d)") or "")
    if num then
        local gen, model = math.floor(num / 100), num % 100
        if u:find("GTX", 1, true) then
            if gen >= 16 or model >= 70 then return 2, laptop end
            return 1, laptop
        end
        if model >= 70 then return gen >= 30 and 4 or 3, laptop end
        if model >= 60 then return gen >= 30 and 3 or 2, laptop end
        return 2, laptop
    end
    local rx = tonumber(u:match("RX%s*(%d%d%d%d)") or "")
    if rx then
        local cls = math.floor(rx / 100) % 10
        if rx >= 6000 then
            if cls >= 8 then return 4, laptop elseif cls >= 7 then return 3, laptop elseif cls >= 6 then return 2, laptop end
        elseif rx >= 5000 and cls >= 7 then return 2, laptop end
        return 1, laptop
    end
    local arc = u:match("ARC%(TM%)%s*([AB]%d%d%d)") or u:match("ARC%s*([AB]%d%d%d)")
    if arc then return tonumber(arc:sub(2, 2)) >= 7 and 3 or 2, laptop end
    return nil, laptop
end

G.TIER_QUALITY = {2, 4, 6, 7}   -- intern (0..9); im Menue 3 / 5 / 7 / 8
-- Vorschlag {cvar = wert} aus Grafikkarte und gemessener Bildrate (bei der jetzigen Qualitaet)
function G.Recommend(name, lowPower, fps, current)
    local tier, laptop = G.Tier(name, lowPower)
    current = tonumber(current) or 5
    local q = tier and G.TIER_QUALITY[tier] or current
    if laptop and tier then q = q - 1 end            -- Laptop: eine Stufe kuehler
    -- Bildrate nur bei schwacher/unbekannter Karte: bei starker Karte bremst eher der Prozessor –
    -- weniger Grafik hilft dort kaum, und jeder weitere Klick wuerde sonst eine Stufe tiefer gehen
    if not tier or tier <= 2 then
        if fps and fps < 30 then q = math.min(q, current - 2)
        elseif fps and fps < 45 then q = math.min(q, current - 1) end
    end
    q = math.max(0, math.min(9, q))
    return {
        graphicsQuality = q,
        raidGraphicsQuality = math.max(0, q - 3),
        useMaxFPS = 1, maxFPS = laptop and 60 or 120,
        useMaxFPSBk = 1, maxFPSBk = 30,
    }, tier, laptop
end

G.AUTO_ORDER = {"graphicsQuality", "raidGraphicsQuality", "useMaxFPS", "maxFPS", "useMaxFPSBk", "maxFPSBk"}
-- Wert eines Unterpunkts fuer eine Stufe (nil = das Spiel kennt die Abfrage nicht)
function G.SubValue(cvar, quality, raid)
    local v = tonumber(Call(rawget(_G, "GetGraphicsCVarValueForQualityLevel"), cvar, quality, raid and true or false))
    if v == nil then return nil end
    local min = G.SUB_MIN[cvar] or G.SUB_MIN[(cvar:gsub("^raidG", "g"))]
    if min and v < min then v = min end
    return v
end
-- {cvar = wert} aller Unterpunkte, die es gibt und die abweichen
function G.SubChanges(rec)
    local out = {}
    for _, pair in ipairs({{"graphics", rec.graphicsQuality, false}, {"raidGraphics", rec.raidGraphicsQuality, true}}) do
        if pair[2] then
            for _, sub in ipairs(G.QUALITY_SUBS) do
                local cvar = pair[1] .. sub
                local now = tonumber(G.Get(cvar) or "")
                local want = now ~= nil and G.SubValue(cvar, pair[2], pair[3])
                if want and want ~= now then out[cvar] = want end
            end
        end
    end
    return out
end

-- Rueckfrage-Text: nur, was sich wirklich aendert
function G.Changes(rec)
    local lines = {}
    for _, cvar in ipairs(G.AUTO_ORDER) do
        local now, want = tonumber(G.Get(cvar) or ""), rec[cvar]
        if want ~= nil and now ~= nil and now ~= want then
            local s = G.byCVar[cvar]
            local function F(v)
                if not s[6] then return v == 1 and T("an") or T("aus") end
                return G.Format(cvar, v + (s.shown or 0))
            end
            lines[#lines + 1] = ("%s: %s › %s"):format(T(s[2]), F(now), F(want))
        end
    end
    if next(G.SubChanges(rec)) then lines[#lines + 1] = T("Schatten, Sichtweite und Details passend zur Stufe") end
    return lines
end

-- Kontrolle fuer die Fehlersuche: hat es gewirkt?
G.SUB_CVARS = {"graphicsQuality", "graphicsShadowQuality", "graphicsViewDistance", "graphicsEnvironmentDetail", "graphicsSSAO"}
local function Snapshot()
    local t = {}
    for _, c in ipairs(G.SUB_CVARS) do t[c] = G.Get(c) end
    return t
end
function G:AutoApply(rec)
    local store = self:Store()
    store.autoCheck = {before = Snapshot(), quality = rec.graphicsQuality,
        subApi = type(rawget(_G, "GetGraphicsCVarValueForQualityLevel")) == "function"}
    if C_Timer and C_Timer.After then
        C_Timer.After(1, function() if store.autoCheck then store.autoCheck.after = Snapshot() end end)
    end
    -- erst die Unterpunkte, die Stufe zuletzt (wie WoWs Regler)
    for cvar, v in pairs(G.SubChanges(rec)) do self:Set(cvar, v) end
    for _, cvar in ipairs(G.AUTO_ORDER) do
        if rec[cvar] ~= nil and tonumber(G.Get(cvar) or "") ~= rec[cvar] then self:Set(cvar, rec[cvar]) end
    end
    self:Store().preset = "auto"
    ONE:Print(T("Grafik für deinen Rechner eingestellt. Zurück: Optionen › Grafik › „Wie vorher“."))
    if ONE.UI and ONE.UI.Refresh then pcall(ONE.UI.Refresh, ONE.UI) end
end

local function Confirm(text, onAccept)
    if type(StaticPopupDialogs) ~= "table" or type(StaticPopup_Show) ~= "function" then return onAccept() end
    StaticPopupDialogs.GUILDTRIP_GRAPHICS = {
        text = text, button1 = T("Übernehmen"), button2 = T("Abbrechen"),
        OnAccept = function() onAccept() end,
        timeout = 0, whileDead = 1, hideOnEscape = 1, preferredIndex = 3,
    }
    ONE:ShowPopup("GUILDTRIP_GRAPHICS")
end
-- Ergebnis ohne Rueckfrage (Nutzer 09.12.2026: „nur eine nachricht im chat, wenn die optimalen einstellungen schon
-- getan sind. ein pop-up fenster fuer solche situationen ist besser“): Fenster mit OK, ohne Spiel-Dialog Chat
local function Info(text)
    if type(StaticPopupDialogs) ~= "table" or type(StaticPopup_Show) ~= "function" then return ONE:Print((text:gsub("\n+", " "))) end
    StaticPopupDialogs.GUILDTRIP_GRAPHICS_INFO = {
        text = text, button1 = T("OK"),
        timeout = 0, whileDead = 1, hideOnEscape = 1, preferredIndex = 3,
    }
    ONE:ShowPopup("GUILDTRIP_GRAPHICS_INFO")
end

-- Knopf: messen (5 s), dann Vorschlag mit Rueckfrage. Waehrend der Messung ein Fenster mit Countdown (Nutzer
-- 09.12.2026: „nicht jeder liest den tool tip … einen timer vielleicht?“) – mit Abbrechen; ohne Spiel-Dialog Chat
G.MEASURE_SECONDS = 5
function G.MeasureText(left)
    return T("Guild Trip misst, wie flüssig das Spiel läuft.") .. "\n" .. T("Bitte kurz nichts tun …") .. "\n\n"
        .. (math.ceil(left) <= 1 and T("Noch 1 Sekunde") or T("Noch %d Sekunden", math.ceil(left)))
end
function G:AutoCancel()
    if not self.measuring then return end
    self.measuring = nil
    if self.measureFrame then self.measureFrame:SetScript("OnUpdate", nil) end
    ONE:Print(T("Grafik-Messung abgebrochen."))
end
local function MeasureWindow()
    if type(StaticPopupDialogs) ~= "table" or type(StaticPopup_Show) ~= "function" then return nil end
    StaticPopupDialogs.GUILDTRIP_GRAPHICS_MEASURE = {
        text = G.MeasureText(G.MEASURE_SECONDS), button1 = T("Abbrechen"),
        OnAccept = function() G:AutoCancel() end, OnCancel = function() G:AutoCancel() end,
        timeout = 0, whileDead = 1, hideOnEscape = 1, preferredIndex = 3,
    }
    local d = ONE:ShowPopup("GUILDTRIP_GRAPHICS_MEASURE")
    local fs = type(d) == "table" and (rawget(d, "text") or (d.GetName and d:GetName() and rawget(_G, d:GetName() .. "Text"))) or nil
    return type(fs) == "table" and fs.SetText and fs or nil, d
end
local function CloseMeasureWindow()
    if type(StaticPopup_Hide) == "function" then pcall(StaticPopup_Hide, "GUILDTRIP_GRAPHICS_MEASURE") end
end
function G:AutoStart()
    if type(InCombatLockdown) == "function" and InCombatLockdown() then
        ONE:Print(T("Bitte nach dem Kampf.")) return false
    end
    if self.measuring then return false end
    if type(CreateFrame) ~= "function" or type(GetFramerate) ~= "function" then return false end
    self.measuring = true
    local label = MeasureWindow()
    if not label then ONE:Print(T("Guild Trip misst 5 Sekunden, wie flüssig das Spiel läuft – bitte kurz nichts tun …")) end
    local samples, t, shown = {}, 0, math.ceil(G.MEASURE_SECONDS)
    local f = self.measureFrame or CreateFrame("Frame")
    self.measureFrame = f
    f:SetScript("OnUpdate", function(_, elapsed)
        t = t + (elapsed or 0)
        if t >= (#samples + 1) * .1 then samples[#samples + 1] = GetFramerate() end
        local left = math.ceil(G.MEASURE_SECONDS - t)
        if label and left ~= shown and left >= 1 then shown = left label:SetText(G.MeasureText(left)) end
        if t < G.MEASURE_SECONDS then return end
        f:SetScript("OnUpdate", nil)
        G.measuring = nil
        CloseMeasureWindow()
        local sum = 0
        for _, v in ipairs(samples) do sum = sum + (tonumber(v) or 0) end
        G:AutoFinish(#samples > 0 and sum / #samples or nil)
    end)
    return true
end

function G:AutoFinish(fps)
    local name, low = G.Adapter()
    local rec, tier, laptop = G.Recommend(name, low, fps, G.Get("graphicsQuality"))
    local changes = G.Changes(rec)
    local head = T("Grafikkarte: %s", name or T("unbekannt")) .. (laptop and (" (" .. T("Laptop") .. ")") or "")
        .. "\n" .. T("Bilder pro Sekunde gerade: %d", math.floor((fps or 0) + .5))
    if #changes == 0 then
        Info(head .. "\n\n" .. T("Deine Grafik passt schon zu deinem Rechner – nichts zu ändern."))
        return rec
    end
    Confirm(head .. "\n\n" .. T("Guild Trip schlägt vor:") .. "\n" .. table.concat(changes, "\n")
        .. "\n\n" .. T("Zurück geht es jederzeit mit „Wie vorher“."), function() G:AutoApply(rec) end)
    return rec, changes
end

-- ===== Start =====
function G:Initialize()
    if self.started then return end
    self.started = true
    if ONE.RegisterSlash then
        ONE:RegisterSlash("grafik", function()
            if ONE.UI and ONE.UI.OpenOptions then ONE.UI:OpenOptions("graphics") end
        end, T("Versteckte Grafik-Einstellungen öffnen"))
    end
    if type(CreateFrame) ~= "function" then return end
    local f = CreateFrame("Frame")
    pcall(f.RegisterEvent, f, "PLAYER_ENTERING_WORLD")
    f:SetScript("OnEvent", function(frame)
        pcall(frame.UnregisterEvent, frame, "PLAYER_ENTERING_WORLD")
        pcall(G.Reapply, G)
    end)
end
