-- Offline-Test: Dungeon-Fokus der Quest-Fuehrung (Nutzer 30.11.2026: "Ja, so bauen") mit echten Daten –
-- Ruinen von Lordaeron (Horde). Dungeon-Modul liefert Vorquests/Dungeonquests (Model:FocusIDs/FocusOf),
-- Hubs.Focus macht daraus den Fahrplan (nur diese Quests, Kette in Folge, Beute-Starts und Stufe gesperrt).
local root = arg[1] or "src"
ProjectONE = {}
assert(loadfile(root .. "/ONE_QuestDB/Data.lua"))()
local Q = GuildTripQuestDB
GuildTripLeveling = GuildTripLeveling or {r = {}, i = {}, dz = {}, sp = {}}
local lev = {}
assert(loadfile(root .. "/ONE_Leveling/Planner.lua"))("ONE_Leveling", lev)
assert(loadfile(root .. "/ONE_Leveling/Hubs.lua"))("ONE_Leveling", lev)
local P, H = lev.Planner, lev.Hubs
local done, log = {}, {}
C_QuestLog = {
    IsQuestFlaggedCompleted = function(id) return done[id] == true end,
    GetLogIndexForQuestID = function(id) return log[id] and 1 or nil end,
}
local level = 20
UnitLevel = function() return level end
UnitFactionGroup = function() return "Horde" end
local d = {}
assert(loadfile(root .. "/ONE_Dungeons/Catalog.lua"))("ONE_Dungeons", d)
assert(loadfile(root .. "/ONE_Dungeons/QuestData.lua"))("ONE_Dungeons", d)
assert(loadfile(root .. "/ONE_Dungeons/Model.lua"))("ONE_Dungeons", d)
local M = d.Model
-- Welt: ein Kontinent je Karte (reicht fuer die Reihenfolge)
local function World(m, x, y) return 1, (m or 0) * 10 + (x or 0) * 5000, (y or 0) * 5000 end
local function Ctx()
    return {me = {level = level, xp = 0, xpMax = P.XP_NEED[level], race = 2, class = 128, faction = "Horde", mapID = 1454, x = .5, y = .5},
        done = function(id) return done[id] == true end, inLog = function(id) return log[id] ~= nil end,
        complete = function(id) return log[id] == "done" end, world = World}
end
local function Has(r, key) return r.follow[key] ~= nil end

-- Daten aus dem Dungeon-Modul
local fd = assert(M:FocusIDs("ruins"), "FocusIDs ruins")
assert(#fd.quests > 0 and #fd.prereqs > 0, "Ruinen: Dungeonquests und Vorquests")
assert(M:FocusOf(451) == "ruins", "451 ist Vorquest der Ruinen")
assert(M:FocusOf(1) == nil, "fremde Quest: kein Fokus-Vorschlag")

-- 1) Stufe 20, Orc: Kette 447 -> 450 -> 451 -> 95216 in der richtigen Folge, nur Fokus-Quests
local r = assert(H.Focus(Ctx(), fd))
assert(r.focus and #r.keys > 0, "Fokus hat Schritte")
assert(Has(r, "accept:451") or Has(r, "accept:447") or Has(r, "accept:450"), "Vorquest-Kette drin")
if Has(r, "turnin:451") and Has(r, "accept:95216") then
    assert(r.follow["turnin:451"] < r.follow["accept:95216"], "Folgequest erst nach Abgabe der Vorquest")
end
for k in pairs(r.follow) do
    local id = tonumber(k:match("%d+$"))
    assert(r.only[id], "nur Fokus-Quests im Fahrplan: " .. k)
end
-- Beute-Start (Endlose Qual Teil 1, 97288) und alles danach: nicht im Fahrplan
assert(r.blocked[97288] and not Has(r, "accept:97289") and not Has(r, "accept:97290"), "Beute-Kette gesperrt")
-- Volks-Sperre: eine Quest nur fuer Orcs/Untote passt zum Tauren nicht (und die Folgequest 92422 auch nicht).
-- 99156 gilt seit QuestieDB 50b0653 (03.12.2026) fuer alle Horde-Voelker – fuer die Pruefung hier kurz auf Orc/Untot
local saveRace = Q.q[99156][3]
Q.q[99156][3] = 18
local tauren = Ctx() tauren.me.race = 32
local rt = assert(H.Focus(tauren, fd))
assert(not Has(rt, "accept:99156") and not Has(rt, "accept:92422"), "Volk passt nicht: Kette gesperrt")
Q.q[99156][3] = saveRace
-- Dungeonquests: nur annehmen (Ziel im Dungeon), keine Ziele/Abgabe
for _, ids in ipairs(fd.quests) do
    local e = Q.q[ids[1]]
    if e and GuildTripLeveling.dz[e[14] or 0] then assert(not Has(r, "obj:" .. ids[1]), "Dungeon-Ziel nicht im Fahrplan") end
end
-- andere Quest im Log wartet ("focus"), kein "Nicht im Plan"
log[1090] = "open"
r = H.Focus(Ctx(), fd)
assert(r.waiting[1090] == "focus", "andere Quest im Log wartet")
log[1090] = nil

-- 2) zu niedrig fuer die Dungeonquests (ab 15): Kette ja, Dungeonquests warten -> waitLevel
level = 12
r = H.Focus(Ctx(), M:FocusIDs("ruins"))
assert(r.waitLevel == 15, "Rest erst ab Stufe 15: " .. tostring(r.waitLevel))
for k in pairs(r.follow) do
    local e = Q.q[tonumber(k:match("%d+$"))]
    if k:match("^accept") then assert((e[2] or 0) <= 12, "nichts annehmen ueber der Mindeststufe: " .. k) end
end
level = 20

-- 3) zu hohe Vorquest (Queststufe > Stufe + 2): bleibt drin, markiert
r = H.Focus(Ctx(), {prereqs = {{451}}, quests = {}})
level = 15
local r15 = H.Focus(Ctx(), {prereqs = {{451}}, quests = {}})
assert(r15.high[451] and Has(r15, "accept:451"), "zu hohe Vorquest: drin und markiert")
level = 20

-- 4) alles erledigt: nichts zu tun (Fokus endet)
for _, ids in ipairs(fd.quests) do for _, id in ipairs(ids) do log[id] = "open" end end
for _, ids in ipairs(fd.prereqs) do for _, id in ipairs(ids) do done[id] = true end end
local fd2 = M:FocusIDs("ruins")
r = H.Focus(Ctx(), fd2)
assert(#r.keys == 0 and not r.waitLevel, "alles erledigt bzw. im Log: Fokus fertig")

-- 5) Planer: ctx.only laesst nur Fokus-Quests als Kandidaten zu (Quelle pruefen)
local src = io.open(root .. "/ONE_Leveling/Planner.lua"):read("*a")
assert(src:find("if ctx.only and not ctx.only[id] then cand[id] = nil end", 1, true), "Planer filtert auf ctx.only")
print("OK test_dungeonfocus_194")
