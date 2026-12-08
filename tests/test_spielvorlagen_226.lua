-- Spielmeldungen ueber die Vorlagen des Spiels (Verbesserung 4, Nutzer 08.12.2026): ein Baustein (ONE.GameText)
-- statt drei leicht verschiedener Kopien und fester deutscher/englischer Texte. Geprueft auch mit einer
-- nachgestellten weiteren Sprache (Franzoesisch), wo Platzhalter umgestellt sind.
local root = arg[1] or "src"
local ONE = {db = {}}
_G.ProjectONE = ONE
assert(loadfile(root .. "/ONE_Core/SelfTest.lua"))("ONE_Core", ONE)
assert(loadfile(root .. "/ONE_Core/GameText.lua"))("ONE_Core", ONE)
local GT = ONE.GameText
-- Grundformen
assert(GT.MatchFormat("%s erhält Beute: %s.", "Holger erhält Beute: [Schwert].") == "Holger")
assert(select(2, GT.MatchFormat("%s erhält Beute: %s.", "Holger erhält Beute: [Schwert].")) == "[Schwert]")
assert(GT.MatchFormat("%s erhält Beute: %s.", "Holger erhält Beute: [Schwert]") == nil, "Punkt gehoert dazu")
local a, b, c = GT.MatchFormat("%s erhält Beute: %sx%d.", "Ich erhält Beute: [Leinen]x4.")
assert(a == "Ich" and b == "[Leinen]" and c == "4")
-- Sonderzeichen im Text, %% und Breite/Nachkommastellen
assert(GT.MatchFormat("(%.1f Schaden pro Sekunde)", "(12,5 Schaden pro Sekunde)") == "12,5")
assert(GT.MatchFormat("100%% sicher: %s [x]", "100% sicher: ja [x]") == "ja")
assert(GT.MatchFormat("Stufe %5d!", "Stufe 7!") == "7")
-- umgestellte Platzhalter: Ergebnis in Argument-Reihenfolge
local n, r = GT.MatchFormat("Auf %2$d gestiegen: %1$s.", "Auf 33 gestiegen: Äxte.")
assert(n == "Äxte" and r == "33", tostring(n))
-- kaputte Vorlage / falsche Typen: nil statt Fehler
assert(GT.MatchFormat("%q", "x") == nil and GT.MatchFormat(nil, "x") == nil and GT.MatchFormat("%s", nil) == nil)
assert(GT.Match("GIBT_ES_NICHT", "x") == nil)
-- Vorlagen sind dem Selbsttest gemeldet
local have = {}
for _, m in ipairs(ONE.SelfTest.MESSAGES) do have[m] = true end
for _, m in ipairs(GT.USED) do assert(have[m], m) end

-- Weitere Spielsprache (nachgestellt): Wuerfeln, Beute, Fertigkeit, Ausruestung
LOOT_ROLL_GREED = "Cupidité choisie par %s pour : %s"
LOOT_ROLL_NEED = "Besoin choisi par %s pour : %s"
assert(GT.IsRoll("Cupidité choisie par Holger pour : [Épée]") == true)
assert(GT.IsRoll("Holger reçoit le butin : [Épée].") == false, "keine Wuerfelzeile")
LOOT_ROLL_GREED, LOOT_ROLL_NEED = nil, nil
assert(GT.IsRoll("irgendwas") == nil, "Spiel kennt keine Vorlage")
SKILL_RANK_UP = "Votre compétence en %s est maintenant de %d."
ONE.T = nil
local S = {}
-- Skills braucht viel Umgebung; nur die Leseroutine pruefen
assert(loadfile(root .. "/ONE_Core/Skills.lua"))("ONE_Core", ONE)
local name, rank = ONE.Skills.ParseRankUp("Votre compétence en Haches est maintenant de 41.")
assert(name == "Haches" and rank == 41, tostring(name))
SKILL_RANK_UP = nil
-- Ausruestung (Tooltip-Zeilen) in der weiteren Sprache
SPELL_STAT1_NAME, SPELL_STAT3_NAME, SPELL_STAT4_NAME = "Force", "Endurance", "Intelligence"
ARMOR_TEMPLATE, DPS_TEMPLATE = "Armure : %s", "(%.1f dégâts par seconde)"
ENCHANTED_TOOLTIP_LINE, ITEM_SPELL_TRIGGER_ONEQUIP = "Enchanté : %s", "Équipé :"
local c = {}
assert(loadfile(root .. "/ONE_Classes/Gear.lua"))("ONE_Classes", c)
local st, ench = c.Gear.StatsFromLines({{leftText = "+7 Force"}, {leftText = "+5 Endurance"}, {leftText = "Armure : 120"},
    {leftText = "(8,4 dégâts par seconde)"}, {leftText = "Enchanté : +3 Intelligence"},
    {leftText = "Équipé : Augmente les dégâts des sorts de 12 by up to 12."}})
assert(st.str == 7 and st.sta == 5 and st.armor == 120 and st.dps == 8.4, "Werte in weiterer Sprache")
assert(st.int == 3 and ench.int == 3, "Verzauberung nach Vorlage")
-- Deutsch ohne Vorlagen geht weiter (Rueckfall)
SPELL_STAT1_NAME, ARMOR_TEMPLATE, DPS_TEMPLATE, ENCHANTED_TOOLTIP_LINE, ITEM_SPELL_TRIGGER_ONEQUIP = nil, nil, nil, nil, nil
st = c.Gear.StatsFromLines({{leftText = "+7 Stärke"}, {leftText = "120 Rüstung"}})
assert(st.str == 7 and st.armor == 120)
-- keine eigenen Kopien des Musterbaus mehr (alles ueber GameText)
for _, f in ipairs({"ONE_Chat/LootWindow.lua", "ONE_Dungeons/Recap.lua", "ONE_Core/Skills.lua", "ONE_Chat/Chat.lua", "ONE_Crafting/Finder.lua"}) do
    local h = io.open(root .. "/" .. f) local txt = h:read("*a") h:close()
    assert(not txt:find('"(.+)")', 1, true), "eigener Musterbau in " .. f)
end
print("Spielvorlagen: ok")
