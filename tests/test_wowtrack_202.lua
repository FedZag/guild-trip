-- Offline-Test: WoW-Questmarkierung folgt JETZT (Nutzer 06.12.2026: "wow markiert andere Quests als das Fenster –
-- 2 verschiedene Navi-Pfeile"). Ziel/Abgabe einer Quest im Log -> diese Quest; sonst Markierung aus; Klick des
-- Spielers in WoWs Liste gilt, bis JETZT eine andere Quest zeigt; WoWs eigene Umstellung wird zurueckgesetzt;
-- Schalter aus -> nichts anfassen.
local root = arg[1] or "src"
GetLocale = function() return "deDE" end
local function Stub() return setmetatable({}, {__index = function() return function() end end}) end
CreateFrame = function() return Stub() end
UIParent = Stub()
local userClick = false
local ONE = {db = {}, modules = {}, ns = {nav = {Waypoints = {FocusIsQuestButton = function() return userClick end}}}}
local featureOn = true
function ONE:FeatureOn(id) assert(id == "nav.wowTrack") return featureOn end
_G.ProjectONE = ONE
GuildTripQuestDB = {q = {}, n = {}}
GuildTripLeveling = {r = {}, i = {}, dz = {}}
local L = {}
for _, f in ipairs({"Planner", "Guide", "Tracker"}) do assert(loadfile(root .. "/ONE_Leveling/" .. f .. ".lua"))("ONE_Leveling", L) end
local G, Tr = L.Guide, L.Tracker
local log = {[11] = true, [12] = true}
C_QuestLog = {GetLogIndexForQuestID = function(id) return log[id] and 1 or nil end}
local tracked, sets = 0, 0
C_SuperTrack = {GetSuperTrackedQuestID = function() return tracked end,
    SetSuperTrackedQuestID = function(id) tracked = id sets = sets + 1 if Tr.wowSetting == false then error("Flag") end end}
C_Timer = nil
local function Plan(kind, id) return {steps = {{kind = kind, actions = {{kind = kind, id = id}}}}} end

assert(Tr.WowTrackID(Plan("obj", 11)) == 11, "Ziel einer Quest im Log")
assert(Tr.WowTrackID(Plan("turnin", 12)) == 12, "Abgabe einer Quest im Log")
assert(Tr.WowTrackID(Plan("accept", 13)) == 0, "Annehmen: keine Markierung")
assert(Tr.WowTrackID(Plan("obj", 99)) == 0, "nicht im Log: keine Markierung")
assert(Tr.WowTrackID({steps = {{kind = "fp"}}}) == 0, "Flugpunkt: keine Markierung")

-- JETZT = Ziel 11 -> WoW markiert 11
tracked = 12
Tr:SyncWowTrack(Plan("obj", 11))
assert(tracked == 11, "WoW folgt JETZT")
-- WoW stellt selbst um (neue Quest angenommen) -> zurueck auf 11
tracked = 12
G.plan = Plan("obj", 11)
Tr:OnSuperTrack()
assert(tracked == 11, "WoWs eigene Umstellung wird zurueckgesetzt")
-- Spieler klickt 12 an -> gilt, solange JETZT bei 11 bleibt
tracked, userClick = 12, true
Tr:OnSuperTrack()
userClick = false
Tr:SyncWowTrack(Plan("obj", 11))
assert(tracked == 12, "Klick des Spielers gilt")
-- JETZT wechselt zu Annehmen -> Markierung aus, Spieler-Wahl vergessen
Tr:SyncWowTrack(Plan("accept", 13))
assert(tracked == 0, "Annehmen: WoW-Markierung aus")
Tr:SyncWowTrack(Plan("turnin", 11))
assert(tracked == 11, "naechste Quest wieder markiert")
-- nichts doppelt setzen
local n = sets
Tr:SyncWowTrack(Plan("turnin", 11))
assert(sets == n, "gleiche Quest: kein erneutes Setzen")
-- Schalter aus: nichts anfassen
featureOn = false
tracked = 12
Tr:SyncWowTrack(Plan("obj", 11))
Tr:OnSuperTrack()
assert(tracked == 12, "Schalter aus: WoW-Markierung bleibt")
-- Pruefung 06.12.: verfolgt WoW einen Wegpunkt (Kartennadel / unsere Abbiegung), bleibt er – auch nach dem Ereignis
featureOn = true
Tr:SyncWowTrack(Plan("accept", 13))
local wpOn = true
C_SuperTrack.IsSuperTrackingUserWaypoint = function() return wpOn end
tracked = 0
Tr:SyncWowTrack(Plan("obj", 11))
Tr:OnSuperTrack()
assert(tracked == 0, "Wegpunkt bleibt verfolgt")
wpOn = false
Tr:SyncWowTrack(Plan("obj", 11), true)
assert(tracked == 11, "Wegpunkt weg: Quest wieder markiert")
-- ohne die Abfrage: Kartennadel vorhanden und keine Quest markiert -> ebenfalls nichts aendern
C_SuperTrack.IsSuperTrackingUserWaypoint = nil
C_Map = {HasUserWaypoint = function() return true end}
tracked = 0
Tr:SyncWowTrack(Plan("obj", 12), true)
assert(tracked == 0, "Ersatzpruefung ueber die Kartennadel")
C_Map = nil
-- ohne C_SuperTrack (alter Client): kein Fehler
featureOn, C_SuperTrack = true, nil
Tr:SyncWowTrack(Plan("obj", 11))
print("OK test_wowtrack_202")
