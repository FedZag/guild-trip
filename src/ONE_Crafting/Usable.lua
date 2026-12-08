-- Guild Trip Berufe: Kannst du den Gegenstand, den du dir herstellen lassen willst, ueberhaupt nutzen?
-- (Nutzer 08.12.2026: „sicherstellen, dass der user dieses item … auch nutzen kann. beispiel: du kannst das item nur
-- tragen, wenn du ingenieurskunst 100 kannst, du bist aber kein ingenieur“ -> „Erst nachfragen“.)
--  * Beruf (ItemReq.s, „Benötigt Ingenieurskunst (100)“) gegen deine Berufe (GetProfessions, sonst Berufsfenster)
--  * Klasse (ItemReq.c) und Ruestung/Waffe (Klassen-Modul, Gear.Cannot) – wenn geladen
--  * Stufe nur als Hinweis (man laesst sich oft etwas fuer spaeter herstellen)
-- Ergebnis: {hard = {Grund, …}, soft = {Grund, …}} oder nil, wenn nichts dagegen spricht.
local _, crafting = ...
local ONE = _G.ProjectONE
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end
local function Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b, c, d, e = pcall(fn, ...)
    if ok then return a, b, c, d, e end
end

local U = {}
crafting.Usable = U

-- Berufsnamen fuer die Meldung (deutsch, englisch)
U.NAMES = {[164] = {"Schmiedekunst", "Blacksmithing"}, [165] = {"Lederverarbeitung", "Leatherworking"},
    [171] = {"Alchemie", "Alchemy"}, [197] = {"Schneiderei", "Tailoring"}, [202] = {"Ingenieurskunst", "Engineering"},
    [333] = {"Verzauberkunst", "Enchanting"}, [185] = {"Kochkunst", "Cooking"}, [129] = {"Erste Hilfe", "First Aid"},
    [186] = {"Bergbau", "Mining"}, [182] = {"Kräuterkunde", "Herbalism"}, [393] = {"Kürschnerei", "Skinning"},
    [356] = {"Angeln", "Fishing"}}

function U.LineName(line)
    local n = U.NAMES[line]
    if not n then return tostring(line) end
    return (ONE.Language and ONE:Language() == "en") and n[2] or n[1]
end

-- Eigene Fertigkeit je Beruf {[Linie] = Wert}; nil, wenn das Spiel sie nicht liefert (dann keine Berufs-Warnung)
function U.MySkills()
    local lines = crafting.Finder and crafting.Finder.LINES or {}
    local out, known = {}, false
    local S = ONE.Skills
    if S and S.ReadProfessions then
        local ok, list = pcall(S.ReadProfessions, S)
        if ok and type(list) == "table" then
            known = true
            for _, r in ipairs(list) do
                local line = lines[r.name]
                if line then out[line] = math.max(out[line] or 0, r.rank or 0) end
            end
        end
    end
    -- Berufsfenster (falls GetProfessions fehlt): Werte, die Guild Trip beim Oeffnen gemerkt hat
    local mine = crafting.Recipes and crafting.Recipes.Mine and crafting.Recipes:Mine() or {}
    for name, data in pairs(mine) do
        local line = lines[name]
        if line and type(data) == "table" and tonumber(data.skill) then
            known = true
            out[line] = math.max(out[line] or 0, tonumber(data.skill))
        end
    end
    return known and out or nil
end

local function HasBit(mask, bit)
    return math.floor(mask / 2 ^ (bit - 1)) % 2 == 1
end

-- Gruende, warum du den Gegenstand nicht nutzen kannst. me (fuer Tests): {skills, classID, classFile, level}
function U.Check(itemID, me)
    itemID = tonumber(itemID)
    if not itemID then return nil end
    me = me or {}
    local R = crafting.ItemReq or {s = {}, c = {}}
    local hard, soft = {}, {}
    local req = R.s[itemID]
    if req then
        local skills = me.skills
        if skills == nil then skills = U.MySkills() end
        if skills then
            local have = skills[req[1]]
            if not have then
                hard[#hard + 1] = T("braucht %s %d – den Beruf hast du nicht", U.LineName(req[1]), req[2])
            elseif have < req[2] then
                soft[#soft + 1] = T("braucht %s %d (du hast %d)", U.LineName(req[1]), req[2], have)
            end
        end
    end
    -- UnitClass: Name (in Spielsprache), Datei-Name, Nummer
    local className, classFile, classID = me.className, me.classFile, me.classID
    if not classID then className, classFile, classID = Call(rawget(_G, "UnitClass"), "player") end
    local mask = R.c[itemID]
    if mask and classID and not HasBit(mask, classID) then
        hard[#hard + 1] = T("nur für andere Klassen – nicht für %s", tostring(className or "?"))
    end
    -- Ruestung/Waffe: dieselbe Pruefung wie im Ausruestungs-Ratgeber (nur wenn das Klassen-Modul geladen ist)
    local classes = ONE.ns and ONE.ns.classes
    local Gear = classes and classes.Gear
    if #hard == 0 and Gear and Gear.Cannot and classFile then
        local ok, r = pcall(Gear.Cannot, "item:" .. itemID, {classFile = classFile})
        if ok and type(r) == "table" then
            if r.weapon then hard[#hard + 1] = T("%s kann deine Klasse nicht führen", T(r.weapon))
            else hard[#hard + 1] = T("%s kann deine Klasse nicht tragen", T(r.armor or "")) end
        end
    end
    -- Stufe: nur Hinweis
    local level = me.level or Call(rawget(_G, "UnitLevel"), "player")
    local minLevel = me.minLevel
    if minLevel == nil then
        local fn = C_Item and C_Item.GetItemInfo or rawget(_G, "GetItemInfo")
        minLevel = select(5, Call(fn, itemID))
    end
    if type(level) == "number" and type(minLevel) == "number" and minLevel > level then
        soft[#soft + 1] = T("erst ab Stufe %d nutzbar", minLevel)
    end
    if #hard == 0 and #soft == 0 then return nil end
    return {hard = hard, soft = soft}
end

-- Eine Zeile fuer die Berufe-Seite: rot bei hartem Grund, grau bei Hinweis
function U.Line(res)
    if not res then return nil end
    if #res.hard > 0 then return "|cffff6060" .. T("Kannst du nicht nutzen: %s", table.concat(res.hard, ", ")) .. "|r" end
    return "|cff9d9d9d" .. T("Hinweis: %s", table.concat(res.soft, ", ")) .. "|r"
end

-- Vor dem Anfragen: bei hartem Grund erst nachfragen, sonst gleich weiter
function U.Confirm(itemID, name, go)
    local res = U.Check(itemID)
    if not (res and #res.hard > 0) then return go() end
    if type(StaticPopupDialogs) ~= "table" or type(StaticPopup_Show) ~= "function" then return go() end
    StaticPopupDialogs.GUILDTRIP_ASK_UNUSABLE = {
        text = T("Guild Trip: Du kannst %s nicht nutzen – %s.\n\nTrotzdem anfragen (z. B. für einen Twink oder Freund)?",
            name or T("diesen Gegenstand"), table.concat(res.hard, ", ")),
        button1 = T("Trotzdem anfragen"), button2 = T("Abbrechen"),
        OnAccept = function() go() end,
        timeout = 0, whileDead = 1, hideOnEscape = 1, preferredIndex = 3,
    }
    StaticPopup_Show("GUILDTRIP_ASK_UNUSABLE")
    return false
end
