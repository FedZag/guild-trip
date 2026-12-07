-- Offline-Test (Plan 1.0 Schritt 3): „Chance bei Treffer“-Effekte zaehlen im Ausruestungs-Ratgeber.
-- Schaden je Ausloesung aus den Spieltabellen (ProcData.lua), Haeufigkeit geschaetzt (Gear.PROC_PER_MIN).
local root = arg[1] or "src"
local ONE = {db = {}, T = function(t, ...) if select("#", ...) > 0 then return t:format(...) end return t end}
_G.ProjectONE = ONE
local c = {}
assert(loadfile(root .. "/ONE_Classes/Data.lua"))("ONE_Classes", c)
assert(loadfile(root .. "/ONE_Classes/DataClasses.lua"))("ONE_Classes", c)
assert(loadfile(root .. "/ONE_Classes/ProcData.lua"))("ONE_Classes", c)
assert(loadfile(root .. "/ONE_Classes/Gear.lua"))("ONE_Classes", c)
local G = c.Gear

-- Spieldaten: Feuriges Kriegsbeil 870 = 262 Feuerschaden + 60 ueber Zeit, Donnerzorn 300, Tempo-Effekt ohne Schaden
assert(GuildTripProcs[870] == 322, "Feuriges Kriegsbeil: " .. tostring(GuildTripProcs[870]))
assert(GuildTripProcs[19019] == 300, "Donnerzorn")
assert(GuildTripProcs[17112] == 0, "Tempo-Effekt hat keinen Schaden")
local n = 0
for _ in pairs(GuildTripProcs) do n = n + 1 end
assert(n > 300, "zu wenige Treffer-Effekte: " .. n)

-- Zwei gleiche Zweihaender, einer mit Treffer-Effekt
local items = {
    ["item:870"] = {ITEM_MOD_STRENGTH_SHORT = 5, ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 20},
    ["item:900001"] = {ITEM_MOD_STRENGTH_SHORT = 5, ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 20},
    ["item:17112"] = {ITEM_MOD_STRENGTH_SHORT = 5, ITEM_MOD_DAMAGE_PER_SECOND_SHORT = 20},
}
GetItemStats = function(link) return items[link:match("item:%d+")] end
GetItemInfoInstant = function(id) return id, "", "", "INVTYPE_2HWEAPON", 0, 2, 1 end
local st = G.Stats("item:870")
assert(math.abs(st.proc - 322 / 60) < .01, "Schaden pro Sekunde bei 1x pro Minute")
assert(G.Stats("item:900001").proc == nil and G.Stats("item:17112").proc == nil)

local worn = {[16] = "item:900001"}
GetInventoryItemLink = function(_, slot) return worn[slot] end
local wdef, wp = c.Data.classes.WARRIOR, {classFile = "WARRIOR", spec = 1}
local wb = c.Data:Build(wdef, 1, "solo")
local r = G:Judge("item:870", wp, wdef, wb)
assert(r and r.verdict == "better", "Krieger: gleiche Werte plus Treffer-Effekt ist besser: " .. tostring(r and r.verdict))
assert(r.reasons[1].key == "proc", "Grund ist der Treffer-Effekt")
assert(G.DeltaText(r.reasons[1]):find("Schaden pro Sek. durch Treffer-Effekt", 1, true))
-- Tempo-Effekt ohne Schaden: gleich, nur genannt
assert(G:Judge("item:17112", wp, wdef, wb).verdict ~= "better")
assert(G.ProcHint("item:17112", G.Weights(wb, "melee")):find("ohne Schaden", 1, true))

-- Hinweiszeile im Tooltip
local hint = G.ProcHint("item:870", G.Weights(wb, "melee"))
assert(hint:find("ca. 5,4 Schaden pro Sek.", 1, true) and hint:find("mitgezählt", 1, true), hint)
-- Zauberer: Waffenschaden zaehlt nicht, also auch der Treffer-Effekt nicht
local caster = G.Weights(c.Data:Build(c.Data.classes.MAGE, 1, "solo"), "caster")
assert((caster.proc or 0) == 0)
assert(G.ProcHint("item:870", caster):find("zählt für dich nicht", 1, true))
assert(G.ProcHint("item:900001", caster) == nil, "ohne Treffer-Effekt keine Zeile")
print("OK test_treffereffekt_218")
