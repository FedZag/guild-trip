-- Spieltest 28.11.2026: „das Bild friert kurz ein, wenn eine Quest abgegeben oder angenommen wird“ (im Spiel gemessen
-- 200–310 ms je Neuplanung am Stueck). Neuplanung jetzt in Haeppchen: G:ReplanAsync laeuft als Coroutine, Planer und
-- Stuetzpunkt-Rechnung geben in ihren Schleifen per Slice() ab, sobald das Zeitbudget eines Bildes verbraucht ist.
local root = arg[1] or "src"
_G.ProjectONE = {db = {}, Print = function() end}
local frames = {}
local function Frame()
    local f = {scripts = {}}
    function f:SetScript(k, fn) self.scripts[k] = fn end
    function f:RegisterEvent() end
    function f:HookScript() end
    frames[#frames + 1] = f
    return f
end
CreateFrame = Frame
local clock = 0
debugprofilestop = function() return clock end
local lev = {}
assert(loadfile(root .. "/ONE_Leveling/Planner.lua"))("ONE_Leveling", lev)
assert(loadfile(root .. "/ONE_Leveling/Hubs.lua"))("ONE_Leveling", lev)
assert(loadfile(root .. "/ONE_Leveling/Guide.lua"))("ONE_Leveling", lev)
local P, G = lev.Planner, lev.Guide

-- Protect: wie pcall, auch Fehler
assert(select(2, G.Protect(function(a) return a + 1 end, 1)) == 2)
assert(G.Protect(function() error("x") end) == false)

-- Neuplanung, die 40 „ms“ rechnet und dabei Slice() ruft (wie die Schleifen im Planer)
local runs, done = 0, 0
G.Replan = function(self)
    runs = runs + 1
    G.gen = (G.gen or 0) + 1
    local ok, v = G.Protect(function()
        for i = 1, 40 do clock = clock + 1 P.Slice() end
        return "plan"
    end)
    assert(ok and v == "plan")
    done = done + 1
    self.plan = v
    return v
end
G:ReplanAsync()
local f = G.sliceFrame
assert(f and f.scripts.OnUpdate and done == 0, "nicht am Stueck gerechnet")
local frames_ = 1
while f.scripts.OnUpdate do f.scripts.OnUpdate() frames_ = frames_ + 1 assert(frames_ < 50) end
assert(done == 1 and G.plan == "plan" and G.co == nil)
assert(frames_ >= 6, "auf mehrere Bilder verteilt: " .. frames_)
-- waehrend des Rechnens erneut angestossen: danach noch einmal (gebuendelt)
local later = 0
G.Later = function() later = later + 1 end
G:ReplanAsync()
G:ReplanAsync()
while f.scripts.OnUpdate do f.scripts.OnUpdate() end
assert(runs == 2 and later == 1, "zweite Anfrage wird nachgeholt")
-- ohne Hintergrund: Slice tut nichts
P.Slice()
-- Einbindung: alle grossen Schleifen haben Slice(), Guide nutzt Protect und Later rechnet in Haeppchen
local function src(p) return assert(io.open(root .. p)):read("*a") end
assert(select(2, src("/ONE_Leveling/Planner.lua"):gsub("Slice%(%)", "")) >= 25)
assert(select(2, src("/ONE_Leveling/Hubs.lua"):gsub("Slice%(%)", "")) >= 13)
local g = src("/ONE_Leveling/Guide.lua")
assert(g:find("G.Protect(H.Decide", 1, true) and g:find("G.Protect(P.Plan", 1, true) and g:find("self:ReplanAsync(true)", 1, true))
-- Abschnitte (Lage/Stuetzpunkt/Planer/Kasten/Navi) je in eigenem Bild; Kasten gebuendelt; Minimap nur bei Bewegung
assert(g:find('G.Phase("Navi")', 1, true) and g:find("G.Protect(self.AutoNavi", 1, true))
assert(src("/ONE_Leveling/Tracker.lua"):find("C_Timer.After(.2, Run)", 1, true))
assert(src("/ONE_Nav/QuestPins.lua"):find("self.miniSig == sig", 1, true))
print("OK test_haeppchen_184")
-- /trip leistung: Zeilen aus der letzten Neuplanung und der Spiel-Messung je Teil
local ONE = {db = {}, ns = {leveling = {Guide = {lastAsync = {total = 280, frames = 47, worst = 6.5, where = "Navi"}}}}}
function ONE:RegisterSlash(name, fn) self.cmd = name end
Enum = {AddOnProfilerMetric = {RecentAverageTime = 1, PeakTime = 4}}
C_AddOnProfiler = {IsEnabled = function() return true end, GetAddOnMetric = function(n, m) return m == 4 and 12 or .05 end}
assert(loadfile(root .. "/ONE_Core/BugReport.lua"))("ONE_Core", ONE)
local lines = ONE.PerfLines()
-- (seit 1.0.7 zuerst der Klartext, test_vertrauen_232)
assert(lines[1]:find("rechnet kaum", 1, true), lines[1])
assert(ONE.cmd == "leistung" and lines[2]:find("280 ms verteilt auf 47 Bilder, längstes Stück 6 ms (Navi)", 1, true), lines[2])
assert(lines[3] == "Core: Schnitt 0.05 ms, Spitze 12 ms", lines[3])
print("OK test_haeppchen_184 (leistung)")
-- Stoppuhr je Stelle: Watch misst, reicht Rueckgaben durch, wickelt nicht doppelt; PerfTop ab 5 ms
local clock = 0
debugprofilestop = function() return clock end
local mod = {}
function mod:Heavy(a, b) clock = clock + 40 return a + b, "zwei" end
function mod:Light() clock = clock + 1 end
ONE.Watch(mod, "Heavy", "Klasse: Leisten-Ränge")
local once = mod.Heavy
ONE.Watch(mod, "Heavy", "doppelt")
assert(mod.Heavy == once, "nicht doppelt eingewickelt")
ONE.Watch(mod, "Light", "Klasse: Seite")
local x, y = mod:Heavy(2, 3)
mod:Light()
assert(x == 5 and y == "zwei", "Rueckgaben durchgereicht")
local top = ONE.PerfTop(6)
assert(#top == 1 and top[1].label == "Klasse: Leisten-Ränge" and top[1].worst == 40, "nur ab 5 ms")
lines = ONE.PerfLines()
assert(lines[3] == "Teuerste Stellen seit dem Laden: Klasse: Leisten-Ränge 40 ms", lines[3])
debugprofilestop = nil
local srcN, srcC, srcCore = src("/ONE_Nav/Init.lua"), src("/ONE_Classes/Init.lua"), src("/ONE_Core/Core.lua")
assert(srcN:find('ONE.Watch(nav.Routes, "FindStep"', 1, true) and srcC:find('ONE.Watch(classes.Buffs, "Update"', 1, true))
assert(srcCore:find('self.PerfNote("Start " .. id', 1, true), "Modulstart wird gemessen")
print("OK test_haeppchen_184 (Stoppuhr)")
