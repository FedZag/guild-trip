-- Importiert Bosse und Beute aus dem Addon "Dungeon Codex" (Baxter × DLDVLPR,
-- https://www.curseforge.com/wow/addons/dungeon-codex, Projekt 1715265) in das Guild-Trip-Format.
-- Das Addon steht unter GPL-2.0; der Autor hat am 19.11.2026 ausdruecklich erlaubt, die Boss- und
-- Beute-Daten in Guild Trip unter GPL-3.0-or-later zu nutzen, und am 14.12.2026 bestaetigt, dass das
-- auch fuer die Teile aus Wowhead und Exehns "Dungeon Journal" in v2 gilt (docs/ANFRAGEN_DATEN.md, Abschnitt 3).
--
-- Uebernommen werden NUR die neun Forever-eigenen Dungeons. Die Classic-Dungeons in Dungeon Codex
-- stammen aus AtlasLootClassic (GPL-2.0 ohne "or later") und werden hier nicht uebernommen.
--
-- Aufruf (Zip von CurseForge in einen eigenen leeren Ordner laden und entpacken):
--   lua5.1 scripts/import_codex.lua <Pfad/DungeonCodex> [alte BossData.lua] > src/ONE_Dungeons/BossData.lua
-- Die alte BossData.lua liefert deutsche Namen und Stufen, die v2 nicht mehr enthaelt.
--
-- Die fremden Dateien werden NICHT ausgefuehrt, nur als Text gelesen.
local dir, keepPath = arg[1], arg[2]
assert(dir, "Aufruf: lua5.1 scripts/import_codex.lua <Ordner DungeonCodex> [alte BossData.lua]")

local function ReadFile(path)
    local f = assert(io.open(path, "rb"))
    local text = f:read("*a")
    f:close()
    return text
end

local toc = ReadFile(dir .. "/DungeonCodex.toc")
assert(toc:find("## Title: Dungeon Codex", 1, true), "Das ist nicht Dungeon Codex")
assert(toc:find("## X-Curse-Project-ID: 1715265", 1, true), "Falsches CurseForge-Projekt")
assert(ReadFile(dir .. "/LICENSE"):find("GNU GENERAL PUBLIC LICENSE%s+Version 2"), "Lizenz hat sich geaendert – erst pruefen")
local version = assert(toc:match("## Version: ([%w%.%-]+)"), "Version fehlt")
local data = ReadFile(dir .. "/Data.lua")
local enc = ReadFile(dir .. "/Encounters.lua")

-- Codex-Kartennummer -> Guild-Trip-Katalog (src/ONE_Dungeons/Catalog.lua)
local WANTED = {
    {codex = 3065, en = "The Hall of Thanes", key = "thanes"},
    {codex = 2999, en = "Ruins of Lordaeron", key = "ruins"},
    {codex = 2998, en = "Excavation Site: Wetlands", key = "excavation"},
    {codex = 2959, en = "City of Dalaran", key = "dalaran"},
    {codex = 2970, en = "The Drowned City", key = "drowned"},
    {codex = 3039, en = "Krol'dok Stronghold", key = "krol"},
    {codex = 2994, en = "Alcaz Prison", key = "alcaz"},
    {codex = 2974, en = "Blackmaw Hold", key = "blackmaw"},
    {codex = 3001, en = "The Shaper's Terrace", key = "shaper"},
}

-- Deutsche Namen und Stufen aus der alten Datei (gleiche NPC-Nummer)
local keep = {}
if keepPath then
    local pos = 0
    for line in ReadFile(keepPath):gmatch("[^\n]+") do
        local npc = tonumber(line:match("{npc = (%d+)"))
        if npc then
            pos = pos + 1
            keep[npc] = {de = line:match('de = "([^"]+)"'), level = tonumber(line:match("level = (%d+)")),
                rare = line:find("rare = true", 1, true) and true or nil, pos = pos}
        end
    end
end

local function Block(id, en)
    local s = data:find("DungeonCodexData[" .. id .. "]={", 1, true)
    assert(s, "Karte fehlt: " .. id)
    local name = data:match('^DungeonCodexData%[' .. id .. '%]={%s*name="([^"]+)"', s)
    assert(name == en, "Karte " .. id .. " heisst jetzt " .. tostring(name) .. " statt " .. en)
    local b = assert(enc:find("DungeonCodexEncounters[" .. id .. "] = {", 1, true), "Bosse fehlen: " .. en)
    local e = enc:find("\n}", b, true)
    return enc:sub(b, e)
end

local function Numbers(text)
    local list = {}
    for n in (text or ""):gmatch("%d+") do list[#list + 1] = tonumber(n) end
    return list
end

local function Boss(line)
    local npc = tonumber(line:match("{ id = (%d+)"))
    if not npc then return nil end
    local b = {npc = npc}
    b.name = assert(line:match('name = "(.-)", '), "Bossname fehlt: " .. npc):gsub('\\"', '"')
    local k = keep[npc] or {}
    b.rare = (line:find("rare = true", 1, true) or k.rare) and true or nil
    b.items = Numbers(line:match("loot = {([^}]*)}"))
    b.de, b.level, b.pos = k.de, k.level, k.pos
    return b
end

local function Q(s) return string.format("%q", s) end

local out = {}
local function W(s) out[#out + 1] = s end
W("-- ERZEUGT mit scripts/import_codex.lua – nicht von Hand aendern.")
W("-- Bosse und Beute aus \"Dungeon Codex\" " .. version .. " von Baxter x DLDVLPR (CurseForge-Projekt 1715265).")
W("-- Dungeon Codex steht unter GPL-2.0; Nutzung dieser Boss-/Beute-Daten in Guild Trip unter")
W("-- GPL-3.0-or-later ausdruecklich erlaubt vom Autor am 19.11.2026, fuer v2 (Beute nach Wowhead, seltene")
W("-- Gegner aus Exehns Dungeon Journal) bestaetigt am 14.12.2026 (docs/ANFRAGEN_DATEN.md, THIRD_PARTY.md).")
W("local _, dungeons = ...")
W("")
W("dungeons.BossData = {")
W("    source = {name = \"Dungeon Codex\", author = \"Baxter x DLDVLPR\", version = " .. Q(version)
    .. ", license = \"GPL-2.0, Daten mit Erlaubnis unter GPL-3.0-or-later\", url = \"https://www.curseforge.com/wow/addons/dungeon-codex\"},")
local total, items = 0, 0
for _, want in ipairs(WANTED) do
    W("    " .. want.key .. " = {")
    -- Reihenfolge: bekannte Bosse wie bisher (Laufweg), neue danach wie im Codex, seltene zuletzt
    local list = {}
    for line in Block(want.codex, want.en):gmatch("[^\n]+") do
        local b = Boss(line)
        if b then
            b.sort = (b.rare and 2000 or 0) + (b.pos or (1000 + #list))
            list[#list + 1] = b
        end
    end
    table.sort(list, function(x, y) return x.sort < y.sort end)
    local n = 0
    for _, b in ipairs(list) do
        do
            n, total, items = n + 1, total + 1, items + #b.items
            local parts = {"npc = " .. b.npc, "name = " .. Q(b.name)}
            if b.de and b.de ~= b.name then parts[#parts + 1] = "de = " .. Q(b.de) end
            if b.level then parts[#parts + 1] = "level = " .. b.level end
            if b.rare then parts[#parts + 1] = "rare = true" end
            parts[#parts + 1] = "items = {" .. table.concat(b.items, ", ") .. "}"
            W("        {" .. table.concat(parts, ", ") .. "},")
        end
    end
    assert(n > 0, "Keine Bosse: " .. want.en)
    W("    },")
end
W("}")
io.write(table.concat(out, "\n"), "\n")
io.stderr:write(string.format("Dungeon Codex %s: %d Dungeons, %d Bosse, %d Gegenstaende\n", version, #WANTED, total, items))
