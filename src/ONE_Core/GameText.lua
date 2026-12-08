-- Guild Trip: Spielmeldungen ueber die Vorlagen des Spiels lesen (Verbesserung 4, Nutzer 08.12.2026).
-- Das Spiel baut Meldungen aus globalen Vorlagen („%s erhält Beute: %s.“, „Eure Fertigkeit in %s hat sich auf %d
-- erhöht.“). Liest man sie ueber diese Vorlagen statt ueber feste deutsche/englische Texte, klappt es in jeder
-- Spielsprache. Ein Baustein fuer alle Stellen (vorher drei leicht verschiedene Kopien).
-- Versteht auch umgestellte Platzhalter (%2$s … %1$s), die manche Sprachen brauchen: die Fundstuecke kommen
-- immer in der Reihenfolge der Argumente zurueck.
local _, ONE = ...

local GT = {cache = {}}
ONE.GameText = GT

-- Vorlagen, die Guild Trip liest: der Selbsttest (SelfTest.lua) meldet, wenn ein Spiel-Update eine entfernt
GT.USED = {"LOOT_ITEM", "LOOT_ITEM_SELF", "LOOT_ITEM_MULTIPLE", "LOOT_ITEM_SELF_MULTIPLE", "SKILL_RANK_UP",
    "LOOT_ROLL_NEED", "LOOT_ROLL_GREED", "LOOT_ROLL_PASSED", "LOOT_ROLL_WON", "LOOT_ROLL_YOU_WON",
    "ERR_CHAT_PLAYER_NOT_FOUND_S", "ARMOR_TEMPLATE", "DPS_TEMPLATE", "ENCHANTED_TOOLTIP_LINE",
    "ITEM_SPELL_TRIGGER_ONEQUIP"}
if ONE.SelfTest then for _, n in ipairs(GT.USED) do table.insert(ONE.SelfTest.MESSAGES, n) end end

local MAGIC = "([%^%$%(%)%%%.%[%]%*%+%-%?])"
local CAPTURE = {s = "(.+)", d = "(%-?%d+)", i = "(%-?%d+)", u = "(%d+)", f = "(%-?[%d%.,]+)", g = "(%-?[%d%.,]+)",
    c = "(.)"}

-- Vorlage -> Lua-Muster (^…$) und Reihenfolge {Fundstelle -> Argument}; nil bei Unsinn
function GT.Compile(fmt)
    if type(fmt) ~= "string" or fmt == "" then return nil end
    local hit = GT.cache[fmt]
    if hit then return hit[1], hit[2] end
    local out, order, pos, nextArg = {"^"}, {}, 1, 1
    while pos <= #fmt do
        local s = fmt:find("%", pos, true)
        if not s then out[#out + 1] = (fmt:sub(pos):gsub(MAGIC, "%%%1")) break end
        if s > pos then out[#out + 1] = (fmt:sub(pos, s - 1):gsub(MAGIC, "%%%1")) end
        if fmt:sub(s + 1, s + 1) == "%" then
            out[#out + 1] = "%%"
            pos = s + 2
        else
            local argn, kind, e = fmt:match("^(%d*)%$?[%-%+ #0]*%d*%.?%d*([sdiufgc])()", s + 1)
            if not kind then return nil end
            -- "%1$s": Ziffern gefolgt von $ sind die Argument-Nummer; "%5d" (Breite) nicht
            local positional = argn ~= "" and fmt:sub(s + 1 + #argn, s + 1 + #argn) == "$"
            out[#out + 1] = CAPTURE[kind]
            if positional then order[#order + 1] = tonumber(argn)
            else order[#order + 1] = nextArg nextArg = nextArg + 1 end
            pos = e
        end
    end
    out[#out + 1] = "$"
    local pat = table.concat(out)
    GT.cache[fmt] = {pat, order}
    return pat, order
end

-- Meldung gegen eine Vorlage: Argumente in ihrer Reihenfolge (nil, wenn es nicht passt)
function GT.MatchFormat(fmt, text)
    if type(text) ~= "string" then return nil end
    local pat, order = GT.Compile(fmt)
    if not pat then return nil end
    local ok, caps = pcall(function() return {text:match(pat)} end)
    if not ok or caps[1] == nil then return nil end
    local args, n = {}, 0
    for i, a in ipairs(order) do args[a] = caps[i] if a > n then n = a end end
    return unpack(args, 1, n)
end
function GT.Global(name)
    local v = rawget(_G, name)
    return type(v) == "string" and v ~= "" and v or nil
end
-- gegen die globale Vorlage NAME
function GT.Match(name, text) return GT.MatchFormat(GT.Global(name), text) end
-- beginnt der Text mit der Vorlage (z. B. ITEM_SPELL_TRIGGER_ONEQUIP „Anlegen:“)?
function GT.StartsWith(name, text)
    local v = GT.Global(name)
    return v ~= nil and type(text) == "string" and text:sub(1, #v) == v
end
-- Wuerfel-Zeilen (Bedarf, Gier, Passen, gewonnen) – nach Vorlage
GT.ROLLS = {"LOOT_ROLL_NEED", "LOOT_ROLL_GREED", "LOOT_ROLL_PASSED", "LOOT_ROLL_WON", "LOOT_ROLL_YOU_WON",
    "LOOT_ROLL_NEED_SELF", "LOOT_ROLL_GREED_SELF", "LOOT_ROLL_PASSED_SELF", "LOOT_ROLL_ROLLED_NEED",
    "LOOT_ROLL_ROLLED_GREED", "LOOT_ROLL_ALL_PASSED", "LOOT_ROLL_DISENCHANT", "LOOT_ROLL_ROLLED_DE",
    "LOOT_ROLL_PASSED_AUTO", "LOOT_ROLL_PASSED_SELF_AUTO", "LOOT_ROLL_STARTED"}
-- true = Wuerfelzeile; false = sicher keine (Vorlagen bekannt); nil = Spiel kennt die Vorlagen nicht
function GT.IsRoll(text)
    if type(text) ~= "string" then return nil end
    local known = false
    for _, name in ipairs(GT.ROLLS) do
        local fmt = GT.Global(name)
        if fmt then
            known = true
            if GT.MatchFormat(fmt, text) ~= nil then return true end
        end
    end
    if known then return false end
    return nil
end
