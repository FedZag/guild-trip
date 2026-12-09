-- Fundstellen von Kraeutern und Erzen (Navi › Sammeln, Nutzer 09.12.2026 „Ja, so bauen“) aus QuestieDB (Forever).
--
--   git -C <QuestieDB> pull && (cd <QuestieDB> && lua5.1 tools/export-forever.lua --include-authored)
--   lua5.1 scripts/build_gather_data.lua <QuestieDB-Ordner> [ziel=src/ONE_Nav/GatherData.lua]
--
-- Erlaubnis: Questie-Team (BreakBB) am 17.11.2026, Questie/Questie#8365 – Nutzung unter GPLv3 (wie ONE_QuestDB).
-- Spielobjekte (Vorkommen) mit Fundstellen je Gebiet; Abarten (verwelkt, mager, schlammbedeckt …) zaehlen zur
-- Grundsorte. Namen deutsch/englisch aus Questies Uebersetzungen. Koordinaten: Promille auf der WoW-Karte
-- (uiMapID, Forever-Rahmen), je Karte ein Text aus 6-Ziffer-Gruppen „xxxyyy“.
local src, dest = arg[1], arg[2] or "src/ONE_Nav/GatherData.lua"
assert(src, "Aufruf: lua5.1 scripts/build_gather_data.lua <QuestieDB-Ordner> [Ziel]")

local commit = "?"
do
    local h = io.popen("git -C '" .. src:gsub("'", "") .. "' log -1 --format='%h %ad' --date=short 2>/dev/null")
    if h then commit = h:read("*l") or "?" h:close() end
end

local function Sandbox(file, env)
    local chunk = assert(loadfile(file))
    env = env or {}
    env.loadstring = function(s) local f = assert(loadstring(s)) setfenv(f, {}) return f end
    setfenv(chunk, env)
    return chunk(), env
end
local function LoadString(text) local f = assert(loadstring(text)) setfenv(f, {}) return f() end

local objects = Sandbox(src .. "/src/corrections/Forever/combined/foreverObjectDB.lua")
local AREA = {}
do
    local ZoneDB = {private = {}}
    local loader = {ImportModule = function() return ZoneDB end}
    Sandbox(src .. "/support/Forever/Zones/areaIdToUiMapId.lua", {QuestieLoader = loader})
    for k, v in pairs(LoadString(ZoneDB.private.areaIdToUiMapId)) do AREA[k] = v end
    for k, v in pairs(LoadString(ZoneDB.private.areaIdToUiMapIdOverride or "return {}")) do AREA[k] = v end
end
-- Nur offene Welt (Classic-Gebiete 1411–1458 ohne Kontinente, Forever-eigene Karten >= 2000)
local function OpenWorld(m) return type(m) == "number" and ((m >= 1411 and m <= 1458 and m ~= 1414 and m ~= 1415) or m >= 2000) end

-- deutsche Objektnamen (Questie-Uebersetzung, dazu die Forever-Spuren)
local DE = {}
for _, f in ipairs({"/l10n/Forever/lookupObjects/deDE.lua", "/l10n/Forever/traces/lookupObjects/deDE.lua"}) do
    local text = io.open(src .. f) and io.open(src .. f):read("*a")
    local body = text and text:match('loadstring%(%[%[(.-)%]%]%)')
    if body then for k, v in pairs(LoadString(body)) do if type(v) == "string" and not DE[k] then DE[k] = v end end end
end

-- Sorten: englischer Grundname -> {Art, noetige Fertigkeit (nil = in Forever neu, unbekannt)}
local SORTS = {
    {"Peacebloom", "herb", 1}, {"Silverleaf", "herb", 1}, {"Earthroot", "herb", 15}, {"Mageroyal", "herb", 50},
    {"Briarthorn", "herb", 70}, {"Stranglekelp", "herb", 85}, {"Bruiseweed", "herb", 100}, {"Wild Steelbloom", "herb", 115},
    {"Grave Moss", "herb", 120}, {"Kingsblood", "herb", 125}, {"Liferoot", "herb", 150}, {"Fadeleaf", "herb", 160},
    {"Goldthorn", "herb", 170}, {"Khadgar's Whisker", "herb", 185}, {"Wintersbite", "herb", 195}, {"Firebloom", "herb", 205},
    {"Purple Lotus", "herb", 210}, {"Arthas' Tears", "herb", 220}, {"Sungrass", "herb", 230}, {"Blindweed", "herb", 235},
    {"Ghost Mushroom", "herb", 245}, {"Gromsblood", "herb", 250}, {"Golden Sansam", "herb", 260}, {"Dreamfoil", "herb", 270},
    {"Mountain Silversage", "herb", 280}, {"Plaguebloom", "herb", 285}, {"Icecap", "herb", 290}, {"Black Lotus", "herb", 300},
    {"Copper Vein", "ore", 1}, {"Tin Vein", "ore", 65}, {"Incendicite Mineral Vein", "ore", 65}, {"Silver Vein", "ore", 75},
    {"Lesser Bloodstone Deposit", "ore", 75}, {"Iron Deposit", "ore", 125}, {"Gold Vein", "ore", 155},
    {"Mithril Deposit", "ore", 175}, {"Truesilver Deposit", "ore", 230}, {"Dark Iron Deposit", "ore", 230},
    {"Small Thorium Vein", "ore", 245}, {"Rich Thorium Vein", "ore", 275},
    -- neu in Forever (Fertigkeit nicht in den Daten)
    {"Heavy Thorium Vein", "ore"}, {"Spectral Iron Deposit", "ore"},
    -- nicht dabei: Starsilver Vein, Cold Iron Deposit, Fool's Gold Vein (IDs 4395xx, ohne deutschen Namen in
    -- Questies Forever-Uebersetzung – vermutlich Daten einer anderen WoW-Fassung, nicht in Forever)
}
-- Abarten -> Grundsorte
local VARIANT = {["Wilted Peacebloom"] = "Peacebloom", ["Stunted Silverleaf"] = "Silverleaf", ["Poor Copper Vein"] = "Copper Vein"}
local function Base(name)
    if VARIANT[name] then return VARIANT[name] end
    return (name:gsub("^Ooze Covered ", ""))
end
local SORT = {}
for _, s in ipairs(SORTS) do SORT[s[1]] = {en = s[1], kind = s[2], skill = s[3], maps = {}, seen = {}, best = 0, total = 0} end

for id, o in pairs(objects) do
    local sort = SORT[Base(o[1] or "")]
    if sort and type(o[4]) == "table" then
        local n = 0
        for zone, pts in pairs(o[4]) do
            local m = AREA[zone]
            if OpenWorld(m) then
                sort.maps[m] = sort.maps[m] or {}
                for _, p in ipairs(pts) do
                    local x, y = math.floor(p[1] * 10 + .5), math.floor(p[2] * 10 + .5)
                    if x >= 0 and x <= 999 and y >= 0 and y <= 999 then
                        local key = m .. ":" .. x .. ":" .. y
                        if not sort.seen[key] then
                            sort.seen[key] = true
                            local t = sort.maps[m]
                            t[#t + 1] = ("%03d%03d"):format(x, y)
                            n = n + 1
                        end
                    end
                end
            end
        end
        sort.total = sort.total + n
        -- deutscher Name: vom Objekt der Grundsorte mit den meisten Fundstellen
        if o[1] == sort.en and DE[id] and n >= sort.best then sort.de, sort.best = DE[id], n end
    end
end

local out = {}
local function W(s) out[#out + 1] = s end
W("-- Automatisch erzeugt von scripts/build_gather_data.lua – nicht von Hand aendern.")
W(("-- Quelle: QuestieDB (Forever) %s, Nutzung unter GPLv3 mit Erlaubnis des Questie-Teams (Questie/Questie#8365)."):format(commit))
W("-- Je Sorte: Art (herb/ore), noetige Fertigkeit (nil = neu in Forever), Namen, Fundstellen je Karte (\"xxxyyy\" in Promille).")
W("local _, nav = ...")
W(("nav.GATHER = {source = %q,"):format("QuestieDB " .. commit))
local total = 0
for _, s in ipairs(SORTS) do
    local sort = SORT[s[1]]
    local maps = {}
    for m in pairs(sort.maps) do maps[#maps + 1] = m end
    table.sort(maps)
    if sort.total >= 5 and #maps > 0 then
        assert(sort.de, "kein deutscher Name: " .. sort.en)
        W(("{key = %q, kind = %q, skill = %s, de = %q, en = %q, maps = {"):format(sort.en, sort.kind, tostring(sort.skill), sort.de, sort.en))
        for _, m in ipairs(maps) do
            local pts = sort.maps[m]
            table.sort(pts)
            W(("  [%d] = %q,"):format(m, table.concat(pts)))
        end
        W("}},")
        total = total + sort.total
        io.stderr:write(("%-26s %-6s %5d Fundstellen auf %2d Karten  (%s)\n"):format(sort.en, sort.kind, sort.total, #maps, sort.de))
    else
        io.stderr:write(("%-26s ausgelassen (%d Fundstellen)\n"):format(sort.en, sort.total))
    end
end
W("}")
local f = assert(io.open(dest, "w"))
f:write(table.concat(out, "\n") .. "\n")
f:close()
io.stderr:write(("geschrieben: %s (%d Fundstellen)\n"):format(dest, total))
