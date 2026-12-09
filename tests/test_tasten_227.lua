-- Tastenbelegung (Nutzer 09.12.2026: „kann man einen keybind fuer das addon anlegen?“ – „Ja, so bauen“):
-- alle Tasten in ONE_Core/Bindings.xml unter einer Ueberschrift „Guild Trip“, alte Namen bleiben erhalten,
-- jede Taste hat einen Namen und tut etwas; fehlt ein Modul, sagt sie das statt eines Lua-Fehlers.
local root = arg[1] or "src"

local function Read(path)
    local f = io.open(path, "rb")
    if not f then return nil end
    local s = f:read("*a") f:close()
    return s
end

-- 1) Tasten nur in der Bindings.xml des Kerns
local p = io.popen('ls "' .. root .. '"/*/Bindings.xml 2>/dev/null')
local files = {}
for line in p:lines() do files[#files + 1] = line end
p:close()
-- Chat und Gilde behalten eine leere Datei: WoW meldet nach einem Update ohne Neustart sonst
-- „Couldn't open Interface/AddOns/ONE_Guild/Bindings.xml“ (Spielbild 09.12.2026)
local xml
for _, f in ipairs(files) do
    if f:find("ONE_Core/Bindings.xml", 1, true) then xml = Read(f)
    else
        local s = Read(f)
        assert(s:find("<Bindings>", 1, true) and not s:find("<Binding ", 1, true), "leer bleiben: " .. f)
    end
end
for _, a in ipairs({"ONE_Chat", "ONE_Guild"}) do assert(Read(root .. "/" .. a .. "/Bindings.xml"), "leere Datei fehlt: " .. a) end
assert(xml, "ONE_Core/Bindings.xml fehlt")

-- 2) Kern-Datei laden
local printed = {}
local ONE = {modules = {}, db = {modules = {}}}
function ONE:Print(t) printed[#printed + 1] = t end
function ONE:IsEnabled(id) return self.db.modules[id] ~= false end
assert(loadfile(root .. "/ONE_Core/Keybinds.lua"))("ONE_Core", ONE)
local K = ONE.Keys
assert(K and #K.ACTIONS == 8)

-- 3) Bindings.xml passt zu Keybinds.lua: eine Ueberschrift, jede Taste mit Namen und Aktion
local headers, seen, order = 0, {}, {}
for attrs, body in xml:gmatch("<Binding ([^>]*)>(.-)</Binding>") do
    local name = attrs:match('name="([^"]+)"')
    assert(name and not seen[name], "doppelt: " .. tostring(name))
    seen[name] = true
    order[#order + 1] = name
    if attrs:find('header=', 1, true) then
        headers = headers + 1
        assert(attrs:match('header="([^"]+)"') == "GUILDTRIP" and _G.BINDING_HEADER_GUILDTRIP == "Guild Trip")
    end
    assert(attrs:find('category="ADDONS"', 1, true), name)
    assert(body == 'GuildTrip_Key("' .. name .. '")', body)
    assert(K.BY_ID[name], "keine Aktion: " .. name)
    assert(type(_G["BINDING_NAME_" .. name]) == "string" and _G["BINDING_NAME_" .. name] ~= "", "kein Name: " .. name)
end
assert(headers == 1, "eine Ueberschrift")
assert(#order == #K.ACTIONS)
for i, a in ipairs(K.ACTIONS) do assert(order[i] == a.id, "gleiche Reihenfolge wie im Spiel-Menue") end
-- alte Namen: schon vergebene Tasten der Spieler bleiben erhalten
assert(seen.GUILDTRIPCHAT_TOGGLE and seen.GUILDTRIPHELP_CALL)
-- die Module legen keine eigenen Ueberschriften mehr an (sonst zweimal „Guild Trip“)
for _, f in ipairs({"ONE_Chat/Launcher.lua", "ONE_Guild/Help.lua"}) do
    assert(not Read(root .. "/" .. f):find("BINDING_", 1, true), f)
end

-- 4) ohne Module: keine Lua-Fehler, sondern eine Zeile im Chat
for _, a in ipairs(K.ACTIONS) do GuildTrip_Key(a.id) end
GuildTrip_Key("GIBTS_NICHT")
assert(#printed == 4, #printed)  -- Quest-Kasten, Chat, Gildenkarte, Hilferuf

-- 5) mit Modulen: jede Taste ruft das Richtige
local calls = {}
local function Hit(k) return function() calls[k] = (calls[k] or 0) + 1 end end
ONE.UI = {frame = {}, Toggle = Hit("main")}
ONE.modules.leveling = {ToggleTracker = Hit("tracker")}
ONE.modules.chat = {}
_G.GuildTripChat_Toggle = Hit("chat")
ONE.modules.guild = {OpenMap = Hit("map")}
_G.GuildTripHelp_Call = Hit("help")
ONE.Skills = {Toggle = Hit("skills")}
ONE.Legacy = {Toggle = Hit("legacy")}
ONE.BugReport = {Open = Hit("bug")}
printed = {}
for _, a in ipairs(K.ACTIONS) do GuildTrip_Key(a.id) end
for _, k in ipairs({"main", "tracker", "chat", "map", "skills", "legacy", "help", "bug"}) do assert(calls[k] == 1, k) end
assert(#printed == 0)
-- abgeschaltetes Modul: Taste tut nichts ausser Bescheid sagen
ONE.db.modules.chat = false
GuildTrip_Key("GUILDTRIPCHAT_TOGGLE")
assert(calls.chat == 1 and #printed == 1)
-- Zentrale noch nicht aufgebaut: kein Fehler
ONE.UI.frame = nil
GuildTrip_Key("GUILDTRIP_MAIN")
assert(calls.main == 1)

-- 6) Quest-Kasten ein/aus schaltet dieselbe Einstellung wie Optionen › Kasten anzeigen
_G.ProjectONE = {}
local def
function _G.ProjectONE:RegisterModule(id, d) if id == "leveling" then def = d end end
local lev = {}
assert(loadfile(root .. "/ONE_Leveling/Init.lua"))("ONE_Leveling", lev)
local db = {}
lev.Settings = {
    Value = function(o) local v = db[o.key] if v == nil then v = o.default or false end return v == true end,
}
function lev.Settings:Set(key, value) db[key] = value and true or false end
assert(def and def.ToggleTracker)
def:ToggleTracker() assert(db.tracker == false, "Standard an -> aus")
def:ToggleTracker() assert(db.tracker == true, "wieder an")

-- 7) Englisch: jeder Tastenname hat eine Uebersetzung im Kern
local en = Read(root .. "/ONE_Core/Locale_enUS.lua")
for _, a in ipairs(K.ACTIONS) do
    assert(en:find('EN["' .. a.name .. '"]', 1, true), "EN fehlt: " .. a.name)
end

print("OK test_tasten_227")
