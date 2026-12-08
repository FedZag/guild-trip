-- Offline-Test 07.12.2026: Links zum WoW-Forever-Arsenal (ONE_Core/Armory.lua) – Muster wie auf
-- armorywowforever.com (Person Vorname-Nachname, UTF-8 als %XX; Gilde klein mit Bindestrich), Sprache,
-- Region/Server-Art, eigener Name, Fenster zum Kopieren, Namens-Menue, /trip arsenal, Option, Englisch.
local root = arg[1] or "src"

local Methods = {}
local function Obj(kind)
    return setmetatable({kind = kind, scripts = {}, shown = true}, {__index = function(_, k)
        return Methods[k] or (type(k) == "string" and k:match("^%u") and function() end) or nil
    end})
end
function Methods.SetScript(s, k, fn) s.scripts[k] = fn end
Methods.HookScript = Methods.SetScript
function Methods.Show(s) s.shown = true end
function Methods.Hide(s) s.shown = false end
function Methods.IsShown(s) return s.shown end
function Methods.SetText(s, t) s.text = t end
function Methods.GetText(s) return s.text end
function Methods.HighlightText(s) s.highlighted = true end
function Methods.SetFocus(s) s.focused = true end
function Methods.SetFrameStrata(s, v) s.strata = v end
function Methods.Raise(s) s.raised = (s.raised or 0) + 1 end
function Methods.CreateFontString() return Obj("fs") end
CreateFrame = function(kind, name) local f = Obj(kind) if name then _G[name] = f end return f end
UIParent = Obj("Frame")
UISpecialFrames = {}

local ONE = {db = {}, slashCommands = {}, slashOrder = {}}
_G.ProjectONE = ONE
local printed = {}
function ONE:Print(t) printed[#printed + 1] = t end
assert(loadfile(root .. "/ONE_Core/Locale.lua"))("ONE_Core", ONE)
assert(loadfile(root .. "/ONE_Core/Locale_enUS.lua"))("ONE_Core", ONE)
GetLocale = function() return "deDE" end
function ONE:RegisterSlash(name, fn, help) self.slashCommands[name] = {handler = fn, help = help} return true end
local menu = {}
ONE.PlayerMenu = {Register = function(_, def) menu[def.id] = def return true end}
local settings = {}
ONE.UI = {AddSetting = function(_, o) settings[o.id] = o return true end,
    OpenOptions = function(_, cat) ONE.openedCat = cat return true end}
ONE.Widgets = {Button = function(_, parent, text) local b = Obj("Button") b.label = text return b end}

assert(loadfile(root .. "/ONE_Core/Armory.lua"))("ONE_Core", ONE)
local A = assert(ONE.Armory)

-- 1) Namen wie auf der Seite (ausgedachte Namen)
assert(A.Slug("Anna Wanderer") == "Anna-Wanderer")
assert(A.Slug("Tobi-Funkenflug") == "Tobi-Funkenflug", "Name-Server-Form = Vorname-Nachname")
assert(A.Slug("Tobi Funkenflug-Normal") == "Tobi-Funkenflug", "Server-Teil hinter Leerzeichen-Namen faellt weg")
assert(A.Slug("  |cffff0000Lùcà Èrlenhain|r ") == "Lùcà-Èrlenhain", "Farbcodes und Rand weg")
assert(A.Slug("") == nil and A.Slug(nil) == nil)
GetCurrentRegion = function() return 3 end
assert(A.CharacterURL("Mädel Beispiel") == "https://armorywowforever.com/de/c/forever/eu/normal/M%C3%A4del-Beispiel", A.CharacterURL("Mädel Beispiel"))
assert(A.CharacterURL("Lùcà Èrlenhain") == "https://armorywowforever.com/de/c/forever/eu/normal/L%C3%B9c%C3%A0-%C3%88rlenhain")
assert(A.CharacterURL("Иван Пример") == "https://armorywowforever.com/de/c/forever/eu/normal/%D0%98%D0%B2%D0%B0%D0%BD-%D0%9F%D1%80%D0%B8%D0%BC%D0%B5%D1%80", "kyrillisch wie die Seite")
assert(A.GuildURL("Die Wanderer") == "https://armorywowforever.com/de/g/forever/eu/normal/die-wanderer")
assert(A.GuildURL("") == nil and A.CharacterURL(nil) == nil)

-- 2) Sprache, Region, Server-Art
ONE.db.language = "en"
assert(A.GuildURL("Die Wanderer") == "https://armorywowforever.com/g/forever/eu/normal/die-wanderer", "Englisch ohne Vorsilbe")
ONE.db.language = nil
GetCurrentRegion = function() return 1 end
assert(A.Server() == "us:normal", "Region aus dem Spiel")
GetCurrentRegion = nil
GetCVar = function(k) return k == "portal" and "EU" or nil end
assert(A.Server() == "eu:normal", "sonst aus portal")
ONE.db.armory = {server = "eu:pvp_rp"}
assert(A.CharacterURL("Anna Wanderer"):find("/c/forever/eu/pvp_rp/Anna-Wanderer", 1, true), "gewaehlte Server-Art")
ONE.db.armory = {server = "quatsch"}
assert(A.Server() == "eu:normal", "unbekannter Wert -> Standard")
ONE.db.armory = nil

-- 3) eigener Name: Forever liefert Vor- und Nachname getrennt
UnitFullName = function() return "Tobi", "Funkenflug" end
assert(A.MyName() == "Tobi Funkenflug")
UnitFullName = function() return "Solo", "" end
assert(A.MyName() == "Solo")

-- 4) Fenster: Link markiert, Tippen setzt zurueck, ESC/Enter schliessen, ESC-Liste
assert(A:ShowCharacter("Anna Wanderer"))
local f = assert(_G.GuildTripArmory)
assert(f.shown and f.edit.text == A.CharacterURL("Anna Wanderer") and f.edit.highlighted and f.edit.focused)
assert(f.who.text == "Arsenal: Anna Wanderer", tostring(f.who.text))
assert(f.strata == "FULLSCREEN_DIALOG" and f.raised == 1, "vor dem Guild-Trip-Fenster (DIALOG), nicht dahinter")
f.edit.text = "kaputt"
f.edit.scripts.OnTextChanged(f.edit, true)
assert(f.edit.text == A.CharacterURL("Anna Wanderer"), "Link bleibt unveraendert")
f.edit.scripts.OnEscapePressed(f.edit)
assert(not f.shown)
local inSpecial = false
for _, n in ipairs(UISpecialFrames) do if n == "GuildTripArmory" then inSpecial = true end end
assert(inSpecial, "ESC schliesst")
assert(not A:Show(nil) and printed[#printed] == "Kein Name bekannt – Link nicht möglich.")
GetGuildInfo = function() return nil end
assert(not A:ShowGuild() and printed[#printed] == "Du bist in keiner Gilde.")
GetGuildInfo = function() return "Die Wanderer" end
assert(A:ShowGuild() and f.edit.text:find("/g/forever/eu/normal/die-wanderer", 1, true))
-- gleiches Fenster fuer andere Links (Fehlerbericht), Titel eigen, Arsenal-Knopf weg – danach wieder da
assert(A:ShowLink("https://example.org/x", "Erklaerung", "Guild Trip – Fehler melden"))
assert(f.edit.text == "https://example.org/x" and f.title.text == "Guild Trip – Fehler melden" and f.who.text == "Erklaerung")
if f.server then assert(not f.server.shown, "kein Server-Knopf") end
assert(A:ShowGuild() and f.title.text == "Guild Trip – Arsenal")
if f.server then assert(f.server.shown, "Server-Knopf wieder da") end
assert(not A:ShowLink(nil))

-- 5) Namens-Menue, Befehl, Option
A:Initialize()
assert(menu.armory and menu.armory.label == "Im Arsenal ansehen")
menu.armory.run("Lena Sturmwind")
assert(f.edit.text:find("/Lena-Sturmwind", 1, true))
UnitFullName = function() return "Tobi", "Funkenflug" end
ONE.slashCommands.arsenal.handler("", "")
assert(f.edit.text:find("/Tobi-Funkenflug", 1, true), "/trip arsenal = du")
ONE.slashCommands.arsenal.handler("gilde", "gilde")
assert(f.edit.text:find("/g/", 1, true), "/trip arsenal gilde")
ONE.slashCommands.armory.handler("anna wanderer", "Anna Wanderer")
assert(f.edit.text:find("/Anna-Wanderer", 1, true), "Name wie getippt (nicht kleingeschrieben)")
local o = assert(settings.armoryServer)
assert(o.category == "guild" and o.kind == "dropdown" and #o.options() == 8)
o.set("us:rp")
assert(o.get() == "us:rp" and A.Server() == "us:rp")

-- 6) Englisch fuer alle Texte, eingebunden (TOC, Start, Gilden-Seite, Leitfaden)
local src = assert(io.open(root .. "/ONE_Core/Armory.lua")):read("*a"):gsub("%-%-[^\n]*", "")
local missing = {}
for t in src:gmatch('T%("([^"]+)"') do if not ONE.EN[t] then missing[#missing + 1] = t end end
for _, k in ipairs({"label", "tooltip"}) do for t in src:gmatch(k .. ' = "([^"]+)"') do if not ONE.EN[t] then missing[#missing + 1] = t end end end
assert(ONE.EN[o.label] and ONE.EN[o.section], "Option + Abschnitt")
assert(#missing == 0, "ohne Englisch:\n" .. table.concat(missing, "\n"))
local toc = assert(io.open(root .. "/ONE_Core/ONE_Core.toc")):read("*a")
assert(toc:find("\nArmory.lua", 1, true))
local core = assert(io.open(root .. "/ONE_Core/Core.lua")):read("*a")
assert(core:find("self.Armory.Initialize", 1, true))
local gui = assert(io.open(root .. "/ONE_Guild/UI.lua")):read("*a")
assert(gui:find("ONE.Armory:ShowGuild()", 1, true) and ONE.EN["Link zur Seite deiner Gilde auf armorywowforever.com (zum Kopieren). Einzelne Mitglieder: Rechtsklick auf den Namen."])
local lf = assert(io.open(root .. "/ONE_Core/Leitfaden.lua")):read("*a")
assert(lf:find('{slash = "arsenal"}', 1, true))
print("OK test_armory_213")
