-- Nutzer 08.12.2026: Guild Trip auch ohne CurseForge aktuell halten. Gildenmitglieder vergleichen leise ihre
-- Versionsnummer; wer aelter ist, bekommt einmal je neuer Version einen Chat-Hinweis mit dem Download-Weg.
local root = arg[1] or "src"
local printed, sent, alerts = {}, {}, {}
local ONE = {version = "1.0.3", db = {}, features = {}}
function ONE:Print(t) printed[#printed + 1] = t end
function ONE:RegisterFeature(id, def) self.features[id] = def return true end
function ONE:FeatureOn(id) return self.features[id].get() end
ONE.MinimapButton = {SetAlert = function(_, k, t) alerts[k] = t end}
IsInGuild = function() return true end
C_ChatInfo = {SendAddonMessage = function(p, m, c, t) sent[#sent + 1] = {p, m, c, t} end, RegisterAddonMessagePrefix = function() end}
assert(loadfile(root .. "/ONE_Core/UpdateCheck.lua"))("ONE_Core", ONE)
local U = ONE.UpdateCheck

-- Versionen vergleichen
assert(U.Newer("1.0.4", "1.0.3") and U.Newer("1.1.0", "1.0.9") and U.Newer("2.0.0", "1.9.9"))
assert(not U.Newer("1.0.3", "1.0.3") and not U.Newer("0.9.8-alpha", "1.0.0") and not U.Newer("1.0.2", "1.0.10"))
assert(U.Newer("1.0.0", "1.0.0-beta") and not U.Newer("1.0.0-beta", "1.0.0"))
assert(not U.Newer("Quatsch", "1.0.0") and not U.Newer(nil, "1.0.0"))

-- Einloggen: nur die Versionsnummer in den Gildenkanal
assert(U:Announce() and sent[1][1] == "ONEVER1" and sent[1][2] == "V|1.0.3" and sent[1][3] == "GUILD")

-- jemand mit neuerer Version: einmal Chat, Minimap-Hinweis bleibt
U:Receive("ONEVER1", "V|1.0.4", "GUILD", "Testheld-Testrealm")
assert(#printed == 1 and printed[1]:find("1.0.4", 1, true) and printed[1]:find(U.WHERE, 1, true), printed[1])
assert(alerts.update and alerts.update:find("1.0.4", 1, true))
U:Receive("ONEVER1", "V|1.0.4", "WHISPER", "Zweiter-Testrealm")
assert(#printed == 1, "gleiche Version nur einmal")
U:Receive("ONEVER1", "V|1.0.5", "GUILD", "Dritter-Testrealm")
assert(#printed == 2 and ONE.db.newestVersion == "1.0.5", "neuere Version: wieder ein Hinweis")
U:Receive("ONEVER1", "V|1.0.4", "GUILD", "Vierter-Testrealm")
assert(ONE.db.newestVersion == "1.0.5", "aeltere Meldung ueberschreibt nicht")

-- jemand mit aelterer Version: einmal je Sitzung leise antworten (Fluestern), nie im Gildenkanal
local n = #sent
U:Receive("ONEVER1", "V|1.0.1", "GUILD", "Alter-Testrealm")
assert(#sent == n + 1 and sent[#sent][2] == "V|1.0.3" and sent[#sent][3] == "WHISPER" and sent[#sent][4] == "Alter-Testrealm")
U:Receive("ONEVER1", "V|1.0.1", "GUILD", "Alter-Testrealm")
assert(#sent == n + 1, "nur einmal je Sitzung")
U:Receive("ONEVER1", "V|1.0.1", "WHISPER", "Noch-Testrealm")
assert(#sent == n + 1, "auf Fluestern nicht antworten (kein Hin und Her)")
-- Unsinn / fremder Praefix: nichts
U:Receive("ONEVER1", "V|" .. string.rep("9", 50), "GUILD", "X") U:Receive("ANDERS", "V|9.9.9", "GUILD", "X")
assert(#printed == 2)

-- Schalter aus: weder senden noch melden
ONE.db.updateCheck = false
assert(U:Announce() == false)
U:Receive("ONEVER1", "V|2.0.0", "GUILD", "X")
assert(#printed == 2)
ONE.db.updateCheck = nil

-- nach dem Update: Hinweis weg
ONE.version = "1.0.5"
U.started = nil
U:Initialize()
assert(ONE.db.newestVersion == nil)

-- 1.0.7: jede Gildenmeldung bekommt einmal eine leise Antwort (auch von Aelteren) – Zaehlung der Gilden-Nutzer
assert(sent[2] and sent[2][4] == "Testheld-Testrealm" and sent[2][3] == "WHISPER", "auch Neuere bekommen Antwort")
GetGuildInfo = function() return "Testgilde" end
UnitName = function() return "Ich" end
time = function() return 1000000 end
local changed = 0
U:OnUsersChanged(function() changed = changed + 1 end)
U:Receive("ONEVER1", "V|1.0.5", "GUILD", "Anna-Testrealm")
U:Receive("ONEVER1", "V|1.0.5", "WHISPER", "Bert-Testrealm")
U:Receive("ONEVER1", "V|1.0.5", "GUILD", "Ich-Testrealm")
assert(U:GuildCount() == 2 and changed == 2, "zwei andere, ich selbst zaehle nicht")
U:Receive("ONEVER1", "V|1.0.5", "GUILD", "Anna-Testrealm")
assert(changed == 2, "schon bekannt: keine neue Meldung")
time = function() return 1000000 + 31 * 86400 end
assert(U:GuildCount() == 0, "nach 30 Tagen vergessen")
GetGuildInfo = function() return nil end
assert(U:GuildCount() == nil, "ohne Gilde: keine Zahl")

-- Einbindung
local function Read(p) return assert(io.open(root .. "/" .. p)):read("*a") end
assert(Read("ONE_Core/ONE_Core.toc"):find("WhatsNew.lua\nUpdateCheck.lua", 1, true))
assert(Read("ONE_Core/Core.lua"):find("self.UpdateCheck:Initialize()", 1, true))
assert(Read("ONE_Core/UI.lua"):find('["core.updateCheck"]', 1, true))
print("OK test_updatecheck_223")
