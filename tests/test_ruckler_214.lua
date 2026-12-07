-- Spieltest 07.12.2026: „es bleibt alles hängen für ca. 1 Sekunde, wenn eine Quest abgeschlossen ist oder angenommen
-- wird“. Zwei Teile:
--  1) Ruckler-Messer (ONE.HitchWatch, BugReport.lua): merkt jedes Bild ab ONE.HITCH_MS mit dem Quest-Ereignis davor,
--     den gemessenen Guild-Trip-Stellen des Bildes, Speicherbereinigung und den Addons mit der meisten Zeit.
--  2) Rechenzeit am Stueck: Planer + Stuetzpunkt-Rechnung (Nachstellung mit echten Daten, SIM_SLICE) rechnen zwischen
--     zwei Abgabe-Punkten (Slice) nie lange – vorher 8–10 ms am Ende des Planers (Dungeon-Hinweise, Index-Aufbau).
local root = arg[1] or "src"

-- ===== 1) Ruckler-Messer =====
local frames = {}
CreateFrame = function()
    local f = {scripts = {}, events = {}}
    function f:SetScript(k, fn) self.scripts[k] = fn end
    function f:RegisterEvent(e) self.events[e] = true end
    frames[#frames + 1] = f
    return f
end
local clock, now = 0, 100
debugprofilestop = function() return clock end
GetTime = function() return now end
local timers = {}
C_Timer = {After = function(_, fn) timers[#timers + 1] = fn end}
-- Spiel-Messung je Addon (LastTime): ein fremdes Addon braucht im Bild am meisten
Enum = {AddOnProfilerMetric = {RecentAverageTime = 1, PeakTime = 4, LastTime = 6}}
local addons = {"ONE_Core", "ONE_Nav", "FremdAddon", "Leer"}
local cost = {ONE_Core = 3, ONE_Nav = 40, FremdAddon = 700, Leer = .2}
C_AddOns = {GetNumAddOns = function() return #addons end, GetAddOnInfo = function(i) return addons[i] end,
    IsAddOnLoaded = function(n) return n ~= "Leer" end}
C_AddOnProfiler = {IsEnabled = function() return true end,
    GetAddOnMetric = function(n, m) return m == 6 and cost[n] or 0 end, GetOverallMetric = function() return 760 end}
local ONE = {db = {}, version = "test"}
function ONE:RegisterSlash() end
assert(loadfile(root .. "/ONE_Core/BugReport.lua"))("ONE_Core", ONE)
local f = ONE.hitchFrame
assert(f and f.scripts.OnUpdate and f.events.QUEST_TURNED_IN and f.events.QUEST_ACCEPTED, "Messer laeuft von selbst")
local function Frame(ms) clock = clock + ms now = now + ms / 1000 f.scripts.OnUpdate() end
-- normale Bilder: nichts gemerkt
for _ = 1, 10 do Frame(16) end
assert(ONE.db.hitches == nil, "normale Bilder werden nicht gemerkt")
-- Abgabe, eine Sekunde spaeter ein langes Bild mit gemessenen Stellen
f.scripts.OnEvent(f, "QUEST_TURNED_IN")
Frame(16)
ONE.PerfNote("Navi: Questorte neu lesen", 35)
ONE.PerfNote("zu klein", 1)
Frame(900)
local h = ONE.db.hitches and ONE.db.hitches[1]
assert(h and h.ms == 900 and h.ev == "QUEST_TURNED_IN", "Ruckler mit Ereignis gemerkt")
assert(h.notes == "Navi: Questorte neu lesen 35", "Stellen des Bildes: " .. tostring(h.notes))
assert(h.top == "FremdAddon 700, ONE_Nav 40, ONE_Core 3, alle 760", "Addons mit der meisten Zeit: " .. tostring(h.top))
assert(h.ago and h.ago > .8 and h.ago < 1.1, "Abstand zum Ereignis")
for _, fn in ipairs(timers) do fn() end
assert(h.topNext, "naechstes Bild nachgesehen")
-- Stellen gelten nur fuer ihr Bild
Frame(16)
Frame(300)
assert(ONE.db.hitches[1].notes == "", "Stellen je Bild geleert")
-- QUEST_LOG_UPDATE kurz nach einer Annahme ueberschreibt das Ereignis nicht
f.scripts.OnEvent(f, "QUEST_ACCEPTED")
f.scripts.OnEvent(f, "QUEST_LOG_UPDATE")
Frame(400)
assert(ONE.db.hitches[1].ev == "QUEST_ACCEPTED", tostring(ONE.db.hitches[1].ev))
-- Ladebildschirm und die ersten Sekunden danach zaehlen nicht
local n = #ONE.db.hitches
f.scripts.OnEvent(f, "LOADING_SCREEN_ENABLED")
Frame(3000)
f.scripts.OnEvent(f, "LOADING_SCREEN_DISABLED")
Frame(800)
assert(#ONE.db.hitches == n, "Laden ist kein Ruckler")
for _ = 1, 400 do Frame(16) end
Frame(200)
assert(#ONE.db.hitches == n + 1, "danach wieder gemessen")
-- hoechstens HITCH_KEEP Eintraege, neueste zuerst
for _ = 1, 20 do Frame(16) Frame(250) end
assert(#ONE.db.hitches == ONE.HITCH_KEEP and ONE.db.hitches[1].ms == 250)
-- /trip leistung zeigt die letzten Ruckler
local lines = ONE.PerfLines()
local found = false
for _, l in ipairs(lines) do if l:find("Ruckler ", 1, true) and l:find("250 ms", 1, true) then found = true end end
assert(found, "Ruckler in /trip leistung")
-- Ohne Spiel-Messung je Addon: kein Fehler, nur ohne Addon-Liste
C_AddOnProfiler = nil
Frame(16) Frame(500)
assert(ONE.db.hitches[1].ms == 500 and ONE.db.hitches[1].top == nil)
-- Quest-Fuehrung meldet jedes Haeppchen, merkt Bilder/laengstes Stueck in der Stoppuhr; Navi/Leveln messen die
-- Stellen, die nach Quest-Ereignissen am Stueck rechnen
local function src(p) return assert(io.open(root .. p)):read("*a") end
local g = src("/ONE_Leveling/Guide.lua")
assert(g:find('ONE.PerfNote("Quest-Führung: " .. tostring(G.phase), d)', 1, true))
assert(g:find("last.frames, last.worst, last.where = stat.frames, stat.worst, stat.where", 1, true))
local ni, li = src("/ONE_Nav/Init.lua"), src("/ONE_Leveling/Init.lua")
for _, k in ipairs({'"Refresh", "Navi: Questorte neu lesen"', '"Locations", "Navi: Questorte suchen"', '"Rebuild", "Navi: Gegner-Info"'}) do
    assert(ni:find(k, 1, true), k)
end
assert(li:find('ONE.Watch(lev.Tracker, "Update"', 1, true))
-- Ruckler im Spiel (Messer, 07.12.2026 15:45/15:52: 548/503 ms "Leveln: Sammelzeit", 0,5 s nach QUEST_LOG_UPDATE):
-- Quest erfuellt -> Sammelzeit gemerkt -> ganze Neuplanung am Stueck. Nirgends mehr G:Replan() direkt nach einem
-- Ereignis oder Klick, nur ueber Later/ReplanSoon (Haeppchen)
local wl = src("/ONE_Leveling/WorkLog.lua")
assert(not wl:find("Guide.Replan", 1, true) and wl:find("lev.Guide.Later", 1, true), "Sammelzeit plant in Haeppchen")
for _, f in ipairs({"/ONE_Leveling/Guide.lua", "/ONE_Leveling/Settings.lua", "/ONE_Leveling/WorkLog.lua",
        "/ONE_Leveling/Tracker.lua", "/ONE_Leveling/AutoQuest.lua", "/ONE_Leveling/Journal.lua"}) do
    local text = src(f)
    assert(not text:find("self:Replan()", 1, true) and not text:find("G:Replan()", 1, true), f .. ": Neuplanung am Stueck")
end
print("OK test_ruckler_214 (Messer)")

-- ===== 2) Rechenzeit am Stueck (echte Daten) =====
local spf = os.getenv("SPF") or (root .. "/../../quellen/shortest-path-forever")
local zf = io.open(spf .. "/Data/Zones.lua")
if not zf then
    print("OK test_ruckler_214 (Rechenzeit übersprungen: keine Shortest-Path-Daten unter " .. spf .. ")")
    return
end
zf:close()
-- im Spiel rechnet Lua etwa 3–4x langsamer: 4 ms hier bleiben unter einem Bild (16 ms); vorher 8–10 ms
local LIMIT = 4
local bad = {}
for _, sc in ipairs({"h-barrens-12", "a-westfall-12"}) do
    local cmd = ("cd %q/.. && SIM_SLICE=1 SIM_HUB=1 lua5.1 scripts/sim_leveling.lua %q %s 40 2>&1"):format(root, spf, sc)
    local p = assert(io.popen(cmd))
    local out = p:read("*a")
    p:close()
    local ms, where = out:match("SLICE: laengstes Stueck (%d+) ms bei ([^\n]*)")
    print(sc .. ": längstes Stück " .. tostring(ms) .. " ms (" .. tostring(where) .. ")")
    if not ms or tonumber(ms) > LIMIT then bad[#bad + 1] = sc .. ": " .. tostring(ms) .. " ms bei " .. tostring(where) end
end
assert(#bad == 0, "Rechenzeit am Stück zu lang:\n" .. table.concat(bad, "\n"))
print("OK test_ruckler_214")
