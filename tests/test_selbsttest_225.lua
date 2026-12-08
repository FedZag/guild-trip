-- Selbsttest nach Spiel-Updates (Nutzer 08.12.2026, Verbesserung 2): beim ersten Einloggen mit neuer Spielversion
-- pruefen, ob die gebrauchten Spielfunktionen da sind; einmal Bescheid sagen; im Fehlerbericht immer.
local root = arg[1] or "src"
local printed = {}
local ONE = {version = "1.0.4", db = {}, modules = {}, moduleOrder = {}}
function ONE:Print(t) printed[#printed + 1] = t end
assert(loadfile(root .. "/ONE_Core/SelfTest.lua"))("ONE_Core", ONE)
local S = ONE.SelfTest
local build = {"1.60.1", "71309"}
GetBuildInfo = function() return build[1], build[2] end
-- alle geforderten Funktionen anlegen (Spiel ohne Luecken)
local made = {}
local function Make(path)
    local t = _G
    local parts = {}
    for p in path:gmatch("[^%.]+") do parts[#parts + 1] = p end
    for i = 1, #parts - 1 do t[parts[i]] = t[parts[i]] or {} t = t[parts[i]] end
    t[parts[#parts]] = function() end
    made[#made + 1] = path
end
for _, c in ipairs(S.CHECKS) do for _, p in ipairs(c[2]) do Make(p:match("^[^|]+")) end end
assert(#S.Missing() == 0)
-- erstes Einloggen ueberhaupt: still
assert(#S:Run() == 0 and #printed == 0 and ONE.db.selfTestBuild == "1.60.1.71309")
-- Spiel-Update, alles da: eine beruhigende Zeile, danach nichts mehr
build[2] = "71400"
S:Run() assert(#printed == 1 and printed[1]:find("alles da", 1, true))
S:Run() assert(#printed == 1)
-- Spiel-Update nimmt etwas weg: einmal Bescheid mit den Bereichen
build[2] = "71500"
C_Map.GetPlayerMapPosition, SetRaidTarget = nil, nil
local missing = S:Run()
assert(#missing == 2 and #printed == 2, #missing)
assert(printed[2]:find("Navi", 1, true) and printed[2]:find("Begleitquests", 1, true) and printed[2]:find("/trip bug", 1, true), printed[2])
S:Run() assert(#printed == 2, "nur einmal je Spielversion")
-- fehlte schon in der vorigen Spielversion: kein neuer Hinweis, nur das neu Fehlende
build[2] = "71600"
UnitGUID = nil
missing = S:Run()
assert(#missing == 1 and missing[1][2] == "UnitGUID" and #printed == 3 and printed[3]:find("1 Spielfunktionen", 1, true), printed[3])
-- Funktion kommt zurueck und geht wieder: wird erneut gemeldet
UnitGUID = function() end build[2] = "71700" S:Run() assert(#printed == 3, "nichts Neues, aber nicht \"alles da\"")
UnitGUID = nil build[2] = "71800" assert(#S:Run() == 1 and #printed == 4)
UnitGUID = function() end
-- erstes Einloggen nach Neuinstallation mit Luecke: still, Luecke ist Ausgangsstand
local saved = ONE.db ONE.db = {}
SetRaidTarget = nil
assert(#S:Run() == 0 and #printed == 4 and ONE.db.selfTestMissing.SetRaidTarget)
SetRaidTarget = function() end
ONE.db = saved
-- Alternativen: alte ODER neue Schreibweise reicht
C_Item.GetItemInfo = nil
assert(#S.Missing() == 2)   -- dazu fehlt noch C_Map.GetPlayerMapPosition
GetItemInfo = function() end
assert(#S.Missing() == 1)
-- Fehlerbericht nennt es
assert(S:ReportLine():find("C_Map.GetPlayerMapPosition", 1, true) and S:ReportLine():find("71800", 1, true))
-- Spielmeldungen (GameMessages traegt sie ein)
S.MESSAGES = {"ERR_TEST_VORLAGE"}
assert(#S.Missing() == 2) ERR_TEST_VORLAGE = "%s test" assert(#S.Missing() == 1)
-- Bericht: Zeile ist eingebaut
assert(loadfile(root .. "/ONE_Core/BugReport.lua"))("ONE_Core", ONE)
function ONE:IsEnabled() return true end
local text = ONE.BugReport:Build()
assert(text:find("Self-test (1.60.1.71800): missing", 1, true), text)
-- Bereiche sind uebersetzt
local f = io.open(root .. "/ONE_Core/Locale_enUS.lua") local loc = f:read("*a") f:close()
for _, c in ipairs(S.CHECKS) do assert(loc:find('EN["' .. c[1] .. '"]', 1, true), "EN fehlt: " .. c[1]) end
assert(loc:find('EN["Spielmeldungen"]', 1, true))
-- Eingebunden
f = io.open(root .. "/ONE_Core/ONE_Core.toc") assert(f:read("*a"):find("SelfTest.lua", 1, true)) f:close()
f = io.open(root .. "/ONE_Core/Core.lua") assert(f:read("*a"):find("self.SelfTest:Initialize()", 1, true)) f:close()
print("Selbsttest: ok")
