-- Project ONE Berufe: eigene und geteilte Rezepte.
-- Belegt im Forever-Spieltest (12.11.2026): Beim Oeffnen eines Berufsfensters
-- liefert C_TradeSkillUI.GetAllRecipeIDs alle Rezepte des Berufs, jeweils mit
-- learned-Flag, Name und Ergebnis-Gegenstand. Eine recipeID ist eine Zauber-ID.
-- Gespeichert wird: eigene gelernte Rezepte (pro Charakter) und – nur wenn
-- Mitglieder es freigeben – ihre Rezeptlisten mit Datenstand (fuer offline).
local _, crafting = ...
local ONE = _G.ProjectONE
-- Uebersetzung (ONE.T); ohne Sprachmodul bleibt der deutsche Text.
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end
local Recipes = {maxGuildAge = 30 * 24 * 3600}
crafting.Recipes = Recipes

local function Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    -- alle Rueckgabewerte durchreichen (nicht nur die ersten paar: online ist bei GetGuildRosterInfo der 9.)
    local r = {pcall(fn, ...)}
    if r[1] then return unpack(r, 2, math.max(2, table.maxn(r))) end return nil
end
local function Now() return Call(GetServerTime) or (type(time) == "function" and time()) or 0 end
local function Me()
    local name, realm = Call(UnitFullName, "player")
    if name then return (realm and realm ~= "") and (name .. "-" .. realm) or name end
    return Call(UnitName, "player") or "?"
end
Recipes.Me = Me
Recipes.Now = Now

function Recipes:Store()
    if not ONE.db then return {chars = {}, guild = {}, names = {}} end
    ONE.db.crafting = type(ONE.db.crafting) == "table" and ONE.db.crafting or {}
    local s = ONE.db.crafting
    s.chars = type(s.chars) == "table" and s.chars or {}
    s.guild = type(s.guild) == "table" and s.guild or {}
    s.names = type(s.names) == "table" and s.names or {}
    s.shareChars = type(s.shareChars) == "table" and s.shareChars or {}
    return s
end

-- Eigener Charakter: {prof = {skill, max, stamp, recipes = {[recipeID] = itemID or 0}}}
function Recipes:Mine()
    local s = self:Store()
    s.chars[Me()] = type(s.chars[Me()]) == "table" and s.chars[Me()] or {}
    return s.chars[Me()]
end

-- Liest das gerade offene Berufsfenster aus (nur gelernte Rezepte).
function Recipes:Capture()
    if not (C_TradeSkillUI and type(C_TradeSkillUI.GetAllRecipeIDs) == "function") then return nil end
    if Call(C_TradeSkillUI.IsTradeSkillLinked) == true then return nil end -- fremder Beruf per Link
    local base = Call(C_TradeSkillUI.GetBaseProfessionInfo)
    local prof = type(base) == "table" and base.professionName
    if type(prof) ~= "string" or prof == "" then return nil end
    local ids = Call(C_TradeSkillUI.GetAllRecipeIDs)
    if type(ids) ~= "table" then return nil end
    local names = self:Store().names
    local recipes, count = {}, 0
    for _, id in ipairs(ids) do
        local info = Call(C_TradeSkillUI.GetRecipeInfo, id)
        if type(info) == "table" and info.learned == true then
            local out = Call(C_TradeSkillUI.GetRecipeOutputItemData, id)
            local itemID = type(out) == "table" and tonumber(out.itemID) or 0
            recipes[id] = itemID
            if type(info.name) == "string" and info.name ~= "" then names[id] = info.name end
            if itemID > 0 then self:CaptureReagents(id, itemID, out) end
            count = count + 1
        end
    end
    self:Mine()[prof] = {skill = tonumber(base.skillLevel) or 0, max = tonumber(base.maxSkillLevel) or 0,
        stamp = Now(), recipes = recipes, line = tonumber(base.professionID)}
    return prof, count
end

-- Zutaten je hergestelltem Gegenstand merken (fuer "Lohnt sich das Herstellen?", 28.11.2026).
-- make[itemID] = {recipe = id, n = Stueckzahl je Herstellung, r = {{itemID, Anzahl}, ...}}
-- Neuer Client: C_TradeSkillUI.GetRecipeSchematic; sonst alte GetTradeSkillReagentInfo-Schnittstelle (nicht da: nichts).
function Recipes:CaptureReagents(recipeID, itemID, out)
    local s = self:Store()
    s.make = type(s.make) == "table" and s.make or {}
    local T = C_TradeSkillUI
    local sch = T and Call(T.GetRecipeSchematic, recipeID, false)
    if type(sch) ~= "table" or type(sch.reagentSlotSchematics) ~= "table" then return false end
    local list = {}
    for _, slot in ipairs(sch.reagentSlotSchematics) do
        local r = type(slot) == "table" and type(slot.reagents) == "table" and slot.reagents[1]
        local id = type(r) == "table" and tonumber(r.itemID)
        local n = tonumber(slot.quantityRequired)
        -- nur Pflicht-Zutaten (wahlweise Zusaetze zaehlen nicht)
        if id and n and n > 0 and (slot.required == nil or slot.required == true) then list[#list + 1] = {id, n} end
    end
    if #list == 0 then return false end
    local n = tonumber(sch.quantityMin) or (type(out) == "table" and tonumber(out.quantity)) or 1
    s.make[itemID] = {recipe = recipeID, n = math.max(1, n), r = list}
    return true
end

-- Rezeptname: aus dem eigenen Berufsfenster gemerkt, sonst Zauber-Name (recipeID = Zauber-ID).
function Recipes:Name(recipeID)
    local names = self:Store().names
    if names[recipeID] then return names[recipeID] end
    local name = C_Spell and Call(C_Spell.GetSpellName, recipeID)
    if type(name) == "string" and name ~= "" then names[recipeID] = name return name end
    return T("Rezept %s", tostring(recipeID))
end
function Recipes:ItemName(itemID)
    if not itemID or itemID == 0 then return nil end
    local name = C_Item and Call(C_Item.GetItemNameByID, itemID)
    if type(name) == "string" and name ~= "" then return name end
    -- je Gegenstand nur EINMAL nachladen lassen: jede Antwort loest ein
    -- ITEM_DATA_LOAD_RESULT aus (bis 0.6.4 eine Lawine aus Seiten-Neuaufbauten)
    self.requested = self.requested or {}
    if not self.requested[itemID] and C_Item and type(C_Item.RequestLoadItemDataByID) == "function" then
        self.requested[itemID] = true
        pcall(C_Item.RequestLoadItemDataByID, itemID)
    end
    return nil
end
function Recipes:ItemLink(itemID)
    if not itemID or itemID == 0 then return nil end
    local _, link = Call(C_Item and C_Item.GetItemInfo, itemID)
    return link
end

-- Geteilte Daten anderer Mitglieder (inkl. offline, mit Stand). Alte Staende verfallen.
function Recipes:SetGuildProfession(name, prof, skill, max, stamp, recipes)
    local s = self:Store()
    s.guild[name] = type(s.guild[name]) == "table" and s.guild[name] or {}
    s.guild[name][prof] = {skill = skill, max = max, stamp = stamp, recipes = recipes or {}}
end
function Recipes:RemoveMember(name)
    local s = self:Store()
    s.guild[name] = nil
    -- Freigabe zurueckgezogen: auch den Namen bei seinen Lehrer-Funden entfernen.
    for _, t in pairs(type(s.trainers) == "table" and s.trainers or {}) do
        if t.by == name then t.by = nil end
    end
end
function Recipes:Prune(rosterNames)
    local s, now = self:Store(), Now()
    for name, profs in pairs(s.guild) do
        local keep = false
        for prof, data in pairs(profs) do
            if now - (data.stamp or 0) > self.maxGuildAge then profs[prof] = nil else keep = true end
        end
        -- Wer nicht mehr in der Gilde ist, verschwindet (nur wenn die Liste bekannt ist).
        if rosterNames and next(rosterNames) and not rosterNames[name] and not rosterNames[(name:match("^[^-]+") or name)] then keep = false end
        if not keep then s.guild[name] = nil end
    end
    -- Lehrer-Funde: Ort des Lehrers bleibt, der Name des Finders verfaellt wie Rezepte.
    for _, t in pairs(type(s.trainers) == "table" and s.trainers or {}) do
        if t.by and now - (t.seen or 0) > self.maxGuildAge then t.by = nil end
    end
    -- Berufs-Links aus dem Chat verfallen ebenfalls nach 30 Tagen
    if crafting.ChatLinks then crafting.ChatLinks:Prune(now) end
end

-- Alle Herstellbaren: {key = recipeID, name, itemID, prof, crafters = {{name, skill, stamp, me}}}
function Recipes:Catalog()
    local s = self:Store()
    local byRecipe, list = {}, {}
    local function Add(owner, prof, data, me)
        for id, itemID in pairs(data.recipes or {}) do
            local entry = byRecipe[id]
            if not entry then
                entry = {recipeID = id, itemID = itemID, prof = prof, crafters = {}}
                byRecipe[id] = entry
                list[#list + 1] = entry
            end
            entry.crafters[#entry.crafters + 1] = {name = owner, skill = data.skill, stamp = data.stamp, me = me}
        end
    end
    for prof, data in pairs(self:Mine()) do Add(Me(), prof, data, true) end
    for owner, profs in pairs(s.guild) do
        if owner ~= Me() then for prof, data in pairs(profs) do Add(owner, prof, data, false) end end
    end
    -- 0.7.2: Berufs-Links aus dem Chat (nur lokal gemerkt, "hat verlinkt" statt sicher)
    local function Has(entry, owner)
        for _, c in ipairs(entry.crafters) do
            if (c.name:match("^[^-]+") or c.name):lower() == (owner:match("^[^-]+") or owner):lower() then return true end
        end
    end
    for owner, p in pairs(type(s.chat) == "table" and s.chat or {}) do
        if type(p) == "table" and owner ~= Me() then
            for id, r in pairs(type(p.recipes) == "table" and p.recipes or {}) do
                local entry = byRecipe[id]
                if not entry then
                    entry = {recipeID = id, itemID = 0, prof = r.prof, crafters = {}}
                    byRecipe[id] = entry
                    list[#list + 1] = entry
                end
                if not Has(entry, owner) then
                    local trade = type(p.profs) == "table" and p.profs[r.prof]
                    entry.crafters[#entry.crafters + 1] = {name = owner, stamp = r.stamp, chat = true, src = r.src,
                        link = trade and trade.link or nil}
                end
            end
            -- ganzer Beruf verlinkt: eigener Eintrag "Schneiderei (ganzer Beruf)"
            for prof, t in pairs(type(p.profs) == "table" and p.profs or {}) do
                local key = "trade:" .. prof
                local entry = byRecipe[key]
                if not entry then
                    entry = {recipeID = key, itemID = 0, prof = prof, trade = true, crafters = {}}
                    byRecipe[key] = entry
                    list[#list + 1] = entry
                end
                entry.crafters[#entry.crafters + 1] = {name = owner, stamp = t.stamp, chat = true, src = t.src, link = t.link}
            end
        end
    end
    return list
end
