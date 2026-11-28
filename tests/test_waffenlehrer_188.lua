-- Offline-Test: Waffenmeister-Listen ergaenzen die Grundliste (Fehler 28.11.2026: Dolche -> "kein Lehrer bekannt")
local root = arg[1] or "src"
local ONE = {db = {}, RegisterFeature = function() end}
_G.ProjectONE = ONE
local c = {}
assert(loadfile(root .. "/ONE_Classes/Weapons.lua"))("ONE_Classes", c)
local crafting = {}
assert(loadfile(root .. "/ONE_Crafting/Trainers.lua"))("ONE_Crafting", crafting)
local Tr = crafting.Trainers
-- Lehrer-Seite: erfasst {axe1, fist} + Grundliste (bow, dagger, fist, axe1, axe2)
local ws = Tr.WeaponsOf({npc = "Sayoc", weapons = {axe1 = true, fist = true}})
assert(ws.dagger and ws.axe1 and ws.fist and ws.bow, "Grundliste bleibt")
assert(Tr.MatchesSub({npc = "Sayoc", kind = "weapon", weapons = {axe1 = true}}, "weapon", "dagger"), "Filter Dolche findet Sayoc")
ws = Tr.WeaponsOf({npc = "Unbekannt", weapons = {gun = true}})
assert(ws.gun and not ws.dagger, "ohne Grundliste nur das Erfasste")
assert(Tr.WeaponsOf({npc = "Unbekannt"}) == nil)
-- Erfassung sammelt: zweiter Besuch (anderer Charakter) ueberschreibt die erste Liste nicht
local store = {}
crafting.Recipes = {Store = function() return store end, Now = function() return 1 end, Me = function() return "Testfigur" end}
Tr.Store = function() return store end
Tr.Kind = function() return "weapon", "Waffenmeister" end
UnitName = function() return "Sayoc" end
local offer = {"Einhandäxte", "Faustwaffen"}
GetNumTrainerServices = function() return #offer end
GetTrainerServiceInfo = function(i) return offer[i], "", "available" end
Tr:CaptureNow()
assert(store.Sayoc.weapons.axe1 and store.Sayoc.weapons.fist)
offer = {"Dolche"}
Tr:CaptureNow()
local w = store.Sayoc.weapons
assert(w.dagger and w.axe1 and w.fist, "gesammelt statt ueberschrieben")
-- Berufslehrer: Titel/Ausbildung -> Beruf (Filter "Bergbau" fand "Fachmännischer Bergbau" nicht)
assert(Tr.ProfName("Fachmännischer Bergbau") == "Bergbau" and Tr.ProfName("Schneiderexpertin") == "Schneiderei")
assert(Tr.ProfName("Alchimieexperte") == "Alchemie" and Tr.ProfName("Kräuterkundige") == "Kräuterkunde")
assert(Tr.ProfName("Ledermacherexperte") == "Lederverarbeitung" and Tr.ProfName("Angellehrer & Angelbedarf") == "Angeln")
assert(Tr.ProfName("Waffenmeister") == nil)
print("OK test_waffenlehrer_188")
