-- Offline-Test: Auktionshaus-Werte ueberall (Belohnung, Beute, Taschen voll, Herstellen) + Speicher + Beidhaendig (28.11.2026)
local root = arg[1] or "src"
local now = 50000
time = function() return now end
C_Timer = {After = function() end}
CreateFrame = function() return {RegisterEvent = function() end, SetScript = function() end} end
local printed = {}
local ONE = {db = {}, slash = {}}
function ONE:Print(m) printed[#printed + 1] = m end
function ONE:RegisterSlash(n, fn) self.slash[n] = fn end
function ONE:RegisterFeature() end
function ONE:FeatureOn() return true end
_G.ProjectONE = ONE
local items = {  -- id -> {verkauf, bindType, classID}
    [1] = {5, 0, 7}, [2] = {300, 0, 7}, [3] = {50, 1, 4}, [4] = {0, 0, 12}, [5] = {2, 0, 7}, [6] = {10, 0, 7}, [7] = {1, 0, 7},
}
GetItemInfo = function(l) local id = tonumber(tostring(l):match("%d+")) local i = items[id] if not i then return nil end
    return "Teil" .. id, "|Hitem:" .. id .. "|h[Teil" .. id .. "]|h", 1, 1, 1, "", "", 1, "", "", i[1], i[3], 0, i[2] end
GetItemInfoInstant = function(id) id = tonumber(tostring(id):match("%d+")) return id, "", "", "", 0, items[id] and items[id][3] end
ONE.Vendor = {SellPrice = function(l) return (items[tonumber(tostring(l):match("%d+"))] or {0})[1] end,
    Money = function(c) return c .. "c" end, StackCount = function() return 1 end}
assert(loadfile(root .. "/ONE_Core/Auction.lua"))("ONE_Core", ONE)
local A = ONE.Auction
A.Record(1, 100, now) A.Record(2, 100, now) A.Record(3, 9999, now) A.Record(5, 40, now)
-- 1) Wert: AH nach 5 % Gebuehr, wenn mehr als Haendler; beim Aufheben gebunden -> nur Haendler
local w = A.Worth("item:1", 2)
assert(w.ah == 190 and w.best == 190 and w.where == "ah")
w = A.Worth("item:2", 1)
assert(w.best == 300 and w.where == "vendor", "Haendler zahlt mehr")
w = A.Worth("item:3", 1)
assert(not w.ah and w.best == 50, "gebunden: kein Auktionshaus")
assert(A.WorthText("item:1", 2) == "190c (Auktionshaus)" and A.WorthText("item:2") == "300c")
-- zu alter Preis zaehlt nicht
now = now + 8 * 86400
assert(not A.Worth("item:1").ah, "alt") now = now - 8 * 86400
-- 2) Taschen voll: die drei billigsten, keine Quest-Gegenstaende, ohne Wert nicht
local bag = {{6, 1}, {1, 1}, {4, 1}, {7, 3}, {2, 1}, {5, 1}}
C_Container = {GetContainerNumSlots = function(b) return b == 0 and #bag or 0 end,
    GetContainerNumFreeSlots = function(b) return 0, 0 end}
ONE.Vendor.SlotInfo = function(_, s) local e = bag[s] return e and {hyperlink = "|Hitem:" .. e[1] .. "|h[Teil" .. e[1] .. "]|h", itemID = e[1], stackCount = e[2]} end
local cheap = A.Cheapest(3)
assert(#cheap == 3 and cheap[1].id == 7 and cheap[2].id == 6 and cheap[3].id == 5, cheap[1].id .. " " .. cheap[2].id .. " " .. cheap[3].id)
A:OnBags()
assert(printed[#printed]:find("Taschen voll – am wenigsten wert", 1, true))
local n = #printed
A:OnBags()
assert(#printed == n, "nur einmal, solange voll")
-- 3) Herstellen: Zutaten zu AH-Preisen gegen Ergebnis
ONE.db.crafting = {make = {[2] = {recipe = 99, n = 1, r = {{1, 2}, {5, 1}}}, [6] = {recipe = 98, n = 1, r = {{77, 1}}}}}
local c = A.Craft(2)
assert(c.cost == 240 and c.worth == 300 and c.gain == 60 and c.missing == 0)
assert(A.CraftLine(2):find("Zutaten ca. 240c, Ergebnis ca. 300c, Gewinn", 1, true))
assert(A.Craft(6).missing == 1, "Zutat ohne Preis")
local best = A.BestCrafts(5)
assert(#best == 1 and best[1].itemID == 2)
A:Initialize()
ONE.slash.herstellen()
assert(printed[#printed]:find("Gewinn +60c", 1, true), printed[#printed])
print("OK test_ahwert_190")
-- 4) Beidhaendig: Nebenhand-Waffe halber Waffenschaden
local c2 = {}
assert(loadfile(root .. "/ONE_Classes/Gear.lua"))("ONE_Classes", c2)
local off = c2.Gear.OffStats({dps = 10, agi = 3})
assert(off.dps == 5 and off.agi == 3)
-- 5) Quellen: Auktionshaus als Quelle auf der Ausruestungsseite, Wert im Beutefenster, Speicher in /trip leistung
local way = io.open(root .. "/ONE_Leveling/Way.lua"):read("*a")
assert(way:find('list[#list + 1] = {kind = "a"', 1, true) and way:find('T("Auktionshaus ca. %s"', 1, true))
assert(io.open(root .. "/ONE_Chat/LootWindow.lua"):read("*a"):find("A.WorthText(link, e.count)", 1, true))
assert(io.open(root .. "/ONE_Core/BugReport.lua"):read("*a"):find("Speicher gesamt", 1, true))
assert(io.open(root .. "/ONE_Crafting/Recipes.lua"):read("*a"):find("GetRecipeSchematic", 1, true))
print("OK test_ahwert_190 (Rest)")
