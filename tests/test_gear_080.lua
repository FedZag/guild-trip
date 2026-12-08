-- Offline-Test: Ausruestung bewerten (besser/schlechter fuer die eigene Ausrichtung).
local root = arg[1] or "src"
local ONE = {db = {}}
_G.ProjectONE = ONE
assert(loadfile(root .. "/ONE_Core/GameText.lua"))("ONE_Core", ONE)
local c = {}
assert(loadfile(root .. "/ONE_Classes/Data.lua"))("ONE_Classes", c)
assert(loadfile(root .. "/ONE_Classes/DataClasses.lua"))("ONE_Classes", c)
assert(loadfile(root .. "/ONE_Classes/Gear.lua"))("ONE_Classes", c)
local G = c.Gear
local items = {
    ["item:1"] = {ITEM_MOD_INTELLECT_SHORT = 3, RESISTANCE0_NAME = 14},       -- Federleichte Armschienen (angelegt)
    ["item:2"] = {ITEM_MOD_STAMINA_SHORT = 4, RESISTANCE0_NAME = 15},         -- Gruenzwirarmschienen der Ausdauer
    ["item:3"] = {ITEM_MOD_INTELLECT_SHORT = 4, ITEM_MOD_SPIRIT_SHORT = 3},   -- klar besser
    ["item:4"] = {ITEM_MOD_STRENGTH_SHORT = 5, RESISTANCE0_NAME = 120},       -- Platte
}
local info = {[1] = {"INVTYPE_WRIST", 4, 1}, [2] = {"INVTYPE_WRIST", 4, 1}, [3] = {"INVTYPE_WRIST", 4, 1}, [4] = {"INVTYPE_WRIST", 4, 4}}
GetItemStats = function(link) return items[link:match("item:%d+")] end
GetItemInfoInstant = function(id) local i = info[tonumber(id)] return id, "", "", i[1], 0, i[2], i[3] end
local worn = {[9] = "item:1"}
GetInventoryItemLink = function(_, slot) return worn[slot] end
local def = c.Data.classes.PRIEST
local p = {classFile = "PRIEST", spec = 3}
local build = c.Data:Build(def, 3, "solo")
assert(G:Judge("item:2", p, def, build).verdict == "worse", "Ausdauer statt Intelligenz ist fuer Schatten schlechter")
assert(G:Judge("item:3", p, def, build).verdict == "better")
assert(G:Judge("item:1", p, def, build) == nil, "das angelegte Teil selbst bekommt keine Zeile")
assert(G:Judge("item:4", p, def, build).verdict == "cannot", "Platte fuer Priester")
assert(G:Line(G:Judge("item:2", p, def, build)):find("schlechter für dich – −3 Intelligenz (dein Wert Nr. 2)", 1, true))
-- Krieger (Waffen): Staerke zaehlt, Platte darf
local wdef = c.Data.classes.WARRIOR
local wp = {classFile = "WARRIOR", spec = 1}
local wb = c.Data:Build(wdef, 1, "solo")
worn = {[9] = "item:3"}
assert(G:Judge("item:4", wp, wdef, wb).verdict == "better", "Staerke-Platte fuer Krieger besser als Intelligenz")
-- leerer Platz
worn = {}
assert(G:Judge("item:3", p, def, build).verdict == "new")
print("OK test_gear_080")
-- Rueckfall: keine Werte-Abfrage, Werte aus den Tooltip-Zeilen
GetItemStats = nil
C_TooltipInfo = {GetHyperlink = function(link)
    if link == "item:2" then return {lines = {{leftText = "Grünzwirarmschienen der Ausdauer"}, {leftText = "15 Rüstung"}, {leftText = "+4 Ausdauer"}}} end
    if link == "item:1" then return {lines = {{leftText = "Federleichte Armschienen"}, {leftText = "14 Rüstung"}, {leftText = "+3 Intelligenz"}}} end
    if link == "item:5" then return {lines = {{leftText = "Anlegen: Erhöht durch Zauber und magische Effekte zugefügten Schaden und Heilung um bis zu 12."}}} end
    return {lines = {}} end}
local st = G.Stats("item:2")
assert(st.sta == 4 and st.armor == 15, "aus dem Tooltip gelesen")
assert(G.Stats("item:5").sp == 12 or G.Stats("item:5").heal == 12, "Anlegen-Effekt erkannt")
worn = {[9] = "item:1"}
assert(G:Judge("item:2", p, def, build).verdict == "worse", "auch ohne GetItemStats: schlechter fuer Schatten")
print("OK test_gear_080 (Tooltip-Rueckfall)")
-- Verzauberung auf dem getragenen Teil: zaehlt mit, Hinweis wenn nur sie den Ausschlag gibt
C_TooltipInfo.GetInventoryItem = function(_, slot)
    if slot == 9 then return {lines = {{leftText = "Federleichte Armschienen"}, {leftText = "14 Rüstung"},
        {leftText = "+3 Intelligenz"}, {leftText = "Verzaubert: +5 Willenskraft"}}} end
end
local full, ench = G.WornStats(9, "item:1")
assert(full.spi == 5 and full.int == 3 and ench.spi == 5 and not ench.int, "Verzauberung erkannt")
items["item:6"] = nil
C_TooltipInfo.GetHyperlink = function(link)
    if link == "item:6" then return {lines = {{leftText = "+5 Intelligenz"}}} end
    return {lines = {}} end
info[6] = {"INVTYPE_WRIST", 4, 1}
local r = G:Judge("item:6", p, def, build)
assert(r.verdict == "worse" and r.enchantFlip, "ohne Verzauberung besser, mit ihr schlechter")
assert(G:Line(r):find("Verzauberung", 1, true))
print("OK test_gear_080 (Verzauberung)")
-- Warum-Zeile: Wert-Unterschiede nach Gewicht sortiert
local reasons = G.Reasons({spi = 4, sta = 2, armor = 19}, {sp = 2, armor = 14}, G.Weights(build, "caster"))
assert(reasons[1].key == "spi" and reasons[1].delta == 4, "Willenskraft zaehlt fuer Schatten am meisten")
local why = G.ReasonLine({reasons = reasons})
assert(why:find("+4 Willenskraft", 1, true) and why:find("−2 Zauberschaden", 1, true), why)
-- Eine Zeile mit dem entscheidenden Grund
local rr = {verdict = "better", reasons = reasons, rank = G.Ranks(build), spec = "Schatten"}
assert(G:Line(rr):find("besser für dich – +4 Willenskraft (dein wichtigster Wert)", 1, true), G:Line(rr))
worn = {[9] = "item:1"}
C_TooltipInfo.GetInventoryItem = nil
C_TooltipInfo.GetHyperlink = function(link)
    if link == "item:2" then return {lines = {{leftText = "+4 Ausdauer"}}} end
    if link == "item:1" then return {lines = {{leftText = "+3 Intelligenz"}}} end
    return {lines = {}} end
local line = G:Line(G:Judge("item:2", p, def, build))
assert(line:find("schlechter für dich – −3 Intelligenz (dein Wert Nr. 2)", 1, true), line)
print("OK test_gear_080 (Warum)")
-- Magier (24.11.2026): Baton +2 Intelligenz gegen Stab +2 Zauberschaden ist etwa gleich – bei Arkan UND Frost
local mdef = c.Data.classes.MAGE
C_TooltipInfo.GetHyperlink = function(link)
    if link == "item:7" then return {lines = {{leftText = "+2 Intelligenz"}}} end
    if link == "item:8" then return {lines = {{leftText = "Anlegen: Erhöht durch Zauber und magische Effekte zugefügten Schaden und Heilung um bis zu 2."}}} end
    return {lines = {}} end
info[7] = {"INVTYPE_2HWEAPON", 2, 10}
info[8] = {"INVTYPE_2HWEAPON", 2, 10}
worn = {[16] = "item:7"}
for spec = 1, 3 do
    local mp = {classFile = "MAGE", spec = spec}
    local mr = G:Judge("item:8", mp, mdef, c.Data:Build(mdef, spec, "solo"))
    assert(mr.verdict == "same", "Magier Ausrichtung " .. spec .. ": " .. tostring(mr.verdict) .. " " .. tostring(mr.diff))
    local ml = G:Line(mr)
    assert(ml:find("etwa gleich gut", 1, true) and ml:find("−2 Intelligenz", 1, true) and ml:find("+2 Zauberschaden", 1, true), ml)
end
-- mehr Intelligenz bleibt besser, und die Zeile nennt auch den Verlust
C_TooltipInfo.GetHyperlink = function(link)
    if link == "item:7" then return {lines = {{leftText = "+2 Intelligenz"}}} end
    if link == "item:8" then return {lines = {{leftText = "+6 Intelligenz"}, {leftText = "-1 Ausdauer"}}} end
    return {lines = {}} end
local mr = G:Judge("item:8", {classFile = "MAGE", spec = 1}, mdef, c.Data:Build(mdef, 1, "solo"))
assert(mr.verdict == "better", tostring(mr.verdict))
print("OK test_gear_080 (Magier Int/Zauberschaden)")

-- Spielbild 07.12.2026 (Schurke, Distanzplatz): Orc-Kampfbogen (5,5 DPS, +1 Staerke) gegen Rezlaks Ersatzmesser
-- (5,3 DPS, Anlegen: +3 Angriffskraft gegen Wildtiere) – jedes galt als „besser“ als das andere. Ursache: das
-- getragene nur aus dem Tooltip gelesen (ohne Angriffskraft), das neue ueber die Spieldaten (mit der bedingten).
do
    local stats = {["item:20"] = {ITEM_MOD_STRENGTH_SHORT = 1, ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 5.5},
        ["item:21"] = {ITEM_MOD_ATTACK_POWER_SHORT = 3, ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 5.3}}
    local lines = {["item:20"] = {{leftText = "Orc-Kampfbogen"}, {leftText = "(5,5 Schaden pro Sekunde)"}, {leftText = "+1 Stärke"}},
        ["item:21"] = {{leftText = "Rezlaks Ersatzmesser"}, {leftText = "(5,3 Schaden pro Sekunde)"},
            {leftText = "Anlegen: +3 Angriffskraft gegen Wildtiere."}}}
    GetItemStats = function(link) return stats[link:match("item:%d+")] end
    C_TooltipInfo.GetHyperlink = function(link) return {lines = lines[link] or {}} end
    C_TooltipInfo.GetInventoryItem = function(_, slot) return {lines = lines[worn[slot]] or {}} end
    info[20] = {"INVTYPE_RANGED", 2, 2}
    info[21] = {"INVTYPE_THROWN", 2, 16}
    local rdef = c.Data.classes.ROGUE
    local rp = {classFile = "ROGUE", spec = 2}
    local rb = c.Data:Build(rdef, 2, "solo")
    -- bedingte Angriffskraft zaehlt nicht (weder Spieldaten noch Tooltip)
    assert(not G.Stats("item:21").ap, "Angriffskraft gegen Wildtiere raus")
    assert(G.StatsFromLines(lines["item:21"]).ap_beast == 3 and not G.StatsFromLines(lines["item:21"]).ap)
    assert(G.StatsFromLines({{leftText = "Anlegen: +12 Angriffskraft."}}).ap == 12, "normale Angriffskraft aus dem Tooltip")
    assert(not G.StatsFromLines({{leftText = "Anlegen: +30 Angriffskraft in Katzen-, Bären-, Terrorbären- und Mondkingestalt."}}).ap, "Druiden-Gestalt")
    -- Zauberschaden nur gegen Untote zaehlt ebenso nicht (Stratholme/Scholomance), normaler schon
    local un = G.StatsFromLines({{leftText = "Anlegen: Erhöht den durch magische Zauber und Effekte verursachten Schaden gegen Untote um bis zu 48."}})
    assert(not un.sp and un.sp_undead == 48, "Zauberschaden gegen Untote raus")
    assert(not G.StatsFromLines({{leftText = "Equip: Increases damage done to Undead by magical spells and effects by up to 26."}}).sp)
    assert(G.StatsFromLines({{leftText = "Anlegen: Erhöht durch Zauber und magische Effekte zugefügten Schaden und Heilung um bis zu 12."}}).sp == 12, "normaler Zauberschaden bleibt")
    assert(not G.StatsFromLines({{leftText = "Anlegen: +20 Angriffskraft gegen Untote."}}).ap)
    worn = {[18] = "item:21"}
    local a = G:Judge("item:20", rp, rdef, rb)
    worn = {[18] = "item:20"}
    local b = G:Judge("item:21", rp, rdef, rb)
    assert(a.verdict == "better", "Bogen statt Messer: " .. tostring(a.verdict))
    assert(b.verdict ~= "better", "Messer statt Bogen darf nicht auch besser sein: " .. tostring(b.verdict))
    -- 2) Tooltip nennt die Sonder-Werte (nur, was fuer die Ausrichtung zaehlen koennte)
    local rw = G.VsWeights(G.Weights(rb, rdef.roles[2]), rp)
    local h = G.VsHint(G.Stats("item:21"), rw, rp)
    assert(h and #h == 1 and h[1]:find("dazu +3 Angriffskraft gegen Wildtiere", 1, true) and h[1]:find("nicht mitgezählt", 1, true), tostring(h and h[1]))
    assert(not G.VsHint({sp_undead = 48}, rw, rp), "Schurke: Zauberschaden gegen Untote gar nicht nennen")
    local mw = {sp = 2, int = 2}
    local mh = G.VsHint({sp_undead = 48}, mw, {classFile = "MAGE"})
    assert(mh and mh[1]:find("Stratholme und Scholomance", 1, true), tostring(mh and mh[1]))
    -- 3) in Stratholme zaehlt „gegen Untote“ voll mit, draussen nicht
    lines["item:22"] = {{leftText = "Anlegen: +20 Angriffskraft gegen Untote."}, {leftText = "(5,4 Schaden pro Sekunde)"}}
    lines["item:23"] = {{leftText = "+2 Beweglichkeit"}, {leftText = "(5,4 Schaden pro Sekunde)"}}
    info[22], info[23] = {"INVTYPE_RANGED", 2, 2}, {"INVTYPE_RANGED", 2, 2}
    worn = {[18] = "item:23"}
    assert(G:Judge("item:22", rp, rdef, rb).verdict ~= "better", "draussen: +20 gegen Untote zaehlt nicht")
    GetInstanceInfo = function() return "Stratholme", "party", 1, "", 5, 0, false, 329 end
    assert(G.VsNow() == "undead")
    local inStrat = G:Judge("item:22", rp, rdef, rb)
    assert(inStrat.verdict == "better", "in Stratholme: +20 gegen Untote zaehlt: " .. tostring(inStrat.verdict))
    assert(G.MainReason(inStrat):find("Angriffskraft gegen Untote", 1, true), tostring(G.MainReason(inStrat)))
    local sh = G.VsHint(G.Stats("item:22"), G.VsWeights(G.Weights(rb, rdef.roles[2]), rp), rp)
    assert(sh and sh[1]:find("hier mitgezählt", 1, true), tostring(sh and sh[1]))
    GetInstanceInfo = function() return "Scholomance", "party", 1, "", 5, 0, false, 0 end
    assert(G.VsNow() == "undead", "auch am Namen erkannt")
    GetInstanceInfo = nil
    assert(G.VsNow() == nil)
    -- Druide: Angriffskraft in Tiergestalt zaehlt, fuer andere nicht
    local dw = G.VsWeights({ap = 1.5}, {classFile = "DRUID"})
    assert(dw.ap_form == 1.5 and not G.VsWeights({ap = 1.5}, rp).ap_form)
    assert(G.StatsFromLines({{leftText = "Anlegen: +30 Angriffskraft in Katzen-, Bären-, Terrorbären- und Mondkingestalt."}}).ap_form == 30)
    -- getragenes Teil: Grundwerte wie beim neuen (Spieldaten), Verzauberung aus dem Tooltip kommt dazu
    worn = {[18] = "item:20"}
    lines["item:20"][#lines["item:20"] + 1] = {leftText = "Verzaubert: +2 Beweglichkeit"}
    local all, ench = G.WornStats(18, "item:20")
    assert(all.str == 1 and all.dps == 5.5 and all.agi == 2 and ench.agi == 2, "Grundwerte + Verzauberung")
end
print("OK test_gear_080 (bedingte Angriffskraft, gleicher Lese-Weg)")
