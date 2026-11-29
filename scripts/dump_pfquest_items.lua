-- Hilfsskript fuer build_recipe_sources.py: liest pfQuest (MIT) in leerer Umgebung und gibt Zeilen aus:
--   V <item> <npc> <anzahl>       Haendler (anzahl > 0 = begrenzter Vorrat)
--   U <item> <npc> <chance>       Beute von Gegner
--   O <item> <objekt> <chance>    Beute aus Objekt (Truhe)
--   N <npc> <fac> <areaID> <x> <y> erster Standort je Gebiet (x/y Prozent, Classic-Rahmen)
--   L <npc> <minlvl> <maxlvl>
--   M <loc> <npc> <name>
-- Aufruf: lua5.1 scripts/dump_pfquest_items.lua <pfQuest-Ordner> <itemID,itemID,...-Datei>
local src, idfile = arg[1], arg[2]
local db = src .. "/db/"
local function Load(file)
    local env = {}
    env.pfDB = setmetatable({}, {__index = function(t, k) local v = {} rawset(t, k, v) return v end})
    local chunk = assert(loadfile(db .. file))
    setfenv(chunk, env)
    chunk()
    return env.pfDB
end
local want = {}
for line in io.lines(idfile) do local id = tonumber(line) if id then want[id] = true end end
local items = Load("items.lua").items.data
local units = Load("units.lua").units.data
local used = {}
for id in pairs(want) do
    local e = items[id]
    if type(e) == "table" then
        for npc, n in pairs(e.V or {}) do print("V", id, npc, n) used[npc] = true end
        for npc, ch in pairs(e.U or {}) do print("U", id, npc, ch) used[npc] = true end
        for obj, ch in pairs(e.O or {}) do print("O", id, obj, ch) end
    end
end
for npc in pairs(used) do
    local u = units[npc]
    if u then
        local seen = {}
        for _, c in ipairs(u.coords or {}) do
            if c[3] and not seen[c[3]] and c[1] and c[2] then
                seen[c[3]] = true
                print("N", npc, u.fac or "-", c[3], c[1], c[2])
            end
        end
        if u.lvl then print("L", npc, (tostring(u.lvl):gsub("%-", " "))) end
    end
end
for _, loc in ipairs({"deDE", "enUS"}) do
    local names = Load(loc .. "/units.lua").units[loc]
    for npc in pairs(used) do
        local n = names[npc]
        if type(n) == "string" then print("M", loc, npc, (n:gsub("[\t\n]", " "))) end
    end
end
