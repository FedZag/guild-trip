-- Offline-Test: Sammel-Abgabe am Stuetzpunkt (Nutzer 06.12.2026: "wenn ich vielleicht 10 Quests beendet habe und die
-- dann auf einmal abgeben kann und vielleicht eine Stufe aufsteige"). Abgaben am Stuetzpunkt, die nichts freischalten,
-- wandern an den letzten Besuch dort – nie frueher, nie an einen neuen Ort; Kettenabgaben und fertige Abgaben, bei
-- denen man gerade steht, bleiben.
local root = arg[1] or "src"
GetLocale = function() return "deDE" end
GuildTripQuestDB = {q = {}, n = {}}
GuildTripLeveling = {r = {}, i = {}, dz = {}}
local lev = {}
assert(loadfile(root .. "/ONE_Leveling/Planner.lua"))("ONE_Leveling", lev)
assert(loadfile(root .. "/ONE_Leveling/Hubs.lua"))("ONE_Leveling", lev)
local H = lev.Hubs
local hub = {1, 0, 0}
local function S(key, x, pre) return {key = key, kind = key:match("^(%a+)"), w = {1, x, 0}, pre = pre or {}} end
local function Keys(p) local o = {} for _, s in ipairs(p) do o[#o + 1] = s.key end return table.concat(o, " ") end

-- Runde: am Stuetzpunkt Abgabe 1, raus zu den Zielen, zurueck zum Stuetzpunkt (Annehmen 9), wieder raus
local path = {
    S("obj:1", 900), S("turnin:1", 10, {"obj:1"}),
    S("obj:2", 1200), S("turnin:2", 20, {"obj:2"}),
    S("accept:9", 30), S("obj:9", 1500, {"accept:9"}),
}
local out = H.BatchTurnins(path, hub, {1, 2000, 0})
assert(Keys(out) == "obj:1 obj:2 accept:9 turnin:1 turnin:2 obj:9", "gesammelt am letzten Besuch: " .. Keys(out))

-- Kette: Abgabe schaltet das Annehmen der Folgequest frei -> bleibt
path = {S("obj:1", 900), S("turnin:1", 10, {"obj:1"}), S("accept:2", 10, {"turnin:1"}), S("obj:2", 1200, {"accept:2"}),
    S("turnin:3", 20, {}), S("obj:4", 1300)}
out = H.BatchTurnins(path, hub, {1, 2000, 0})
assert(Keys(out):find("turnin:1 accept:2", 1, true), "Kettenabgabe bleibt vor der Folgequest: " .. Keys(out))

-- fertige Abgabe, bei der ich gerade stehe: sofort
path = {S("turnin:5", 5, {}), S("obj:6", 900), S("turnin:7", 15, {"obj:6"})}
out = H.BatchTurnins(path, hub, {1, 0, 0})
assert(out[1].key == "turnin:5", "fertige Abgabe, bei der ich stehe, bleibt vorn: " .. Keys(out))

-- kein spaeterer Besuch: an der Stelle der letzten Abgabe gesammelt (nicht frueher, kein Extra-Weg)
path = {S("obj:1", 900), S("turnin:1", 10, {"obj:1"}), S("obj:2", 1200), S("turnin:2", 20, {"obj:2"}), S("obj:3", 3000)}
out = H.BatchTurnins(path, hub, {1, 2000, 0})
assert(Keys(out) == "obj:1 obj:2 turnin:1 turnin:2 obj:3", Keys(out))

-- Abgaben woanders bleiben, wo sie sind
path = {S("turnin:8", 2500, {}), S("obj:1", 900), S("turnin:1", 10, {"obj:1"}), S("accept:9", 30)}
out = H.BatchTurnins(path, hub, {1, 2000, 0})
assert(Keys(out) == "turnin:8 obj:1 accept:9 turnin:1", Keys(out))
-- ohne Stuetzpunkt: unveraendert
assert(H.BatchTurnins(path, nil, nil) == path)
-- naechste Stufe bringt neue Faehigkeiten und fehlt nicht mehr viel: Abgaben bis zum Aufstieg gleich, Rest gesammelt
path = {
    S("obj:1", 900), S("turnin:1", 10, {"obj:1"}),
    S("obj:2", 1200), S("turnin:2", 20, {"obj:2"}),
    S("accept:9", 30), S("obj:9", 1500, {"accept:9"}),
}
local xp = {["turnin:1"] = 500, ["turnin:2"] = 500}
local function Xp(s) return xp[s.key] end
out = H.BatchTurnins(path, hub, {1, 2000, 0}, {left = 400, xp = Xp})
assert(Keys(out) == "obj:1 turnin:1 obj:2 accept:9 turnin:2 obj:9", "Aufstieg mit der ersten Abgabe: " .. Keys(out))
out = H.BatchTurnins(path, hub, {1, 2000, 0}, {left = 900, xp = Xp})
assert(Keys(out) == "obj:1 turnin:1 obj:2 turnin:2 accept:9 obj:9", "Aufstieg erst mit beiden: " .. Keys(out))
-- Aufstieg nicht in dieser Runde: alles gesammelt
out = H.BatchTurnins(path, hub, {1, 2000, 0}, {left = 5000, xp = Xp})
assert(Keys(out) == "obj:1 obj:2 accept:9 turnin:1 turnin:2 obj:9", "kein Aufstieg: gesammelt: " .. Keys(out))
print("OK test_sammelabgabe_211")
