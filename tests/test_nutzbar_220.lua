-- Nutzer 08.12.2026: Beim Anfragen sicherstellen, dass du den Gegenstand nutzen kannst („nur tragen, wenn du
-- ingenieurskunst 100 kannst, du bist aber kein ingenieur“) -> erst nachfragen.
local root = arg[1] or "src"
local ONE = {T = function(t, ...) if select("#", ...) > 0 then return t:format(...) end return t end}
_G.ProjectONE = ONE
function ONE:ShowPopup(n, ...) return StaticPopup_Show(n, ...) end -- wie ONE_Core/Core.lua (ohne Ebene)
local c = {Finder = {LINES = {Ingenieurskunst = 202, Engineering = 202, ["Erste Hilfe"] = 129, Schneiderei = 197}}}
assert(loadfile(root .. "/ONE_Crafting/ItemReq.lua"))("ONE_Crafting", c)
assert(loadfile(root .. "/ONE_Crafting/Usable.lua"))("ONE_Crafting", c)
local U = c.Usable

-- Daten aus den Spieltabellen: Fliegertiger-Brille braucht Ingenieurskunst 100, Unterlinien auf Hauptberuf
assert(c.ItemReq.s[4368][1] == 202 and c.ItemReq.s[4368][2] == 100)
assert(c.ItemReq.s[285275][1] == 202, "Forever-Unterlinie 2941 -> Ingenieurskunst")
assert(c.ItemReq.s[14530][1] == 129, "Erste Hilfe 2942 -> 129")

local me = {skills = {[197] = 150}, classID = 8, classFile = "MAGE", className = "Magier", level = 30, minLevel = 25}
-- kein Ingenieur: harter Grund
local r = U.Check(4368, me)
assert(r and #r.hard == 1 and r.hard[1]:find("Ingenieurskunst 100", 1, true) and r.hard[1]:find("nicht", 1, true), r and r.hard[1])
assert(U.Line(r):find("Kannst du nicht nutzen", 1, true))
-- Ingenieur, aber zu niedrig: nur Hinweis
me.skills = {[202] = 80}
r = U.Check(4368, me)
assert(r and #r.hard == 0 and r.soft[1]:find("du hast 80", 1, true))
assert(U.Line(r):find("Hinweis", 1, true))
-- Ingenieur 100: nichts dagegen
me.skills = {[202] = 120}
assert(U.Check(4368, me) == nil)
-- Berufe unbekannt (Spiel liefert nichts): keine Berufs-Warnung
me.skills = false
ONE.Skills = nil
c.Recipes = {Mine = function() return {} end}
assert(U.Check(4368, me) == nil, "ohne Berufsdaten nicht warnen")
-- Stufe zu niedrig: nur Hinweis
me.skills, me.minLevel = {}, 40
r = U.Check(2589, me)
assert(r and #r.hard == 0 and r.soft[1]:find("ab Stufe 40", 1, true))
me.minLevel = 25
-- Klassen-Maske: ein Gegenstand nur fuer andere Klassen
local itemOther, maskOther
for item, mask in pairs(c.ItemReq.c) do
    if math.floor(mask / 2 ^ 7) % 2 == 0 then itemOther, maskOther = item, mask break end
end
assert(itemOther, "Daten mit Klassen-Masken")
r = U.Check(itemOther, me)
assert(r and r.hard[1]:find("nicht für Magier", 1, true), "Klasse " .. tostring(maskOther))
-- Ruestung ueber das Klassen-Modul (Gear.Cannot)
ONE.ns = {classes = {Gear = {Cannot = function(link, p)
    assert(link == "item:2870" and p.classFile == "MAGE") return {verdict = "cannot", armor = "Platte"} end}}}
r = U.Check(2870, me)
assert(r and r.hard[1] == "Platte kann deine Klasse nicht tragen", r and r.hard[1])
ONE.ns = nil

-- Rueckfrage: harter Grund -> Fenster, erst „Trotzdem anfragen“ fuehrt aus; sonst sofort
local shown
StaticPopupDialogs = {}
StaticPopup_Show = function(k) shown = k end
UnitClass = function() return "Magier", "MAGE", 8 end
UnitLevel = function() return 30 end
ONE.Skills = {ReadProfessions = function() return {{name = "Schneiderei", rank = 150}} end}
local went = 0
U.Confirm(4368, "Fliegertiger-Brille", function() went = went + 1 end)
assert(went == 0 and shown == "GUILDTRIP_ASK_UNUSABLE", "erst nachfragen")
local d = StaticPopupDialogs.GUILDTRIP_ASK_UNUSABLE
assert(d.text:find("Fliegertiger%-Brille") and d.text:find("Ingenieurskunst 100", 1, true) and d.button1 == "Trotzdem anfragen")
d.OnAccept()
assert(went == 1, "nach Ja wird angefragt")
shown = nil
ONE.Skills = {ReadProfessions = function() return {{name = "Ingenieurskunst", rank = 150}} end}
U.Confirm(4368, "Fliegertiger-Brille", function() went = went + 1 end)
assert(went == 2 and not shown, "nutzbar: ohne Rueckfrage")

-- Einbindung: Anfragen (Seite + Tooltip-Knopf) laufen ueber die Pruefung, Datei in der TOC
local function src(p) return assert(io.open(root .. p)):read("*a") end
assert(src("/ONE_Crafting/Page.lua"):find("U.Confirm(entry.itemID", 1, true))
assert(src("/ONE_Crafting/ItemTip.lua"):find("U.Check(info.entry.itemID)", 1, true))
assert(src("/ONE_Crafting/ONE_Crafting.toc"):find("ItemReq.lua\nUsable.lua", 1, true))
print("OK test_nutzbar_220")
