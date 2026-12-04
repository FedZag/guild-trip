-- Guild Trip: Begruessung beim Einloggen (Nutzer 02.12.2026): eigene Erkennungsmelodie je Klasse
-- (scripts/make_jingles.py, selbst komponiert) und kurz "Willkommen zurueck, <Name>!" in der Klassenfarbe.
-- Nur beim echten Einloggen (nicht bei /reload). Schalter: Optionen › Darstellung › Klänge. /trip begruessung spielt sie.
local _, ONE = ...
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end

local GR = {DELAY = 2, HOLD = 3.5, FADE = 1}
ONE.Greeting = GR
GR.DIR = "Interface\\AddOns\\ONE_Core\\Sounds\\"
GR.CLASSES = {WARRIOR = true, PALADIN = true, HUNTER = true, ROGUE = true, PRIEST = true, SHAMAN = true,
    MAGE = true, WARLOCK = true, DRUID = true}

if ONE.RegisterFeature then
    ONE:RegisterFeature("core.greeting", {label = "Begrüßung mit Klassen-Melodie beim Einloggen",
        tooltip = "Beim Einloggen spielt Guild Trip eine kurze, eigene Melodie zu deiner Klasse und begrüßt dich mit Namen. Nicht bei /reload.",
        get = function() return not (ONE.db and ONE.db.greeting == false) end,   -- Standard an
        set = function(on) if ONE.db then ONE.db.greeting = on and true or false end end})
end
local function On() return not (ONE.FeatureOn and not ONE:FeatureOn("core.greeting")) end

local function Try(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b = pcall(fn, ...)
    if ok then return a, b end
end

function GR.File(classFile)
    return GR.CLASSES[classFile or ""] and (GR.DIR .. "Jingle_" .. classFile .. ".ogg") or nil
end
function GR.Text(name, first)
    return first and T("Willkommen, %s!", name) or T("Willkommen zurück, %s!", name)
end

function GR:Banner(text, classFile)
    if not CreateFrame then return end
    local f = self.frame
    if not f then
        f = CreateFrame("Frame", nil, UIParent)
        f:SetSize(900, 80)
        f:SetPoint("TOP", UIParent, "TOP", 0, -180)
        f:SetFrameStrata("HIGH")
        f.text = f:CreateFontString(nil, "OVERLAY", "GTFont_GameFontNormalHuge")
        f.text:SetPoint("CENTER")
        if f.text.SetShadowOffset then f.text:SetShadowOffset(2, -2) end
        if f.text.GetFont and f.text.SetFont then
            local file, size, flags = f.text:GetFont()
            if file then pcall(f.text.SetFont, f.text, file, (size or 20) * 1.6, flags or "") end
        end
        self.frame = f
    end
    local c = classFile and rawget(_G, "RAID_CLASS_COLORS") and RAID_CLASS_COLORS[classFile]
    f.text:SetText(text)
    if c then f.text:SetTextColor(c.r, c.g, c.b) else f.text:SetTextColor(1, .82, 0) end
    f:SetAlpha(0)
    f:Show()
    local t = 0
    f:SetScript("OnUpdate", function(self, dt)
        t = t + (dt or 0)
        if t < GR.FADE then self:SetAlpha(t / GR.FADE)
        elseif t < GR.FADE + GR.HOLD then self:SetAlpha(1)
        elseif t < GR.FADE * 2 + GR.HOLD then self:SetAlpha(1 - (t - GR.FADE - GR.HOLD) / GR.FADE)
        else self:SetScript("OnUpdate", nil) self:Hide() end
    end)
end

-- force: auch wenn abgeschaltet (Probehoeren mit /trip begruessung)
function GR:Play(force)
    if not force and not On() then return false end
    local name = Try(rawget(_G, "UnitName"), "player") or "?"
    local _, classFile = Try(rawget(_G, "UnitClass"), "player")
    local db = ONE.db or {}
    db.greeted = type(db.greeted) == "table" and db.greeted or {}
    local first = not db.greeted[name]
    db.greeted[name] = true
    local file = GR.File(classFile)
    if file and type(PlaySoundFile) == "function" then pcall(PlaySoundFile, file, "Master") end
    self:Banner(GR.Text(name, first), classFile)
    return true
end

function GR:Initialize()
    if self.started then return end
    self.started = true
    if ONE.RegisterSlash then
        ONE:RegisterSlash("begruessung", function() GR:Play(true) end, T("Begrüßung mit Klassen-Melodie abspielen"))
    end
    local f = CreateFrame("Frame")
    pcall(f.RegisterEvent, f, "PLAYER_ENTERING_WORLD")
    f:SetScript("OnEvent", function(_, _, isLogin)
        -- nur beim echten Einloggen, nicht bei /reload oder Zonenwechsel
        if not isLogin then return end
        if C_Timer and C_Timer.After then C_Timer.After(GR.DELAY, function() pcall(GR.Play, GR) end) else pcall(GR.Play, GR) end
    end)
end
