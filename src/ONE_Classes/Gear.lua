-- Guild Trip: "Besser fuer dich?" im Gegenstands-Tooltip (0.6.6).
-- Bewertet einen Gegenstand nach der Werte-Rangfolge deiner Ausrichtung (build.stats,
-- z. B. Schatten: Willenskraft › Intelligenz › Ausdauer) und vergleicht ihn mit dem, was
-- du im gleichen Platz traegst. Eine Zeile unten im Tooltip, sonst nichts.
-- Nur Spieldaten (GetItemStats), keine Datenbank. Abschaltbar (Optionen › Klasse).
local _, classes = ...
local ONE = _G.ProjectONE
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end

local Gear = {}
classes.Gear = Gear

local function Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    -- alle Rueckgabewerte durchreichen (nicht nur die ersten paar: online ist bei GetGuildRosterInfo der 9.)
    local r = {pcall(fn, ...)}
    if r[1] then return unpack(r, 2, math.max(2, table.maxn(r))) end return nil
end

-- Wert-Namen der Bauplaene -> Wert-Gruppe
Gear.STAT_OF = {
    ["Intelligenz"] = "int", ["Willenskraft"] = "spi", ["Ausdauer"] = "sta", ["Stärke"] = "str",
    ["Beweglichkeit"] = "agi", ["Zauberschaden"] = "sp", ["Heilung"] = "heal", ["Angriffskraft"] = "ap",
    ["Kritische Treffer"] = "crit", ["Trefferchance"] = "hit", ["Rüstung"] = "armor",
}
-- Spieldaten-Schluessel (GetItemStats) -> Wert-Gruppe (Teilwort genuegt)
Gear.KEYS = {
    {"INTELLECT", "int"}, {"SPIRIT", "spi"}, {"STAMINA", "sta"}, {"STRENGTH", "str"}, {"AGILITY", "agi"},
    {"SPELL_HEALING", "heal"}, {"HEALING", "heal"}, {"SPELL_DAMAGE", "sp"}, {"SPELL_POWER", "sp"},
    {"ATTACK_POWER", "ap"}, {"CRIT", "crit"}, {"HIT", "hit"}, {"RESISTANCE0", "armor"},
    {"DAMAGE_PER_SECOND", "dps"}, {"MANA_REGENERATION", "mp5"}, {"DEFENSE", "def"},
}
-- Grundgewichte je Rolle (kleine Werte fuer alles, was die Rolle sonst noch brauchen kann)
Gear.BASE = {
    caster = {int = .5, spi = .3, sta = .3, sp = .8, mp5 = 1, crit = .5, hit = .5, armor = .01},
    healer = {int = .6, spi = .5, sta = .3, heal = .6, sp = .3, mp5 = 1.2, crit = .3, armor = .01},
    melee = {str = .6, agi = .4, sta = .4, ap = .3, crit = .6, hit = .6, dps = 1.5, armor = .02},
    agile = {agi = .6, str = .3, sta = .4, ap = .3, crit = .6, hit = .6, dps = 1.5, armor = .02},
    hunter = {agi = .6, int = .3, sta = .3, ap = .3, crit = .6, hit = .6, dps = 1, armor = .02},
    tank = {sta = .8, armor = .06, def = 1, str = .4, agi = .4, int = .2, sp = .2, dps = .8},
}
-- Rangfolge aus dem Bauplan: 1. Wert 3, 2. Wert 2, 3. Wert 1.3 (staerker als die Grundgewichte)
Gear.RANK_WEIGHT = {3, 2, 1.3}

function Gear.Weights(build, role)
    local w = {}
    for k, v in pairs(Gear.BASE[role or "caster"] or Gear.BASE.caster) do w[k] = v end
    for i, name in ipairs(build and build.stats or {}) do
        local key = Gear.STAT_OF[name]
        if key then w[key] = math.max(w[key] or 0, Gear.RANK_WEIGHT[i] or 1) end
    end
    -- Zauberer: Intelligenz und Zauberschaden gleich schwer (24.11.2026, Spieltest Magier: +2 Int gegen
    -- +2 Zauberschaden ist praktisch gleichwertig, die Rangfolge allein machte daraus "schlechter")
    if (role or "caster") == "caster" then
        local m = math.max(w.int or 0, w.sp or 0)
        w.int, w.sp = m, m
    end
    -- Treffer-Effekte zaehlen wie Waffenschaden pro Sekunde (beides ist Schaden, der pro Treffer anfaellt)
    w.proc = w.dps
    return w
end

-- Rueckfall ohne Werte-Abfrage (Forever hat GetItemStats nicht als einfachen Befehl):
-- Werte aus den Tooltip-Zeilen lesen ("+3 Intelligenz", "14 Rüstung", Zauberschaden-Anlegeeffekte)
Gear.TEXT = {
    {"Intelligenz", "int"}, {"Intellect", "int"}, {"Willenskraft", "spi"}, {"Spirit", "spi"},
    {"Ausdauer", "sta"}, {"Stamina", "sta"}, {"Stärke", "str"}, {"Strength", "str"},
    {"Beweglichkeit", "agi"}, {"Agility", "agi"},
}
-- Werte-Namen in der Spielsprache (SPELL_STAT1_NAME … 5: Stärke, Beweglichkeit, Ausdauer, Intelligenz, Willenskraft)
-- vorne, DE/EN als Rueckfall (Verbesserung 4, 08.12.2026: Spieltexte ueber die Vorlagen des Spiels)
Gear.STAT_GLOBALS = {"str", "agi", "sta", "int", "spi"}
function Gear.StatWords()
    local list = {}
    for i, key in ipairs(Gear.STAT_GLOBALS) do
        local name = rawget(_G, "SPELL_STAT" .. i .. "_NAME")
        if type(name) == "string" and name ~= "" then list[#list + 1] = {name, key} end
    end
    for _, m in ipairs(Gear.TEXT) do list[#list + 1] = m end
    return list
end
local GT = ONE and ONE.GameText
local function Tpl(name, t) return GT and GT.Match(name, t) end
-- Werte, die nur manchmal gelten (Nutzer 07.12.2026: „ist es denn sinnvoll schaden gegen bestimmte monster nicht
-- mitzuzaehlen?“ → „ja, bau 2 und 3“): eigene Schluessel statt ap/sp. Sie zaehlen nicht im Alltag, aber
--   – gegen Untote voll in Stratholme, Scholomance, Naxxramas (Gear.VsNow),
--   – Angriffskraft in Tiergestalt immer fuer Druiden (Wildheit-Staebe),
-- und der Tooltip nennt sie („dazu +48 Zauberschaden gegen Untote …“).
Gear.VS_KINDS = {"undead", "demon", "beast"}
-- Gegnerart einer Zeile („gegen Untote“, „to Undead“, „when fighting Beasts“) oder "form" (Druiden-Gestalt)
function Gear.VsKind(t)
    if type(t) ~= "string" then return nil end
    if t:find("Angriffskraft in ", 1, true) or t:find("[Aa]ttack [Pp]ower in [Cc]at") then return "form" end
    if t:find("Untote", 1, true) or t:find("Undead", 1, true) then return "undead" end
    if t:find("Dämonen", 1, true) or t:find("Demons", 1, true) then return "demon" end
    if t:find("Wildtiere", 1, true) or t:find("Beasts", 1, true) then return "beast" end
    return nil
end
function Gear.VsCreature(t) local k = Gear.VsKind(t) return k ~= nil and k ~= "form" end
function Gear.IsVsKey(k) return type(k) == "string" and k:find("^%a+_%a+$") ~= nil end
-- Untote ringsum: Stratholme (329), Scholomance (289), Naxxramas (533)
Gear.UNDEAD_INSTANCES = {[329] = true, [289] = true, [533] = true,
    Stratholme = true, Scholomance = true, Naxxramas = true}
function Gear.VsNow()
    local name, _, _, _, _, _, _, id = Call(rawget(_G, "GetInstanceInfo"))
    if Gear.UNDEAD_INSTANCES[id or 0] or Gear.UNDEAD_INSTANCES[name or ""] then return "undead" end
    return nil
end
-- Gewichte fuer die Sonder-Werte: dort, wo sie gelten, so viel wie der normale Wert
function Gear.VsWeights(w, p)
    local now = Gear.VsNow()
    if now then w["ap_" .. now], w["sp_" .. now] = w.ap or 0, w.sp or 0 end
    if p and p.classFile == "DRUID" then w.ap_form = w.ap or 0 end
    return w
end
-- Zeilen eines Tooltips auswerten. Liefert alle Werte und getrennt die der Verzauberung
-- (Zeile vom Typ "dauerhafte Verzauberung" oder mit "Verzaubert:" davor).
function Gear.StatsFromLines(lines)
    local out, enchant = {}, {}
    local enchantType = Enum and Enum.TooltipDataLineType and Enum.TooltipDataLineType.ItemEnchantmentPermanent
    local words = Gear.StatWords()
    for _, line in ipairs(type(lines) == "table" and lines or {}) do
        local t = type(line) == "table" and line.leftText
        local isEnchant = false
        if type(t) == "string" then
            local stripped = Tpl("ENCHANTED_TOOLTIP_LINE", t) or t:match("^Verzaubert:%s*(.+)$") or t:match("^Enchanted:%s*(.+)$")
            if stripped then t, isEnchant = stripped, true end
            if enchantType and line.type == enchantType then isEnchant = true end
        end
        local before = {}
        for k, v in pairs(out) do before[k] = v end
        if type(t) == "string" then
            local n, word = t:match("^%+(%d+)%s+(.+)$")
            if n then
                for _, m in ipairs(words) do
                    if word:find(m[1], 1, true) then out[m[2]] = (out[m[2]] or 0) + tonumber(n) break end
                end
            end
            -- Angriffskraft (Anlegen: +N Angriffskraft.) – NICHT die nur gegen bestimmte Gegner („gegen Wildtiere“,
            -- „when fighting Beasts“; Spielbild 07.12.2026: Wurfmesser mit +3 gegen Wildtiere galt als besser)
            local ap = t:match("%+(%d+)%s+Angriffskraft") or t:match("%+(%d+)%s+[Aa]ttack [Pp]ower")
            if ap then
                local kind = Gear.VsKind(t)
                if kind then out["ap_" .. kind] = (out["ap_" .. kind] or 0) + tonumber(ap)
                elseif not t:find("Distanzangriffskraft", 1, true) and not t:find("[Rr]anged [Aa]ttack") then
                    out.ap = (out.ap or 0) + tonumber(ap)
                end
            end
            local armor = tonumber(Tpl("ARMOR_TEMPLATE", t) or "") or t:match("^(%d+)%s+Rüstung") or t:match("^(%d+)%s+Armor")
            if armor then out.armor = (out.armor or 0) + tonumber(armor) end
            local dps = Tpl("DPS_TEMPLATE", t) or t:match("%(([%d,%.]+)%s+Schaden pro Sekunde%)") or t:match("%(([%d,%.]+)%s+damage per second%)")
            if dps then out.dps = tonumber((dps:gsub(",", "."))) end
            -- „Anlegen:“ nach Vorlage des Spiels (ITEM_SPELL_TRIGGER_ONEQUIP), DE/EN als Rueckfall
            local equip = (GT and GT.StartsWith("ITEM_SPELL_TRIGGER_ONEQUIP", t)) or t:find("Anlegen") or t:find("Equip")
            -- Anlegen: … Heilung … um bis zu N / … Schaden … Zauber … um bis zu N
            local up = t:match("um bis zu (%d+)") or t:match("by up to (%d+)")
            if up and equip and Gear.VsCreature(t) then
                if t:find("Zauber") or t:find("spell") then
                    local key = "sp_" .. Gear.VsKind(t)
                    out[key] = (out[key] or 0) + tonumber(up)
                end
            elseif up and equip then
                local healing = t:find("Heil") or t:find("heal")
                local damage = t:find("Schaden") or t:find("damage")
                -- "Schaden und Heilung" zaehlt fuer beides
                if healing then out.heal = (out.heal or 0) + tonumber(up) end
                if damage and (t:find("Zauber") or t:find("spell")) then out.sp = (out.sp or 0) + tonumber(up) end
            end
            local crit = t:match("kritische.-um (%d+)%%") or t:match("critical.-by (%d+)%%")
            if crit and equip then out.crit = (out.crit or 0) + tonumber(crit) * 14 end
            local hit = t:match("Trefferchance.-um (%d+)%%") or t:match("chance to hit.-by (%d+)%%")
            if hit and equip then out.hit = (out.hit or 0) + tonumber(hit) * 10 end
        end
        if isEnchant then
            for k, v in pairs(out) do
                local add = v - (before[k] or 0)
                if add ~= 0 then enchant[k] = (enchant[k] or 0) + add end
            end
        end
    end
    return out, enchant
end
function Gear.StatsFromTooltip(link)
    local data = Call(C_TooltipInfo and C_TooltipInfo.GetHyperlink, link)
    return (Gear.StatsFromLines(type(data) == "table" and data.lines))
end
-- Getragenes Teil: echter Tooltip des Platzes (mit Verzauberung), sonst ueber den Link
-- Grundwerte auf DEMSELBEN Weg wie beim Teil unter der Maus (Gear.Stats), sonst vergleicht man Aepfel mit Birnen
-- (Spielbild 07.12.2026: Bogen und Wurfmesser waren jeweils „besser“ als das andere – das getragene wurde nur aus
-- dem Tooltip gelesen, ohne Angriffskraft). Aus dem Tooltip kommt nur dazu, was die Grundwerte nicht haben
-- (Verzauberung, je Wert das Hoehere).
function Gear.WornStats(slot, link)
    local base = link and Gear.Stats(link) or {}
    local data = Call(C_TooltipInfo and C_TooltipInfo.GetInventoryItem, "player", slot)
    if type(data) == "table" and type(data.lines) == "table" and #data.lines > 0 then
        local tip, enchant = Gear.StatsFromLines(data.lines)
        local all = {}
        for k, v in pairs(base) do all[k] = v end
        for k, v in pairs(tip) do if v > (all[k] or 0) then all[k] = v end end
        if next(all) then return all, enchant end
    end
    return base, {}
end

-- „Chance bei Treffer“ (Plan 1.0, Nutzer 07.12.2026: „Genau aus Spieldaten“): Schaden je Ausloesung aus den
-- Spieltabellen (ProcData.lua, scripts/build_proc_data.py). Wie OFT es ausloest, steht nicht in den Spieldaten
-- (liegt beim Server) – Classic-Faustregel: etwa einmal pro Minute. Daraus wird Schaden pro Sekunde (Schluessel proc).
Gear.PROC_PER_MIN = 1
function Gear.Proc(link)
    local id = type(link) == "string" and tonumber(link:match("item:(%d+)")) or tonumber(link)
    local data = rawget(_G, "GuildTripProcs")
    return id and type(data) == "table" and data[id] or nil
end
function Gear.AddProc(out, link)
    local dmg = Gear.Proc(link)
    if dmg and dmg > 0 then out.proc = dmg * Gear.PROC_PER_MIN / 60 end
    return out
end

-- Werte eines Gegenstands als Gruppen {int = 3, sta = 4, ...}
function Gear.Stats(link)
    local raw = Call(C_Item and C_Item.GetItemStats, link) or Call(GetItemStats, link)
    if type(raw) ~= "table" or next(raw) == nil then return Gear.AddProc(Gear.StatsFromTooltip(link) or {}, link) end
    local out = {}
    for key, value in pairs(raw) do
        if type(key) == "string" and type(value) == "number" then
            for _, k in ipairs(Gear.KEYS) do
                if key:find(k[1], 1, true) then out[k[2]] = (out[k[2]] or 0) + value break end
            end
        end
    end
    -- Sonder-Werte (gegen Untote, Tiergestalt) kennt nur der Tooltip; zaehlt das Spiel sie in ap/sp mit
    -- (Wurfmesser +3 gegen Wildtiere), dort herausrechnen und getrennt fuehren
    local tip = Gear.StatsFromTooltip(link)
    for k, v in pairs(tip) do
        if Gear.IsVsKey(k) then
            local base = k:match("^(%a+)_")
            if (out[base] or 0) > 0 then
                out[base] = math.max(0, out[base] - v)
                if out[base] == 0 then out[base] = nil end
            end
            out[k] = v
        end
    end
    return Gear.AddProc(out, link)
end
function Gear.Score(stats, weights)
    local s = 0
    for k, v in pairs(stats or {}) do s = s + v * (weights[k] or 0) end
    return s
end

-- Platz(e) am Charakter je Ausruestungsart
Gear.SLOTS = {
    INVTYPE_HEAD = {1}, INVTYPE_NECK = {2}, INVTYPE_SHOULDER = {3}, INVTYPE_CHEST = {5}, INVTYPE_ROBE = {5},
    INVTYPE_WAIST = {6}, INVTYPE_LEGS = {7}, INVTYPE_FEET = {8}, INVTYPE_WRIST = {9}, INVTYPE_HAND = {10},
    INVTYPE_FINGER = {11, 12}, INVTYPE_TRINKET = {13, 14}, INVTYPE_CLOAK = {15}, INVTYPE_WEAPON = {16, 17},
    INVTYPE_2HWEAPON = {16}, INVTYPE_WEAPONMAINHAND = {16}, INVTYPE_WEAPONOFFHAND = {17}, INVTYPE_SHIELD = {17},
    INVTYPE_HOLDABLE = {17}, INVTYPE_RANGED = {18}, INVTYPE_RANGEDRIGHT = {18}, INVTYPE_THROWN = {18},
    INVTYPE_RELIC = {18},
}
-- Ruestungsart, die die Klasse tragen KANN (hoechste) – Ruestung: 1 Stoff, 2 Leder, 3 Kette, 4 Platte
Gear.MAX_ARMOR = {PRIEST = 1, MAGE = 1, WARLOCK = 1, ROGUE = 2, DRUID = 2, HUNTER = 3, SHAMAN = 3, WARRIOR = 4, PALADIN = 4}
Gear.ARMOR_NAMES = {"Stoff", "Leder", "Kette", "Platte"}
-- Ruestungs-Unterklassen nur fuer einzelne Klassen: 6 Schild, 7 Buchband, 8 Goetze, 9 Totem
Gear.ARMOR_ONLY = {[6] = {name = "Schild", WARRIOR = true, PALADIN = true, SHAMAN = true},
    [7] = {name = "Buchband", PALADIN = true}, [8] = {name = "Götze", DRUID = true}, [9] = {name = "Totem", SHAMAN = true}}

-- Waffen-Unterklasse (GetItemInfoInstant) -> Schluessel der Waffenkunde (Weapons.types)
Gear.WEAPON_KEYS = {[0] = "axe1", [1] = "axe2", [2] = "bow", [3] = "gun", [4] = "mace1", [5] = "mace2", [6] = "polearm",
    [7] = "sword1", [8] = "sword2", [10] = "staff", [13] = "fist", [15] = "dagger", [16] = "thrown", [18] = "crossbow", [19] = "wand"}
-- Darf die Klasse die Waffe fuehren, kann sie aber noch nicht? -> Waffenart (Weapons.types-Eintrag) oder nil
function Gear.WeaponToLearn(link, classFile)
    local W = classes.Weapons
    local itemID = type(link) == "string" and tonumber(link:match("item:(%d+)")) or link
    local fn = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    local _, _, _, _, _, classID, subclassID = Call(fn, itemID)
    local key = classID == 2 and Gear.WEAPON_KEYS[subclassID]
    local w = key and W and W.byKey[key]
    if not (w and not w.free and W.byClass[classFile or ""]) then return nil end
    local can = false
    for _, k in ipairs(W.byClass[classFile]) do if k == key then can = true break end end
    if can and W.Known(w) == false then return w end
    return nil
end

-- Ergebnis fuer einen Gegenstand: {verdict = "better"|"worse"|"same"|"new"|"cannot", diff, specName}
-- ===== Waffen als Paar (Wunsch 28.11.2026: Laterne + Zauberstab gegen Zweihandstab) =====
-- Welche Hand: zwei = Zweihaender, one = Einhand (Haupt- oder, mit Beidhaendigkeit, Nebenhand), main = nur
-- Haupthand, offw = Nebenhand-Waffe, off = Schild/Nebenhand-Gegenstand
Gear.HAND = {INVTYPE_2HWEAPON = "two", INVTYPE_WEAPON = "one", INVTYPE_WEAPONMAINHAND = "main",
    INVTYPE_WEAPONOFFHAND = "offw", INVTYPE_SHIELD = "off", INVTYPE_HOLDABLE = "off"}
function Gear.Info(link)
    local itemID = type(link) == "string" and tonumber(link:match("item:(%d+)")) or link
    local fn = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    local _, _, _, equipLoc, _, classID, subclassID = Call(fn, itemID or link)
    return equipLoc, classID, subclassID
end
function Gear.DualWield() return Call(rawget(_G, "CanDualWield")) and true or false end
function Gear.ItemName(link)
    return type(link) == "string" and link:match("%[(.-)%]") or nil
end
-- Kann die Klasse das ueberhaupt tragen/fuehren? -> nil (ja) oder {verdict = "cannot", ...}
function Gear.Cannot(link, p)
    local equipLoc, classID, subclassID = Gear.Info(link)
    local maxArmor = Gear.MAX_ARMOR[p.classFile or ""]
    if classID == 4 and maxArmor and subclassID and subclassID >= 1 and subclassID <= 4 and subclassID > maxArmor
        and equipLoc ~= "INVTYPE_CLOAK" then
        return {verdict = "cannot", armor = Gear.ARMOR_NAMES[subclassID]}
    end
    -- Schild und Reliquien nur fuer bestimmte Klassen (Spielbild 06.12.2026: Schurke bekam "Nimm Schweisserschild –
    -- besser fuer dich" empfohlen)
    local only = classID == 4 and Gear.ARMOR_ONLY[subclassID]
    if only and p.classFile and not only[p.classFile] then return {verdict = "cannot", armor = only.name} end
    local wkey = classID == 2 and Gear.WEAPON_KEYS[subclassID]
    local W = classes.Weapons
    if wkey and W and W.byClass[p.classFile or ""] then
        local can = false
        for _, k in ipairs(W.byClass[p.classFile]) do if k == wkey then can = true break end end
        if not can then return {verdict = "cannot", weapon = W.byKey[wkey] and W.byKey[wkey].name or wkey} end
    end
    return nil
end
-- Gegenstaende in den Taschen (Links)
function Gear.BagLinks()
    local out = {}
    local C = rawget(_G, "C_Container")
    local num = (C and C.GetContainerNumSlots) or rawget(_G, "GetContainerNumSlots")
    local get = (C and C.GetContainerItemLink) or rawget(_G, "GetContainerItemLink")
    if not (num and get) then return out end
    for bag = 0, 4 do
        for slot = 1, Call(num, bag) or 0 do
            local l = Call(get, bag, slot)
            if type(l) == "string" then out[#out + 1] = l end
        end
    end
    return out
end
-- Bestes Gegenstueck aus den Taschen: want = "main" (Waffe fuer die Haupthand) oder "off" (Nebenhand)
function Gear.BestPartner(want, p, w)
    local dual = Gear.DualWield()
    local myLevel = Call(UnitLevel, "player") or 60
    local best, bestScore, bestStats
    for _, l in ipairs(Gear.BagLinks()) do
        local hand = Gear.HAND[Gear.Info(l) or ""]
        local fits = (want == "main" and (hand == "one" or hand == "main"))
            or (want == "off" and (hand == "off" or (dual and (hand == "offw" or hand == "one"))))
        if fits and not Gear.Cannot(l, p) then
            local minLevel = select(5, Call((C_Item and C_Item.GetItemInfo) or rawget(_G, "GetItemInfo"), l))
            if not (tonumber(minLevel) and minLevel > myLevel) then
                local st = Gear.Stats(l)
                if want == "off" then st = Gear.OffStats(st) end
                local sc = Gear.Score(st, w)
                if not bestScore or sc > bestScore then best, bestScore, bestStats = l, sc, st end
            end
        end
    end
    return best, bestScore, bestStats
end
-- Waffen-Empfehlung zum Plan mit Schaden-Vergleich (06.12.2026, Nutzer: Dolch rechts + Schwert links bei Kampf,
-- die gekauften Schwerter „ziemlich low“ – ein guter Dolch schlaegt ein schwaches Schwert). Ergebnis:
--   nil                          kein Plan-Hinweis (passt, keine Empfehlung oder Waffen unbekannt)
--   {state = "better", hand, link, dps, worn}  passende Waffe mit mehr Schaden pro Sekunde in der Tasche
--   {state = "later", hand}                    nichts Besseres dabei – ruhiger Tipp fuer spaeter
function Gear.WeaponAdvice(build, p)
    local rec = build and build.weapons
    local w = p and p.weapons
    if not (rec and w) then return nil end
    local Data = classes.Data
    if not Data.WeaponMismatch(build, w) then return nil end
    local function In(list, key) for _, k in ipairs(list or {}) do if k == key then return true end end return false end
    -- erst die Haupthand, dann (falls nur sie stimmt) die Nebenhand
    local hand = In(rec.main, w.main) and "off" or "main"
    if hand == "off" and In(rec.off, "shield") then return {state = "later", hand = hand} end  -- Schilde vergleicht der Tooltip-Ratgeber
    local list = hand == "main" and rec.main or rec.off
    local slot = hand == "main" and 16 or 17
    local wornLink = Call(rawget(_G, "GetInventoryItemLink"), "player", slot)
    local worn = wornLink and (Gear.WornStats(slot, wornLink) or {}).dps or 0
    local myLevel = Call(rawget(_G, "UnitLevel"), "player") or 60
    local dual = Gear.DualWield()
    local best, bestDps
    for _, l in ipairs(Gear.BagLinks()) do
        local equipLoc, classID, subclassID = Gear.Info(l)
        local h = Gear.HAND[equipLoc or ""]
        local fits = (hand == "main" and (h == "one" or h == "main")) or (hand == "off" and dual and (h == "one" or h == "offw"))
        if fits and classID == 2 and In(list, Gear.WEAPON_KEYS[subclassID]) and not Gear.Cannot(l, p) then
            local minLevel = select(5, Call((C_Item and C_Item.GetItemInfo) or rawget(_G, "GetItemInfo"), l))
            local dps = (Gear.Stats(l) or {}).dps or 0
            if not (tonumber(minLevel) and minLevel > myLevel) and dps > worn and (not bestDps or dps > bestDps) then
                best, bestDps = l, dps
            end
        end
    end
    if best then return {state = "better", hand = hand, link = best, dps = bestDps, worn = worn} end
    return {state = "later", hand = hand}
end

-- Nebenhand-Waffe macht in Classic nur halben Schaden (Beidhaendig, 28.11.2026): Waffenschaden halbieren
Gear.OFFHAND_DPS = .5
function Gear.OffStats(stats)
    if not (stats and stats.dps) then return stats end
    local out = {}
    for k, v in pairs(stats) do out[k] = v end
    out.dps = stats.dps * Gear.OFFHAND_DPS
    return out
end
local function AddStats(a, b)
    local out = {}
    for k, v in pairs(a or {}) do out[k] = v end
    for k, v in pairs(b or {}) do out[k] = (out[k] or 0) + v end
    return out
end
-- wichtigster Wert der Ausrichtung (fuer "lohnt sich ab etwa +6 Intelligenz")
function Gear.TopStat(build, w)
    for _, name in ipairs(build and build.stats or {}) do
        local key = Gear.STAT_OF[name]
        if key and (w[key] or 0) > 0 then return key end
    end
    local bk, bw
    for k, v in pairs(w) do if k ~= "armor" and (not bw or v > bw) then bk, bw = k, v end end
    return bk
end

function Gear:Judge(link, p, def, build)
    if type(link) ~= "string" then return nil end
    local equipLoc = Gear.Info(link)
    local slots = equipLoc and Gear.SLOTS[equipLoc]
    if not slots then return nil end
    -- Ruestung/Waffe, die die Klasse nicht tragen kann (Chat-Ideen 24.11.2026: auch Waffenkunde)
    local cannot = Gear.Cannot(link, p)
    if cannot then return cannot end
    local role = def.roles and def.roles[p.spec] or "caster"
    local w = Gear.VsWeights(Gear.Weights(build, role), p)
    local newStats = Gear.Stats(link)
    local newScore = Gear.Score(newStats, w)
    local spec = def.specs and def.specs[p.spec] or ""
    local function Verdict(new, old)
        local diff = new - (old or 0)
        local tolerance = math.max(.5, math.abs(old or 0) * .05)
        return diff > tolerance and "better" or diff < -tolerance and "worse" or "same", diff
    end
    -- Waffen als Paar: Zweihaender gegen Waffe + Nebenhand, Einhand/Nebenhand gegen getragenen Zweihaender
    local hand = Gear.HAND[equipLoc]
    if hand then
        local mainLink = Call(GetInventoryItemLink, "player", 16)
        local offLink = Call(GetInventoryItemLink, "player", 17)
        if mainLink == link or offLink == link then return nil end
        if hand == "two" and offLink then
            local mainStats = mainLink and Gear.WornStats(16, mainLink) or {}
            local oldStats = AddStats(mainStats, Gear.OffStats((Gear.WornStats(17, offLink))))
            local oldScore = Gear.Score(oldStats, w)
            local verdict, diff = Verdict(newScore, oldScore)
            return {verdict = verdict, diff = diff, old = oldScore, spec = spec, vsPair = true,
                reasons = Gear.Reasons(newStats, oldStats, w), rank = Gear.Ranks(build)}
        end
        if hand ~= "two" and mainLink and Gear.Info(mainLink) == "INVTYPE_2HWEAPON" then
            local twoStats = Gear.WornStats(16, mainLink)
            local twoScore = Gear.Score(twoStats, w)
            local want = (hand == "off" or hand == "offw") and "main" or "off"
            local partner, _, partnerStats = Gear.BestPartner(want, p, w)
            local pairStats = AddStats(want == "main" and Gear.OffStats(newStats) or newStats, partnerStats)
            local pairScore = Gear.Score(pairStats, w)
            local verdict, diff = Verdict(pairScore, twoScore)
            local r = {verdict = verdict, diff = diff, old = twoScore, spec = spec, twoHand = true, want = want,
                partner = partner, partnerName = partner and (Gear.ItemName(partner) or "?"),
                reasons = Gear.Reasons(pairStats, twoStats, w), rank = Gear.Ranks(build)}
            -- ohne Gegenstueck: was muesste es mindestens bringen?
            if not partner and verdict ~= "better" then
                local key = Gear.TopStat(build, w)
                if key and (w[key] or 0) > 0 then
                    r.need = {key = key, amount = math.max(1, math.ceil((twoScore - newScore) / w[key]))}
                end
            end
            return r
        end
    end
    -- Einhandwaffe ohne Beidhaendigkeit gehoert nur in die Haupthand (nicht gegen Schild/Laterne vergleichen)
    if equipLoc == "INVTYPE_WEAPON" and not Gear.DualWield() then slots = {16} end
    -- Vergleich mit dem schlechteren der passenden Plaetze (Ringe, Schmuck, Einhand)
    local oldScore, oldBase, oldStats, worn
    local chosen
    for _, slot in ipairs(slots) do
        local wornLink = Call(GetInventoryItemLink, "player", slot)
        if wornLink then
            worn = true
            if wornLink == link then return nil end -- das angelegte Teil selbst
            -- mit Verzauberung (die geht beim Tausch verloren) und ohne; Nebenhand-Waffe: halber Schaden
            local all, enchant = Gear.WornStats(slot, wornLink)
            if slot == 17 then all = Gear.OffStats(all) end
            local sc = Gear.Score(all, w)
            if not oldScore or sc < oldScore then oldScore, oldBase, oldStats, chosen = sc, sc - Gear.Score(enchant, w), all, slot end
        else
            oldScore, oldBase, oldStats, chosen = 0, 0, {}, slot
        end
    end
    -- landet das neue Teil in der Nebenhand, zaehlt sein Waffenschaden auch nur halb
    if chosen == 17 and newStats.dps then
        newStats = Gear.OffStats(newStats)
        newScore = Gear.Score(newStats, w)
    end
    if not worn then return {verdict = newScore > 0 and "new" or "same", diff = newScore, spec = spec} end
    local verdict, diff = Verdict(newScore, oldScore)
    local baseVerdict = Verdict(newScore, oldBase)
    local hasEnchant = oldBase and oldScore and math.abs(oldScore - oldBase) > .01
    return {verdict = verdict, diff = diff, old = oldScore, spec = spec, hasEnchant = hasEnchant,
        reasons = Gear.Reasons(newStats, oldStats or {}, w), rank = Gear.Ranks(build),
        -- nur wegen der Verzauberung schlechter: ohne sie waere das neue Teil besser/gleich
        enchantFlip = hasEnchant and verdict == "worse" and baseVerdict ~= "worse"}
end

-- Warum? Die Wert-Unterschiede (neu minus getragen), sortiert nach Gewicht fuer die Ausrichtung
Gear.NAMES = {int = "Intelligenz", spi = "Willenskraft", sta = "Ausdauer", str = "Stärke", agi = "Beweglichkeit",
    sp = "Zauberschaden", heal = "Heilung", ap = "Angriffskraft", crit = "Krit", hit = "Treffer", armor = "Rüstung",
    dps = "Waffenschaden pro Sek.", mp5 = "Mana alle 5 Sek.", def = "Verteidigung",
    ap_undead = "Angriffskraft gegen Untote", sp_undead = "Zauberschaden gegen Untote",
    ap_demon = "Angriffskraft gegen Dämonen", sp_demon = "Zauberschaden gegen Dämonen",
    ap_beast = "Angriffskraft gegen Wildtiere", sp_beast = "Zauberschaden gegen Wildtiere",
    ap_form = "Angriffskraft in Tiergestalt", proc = "Schaden pro Sek. durch Treffer-Effekt"}
function Gear.Reasons(new, old, w)
    local keys, out = {}, {}
    for k in pairs(new) do keys[k] = true end
    for k in pairs(old) do keys[k] = true end
    for k in pairs(keys) do
        local d = (new[k] or 0) - (old[k] or 0)
        if math.abs(d) > .001 and (w[k] or 0) > 0 then out[#out + 1] = {key = k, delta = d, weight = math.abs(d) * w[k]} end
    end
    table.sort(out, function(a, b) return a.weight > b.weight end)
    return out
end
-- Platz eines Werts in der Rangfolge der Ausrichtung (1 = wichtigster)
function Gear.Ranks(build)
    local out = {}
    for i, name in ipairs(build and build.stats or {}) do
        local key = Gear.STAT_OF[name]
        if key and not out[key] then out[key] = i end
    end
    return out
end
-- Der entscheidende Grund in Worten: "+4 Willenskraft (dein wichtigster Wert)"
function Gear.MainReason(r)
    local e = r and r.reasons and r.reasons[1]
    if not e then return nil end
    -- passend zum Urteil: bei "besser" der wichtigste Gewinn, bei "schlechter" der wichtigste Verlust
    for _, x in ipairs(r.reasons) do
        if (r.verdict == "better" and x.delta > 0) or (r.verdict == "worse" and x.delta < 0) then e = x break end
    end
    local text = Gear.DeltaText(e)
    local rank = r.rank and r.rank[e.key]
    if rank == 1 then text = text .. " " .. T("(dein wichtigster Wert)")
    elseif rank then text = text .. " " .. T("(dein Wert Nr. %d)", rank) end
    -- Gegenposten mit nennen (Verlust bei "besser", Gewinn bei "schlechter"), damit die Zeile nicht einseitig ist
    for _, x in ipairs(r.reasons) do
        if x ~= e and (x.delta > 0) ~= (e.delta > 0) then text = text .. ", " .. Gear.DeltaText(x) break end
    end
    return text
end
-- "+2 Zauberschaden" / "−2 Intelligenz"
function Gear.DeltaText(e)
    local n = math.floor(math.abs(e.delta) * 10 + .5) / 10
    return (e.delta > 0 and "+" or "−") .. (n == math.floor(n) and string.format("%d", n) or tostring(n)) .. " " .. T(Gear.NAMES[e.key] or e.key)
end
function Gear.ReasonLine(r, max)
    if not (r and r.reasons and #r.reasons > 0) then return nil end
    local parts = {}
    for i, e in ipairs(r.reasons) do
        if i > (max or 4) then break end
        local n = math.floor(math.abs(e.delta) * 10 + .5) / 10
        local text = (e.delta > 0 and "+" or "−") .. (n == math.floor(n) and string.format("%d", n) or tostring(n)) .. " " .. T(Gear.NAMES[e.key] or e.key)
        parts[#parts + 1] = (e.delta > 0 and "|cff40ff40" or "|cffff5050") .. text .. "|r"
    end
    return "|cffbbbbbb" .. T("Warum:") .. "|r " .. table.concat(parts, " · ")
        .. (r.hasEnchant and ("|cff9d9d9d " .. T("(inkl. deiner Verzauberung)") .. "|r") or "")
end

function Gear:Line(r)
    if not r then return nil end
    local spec = r.spec and r.spec ~= "" and (" (" .. T(r.spec) .. ")") or ""
    if r.enchantFlip then
        return "|cffffd100" .. T("Guild Trip: schlechter – nur wegen deiner Verzauberung (neu verzaubern lohnt sich)") .. "|r"
    end
    -- eine Zeile: Urteil + entscheidender Grund (die Einzelwerte zeigt WoW schon selbst)
    local why = Gear.MainReason(r)
    why = why and (" – " .. why) or spec
    -- Waffen als Paar
    if r.twoHand then
        local w2 = Gear.MainReason(r)
        w2 = w2 and (" – " .. w2) or ""
        if r.partner then
            if r.verdict == "better" then return "|cff40ff40" .. T("Guild Trip: mit %s zusammen besser als dein Zweihänder", r.partnerName) .. w2 .. "|r" end
            if r.verdict == "worse" then return "|cffff5050" .. T("Guild Trip: auch mit %s schlechter als dein Zweihänder", r.partnerName) .. w2 .. "|r" end
            return "|cffbbbbbb" .. T("Guild Trip: mit %s etwa gleich gut wie dein Zweihänder", r.partnerName) .. w2 .. "|r"
        end
        if r.verdict == "better" then return "|cff40ff40" .. T("Guild Trip: allein schon besser als dein Zweihänder") .. w2 .. "|r" end
        if r.need then
            local need = "+" .. r.need.amount .. " " .. T(Gear.NAMES[r.need.key] or r.need.key)
            return "|cffffd100" .. (r.want == "main"
                and T("Guild Trip: allein schlechter als dein Zweihänder – lohnt sich erst mit einer Einhandwaffe ab etwa %s", need)
                or T("Guild Trip: allein schlechter als dein Zweihänder – lohnt sich erst mit einer Nebenhand ab etwa %s", need)) .. "|r"
        end
        return "|cffbbbbbb" .. T("Guild Trip: allein etwa gleich gut wie dein Zweihänder") .. "|r"
    end
    if r.vsPair then
        if r.verdict == "better" then return "|cff40ff40" .. T("Guild Trip: besser als deine Waffe und Nebenhand zusammen") .. why .. "|r" end
        if r.verdict == "worse" then return "|cffff5050" .. T("Guild Trip: schlechter als deine Waffe und Nebenhand zusammen") .. why .. "|r" end
        return "|cffbbbbbb" .. T("Guild Trip: etwa gleich gut wie deine Waffe und Nebenhand zusammen") .. why .. "|r"
    end
    if r.verdict == "better" then
        return "|cff40ff40" .. T("Guild Trip: besser für dich") .. why .. "|r"
            .. (r.hasEnchant and ("|cff9d9d9d " .. T("(deine Verzauberung geht verloren)") .. "|r") or "")
    end
    if r.verdict == "worse" then return "|cffff5050" .. T("Guild Trip: schlechter für dich") .. why .. "|r" end
    if r.verdict == "new" then return "|cff40ff40" .. T("Guild Trip: passt zu dir – der Platz ist noch frei") .. "|r" end
    if r.verdict == "cannot" and r.weapon then return "|cff9d9d9d" .. T("Guild Trip: %s kann deine Klasse nicht führen", T(r.weapon)) .. "|r" end
    if r.verdict == "cannot" then return "|cff9d9d9d" .. T("Guild Trip: %s kann deine Klasse nicht tragen", T(r.armor or "")) .. "|r" end
    -- etwa gleich, aber andere Werte: Gewinn und Verlust nebeneinander ("−2 Intelligenz, +2 Zauberschaden")
    if r.verdict == "same" and why ~= spec then
        return "|cffbbbbbb" .. T("Guild Trip: etwa gleich gut für dich") .. why .. "|r"
    end
    return "|cffbbbbbb" .. T("Guild Trip: etwa gleich gut für dich") .. spec .. "|r"
end

-- Quest-Fuehrung (ONE_Leveling): Verbesserung in Prozent fuer einen Gegenstand (nil = unbekannt/kein Upgrade).
-- Noch nicht geladene Gegenstaende werden beim Server angefragt; beim naechsten Planen sind sie da.
function Gear:UpgradePercent(itemID)
    if type(itemID) ~= "number" then return nil end
    local fn = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    local _, _, _, equipLoc = Call(fn, itemID)
    if not (equipLoc and Gear.SLOTS[equipLoc]) then return nil end
    if C_Item and C_Item.IsItemDataCachedByID and not Call(C_Item.IsItemDataCachedByID, itemID) then
        Call(C_Item.RequestLoadItemDataByID, itemID)
        return nil
    end
    local store = ONE.db and ONE.db.classGuide or {}
    local p = classes.Player:Read(store.spec)
    local def = classes.Data.classes[p.classFile or ""]
    if not def then return nil end
    local r = self:Judge("item:" .. itemID, p, def, classes.Data:Build(def, p.spec, p.situation))
    if not r then return nil end
    if r.verdict == "new" then return 100 end
    if r.verdict ~= "better" then return 0 end
    return math.floor((r.diff or 0) / math.max(1, r.old or 0) * 100 + .5)
end

-- Sonder-Werte des Teils in Worten (nur, was fuer dich ueberhaupt zaehlen koennte: Zauberschaden fuer Zauberer usw.)
-- „Guild Trip: dazu +48 Zauberschaden gegen Untote – nicht mitgezählt, stark in Stratholme und Scholomance“
function Gear.VsHint(stats, w, p)
    local counted, undead, other = {}, {}, {}
    for _, key in ipairs({"sp_undead", "ap_undead", "sp_demon", "ap_demon", "sp_beast", "ap_beast"}) do
        local v = stats and stats[key]
        local base = key:match("^(%a+)_")
        if v and v > 0 and (w[base] or 0) > 0 then
            local text = "+" .. v .. " " .. T(Gear.NAMES[key])
            if (w[key] or 0) > 0 then counted[#counted + 1] = text
            elseif key:find("undead", 1, true) then undead[#undead + 1] = text
            else other[#other + 1] = text end
        end
    end
    local lines = {}
    if #counted > 0 then lines[#lines + 1] = T("Guild Trip: %s – hier mitgezählt", table.concat(counted, ", ")) end
    if #undead > 0 then lines[#lines + 1] = T("Guild Trip: dazu %s – nicht mitgezählt, stark in Stratholme und Scholomance", table.concat(undead, ", ")) end
    if #other > 0 then lines[#lines + 1] = T("Guild Trip: dazu %s – nicht mitgezählt, wirkt nur gegen diese Gegner", table.concat(other, ", ")) end
    return #lines > 0 and lines or nil
end

-- Treffer-Effekt in Worten: „Guild Trip: Treffer-Effekt ca. 5,4 Schaden pro Sek. (geschätzt 1x pro Minute) – mitgezählt“
function Gear.ProcHint(link, w)
    local dmg = Gear.Proc(link)
    if not dmg then return nil end
    if dmg <= 0 then return T("Guild Trip: Treffer-Effekt ohne Schaden – nicht mitgezählt") end
    local dps = dmg * Gear.PROC_PER_MIN / 60
    local text = (string.format("%.1f", dps):gsub("%.", ONE.Language and ONE:Language() == "en" and "." or ","))
    if (w and w.proc or 0) > 0 then
        return T("Guild Trip: Treffer-Effekt ca. %s Schaden pro Sek. (geschätzt 1x pro Minute) – mitgezählt", text)
    end
    return T("Guild Trip: Treffer-Effekt ca. %s Schaden pro Sek. – zählt für dich nicht", text)
end

function Gear:OnTooltip(tooltip)
    if ONE.FeatureOn and not ONE:FeatureOn("classes.gear") then return end
    if not (tooltip and tooltip.GetItem and tooltip.AddLine) then return end
    local _, link = tooltip:GetItem()
    if not link then return end
    local store = ONE.db and ONE.db.classGuide or {}
    local p = classes.Player:Read(store.spec)
    local def = classes.Data.classes[p.classFile or ""]
    if not def then return end
    local build = classes.Data:Build(def, p.spec, p.situation)
    local r = self:Judge(link, p, def, build)
    local line = self:Line(r)
    if line then tooltip:AddLine(line, 1, 1, 1, true) end
    -- Sonder-Werte nennen (nur bei Teilen, die deine Klasse tragen kann)
    if r and r.verdict ~= "cannot" then
        local role = def.roles and def.roles[p.spec] or "caster"
        local hints = Gear.VsHint(Gear.Stats(link), Gear.VsWeights(Gear.Weights(build, role), p), p)
        for _, h in ipairs(hints or {}) do tooltip:AddLine("|cffbbbbbb" .. h .. "|r", 1, 1, 1, true) end
        if hints then line = line or hints[1] end
        local proc = Gear.ProcHint(link, Gear.Weights(build, role))
        if proc then
            tooltip:AddLine("|cffbbbbbb" .. proc .. "|r", 1, 1, 1, true)
            line = line or proc
        end
    end
    -- Waffe, die du noch beim Waffenmeister lernen musst (mit dem naechsten Lehrer)
    local learn = Gear.WeaponToLearn(link, p.classFile)
    if learn then
        local W = classes.Weapons
        local trainer = W.BestTrainer and W:BestTrainer(learn.key)
        local text = trainer and T("Guild Trip: %s musst du erst lernen – Waffenmeister %s", T(learn.name), trainer.npc)
            or T("Guild Trip: %s musst du erst beim Waffenmeister lernen", T(learn.name))
        tooltip:AddLine("|cffffd100" .. text .. "|r", 1, 1, 1, true)
        line = line or text
    end
    -- Fundort aus gesammelter Beute (eigene Funde, Gilde, Startpaket)
    local itemID = tonumber(link:match("item:(%d+)"))
    local src = itemID and classes.Loot and (not ONE.FeatureOn or ONE:FeatureOn("classes.loot")) and classes.Loot:SourceText(itemID)
    if src then tooltip:AddLine("|cffbbbbbb" .. src .. "|r", 1, 1, 1, true) end
    if line or src then tooltip:Show() end
end

function Gear:Initialize()
    local function Hook(tt) pcall(function() Gear:OnTooltip(tt) end) end
    -- neuer Weg (moderner Client), sonst alter Tooltip-Haken
    if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tt)
            if tt == GameTooltip or tt == ItemRefTooltip then Hook(tt) end
        end)
    else
        for _, tt in ipairs({GameTooltip, ItemRefTooltip}) do
            if tt and tt.HookScript then tt:HookScript("OnTooltipSetItem", Hook) end
        end
    end
end
