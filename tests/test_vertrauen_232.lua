-- Offline-Test 1.0.7 „Vertrauen & Teilen“ (Nutzer 09.12.2026: Gildenleute verdaechtigen nach dem Installieren sofort
-- Guild Trip und deinstallieren; viele begreifen das Teilen nicht):
--  1) /trip bug: „War das Guild Trip?“ – eigene Fehler und fremde Addons mit Namen
--  8) keine roten Fehlerfenster aus Guild Trip, eine ruhige Chatzeile, Hinweis bei wiederholten Fehlern eines Teils
--  2) Teile einzeln abschalten (Optionen › Allgemein › Teile von Guild Trip)
--  9) /trip leistung mit Klartext oben
--  5) Gilden-Teilen fuer neue Figuren an, bekannte Figuren behalten ihre Wahl; Position/Entwickler nie automatisch
--  3/6/7) Erstinstallation: nur Willkommensfenster (kein Tagesueberblick, keine Neuigkeiten), Update wie bisher;
--     /trip willkommen; Gilden-Zahl
local root = arg[1] or "src"
local function Region(kind, parent, name)
    local r = {kind = kind, parent = parent, name = name, scripts = {}}
    setmetatable(r, {__index = function(_, k)
        if type(k) == "string" and k:match("^%u") and not k:match("^Get") and not k:match("^Is") then return function() end end
    end})
    function r:SetText(t) self.text = t end
    function r:GetText() return self.text end
    function r:GetStringHeight() return 18 end
    function r:SetScript(e, fn) self.scripts[e] = fn end
    function r:Show() self.shown = true end
    function r:Hide() self.shown = false end
    function r:IsShown() return self.shown end
    function r:CreateFontString() return Region("FontString", self) end
    function r:CreateTexture() return Region("Texture", self) end
    return r
end
CreateFrame = function(kind, name, parent) return Region(kind, parent, name) end
UIParent = Region("Frame")
UISpecialFrames = {}
local timers = {}
C_Timer = {After = function(_, fn) timers[#timers + 1] = fn end}
local function RunTimers() local t = timers timers = {} for _, fn in ipairs(t) do fn() end end
local handler
function seterrorhandler(fn) handler = fn end
function geterrorhandler() return handler end
local blizzard = 0
seterrorhandler(function() blizzard = blizzard + 1 end)

local printed = {}
local ONE = {version = "1.0.7", modules = {}, moduleOrder = {}, slashCommands = {}, features = {}}
function ONE:Print(m) printed[#printed + 1] = m end
function ONE:IsEnabled(id) return not (self.db and self.db.modules and self.db.modules[id] == false) end
function ONE:RegisterSlash(n, fn) self.slashCommands[n] = {handler = fn} return true end
function ONE:RegisterFeature(id, def) self.features[id] = def return true end
assert(loadfile(root .. "/ONE_Core/BugReport.lua"))("ONE_Core", ONE)
local B = ONE.BugReport
ONE.db = {modules = {}}
ONE.UI = {MODULE_CATEGORY = {nav = {"Navi", 60}, guild = {"Gilde", 10}}}

-- ===== 1 + 8: Fehler =====
assert(B.PartOf("Interface/AddOns/ONE_Nav/Arrow.lua:5: x") == "nav" and B.PartOf("ONE_Routes/Data.lua:1: x") == "nav")
assert(B.PartOf("Interface\\AddOns\\ONE_Core\\UI.lua:1: x") == "core" and B.PartOf("fremd") == nil)
assert(B.ForeignAddon("Interface/AddOns/Questie/Modules/QuestieTracker.lua:12: attempt") == "Questie")
assert(B.ForeignAddon("Interface\\AddOns\\Details\\core.lua:5: x") == "Details")
assert(B.ForeignAddon("Interface/AddOns/Blizzard_WorldMap/Map.lua:1: x") == "Blizzard")
assert(B.ForeignAddon("Interface/AddOns/ONE_Nav/Arrow.lua:5: x") == nil and B.ForeignAddon("[string] x") == nil)
local v = B:VerdictLines()
assert(v[1] == "Seit dem Laden kein Fehler aus Guild Trip." and v[2] == "Keine Fehler anderer Addons seit dem Laden.")
-- eigener Fehler: in die Liste, NICHT an Blizzards Fehlerfenster, eine Chatzeile (nach dem Fehler, per Timer)
geterrorhandler()("Interface/AddOns/ONE_Nav/Arrow.lua:5: kaputt")
assert(blizzard == 0, "kein rotes Fehlerfenster aus Guild Trip")
assert(#ONE.db.bugLog == 1)
RunTimers()
assert(#printed == 1 and printed[1]:find("Teil: Navi", 1, true) and printed[1]:find("/trip bug", 1, true), printed[1])
geterrorhandler()("Interface/AddOns/ONE_Nav/Arrow.lua:5: kaputt")
RunTimers()
assert(#printed == 1, "nur EINE Chatzeile je Sitzung")
-- fremder Fehler: weiter an Blizzard, gezaehlt mit Namen
geterrorhandler()("Interface/AddOns/Questie/Q.lua:1: fremd")
geterrorhandler()("Interface/AddOns/Questie/Q.lua:2: fremd")
geterrorhandler()("Interface/AddOns/Details/D.lua:2: fremd")
assert(blizzard == 3)
v = B:VerdictLines()
assert(v[1] == "Seit dem Laden 2 Fehler aus Guild Trip (Navi 2).", v[1])
assert(v[2] == "Fehler anderer Addons seit dem Laden: Questie (2), Details (1)", v[2])
-- Bericht und /trip bug nennen das Urteil zuerst
local text = B:Build()
assert(text:find("Seit dem Laden 2 Fehler aus Guild Trip", 1, true) and text:find("Questie (2)", 1, true))
local before = #printed
B:Slash("")
assert(printed[before + 1] == v[1] and printed[before + 2] == v[2], "Urteil auch im Chat")
-- wiederholte Fehler eines Teils: Hinweis, ihn statt Guild Trip abzuschalten (einmal)
for i = 1, B.REPEAT do geterrorhandler()("Interface/AddOns/ONE_Nav/Arrow.lua:" .. i .. ": oft") end
RunTimers()
local hint = printed[#printed]
assert(hint:find("„Navi“", 1, true) and hint:find("Teile von Guild Trip", 1, true), hint)
local n = #printed
for i = 1, 5 do geterrorhandler()("Interface/AddOns/ONE_Nav/Arrow.lua:" .. i .. ": oft") end
RunTimers()
assert(#printed == n, "Hinweis nur einmal")
-- Tester-Schalter oder Fehler-Sammler (BugGrabber): eigene Fehler gehen doch weiter
ONE.db.errorPopups = true
geterrorhandler()("Interface/AddOns/ONE_Nav/Arrow.lua:5: kaputt")
assert(blizzard == 4, "Tester-Schalter")
ONE.db.errorPopups = nil
BugGrabber = {}
geterrorhandler()("Interface/AddOns/ONE_Nav/Arrow.lua:5: kaputt")
assert(blizzard == 5, "BugGrabber liest mit")
BugGrabber = nil
assert(ONE.features["core.errorPopups"] and ONE.features["core.errorPopups"].get() == false, "Schalter, Standard aus")

-- ===== 9: /trip leistung mit Klartext =====
local verdict = ONE.PerfVerdict()
assert(verdict[1]:find("misst die Rechenzeit", 1, true), "ohne Spiel-Messung: ehrlich sagen")
local avg = {ONE_Core = .1, ONE_Nav = .2, Questie = 2.5, Details = .8}
C_AddOnProfiler = {IsEnabled = function() return true end, GetAddOnMetric = function(name) return avg[name] or 0 end}
Enum = {AddOnProfilerMetric = {RecentAverageTime = 1, PeakTime = 2, LastTime = 3}}
local addons = {"Questie", "Details", "ONE_Core", "ONE_Nav"}
C_AddOns = {GetNumAddOns = function() return #addons end, GetAddOnInfo = function(i) return addons[i] end,
    IsAddOnLoaded = function() return true end}
verdict = ONE.PerfVerdict()
assert(verdict[1]:find("rechnet kaum", 1, true) and verdict[1]:find("0.30", 1, true), verdict[1])
assert(verdict[2] == "Am meisten rechnen gerade: Questie 2.50 ms, Details 0.80 ms, Guild Trip 0.30 ms", verdict[2])
avg.ONE_Nav = 2
assert(ONE.PerfVerdict()[1]:find("spürbar", 1, true))
assert(ONE.PerfLines()[1] == ONE.PerfVerdict()[1], "Klartext steht oben in /trip leistung")
C_AddOnProfiler, Enum, C_AddOns = nil, nil, nil

-- ===== 2: Teile von Guild Trip =====
do
    local Core = assert(io.open(root .. "/ONE_Core/Core.lua")):read("*a")
    assert(Core:find("function ONE:AddPartSwitch", 1, true) and Core:find("self:AddPartSwitch(id)", 1, true))
    -- Funktion isoliert pruefen (aus Core.lua herausgeloest)
    local src = Core:match("(function ONE:AddPartSwitch.-\nend\n)")
    local settings = {}
    local P = {modules = {nav = {}, guild = {}}, db = {modules = {}},
        UI = {MODULE_CATEGORY = ONE.UI.MODULE_CATEGORY, AddSetting = function(_, o) settings[#settings + 1] = o return true end,
            AskReload = function(_, k) settings.reload = k end}}
    function P:IsEnabled(id) return self.db.modules[id] ~= false end
    local chunk = assert(loadstring("local ONE = ...\n" .. src))
    chunk(P)
    P:AddPartSwitch("nav") P:AddPartSwitch("guild")
    assert(settings[1].id == "parts.intro" and settings[1].kind == "text" and settings[1].section == "Teile von Guild Trip")
    assert(settings[2].id == "parts.nav" and settings[2].label == "Navi" and settings[2].category == "general")
    assert(settings[3].order < settings[2].order, "Reihenfolge wie die Leiste (Gilde vor Navi)")
    settings[2].set(false)
    assert(P.db.modules.nav == false and settings.reload == "modules" and settings[2].get() == false)
end

-- ===== 5 + 3 + 6 + 7: Erstinstallation, Teilen, Willkommen =====
local function Fresh(opts)
    local sh = {}
    local function Opt(id, on) return {id = id, get = function() return sh[id] == true end, set = function(x) sh[id] = x end, tooltip = "t"} end
    for id, on in pairs(opts.on or {}) do sh[id] = on end
    local O = {version = "1.0.7", freshInstall = opts.fresh, knownChars = opts.known or {}, db = opts.db or {},
        slashCommands = {}, modules = {}}
    function O:Print(m) printed[#printed + 1] = m end
    function O:IsEnabled() return true end
    function O:RegisterSlash(n, fn) self.slashCommands[n] = fn return true end
    O.UI = {shareOptions = {Opt("position"), Opt("chronicle"), Opt("quests"), Opt("merchants"), Opt("recipes"),
        Opt("legacy"), Opt("dungeons"), Opt("spells")}}
    O.Widgets = {CloseButton = function() end, Button = function(_, _, label, _, _, _, _, _, fn) return {label = label, click = fn} end}
    O.Kit = {Check = function(_, _, o) return {label = o.label, get = o.get, set = o.set, Refresh = function() end} end}
    assert(loadfile(root .. "/ONE_Core/FirstRun.lua"))("ONE_Core", O)
    return O, sh
end
UnitName = function() return "Neuling" end
GetRealmName = function() return "Forever" end
IsInGuild = function() return true end
-- a) Erstinstallation: Gilden-Teilen an, Position und Entwickler nicht; kein Chat (das Fenster sagt es)
local O, sh = Fresh({fresh = true})
before = #printed
assert(O.FirstRun:ApplyShareDefaults() == 6)
assert(sh.quests and sh.recipes and sh.dungeons and sh.merchants and sh.chronicle and sh.legacy)
assert(not sh.position and not sh.spells, "Position fragt das Fenster, Entwickler bleibt aus")
assert(#printed == before, "kein Chat bei Erstinstallation")
assert(O.FirstRun:ApplyShareDefaults() == 0, "je Figur nur einmal")
sh.quests = false
assert(O.FirstRun:ApplyShareDefaults() == 0 and sh.quests == false, "spaeter Ausgeschaltetes bleibt aus")
-- b) Update, bekannte Figur (Figurenliste): nichts aendert sich
O, sh = Fresh({fresh = false, known = {["Forever|Neuling"] = true}})
assert(O.FirstRun:ApplyShareDefaults() == 0 and not sh.quests, "bekannte Figur behaelt ihre Wahl")
-- bekannte Figur ueber gespeichertes Haekchen
O, sh = Fresh({fresh = false, db = {nav = {merchantShare = {Neuling = true}}}})
assert(O.FirstRun:ApplyShareDefaults() == 0)
-- c) Update, NEUE Figur: Gilden-Teilen an + eine ehrliche Chatzeile
O, sh = Fresh({fresh = false, known = {["Forever|Alt"] = true}})
before = #printed
assert(O.FirstRun:ApplyShareDefaults() == 6 and sh.quests and not sh.position and not sh.spells)
assert(#printed == before + 1 and printed[#printed]:find("/trip teilen", 1, true))
-- d) Gilden-Zeile
O = Fresh({fresh = true})
local count
O.UpdateCheck = {GuildCount = function() return count end, OnUsersChanged = function(_, fn) O.onUsers = fn end}
count = 3
assert(O.FirstRun:GuildLine() == "3 Spieler aus deiner Gilde nutzen Guild Trip schon.")
count = 1
assert(O.FirstRun:GuildLine() == "1 Spieler aus deiner Gilde nutzt Guild Trip schon.")
count = 0
O.FirstRun.counting = true
assert(O.FirstRun:GuildLine():find("gezählt", 1, true))
O.FirstRun.counting = false
assert(O.FirstRun:GuildLine():find("erzähl ihnen davon", 1, true))
count = nil IsInGuild = function() return false end
assert(O.FirstRun:GuildLine():find("keiner Gilde", 1, true))
IsInGuild = function() return true end
-- e) Fenster: Position-Haekchen, Leitfaden-Knopf (oeffnet den Leitfaden, nicht ungefragt), /trip willkommen
O.FirstRun:Initialize()
assert(O.slashCommands.willkommen and O.slashCommands.welcome)
local opened = 0
O.Leitfaden = {Open = function() opened = opened + 1 end}
count = 2
local f = O.slashCommands.willkommen() or O.FirstRun.frame
f = O.FirstRun.frame
assert(f.shown and f.guild.text == "2 Spieler aus deiner Gilde nutzen Guild Trip schon.")
assert(f.position and f.position.label:find("Position", 1, true))
assert(opened == 0, "Leitfaden nur angeboten")
f.guide.click()
assert(opened == 1 and not f.shown, "Knopf oeffnet den Leitfaden")
count = 5 O.onUsers()
assert(f.guild.text:find("5 Spieler", 1, true), "Zahl aktualisiert sich")

-- ===== Einbindung: Erstinstallation ruhig, Update wie bisher =====
local function Read(p) return assert(io.open(root .. "/" .. p)):read("*a") end
local core, wn, wel = Read("ONE_Core/Core.lua"), Read("ONE_Core/WhatsNew.lua"), Read("ONE_Core/Welcome.lua")
assert(core:find("self.freshInstall = type(ProjectONEDB) ~= \"table\" or ProjectONEDB.seenVersion == nil", 1, true))
assert(core:find("self.FirstRun:Initialize()", 1, true))
assert(wel:find("ONE.db.loginSummaryEnabled and not ONE.freshInstall", 1, true), "kein Tagesueberblick beim ersten Start")
assert(wn:find("if ONE.freshInstall and FR then", 1, true) and wn:find("pcall(FR.ApplyShareDefaults, FR)", 1, true))
assert(Read("ONE_Core/ONE_Core.toc"):find("UpdateCheck.lua\nFirstRun.lua", 1, true))
-- WhatsNew:Check: Erstinstallation -> Willkommen statt Neuigkeiten; Update -> Neuigkeiten
do
    local shownW, shownN = 0, 0
    local W = {version = "1.0.7", db = {}, freshInstall = true, UI = {shareOptions = {}}}
    function W:Print() end
    W.FirstRun = {ApplyShareDefaults = function() end, Show = function() shownW = shownW + 1 end}
    assert(loadfile(root .. "/ONE_Core/WhatsNew.lua"))("ONE_Core", W)
    W.WhatsNew.Show = function() shownN = shownN + 1 end
    W.WhatsNew:Check()
    assert(shownW == 1 and shownN == 0 and W.db.seenVersion == "1.0.7", "Erstinstallation: nur Willkommen")
    W.freshInstall, W.db.seenVersion = false, "1.0.6"
    W.WhatsNew:Check()
    assert(shownW == 1 and shownN == 1, "Update: Neuigkeiten wie bisher")
end
print("OK test_vertrauen_232")
