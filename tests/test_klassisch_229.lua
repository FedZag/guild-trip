-- Klassisch / Legacy (Nutzer 09.12.2026 „Ja, so bauen“): Herausforderungen aus den Kategorien des Spiels
-- (gilt der angezeigte Satz), Baeume nur lesen, „Als Naechstes“ aus Figuren/Berufen/Teilzielen/Erkunden,
-- Hinweis bei neuem und freiem Punkt.
local root = arg[1] or "src"

-- Spiel: Kategorien wie im Erfolgsfenster (Pruefbefehl 09.12.2026)
local CATS = {
    [15568] = {"Klassen", -1, {}},
    [15585] = {"Krieger", 15568, {61499, 61500, 61501}},
    [15579] = {"Magier", 15568, {61994, 61995, 61996}},
    [15586] = {"Berufsfertigkeit", -1, {}},
    [15587] = {"Alchemie", 15586, {62012, 62013, 62014}},
    [15593] = {"Dungeons", -1, {62031}},
    [15596] = {"Abenteuer", -1, {62054, 62382}},
    [15607] = {"Entdecker", 15596, {62053}},          -- kein Legacy-Erfolg: bleibt draussen
    [15425] = {"Do Not Display", -1, {}},
}
local ORDER = {15425, 15568, 15585, 15579, 15586, 15587, 15593, 15596, 15607}
local ACH = {
    [61499] = {"Novize: Krieger"}, [61500] = {"Erfahren: Krieger"}, [61501] = {"Meister: Krieger"},
    [61994] = {"Novize: Magier", true}, [61995] = {"Erfahren: Magier"}, [61996] = {"Meistermagier"},
    [62012] = {"Alchimiegeselle", false, {{"Alchimiefertigkeit von 150", 7, false, 138, 150}}},
    [62013] = {"Alchimieexperte", false, {{"Alchimiefertigkeit von 225", 7, false, 138, 225}}},
    [62014] = {"Alchimiefachmann", false, {{"Alchimiefertigkeit von 300", 7, false, 138, 300}}},
    [62031] = {"Novize: Dungeonerforscher", false, {{"Flammenschlund", 78, true, 1, 1}, {"Todesminen", 0, false, 0, 1},
        {"Höhlen des Wehklagens", 0, true, 1, 1}, {"Burg Shadowfang", 0, false, 0, 1}}},
    [62054] = {"Lord Valthalak zur Ruhe gebettet"},
    [62382] = {"Entdecker", false, {{"Azeroth entdecken", 8, false, 0, 1}}},
    [62053] = {"Azeroth entdecken"},
    [63969] = {"Novize: Krieger (Hardcore)"},
}
GetCategoryList = function() return ORDER end
GetCategoryInfo = function(id) return CATS[id][1], CATS[id][2] end
GetCategoryNumAchievements = function(id) return #CATS[id][3] end
GetAchievementInfo = function(a, b)
    local id = b and CATS[a][3][b] or a
    local e = ACH[id]
    if not e then return nil end
    return id, e[1], 10, e[2] == true, nil, nil, nil, "Beschreibung " .. e[1]
end
GetAchievementNumCriteria = function(id) return ACH[id] and ACH[id][3] and #ACH[id][3] or 0 end
GetAchievementCriteriaInfo = function(id, j) local c = ACH[id][3][j] return c[1], c[2], c[3], c[4], c[5] end

-- Baeume (C_Traits, Konfiguration Typ 3)
local NODES = {
    [1188] = {{"Gut ausgeruht", 1, 5}, {"Vielflieger", 0, 1}, {"Unbekannt", 0, 1}},
    [1187] = {{"Meisterkoch", 0, 5}},
    [1189] = {{"Diplomat", 0, 5}, {"Unbekannt", 0, 1}, {"Unbekannt", 0, 1}},
}
local free = 0
C_Traits = {
    GetConfigsByType = function(t) return t == 3 and {777} or {} end,
    GetTreeNodes = function(tree) local out = {} for i in ipairs(NODES[tree] or {}) do out[i] = tree * 10 + i end return out end,
    GetNodeInfo = function(_, node)
        local n = NODES[math.floor(node / 10)][node % 10]
        return {ID = node, currentRank = n[2], maxRanks = n[3], entryIDs = {node}}
    end,
    GetEntryInfo = function(_, entry) return {definitionID = entry} end,
    GetDefinitionInfo = function(def) local n = NODES[math.floor(def / 10)][def % 10] return {overrideName = n[1]} end,
    GetTreeCurrencyInfo = function() return {{traitCurrencyID = 4225, quantity = free, spent = 1, maxQuantity = 1 + free}} end,
    GetTraitDescription = function(entry, rank) return "Text " .. entry .. " Rang " .. rank end,
}

local printed = {}
local ONE = {db = {}, features = {}, modules = {}}
_G.ProjectONE = ONE
function ONE:Print(t) printed[#printed + 1] = t end
function ONE:RegisterFeature(id, def) self.features[id] = def end
ONE.Alts = {List = function() return {
    {name = "Grommash", c = {class = "WARRIOR", level = 22}},
    {name = "Kleiner", c = {class = "WARRIOR", level = 9}},
    {name = "Zaubi", c = {class = "MAGE", level = 31}},
} end}
ONE.ns = {nav = {Explore = {Data = function() return {found = 34, total = 549} end, Available = function() return true end, Items = function() return {} end}}}
assert(loadfile(root .. "/ONE_Core/Legacy.lua"))("ONE_Core", ONE)
local L = ONE.Legacy
assert(ONE.features["core.legacyHint"])

-- 1) Herausforderungen: nur der angezeigte Satz, Gruppen/Untergruppen wie im Spiel
local d = L:Scan()
assert(d.total == 12 and d.done == 1, d.total)
assert(not d.byID[63969] and not d.byID[62053], "anderer Satz / kein Legacy-Erfolg")
assert(d.groups[1].name == "Klassen" and #d.groups[1].subs == 2 and d.groups[1].subs[1].name == "Krieger")
assert(d.byID[61500].sub == "Krieger" and d.byID[61500].index == 2)
assert(d.groups[3].name == "Dungeons" and #d.groups[3].items == 1)

-- 2) Fortschritt
local p = L:Progress(d.byID[61499])
assert(p.share == 22 / 25 and p.text == "Grommash ist Stufe 22 von 25", p.text)
assert(L:Progress(d.byID[61995]).text == "Zaubi ist Stufe 31 von 45")
assert(L:Progress(d.byID[61994]) == nil, "erledigt")
assert(L:Progress(d.byID[62012]).text == "138/150")
local dp = L:Progress(d.byID[62031])
assert(dp.share == .5 and dp.text == "2/4 – fehlt: Todesminen, Burg Shadowfang", dp.text)
-- mehr als drei fehlen: nur die Zahl (Liste im Tooltip)
local many = {criteria = {{name = "A"}, {name = "B"}, {name = "C"}, {name = "D"}, {name = "E", done = true}}}
assert(L:Progress(many).text == "1/5 – fehlt noch 4", L:Progress(many).text)
assert(L:Progress(d.byID[62382]).text == "34/549 Orte entdeckt")
assert(L:Progress(d.byID[62054]) == nil, "ohne Teilziele: kein Fortschritt")
ONE.Alts.List = function() return {} end
assert(L:Progress(d.byID[61499]).share == 0, "keine Figur der Klasse")
ONE.Alts.List = function() return {{name = "Grommash", c = {class = "WARRIOR", level = 22}}, {name = "Zaubi", c = {class = "MAGE", level = 31}}} end

-- 3) Als Naechstes: die drei naechsten (Alchemie 138/150, Krieger 22/25, Magier 31/45)
local nxt = L:Next()
assert(#nxt == 3 and nxt[1].c.id == 62012 and nxt[2].c.id == 61499 and nxt[3].c.id == 61995, nxt[1].c.id .. " " .. nxt[2].c.id .. " " .. nxt[3].c.id)

-- 4) Baeume: Vorteile mit Rang, „Unbekannt“ nur gezaehlt, Punkte der Figur
local t = L:Trees()
assert(#t.trees == 3 and t.trees[1].name == "Abenteuer" and #t.trees[1].perks == 2 and t.trees[1].hidden == 1)
assert(t.trees[1].perks[1].name == "Gut ausgeruht" and t.trees[1].perks[1].rank == 1 and t.trees[1].perks[1].max == 5)
assert(t.trees[3].name == "Einfallsreichtum" and t.trees[3].hidden == 2)
assert(t.points.spent == 1 and t.points.free == 0)
assert(L.PerkText(t.trees[1].perks[1].entry, 1) == "Text 11881 Rang 1")

-- 5) Inhalt des Reiters: Stand, Als Naechstes, Herausforderungen mit Gruppenkoepfen, Baum-Karten
local st = L:Stand()
assert(st.done == 1 and st.total == 12 and st.spent == 1 and st.free == 0)
local nr = L:NextRows()
assert(#nr == 3 and nr[1].text == "Alchimiegeselle" and nr[1].right == "138/150" and nr[1].tip[1] == "Alchimiegeselle")
local rows = L:ChallengeRows()
local texts = {}
for _, r in ipairs(rows) do texts[#texts + 1] = (r.head and "# " or "") .. r.text .. "|" .. tostring(r.right) end
local body = table.concat(texts, "\n")
assert(body:find("# Klassen|1/6", 1, true) and body:find("# Dungeons|0/1", 1, true), body)
assert(body:find("Magier  1/3|Zaubi ist Stufe 31 von 45", 1, true), body)
assert(body:find("Novize: Dungeonerforscher|2/4", 1, true))
assert(rows[1].head and not rows[1].tip, "Kopf ohne Tooltip")
local cards = L:TreeCards()
assert(#cards == 3 and cards[1].title == "ABENTEUER" and cards[1].spent == 1 and cards[1].hidden == 1)
assert(cards[1].perks[1].text == "Gut ausgeruht" and cards[1].perks[1].right == "1/5" and cards[1].perks[1].done)
assert(cards[1].perks[2].tip[2] == "Text 11882 Rang 1", "Beschreibung auch bei Rang 0 (Rang 1 zeigen)")
assert(cards[3].title == "EINFALLSREICHTUM" and cards[3].hidden == 2)
-- Entdecker: Klick fuehrt zur Ansicht Erkunden (Nutzer 09.12.2026: Erkunden steht in Klassisch)
local explorer
for _, r in ipairs(rows) do if r.text == "Entdecker" then explorer = r end end
assert(explorer and explorer.view == "explore" and explorer.tip[#explorer.tip] == "Klick: fehlende Orte zeigen")
for _, r in ipairs(rows) do assert(not r.view or r == explorer, "nur Entdecker springt") end
local saveNav = ONE.ns.nav ONE.ns.nav = nil
for _, r in ipairs(L:ChallengeRows()) do assert(not r.view, "ohne Navi-Modul kein Sprung") end
ONE.ns.nav = saveNav

-- 6) Hinweise: freier Punkt einmal, neuer Punkt mit Namen, fremde Erfolge still, Schalter aus = still
L:CheckFree()
assert(#printed == 0, "nichts frei")
free = 1
L:CheckFree()
assert(#printed == 1 and printed[1]:find("1 Legacy-Punkt frei", 1, true), printed[1])
L:CheckFree() assert(#printed == 1, "nicht wiederholen")
ACH[61500][2] = true
free = 2
L:OnEarned(61500)
assert(printed[2] == "Neuer Legacy-Punkt: Erfahren: Krieger!" and printed[3]:find("2 Legacy-Punkte frei", 1, true), printed[2])
assert(L:Data().done == 2, "neu eingelesen")
L:OnEarned(62053) assert(#printed == 3, "kein Legacy-Erfolg")
ONE.FeatureOn = function(_, id) return id ~= "core.legacyHint" end
free = 3
L:OnEarned(61501) L:CheckFree()
assert(#printed == 3, "Schalter aus")
ONE.FeatureOn = nil

-- 6b) Gilde: Stand teilen (Bitmaske ueber L.IDS), empfangen, in Zeilen und Tooltips zeigen
local S = L.Share
local hex = S.Encode({[684] = true, [61501] = true})
assert(hex:sub(1, 1) == "9" and #hex == math.ceil(#L.IDS / 4), hex)
local back = S.Decode(hex) assert(back[684] and back[61501] and not back[61499])
assert(S.Decode("zz") == nil and S.Decode("") == nil and S.Decode(nil) == nil)
time = function() return 1000000 end
UnitName = function() return "Ich" end
S:Receive("ONELG1", "S|" .. S.Encode({[61499] = true}), "GUILD", "Thrall-Forever")
S:Receive("ONELG1", "S|" .. S.Encode({}), "GUILD", "Jaina")
S:Receive("ONELG1", "S|xyz", "GUILD", "Boese")
S:Receive("ONELG1", "S|" .. S.Encode({[61499] = true}), "GUILD", "Ich-Forever")
S:Receive("ANDERS", "S|1", "GUILD", "Fremd")
local peers = S.Peers()
assert(#peers == 2 and peers[1].name == "Jaina" and peers[2].name == "Thrall", "nur gueltige, ohne mich")
local seen
for _, r in ipairs(L:ChallengeRows()) do
    if r.text and r.text:find("Krieger") and r.guild then seen = r end
end
assert(seen and seen.guild:match("^%d/2$"), "Spalte Gilde")
local tipText = table.concat(seen.tip, "\n")
assert(tipText:find("Gilde", 1, true), tipText)
-- veraltet (30 Tage) faellt heraus
time = function() return 1000000 + 31 * 86400 end
assert(#S.Peers() == 0, "alte Staende weg")
-- Schalter aus: nichts annehmen, nichts senden
ONE.db.legacyShare = false
S:Receive("ONELG1", "S|1", "GUILD", "Thrall")
assert(#S.Peers() == 0 and S:SendMine() == false)
ONE.db.legacyShare = nil

-- 7) ohne Kategorien: erster Satz; ohne Erfolgs-Funktionen: kein Fehler
GetCategoryList = nil
d = L:Scan()
assert(d.byID[61499] and not d.byID[63969])
GetAchievementInfo = nil
assert(L:Scan() == nil and L:Stand() == nil and #L:ChallengeRows() == 0)
print("OK test_klassisch_229")
