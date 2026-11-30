-- Offline-Test: moderne Schrift nur in Guild-Trip-Fenstern (Nutzer 30.11.2026)
local root = arg[1] or "src"
local created = {}
local function FontObj(name, file, size)
    local o = {name = name, file = file, size = size, flags = ""}
    function o:SetFontObject(base) self.file, self.size, self.flags, self.base = base.file, base.size, base.flags, base end
    function o:GetFont() return self.file, self.size, self.flags end
    function o:SetFont(f, s, fl) self.file, self.size, self.flags = f, s, fl end
    function o:GetName() return self.name end
    return o
end
GameFontHighlightSmall = FontObj("GameFontHighlightSmall", "Fonts\\FRIZQT__.TTF", 12)
GameFontNormalLarge = FontObj("GameFontNormalLarge", "Fonts\\FRIZQT__.TTF", 16)
CreateFont = function(name) local o = FontObj(name) created[name] = o _G[name] = o return o end
local features = {}
local ONE = {db = {}}
function ONE:RegisterFeature(id, def) features[id] = def end
_G.ProjectONE = ONE
assert(loadfile(root .. "/ONE_Core/Fonts.lua"))("ONE_Core", ONE)
local F = ONE.Fonts
local small, large = _G.GTFont_GameFontHighlightSmall, _G.GTFont_GameFontNormalLarge
assert(small and large, "Guild-Trip-Kopien angelegt")
assert(small.file:find("NotoSans%-Medium") and math.abs(small.size - 12 * F.SCALE) < .01, "modern, etwas kleiner")
assert(large.file:find("NotoSans%-Bold"), "Ueberschriften fett")
assert(GameFontHighlightSmall.file == "Fonts\\FRIZQT__.TTF", "WoW-Vorlage selbst unveraendert")
-- Schalter aus: WoW-Schrift
features["core.modernFont"].set(false)
assert(small.file == "Fonts\\FRIZQT__.TTF" and small.size == 12)
features["core.modernFont"].set(true)
assert(small.file:find("NotoSans"))
-- Schriftgroesse aus den Optionen gilt mit
ONE.Kit = {Settings = function() return {fontScale = 1.25} end}
F:Apply("GameFontHighlightSmall")
assert(math.abs(small.size - 12 * F.SCALE * 1.25) < .01)
-- im Code: keine WoW-Vorlagen mehr direkt (ausser Fonts.lua/Kit.map)
local p = io.popen("grep -rln '\"GameFont[A-Za-z]*\"' " .. root .. " 2>/dev/null | grep -v ONE_Core/Fonts.lua")
local hits = p:read("*a") p:close()
assert(hits == "", "noch WoW-Vorlagen im Code: " .. hits)
print("OK test_schrift_193")
