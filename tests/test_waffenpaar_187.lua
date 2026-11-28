-- Offline-Test: Waffen als Paar (Wunsch 28.11.2026: Laterne + Einhandwaffe gegen Zweihandstab)
local root = arg[1] or "src"
local ONE = {db = {}}
_G.ProjectONE = ONE
local c = {}
assert(loadfile(root .. "/ONE_Classes/Data.lua"))("ONE_Classes", c)
assert(loadfile(root .. "/ONE_Classes/DataClasses.lua"))("ONE_Classes", c)
assert(loadfile(root .. "/ONE_Classes/Gear.lua"))("ONE_Classes", c)
local G = c.Gear
local items = {
    ["item:10"] = {ITEM_MOD_INTELLECT_SHORT = 10, ITEM_MOD_SPIRIT_SHORT = 6},  -- Zweihandstab (angelegt)
    ["item:11"] = {ITEM_MOD_INTELLECT_SHORT = 4},                              -- Laterne (Nebenhand)
    ["item:12"] = {ITEM_MOD_INTELLECT_SHORT = 8, ITEM_MOD_SPIRIT_SHORT = 6},   -- Dolch (Einhand)
    ["item:13"] = {ITEM_MOD_INTELLECT_SHORT = 1},                              -- schwacher Dolch
    ["item:14"] = {ITEM_MOD_INTELLECT_SHORT = 14, ITEM_MOD_SPIRIT_SHORT = 8},  -- neuer Zweihandstab
}
local info = {[10] = {"INVTYPE_2HWEAPON", 2, 10}, [11] = {"INVTYPE_HOLDABLE", 4, 0}, [12] = {"INVTYPE_WEAPON", 2, 15},
    [13] = {"INVTYPE_WEAPON", 2, 15}, [14] = {"INVTYPE_2HWEAPON", 2, 10}}
GetItemStats = function(link) return items[link:match("item:%d+")] end
GetItemInfoInstant = function(id) id = tonumber(tostring(id):match("%d+")) local i = info[id] return id, "", "", i[1], 0, i[2], i[3] end
GetItemInfo = function(link) return "x", link, 2, 10, 1 end
UnitLevel = function() return 20 end
CanDualWield = function() return false end
local worn = {[16] = "|Hitem:10|h[Stab]|h"}
GetInventoryItemLink = function(_, slot) return worn[slot] end
local bags = {}
C_Container = {GetContainerNumSlots = function(b) return b == 0 and #bags or 0 end, GetContainerItemLink = function(_, s) return bags[s] end}
local def = c.Data.classes.PRIEST
local p = {classFile = "PRIEST", spec = 3}
local build = c.Data:Build(def, 3, "solo")
local lantern = "|Hitem:11|h[Laterne]|h"
-- 1) Laterne, kein Gegenstueck in der Tasche: allein schlechter, mit Angabe was eine Einhandwaffe bringen muesste
local r = G:Judge(lantern, p, def, build)
assert(r.twoHand and r.verdict == "worse" and not r.partner and r.need and r.want == "main", "allein schlechter")
local line = G:Line(r)
assert(line:find("allein schlechter als dein Zweihänder – lohnt sich erst mit einer Einhandwaffe ab etwa +", 1, true), line)
assert(r.verdict ~= "new", "nicht mehr 'Platz frei'")
-- 2) guter Dolch in der Tasche: zusammen besser
bags = {"|Hitem:12|h[Dolch]|h"}
r = G:Judge(lantern, p, def, build)
assert(r.partner and r.verdict == "better", "mit Dolch besser")
assert(G:Line(r):find("mit Dolch zusammen besser als dein Zweihänder", 1, true), G:Line(r))
-- 3) nur schwacher Dolch: auch zusammen schlechter
bags = {"|Hitem:13|h[Kleiner Dolch]|h"}
r = G:Judge(lantern, p, def, build)
assert(r.partner and r.verdict == "worse" and G:Line(r):find("auch mit Kleiner Dolch schlechter", 1, true))
-- 4) Einhandwaffe, waehrend Zweihaender getragen: sucht Nebenhand als Gegenstueck
bags = {lantern}
r = G:Judge("|Hitem:12|h[Dolch]|h", p, def, build)
assert(r.twoHand and r.want == "off" and r.partnerName == "Laterne" and r.verdict == "better")
-- 5) Zweihaender gegen Waffe + Nebenhand zusammen
worn = {[16] = "|Hitem:12|h[Dolch]|h", [17] = lantern}
r = G:Judge("|Hitem:10|h[Stab]|h", p, def, build)
assert(r.vsPair and r.verdict == "worse", "alter Stab schlechter als Dolch + Laterne")
r = G:Judge("|Hitem:14|h[Neuer Stab]|h", p, def, build)
assert(r.vsPair and r.verdict == "better" and G:Line(r):find("besser als deine Waffe und Nebenhand zusammen", 1, true))
-- 6) Einhandwaffe ohne Beidhaendigkeit wird nicht gegen die Laterne verglichen
worn = {[16] = "|Hitem:13|h[Kleiner Dolch]|h", [17] = lantern}
r = G:Judge("|Hitem:12|h[Dolch]|h", p, def, build)
assert(r.verdict == "better" and not r.twoHand, "Dolch gegen Dolch")
-- Ausruestungsseite: Nebenhand bei Zweihaender belegt, Zweihaender kostet die Nebenhand
local way = io.open(root .. "/ONE_Leveling/Way.lua"):read("*a")
assert(way:find("row.coveredBy2H, row.wornLink = true, mainLink", 1, true) and way:find("it.score = it.score - offScore", 1, true))
assert(io.open(root .. "/ONE_Leveling/Page.lua"):read("*a"):find("belegt durch deinen Zweihänder", 1, true))
print("OK test_waffenpaar_187")
