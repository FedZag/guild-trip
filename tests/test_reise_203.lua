-- Offline-Test 06.12.2026: Buch „Deine Reise“ – Gesamt-Bilanz im Reisetagebuch (s.trip), Nachtragen aus
-- alten Tagebuechern, Kapiteltexte, Zeile fuer den Gildenchat (nur per Knopf), von selbst nur bei Stufe 60.
local root = arg[1] or "src"
local now = os.time({year = 2026, month = 11, day = 18, hour = 20, min = 5})
local clock = 1000
GetServerTime = function() return now end
GetTime = function() return clock end
date = os.date
local me, lvl, money = "Tester", 15, 5000
UnitFullName = function() return me, "Realm" end
UnitName = function() return me end
UnitLevel = function() return lvl end
UnitClass = function() return "Krieger", "WARRIOR" end
GetMoney = function() return money end
RAID_CLASS_COLORS = {WARRIOR = {colorStr = "ffc69b6d"}}
local map = 1436
local MAPS = {[1436] = {name = "Westfall", mapType = 3}, [1433] = {name = "Rotkammgebirge", mapType = 3},
    [1581] = {name = "Die Todesminen", mapType = 4}, [1429] = {name = "Wald von Elwynn", mapType = 3}, [1415] = {name = "Östliche Königreiche", mapType = 2}}
C_Map = {GetBestMapForUnit = function() return map end,
    GetPlayerMapPosition = function() return {x = .5, y = .25} end,
    GetMapInfo = function(id) return MAPS[id] end}

-- einfache Rahmen-Attrappen
local Methods = {}
local function Obj(kind)
    return setmetatable({kind = kind, scripts = {}, shown = true}, {__index = function(_, k)
        -- nur Methoden (Grossbuchstabe vorn), keine Felder
        return Methods[k] or (type(k) == "string" and k:match("^%u") and function() end) or nil
    end})
end
function Methods.SetScript(s, k, fn) s.scripts[k] = fn end
Methods.HookScript = Methods.SetScript
function Methods.Show(s) s.shown = true end
function Methods.Hide(s) s.shown = false end
function Methods.IsShown(s) return s.shown end
function Methods.SetShown(s, v) s.shown = v and true or false end
function Methods.SetText(s, t) s.text = t end
function Methods.GetText(s) return s.text end
function Methods.CreateTexture() return Obj("tex") end
function Methods.CreateFontString(s)
    local fs = Obj("fs")
    s.fonts = rawget(s, "fonts") or {}
    s.fonts[#s.fonts + 1] = fs
    return fs
end
function Methods.GetFont(s) return "font", s.size or 12, "" end
function Methods.SetFont(s, _, size) s.size = size end
function Methods.GetWidth() return 416 end
function Methods.GetHeight() return 300 end
function Methods.SetHeight(s, h) s.height = h end
function Methods.SetEnabled(s, v) s.enabled = v end
function Methods.SetTextColor(s, r, g, b) s.color = {r, g, b} end
local frames = {}
CreateFrame = function(kind, name)
    local f = Obj(kind)
    frames[#frames + 1] = f
    if name then _G[name] = f end
    return f
end
UIParent = Obj("Frame")
UISpecialFrames = {}

local ONE = {db = {}}
_G.ProjectONE = ONE
local slash = {}
function ONE:RegisterSlash(name, fn) slash[name] = fn return true end
ONE.Widgets = {
    Button = function(_, parent, text, w, h, point, x, y, cb) local b = Obj("Button") b.label, b.onClick = text, cb return b end,
    CloseButton = function() return Obj("Button") end,
}
local attached
ONE.WindowLook = {Attach = function(_, owner, gear, opts) attached = {owner = owner, gear = gear, opts = opts} end,
    ApplyBg = function() end, Color = function() return 1, 1, 1 end, Toggle = function() end}
local played = {}
PlaySoundFile = function(file, channel) played[#played + 1] = {file, channel} end
ONE.Greeting = {File = function(cf) return cf and ("Interface\\AddOns\\ONE_Core\\Sounds\\Jingle_" .. cf .. ".ogg") or nil end}

local guideDB = {}
local lev = {Guide = {DB = function() return guideDB end, Title = function(id) return "Quest " .. id end}}
local run
local recap = {Finish = function() return run end}
ONE.ns = {nav = {QuestLevels = {Level = function() return nil end}}, dungeons = {Recap = recap}}
assert(loadfile(root .. "/ONE_Leveling/Journal.lua"))("ONE_Leveling", lev)
assert(loadfile(root .. "/ONE_Leveling/Reise.lua"))("ONE_Leveling", lev)
local J, R = lev.Journal, lev.Reise
J:Initialize()
local events = J.events.scripts.OnEvent

-- 1) Einloggen: Bilanz beginnt, erstes Gebiet mit Stufe
events(nil, "PLAYER_ENTERING_WORLD")
local s = J:Store()
local tr = s.trip
assert(tr and tr.backfilled and tr.started == now, "Bilanz angelegt")
assert(#tr.zoneOrder == 1 and tr.zoneOrder[1].map == 1436 and tr.zoneOrder[1].zone == "Westfall" and tr.zoneOrder[1].level == 15)
-- 2) Quest, Geld (nur Einnahmen), Tode
events(nil, "QUEST_TURNED_IN", 12, 850)
assert(tr.quests == 1, "Quest gezaehlt")
money = 6000 events(nil, "PLAYER_MONEY")
money = 5500 events(nil, "PLAYER_MONEY")
money = 7000 events(nil, "PLAYER_MONEY")
assert(tr.moneyEarned == 2500, "nur Einnahmen: " .. tr.moneyEarned)
assert(J:Day().money == 2000, "Tageswert bleibt netto")
events(nil, "PLAYER_DEAD") events(nil, "PLAYER_DEAD")
assert(tr.deaths == 2)
-- 3) Stufen: erste nur Startpunkt (mitten in der Stufe eingeloggt), dann Spielzeit je Stufe
clock, now = clock + 600, now + 600
lvl = 16 events(nil, "PLAYER_LEVEL_UP", 16)
assert(tr.levelTook[16] == nil and tr.levelAt[16] == now and tr.playSecs == 600, "erste Stufe nicht gemessen")
assert(tr.zoneSecs[1436] == 600, "Zeit im Gebiet gebucht")
clock, now = clock + 1800, now + 3 * 3600   -- Pause dazwischen zaehlt nicht (Spielzeit, nicht Uhrzeit)
lvl = 17 events(nil, "PLAYER_LEVEL_UP", 17)
assert(tr.levelTook[17] == 1800 and tr.playSecs == 2400, "Stufe 17: " .. tostring(tr.levelTook[17]))
-- 4) Gebietswechsel: Zeit je Gebiet, Stufe beim Ankommen; Dungeon-Karte zaehlt nicht zur Route
map = 1433 events(nil, "ZONE_CHANGED_NEW_AREA")
assert(tr.zoneSecs[1436] == 2400 and tr.zoneOrder[2].level == 17 and tr.zoneOrder[2].zone == "Rotkammgebirge")
clock = clock + 600
lvl = 18 events(nil, "PLAYER_LEVEL_UP", 18)
assert(tr.levelTook[18] == 600 and tr.zoneSecs[1433] == 600)
map = 1415 events(nil, "ZONE_CHANGED_NEW_AREA")   -- Kontinent: kein Gebiet, Zeit wird trotzdem abgerechnet
assert(#tr.zoneOrder == 2 and J.curZone == nil)
map = 1581 events(nil, "ZONE_CHANGED_NEW_AREA")
assert(#tr.zoneOrder == 3 and #R:Route() == 2, "Dungeon-Karte nicht in der Route")
-- 5) Dungeons: Anzahl, erster, schnellster
run = {name = "Die Todesminen", secs = 2520, deaths = {}, bosses = {}}
recap:Finish()
run = {name = "Der Blutkessel", secs = 1800, deaths = {}, bosses = {}}
recap:Finish()
run = {name = "Die Todesminen", secs = 2000, deaths = {}, bosses = {}}
recap:Finish()
assert(tr.dungeons.count == 3 and tr.dungeons.first.name == "Die Todesminen" and tr.dungeons.best.name == "Der Blutkessel" and tr.dungeons.best.secs == 1800)
-- 6) Schalter aus: nichts aufschreiben
guideDB.journal = false
events(nil, "QUEST_TURNED_IN", 13, 100)
J:OnDeath()
money = 9000 J:OnMoney()
J:OnLevelUp(19)
assert(tr.quests == 1 and tr.deaths == 2 and tr.moneyEarned == 2500 and tr.levelAt[19] == nil, "aus = nichts")
assert(J:Trip() == nil)
-- Pruefung 06.12.: ausgeschaltete Zeit zaehlt beim Wiedereinschalten nicht als Spielzeit
local playedBefore = tr.playSecs
clock = clock + 3 * 3600
guideDB.journal = nil
events(nil, "PLAYER_XP_UPDATE")
clock = clock + 60
J:FlushTime()
assert(tr.playSecs == playedBefore + 60, "nur die Minute nach dem Einschalten: " .. (tr.playSecs - playedBefore))
J.lastMoney = 7000 money = 7000

-- 7) Kapiteltexte
local text = {}
for _, row in ipairs(R:Chapters()) do text[#text + 1] = row.text end
local all = table.concat(text, "\n")
local function Has(t) assert(all:find(t, 1, true), "fehlt: " .. t .. "\n" .. all) end
Has("Deine Route") Has("Deine Stufen") Has("Dungeons") Has("In Zahlen")
Has("1. Westfall  |cff9d9d9d· mit Stufe 15 · 40 Min. dort|r")
Has("2. Rotkammgebirge  |cff9d9d9d· mit Stufe 17 · 10 Min. dort|r")
assert(not all:find("3. ", 1, true), "nur zwei Gebiete")
Has("Am schnellsten: Stufe 18 in 10 Min.")
Has("Am längsten: Stufe 17 in 30 Min.")
Has("Im Schnitt: 20 Min. pro Stufe (2 Stufen gemessen)")
Has("Abgeschlossen: 3") Has("Der erste: Die Todesminen am 18.11.2026") Has("Schnellster Lauf: Der Blutkessel in 30 Min.")
Has("Quests abgegeben: 1") Has("Gold verdient: 25 Silber") Has("Tode: 2") Has("Gebiete besucht: 2") Has("Spielzeit: 51 Min.")
assert(R.Long(4 * 86400 + 3 * 3600 + 120) == "4 Tage 3 Std." and R.Long(4 * 86400 + 3 * 3600, true) == "4 Tagen 3 Std.")
assert(R.Long(86400 + 3600) == "1 Tag 1 Std." and R.Long(5400) == "1 Std. 30 Min.")
local name, l2, l3 = R:Header()
assert(name == "|cffc69b6dTester|r" and l2 == "Stufe 18 Krieger", l2)
assert(l3 == "Unterwegs seit 18.11.2026  ·  Spielzeit: 51 Min.", l3)
-- geheime Werte (im Kampf) werden nicht verwendet
issecretvalue = function(v) return v == 18 end
local _, l2s = R:Header()
assert(l2s == "Krieger", l2s)
issecretvalue = nil

-- 8) Gildenchat: eine Zeile, nur in einer Gilde
local sent = {}
SendChatMessage = function(msg, channel) sent[#sent + 1] = {msg, channel} end
IsInGuild = function() return false end
assert(R:Share() == false and #sent == 0, "ohne Gilde nichts senden")
IsInGuild = function() return true end
assert(R:Share() == true and #sent == 1 and sent[1][2] == "GUILD")
assert(sent[1][1] == "[Guild Trip] Meine Reise: Stufe 18 in 51 Min. Spielzeit, 1 Quests, 2 Gebiete.", sent[1][1])
assert(not sent[1][1]:find("|c", 1, true), "keine Farbcodes im Chat")
tr.playSecs = 4 * 86400 + 3 * 3600
lvl = 60
assert(R:ShareLine():find("Stufe 60 in 4 Tagen 3 Std. Spielzeit", 1, true), R:ShareLine())
lvl = 18

-- 9) Fenster: Kapitel gezeichnet, Zahnrad mit eigenen Optionen, Teilen-Knopf
R:Initialize()
assert(slash.reise, "/trip reise")
slash.reise()
local f = R.frame
assert(f and f.shown and attached and attached.owner == f and attached.opts.def == R.LOOK and attached.opts.frameClick)
assert(attached.opts.settings[1] == "lev.reiseAt60", "Schalter im Rechtsklick-Menue")
assert(f.share.label == "Im Gildenchat teilen" and f.close.label == "Schließen" and f.share.enabled == true)
local drawn = {}
for _, fs in ipairs(f.child.fonts) do if fs.shown then drawn[#drawn + 1] = fs.text end end
assert(#drawn == #R:Chapters() and drawn[1] == "Deine Route", "alle Kapitelzeilen gezeichnet")
assert(f.child.height > 18 * #drawn, "Seite so hoch wie der Inhalt")
assert(f.name.text == "|cffc69b6dTester|r")
f.share.onClick()
assert(#sent == 2, "Knopf sendet genau eine Zeile")
slash.reise()
assert(not f.shown, "/trip reise schliesst wieder")

-- 10) Von selbst nur bei Stufe 60, nur mit Schalter, nur einmal, mit Klassen-Melodie
local timers = {}
C_Timer = {After = function(d, fn) timers[#timers + 1] = {d, fn} end}
local onLevel = R.events.scripts.OnEvent
onLevel(nil, "PLAYER_LEVEL_UP", 59)
assert(#timers == 0 and not f.shown, "nicht unter 60")
guideDB.reiseAt60 = false
onLevel(nil, "PLAYER_LEVEL_UP", 60)
assert(#timers == 0 and not tr.shown60, "Schalter aus")
guideDB.reiseAt60 = nil
onLevel(nil, "PLAYER_LEVEL_UP", 60)
assert(#timers == 1 and timers[1][1] == R.DELAY and tr.shown60 and not f.shown, "erst nach ein paar Sekunden")
timers[1][2]()
assert(f.shown and #played == 1 and played[1][1] == "Interface\\AddOns\\ONE_Core\\Sounds\\Jingle_WARRIOR.ogg" and played[1][2] == "Master")
f:Hide()
onLevel(nil, "PLAYER_LEVEL_UP", 60)
assert(#timers == 1 and not f.shown, "nur einmal je Figur")

-- 11) Altes Tagebuch (ohne Bilanz) wird einmal nachgetragen
local t0 = os.time({year = 2026, month = 11, day = 10, hour = 18, min = 0})
ONE.db.journal["Altchar-Realm"] = {
    list = {
        {kind = "zone", map = 1429, zone = "Wald von Elwynn", t = t0},
        {kind = "quest", id = 1, t = t0 + 60},
        {kind = "level", level = 6, took = 300, t = t0 + 300},          -- erste Stufe: nur teilweise gemessen
        {kind = "quest", id = 2, t = t0 + 400},
        {kind = "level", level = 7, took = 1500, t = t0 + 1800},
        {kind = "zone", map = 1436, zone = "Westfall", t = t0 + 2000},
        {kind = "level", level = 8, took = 20 * 3600, t = t0 + 20 * 3600}, -- ueber Nacht: Uhrzeit, keine Spielzeit
        {kind = "dungeon", name = "Die Todesminen", secs = 2700, t = t0 + 21 * 3600},
        {kind = "dungeon", name = "Die Todesminen", secs = 2400, t = t0 + 22 * 3600},
        {kind = "quest", id = 3, t = t0 + 23 * 3600},
    },
    zones = {[1429] = t0, [1436] = t0 + 2000, [1415] = t0 + 10},
    days = {["2026-11-10"] = {secs = 3600, money = 1200}, ["2026-11-11"] = {secs = 1800, money = -500}},
    levelStart = t0 + 20 * 3600,
}
me = "Altchar"
local old = J:Store().trip
assert(old.backfilled and old.quests == 3 and old.started == t0, "Quests/Beginn")
assert(old.levelTook[6] == nil and old.levelTook[7] == 1500 and old.levelTook[8] == nil and old.levelAt[8] == t0 + 20 * 3600, "Stufen")
assert(old.dungeons.count == 2 and old.dungeons.first.t == t0 + 21 * 3600 and old.dungeons.best.secs == 2400)
assert(#old.zoneOrder == 2 and old.zoneOrder[1].zone == "Wald von Elwynn" and old.zoneOrder[1].level == 5
    and old.zoneOrder[2].zone == "Westfall" and old.zoneOrder[2].level == 7, "Gebiete der Reihe nach, Stufe geschaetzt")
assert(old.playSecs == 5400 and old.moneyEarned == 1200, "Spielzeit/Geld aus den Tagen")
old.quests = 99
assert(J:Store().trip.quests == 99, "nur einmal nachtragen")
me = "Tester"

-- 12) Einbindung: Inhaltsverzeichnis, Start, Schalter, Knopf im Tagebuch, Englisch
local function Read(p) local h = assert(io.open(root .. p)) local x = h:read("*a") h:close() return x end
assert(Read("/ONE_Leveling/ONE_Leveling.toc"):find("\nJournal.lua\nReise.lua\n", 1, true), "toc: nach Journal.lua")
assert(Read("/ONE_Leveling/Init.lua"):find("lev.Reise:Initialize()", 1, true))
local found
for _, sec in ipairs((function()
    local S = {}
    local l = {Guide = {}, Tracker = {}, Planner = {}}
    assert(loadfile(root .. "/ONE_Leveling/Settings.lua"))("ONE_Leveling", l)
    return l.Settings.SECTIONS
end)()) do
    for _, o in ipairs(sec.options) do if o.key == "reiseAt60" then found = o end end
end
assert(found and found.default == true, "Schalter Standard an")
assert(Read("/ONE_Leveling/Page.lua"):find('T%("Deine Reise"%)') and Read("/ONE_Leveling/Page.lua"):find("lev.Reise:Open()", 1, true))
GetLocale = function() return "enUS" end
local L = {db = {language = "en"}}
_G.ProjectONE = L
assert(loadfile(root .. "/ONE_Core/Locale.lua"))("ONE_Core", L)
assert(loadfile(root .. "/ONE_Core/Locale_enUS.lua"))("ONE_Core", L)
for _, a in ipairs({"ONE_Chat", "ONE_Dungeons", "ONE_Leveling"}) do assert(loadfile(root .. "/" .. a .. "/Locale_enUS.lua"))(a, {}) end
local missing = {}
local function Check(t, where)
    local en = L.EN[t]
    if not en and t ~= "Dungeons" then missing[#missing + 1] = where .. ": " .. t return end
    if en then
        local a, b = select(2, t:gsub("%%[%d%.]*[sd]", "")), select(2, en:gsub("%%[%d%.]*[sd]", ""))
        assert(a == b, "Platzhalter passen nicht: " .. t)
    end
end
local src = Read("/ONE_Leveling/Reise.lua"):gsub("%-%-[^\n]*", "")
for t in src:gmatch('T%("([^"]+)"[,)]') do Check(t, "Reise.lua") end
for t in src:gmatch('title = "([^"]+)"') do Check(t, "Reise.lua title") end
for t in src:gmatch('label = "([^"]+)"') do Check(t, "Reise.lua label") end
local set = Read("/ONE_Leveling/Settings.lua")
Check(set:match('key = "reiseAt60", label = "([^"]+)"'), "Settings label")
Check(set:match('key = "reiseAt60".-tip = "([^"]+)"'), "Settings tip")
assert(#missing == 0, "ohne Englisch:\n" .. table.concat(missing, "\n"))
print("OK test_reise_203")
