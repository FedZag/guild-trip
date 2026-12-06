-- Offline-Test 0.9.4 (Fund 06.12.2026: „GTFont_NumberFontNormal“ gab es nicht -> Lua-Fehler beim Anlegen):
-- jeder im Code benutzte Schriftname GTFont_<Name> muss in Fonts.NAMES (ONE_Core/Fonts.lua) angelegt werden.
local root = arg[1] or "src"
local src = io.open(root .. "/ONE_Core/Fonts.lua"):read("*a")
local list = src:match("Fonts%.NAMES%s*=%s*(%b{})")
assert(list, "Fonts.NAMES nicht gefunden")
local known = {}
for name in list:gmatch('"([%w_]+)"') do known[name] = true end
local bad = {}
local p = io.popen('grep -rhoE "GTFont_[A-Za-z0-9_]+" "' .. root .. '" --include=*.lua')
for used in p:lines() do
    local name = used:gsub("^GTFont_", "")
    if name ~= "" and not known[name] then bad[#bad + 1] = used end
end
p:close()
assert(#bad == 0, "Schrift fehlt in Fonts.NAMES: " .. table.concat(bad, ", "))
print("OK test_fontnames_199")
