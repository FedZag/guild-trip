-- Pruefung: /trip legacycheck (09.12.2026; anfangs /trip klassisch, das ist jetzt das Klassisch-Fenster) – was gibt Forever Addons zum Legacy-System („Klassisch“) her?
-- Die 65 Herausforderungen (je 1 Punkt) sind Erfolge; in den Spieldaten gibt es sie zweimal (Kennzeichen
-- 0x08000000 bzw. 0x10000000, vermutlich normal/Hardcore). Prueft: welcher Satz gilt (gueltig, Kategorie, erledigt),
-- Kategorien der Erfolge, Legacy-Waehrung, Talent-Funktionen (Legacy-Baeume laufen laut Spieldaten ueber
-- „Trait Config“). Nur Lese-Abfragen, sendet nichts. Ergebnis in GuildTripDevDB.klassischCheck.
local ONE = _G.ProjectONE
local function DevDB() return (ONE.DevDB and ONE:DevDB()) or ONE.db end

local function Str(v)
    local ok, s = pcall(tostring, v)
    return ok and s or "?"
end

-- Erfolge mit Belohnung „1 Legacy-Punkt“ (Forever-Build 1.60.1.71309)
local IDS = {684, 61499, 61500, 61501, 61502, 61503, 61504, 61989, 61992, 61993, 61994, 61995, 61996, 61997, 61998,
    61999, 62000, 62001, 62002, 62003, 62004, 62005, 62006, 62007, 62008, 62009, 62010, 62011, 62012, 62013, 62014,
    62015, 62016, 62017, 62018, 62019, 62020, 62021, 62022, 62023, 62024, 62025, 62026, 62028, 62029, 62030, 62031,
    62032, 62033, 62034, 62035, 62041, 62042, 62043, 62044, 62045, 62046, 62047, 62048, 62049, 62054, 62382, 63340,
    63341, 63342, 63969, 63970, 63971, 63972, 63973, 63974, 63975, 63976, 63977, 63978, 63979, 63980, 63981, 63982,
    63983, 63984, 63985, 63986, 63987, 63988, 63989, 63990, 63991, 63992, 63993, 63994, 63995, 63996, 63997, 63998,
    63999, 64000, 64001, 64002, 64003, 64004, 64005, 64006, 64007, 64008, 64009, 64010, 64011, 64012, 64013, 64014,
    64015, 64016, 64017, 64018, 64019, 64020, 64021, 64022, 64023, 64024, 64025, 64026, 64027, 64028, 64029, 64030,
    64031, 64032, 64033}

local function Achievements(out)
    if type(GetAchievementInfo) ~= "function" then return end
    local AI = C_AchievementInfo
    for _, id in ipairs(IDS) do
        local r = {pcall(GetAchievementInfo, id)}
        local e = {id = id}
        if r[1] and r[2] then
            -- id, name, points, completed, month, day, year, description, flags, icon, reward, isGuild, wasEarnedByMe, earnedBy
            e.name, e.done, e.flags, e.reward, e.mine, e.by = Str(r[3]), Str(r[5]), Str(r[10]), Str(r[12]), Str(r[14]), Str(r[15])
            e.desc = Str(r[9])
        else
            e.err = Str(r[2] or "nil")
        end
        if AI and AI.IsValidAchievement then e.valid = Str(select(2, pcall(AI.IsValidAchievement, id))) end
        if type(GetAchievementCategory) == "function" then
            local ok, cat = pcall(GetAchievementCategory, id)
            e.cat = ok and cat or nil
            if ok and cat and type(GetCategoryInfo) == "function" then
                local okI, title, parent = pcall(GetCategoryInfo, cat)
                e.catName = okI and Str(title) or nil
                if okI and parent and parent > 0 then e.parentName = Str(select(2, pcall(GetCategoryInfo, parent))) end
            end
        end
        if type(GetAchievementNumCriteria) == "function" then
            local ok, n = pcall(GetAchievementNumCriteria, id)
            e.criteria = ok and n or nil
            if ok and tonumber(n) and n > 0 and n <= 30 then
                e.crit = {}
                for j = 1, n do
                    local c = {pcall(GetAchievementCriteriaInfo, id, j)}
                    if c[1] then e.crit[#e.crit + 1] = Str(c[2]) .. "|" .. Str(c[3]) .. "|" .. Str(c[4]) .. "|" .. Str(c[5]) .. "/" .. Str(c[6]) .. "|a" .. Str(c[9]) end
                end
            end
        end
        out.achievements[#out.achievements + 1] = e
    end
end

local function Categories(out)
    if type(GetCategoryList) ~= "function" then return end
    local ok, cats = pcall(GetCategoryList)
    if not ok or type(cats) ~= "table" then return end
    for _, cat in ipairs(cats) do
        local okI, title, parent = pcall(GetCategoryInfo, cat)
        local okN, n, done = pcall(GetCategoryNumAchievements, cat, true)
        out.categories[#out.categories + 1] = {id = cat, name = okI and Str(title) or "?", parent = okI and parent or nil,
            n = okN and n or nil, done = okN and done or nil}
    end
end

-- Waehrungen (Legacy-Punkte? „Legacy Talent Reset Charges“)
local function Currencies(out)
    local C = C_CurrencyInfo
    if not (C and C.GetCurrencyListSize and C.GetCurrencyListInfo) then out.currencyApi = "fehlt" return end
    local ok, n = pcall(C.GetCurrencyListSize)
    for i = 1, (ok and n) or 0 do
        local okI, info = pcall(C.GetCurrencyListInfo, i)
        if okI and type(info) == "table" then
            out.currencies[#out.currencies + 1] = Str(info.name) .. "=" .. Str(info.quantity) .. (info.isHeader and " (Kopf)" or "")
        end
    end
end

-- Talent-/Trait-Funktionen
local function Traits(out)
    for k, v in pairs(_G) do
        if type(k) == "string" and type(v) == "table" and k:match("^C_") and (k:find("Trait") or k:find("Talent") or k:find("Legacy") or k:find("Currency")) then
            local members = {}
            for mk, mv in pairs(v) do if type(mv) == "function" then members[#members + 1] = mk end end
            table.sort(members)
            out.tables[k] = table.concat(members, " ")
        end
    end
    local CT = C_Traits
    if CT and CT.GetConfigIDByTreeID then out.configByTree = "vorhanden" end
    if CT and CT.GetConfigsByType then
        for _, t in ipairs({0, 1, 2, 3, 4, 5}) do
            local ok, list = pcall(CT.GetConfigsByType, t)
            if ok and type(list) == "table" and #list > 0 then out.configs[#out.configs + 1] = "Typ " .. t .. ": " .. table.concat(list, ",") end
        end
    end
    local CC = C_ClassTalents
    if CC and CC.GetActiveConfigID then out.activeConfig = Str(select(2, pcall(CC.GetActiveConfigID))) end
end

-- Legacy-Baeume ueber C_Traits (Typ-3-Konfiguration, 09.12.2026: GetConfigsByType liefert Typ 3 und 4)
local function SpellName(id)
    if not id then return nil end
    if C_Spell and C_Spell.GetSpellName then local ok, n = pcall(C_Spell.GetSpellName, id) if ok and n then return Str(n) end end
    if type(GetSpellInfo) == "function" then local ok, n = pcall(GetSpellInfo, id) if ok and n then return Str(n) end end
end
local function Trees(out)
    local CT = C_Traits
    if not (CT and CT.GetConfigsByType and CT.GetConfigInfo) then return end
    for _, t in ipairs({3, 4}) do
        local okL, list = pcall(CT.GetConfigsByType, t)
        for _, cfg in ipairs(okL and type(list) == "table" and list or {}) do
            local okI, info = pcall(CT.GetConfigInfo, cfg)
            local c = {id = cfg, type = t, name = okI and type(info) == "table" and Str(info.name) or "?", trees = {}}
            for _, tree in ipairs(okI and type(info) == "table" and info.treeIDs or {}) do
                local tr = {id = tree, currency = {}, nodes = {}}
                if CT.GetTreeCurrencyInfo then
                    local okC, cur = pcall(CT.GetTreeCurrencyInfo, cfg, tree, false)
                    for _, x in ipairs(okC and type(cur) == "table" and cur or {}) do
                        tr.currency[#tr.currency + 1] = ("Waehrung %s: hat %s, max %s, ausgegeben %s"):format(Str(x.traitCurrencyID), Str(x.quantity), Str(x.maxQuantity), Str(x.spent))
                        if CT.GetTraitCurrencyInfo then
                            local r = {pcall(CT.GetTraitCurrencyInfo, x.traitCurrencyID)}
                            tr.currency[#tr.currency + 1] = "  Info: " .. Str(r[2]) .. " " .. Str(r[3]) .. " " .. Str(r[4]) .. " " .. Str(r[5])
                        end
                    end
                end
                local okN, nodes = pcall(CT.GetTreeNodes, tree)
                for i, node in ipairs(okN and type(nodes) == "table" and nodes or {}) do
                    if i > 40 then break end
                    local okD, ni = pcall(CT.GetNodeInfo, cfg, node)
                    if okD and type(ni) == "table" and ni.ID and ni.ID ~= 0 then
                        local name
                        local entry = ni.entryIDs and ni.entryIDs[1]
                        if entry and CT.GetEntryInfo then
                            local okE, ei = pcall(CT.GetEntryInfo, cfg, entry)
                            if okE and type(ei) == "table" and ei.definitionID and CT.GetDefinitionInfo then
                                local okF, di = pcall(CT.GetDefinitionInfo, ei.definitionID)
                                if okF and type(di) == "table" then name = (di.overrideName ~= "" and di.overrideName) or SpellName(di.spellID) end
                            end
                        end
                        tr.nodes[#tr.nodes + 1] = ("%s: %s/%s %s"):format(Str(name or node), Str(ni.currentRank), Str(ni.maxRanks), ni.isAvailable and "verfuegbar" or "")
                    end
                end
                c.trees[#c.trees + 1] = tr
            end
            out.trees[#out.trees + 1] = c
        end
    end
    if CT.GetTraitCurrencyForAchievement then
        for _, id in ipairs({61994, 61499, 62382, 63978}) do
            local r = {pcall(CT.GetTraitCurrencyForAchievement, id)}
            out.forAchievement[#out.forAchievement + 1] = id .. "=" .. Str(r[2]) .. "," .. Str(r[3])
        end
    end
end

local function Run()
    local out = {at = time and time() or 0, achievements = {}, categories = {}, currencies = {}, tables = {}, configs = {},
        trees = {}, forAchievement = {}}
    Achievements(out)
    Categories(out)
    Currencies(out)
    Traits(out)
    Trees(out)
    local valid, done, setA, setB = 0, 0, 0, 0
    for _, e in ipairs(out.achievements) do
        if e.name then valid = valid + 1 end
        if e.done == "true" then
            done = done + 1
            if e.id >= 63969 then setB = setB + 1 else setA = setA + 1 end
        end
    end
    local nTables = 0
    for _ in pairs(out.tables) do nTables = nTables + 1 end
    ONE:Print(("Klassisch-Pruefung: %d von %d Herausforderungen lesbar, erledigt %d (Satz 1: %d, Satz 2: %d)"):format(valid, #IDS, done, setA, setB))
    ONE:Print(("  %d Erfolgs-Kategorien, %d Waehrungen, %d Talent-Tabellen, Konfigurationen: %s"):format(#out.categories,
        #out.currencies, nTables, #out.configs > 0 and table.concat(out.configs, "; ") or "keine"))
    for _, c in ipairs(out.trees) do
        local nodes = 0
        for _, tr in ipairs(c.trees) do nodes = nodes + #tr.nodes end
        ONE:Print(("  Konfiguration %s (Typ %d, %s): %d Baeume, %d Knoten"):format(Str(c.id), c.type, c.name, #c.trees, nodes))
    end
    ONE:Print("  Alles steht in GuildTripDevDB.klassischCheck – bitte einmal /reload, dann kann Claude es lesen.")
    local db = DevDB()
    if db then db.klassischCheck = out end
end

ONE:RegisterSlash("legacycheck", function() Run() end)
