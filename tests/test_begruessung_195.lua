-- Offline-Test: Begruessung mit Klassen-Melodie (Nutzer 02.12.2026)
local root = arg[1] or "src"
local played, frames = {}, {}
PlaySoundFile = function(f, ch) played[#played + 1] = {f, ch} return true end
UnitName = function() return "Testheld" end
UnitClass = function() return "Magier", "MAGE" end
RAID_CLASS_COLORS = {MAGE = {r = .25, g = .78, b = .92}}
UIParent = {}
CreateFrame = function()
    local f = {shown = false}
    function f:SetSize() end function f:SetPoint() end function f:SetFrameStrata() end function f:SetAlpha(a) self.alpha = a end
    function f:Show() self.shown = true end function f:Hide() self.shown = false end
    function f:SetScript(e, fn) self[e] = fn end function f:RegisterEvent(e) self.ev = e end
    function f:CreateFontString()
        local t = {} function t:SetPoint() end function t:SetText(x) self.text = x end function t:SetTextColor(r) self.r = r end
        function t:GetFont() return "f", 20, "" end function t:SetFont() end function t:SetShadowOffset() end
        return t
    end
    frames[#frames + 1] = f
    return f
end
local features = {}
local ONE = {db = {}, slash = {}}
function ONE:RegisterFeature(id, def) features[id] = def end
function ONE:FeatureOn(id) return features[id].get() end
function ONE:RegisterSlash(n, fn) self.slash[n] = fn end
_G.ProjectONE = ONE
assert(loadfile(root .. "/ONE_Core/Greeting.lua"))("ONE_Core", ONE)
local GR = ONE.Greeting
GR:Initialize()
local ev = frames[#frames]
-- /reload: nichts
ev.OnEvent(ev, "PLAYER_ENTERING_WORLD", false, true)
assert(#played == 0, "nicht bei /reload")
-- echtes Einloggen (ohne C_Timer sofort)
ev.OnEvent(ev, "PLAYER_ENTERING_WORLD", true, false)
assert(played[1][1]:find("Jingle_MAGE.ogg", 1, true), "Melodie der Klasse")
assert(GR.frame.text.text == "Willkommen, Testheld!" and GR.frame.text.r == .25, "erstes Mal, Klassenfarbe")
ev.OnEvent(ev, "PLAYER_ENTERING_WORLD", true, false)
assert(GR.frame.text.text == "Willkommen zurück, Testheld!")
-- abgeschaltet: nichts; Probehoeren geht trotzdem
features["core.greeting"].set(false)
local n = #played
ev.OnEvent(ev, "PLAYER_ENTERING_WORLD", true, false)
assert(#played == n, "abgeschaltet")
ONE.slash.begruessung()
assert(#played == n + 1, "/trip begruessung spielt immer")
-- unbekannte Klasse: keine Melodie, aber Begruessung
UnitClass = function() return "?", "NEUKLASSE" end
features["core.greeting"].set(true)
n = #played
ev.OnEvent(ev, "PLAYER_ENTERING_WORLD", true, false)
assert(#played == n and GR.frame.shown)
-- alle neun Melodien liegen bei
for c in pairs(GR.CLASSES) do
    assert(io.open(root .. "/ONE_Core/Sounds/Jingle_" .. c .. ".ogg", "rb"), "fehlt: " .. c)
end
print("OK test_begruessung_195")
