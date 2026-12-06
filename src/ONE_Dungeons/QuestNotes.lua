-- Guild Trip Dungeons: Hinweise der Dungeon-Questdaten (Forever Dungeon Quests, englisch) auf Deutsch
-- (Nutzer 30.11.2026: "waere auf deutsch besser"). Schluessel = Originaltext aus QuestData.lua.
--   de = deutscher Text, en = bereinigter englischer Text (nur wo das Original Programmierer-Notizen enthaelt),
--   false = gar nicht anzeigen (Notiz fuer Programmierer, oder durch die Questdatenbank ueberholt).
-- Quest- und NPC-Namen bleiben englisch in „…“, weil der deutsche Spielname nicht immer bekannt ist.
local _, dungeons = ...

dungeons.QuestNotes = {
    ["5-step in-dungeon/Undercity chain; step order after the first two is best-effort (Wowhead's chain-order data doesn't fully disambiguate steps 3-4)."] =
        {de = "Kette aus 5 Quests im Dungeon und in Unterstadt.", en = "Chain of 5 quests in the dungeon and in Undercity."},
    ["A second claimed starter, To Kill With Purpose, could not be confirmed as linking into this chain -- may be an independent breadcrumb."] = false,
    ["Blacksmiths only. Complete Lorax's Tale first. Rewards Plans: Demon Forged Breastplate."] =
        {de = "Nur für Schmiede. Vorher „Lorax's Tale“ abschließen. Belohnung: Pläne: Dämonengeschmiedete Brustplatte."},
    ["Blood Tinged Skies, Carrion Grubbage, and Demon Dogs are all required, in any order."] =
        {de = "„Blood Tinged Skies“, „Carrion Grubbage“ und „Demon Dogs“ sind alle nötig, Reihenfolge egal."},
    ["Breadcrumb: Mayara Brightwing in Stormwind Keep for easy XP."] =
        {de = "Hinführung: Mayara Brightwing in der Burg von Sturmwind – leichte EP."},
    ["Breadcrumb: Vivian Lagrave and the Darkstone Tablet in Undercity for easy XP."] =
        {de = "Hinführung: Vivian Lagrave und die Dunkelsteintafel in Unterstadt – leichte EP."},
    ["Breadcrumb: Vivian Lagrave in Undercity for easy XP."] =
        {de = "Hinführung: Vivian Lagrave in Unterstadt – leichte EP."},
    ["Breadcrumb: Yuka Screwspigot in Steamwheedle Port for easy XP."] =
        {de = "Hinführung: Yuka Screwspigot in Dampfdruckpier – leichte EP."},
    ["Can only be picked up after completing a Tribute Run."] =
        {de = "Erst nach einem Tributlauf (Düsterbruch Nord) annehmbar."},
    ["Cannot be completed during a Tribute Run unless a party member already has the Gordok Shackle Key. One of the two IDs is the repeatable variant."] =
        {de = "Während eines Tributlaufs nur abschließbar, wenn jemand in der Gruppe schon den Fesselschlüssel der Gordok hat. Es gibt eine wiederholbare Fassung.",
         en = "Cannot be completed during a Tribute Run unless a party member already has the Gordok Shackle Key. There is a repeatable version."},
    ["Chain of 11 starting with Divine Retribution (only the last 2 local steps are ID-tracked below)."] =
        {de = "Kette aus 11 Quests, beginnt mit „Divine Retribution“.", en = "Chain of 11 quests, starting with Divine Retribution."},
    ["Complete A Reliquary of Purity from the same NPC and explore all of Dire Maul first."] =
        {de = "Vorher „A Reliquary of Purity“ beim selben NPC abschließen und ganz Düsterbruch erkunden."},
    ["Complete Badlands Reagent Run first."] = {de = "Vorher „Badlands Reagent Run“ abschließen."},
    ["Complete Doctor Theolen Krastinov, the Butcher first."] = {de = "Vorher „Doctor Theolen Krastinov, the Butcher“ abschließen."},
    ["Complete Gnogaine first."] = {de = "Vorher „Gnogaine“ abschließen."},
    ["Complete KILL ON SIGHT: Dark Iron Dwarves first."] = {de = "Vorher „KILL ON SIGHT: Dark Iron Dwarves“ abschließen."},
    ["Complete Krastinov's Bag of Horrors first; keep item #13544."] =
        {de = "Vorher „Krastinov's Bag of Horrors“ abschließen; den Gegenstand (Nr. 13544) behalten."},
    ["Complete Legends of Maraudon first."] = {de = "Vorher „Legends of Maraudon“ abschließen."},
    ["Complete Lonebrow's Journal first."] = {de = "Vorher „Lonebrow's Journal“ abschließen."},
    ["Complete Overmaster Pyron first."] = {de = "Vorher „Overmaster Pyron“ abschließen."},
    ["Complete Screecher Spirits first."] = {de = "Vorher „Screecher Spirits“ abschließen."},
    ["Complete The Archivist to be eligible."] = {de = "Erst nach „The Archivist“ annehmbar."},
    ["Complete The Flesh Does Not Lie first."] = {de = "Vorher „The Flesh Does Not Lie“ abschließen."},
    ["Complete The Lost Dwarves first."] = {de = "Vorher „The Lost Dwarves“ abschließen."},
    ["Complete The Medallion of Faith first."] = {de = "Vorher „The Medallion of Faith“ abschließen."},
    ["Complete The Restless Souls (Undead side) first."] = {de = "Vorher „The Restless Souls“ (Untoten-Seite) abschließen."},
    ["Distinct chain from Zapper Fuel despite the similar breadcrumb name."] =
        {de = "Eigene Kette – nicht mit „Zapper Fuel“ verwechseln, auch wenn der Name ähnlich ist."},
    ["Drop-only."] = {de = "Beginnt nur mit einem Gegenstand, der fällt."},
    ["Egg Freezing (the last prereq step) is not a second starting point."] = false,
    ["Eligibility for Libram of Protection/Rapidity/Focus."] =
        {de = "Voraussetzung für die Libramme des Schutzes, der Schnelligkeit und des Fokus."},
    ["Entire party should complete before picking up the next quest."] =
        {de = "Die ganze Gruppe sollte sie abschließen, bevor jemand die nächste Quest annimmt."},
    ["Escort Kernobee."] = {de = "Begleitquest: Kernobee eskortieren."},
    ["Escort quest."] = {de = "Begleitquest."},
    ["Escort quest. Entire party must finish Scourge of the Downs first or they won't get credit."] =
        {de = "Begleitquest. Die ganze Gruppe muss vorher „Scourge of the Downs“ abschließen, sonst zählt es nicht."},
    ["Includes a long escort (Grark Lorkrub)."] = {de = "Mit langer Begleitung (Grark Lorkrub)."},
    ["Leads to Bijou's Belongings inside LBRS."] = {de = "Führt zu „Bijou's Belongings“ in der Unteren Blackrockspitze."},
    ["Mage only."] = {de = "Nur für Magier."},
    ["May be dead due to Alliance kill quest; 30 minute spawn timer."] =
        {de = "Kann tot sein (Allianz hat eine Quest, ihn zu töten); taucht nach 30 Minuten wieder auf."},
    ["May be dead due to Horde kill quest; 30 minute spawn timer."] =
        {de = "Kann tot sein (Horde hat eine Quest, ihn zu töten); taucht nach 30 Minuten wieder auf."},
    ["Must have item #13544 equipped to see Marduke."] =
        {de = "Gegenstand Nr. 13544 muss angelegt sein, sonst ist Marduke nicht sichtbar."},
    ["Must pick up Rig Wars first."] = {de = "Vorher „Rig Wars“ annehmen."},
    ["NPC only visible while you are dead."] = {de = "Der Questgeber ist nur sichtbar, solange du tot bist."},
    ["Needs the Mallet of Zul'Farrak (drop from Qiaga the Keeper, Hinterlands)."] =
        {de = "Braucht den Schlägel von Zul'Farrak (fällt bei Qiaga der Hüterin im Hinterland)."},
    ["Only spawns after skinning (300) The Beast with Pip Quickwit."] =
        {de = "Erscheint erst, wenn „Die Bestie“ gehäutet wurde (Kürschnerei 300) – mit Pip Quickwit."},
    ["Opens after Disharmony of Flame."] = {de = "Annehmbar nach „Disharmony of Flame“."},
    ["Paladin only."] = {de = "Nur für Paladine."},
    ["Paladin only. Starts the Tome of Valor quest chain; start point varies by race."] =
        {de = "Nur für Paladine. Beginnt die Kette „Tome of Valor“; der Start hängt vom Volk ab."},
    ["Prerequisite for the Razorfen Downs quest of the same name."] =
        {de = "Voraussetzung für die gleichnamige Quest in den Hügeln von Razorfen."},
    ["Prerequisite for the Scarlet Monastery quest Hearts of Zeal."] =
        {de = "Voraussetzung für die Quest „Hearts of Zeal“ im Scharlachroten Kloster."},
    ["Prerequisite to Blackfathom Villainy."] = {de = "Voraussetzung für „Blackfathom Villainy“."},
    ["Prerequisite to pick up The Stockade Riots."] = {de = "Voraussetzung für „The Stockade Riots“."},
    ["Prerequisite to pick up Underground Map from Dark Iron Map."] =
        {de = "Voraussetzung, um aus der Karte der Dunkeleisenzwerge die Untergrundkarte zu bekommen."},
    ["Prerequisite: complete Raptor Horns from same NPC first."] =
        {de = "Vorher „Raptor Horns“ beim selben NPC abschließen."},
    ["Quest items are next to Mizzyrix."] = {de = "Die Questgegenstände liegen neben Mizzyrix."},
    ["Rare drop, or looted from A Dusty Tome. Not BoP; used to craft a BoP tanking sword (item #18348)."] =
        {de = "Seltene Beute oder aus „Ein verstaubter Foliant“. Nicht seelengebunden; für ein seelengebundenes Tank-Schwert (Nr. 18348)."},
    ["Renamed from Classic's \"The Great Ezra Grimm\" in Forever -- same quest, same giver."] =
        {de = "Hieß in Classic „The Great Ezra Grimm“ – gleiche Quest, gleicher Questgeber.",
         en = "Called \"The Great Ezra Grimm\" in Classic – same quest, same giver."},
    ["Repeatable for Argent Dawn rep. Complete Plagued Hatchlings first."] =
        {de = "Wiederholbar für Ruf bei der Argentumdämmerung. Vorher „Plagued Hatchlings“ abschließen."},
    ["Requires An Unholy Alliance from Razorfen Kraul first."] = {de = "Vorher „An Unholy Alliance“ aus dem Kral von Razorfen."},
    ["Requires General Drakkisath's Command first."] = {de = "Vorher „General Drakkisath's Command“."},
    ["Requires Going, Going, Guano! (Razorfen Kraul) first."] = {de = "Vorher „Going, Going, Guano!“ (Kral von Razorfen)."},
    ["Requires In Search of Thaelrid."] = {de = "Braucht „In Search of Thaelrid“."},
    ["Requires The Dark Iron War."] = {de = "Braucht „The Dark Iron War“."},
    ["Requires one Tribute Run, then a second after killing Prince Tortheldrin and looting the Gauntlet of Gordok Might."] =
        {de = "Braucht einen Tributlauf, dann einen zweiten, nachdem Prinz Tortheldrin besiegt und der Stulpenhandschuh der Gordokmacht geplündert ist."},
    ["Requires the Extra-Dimensional Ghost Revealer to see the quest NPC. One step (Return to Deliana for Alliance / Return to Mokvar for Horde) is faction-specific and omitted below -- Just Compensation implies it."] =
        {de = "Ohne den Extradimensionalen Geisterdetektor ist der Questgeber nicht sichtbar. Dazwischen ein Schritt je Fraktion (Deliana bzw. Mokvar).",
         en = "Requires the Extra-Dimensional Ghost Revealer to see the quest NPC. One step in between depends on your faction (Deliana or Mokvar)."},
    ["Shaman only."] = {de = "Nur für Schamanen."},
    ["Shares its first 3 prerequisite steps with For The Horde!."] = {de = "Die ersten 3 Vorquests gehören auch zu „For The Horde!“."},
    ["Shares this chain with Into the Depths."] = {de = "Gleiche Kette wie „Into the Depths“."},
    ["Shares this chain with Secret of the Circle."] = {de = "Gleiche Kette wie „Secret of the Circle“."},
    ["Starts Return of the Ring."] = {de = "Beginnt „Return of the Ring“."},
    ["Starts from a low-drop-rate Damp Note."] = {de = "Beginnt mit einer feuchten Notiz, die selten fällt."},
    ["Step on the blue rune at end of cave to spawn Haleh."] = {de = "Auf die blaue Rune am Ende der Höhle treten, dann erscheint Haleh."},
    ["Stormers and Rumblers and Poisoned Water are both required, in any order."] =
        {de = "„Stormers and Rumblers“ und „Poisoned Water“ sind beide nötig, Reihenfolge egal."},
    ["Summons Baron Aquanis when Fathom Core is picked up; needed for next quest."] =
        {de = "Beim Aufheben des Tiefenkerns erscheint Baron Aquanis; nötig für die nächste Quest."},
    ["The Barrens Oases is an alternate, skippable entry point into this chain (Tonga hands out either it or The Forgotten Pools, not both) -- omitted below since requiring it shows a permanent false Missing for players who started via The Forgotten Pools instead."] =
        {de = "Tonga gibt entweder „The Barrens Oases“ oder „The Forgotten Pools“ – beides führt in diese Kette.",
         en = "Tonga gives either The Barrens Oases or The Forgotten Pools – both lead into this chain."},
    ["The game hands out one of several interchangeable quest IDs for this action; id is a list, not a single ID (see Core.lua)."] = false,
    ["Undead cannot pick up this quest."] = {de = "Untote können diese Quest nicht annehmen."},
    ["Warlock only."] = {de = "Nur für Hexenmeister."},
    -- Schluessel-Hinweise der Dungeons (keyNote, Detailseite seit 06.12.2026); Gegenstandsnamen wie in den
    -- deutschen Questtiteln der Questdatenbank
    ["At least one player must have the Workshop Key to open the back door (Lockpicking 150 also works)."] =
        {de = "Jemand in der Gruppe braucht den Werkstattschlüssel für die Hintertür (oder ein Schurke öffnet das Schloss, ab Fertigkeit 150)."},
    ["At least one player must have The Scarlet Key to open both the Armory and Cathedral wings (Lockpicking 175 also works)."] =
        {de = "Jemand in der Gruppe braucht den Scharlachroten Schlüssel für Waffenkammer und Kathedrale (oder ein Schurke öffnet das Schloss, ab Fertigkeit 175)."},
    ["At least one player must have the Mallet of Zul'Farrak to summon Gahz'rilla, the end boss."] =
        {de = "Jemand in der Gruppe braucht den Schlaghammer von Zul'Farrak, um den Endboss Gahz'rilla zu rufen."},
    ["At least one player must have the Scepter of Celebras to open the portal to Earth Song Falls (skips the orange/purple sides)."] =
        {de = "Jemand in der Gruppe braucht das Szepter von Celebras für das Portal nach innen (spart die orange und die lila Seite)."},
    ["At least one player must have Yeh'kinya's Scroll to summon the Avatar of Hakkar. Also hosts a per-class Sunken Temple class quest."] =
        {de = "Jemand in der Gruppe braucht Yeh'kinyas Rolle, um den Avatar von Hakkar zu rufen. Dazu gibt es hier für jede Klasse eine Klassenquest."},
    ["At least one player must have the Shadowforge Key to open the Shadowforge Doors (Lockpicking 280 also works)."] =
        {de = "Jemand in der Gruppe braucht den Schlüssel zur Schattenschmiede für deren Tore (oder ein Schurke öffnet das Schloss, ab Fertigkeit 280)."},
    ["At least one player must have the Crescent Key to open the West and North wings of Dire Maul (Lockpicking 300 also works)."] =
        {de = "Jemand in der Gruppe braucht den Mondsichelschlüssel für Düsterbruch West und Nord (oder ein Schurke öffnet das Schloss, ab Fertigkeit 300)."},
    ["At least one player must have the Skeleton Key to open the front door in Caer Darrow."] =
        {de = "Jemand in der Gruppe braucht den Skelettschlüssel für die Eingangstür in Caer Darrow."},
    ["At least one player needs The Scarlet Key (Live Side, Scarlet Hold) and the Key to the City (side entrance to Undead side); Lockpicking 275 also works for both."] =
        {de = "Jemand in der Gruppe braucht den Scharlachroten Schlüssel (Haupttor, Scharlachrote Festung) und den Schlüssel zur Stadt (Dienstbotentor). Ein Schurke ab Fertigkeit 275 öffnet beide Schlösser."},
    ["At least one player must have item #12344 to enter Upper Blackrock Spire."] =
        {de = "Jemand in der Gruppe braucht das Siegel des Aufstiegs, um in die Obere Blackrockspitze zu kommen.",
         en = "At least one player must have the Seal of Ascension to enter Upper Blackrock Spire."},
}

-- Text fuer die Anzeige (nil = nichts zeigen)
function dungeons.QuestNote(text, lang)
    if type(text) ~= "string" or text == "" then return nil end
    local e = dungeons.QuestNotes[text]
    if e == false then return nil end
    if type(e) == "table" then
        if lang == "de" then return e.de end
        return e.en or text
    end
    return text
end
