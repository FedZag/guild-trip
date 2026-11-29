-- Offline-Test: Berufe – Rezepte einer Person (Nutzer 28.11.2026: "auf einen Namen klicken und sehen, was er gelernt hat")
local root = arg[1] or "src"
local ONE = {db = {}}
_G.ProjectONE = ONE
local crafting = {}
local catalog = {
    {recipeID = 1, itemID = 10, prof = "Schneiderei", crafters = {{name = "Ich-Realm", me = true}, {name = "Grimm-Realm"}}},
    {recipeID = 2, itemID = 11, prof = "Schneiderei", crafters = {{name = "Grimm-Realm"}}},
    {recipeID = 3, itemID = 12, prof = "Alchemie", crafters = {{name = "Lunara"}}},
}
crafting.Recipes = {Catalog = function() return catalog end, Me = function() return "Ich-Realm" end,
    Mine = function() return {Schneiderei = {skill = 75}} end,
    Store = function() return {guild = {["Grimm-Realm"] = {Schneiderei = {skill = 150}, Alchemie = {skill = 40}}}} end}
assert(loadfile(root .. "/ONE_Crafting/Page.lua"))("ONE_Crafting", crafting)
local Page = crafting.Page
assert(Page.HasCrafter(catalog[2], "Grimm") and not Page.HasCrafter(catalog[3], "Grimm") and Page.HasCrafter(catalog[3], nil))
assert(Page.HasCrafter(catalog[1], "grimm"), "Gross/klein egal")
local people = Page:People()
assert(#people == 3 and people[1].name == "Ich" and people[1].me, "du zuerst")
assert(people[2].name == "Grimm" and people[2].count == 2 and people[3].name == "Lunara")
local profs = Page:PersonProfessions("Grimm")
assert(#profs == 2 and profs[1] == "Alchemie 40" and profs[2] == "Schneiderei 150", table.concat(profs, ","))
assert(Page:PersonProfessions("Ich")[1] == "Schneiderei 75")
local src = io.open(root .. "/ONE_Crafting/Page.lua"):read("*a")
assert(src:find("state.person = Short(c.name)", 1, true), "Name in der Karte anklickbar")
assert(src:find("table.concat(names, \" \")", 1, true), "Suche findet Namen")
print("OK test_rezepte_person_191")
