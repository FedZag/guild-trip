-- Pruefung: /trip erkunden (09.12.2026) – was gibt Forever Addons zum Erkunden her?
-- Frage des Nutzers: Erfolg „Erkunde Azeroth“ (alle 43 Gebiete) bringt einen Legacy-Punkt; kann Guild Trip
-- zeigen, was noch fehlt, und den Pfeil hinschicken? Prueft: Erfolgs-Funktionen und die Erkundungs-Erfolge
-- samt Teilzielen, Karten-Aufdeckung (C_MapExplorationInfo / alte Overlay-Funktionen), Legacy-Funktionen.
-- Nur Lese-Abfragen, sendet nichts. Ergebnis in GuildTripDevDB.erkundenCheck.
local ONE = _G.ProjectONE
local function DevDB() return (ONE.DevDB and ONE:DevDB()) or ONE.db end

local function Str(v)
    local ok, s = pcall(tostring, v)
    return ok and s or "?"
end

-- alle Globalen und C_-Tabellen, deren Name nach Erfolg/Erkunden/Legacy klingt
local PATTERNS = {"[Aa]chievement", "[Ee]xplor", "[Ll]egacy", "[Oo]verlay", "[Cc]riteria"}
local function Interesting(name)
    for _, p in ipairs(PATTERNS) do if name:find(p) then return true end end
    return false
end

local function ScanGlobals(out)
    for k, v in pairs(_G) do
        if type(k) == "string" then
            if type(v) == "function" and Interesting(k) then
                out.functions[#out.functions + 1] = k
            elseif type(v) == "table" and k:match("^C_") and Interesting(k) then
                local members = {}
                for mk, mv in pairs(v) do if type(mv) == "function" then members[#members + 1] = mk end end
                table.sort(members)
                out.tables[k] = members
            end
        end
    end
    table.sort(out.functions)
end

local function Criteria(id)
    local list = {}
    if type(GetAchievementNumCriteria) ~= "function" or type(GetAchievementCriteriaInfo) ~= "function" then return list end
    local ok, n = pcall(GetAchievementNumCriteria, id)
    for j = 1, (ok and tonumber(n)) or 0 do
        local r = {pcall(GetAchievementCriteriaInfo, id, j)}
        if r[1] then
            list[#list + 1] = {name = Str(r[2]), type = Str(r[3]), done = Str(r[4]), qty = Str(r[5]),
                need = Str(r[6]), asset = Str(r[9]), id = Str(r[11])}
        else
            list[#list + 1] = {err = Str(r[2])}
        end
    end
    return list
end

local function IsExplore(name)
    name = (name or ""):lower()
    return name:find("erkund") or name:find("explor")
end

local function ScanAchievements(out)
    if type(GetCategoryList) ~= "function" or type(GetAchievementInfo) ~= "function" then return end
    local ok, cats = pcall(GetCategoryList)
    if not ok or type(cats) ~= "table" then out.catError = Str(cats) return end
    out.categories = #cats
    for _, cat in ipairs(cats) do
        local catName = type(GetCategoryInfo) == "function" and Str(select(2, pcall(GetCategoryInfo, cat))) or "?"
        local okN, n = pcall(GetCategoryNumAchievements, cat, true)
        for i = 1, (okN and tonumber(n)) or 0 do
            local r = {pcall(GetAchievementInfo, cat, i)}
            if r[1] and r[2] then
                out.total = (out.total or 0) + 1
                if IsExplore(Str(r[3])) or IsExplore(catName) then
                    out.explore[#out.explore + 1] = {id = Str(r[2]), name = Str(r[3]), cat = catName,
                        done = Str(r[5]), criteria = Criteria(r[2])}
                end
            end
        end
    end
end

local function ScanMap(out)
    local M = C_Map
    local okM, mapID = pcall(M and M.GetBestMapForUnit or error, "player")
    out.mapID = okM and mapID or nil
    if not out.mapID then return end
    local X = C_MapExplorationInfo
    if X and X.GetExploredMapTextures then
        local ok, tex = pcall(X.GetExploredMapTextures, out.mapID)
        out.exploredTextures = ok and type(tex) == "table" and #tex or ("Fehler " .. Str(tex))
    end
    if X and X.GetExploredAreaIDsAtPosition and M.GetPlayerMapPosition then
        local okP, pos = pcall(M.GetPlayerMapPosition, out.mapID, "player")
        if okP and pos then
            local ok, ids = pcall(X.GetExploredAreaIDsAtPosition, out.mapID, pos)
            out.areaIDsHere = ok and (type(ids) == "table" and table.concat(ids, ",") or Str(ids)) or ("Fehler " .. Str(ids))
        end
    end
    if type(GetNumMapOverlays) == "function" then
        local ok, n = pcall(GetNumMapOverlays)
        out.oldOverlays = ok and n or ("Fehler " .. Str(n))
    end
end

local function Run()
    local out = {at = time and time() or 0, functions = {}, tables = {}, explore = {}}
    ScanGlobals(out)
    ScanAchievements(out)
    ScanMap(out)
    local direct = {}
    for _, id in ipairs({62053, 42, 43, 44, 45}) do
        if type(GetAchievementInfo) == "function" then
            local r = {pcall(GetAchievementInfo, id)}
            if r[1] and r[2] then direct[#direct + 1] = Str(id) .. "=" .. Str(r[3]) .. (r[5] and " (fertig)" or "") end
        end
    end
    out.direct = direct
    local nTables = 0
    for _ in pairs(out.tables) do nTables = nTables + 1 end
    ONE:Print(("Erkunden-Pruefung: %d Funktionen, %d C_-Tabellen zu Erfolg/Erkunden/Legacy gefunden"):format(#out.functions, nTables))
    ONE:Print(("  Erfolge: %s Kategorien, %s Erfolge, davon %d zum Erkunden"):format(Str(out.categories or "keine"), Str(out.total or 0), #out.explore))
    for i = 1, math.min(3, #out.explore) do
        local e = out.explore[i]
        ONE:Print(("    %s (%s): %d Teilziele"):format(e.name, e.id, #e.criteria))
    end
    ONE:Print(("  Karte %s: aufgedeckte Teile %s, hier %s"):format(Str(out.mapID), Str(out.exploredTextures or "Funktion fehlt"), Str(out.areaIDsHere or "-")))
    if #direct > 0 then ONE:Print("  direkt: " .. table.concat(direct, "; ")) end
    ONE:Print("  Alles steht in GuildTripDevDB.erkundenCheck – bitte einmal /reload, dann kann Claude es lesen.")
    local db = DevDB()
    if db then db.erkundenCheck = out end
end

ONE:RegisterSlash("erkunden", function() Run() end)
