-- Probe (06.12.2026): Darf ein Addon in WoW Forever die Grafik-Einstellungen lesen und setzen?
-- Grundlage fuer den Knopf „Grafik für deinen Rechner einstellen“.
-- /trip grafikcheck -> liest Grafikkarte (falls das Spiel sie nennt), alle wichtigen Grafik-Werte,
-- misst 5 Sekunden die Bildrate und probiert EINEN harmlosen Wert zu setzen (Bildrate im Hintergrund,
-- danach sofort zurueck). Ergebnis kurz im Chat, vollstaendig in GuildTripDevDB.grafikCheck.
local ONE = _G.ProjectONE
if not ONE then return end
local function DevDB() return (ONE.DevDB and ONE:DevDB()) or ONE.db end

local GC = {}
ONE.GrafikCheck = GC

GC.CVARS = {"graphicsQuality", "raidGraphicsQuality", "renderScale", "maxFPS", "maxFPSBk", "useMaxFPS", "useMaxFPSBk",
    "targetFPS", "useTargetFPS", "vsync", "gxVSync", "LowLatencyMode", "graphicsViewDistance", "graphicsShadowQuality",
    "graphicsLiquidDetail", "graphicsParticleDensity", "graphicsSSAO", "graphicsDepthEffects", "graphicsComputeEffects",
    "graphicsOutlineMode", "graphicsTextureResolution", "graphicsSpellDensity", "graphicsProjectedTextures",
    "graphicsEnvironmentDetail", "graphicsGroundClutter", "ffxAntiAliasingMode", "MSAAQuality", "ResampleQuality",
    "textureFilteringMode", "gxApi", "gxAdapter", "gxWindow", "gxMaximize", "gxFullscreenResolution", "Gamma"}

local function Keys(t)
    if type(t) ~= "table" then return "fehlt" end
    local out = {}
    for k in pairs(t) do out[#out + 1] = tostring(k) end
    table.sort(out)
    return table.concat(out, ", ")
end
local function Get(name)
    local C = rawget(_G, "C_CVar")
    local fn = (C and C.GetCVar) or rawget(_G, "GetCVar")
    if type(fn) ~= "function" then return "fehlt" end
    local ok, v = pcall(fn, name)
    if not ok then return "Fehler" end
    return v == nil and "nil" or tostring(v)
end
local function Set(name, value)
    local C = rawget(_G, "C_CVar")
    local fn = (C and C.SetCVar) or rawget(_G, "SetCVar")
    if type(fn) ~= "function" then return "fehlt" end
    local ok, r = pcall(fn, name, value)
    if not ok then return "Fehler: " .. tostring(r) end
    return "ok (" .. tostring(r) .. ")"
end

function GC:Run()
    local db = DevDB()
    local out = {at = time and time() or 0, cvars = {}, adapters = {}}
    db.grafikCheck = out
    -- Grafikkarte(n)
    local VO = rawget(_G, "C_VideoOptions")
    out.videoOptions = Keys(VO)
    if VO and type(VO.GetGxAdapterInfo) == "function" then
        local ok, list = pcall(VO.GetGxAdapterInfo)
        if ok and type(list) == "table" then
            for i, a in ipairs(list) do
                out.adapters[i] = ("%s | lowPower=%s | extern=%s"):format(tostring(a.name), tostring(a.isLowPower), tostring(a.isExternal))
            end
        else
            out.adapters[1] = ok and ("Antwort: " .. tostring(list)) or "Fehler"
        end
    end
    out.cvarApi = Keys(rawget(_G, "C_CVar"))
    for _, name in ipairs(self.CVARS) do out.cvars[name] = Get(name) end
    -- ein harmloser Wert: Bildrate im Hintergrund kurz aendern und sofort zurueck
    local old = Get("maxFPSBk")
    local try = old == "30" and "31" or "30"
    out.setTry = Set("maxFPSBk", try)
    out.setReadBack = Get("maxFPSBk")
    out.setRestore = Set("maxFPSBk", old)
    out.setOk = out.setReadBack == try
    ONE:Print("Grafik-Probe:")
    ONE:Print("  Grafikkarte: " .. (out.adapters[1] or "nennt das Spiel nicht"))
    ONE:Print(("  Qualitätsstufe %s · Skalierung %s · Bildrate max %s (aktiv %s) · Hintergrund %s"):format(
        out.cvars.graphicsQuality, out.cvars.renderScale, out.cvars.maxFPS, out.cvars.useMaxFPS, out.cvars.maxFPSBk))
    ONE:Print("  Einstellungen setzen: " .. (out.setOk and "erlaubt" or ("NICHT erlaubt (" .. tostring(out.setTry) .. ")")))
    -- Bildrate 5 Sekunden messen
    local samples, ticks = {}, 0
    local f = CreateFrame("Frame")
    f:SetScript("OnUpdate", function(_, elapsed)
        ticks = ticks + elapsed
        if #samples < 50 and ticks >= (#samples + 1) * .1 then
            local fps = rawget(_G, "GetFramerate") and GetFramerate() or 0
            samples[#samples + 1] = fps
        end
        if ticks >= 5 then
            f:SetScript("OnUpdate", nil)
            table.sort(samples)
            local sum = 0
            for _, v in ipairs(samples) do sum = sum + v end
            out.fpsAvg = #samples > 0 and math.floor(sum / #samples + .5) or 0
            out.fpsLow = samples[math.max(1, math.floor(#samples * .1))] or 0
            ONE:Print(("  Bildrate: im Schnitt %d, langsamste 10 %% %d. Fertig – bitte /reload, dann lese ich alles aus."):format(
                out.fpsAvg, math.floor(out.fpsLow + .5)))
        end
    end)
    ONE:Print("  Messe 5 Sekunden die Bildrate – bitte kurz stehen bleiben ...")
end

ONE:RegisterSlash("grafikcheck", function() GC:Run() end, "Prüfen, ob Addons die Grafik-Einstellungen setzen dürfen")
