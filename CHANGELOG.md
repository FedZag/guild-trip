# Guild Trip – Changelogs für CurseForge

Regel von CurseForge: **Englisch zuerst**, Deutsch darunter. Je Datei den passenden Abschnitt im Markdown-Modus einfügen.

---

## 1.0.8 (in Arbeit, noch nicht hochgeladen)

```
## 1.0.8

**English**
- Data update: quest data from QuestieDB (Forever) as of 15 December – warlock quest levels, quest chains, quest item sources and the objectives of "The State of the Mines" corrected, reputation rewards updated, "Wisdom of the Guardians" with objectives, Dalaran crater quests now listed under Alterac; herb and ore spots refreshed.
- Guide arrow: path network rebuilt from Shortest Path Forever (12 December) – slightly shorter routes and better paths in cities.
- Quest guide: no longer sends you to the capital-city cloth donations (repeatable reputation turn-ins). If no fitting quest is left anywhere (Alliance around level 59), it now sends you to a high-level zone to grind to the next level instead of showing an empty box.
- Guild: new page Guild › Bank rights (or /trip bankrights) – all ranks and all guild bank tabs in one table: who may see, deposit and take out how many stacks per day, plus gold per day and repairs. The guild master sees every rank (after opening the guild bank once), everyone else sees their own rank. Read only – changes stay in the Blizzard guild window.
- Dungeons: "Bosses & loot" now also for the five newest Forever dungeons (The Drowned City, Krol'dok Stronghold, Alcaz Prison, Blackmaw Hold, The Shaper's Terrace), plus updated loot for the other four – from Dungeon Codex 2.0.0 by Baxter × DLDVLPR, with his permission.
- Gear on your way: item data updated from Polestar 0.5.0 (14 December) – now also knows the loot of the five newest Forever dungeons.
- Classes: raid builds for all 27 specs checked again now that the raid is open – no longer marked "provisional". Updated: Arms warrior (Unbridled Wrath for boss fights), Shadow priest (Silence and Inner Focus), Enhancement shaman (Tidal Focus) and Restoration druid (deep Restoration with Nature's Focus, as Wild Growth got much stronger).

**Deutsch**
- Daten-Update: Questdaten aus QuestieDB (Forever) vom 15. Dezember – Stufen der Hexenmeister-Quests, Questketten, Fundorte von Quest-Gegenständen und die Ziele von „The State of the Mines“ korrigiert, Ruf-Belohnungen aktualisiert, „Wisdom of the Guardians“ mit Zielen, Quests am Dalaran-Krater jetzt unter Alterac; Kräuter- und Erz-Fundstellen aufgefrischt.
- Navi-Pfeil: Wegenetz neu aus Shortest Path Forever (12. Dezember) – etwas kürzere Wege und bessere Laufwege in Städten.
- Quest-Führung: schickt nicht mehr zu den Stoff-Spenden in den Hauptstädten (wiederholbare Ruf-Abgaben). Gibt es nirgends mehr eine passende Quest (Allianz um Stufe 59), geht es zum Monster hauen bis zur nächsten Stufe in ein hohes Gebiet, statt dass der Kasten leer bleibt.
- Gilde: neue Seite Gilde › Bankrechte (oder /trip bankrechte) – alle Ränge und alle Fächer der Gildenbank in einer Tabelle: wer sehen, einlagern und wie viele Stapel pro Tag herausnehmen darf, dazu Gold pro Tag und Reparieren. Der Gildenmeister sieht alle Ränge (nachdem er die Gildenbank einmal geöffnet hat), alle anderen ihren eigenen Rang. Nur zum Ansehen – geändert wird weiter im Blizzard-Gildenfenster.
- Dungeons: „Bosse & Beute“ jetzt auch für die fünf neuesten Forever-Dungeons (Versunkene Stadt, Feste Krol'dok, Gefängnis von Alcaz, Schwarzschlundfeste, Terrasse des Formers), dazu aktualisierte Beute bei den anderen vier – aus Dungeon Codex 2.0.0 von Baxter × DLDVLPR, mit seiner Erlaubnis.
- Ausrüstung auf deinem Weg: Gegenstandsdaten aus Polestar 0.5.0 (14. Dezember) – kennt jetzt auch die Beute der fünf neuesten Forever-Dungeons.
- Klassen: Raid-Skillungen aller 27 Ausrichtungen nach der Raid-Öffnung neu geprüft – nicht mehr „vorläufig“. Angepasst: Waffen-Krieger (Ungezügelter Zorn für Bosskämpfe), Schatten-Priester (Stille und Innerer Fokus), Verstärkungs-Schamane (Gezeitenfokus) und Wiederherstellungs-Druide (tief in Wiederherstellung mit Naturfokus, weil Wildwuchs deutlich stärker wurde).
```

## 1.0.7 (hochgeladen 09.12.2026, Datei 10164840, Release-Typ: release)

```
## 1.0.7

**English**
- Graphics for your computer: if your settings already fit, Guild Trip now says so in a window (with your graphics card and measured frames per second) instead of only a chat line.
- Graphics for your computer: while Guild Trip measures (5 seconds), a window with a countdown now shows – with a Cancel button.
- New: "Was it Guild Trip?" – `/trip bug` now starts with a clear answer: whether Guild Trip had an error since loading, and which other add-ons had errors (by name).
- New: no more red error windows from Guild Trip. Its errors quietly go into `/trip bug`, one chat line tells you; if a part keeps failing, Guild Trip suggests switching off just that part. Testers can turn the error window back on (Options › General).
- New: Options › General › "Parts of Guild Trip" – switch off single parts (guild, dungeons, professions, class, levelling, navi, chat) instead of removing the whole add-on.
- `/trip leistung` starts with one plain sentence: does Guild Trip use noticeable CPU – and which add-on uses the most right now.
- New welcome window on first install (instead of the "new in this version" list): what Guild Trip is, what it shares with your guild, a question about sharing your position and a big "Open the guide" button. `/trip willkommen` shows it any time. On the very first login there is no daily overview yet – updates stay exactly as before.
- Sharing with your guild (quests, recipes, dungeon progress, vendor finds, milestones, Legacy) is now on for new characters. Characters you already played keep their settings; your position is only shared if you say yes; spell data for the developer stays off.
- The welcome window and the guide show how many players in your guild use Guild Trip.
- New: whoever resurrects you gets a /thank emote – whether you accept yourself or automatically. Switch: Options › Class › "Thank for resurrection".
- Data update: levelling gear from the Forever item data of 9 December – 257 new items and 530 with updated values (Forever changed several items).
- Guild Trip question windows (graphics, set up bars, abandon quest, share recipes …) now always open in front of the Guild Trip window instead of behind it.

**Deutsch**
- Grafik für deinen Rechner: Passen deine Einstellungen schon, sagt Guild Trip das jetzt in einem Fenster (mit Grafikkarte und gemessenen Bildern pro Sekunde) statt nur mit einer Chat-Zeile.
- Grafik für deinen Rechner: Während Guild Trip misst (5 Sekunden), zeigt jetzt ein Fenster einen Countdown – mit Knopf „Abbrechen“.
- Neu: „War das Guild Trip?“ – `/trip bug` beginnt mit einer klaren Antwort: ob seit dem Laden ein Fehler aus Guild Trip kam und welche anderen Addons Fehler hatten (mit Namen).
- Neu: keine roten Fehlerfenster mehr aus Guild Trip. Seine Fehler landen still in `/trip bug`, eine Chatzeile sagt Bescheid; macht ein Teil immer wieder Fehler, schlägt Guild Trip vor, nur diesen Teil abzuschalten. Tester können das Fehlerfenster wieder einschalten (Optionen › Allgemein).
- Neu: Optionen › Allgemein › „Teile von Guild Trip“ – einzelne Teile (Gilde, Dungeons, Berufe, Klasse, Leveln, Navi, Chat) abschalten, statt das ganze Addon zu entfernen.
- `/trip leistung` beginnt mit einem Satz in Klartext: Rechnet Guild Trip spürbar – und welches Addon rechnet gerade am meisten?
- Neues Willkommensfenster bei der Erstinstallation (statt der Liste „Neu in dieser Version“): was Guild Trip ist, was es mit deiner Gilde teilt, Frage nach dem Teilen der Position und ein großer Knopf „Leitfaden öffnen“. `/trip willkommen` zeigt es jederzeit. Beim allerersten Einloggen gibt es noch keinen Tagesüberblick – bei Updates bleibt alles wie bisher.
- Teilen mit der Gilde (Quests, Rezepte, Dungeon-Fortschritt, Händler-Funde, Meilensteine, Klassisch) ist für neue Figuren jetzt an. Bereits gespielte Figuren behalten ihre Einstellungen; die Position wird nur nach deinem Ja geteilt; Zauberdaten für den Entwickler bleiben aus.
- Willkommensfenster und Leitfaden zeigen, wie viele Spieler aus deiner Gilde Guild Trip nutzen.
- Neu: Wer dich wiederbelebt, bekommt ein „/danke“ – egal ob du selbst annimmst oder automatisch. Schalter: Optionen › Klasse › „Für Wiederbelebung bedanken“.
- Daten-Update: Leveling-Ausrüstung aus den Forever-Gegenstandsdaten vom 9. Dezember – 257 neue Gegenstände und 530 mit geänderten Werten (Forever hat einige Gegenstände angepasst).
- Rückfrage-Fenster von Guild Trip (Grafik, Leisten einrichten, Quest abbrechen, Rezepte teilen …) öffnen sich jetzt immer vor dem Guild-Trip-Fenster statt dahinter.
```

## 1.0.6 (hochgeladen 09.12.2026, Datei 10161847, Release-Typ: release)

```
## 1.0.6

**English**
- Data update: quest data from QuestieDB (Forever) as of 9 December – 293 new quests, 723 updated (218 with new objective locations), trainers, vendors, quest rewards and dungeon entrances refreshed. Flight masters: Nighthaven (Moonglade) added, Mount Hyjal flight points now know their zone. Innkeeper positions refreshed.
- Fix: the quest guide could keep flying back and forth between two zones when one quest's objective lay in two zones (e.g. "A Noble Brew" in Duskwood and the Wetlands) – it now stays with the spot in the current zone.
- Fix: the quest guide sometimes moved on to the next zone although a quest there was still open – quests whose item can also drop from chests elsewhere (e.g. "Caught!" in the Searing Gorge) now count for the zone where their objectives really are.

**Deutsch**
- Daten-Update: Questdaten aus QuestieDB (Forever) vom 9. Dezember – 293 neue Quests, 723 aktualisiert (218 mit neuen Zielorten), Lehrer, Händler, Quest-Belohnungen und Dungeon-Eingänge aufgefrischt. Flugmeister: Nachthafen (Mondlichtung) neu, die Flugpunkte am Hyjal kennen jetzt ihr Gebiet. Gastwirt-Positionen aufgefrischt.
- Behoben: Die Quest-Führung konnte endlos zwischen zwei Gebieten hin und her fliegen, wenn das Ziel einer Quest in zwei Gebieten lag (z. B. „A Noble Brew“ in Dämmerwald und im Sumpfland) – sie bleibt jetzt bei der Stelle im aktuellen Gebiet.
- Behoben: Die Quest-Führung zog manchmal ins nächste Gebiet weiter, obwohl dort noch eine Quest offen war – Quests, deren Gegenstand auch aus Truhen anderswo kommt (z. B. „Caught!“ in der Sengenden Schlucht), zählen jetzt für das Gebiet, in dem ihre Ziele wirklich liegen.
```

## 1.0.5 (hochgeladen 09.12.2026, Datei 10157965, Release-Typ: release)


```
## 1.0.5

**English**
- New: Legacy › Explore shows which places you're still missing for the "Explore Azeroth" achievement (all 43 zones, earns a Legacy Point) – for this zone, this continent or as an overview of all zones, with the Navi arrow to each place. Discovering a place prints your zone progress in chat; a zone's world map shows the missing places as a gold ring with a star – click starts the Navi (switches: Options › Navi › Explore).
- New: Navi › Gathering shows where to find herbs and ore (about 26,000 spots from QuestieDB, Forever version): pick herbs or ore and a sort – without your own choice Guild Trip takes the best sort your profession can already gather. One row per zone with the number of spots and the distance to the nearest; the green arrow leads there. Optional gathering round (after each spot the arrow points to the next) and spots of your chosen sort on the world map (switches: Options › Navi › Gathering). You always gather yourself.
- Gathering helps level your profession: sorts are coloured like in the game (orange = sure skill-up, yellow = usually, green = rarely, grey = none, red = skill too low). Without your own choice Guild Trip suggests the sort with a sure skill-up and the most spots ("Suggestion for skill-ups").
- Legacy for the guild: a "Guild" column shows how many guild members with Guild Trip already completed a challenge, the tooltip names who has it and who doesn't – handy for finding companions for dungeons and raids. Only which challenges are done is sent; switch: Options › Sharing › "Share Legacy progress".
- Minimap button: the right-click menu is tidied up and only shows Guide, Report a bug and Options. Guild, guild map, chat, skills and Legacy are in the main window, on their own keys or via /trip.
- New tab "Legacy" (hourglass in the sidebar; also /trip legacy, own key, home page tile): your earned Legacy Points and what this character has spent, the three challenges you're closest to (from your characters' levels, profession skill, dungeons and exploring), all 65 challenges by group, the places still missing for "Explore Azeroth", and your three trees with ranks – view only, Guild Trip never spends points. A chat line when you earn a point or have one unspent (switch in Options › General).
- New key bindings: Esc › Options › Key Bindings › AddOns › Guild Trip now has keys for the main window, quest box on/off, chat, guild map, skills, call for help and report a bug – all under one heading. Guild Trip sets no keys itself; keys you already set for chat and call for help are kept.
- Fix: with the Guild Trip chat replacing the WoW chat, Guild Trip only takes the keys that open the chat in WoW (Enter, / or whatever you set there) – keys like Num Enter stay yours.

**Deutsch**
- Neu: Klassisch › Erkunden zeigt, welche Orte dir für den Erfolg „Azeroth entdecken“ noch fehlen (alle 43 Gebiete, bringt einen Legacy-Punkt) – für dieses Gebiet, diesen Kontinent oder als Übersicht aller Gebiete, mit dem Navi-Pfeil zu jedem Ort. Entdeckst du einen Ort, steht dein Stand im Gebiet im Chat; auf der Weltkarte eines Gebiets stehen die fehlenden Orte als Goldring mit Stern – Klick startet das Navi (Schalter: Optionen › Navi › Erkunden).
- Neu: Navi › Sammeln zeigt, wo es Kräuter und Erze gibt (rund 26.000 Fundstellen aus QuestieDB, Forever-Fassung): Kräuter oder Erze und eine Sorte wählen – ohne eigene Wahl nimmt Guild Trip die beste Sorte, die dein Beruf schon schafft. Je Gebiet eine Zeile mit Zahl der Fundstellen und Entfernung zur nächsten, der grüne Pfeil führt hin. Auf Wunsch Sammelrunde (nach jeder Fundstelle zeigt der Pfeil zur nächsten) und Fundstellen der gewählten Sorte auf der Weltkarte (Schalter: Optionen › Navi › Sammeln). Einsammeln tust du immer selbst.
- Sammeln hilft beim Leveln des Berufs: Sorten sind wie im Spiel gefärbt (orange = sicherer Punkt, gelb = meist, grün = selten, grau = keiner, rot = Fertigkeit zu niedrig). Ohne eigene Wahl schlägt Guild Trip die Sorte mit sicherem Punkt und den meisten Fundstellen vor („Vorschlag zum Punkten“).
- Klassisch für die Gilde: Spalte „Gilde“ zeigt, wie viele Gildenmitglieder mit Guild Trip eine Herausforderung schon geschafft haben, der Tooltip nennt, wer sie hat und wer noch nicht – praktisch, um Mitstreiter für Dungeons und Schlachtzüge zu finden. Gesendet wird nur, welche erledigt sind; Schalter: Optionen › Teilen › „Klassisch-Fortschritt teilen“.
- Minimap-Knopf: das Rechtsklick-Menü ist aufgeräumt und zeigt nur noch Leitfaden, Fehler melden und Optionen. Gilde, Gildenkarte, Chat, Fertigkeiten und Klassisch erreichst du über die Zentrale, die eigenen Tasten oder /trip.
- Neuer Reiter „Klassisch“ (Sanduhr in der Symbolleiste; auch /trip klassisch, eigene Taste, Kachel auf der Startseite): deine verdienten Legacy-Punkte und was diese Figur ausgegeben hat, die drei Herausforderungen, denen du am nächsten bist (aus Stufen deiner Figuren, Berufen, Dungeons und Erkunden), alle 65 Herausforderungen nach Gruppen, die für „Azeroth entdecken“ noch fehlenden Orte und deine drei Bäume mit Rängen – nur zum Nachsehen, Guild Trip gibt nie Punkte aus. Eine Chatzeile, wenn du einen Punkt verdienst oder einen frei hast (Schalter in Optionen › Allgemein).
- Neue Tastenbelegungen: Unter Esc › Optionen › Tastaturbelegung › AddOns › Guild Trip gibt es jetzt Tasten für die Zentrale, Quest-Kasten ein/aus, Chat, Gildenkarte, Fertigkeiten, Hilferuf und Fehler melden – alle unter einer Überschrift. Guild Trip legt selbst keine Taste fest; schon vergebene Tasten für Chat und Hilferuf bleiben erhalten.
- Behoben: Ersetzt der Guild-Trip-Chat den WoW-Chat, übernimmt Guild Trip nur noch die Tasten, die in WoW den Chat öffnen (Enter, / oder was du dort eingestellt hast) – Tasten wie Num-Enter bleiben deine.
```

## 1.0.4 (hochgeladen 08.12.2026, Datei 10126255, Release-Typ: release)

```
## 1.0.4

**English**
- New: Guild Trip tells you when there is a newer version. When you log in, it quietly compares its version number with guild members (only the number is sent). If someone has a newer one, a chat line tells you once where to get it, and the minimap button shows it until you update. Can be switched off in Options › General.
- Every release is now also available as a direct download without CurseForge: github.com/FedZag/guild-trip/releases/latest (file GuildTrip.zip, always the newest version).
- New: self-check after game updates. The first time you log in after a WoW Forever patch, Guild Trip checks whether all game functions it needs are still there. If a patch removed one, a chat line names the affected part (e.g. quest guide, navigation) once, and /trip bug lists the details.
- Game messages (skill-ups, loot, rolls, guild message of the day, item tooltips) are now read through the game's own text templates instead of fixed German/English texts – more reliable, and the groundwork for more languages.
- Reporting bugs is easier: /trip bug (also "Report a bug" in the minimap button's right-click menu) now has buttons for where to report – a form on our website (no account needed), CurseForge comments or GitHub. Addons can't open web pages, so the button shows the link ready to copy.
- Chat history uses less memory: Trade, System & Addons, Loot & progress and Nearby keep the last 40 lines after a reload (other tabs 100 as before), and saved history of characters you haven't played for over a week is removed.

**Deutsch**
- Neu: Guild Trip sagt dir, wenn es eine neuere Version gibt. Beim Einloggen vergleicht es leise die Versionsnummer mit Gildenmitgliedern (gesendet wird nur die Nummer). Hat jemand eine neuere, steht einmal im Chat, wo du sie bekommst, und der Minimap-Knopf zeigt es, bis du aktualisiert hast. Abschaltbar unter Optionen › Allgemein.
- Jede Version gibt es jetzt auch direkt ohne CurseForge: github.com/FedZag/guild-trip/releases/latest (Datei GuildTrip.zip, immer die neueste Version).
- Neu: Selbsttest nach Spiel-Updates. Beim ersten Einloggen nach einem WoW-Forever-Patch prüft Guild Trip, ob alle Spielfunktionen noch da sind, die es braucht. Hat ein Patch eine entfernt, nennt eine Chatzeile einmal den betroffenen Teil (z. B. Quest-Führung, Navi), /trip bug zeigt die Einzelheiten.
- Spielmeldungen (Fertigkeit gestiegen, Beute, Würfeln, Gildennachricht, Gegenstands-Tooltips) liest Guild Trip jetzt über die Textvorlagen des Spiels statt über feste deutsche/englische Texte – zuverlässiger und die Grundlage für weitere Sprachen.
- Fehler melden geht leichter: /trip bug (auch „Fehler melden“ im Rechtsklick-Menü des Minimap-Knopfs) hat jetzt Knöpfe, wohin – ein Formular auf unserer Website (ohne Konto), die Kommentare auf CurseForge oder GitHub. Addons können keine Webseiten öffnen, deshalb zeigt der Knopf den Link fertig zum Kopieren.
- Chatverlauf braucht weniger Speicher: Handel, System & Addons, Beute & Fortschritt und In der Nähe behalten nach dem Neuladen die letzten 40 Zeilen (andere Reiter wie bisher 100), und gespeicherte Verläufe von Figuren, die länger als eine Woche nicht gespielt wurden, werden entfernt.
```

---

## 1.0.3 (hochgeladen 08.12.2026, Datei 10125255, Release-Typ: release)

```
## 1.0.3

**English**
- New: escort quests. The escorted NPC gets a star above its head as soon as you click it, hover over it or see its nameplate (only if it has no marker yet; can be switched off in Options › Leveling). The quest box says whom to stay with – and if the escort fails, where to pick it up again (click abandons the quest, with a question first). Following an NPC automatically is not possible: WoW only lets you follow players, and addons may not move your character.
- Professions: before you ask someone to craft an item, Guild Trip checks whether you can actually use it – the required profession (e.g. "needs Engineering 100"), your class, armor and weapon type. If not, it asks first ("Ask anyway", e.g. for an alt or a friend). The recipe card and the item tooltip show the reason; a too-low level is only a note.
- German texts: "im Navi" instead of the wrong "in der Navi" (button on the professions page and a few tooltips).
- Glass look: the text in drop-down fields now sits in the vertical middle (it was 1–2 pixels too high).
- Professions › You are missing: more room between the vendor rows, "Guide me" button centred next to name and place.
- Leveling › Abandoned: the empty-list hint no longer overlaps the column heading.
- Navi: no more empty fields – vendors with unknown wares, flight masters and guild members without a known place now say so.
- Leveling › Plan: tidier list – one line per step with only the quest symbols and names, the quest giver in grey behind; the verbs and full details stay in the card on the right. Zone headings in Plan and Zones no longer run off the edge (minutes and "done" moved to the right column).
- Quest box: always exactly as tall as its content (no more empty strip at the bottom – dragging the edge still sets how much room it may take), a little more room at the top edge, the text inside each frame (JETZT, ALS NÄCHSTES) no longer sticks to the top of the frame, and the headings JETZT / NICHT IM PLAN now sit above their frame like ALS NÄCHSTES.
- Lists: the right column (tags like XP / UPGRADE, "in log") no longer slides past the row edge – every list keeps the same small margin on the right as on the left. Quest symbols (?, !, skull and the others) sit vertically centred (2 pixels lower) next to the text.

**Deutsch**
- Neu: Begleitquests. Der Begleiter bekommt einen Stern über den Kopf, sobald du ihn anklickst, mit der Maus darüberfährst oder seine Namensplakette siehst (nur wenn er noch kein Zeichen hat; abschaltbar unter Optionen › Leveln). Der Quest-Kasten sagt, bei wem du bleiben sollst – und wenn die Begleitung scheitert, wo du sie neu annimmst (Klick bricht die Quest ab, mit Rückfrage). Einem NPC automatisch folgen geht nicht: WoW lässt nur Spielern folgen, und Addons dürfen deine Figur nicht bewegen.
- Berufe: Bevor du jemanden um einen Gegenstand bittest, prüft Guild Trip, ob du ihn überhaupt nutzen kannst – benötigter Beruf (z. B. „braucht Ingenieurskunst 100“), Klasse, Rüstungs- und Waffenart. Wenn nicht, fragt es erst nach („Trotzdem anfragen“, z. B. für einen Twink oder Freund). Rezeptkarte und Gegenstands-Tooltip nennen den Grund; eine zu niedrige Stufe ist nur ein Hinweis.
- Deutsche Texte: „im Navi“ statt falsch „in der Navi“ (Knopf auf der Berufe-Seite und einige Tooltips).
- Glas-Aussehen: Der Text in Auswahlfeldern sitzt jetzt senkrecht mittig (war 1–2 Pixel zu hoch).
- Berufe › Fehlt dir: mehr Luft zwischen den Händler-Zeilen, „Hinführen“ mittig neben Name und Ort.
- Leveln › Abgebrochen: Der Hinweis bei leerer Liste liegt nicht mehr über der Spaltenüberschrift.
- Navi: keine leeren Felder mehr – Händler mit unbekanntem Angebot, Flugmeister und Gildenmitglieder ohne bekannten Ort sagen das jetzt.
- Leveln › Plan: aufgeräumte Liste – eine Zeile je Schritt nur mit Quest-Symbolen und -Namen, der Questgeber grau dahinter; die Verben und alle Einzelheiten stehen rechts in der Karte. Gebiets-Überschriften in Plan und Gebiete laufen nicht mehr aus dem Bild (Minuten und „erledigt“ stehen in der rechten Spalte).
- Quest-Kasten: immer genau so hoch wie sein Inhalt (kein leeres Stück mehr unten – Ziehen am Rand legt weiter fest, wie viel Platz er nehmen darf), etwas mehr Luft am oberen Rand, der Text in jedem Rahmen (JETZT, ALS NÄCHSTES) klebt nicht mehr an dessen Oberkante, und die Überschriften JETZT / NICHT IM PLAN stehen jetzt wie ALS NÄCHSTES über ihrem Rahmen.
- Listen: Die rechte Spalte (Hinweise wie EP / UPGRADE, „im Log“) rutscht nicht mehr über den Zeilenrand – jede Liste hat rechts denselben kleinen Rand wie links. Die Quest-Symbole (?, !, Totenkopf und die anderen) sitzen senkrecht mittig neben dem Text.
```

---

## 1.0.2 (hochgeladen 08.12.2026, Datei 10123703)

```
## 1.0.2

**English**
- Quest guide: fixed a Lua error in the quest box (Tracker.lua:1148) that could appear right after turning in a quest since 1.0.0.

**Deutsch**
- Quest-Führung: Lua-Fehler im Quest-Kasten (Tracker.lua:1148) behoben, der seit 1.0.0 direkt nach dem Abgeben einer Quest kommen konnte.
```

---

## 1.0.1 (hochgeladen 07.12.2026, Datei 10122956)

```
## 1.0.1

**English**
- Professions: recipes sold only during the Feast of Winter Veil (Gingerbread Cookie, Egg Nog) now show their minimap icon and popup only while the feast is on (WoW calendar, otherwise December 15 to January 2). "You are missing" always lists them, marked "only during Feast of Winter Veil" or "on now".

**Deutsch**
- Berufe: Rezepte, die es nur zum Winterhauchfest gibt (Lebkuchen, Eierpunsch), zeigen Minimap-Symbol und Hinweis-Fenster nur noch, solange das Fest läuft (laut WoW-Kalender, sonst 15.12. bis 2.1.). Unter „Fehlt dir“ stehen sie immer, mit „nur zum Winterhauchfest“ bzw. „läuft gerade“.
```

---

## 1.0.0 (gebaut 07.12.2026, Release-Typ: release)

```
## 1.0.0

**English**
- **Guild Trip 1.0 – out of alpha.** Thanks to everyone who tested and sent feedback!
- Clean-up: old code from the former fixed quest route and other unused parts removed – Guild Trip is lighter and tidier, nothing changes in play.
- Options › Leveling: "Add gear quests" removed – it has had no effect since the hub-by-hub guide. Better gear from quests is still shown as a hint in the quest box.
- Gear advice: "Chance on hit" effects of weapons now count. The damage per trigger comes from the WoW Forever game data, how often it triggers is estimated (about once per minute – the game data does not say). The tooltip names it ("on-hit effect approx. 5.4 damage per sec. – counted"); effects without damage are named but not counted.
- Hunter: Volley now has a 30 second cooldown (hotfix December 4) – noted in the Survival rotation.
- Quest guide: after turning in or accepting a quest, the quest box and the guide arrow move on to the next step right away (before, it took about 3 seconds). At a quest giver the arrow stays and keeps pointing at them until you have handed in or accepted.

**Deutsch**
- **Guild Trip 1.0 – raus aus der Alpha.** Danke an alle, die getestet und Rückmeldung gegeben haben!
- Aufgeräumt: alter Code der früheren festen Quest-Route und andere ungenutzte Teile entfernt – Guild Trip ist schlanker und übersichtlicher, im Spiel ändert sich nichts.
- Optionen › Leveln: „Ausrüstungs-Quests einbauen“ entfernt – der Schalter wirkte seit der Stützpunkt-Führung nicht mehr. Bessere Ausrüstung aus Quests zeigt der Quest-Kasten weiter als Hinweis.
- Ausrüstungs-Ratgeber: „Chance bei Treffer“-Effekte von Waffen zählen jetzt mit. Der Schaden je Auslösung stammt aus den Spieldaten von WoW Forever, wie oft er auslöst, ist geschätzt (etwa einmal pro Minute – das steht nicht in den Spieldaten). Der Tooltip nennt ihn („Treffer-Effekt ca. 5,4 Schaden pro Sek. – mitgezählt“); Effekte ohne Schaden werden genannt, aber nicht gezählt.
- Jäger: Salve hat seit dem Hotfix vom 4.12. 30 s Abklingzeit – im Überleben-Ablauf vermerkt.
- Quest-Führung: Nach dem Abgeben oder Annehmen springen Quest-Kasten und Navi-Pfeil sofort zum nächsten Schritt (vorher ca. 3 Sekunden). Am Questgeber bleibt der Pfeil stehen und zeigt weiter auf ihn, bis du abgegeben oder angenommen hast.
```

---

## 0.9.8-alpha (gebaut 07.12.2026)

```
## 0.9.8-alpha

**English**
- WoW Forever armory links: right-click any name › "View in armory", "In armory" on the guild member page, or `/trip armory` for yourself – Guild Trip shows the link to armorywowforever.com, selected for copying (add-ons cannot open web pages). Server type under Options › Guild.
- Gear advice: two weapons are no longer both called "better for you". Attack power or spell damage only against beasts, undead or demons is no longer counted in everyday comparisons, and worn and hovered items are read the same way. The tooltip still names such bonuses ("plus +48 spell damage against undead – not counted, strong in Stratholme and Scholomance"). Inside Stratholme, Scholomance and Naxxramas, bonuses against undead count in full. For druids, attack power in animal form always counts.
- Guild page: hovering an entry under "Going on in the guild" or the "Guild window" button no longer causes a Lua error. The armory link window now opens in front of the Guild Trip window.
- Shift-click links items into chat (Guild Trip chat if open, otherwise WoW chat): gear cards, "Where is it worth it?", professions, "You are missing" and dungeon loot.
- Gear: items that bind on pickup no longer suggest guild crafting or the auction house – only sources you can use yourself.
- Quest guide: no more stutter when a quest objective completes – the replanning now runs in small steps (also after clicks). `/trip leistung` now also lists frames over 150 ms.
- Quest guide: an objective that can be done in several places is now paired with a nearby quest (up to 300 yd), shown as "right at …".

**Deutsch**
- Links zum WoW-Forever-Arsenal: Rechtsklick auf einen Namen › „Im Arsenal ansehen“, „Im Arsenal“ bei den Gildenmitgliedern oder `/trip arsenal` für dich selbst – Guild Trip zeigt den Link zu armorywowforever.com markiert zum Kopieren (Addons können keine Webseiten öffnen). Server-Art unter Optionen › Gilde.
- Ausrüstungs-Ratgeber: Zwei Waffen heißen nicht mehr beide „besser für dich“. Angriffskraft oder Zauberschaden nur gegen Wildtiere, Untote oder Dämonen zählt im Alltag nicht mehr mit, und angelegte und gezeigte Gegenstände werden gleich gelesen. Der Tooltip nennt solche Werte trotzdem („dazu +48 Zauberschaden gegen Untote – nicht mitgezählt, stark in Stratholme und Scholomance“). In Stratholme, Scholomance und Naxxramas zählen Werte gegen Untote voll mit. Für Druiden zählt Angriffskraft in Tiergestalt immer.
- Gilden-Seite: Maus über einen Eintrag bei „In der Gilde los“ oder über den Knopf „Gildenfenster“ löst keinen Lua-Fehler mehr aus. Das Fenster mit dem Arsenal-Link öffnet sich jetzt vor dem Guild-Trip-Fenster statt dahinter.
- Umschalt+Klick verlinkt Gegenstände in den Chat (GT-Chat, wenn offen, sonst WoW-Chat): Ausrüstungskarten, „Wohin lohnt es sich?“, Berufe, „Fehlt dir“ und Dungeon-Beute.
- Ausrüstung: Bei beim Aufheben gebundenen Teilen schlägt Guild Trip keine Gilden-Herstellung und kein Auktionshaus mehr vor – nur Quellen, die du selbst nutzen kannst.
- Quest-Führung: kein Ruckeln mehr, wenn ein Questziel erfüllt ist – die Neuplanung läuft in kleinen Häppchen (auch nach Klicks). `/trip leistung` zeigt jetzt auch Bilder über 150 ms.
- Quest-Führung: Ein Ziel, das es an mehreren Stellen gibt, kommt gleich zu einer Quest in der Nähe (bis 300 yd), Kasten „gleich bei …“.
```

---

## 0.9.7-alpha (gebaut 07.12.2026)

```
## 0.9.7-alpha

**English**
- Guide "What Guild Trip can do": every area in a few sentences, with a search field and a "Show me" button that takes you straight to the right tab, setting or window. Minimap menu › Guide, `/trip guide` or Options › General.
- Translation check: the last German leftovers in the English version are translated (font option, daily overview, navigation and map messages, skipped-quest reasons).
- Talents: the talent your plan wants next gets a pulsing blue frame right in WoW's talent window, plus a line in its tooltip (only while a point is free; Options › Class › Talents).
- Class trainer advisor: it now recognises learnable spells in WoW Forever (it used to say "nothing new to learn"); the class page's "coming up at level …" list fills again as well.
- Button labels stay vertically centred even when a long text is set slightly smaller.
- Quest guide: quests that are ready to turn in right where you stand now come first, instead of at the end of the round.
- Quest guide: at a quest hub it now accepts every quest the game already offers you (no level limit), and does the ones that fit your level in the round; quests whose objectives span two zones belong to the zone with most of them. In our test runs: about 7 % less time and half as many trips back.
- All Guild Trip pages in one unified look: cards with the same title style, a tool row at the top and list left / details right without gaps (Leveling, Navigation, Professions, Class, Guild, Calendar, Dungeons, Options).
- Rogue builds reworked against the current WoW Forever guides: new Shank (from level 24) on all three bars, Garrote for Combat and Subtlety, Subtlety keeps its bleeds (Garrote, Rupture, Death Mark) and gets its own Gouge spot on the emergency bar. New talent plans for leveling and raid (Subtlety raid = deep Subtlety 12/8/31, Combat 16/35/0, Assassination 31/19/1), all checked point by point against the game's talent trees; separate dungeon and raid rotations for each spec.
- Rogue: weapons that fit your plan. Guild Trip sees what you wear in main and off hand. Backstab and Ambush need a main-hand dagger, Mutilate needs daggers in both hands – without them they stay on the bar but are greyed out, and the rotation bar uses Sinister Strike instead. Your talents never change because of a weapon (respeccing costs gold); instead the class page tells you which weapons suit your spec. It only warns (in orange) when a fitting weapon with more damage per second is already in your bags – otherwise you get a calm tip for later (Stats card and Weapons view).
- Warrior builds reworked against the current WoW Forever guides: the new Victory Rush (from level 20) is on every bar, Protection gets Heroic Strike and Charge on its combat bar, each spec has its own helper bar (Thunder Clap, Sunder Armor, Whirlwind or Hamstring; Mocking Blow and Challenging Shout for tanks). New talent plans for leveling (Arms 35/16/0, Fury 11/40/0, Protection 0/19/32) and raid (Arms 32/17/2, dual-wield Fury 17/34/0, Protection 4/15/32), checked against the game's talent trees; new rotations per level, dungeon and raid. Weapon advice: Arms a slow two-hander, Fury two one-handers, Protection one-hander and shield – shield abilities are greyed out without a shield.
- Hunter builds reworked against the current WoW Forever guides: Volley and Explosive Trap were missing on the combat bar, Tranquilizing Shot and Frost Trap are now on the emergency bar, Deterrence only shows once the Survival talent is learned. Beast Mastery summons the Hawk twice before each Arcane Shot; Survival switches between Aimed Shot from range and melee with Raptor Strike, Mongoose Bite, Immolation Trap and Strider Kick. New talent plans for leveling (Beast Mastery 31/16/4, Marksmanship 15/36/0, Survival 16/9/26 – using all three trees where the guides do) and raid (Beast Mastery 31/20/0, Marksmanship 7/39/5, melee Survival 16/10/25). Weapon advice: ranged hunters an agility two-hander, Survival two one-handers with a fast off-hand.
- Mage builds reworked against the current WoW Forever guides: Frost no longer takes Missile Barrage, so Arcane Missiles left the Frost bar and Ice Barrier (keep its buff up) took key 11; Ice Block, Blast Wave, Arcane Power and Pyroblast appear on the emergency bar once learned; Fire uses Arcane Blast instead of Blast Wave. New talent plans for leveling (Arcane 36/12/3, Fire 18/31/2, Frost 7/0/44 – wand talent first for Arcane and Frost) and raid (Arcane/Fire 32/16/3, deep Fire 16/32/3, Frost 18/0/33); new rotations per level, dungeon and raid.
- Warlock builds reworked against the current WoW Forever guides: Hellfire is on every combat bar (a must in dungeons); Curse of the Elements (first curse from 40), Curse of Recklessness, Bane of Doom, Drain Soul and Unending Breath sit on the emergency bar. Affliction gets Amplify Curse, Demonology opens with Searing Pain for Demonic Brand and has Soul Fire for the execute phase plus its sacrifice talents on the helper bar, Destruction fills with Incinerate from 40. New talent plans for leveling (Affliction 41/7/3, Demonology 20/31/0, Destruction 17/3/31) and raid (Affliction 35/11/5, Demonology 2/31/18, Destruction 14/4/33); new rotations per level, dungeon and raid.
- Priest builds reworked against the current WoW Forever guides: Shadow Word: Death (from 32, to finish) joins the Shadow bar, Mind Flay is never cut short; Holy gets Greater Heal and Binding Heal plus Prayer of Mending and Holy Nova as talent slots; Discipline gets Greater Heal plus Inner Focus and Power Infusion as talent slots. New talent plans for leveling (Discipline 28/18/5, Holy 19/32/0, Shadow 16/3/32 – Wand Specialization first) and raid (Holy 17/34/0, Shadow 15/3/33, Discipline); new rotations per level, dungeon and raid.
- Paladin builds reworked against the current WoW Forever guides: Judgement no longer consumes your seal in Forever (old hint fixed). Protection now holds Seal of Fury (from 10) and no longer shows Seal of Command, which only Retribution learns; Holy gets its own bar with Seal of Wisdom. Holy Strike from level 6, Voice of Truth (from 20) on the helper bar, Holy Shield needs a shield. Retribution handles Unsealed Wrath in its rotation (3 stacks: one swing with Righteousness). New talent plans for leveling (Holy 34/5/12, Protection 0/32/19, Retribution 12/8/31) and raid (Holy 31/7/13, Protection 0/35/16, Retribution 12/8/31); weapon advice (Retribution slow two-hander, Protection one-hander and shield).
- Shaman builds reworked against the current WoW Forever guides: Fire Nova is now the Forever spell that goes off around your own fire totem (from 12) and is on every bar; Lava Burst is gone (not in any current guide, not at the trainer); Magma Totem joins the bars, Windfury Totem the helper bar. Restoration no longer shows Stormstrike. Shamans cannot dual wield in Forever – Enhancement gets two-hander advice. New talent plans for leveling (Elemental 31/4/16, Enhancement 17/26/8, Restoration 0/17/34) and raid (Elemental 31/4/16, Enhancement 17/34/0, Restoration 0/17/34); new rotations per level, dungeon and raid.
- Druid builds reworked against the current WoW Forever guides: Balance casts one Wrath then two Starfires (Eclipse), Omen of Clarity is a baseline buff from 20. Cat bar follows the guide (keep Rake and Rip up, Shred on Clearcasting, otherwise Claw, Shifting Power without wasting energy); the old feral Faerie Fire is gone – the normal Faerie Fire works in forms. Bear bar: Lacerate to 5 stacks and Primal Bite on cooldown. Feral and Restoration no longer show Moonkin Form. New talent plans for leveling (Balance 38/0/13, Feral 0/34/17, Restoration 23/0/28), dungeon (Restoration healing only) and raid (Balance 35/0/16, Feral hybrid 9/32/10, Restoration 18/0/33); weapon advice for Feral (two-hander).
- Stat priority: for Warrior, Hunter, Mage and Warlock the raid stats (hit, crit) had replaced the leveling stats – these also drive the gear advice while leveling. Leveling stats are back; raid stats show under "Raid".
- Fixes from a code review: WoW's quest marker no longer replaces a map pin or Guild Trip's turn marker; Guild Chronicle ignores broken or far-future entries and colour codes from other players and retries the sync if the guild was not loaded yet; Your Journey no longer counts time while the travel journal was switched off; the auction house auto fetch also stays off after a very short visit to the Sell tab; the Skills window keeps its place when you change its size; "Show me" in the guide brings the target to the front and never closes the Skills window.
- Gear on your way (Leveling › Gear): item data updated to the current WoW Forever client – item stats and level requirements as Forever has them now (717 items changed), new quest rewards, Forever drop chances for dungeon bosses, and loot from the Forever dungeons (Halls of the Thanes, Ruins of Lordaeron, Excavation, Dalaran). Nothing that was there before got lost.
- Gear page redesigned: like the character window, one card per slot with icon, name, where to get it and a badge (+27 %, new, soon at 20); empty slots show the familiar slot icon. On the right, “Where is it worth going?” groups your upgrades by place (e.g. Deadmines – 2 pieces), one click starts the navigation. Item names load properly (no more “#12345”), nothing is cut off and nothing needs scrolling.

**Deutsch**
- Leitfaden „Was Guild Trip kann“: jeder Bereich in ein paar Sätzen, mit Suchfeld und einem Knopf „Zeig's mir“, der direkt zum richtigen Reiter, zur Einstellung oder zum Fenster springt. Minimap-Menü › Leitfaden, `/trip leitfaden` oder Optionen › Allgemein.
- Englisch-Durchsicht: die letzten deutschen Reste in der englischen Fassung sind übersetzt (Schrift-Option, Tagesüberblick, Navi- und Karten-Meldungen, Gründe für ausgelassene Quests).
- Talente: Das Talent, das laut deinem Plan als Nächstes dran ist, bekommt direkt im WoW-Talentfenster einen blauen, pulsierenden Rahmen und eine Zeile im Tooltip (nur wenn ein Punkt frei ist; Optionen › Klasse › Talente).
- Ratgeber beim Klassenlehrer: erkennt in WoW Forever jetzt lernbare Zauber (meldete vorher „nichts Neues zu lernen“); auch die Vorschau „ab Stufe …“ auf der Klasse-Seite füllt sich wieder.
- Knopftexte bleiben senkrecht mittig, auch wenn ein langer Text etwas kleiner gesetzt wird.
- Quest-Führung: Quests, die du genau dort abgeben kannst, wo du gerade stehst, kommen jetzt zuerst statt am Ende der Runde.
- Quest-Führung: Am Stützpunkt nimmt sie jetzt alle Quests an, die das Spiel dir schon gibt (keine Stufengrenze mehr), und erledigt in der Runde die, die zu deiner Stufe passen; Quests mit Zielen in zwei Gebieten gehören zum Gebiet mit den meisten Zielen. In unseren Probe-Läufen: rund 7 % weniger Zeit und halb so viele Rückwege.
- Alle Guild-Trip-Seiten in einem einheitlichen Stil: Karten mit gleichem Titel, Werkzeugzeile oben und Liste links / Einzelheiten rechts ohne Lücken (Leveln, Navi, Berufe, Klasse, Gilde, Kalender, Dungeons, Optionen).
- Schurken-Builds mit den aktuellen WoW-Forever-Guides abgeglichen: neue Fähigkeit Scharfe Klinge (ab Stufe 24) auf allen drei Leisten, Erdrosseln bei Kampf und Täuschung, Täuschung hält seine Blutungen (Erdrosseln, Blutung, Todesmal) und bekommt Solarplexus auf die Notfall-Leiste. Neue Talentpläne fürs Leveln und den Raid (Täuschung-Raid = tief Täuschung 12/8/31, Kampf 16/35/0, Meucheln 31/19/1), Punkt für Punkt gegen die Talentbäume im Spiel geprüft; eigene Dungeon- und Raid-Abläufe je Ausrichtung.
- Schurke: Waffen passend zum Plan. Guild Trip erkennt, was du in Haupt- und Nebenhand trägst. Meucheln und Hinterhalt brauchen einen Dolch in der Haupthand, Verstümmeln Dolche in beiden Händen – ohne sie bleiben sie ausgegraut auf der Leiste, und die Ablauf-Leiste nimmt stattdessen Finsterer Stoß. Deine Talente ändern sich wegen einer Waffe nie (Umskillen kostet Gold); stattdessen sagt die Klasse-Seite, welche Waffen zu deiner Ausrichtung passen. In Orange warnt sie nur, wenn eine passende Waffe mit mehr Schaden pro Sekunde schon in deiner Tasche liegt – sonst gibt es einen ruhigen Tipp für später (Karte „Werte“ und Ansicht „Bewaffnung“).
- Krieger-Builds mit den aktuellen WoW-Forever-Guides abgeglichen: die neue Fähigkeit Siegesrausch (ab Stufe 20) liegt auf jeder Leiste, Schutz bekommt Heldenhaften Stoß und Sturmangriff auf die Kampfleiste, jeder Stil hat seine eigene Hilfe-Leiste (Donnerknall, Rüstung zerreißen, Wirbelwind oder Kniesehne; für Tanks Spöttischer Schlag und Herausforderungsruf). Neue Talentpläne fürs Leveln (Waffen 35/16/0, Furor 11/40/0, Schutz 0/19/32) und den Raid (Waffen 32/17/2, Furor mit zwei Waffen 17/34/0, Schutz 4/15/32), gegen die Talentbäume im Spiel geprüft; neue Abläufe je Stufe, Dungeon und Raid. Waffen-Empfehlung: Waffen eine langsame Zweihandwaffe, Furor zwei Einhandwaffen, Schutz Einhandwaffe und Schild – Schild-Fähigkeiten sind ohne Schild ausgegraut.
- Jäger-Builds mit den aktuellen WoW-Forever-Guides abgeglichen: Salve und Sprengfalle fehlten auf der Kampfleiste, Einlullender Schuss und Frostfalle liegen jetzt auf der Notfall-Leiste, Abschreckung erscheint erst mit dem Überleben-Talent. Tierherrschaft ruft den Falken zweimal vor jedem Arkanen Schuss; Überleben wechselt zwischen Gezieltem Schuss aus der Ferne und Nahkampf mit Raptorstoß, Mungobiss, Feuerbrandfalle und Streichertritt. Neue Talentpläne fürs Leveln (Tierherrschaft 31/16/4, Treffsicherheit 15/36/0, Überleben 16/9/26 – mit Punkten in allen drei Bäumen, wo die Guides das tun) und den Raid (Tierherrschaft 31/20/0, Treffsicherheit 7/39/5, Überleben Nahkampf 16/10/25). Waffen-Empfehlung: Fernkampf-Jäger eine Zweihandwaffe mit Beweglichkeit, Überleben zwei Einhandwaffen mit schneller Nebenhand.
- Magier-Builds mit den aktuellen WoW-Forever-Guides abgeglichen: Frost nimmt keine Geschosssalve mehr, deshalb sind Arkane Geschosse von der Frost-Leiste verschwunden und Eisbarriere (Buff halten) liegt auf Taste 11; Eisblock, Druckwelle, Arkane Macht und Pyroschlag erscheinen auf der Notfall-Leiste, sobald gelernt; Feuer nutzt Arkanschlag statt Druckwelle. Neue Talentpläne fürs Leveln (Arkan 36/12/3, Feuer 18/31/2, Frost 7/0/44 – bei Arkan und Frost zuerst das Zauberstab-Talent) und den Raid (Arkan/Feuer 32/16/3, Feuer tief 16/32/3, Frost 18/0/33); neue Abläufe je Stufe, Dungeon und Raid.
- Hexenmeister-Builds mit den aktuellen WoW-Forever-Guides abgeglichen: Höllenfeuer liegt auf jeder Kampfleiste (im Dungeon Pflicht); Fluch der Elemente (ab 40 der erste Fluch), Fluch der Tollkühnheit, Bann der Verdammnis, Seelendieb und Unendlicher Atem liegen auf der Notfall-Leiste. Gebrechen bekommt Fluch verstärken, Dämonologie eröffnet mit Sengendem Schmerz fürs Dämonische Brandmal, hat Seelenfeuer für die letzte Phase und die Opfer-Talente auf der Hilfe-Leiste, Zerstörung füllt ab 40 mit Verbrennen. Neue Talentpläne fürs Leveln (Gebrechen 41/7/3, Dämonologie 20/31/0, Zerstörung 17/3/31) und den Raid (Gebrechen 35/11/5, Dämonologie 2/31/18, Zerstörung 14/4/33); neue Abläufe je Stufe, Dungeon und Raid.
- Priester-Builds mit den aktuellen WoW-Forever-Guides abgeglichen: Schattenwort: Tod (ab 32, zum Erledigen) kommt auf die Schatten-Leiste, Gedankenschinden nie früh abbrechen; Heilig bekommt Große Heilung und Verbindende Heilung, dazu Gebet der Besserung und Heilige Nova als Talent-Plätze; Disziplin bekommt Große Heilung, dazu Innerer Fokus und Seele der Macht als Talent-Plätze. Neue Talentpläne fürs Leveln (Disziplin 28/18/5, Heilig 19/32/0, Schatten 16/3/32 – Zauberstab-Spezialisierung zuerst) und den Raid (Heilig 17/34/0, Schatten 15/3/33, Disziplin); neue Abläufe je Stufe, Dungeon und Raid.
- Paladin-Builds mit den aktuellen WoW-Forever-Guides abgeglichen: In Forever verbraucht das Urteil dein Siegel nicht mehr (alter Hinweis korrigiert). Schutz hält jetzt das Siegel der Wut (ab 10) und zeigt nicht mehr Siegel des Befehls, das nur Vergeltung lernt; Heilig bekommt eine eigene Leiste mit Siegel der Weisheit. Heiliger Stoß ab Stufe 6, Stimme der Wahrheit (ab 20) auf der Hilfe-Leiste, Heiliger Schild braucht einen Schild. Vergeltung nutzt Entfesselten Zorn im Ablauf (3 Stapel: ein Schlag mit Rechtschaffenheit). Neue Talentpläne fürs Leveln (Heilig 34/5/12, Schutz 0/32/19, Vergeltung 12/8/31) und den Raid (Heilig 31/7/13, Schutz 0/35/16, Vergeltung 12/8/31); Waffen-Rat (Vergeltung langsame Zweihandwaffe, Schutz Einhandwaffe und Schild).
- Schamanen-Builds mit den aktuellen WoW-Forever-Guides abgeglichen: Feuernova ist jetzt der Forever-Zauber, der um dein eigenes Feuertotem wirkt (ab 12), und liegt auf jeder Leiste; Lavaeruption ist weg (in keinem aktuellen Guide, nicht beim Lehrer); Magmatotem kommt auf die Leisten, Windzorn-Totem auf die Hilfe-Leiste. Wiederherstellung zeigt keinen Sturmschlag mehr. Schamanen haben in Forever kein Beidhändig – Verstärkung bekommt den Rat zur Zweihandwaffe. Neue Talentpläne fürs Leveln (Elementar 31/4/16, Verstärkung 17/26/8, Wiederherstellung 0/17/34) und den Raid (Elementar 31/4/16, Verstärkung 17/34/0, Wiederherstellung 0/17/34); neue Abläufe je Stufe, Dungeon und Raid.
- Druiden-Builds mit den aktuellen WoW-Forever-Guides abgeglichen: Gleichgewicht wirkt einen Zorn, dann zwei Sternenfeuer (Finsternis), Omen der Klarsicht ist ab 20 ein Grund-Buff. Die Katzenleiste folgt dem Guide (Krallenhieb und Zerfetzen halten, Schreddern bei Freizauber, sonst Klaue, Machtverschiebung ohne Energieverlust); das alte Tier-Feenfeuer ist weg – das normale Feenfeuer geht in Gestalt. Bärenleiste: Aufschlitzen auf 5 Stapel und Biss sobald bereit. Wilder Kampf und Wiederherstellung zeigen keine Mondkingestalt mehr. Neue Talentpläne fürs Leveln (Gleichgewicht 38/0/13, Wilder Kampf 0/34/17, Wiederherstellung 23/0/28), den Dungeon (Wiederherstellung nur Heilen) und den Raid (Gleichgewicht 35/0/16, Wilder Kampf Hybrid 9/32/10, Wiederherstellung 18/0/33); Waffen-Rat für Wilder Kampf (Zweihandwaffe).
- Werte-Reihenfolge: Bei Krieger, Jäger, Magier und Hexenmeister hatten die Raid-Werte (Trefferchance, Krit) die Leveln-Werte ersetzt – die bestimmen aber auch den Ausrüstungs-Rat beim Leveln. Die Leveln-Werte sind zurück, die Raid-Werte stehen unter „Raid“.
- Korrekturen aus einer Code-Durchsicht: WoWs Questmarkierung löst keine Kartennadel und keine Abbiegungs-Markierung von Guild Trip mehr ab; die Gildenchronik ignoriert kaputte oder weit in der Zukunft liegende Einträge und Farbcodes anderer Spieler und fragt nach, wenn die Gilde beim Einloggen noch nicht geladen war; Deine Reise zählt keine Zeit mehr, in der das Reisetagebuch aus war; die Auktionshaus-Automatik bleibt auch nach einem ganz kurzen Abstecher in den Verkaufen-Reiter aus; das Fertigkeiten-Fenster bleibt beim Ändern der Größe an seinem Platz; „Zeig's mir“ im Leitfaden holt das Ziel nach vorn und klappt das Fertigkeiten-Fenster nie zu.
- Ausrüstung auf deinem Weg (Leveln › Ausrüstung): Gegenstandsdaten auf den aktuellen WoW-Forever-Stand gebracht – Werte und Mindeststufen so, wie Forever sie jetzt hat (717 Teile geändert), neue Questbelohnungen, Forever-Drop-Chancen der Dungeon-Bosse und die Beute der Forever-Dungeons (Halle der Thanen, Ruinen von Lordaeron, Ausgrabungsstätte, Dalaran). Nichts Bisheriges ist verloren gegangen.
- Ausrüstungs-Seite neu gestaltet: wie das Charakterfenster, je Platz eine Karte mit Symbol, Name, Herkunft und Schild (+27 %, neu, bald ab 20); leere Plätze zeigen das bekannte Platzsymbol. Rechts „Wohin lohnt es sich?“ bündelt deine Verbesserungen nach Ziel (z. B. Todesminen – 2 Teile), ein Klick startet das Navi. Gegenstandsnamen werden richtig geladen (kein „#12345“ mehr), nichts wird abgeschnitten, kein Scrollen.
```

---

## 0.9.6-alpha (gebaut 06.12.2026)

```
## 0.9.6-alpha

**English**
- "Your journey": a book of your whole levelling journey – your route through the zones (level on arrival, time spent there), fastest and slowest level, dungeons (first one, best time) and your numbers (quests, gold earned, deaths, play time). Opens by itself at level 60 with your class melody; any time via Levelling › Journal › "Your journey" or `/trip reise`. "Share in guild chat" posts one line – only when you click.
- Guild chronicle: a shared timeline of your guild (Guild page › Chronicle): level 10/20/…/60, dungeons with time and new best times, professions at 75/150/225/300. Only members with Guild Trip; whoever logs in later gets the missed entries from guild mates who are online. Switch: Options › Guild.
- Skills window: your skills at a glance as small tiles – professions (incl. cooking, fishing, first aid) and weapons & defence – with value, progress bar, hints ("Raise at trainer", "maxed") and a total at the bottom. Weapon skills are taken from the game's chat messages ("Your skill in Maces has increased to 45"), since Forever does not report them otherwise. A tile flashes when a value rises; a click leads to the right help (missing recipes, weapons). Minimap right-click › Skills or `/trip skills`. Can also be shown as a slim side bar of icons with a tooltip on mouseover (right-click › Display › As side bar, or `/trip skills leiste`); drag it anywhere, it snaps to the screen edges (horizontal at top/bottom).
- "While you were away": on login a small window shows what happened in the guild since your last visit and which guild trips are coming up in the next 7 days.
- Class page: points you set in WoW's own talent window show up right away (before, Guild Trip could still suggest a talent that was already full).
- Minimap button: the tooltip now says what right-click really does (opens the menu).
- Quest box tidied up: objectives in normal font with progress on the right, hints below, all in one block, neutral background instead of yellow.
- WoW's own quest marker now follows Guild Trip's quest guide, so there is only one arrow target instead of two (switch under Navigation › Quest helpers, on by default).
- Quest guide: a stop never starts at a quest that begins at an object (no more 2 km detour for "Chen's Empty Keg"); with several locations the nearest one counts.
- Auction house: the automatic price scan only starts after 8 seconds on the Buy tab and not again after you have used the Sell tab – posting stays undisturbed.
- Chat: Battle.net friends going online/offline show a readable name instead of an empty line.

**Deutsch**
- „Deine Reise“: ein Buch über deine ganze Levelreise – deine Route durch die Gebiete (Stufe bei Ankunft, Zeit dort), schnellste und langsamste Stufe, Dungeons (erster, Bestzeit) und deine Zahlen (Quests, verdientes Gold, Tode, Spielzeit). Öffnet sich bei Stufe 60 von selbst mit deiner Klassen-Melodie; jederzeit über Leveln › Tagebuch › „Deine Reise“ oder `/trip reise`. „Im Gildenchat teilen“ postet eine Zeile – nur auf Klick.
- Gildenchronik: eine gemeinsame Zeitleiste deiner Gilde (Gilde › Chronik): Stufe 10/20/…/60, Dungeons mit Zeit und neuen Bestzeiten, Berufe bei 75/150/225/300. Nur Mitglieder mit Guild Trip; wer später einloggt, bekommt Verpasstes von Gildenmitgliedern, die online sind. Schalter: Optionen › Gilde.
- Fertigkeiten-Fenster: deine Fertigkeiten auf einen Blick als kleine Kacheln – Berufe (mit Kochen, Angeln, Erste Hilfe) und Waffen & Verteidigung – mit Wert, Fortschrittsbalken, Hinweisen („Beim Lehrer erhöhen“, „voll“) und einer Summe unten. Waffen-Fertigkeiten liest Guild Trip aus den Chat-Meldungen des Spiels („Eure Fertigkeit in Streitkolben hat sich auf 45 erhöht“), weil Forever sie sonst nicht verrät. Steigt ein Wert, leuchtet die Kachel kurz auf; ein Klick führt zur passenden Hilfe (fehlende Rezepte, Waffen). Minimap-Rechtsklick › Fertigkeiten oder `/trip skills`. Wahlweise als schmale Randleiste mit Symbolen und Hinweis beim Drüberfahren (Rechtsklick › Anzeige › Als Randleiste oder `/trip skills leiste`); frei verschiebbar, rastet an den Bildschirmrändern ein (oben/unten waagerecht).
- „Während du weg warst“: Beim Einloggen zeigt ein kleines Fenster, was seit deinem letzten Besuch in der Gilde passiert ist und welche Gildenausflüge in den nächsten 7 Tagen anstehen.
- Klasse-Seite: Punkte, die du im WoW-Talentfenster setzt, erscheinen sofort (vorher konnte Guild Trip noch ein schon volles Talent vorschlagen).
- Minimap-Symbol: Der Tooltip sagt jetzt, was der Rechtsklick wirklich macht (Menü öffnen).
- Quest-Kasten aufgeräumt: Ziele in normaler Schrift mit Fortschritt rechts, Hinweise darunter, alles in einem Block, neutraler Hintergrund statt gelb.
- WoWs eigene Questmarkierung folgt jetzt der Quest-Führung von Guild Trip – nur noch ein Pfeil-Ziel statt zwei (Schalter unter Navi › Quest-Hilfen, Standard an).
- Quest-Führung: Ein Stützpunkt liegt nie mehr an einer Quest, die an einem Gegenstand beginnt (kein 2-km-Umweg mehr für „Chens leeres Fässchen“); bei mehreren Orten zählt der nächste.
- Auktionshaus: Die automatische Preisabfrage startet erst nach 8 Sekunden im Kaufen-Reiter und nach dem Verkaufen-Reiter nicht mehr – Einstellen bleibt ungestört.
- Chat: Battle.net-Freunde zeigen beim An- und Abmelden einen lesbaren Namen statt einer leeren Zeile.
```

---

## 0.9.5-alpha (gebaut 06.12.2026)

```
## 0.9.5-alpha

**English**
- Talent plans: all 54 plans (levelling and raid, all classes) checked against the current talent trees. In 13 levelling plans a talent came before its prerequisite was fully ranked (e.g. Combat Rogue Riposte, Holy Priest Prayer of Mending, Restoration Druid Wild Growth) – the order is fixed, so every suggested point can actually be spent.
- Talents: new "Confirm talents" button on the Class page. Points spent with Guild Trip that the game has not taken over yet are confirmed right there – no need to open the talent window. Automatic spending confirms by itself.
- Auction house: getting all prices no longer disturbs posting (WoW error "compare nil with number", stack could not be posted). Guild Trip never starts on the Sell tab, pauses while you post and tells you once to wait.
- Navigation: walking network rebuilt from the newest Shortest Path Forever walking maps (Forever 1.60.1.71309: caves, Dun Algaz tunnel, repaired walking areas, better road coverage). Measured on the same 200 routes: shorter detours (worst 1.31 → 1.26 × the real shortest way). Smoothing long routes now also runs in small steps (no hitch).
- Dungeons page redesigned: all dungeons as picture tiles (their loading screens), four side by side, with level, open quests and how many guild members still need them. Search and filter stay on top. A click opens a page of its own for the dungeon: every quest with its prerequisites right below (with level and quest giver), bosses & loot, recommended levels (hard / doable / fitting / easy, your level marked), preparation for your role (food, elixir, potion) with the nearest known food & drink vendor at the entrance, the entrance itself, navi, "Find group" and "Do prerequisites now". Clicking a dungeon name in chat opens its page directly.
- Options › Graphics: new button "For your computer". Guild Trip checks your graphics card, measures for 5 seconds how smoothly the game runs and suggests a graphics quality (shadows, view distance and details included, just like WoW's own slider) plus a frame rate limit (easier on laptops). Applies only after you confirm; "As before" undoes it.

**Deutsch**
- Talentpläne: alle 54 Pläne (Leveln und Raid, alle Klassen) gegen die aktuellen Talentbäume geprüft. In 13 Leveln-Plänen kam ein Talent, bevor seine Voraussetzung voll ausgebaut war (z. B. Kampf-Schurke Riposte, Heilig-Priester Gebet der Besserung, Wiederherstellungs-Druide Wildwuchs) – Reihenfolge korrigiert, jeder vorgeschlagene Punkt ist jetzt auch setzbar.
- Talente: neuer Knopf „Talente bestätigen“ auf der Klasse-Seite. Mit Guild Trip gesetzte Punkte, die das Spiel noch nicht übernommen hat, werden direkt dort bestätigt – das Talentfenster muss nicht mehr auf. Die Automatik bestätigt selbst.
- Auktionshaus: Das Holen aller Preise stört das Einstellen nicht mehr (WoW-Fehler „compare nil with number“, Stapel ließ sich nicht einstellen). Guild Trip fängt nie im Verkaufen-Reiter an, hält beim Einstellen an und sagt einmal, dass du kurz warten sollst.
- Navi: Wegenetz aus den neuesten Laufkarten von Shortest Path Forever neu gebaut (Forever 1.60.1.71309: Höhlen, Tunnel Dun Algaz, reparierte Laufflächen, bessere Straßen). Gemessen auf denselben 200 Wegen: kleinere Umwege (schlechtester 1,31 → 1,26 × kürzester echter Weg). Auch das Glätten langer Wege läuft jetzt in kleinen Stücken (kein Ruckler).
- Dungeon-Seite neu: alle Dungeons als Kacheln mit Bild (ihr Ladebildschirm), vier nebeneinander, mit Stufe, offenen Quests und wie viele aus der Gilde sie noch brauchen. Suche und Auswahl bleiben oben. Ein Klick öffnet eine eigene Seite für den Dungeon: alle Quests mit ihren Vorquests direkt darunter (mit Stufe und Questgeber), Bosse & Beute, empfohlene Stufen (schwer / machbar / passend / leicht, deine Stufe markiert), Vorbereitung für deine Rolle (Essen, Elixier, Trank) mit dem nächsten bekannten Händler für Essen & Trinken am Eingang, der Eingang selbst, Navi, „Gruppe suchen“ und „Vorquests jetzt machen“. Klick auf einen Dungeon-Namen im Chat öffnet direkt seine Seite.
- Optionen › Grafik: neuer Knopf „Für deinen Rechner“. Guild Trip schaut, welche Grafikkarte du hast, misst 5 Sekunden, wie flüssig das Spiel läuft, und schlägt eine Grafikqualität vor (samt Schatten, Sichtweite und Details, wie WoWs eigener Regler) plus eine Grenze für die Bilder pro Sekunde (schont Laptops). Erst nach deinem OK, „Wie vorher“ nimmt es zurück.
```

---

## 0.9.4-alpha (gebaut 06.12.2026)

```
## 0.9.4-alpha

**English**
- New: rotation bar – a small, movable bar showing your combat rotation as icons with their keys, matching your level, play style and situation (druids: your current form). Off by default; turn it on under Options › Class › Bars. Right-click for “show only in combat”, lock position, appearance and size.
- Classes updated for WoW Forever build 1.60.1.71309 (patch notes up to 4 Dec):
  - Balance Druid: talent plans rebuilt for the 25 Nov tree (Improved Starfire 2 ranks, Moonfury replaced by Dreamstate).
  - Frost Mage: Ice Lance moved to key 2 right after Frostbolt; Fire Blast shares its 8 s cooldown, so it is only for the levels before Ice Lance. Blink and Counterspell now on keys 7 and 8, Arcane Explosion on bar 2.
  - All Mages: Fire Ward and Frost Ward on bar 2; Ice Armor from 30, Mana Gem and faction teleports on bar 3.
- Quest box: button to use the quest item (e.g. Lazy Peons); a started quest stays on top until its goal is done.
- Reward window: usable weapon recommended before one you still have to learn; cleaner line under the name.
- Long selection lists (e.g. all people in Professions) scroll with the mouse wheel.

**Deutsch**
- Neu: Ablauf-Leiste – kleine, frei verschiebbare Leiste mit deinem Kampfablauf als Symbole samt Taste, passend zu Stufe, Spielstil und Situation (Druide: zur aktuellen Gestalt). Standardmäßig aus; einschalten unter Optionen › Klasse › Leisten. Rechtsklick: nur im Kampf zeigen, Position sperren, Aussehen und Größe.
- Klassen an WoW Forever 1.60.1.71309 angepasst (Patch-Notes bis 4.12.):
  - Gleichgewicht-Druide: Talentpläne für den neuen Baum vom 25.11. (Verb. Sternenfeuer nur 2 Ränge, Mondfuror durch Traumzustand ersetzt).
  - Frost-Magier: Eislanze auf Taste 2 direkt neben Frostblitz; Feuerschlag teilt sich die 8 s Abklingzeit und ist nur noch für die Stufen vor Eislanze. Blinzeln und Gegenzauber auf Taste 7 und 8, Arkane Explosion auf Leiste 2.
  - Alle Magier: Feuer- und Frostzauberschutz auf Leiste 2; Eisrüstung ab 30, Mana-Edelstein und Teleports der eigenen Fraktion auf Leiste 3.
- Quest-Kasten: Knopf zum Benutzen des Quest-Gegenstands (z. B. Faule Peons); eine angefangene Quest bleibt oben, bis ihr Ziel erledigt ist.
- Belohnungsfenster: sofort nutzbare Waffe vor einer, die man erst lernen muss; saubere Zeile unter dem Namen.
- Lange Auswahllisten (z. B. alle Personen bei Berufen) blättern mit dem Mausrad.
```

---

## 0.9.3-alpha (gebaut 04.12.2026)

```
## 0.9.3-alpha

**English**
- Greeting at login: a short melody of its own for your class and “Welcome back, name!” in your class colour (can be turned off under Options › Sounds, /trip begruessung to listen).
- Feedback from the game: /trip feedback sends bugs, wishes and ideas straight to the developer (in the developer's guild).
- Navi arrow: “Guild nearby” also recognises guild members by their name plate – even without Guild Trip; your own name no longer shows.
- Quest guide: hearthstone and teleport runes are recognised correctly in the new game client.
- Reward window: hints fit the parchment look again.
- Chat: quest links from Questie become real quest links; in the side bar a click on a bubble with a link opens the link directly.

**Deutsch**
- Begrüßung beim Einloggen: eine eigene, kurze Melodie zu deiner Klasse und „Willkommen zurück, Name!“ in Klassenfarbe (abschaltbar unter Optionen › Klänge, /trip begruessung zum Probehören).
- Rückmeldung aus dem Spiel: /trip feedback schickt Fehler, Wünsche und Ideen direkt an den Entwickler (in dessen Gilde).
- Navi-Pfeil: „Gilde in der Nähe“ erkennt Gildenmitglieder auch an der Namensplakette – auch ohne Guild Trip; dein eigener Name steht nicht mehr dabei.
- Quest-Führung: Ruhestein und Teleport-Runen werden im neuen Spielclient richtig erkannt.
- Belohnungsfenster: Hinweise wieder passend im Pergament-Look.
- Chat: Quest-Links aus Questie werden echte Quest-Links; in der Randleiste öffnet ein Klick auf eine Blase mit Link direkt den Link.
```

---

## 0.9.2-alpha (veröffentlicht 30.11.2026)

```
## 0.9.2-alpha

**English**
- New modern font (Noto Sans) in all Guild Trip windows – the rest of WoW is unchanged; switch back to the WoW font under Options › Display.
- Lists use the same font size in every row (long rows shortened, full text in the tooltip), more line spacing in longer texts.
- Dungeons: prerequisite quests from the quest database – full chain with giver and starting item; parts with the same name shown as “part n”.
- Dungeons: navi leads to the next open step (prerequisite giver, turn-in or dungeon); dungeon quest notes in German.
- Quest guide: “dungeon focus” – the box shows only the prerequisite and dungeon quests of one dungeon (button on the dungeon page).
- Quest guide: deselected quests no longer block planning (the box stayed empty).
- Reward window: the Guild Trip hint no longer covers the rewards.
- Chat: whispers stand out more – bubbles stay until read, pink with a letter, red count and WoW's whisper sound (can be turned off).

**Deutsch**
- Neue moderne Schrift (Noto Sans) in allen Guild-Trip-Fenstern – der Rest von WoW bleibt unverändert; zurück zur WoW-Schrift unter Optionen › Darstellung.
- Listen mit gleich großer Schrift in allen Zeilen (zu lange Zeilen gekürzt, ganzer Text im Tooltip), mehr Zeilenabstand in längeren Texten.
- Dungeons: Vorquests aus der Questdatenbank – ganze Kette mit Geber und Startgegenstand; gleichnamige Teile mit „Teil n“.
- Dungeons: Navi führt zum nächsten offenen Schritt (Vorquest-Geber, Abgabe oder Dungeon); Hinweise der Dungeon-Quests auf Deutsch.
- Quest-Führung: „Dungeon-Fokus“ – der Kasten zeigt nur Vor- und Dungeonquests eines Dungeons (Knopf auf der Dungeon-Seite).
- Quest-Führung: abgewählte Quests blockieren die Planung nicht mehr (Kasten blieb leer).
- Belohnungsfenster: der Guild-Trip-Hinweis überdeckt die Belohnungen nicht mehr.
- Chat: Flüstern auffälliger – Blasen bleiben bis gelesen, rosa mit Brief, rote Zahl und WoWs Flüsterton (abschaltbar).
```

---

## 0.9.1-alpha (veröffentlicht 29.11.2026)

```
## 0.9.1-alpha

**English**
- Quest guide: hearthstone (or teleport) followed by a flight is now planned when it is faster – before, it only counted walking after the hearthstone.
- Quest guide: walking between zones accounts for mountains and rivers (detours from the path network).
- Quest guide: turned-in quests are never suggested again, even if Forever wrongly offers them again; fixes “No next step right now” caused by that.
- Quest guide: new view “Abandoned” – abandoned quests with where to get them again, navi and search; search field for “Skipped” too.
- Professions: “Missing” – recipes you don't have yet, with vendor, loot or chest as source and navi; hint when you pass a recipe.
- Professions: click a name to see all recipes of that person; search finds names too.
- Class guide: “next trainer” shows the right level again (ranks of a spell were merged).
- Chat: lines WoW writes itself (auction house, /played, level up …) show in the Guild Trip chat too.
- Quest box: quest text in the tooltip is more reliable.

**Deutsch**
- Quest-Führung: Ruhestein (oder Teleport) und danach Fliegen wird jetzt eingeplant, wenn es schneller ist – vorher rechnete sie nach dem Ruhestein nur mit Laufen.
- Quest-Führung: Laufwege zwischen Gebieten berücksichtigen Gebirge und Flüsse (Umwege aus dem Wegenetz).
- Quest-Führung: abgegebene Quests werden nie wieder vorgeschlagen, auch wenn Forever sie fälschlich erneut anbietet; „Gerade kein nächster Schritt“ deswegen behoben.
- Quest-Führung: neue Ansicht „Abgebrochen“ – abgebrochene Quests mit Ort, wo du sie wieder bekommst, Navi und Suche; Suchfeld auch bei „Ausgelassen“.
- Berufe: „Fehlt dir“ – Rezepte, die du noch nicht hast, mit Händler, Beute oder Truhe als Quelle und Navi; Hinweis, wenn du an einem Rezept vorbeikommst.
- Berufe: Klick auf einen Namen zeigt alle Rezepte dieser Person; die Suche findet auch Namen.
- Klassen-Ratgeber: „nächster Lehrer“ zeigt wieder die richtige Stufe (Ränge eines Zaubers fielen zusammen).
- Chat: Zeilen, die WoW selbst schreibt (Auktionshaus, /played, Stufenaufstieg …), erscheinen auch im Guild-Trip-Chat.
- Quest-Kasten: Questtext im Tooltip zuverlässiger.
```

---

## 0.9.0-alpha (veröffentlicht 28.11.2026)

```
## 0.9.0-alpha

**English**
- No more freezing when accepting or turning in quests: the quest guide now calculates in small pieces over several frames.
- Navi: path search also runs in small pieces and is much faster.
- Quest reward window: under each reward whether it is better for you and what it is worth; above them a recommendation with the reason – you still choose yourself.
- Gear: weapons are compared as a pair – off-hand or one-hander against your two-hander with the best partner from your bags, two-hander against weapon plus off-hand; off-hand weapons count with half damage.
- Auction house: fetch prices with a button or automatically when opening it (if older than an hour), tooltip line, a hint at vendors about what sells for more at the auction house – sells nothing.
- Auction house prices are shared with the guild – the newest win.
- Auction house values also in the loot window, the reward window and the gear page (as a source).
- Bags full: chat names the three least valuable items – deletes nothing.
- Professions: “Worth crafting?” – tooltip and /trip herstellen compare materials with the result.
- Quest guide: with full bags the vendor is the next step; wandering quest givers with their path in the navi.
- Weapon skills: weapon masters show all weapons they teach again (e.g. daggers at Sayoc).
- /trip leistung shows computing time and memory per part of Guild Trip.
- Fixed: Lua errors on boss yells and loot in instances (secret values from Forever); font sizes in the quest box.

**Deutsch**
- Kein Einfrieren mehr beim Annehmen und Abgeben von Quests: die Quest-Führung rechnet in kleinen Stücken über mehrere Bilder.
- Navi: die Wegsuche rechnet ebenfalls in kleinen Stücken und ist deutlich schneller.
- Belohnungsfenster: unter jeder Belohnung, ob sie besser für dich ist und was sie wert ist; darüber eine Empfehlung mit Grund – wählen musst du selbst.
- Ausrüstung: Waffen werden als Paar verglichen – Nebenhand oder Einhandwaffe gegen deinen Zweihänder mit dem besten Gegenstück aus der Tasche, Zweihänder gegen Waffe und Nebenhand; Nebenhand-Waffen zählen mit halbem Schaden.
- Auktionshaus: Preise holen per Knopf oder automatisch beim Öffnen (wenn älter als eine Stunde), Zeile im Tooltip, beim Händler ein Hinweis, was im Auktionshaus mehr bringt – verkauft nichts.
- Auktionshaus-Preise werden mit der Gilde geteilt – die neuesten gewinnen.
- Auktionshaus-Werte auch im Beutefenster, im Belohnungsfenster und auf der Ausrüstungsseite (als Quelle).
- Taschen voll: der Chat nennt die drei Sachen mit dem geringsten Wert – löscht nichts.
- Berufe: „Lohnt sich das Herstellen?“ – Tooltip und /trip herstellen rechnen Zutaten gegen das Ergebnis.
- Quest-Führung: bei vollen Taschen ist der Händler der nächste Schritt; wandernde Questgeber mit Laufweg im Navi.
- Waffenkunde: Waffenmeister zeigen wieder alle Waffen, die sie lehren (z. B. Dolche bei Sayoc).
- /trip leistung zeigt Rechenzeit und Speicher je Teil von Guild Trip.
- Fehler behoben: Lua-Fehler bei Bossrufen und Beute in Instanzen (geheime Werte von Forever); Schriftgrößen im Quest-Kasten.
```

---

## 0.8.9-alpha (veröffentlicht 26.11.2026)

```
## 0.8.9-alpha

**English**
- Quest guide rebuilt: hub by hub, live by your actual level instead of a fixed route; quests up to 2 levels above your own.
- Chat: dungeon names and abbreviations (e.g. RFC, Deadmines) are colored – tooltip with level and your quests, click opens the dungeon page.
- Chat: map pins and typed coordinates are clickable and start the navi; Shift+click on the world map while typing inserts a map link.
- Chat: separator line in the group tab when joining a new group or leaving.
- Class advisor: level-by-level rotations while leveling for all classes and specs – only spells you already have at that level.
- Navi arrow: new glass style and a line below it with guild members nearby and the next trip.
- Windows: matching options right in the right-click menu (navi arrow, quest box, buffs, nearby).
- Quest box: quest name tooltip shows objective and full description.
- Chat: whispers started from Blizzard menus land in the Guild Trip chat; guild message of the day shows in the guild tab.
- Side bar: after "To WoW chat" the bar leads back again.
- Dungeons: follow-up quests no longer count as prerequisites (dungeon was wrongly locked).
- Fixed: Lua error when talking to some NPCs (secret ID from Forever).

**Deutsch**
- Quest-Führung neu: Stützpunkt für Stützpunkt, live nach deiner echten Stufe statt einer festen Route; Quests bis 2 Stufen über deiner eigenen.
- Chat: Dungeon-Namen und Abkürzungen (z. B. RFC, Todesminen) sind farbig – Tooltip mit Stufe und deinen Quests, Klick öffnet die Dungeon-Seite.
- Chat: Kartenmarkierungen und getippte Koordinaten sind klickbar und starten das Navi; Umschalt+Klick auf die Weltkarte beim Tippen fügt einen Kartenlink ein.
- Chat: Trennzeile im Gruppen-Reiter bei neuer Gruppe und beim Verlassen.
- Klassen-Ratgeber: Stufen-Abläufe beim Leveln für alle Klassen und Ausrichtungen – nur Zauber, die du auf der Stufe schon hast.
- Navi-Pfeil: neuer Glas-Stil und eine Zeile darunter mit Gilde in der Nähe und dem nächsten Ausflug.
- Fenster: die passenden Optionen direkt im Rechtsklick-Menü (Navi-Pfeil, Quest-Kasten, Buffs, In der Nähe).
- Quest-Kasten: Tooltip der Questnamen zeigt Questziel und ganze Beschreibung.
- Chat: Flüstern aus Blizzards Menüs landet im Guild-Trip-Chat; Gilden-Nachricht des Tages erscheint im Gilden-Reiter.
- Randleiste: nach „Zum WoW-Chat“ führt die Leiste wieder zurück.
- Dungeons: Folgequests zählen nicht mehr als Vorquests (Dungeon war fälschlich gesperrt).
- Fehler behoben: Lua-Fehler beim Ansprechen mancher NPCs (geheime Kennung von Forever).
```

---

## 0.8.8-alpha (veröffentlicht 25.11.2026)

```
## 0.8.8-alpha

**English**
- Quest guide: if the quests of the current round are already in your log, the round in your own zone is finished first – no detour to another zone and back.
- /trip buffcheck names the exact reason for each player why they are not in the buff list.

**Deutsch**
- Quest-Führung: Sind die Quests der laufenden Runde schon im Log, wird erst die Runde im eigenen Gebiet fertig gemacht – kein Abstecher in ein anderes Gebiet und zurück.
- /trip buffcheck nennt je Spieler den genauen Grund, warum er nicht in der Buff-Liste steht.
```

---

## 0.8.7-alpha (veröffentlicht 24.11.2026)

```
## 0.8.7-alpha

**English**
- Quest guide: Warsong reports and similar quests with objectives in a higher zone stay in your log until the route gets there – no more wrong "turn in".
- Navi arrow: title without "To" for quests.
- Chat: link tooltips with Guild Trip knowledge (items and quests), also in the WoW chat.
- Side bar: scroll back up to 100 messages with the mouse wheel, "Down" button with a counter.
- Guild invite buttons removed – Forever blocks inviting from addons.

**Deutsch**
- Quest-Führung: Warsongberichte und ähnliche Quests mit Zielen in einem höheren Gebiet bleiben im Log, bis die Route dorthin kommt – kein falsches „abgeben“ mehr.
- Navi-Pfeil: Überschrift ohne „Zu“ bei Quests.
- Chat: Link-Tooltips mit Guild-Trip-Wissen (Gegenstände und Quests), auch im WoW-Chat.
- Randleiste: per Mausrad bis 100 Nachrichten zurückblättern, Knopf „Nach unten“ mit Zähler.
- Gilden-Einladen-Knöpfe entfernt – Forever blockt das Einladen aus Addons.
```

---

## 0.8.6-alpha (veröffentlicht 24.11.2026)

```
## 0.8.6-alpha

**English**
- Quest guide: routes without full dungeon runs (pre-quests only), quests at most 5 levels below you – much less grinding.
- Quest guide: flies to the zeppelin/boat departure when that is faster; finished quests are turned in before changing zones.
- Gear: intellect and spell power count the same for casters, the line names gain and loss.
- Chat: own messages on the right in the window, emotes as bubbles, item tooltip on hover; group invite for Battle.net friends.
- Macro buttons no longer blocked after "Replace WoW chat"; the side bar crest stays while you move to it.

**Deutsch**
- Quest-Führung: Routen ohne komplette Dungeon-Läufe (nur Vorquests), Quests höchstens 5 Stufen unter dir – deutlich weniger Monsterhauen.
- Quest-Führung: Flug zur Zeppelin-/Schiff-Abfahrt, wenn er sich lohnt; fertige Quests werden vor dem Gebietswechsel abgegeben.
- Ausrüstung: Intelligenz und Zauberschaden zählen für Zauberer gleich, die Zeile nennt Gewinn und Verlust.
- Chat: eigene Nachrichten im Fenster rechts, Emotes als Blase, Gegenstands-Tooltip beim Drüberfahren; Gruppe einladen bei Battle.net-Freunden.
- Makro-Knöpfe nach „WoW-Chat ersetzen“ nicht mehr geblockt; Wappen der Randleiste bleibt beim Hinfahren stehen.
```

---

## 0.8.5-alpha (veröffentlicht 24.11.2026)

```
## 0.8.5-alpha

**English**
- Chat side bar: snaps to every screen edge (left, right, top, bottom) and into the corners; at the bottom it sits above the action bars instead of behind them. /trip leiste brings it back if it gets lost.
- Side bar: shows an outline while dragging where it will snap, icons pulse in strong red on new messages, the active conversation gets a glowing line and the others are dimmed.

**Deutsch**
- Chat-Randleiste: rastet an jedem Bildschirmrand (links, rechts, oben, unten) und in den Ecken ein; unten sitzt sie über den Aktionsleisten statt dahinter. /trip leiste holt sie zurück, falls sie verschwunden ist.
- Randleiste: zeigt beim Ziehen einen Umriss, wo sie einrastet, Symbole atmen in kräftigem Rot bei neuen Nachrichten, das aktive Gespräch bekommt einen Leuchtstrich, die anderen werden abgedunkelt.
```

---

## 0.8.4-alpha (veröffentlicht 24.11.2026)

```
## 0.8.4-alpha

**English**
- Quest guide rebuilt as a loop per zone instead of speed levelling: at each hub you accept all quests of the zone (elite and dungeon pre-quests included), do the objectives nearest first and turn everything in, then the next round. Quests that lead to another zone stay in your log until the route goes there anyway. Your hearthstone is set at the inn of each new zone.
- Elite quests show "GROUP" in the quest box. No group? One click moves the quest to the end of the round, a second click takes it out of the plan.
- Level gaps (e.g. Alliance 48–51): instead of long grinding, the route collects single quests from several zones by flight master. Much less grinding overall.
- Chat: new style "side bar" – one icon per conversation, bubbles rise and fade, icons glow on new messages, preview on hover, time in the bubbles, background down to 0 %.
- Chat: item suggestions while typing [ (German and English names), inserted as a link.
- Guild invite: Alt+click a name or the crest next to a whisper icon; macro buttons such as /ginvite are no longer blocked after using the chat.

**Deutsch**
- Quest-Führung neu als Schleife je Gebiet statt Speed-Leveling: Am Stützpunkt nimmst du alle Quests des Gebiets an (auch Elite und Dungeon-Vorquests), erledigst die Ziele der Reihe nach, gibst alles ab, dann kommt die nächste Runde. Quests, die in ein anderes Gebiet führen, bleiben im Log, bis die Route sowieso dorthin kommt. Der Ruhestein wird im Gasthaus jedes neuen Gebiets gesetzt.
- Elite-Quests zeigen „GRUPPE“ im Quest-Kasten. Keine Gruppe? Ein Klick schiebt die Quest ans Ende der Runde, ein zweiter nimmt sie aus dem Plan.
- Stufenlücken (z. B. Allianz 48–51): statt langem Monsterhauen sammelt die Route einzelne Quests aus mehreren Gebieten per Flugmeister ein. Insgesamt viel weniger Hauen.
- Chat: neuer Stil „Randleiste“ – ein Symbol je Gespräch, Blasen steigen auf und verblassen, Symbole leuchten bei neuen Nachrichten, Vorschau beim Drüberfahren, Uhrzeit in den Blasen, Hintergrund bis 0 %.
- Chat: Gegenstands-Vorschläge beim Tippen von [ (deutsche und englische Namen), eingefügt als Link.
- Gilden-Einladen: Alt+Klick auf einen Namen oder das Wappen neben einem Flüster-Symbol; Makro-Knöpfe wie /ginvite werden nach dem Chatten nicht mehr geblockt.
```

---

## 0.8.3-alpha (veröffentlicht 23.11.2026)

```
## 0.8.3-alpha

**English**
- Quest guide: fixed routes for all 46 race/class pairs in Forever (e.g. Orc Mage, Human Hunter), Skyborn follow a route of their faction. Quest objectives are placed where the monsters actually are (e.g. raptor horns in the Northern Barrens).
- Timed quests: time left shows in the quest box (red below 5 min); the route accepts them only right before you go.
- Quest box: quests in the same area are grouped under NOW with one time; two visits to the same quest giver become one step; a hint shows skipped quests whose giver is on your way; a hint when a zone has no quest data yet (e.g. Zephras).
- Navi: recalculates from your position every 3 s and takes the shorter way; footprints no longer have yellow circles at bends.
- Chat: friends list (Battle.net and WoW) with right-click menu, notes, add/remove; command list when typing /; recent inputs with arrow keys; Shift+click quests from planner, box and quest log into chat; focus returns to the game after sending.

**Deutsch**
- Quest-Führung: feste Routen für alle 46 Volk-Klasse-Paare von Forever (z. B. Orc-Magier, Mensch-Jäger), Himmelsgeborene folgen einer Route ihrer Fraktion. Questziele liegen dort, wo die Gegner wirklich stehen (z. B. Raptorhörner im Nordbrachland).
- Quests mit Zeitlimit: Restzeit im Quest-Kasten (unter 5 min rot); die Route nimmt sie erst kurz vor dem Losgehen an.
- Quest-Kasten: Quests in derselben Gegend stehen gemeinsam unter JETZT mit einer Zeit; zwei Besuche beim selben Questgeber werden ein Schritt; Hinweis auf früher ausgelassene Quests, deren Geber am Weg steht; Hinweis, wenn für ein Gebiet noch Questdaten fehlen (z. B. Zephras).
- Navi: rechnet alle 3 s von deiner Position neu und nimmt den kürzeren Weg; Fußspuren ohne gelbe Kreise an Kurven.
- Chat: Freundesliste (Battle.net und WoW) mit Rechtsklick-Menü, Notizen, Hinzufügen/Entfernen; Befehlsliste beim Tippen von /; letzte Eingaben mit Pfeiltasten; Quests per Umschalt+Klick aus Planer, Kasten und Questlog in den Chat; nach dem Senden zurück ins Spiel.
```

---

## 0.8.2-alpha (veröffentlicht 23.11.2026)

```
## 0.8.2-alpha

**English**
- Quest guide: all 40 routes were reordered as a whole – about 15 % faster to level 60, hardly any walking back and forth.
- Navi: the route now joins and leaves paths anywhere along them instead of only at fixed network points.
- Quest box: quests that are not part of the plan are listed in their own section at the bottom, one line each.
- Bags almost full: the hint now picks the vendor with the smallest detour to your next step.
- New hint when the giver of a dungeon quest (or its pre-quest) is at most 1 minute off your way. Click to navigate.

**Deutsch**
- Quest-Führung: alle 40 Routen als Ganzes neu geordnet – rund 15 % schneller bis Stufe 60, kaum noch Wege hin und zurück.
- Navi: Die Wegführung steigt jetzt mitten auf Wegen ein und aus statt nur an festen Netzpunkten.
- Quest-Kasten: Quests außerhalb des Plans stehen unten in einem eigenen Abschnitt, je Quest eine Zeile.
- Taschen fast voll: Der Hinweis wählt den Händler mit dem kleinsten Umweg zum nächsten Schritt.
- Neuer Hinweis, wenn der Geber einer Dungeon-Quest (oder ihrer Vorquest) höchstens 1 Minute neben dem Weg liegt. Klick = Navi.
```

---

## 0.8.1-alpha (veröffentlicht 23.11.2026)

```
## 0.8.1-alpha

**English**
- Fix: the flight bar now disappears by itself after landing (it stayed on screen until /reload).

**Deutsch**
- Fix: Der Flug-Balken verschwindet nach der Landung jetzt von selbst (er blieb bis zum /reload stehen).
```

---

## 0.8.0-alpha (veröffentlicht 23.11.2026)

```
## 0.8.0-alpha

**English**
- Options: a search field above all settings (results from every section), "Minimap button" as a switch under General, language at the top, all sounds together under Display › Sounds, missing explanations added. The header no longer shows the same name twice.
- Quest log (Levelling › Quest log): XP column per quest; details and tooltip show the XP and the share of your level (exact from the game, otherwise estimated with ~). Rested XP in the Levelling header.
- New: sell price in item tooltips – for stacks the whole stack, not twice at an open vendor (Options › General › Vendor).
- New: My characters (home page or /trip figuren) – level, gold, rested XP (estimated while offline) and place of all your characters, total gold; item tooltips show how many your characters have in bags and bank. Stored only on your PC.
- Navi: trainers only under Navi › Trainers, now with a search field (name, profession, weapon, place); Professions has a button that opens the right list. Coordinates at the bottom of the world map (you and the mouse), optionally on the minimap. Time left during flights – estimated at first, exact after the first landing on that route.
- New, all off by default (Options › General › Requests): decline duels and group invites from strangers (guild, friends and Battle.net friends still can), accept resurrection (not while the helper is fighting) and summons (not in combat).
- Fixes: English texts (route section, Chain Heal on the shaman bar, Shadow Protection/Shadow Ward/Divine Protection), arrow and Navi page no longer say "no route guidance", /trip help lists all commands and a mistyped command shows a hint instead of opening the window, Dungeons › first page is called "Overview".

**Deutsch**
- Optionen: Suchfeld über allen Einstellungen (Treffer aus allen Bereichen), „Knopf an der Minimap“ als Schalter unter Allgemein, Sprache ganz oben, alle Klänge unter Darstellung › Klänge, fehlende Erklärungen ergänzt. Die Kopfzeile zeigt keinen Namen mehr doppelt.
- Questlog (Leveln › Questlog): Spalte EP je Quest; Details und Tooltip zeigen die EP und den Anteil an deiner Stufe (genau vom Spiel, sonst geschätzt mit ~). Erholt-EP in der Kopfzeile von Leveln.
- Neu: Verkaufspreis im Gegenstands-Tooltip – bei Stapeln für den ganzen Stapel, am offenen Händler nicht doppelt (Optionen › Allgemein › Händler).
- Neu: Meine Figuren (Startseite oder /trip figuren) – Stufe, Gold, Erholt-EP (offline geschätzt) und Ort aller deiner Figuren, Gold gesamt; im Gegenstands-Tooltip, wie viele deine Figuren in Tasche und Bank haben. Nur auf deinem PC gespeichert.
- Navi: Lehrer nur noch unter Navi › Lehrer, jetzt mit Suchfeld (Name, Beruf, Waffe, Ort); unter Berufe ein Knopf, der die passende Liste öffnet. Koordinaten unten auf der Weltkarte (du und die Maus), wahlweise an der Minimap. Restzeit im Flug – zuerst geschätzt, nach der ersten Landung auf der Strecke genau.
- Neu, alles standardmäßig aus (Optionen › Allgemein › Anfragen): Duelle und Gruppeneinladungen von Fremden ablehnen (Gilde, Freunde und Battle.net-Freunde weiter erlaubt), Wiederbelebung annehmen (nicht, wenn der Helfer kämpft) und Beschwörung (nicht im Kampf).
- Fixes: englische Texte (Abschnitt Wegführung, Kettenheilung auf der Schamanen-Leiste, Schattenschutz/Zauberschutz/Gottesschutz), Pfeil und Navi-Seite sagen nicht mehr „keine Wegführung“, /trip hilfe nennt alle Befehle und ein vertippter Befehl zeigt einen Hinweis statt das Fenster zu öffnen, Dungeons › erste Seite heißt „Übersicht“.
```

---

## 0.7.9-alpha (veröffentlicht 22.11.2026)

```
## 0.7.9-alpha

**English**
- Navi: the path network now prefers roads and no longer takes long cross-country shortcuts – measured, about three times as much road and only a quarter of the stretches straight over mountains or ledges. To another continent it picks the zeppelin or ship by the whole trip (Barrens -> Undercity takes the zeppelin, not the ship to Booty Bay).
- Quest guide: one fixed route, the fastest; the pace choice is gone. Quests you accept yourself are built in when they pay off. Objectives spread over several areas become separate steps; the target step only counts objectives still open (e.g. on to the thunder lizards once the rest is done).
- Quest box: "Not in the plan" – click starts a detour after asking (navi to the quest, turn-in, back to the plan), right-click opens a menu. Several quests at one place grouped by quest, nothing cut off. Quest monsters only marked while an open objective (yours or your group's) still needs them.
- Gear: only items for your class and race, items that need a profession only if your skill is high enough; empty slots show in grey what comes soon.
- Chat: Guild Trip and add-on messages only under System; bubbles with even padding and no gap on the right.

**Deutsch**
- Navi: Das Wegenetz bevorzugt jetzt Straßen und kürzt nicht mehr lange querfeldein ab – gemessen etwa dreimal so viel Straße und nur noch ein Viertel der Stücke geradeaus über Berge oder Kanten. Zum anderen Kontinent wählt es Zeppelin oder Schiff nach dem ganzen Weg (Brachland -> Unterstadt nimmt den Zeppelin, nicht das Schiff nach Beutebucht).
- Quest-Führung: eine feste Route, die schnellste; die Tempo-Wahl entfällt. Selbst angenommene Quests werden eingebaut, wenn sie sich lohnen. Ziele in mehreren Gebieten werden eigene Schritte; der Ziel-Schritt richtet sich nur nach den noch offenen Zielen (z. B. weiter zu den Donnerechsen, wenn der Rest erledigt ist).
- Quest-Kasten: „Nicht im Plan“ – Klick startet nach Rückfrage einen Abstecher (Navi zur Quest, Abgabe, zurück zum Plan), Rechtsklick öffnet ein Menü. Mehrere Quests an einem Ort nach Quest gruppiert, nichts abgeschnitten. Quest-Gegner nur markiert, solange ein offenes Ziel (deins oder das deiner Gruppe) sie braucht.
- Ausrüstung: nur Gegenstände für deine Klasse und dein Volk, Gegenstände mit Berufs-Voraussetzung nur mit ausreichender Fertigkeit; leere Plätze zeigen grau, was bald kommt.
- Chat: Meldungen von Guild Trip und Addons nur unter System; Blasen mit gleichmäßigem Innenabstand und ohne Luft rechts.
```

---

## 0.7.8-alpha (veröffentlicht 22.11.2026)

```
## 0.7.8-alpha

**English**
- New: Options › Graphics – WoW's hidden graphics settings in one place: grass density and distance, camera zoom, weather, sun shafts, light, reflections, water, sharpening, texture filtering, frame rate limits. Safe limits (no crash values), presets (Beautiful, Clear view, More FPS), "WoW default" and "As before" (your own values). Optionally re-applied at every login (off by default). Only settings your client knows are shown.
- Chat: reply with a quote like in messenger apps – double-click a bubble or use the menu; the quote shows as a box in the class colour of the quoted person, click jumps to the original. Missing WoW chat messages now arrive in the Guild Trip chat (NPC talk, away replies, channel notices, achievements, loot & progress). Calmer conversation list. Links and names in bubbles react to clicks; profession links show the known recipes and "Whisper". Guild invite without "blocked" message, invite button in whisper conversations; online dot in whispers fixed.
- Requests ("Ask" for recipes and gear, member list, guild help, dungeons) open the conversation in the Guild Trip chat with the text ready.
- Gear page: clicking a row navigates to the right goal (quest chain from its first open part, dungeon entrance, trainer) and says how to get it. "Ask" button only when a guild crafter is online (offline is shown in grey). Rewards that only come from dungeons have no navigation. Quest box hint "Better for you" for good gear quests outside the route; gear quests without dungeon can be built into the fixed route (Options › Levelling, on by default).
- Quest box: objectives directly under the current quest, hints afterwards.
- Trainers: second selection for subcategories (profession, your class preselected, weapon type, riding / pet trainer / portals / smithing), zone names instead of "?", neutral trainers marked, "other" trainers translated, weapon masters show the weapons they teach; due trainings one per line.
- No more cut-off sentences: texts wrap, single lines get a little tighter and show the full text in the tooltip.
- Floating windows (buffs, nearby, navi arrow, loot, quest box): the gear only appears on mouse-over, right-click opens a menu with the settings.
- Fixes: Lua error in "Nearby"; navigation to quest givers from the gear page; search field icon no longer at the edge.

**Deutsch**
- Neu: Optionen › Grafik – die versteckten Grafik-Einstellungen von WoW an einem Ort: Grasdichte und -weite, Kamera-Zoom, Wetter, Lichtstrahlen, Licht, Spiegelungen, Wasser, Nachschärfen, Texturfilter, Bildraten-Grenzen. Sichere Grenzen (keine Absturzwerte), Vorlagen (Schön, Klare Sicht, Mehr FPS), „WoW-Standard“ und „Wie vorher“ (deine eigenen Werte). Wahlweise bei jedem Einloggen neu gesetzt (Standard aus). Es erscheint nur, was dein Spiel kennt.
- Chat: Antworten mit Zitat wie in Messenger-Apps – Doppelklick auf eine Blase oder übers Menü; das Zitat steht als Kasten in der Klassenfarbe der zitierten Person, Klick springt zum Original. Fehlende WoW-Chatmeldungen kommen jetzt im Guild-Trip-Chat an (NPC-Gespräche, Abwesend-Antworten, Kanal-Meldungen, Erfolge, Beute & Fortschritt). Ruhigere Gesprächsliste. Links und Namen in Blasen reagieren auf Klicks; Berufs-Links zeigen die bekannten Rezepte und „Anflüstern“. Gildeneinladung ohne „geblockt“-Meldung, Einlade-Knopf im Flüstergespräch; Online-Punkt im Flüstern repariert.
- Anfragen („Anfragen“ bei Rezepten und Ausrüstung, Mitgliederliste, Gildenhilfe, Dungeons) öffnen das Gespräch im Guild-Trip-Chat mit fertigem Text.
- Ausrüstung: Klick auf eine Zeile führt zum richtigen Ziel (Questreihe ab dem ersten offenen Teil, Dungeon-Eingang, Lehrer) und sagt, wie man es bekommt. Knopf „Anfragen“ nur, wenn ein Hersteller aus der Gilde online ist (offline grau). Belohnungen, die es nur in Dungeons gibt, ohne Navi. Quest-Kasten-Hinweis „Besser für dich“ für gute Ausrüstungs-Quests außerhalb der Route; Ausrüstungs-Quests ohne Dungeon lassen sich in die feste Route einbauen (Optionen › Leveln, Standard an).
- Quest-Kasten: Teilziele direkt unter der aktuellen Quest, Hinweise danach.
- Lehrer: zweite Auswahl für Unterkategorien (Beruf, eigene Klasse vorgewählt, Waffenart, Reiten / Tierausbilder / Portale / Schmiede), Ortsnamen statt „?“, neutrale Lehrer markiert, „Sonstige“ übersetzt, Waffenmeister zeigen ihre Waffen; fällige Ausbildungen je eine Zeile.
- Keine abgeschnittenen Sätze mehr: Texte brechen um, Einzeiler werden etwas enger gesetzt und zeigen den vollen Text im Tooltip.
- Schwebende Fenster (Buffs, In der Nähe, Navi-Pfeil, Beute, Quest-Kasten): Zahnrad nur beim Drüberfahren, Rechtsklick öffnet ein Menü mit den Einstellungen.
- Fixes: Lua-Fehler bei „In der Nähe“; Navi zum Questgeber von der Ausrüstungsseite; Lupe im Suchfeld nicht mehr am Rand.
```

---

## 0.7.7-alpha (veröffentlicht 22.11.2026)

```
## 0.7.7-alpha

**English**
- Chat: new button "To WoW chat" – jumps to the normal WoW chat (if Guild Trip replaces it, only for the moment); the speech bubble at the WoW chat brings you back. Can be switched off. The bubble now only shows while the Guild Trip chat is closed.
- Quest box: with several quests at the same NPC the name comes first (in quest giver colour) instead of being cut off at the end; quest names under the NPC and next to objectives use the quest name colour.

**Deutsch**
- Chat: neuer Knopf „Zum WoW-Chat“ – springt zum normalen WoW-Chat (ersetzt Guild Trip ihn, nur vorübergehend); zurück über die Sprechblase am WoW-Chat. Abschaltbar. Die Sprechblase erscheint jetzt nur, solange der Guild-Trip-Chat zu ist.
- Quest-Kasten: Bei mehreren Quests am selben NPC steht der Name vorn (in Questgeber-Farbe), statt hinten abgeschnitten; Questnamen unter dem NPC und neben Teilzielen in der Questnamen-Farbe.
```

---

## 0.7.6-alpha (veröffentlicht 22.11.2026)

```
## 0.7.6-alpha

**English**
- Quest guide follows fixed routes per race and class, calculated in advance (like a levelling guide) – in game you just follow. One zone at a time: quests accepted elsewhere wait until the zone is done. Objectives with the same monsters or close together become one step; several quests at one place get one line per objective, turn-ins at the same NPC are grouped. Quests started by an item you find are included. Trips into capital cities (lifts, rings) are counted realistically. A short detour (e.g. shopping) no longer throws the route over.
- Quest box: the gear icon opens its own look – styles (Guild Trip, WoW look, compact, minimal), freely chosen colours (e.g. quest giver names) and background (invisible, light glass, strong glass, dark, with opacity).
- Quest sounds: arrival sound depending on the kind of goal (quest giver, turn-in, objective area, service). Optional own sounds for quest accepted / objectives done / turned in (off by default).
- Chat: more colour presets (night elf, forest, frost, blood, dark), own bubble colour, text colour, bubble colour strength, reset. Shift-click a name in a whisper conversation inserts it (e.g. guild invite). Bubbles with a big emoji no longer overlap.
- Fixes: navigation footprints were missing; dungeon quests are never offered for abandoning.

**Deutsch**
- Quest-Führung folgt festen Routen je Volk und Klasse, vorab gerechnet (wie ein Leveling-Guide) – im Spiel nur noch folgen. Ein Gebiet nach dem anderen: woanders angenommene Quests warten, bis das Gebiet fertig ist. Ziele mit gleichen Gegnern oder dicht beieinander werden ein Schritt; mehrere Quests an einem Ort je Teilziel eine Zeile, Abgaben beim selben NPC zusammengefasst. Quests, die durch einen Fund starten, sind dabei. Wege in Hauptstädte (Aufzüge, Ringe) werden realistisch gerechnet. Ein kurzer Abstecher (z. B. Einkaufen) wirft die Route nicht mehr um.
- Quest-Kasten: Das Zahnrad öffnet ein eigenes Aussehen – Vorlagen (Guild Trip, WoW-Look, Kompakt, Minimal), frei wählbare Farben (z. B. Questgeber-Namen) und Hintergrund (unsichtbar, leichtes Glas, kräftiges Glas, dunkel, mit Deckkraft).
- Questklänge: Ankunftsklang je Ziel-Art (Questgeber, Abgabe, Zielgebiet, Dienst). Wahlweise eigene Klänge für Quest angenommen / Ziele erfüllt / abgegeben (Standard aus).
- Chat: mehr Farbvorlagen (Nachtelf, Wald, Frost, Blut, Dunkel), eigene Blasenfarbe, Textfarbe, Stärke der Blasenfarbe, zurücksetzen. Umschalt+Klick auf einen Namen im Flüstergespräch fügt ihn ein (z. B. Gildeneinladung). Blasen mit großem Emoji überlappen nicht mehr.
- Fixes: Fußspuren der Navi fehlten; Dungeonquests werden nie zum Abbrechen angeboten.
```

---

## 0.7.5-alpha (veröffentlicht 21.11.2026)

```
## 0.7.5-alpha

**English**
- Chat: Battle.net messages now show up – whispers from Battle.net friends (also from the desktop app) get their own conversation and you can reply right there; "friend is online", friend requests and broadcasts appear under System.
- Quest guide no longer changes its mind on the way: it only takes short things along (up to about 3 minutes), quests you accept yourself are slotted into the plan once, no hearthstone right before changing continents. Mouse over a step to see why it was taken along.

**Deutsch**
- Chat: Battle.net-Nachrichten kommen jetzt an – Flüstern von Battle.net-Freunden (auch aus der Desktop-App) bekommt ein eigenes Gespräch, antworten geht direkt dort; „Freund ist online“, Freundschaftsanfragen und Rundrufe stehen unter System.
- Quest-Führung springt unterwegs nicht mehr um: sie nimmt nur noch Kurzes mit (bis etwa 3 Minuten), selbst angenommene Quests werden einmal in den Plan eingereiht, kein Ruhestein kurz vor einem Kontinentwechsel. Mit der Maus über den Schritt steht, warum er mitgenommen wird.
```

---

## 0.7.4-alpha (veröffentlicht 21.11.2026)

```
## 0.7.4-alpha

**English**
- Chat: new messenger look (default, "Classic" still selectable): conversation list with pinned chats, guild/group/whispers/system, search across all conversations, speech bubbles, "new messages" line, drafts per conversation. Whispers show a tick when delivered and a note when the player is offline. Emojis (sent as short codes, raid markers everyone sees). Settings open right inside the chat (gear icon). Messages of other addons and of `/trip` show up in the Guild Trip chat when it replaces the WoW chat.
- Quest guide plans like a levelling route: loops around hubs instead of always the next nearest point, a fixed plan that survives /reload (re-planned only on level-up, abandoning, group or settings), finishes a zone before flying off, counts your quest log progress, looks ahead to level-ups ("kill monsters until X / Y XP", "then level X"), trainer visits, picking up flight points, using and setting your hearthstone, class travel spells (mage teleports, Astral Recall, Teleport: Moonglade, Ghost Wolf/travel form).
- Quest guide: right-click a quest in the box to drop it (asks first); "Abandoning pays off" can be clicked to abandon (asks first); dungeon quests only taken along when on your way, no dungeon steps; quests only from their minimum level; profession quests only with that profession; more realistic collection quests; recommended quest chains (sleeping bag chain from level 14, optional).
- Route: walks straight cross-country instead of always going back to the road first – but never cuts corners inside cities (walls).
- Classes: flows and tips updated to the Forever hotfixes of 6–20 November (Enhancement, Affliction, Restoration druid, Fury, Retribution). Arcane mage reworked (talents, flow, stats, tips – checked against the game data) and, as a first class, with its own flow for each level range from level 1.
- Fixes: "Share spell data" stays ticked; sell junk works again; no more empty boxes instead of symbols in the quest guide.

**Deutsch**
- Chat: neues Messenger-Aussehen (Standard, „Klassisch“ bleibt wählbar): Gesprächsliste mit Angehefteten, Gilde/Gruppe/Flüstern/System, Suche über alle Gespräche, Sprechblasen, Linie „neue Nachrichten“, Entwurf je Gespräch. Flüstern zeigt einen Haken, wenn es angekommen ist, und einen Hinweis, wenn der Spieler offline ist. Emojis (gesendet als Code wie `:daumen:`, Zielmarkierungen sieht jeder). Einstellungen direkt im Chat (Zahnrad). Meldungen anderer Addons und von `/trip` erscheinen im Guild-Trip-Chat, wenn er den WoW-Chat ersetzt.
- Quest-Führung plant wie eine Leveling-Route: Schleifen um Stützpunkte statt immer zum nächsten Punkt, fester Fahrplan, der /reload übersteht (neu geplant nur bei Stufenaufstieg, Abbruch, Gruppe oder Einstellungen), erst das Gebiet fertig, dann fliegen, rechnet mit dem Fortschritt im Questlog, sieht Stufenaufstiege voraus („Monster hauen bis X / Y EP“, „danach Stufe X“), Lehrer-Besuch, Flugpunkte abholen, Ruhestein benutzen und setzen, Reisezauber der Klassen (Magier-Teleports, Astraler Rückruf, Teleportieren: Mondlichtung, Geisterwolf/Reisegestalt).
- Quest-Führung: Rechtsklick auf eine Quest im Kasten wählt sie ab (mit Rückfrage); „Abbrechen lohnt“ per Klick (mit Rückfrage); Dungeonquests nur am Weg, keine Dungeon-Schritte; Quests erst ab Mindeststufe; Berufsquests nur mit dem Beruf; Sammelquests realistischer geschätzt; empfohlene Questreihen (Schlafsack-Reihe ab Stufe 14, freiwillig).
- Wegführung: querfeldein geradeaus statt immer erst zur Straße – in Städten aber nie abkürzen (Mauern).
- Klassen: Abläufe und Tipps nach den Forever-Hotfixes vom 6.–20. November (Verstärkung, Gebrechen, Wiederherstellung Druide, Furor, Vergeltung). Arkan-Magier neu (Talente, Ablauf, Werte, Tipps – gegen die Spieldaten geprüft) und als erste Klasse mit eigenem Ablauf je Stufenabschnitt ab Stufe 1.
- Fixes: „Zauberdaten teilen“ bleibt angehakt; Schrott verkaufen geht wieder; keine leeren Kästchen statt Symbolen mehr in der Quest-Führung.
```

---

## 0.7.3-alpha (veröffentlicht 19.11.2026)

```
## 0.7.3-alpha

**English**
- Dungeons: new "Bosses & loot" view for Hall of Thanes, Ruins of Lordaeron, Excavation Site and Dalaran – every boss with its loot, item tooltip, shift-click links it in chat. Data from "Dungeon Codex" by Baxter × DLDVLPR, used with his kind permission. All classic dungeons too (bosses, loot with drop chance, from cmangos classic-db; Forever loot changes not included yet). The five newest dungeons follow once data is available. Until then Guild Trip quietly notes which green-or-better items you loot from dungeon bosses (only on your PC) and shows them there – including items new in Forever.
- Gear and dungeon list: Hall of Thanes (entrance at Ironforge) is no longer suggested to the Horde, Ruins of Lordaeron (in front of Undercity) no longer to the Alliance – the city guards would kill you.
- Dungeon quests now show their real quest level from the quest database plus the level you can accept them from, e.g. "22 (15)" – before, mostly only the lower value was shown.
- `/trip sos <text>`: your help call now reaches the guild exactly as typed (it used to arrive in lower case). `/trip modules` opens the options.
- "Keep action bars up to date" (new ranks swapped in automatically) is now off by default – switch it on in Options › Class if you want it.
- Chat: ESC no longer closes the Guild Trip chat (in the input line it only leaves the field).
- Chat can now be dragged much narrower (from 280 wide): channel tabs sit on top (narrow: small boxes, more in a "»" menu), whispers appear as class-coloured crests on the left. The chat can have its own look (like the main window, glass, Blizzard or plain) and its own glass colours – Options › Chat › Look (after /reload).
- Quest guide: when a quest objective is an area (kill/collect "somewhere around here"), the arrow no longer leads you along roads once you are inside the area – it points to the nearest spawn spot.

**Deutsch**
- Dungeons: neue Ansicht „Bosse & Beute“ für Halle der Thanen, Ruinen von Lordaeron, Ausgrabungsstätte und Dalaran – jeder Boss mit seiner Beute, Gegenstands-Tooltip, Umschalt+Klick verlinkt im Chat. Daten aus „Dungeon Codex“ von Baxter × DLDVLPR, mit freundlicher Erlaubnis. Auch alle klassischen Dungeons (Bosse, Beute mit Dropchance, aus cmangos classic-db; Forever-Änderungen an der Beute noch nicht dabei). Die fünf neuesten Dungeons folgen, sobald es Daten gibt. Bis dahin merkt sich Guild Trip still, welche Teile ab grün du bei Dungeon-Bossen plünderst (nur bei dir), und zeigt sie dort an – auch Teile, die neu in Forever sind.
- Ausrüstung und Dungeonliste: Halle der Thanen (Eingang bei Eisenschmiede) wird der Horde nicht mehr vorgeschlagen, Ruinen von Lordaeron (vor Unterstadt) nicht mehr der Allianz – die Stadtwachen würden dich töten.
- Dungeon-Quests zeigen jetzt die echte Quest-Stufe aus der Questdatenbank und in Klammern, ab wann man sie annehmen kann, z. B. „22 (15)“ – vorher stand meist nur der niedrigere Wert da.
- `/trip sos <Text>`: Der Hilferuf kommt jetzt so bei der Gilde an, wie du ihn getippt hast (vorher alles kleingeschrieben). `/trip modules` öffnet die Optionen.
- „Leisten automatisch aktuell halten“ (neue Ränge automatisch tauschen) ist jetzt standardmäßig aus – bei Bedarf in Optionen › Klasse einschalten.
- Chat: ESC schließt den Guild-Trip-Chat nicht mehr (in der Eingabezeile verlässt ESC nur das Feld).
- Chat lässt sich jetzt viel schmaler ziehen (ab 280 breit): Reiter oben (schmal als kleine Kästchen, weitere im Menü „»“), Flüstergespräche links als Wappen in Klassenfarbe. Eigenes Aussehen nur für den Chat (wie Hauptfenster, Glas, Blizzard oder schlicht) und eigene Glas-Farben – Optionen › Chat › Aussehen (nach /reload).
- Quest-Führung: Ist ein Quest-Ziel ein Gebiet („irgendwo hier töten/sammeln“), führt der Pfeil im Gebiet nicht mehr über Wege, sondern zeigt zum nächsten Fundort.
```

---

## 0.7.2-alpha (veröffentlicht 19.11.2026)

```
## 0.7.2-alpha

**English**
- Raid talent builds for all 27 specs at level 60 (shown in the "Raid" situation, inside raids automatically). Marked provisional until raids open on 9 December – taken from foreverspec.com and checked point by point against Forever's live talent trees (1.60.1.70959).
- At level 60 Levelling › Gear becomes "Raid preparation": the best piece per slot before your first raid (from BRD, Blackrock Spire, Scholomance, Stratholme, Dire Maul, quests and crafting) and how many slots you can still improve.
- Chat keeps its history after /reload and logging in: the last 100 messages per tab and 50 per whisper conversation (at most 10, no older than 7 days), per character, only on your PC. Switch in Options › Chat.
- Less memory: the road network is stored compactly and only the continent you are on is unpacked – about 4 MB less while playing, same routes.
- Dungeons: Guild Trip quietly notes which enemies and bosses you meet in each dungeon (names in your language) – the basis for boss and loot lists of the new Forever dungeons. `/trip dungeondaten` shows what has been collected. Stays on your PC.
- Quest guide learns real quest XP: every turn-in quietly records the XP you really got; the guide then uses it instead of the estimate. `/trip epdaten` shows how many quests are measured and where the database was off. Stays on your PC.
- Road network 2: the guide arrow now also follows real paths to quest objective areas out in the wild (876 new waypoints; routes found far more often). It also compares flying with the real walking route and says how many minutes flying saves. The optional hand-off to Shortest Path Forever is gone – Guild Trip guides on its own.
- New: thank players who buff you. Guild Trip answers with a WoW emote at them – "thanks", "bows", "cheers" or "waves" – which everyone nearby sees. Several buffs from the same player get one emote; at most once per player in 15 minutes; not for your group, not in combat. On by default, switch in Options › Class.
- Main window: size only via Options › Display (percent), no more dragging at the edges (it always scaled both ways). Chat and quest guide box can still be resized by dragging.
- Glass look finished: chat, loot and bug report windows have a glass frame; checkboxes, sliders, scroll bars, input fields and drop-downs (with their own menu) are in glass style; item icons in Gear and Professions are round with a glowing ring.
- Professions: Guild Trip can quietly remember profession and recipe links posted in guild, trade or whispers – e.g. [Tailoring] or [Tailoring: Bolt of Woolen Cloth] – and shows on the Professions page who linked what ("linked in chat on …"), with "Ask" and "View" (opens their profession window). Only on your PC, kept 30 days, never sends anything. Off by default, switch in Options › Professions; `/trip berufslinks` shows what was collected.

**Deutsch**
- Raid-Skillungen für alle 27 Ausrichtungen auf Stufe 60 (in der Situation „Raid“, in Schlachtzügen automatisch). Gekennzeichnet als vorläufig bis zur Raid-Öffnung am 9. Dezember – nach foreverspec.com, Punkt für Punkt gegen die Live-Talentbäume von Forever (1.60.1.70959) geprüft.
- Ab Stufe 60 wird Leveln › Ausrüstung zur „Raid-Vorbereitung“: je Platz das Beste vor dem ersten Raid (aus Blackrocktiefen, Blackrockspitze, Scholomance, Stratholme, Düsterbruch, Quests und Herstellung) und wie viele Plätze du noch verbessern kannst.
- Der Chat behält seinen Verlauf nach /reload und Neueinloggen: die letzten 100 Nachrichten je Reiter und 50 je Flüstergespräch (höchstens 10, nicht älter als 7 Tage), je Charakter, nur auf deinem PC. Schalter unter Optionen › Chat.
- Weniger Speicher: Das Wegenetz ist kompakt gespeichert, entpackt wird nur der Kontinent, auf dem du bist – rund 4 MB weniger beim Spielen, gleiche Wege.
- Dungeons: Guild Trip merkt sich still, welche Gegner und Bosse dir in jedem Dungeon begegnen (Namen in deiner Sprache) – Grundlage für Boss- und Beutelisten der neuen Forever-Dungeons. `/trip dungeondaten` zeigt, was schon gesammelt ist. Bleibt auf deinem PC.
- Die Quest-Führung lernt echte Quest-EP: Jede Abgabe schreibt still mit, wie viele EP du wirklich bekommen hast; die Führung nimmt dann diese statt der Schätzung. `/trip epdaten` zeigt, wie viele Quests gemessen sind und wo die Datenbank daneben lag. Bleibt auf deinem PC.
- Wegenetz 2: Der Navi-Pfeil folgt jetzt auch zu Quest-Zielgebieten in der Wildnis echten Wegen (876 neue Wegpunkte; deutlich öfter ein Weg gefunden). Außerdem vergleicht er Fliegen mit dem echten Laufweg und sagt, wie viele Minuten Fliegen spart. Die Weitergabe an Shortest Path Forever entfällt – Guild Trip führt selbst.
- Neu: Bedanken für Buffs. Bufft dich jemand, antwortet Guild Trip mit einem WoW-Emote an ihn – „dankt“, „verbeugt sich“, „jubelt“ oder „winkt“ –, das alle in der Nähe sehen. Mehrere Buffs derselben Person bekommen ein Emote; höchstens einmal je Spieler in 15 Minuten; nicht für deine Gruppe, nicht im Kampf. Standardmäßig an, Schalter unter Optionen › Klasse.
- Hauptfenster: Größe nur noch über Optionen › Darstellung (Prozent), kein Ziehen an den Kanten mehr (es änderte immer beide Richtungen). Chat und Kasten der Quest-Führung lassen sich weiter ziehen.
- Glas-Aussehen fertig: Chat-, Beute- und Fehlerbericht-Fenster mit Glasrahmen; Häkchen, Regler, Scrollleisten, Eingabefelder und Auswahlfelder (mit eigenem Menü) im Glas-Stil; Gegenstandssymbole in Ausrüstung und Berufen rund mit Leuchtring.
- Berufe: Guild Trip kann sich still Berufs- und Rezept-Links aus Gilde, Handel und Flüstern merken – z. B. [Schneiderei] oder [Schneiderei: Wollstoffballen] – und zeigt auf der Berufe-Seite, wer was verlinkt hat („hat am … im Chat verlinkt“), mit „Anfragen“ und „Ansehen“ (öffnet sein Berufsfenster). Nur auf deinem PC, 30 Tage, sendet nie etwas. Standardmäßig aus, Schalter unter Optionen › Berufe; `/trip berufslinks` zeigt, was gesammelt ist.
```

---

## 0.7.1-alpha (veröffentlicht 19.11.2026)

```
## 0.7.1-alpha

**English**
- New look "Glass": a see-through, tinted window with three columns – areas on the left as round glowing icons, the sub-pages of each area in the middle (plus who of your guild is online), the content on the right. Colour sets Azeroth (gold), Glass (blue), Horde, Alliance, or your own glow and glass colour with an opacity slider (Options › Display). The Blizzard look of 0.7.0 stays selectable.
- Quest guide box redesigned: on top the area line (quests left here, estimated time, level when you leave); "Now" in large print with what to do and with whom, zone, nearby place and coordinates, distance and time; "Up next" with the next three steps. Your quest log stays on L and is no longer repeated in the box.
- Quest guide plans with flight paths and boats: travel time is the fastest of walking, flying (every flight master you know) and ship/zeppelin. If flying is faster, the plan gets its own step "Fly: A › B" with the Navi to the flight master. It only recalculates when something really changes – never in combat.
- New: Levelling › Gear. For every slot the best piece you can get at your level – from quests, dungeons and crafting – how much better it is and up to which level it lasts. Crafted gear says whether you can make it, will soon be able to, or which guild member can make it for you.
- Levelling › Journal with a profile on top: quests completed (in total and today), zones visited, today's XP, levels and money, XP per hour.
- Buff players nearby works out of combat without Ctrl+V: Guild Trip turns on friendly player nameplates itself (invisible, restored when you log out). Only players within your spell range are listed; anyone walking away turns grey. Clicking a name now buffs reliably, and the window remembers its place. New: `/trip buffcheck`.
- Main window, chat and the quest guide box can be resized at every edge and corner (the edge glows gold under the mouse).
- Home page: a calm picture and a cheeky line of the day. Dungeon pages show the real loading screen.
- Minimap: at most 3 plain "!" for the next quest givers, no more yellow objective rings.
- Sharper text: the main window snaps to whole pixels; text on light buttons no longer smudges; header text no longer runs under "Back".
- Less memory (about 2 MB less); `/trip speicher` shows how much Guild Trip uses.
- Fixed: "Levelling" tab missing for some players (old "Quests" tab instead); sub-page marker stuck on "Dungeons"; replaced WoW quest list came back after /reload; Lua error when clicking a guild event in the calendar.
- Removed: the "old book" look.

**Deutsch**
- Neues Aussehen „Glas“: durchsichtig getöntes Fenster mit drei Spalten – links die Bereiche als runde, leuchtende Symbole, in der Mitte die Unterseiten des Bereichs (dazu, wer aus der Gilde online ist), rechts der Inhalt. Farbsätze Azeroth (Gold), Glas (Blau), Horde, Allianz oder eigene Leucht- und Glasfarbe mit Deckkraft-Regler (Optionen › Darstellung). Der Blizzard-Look von 0.7.0 bleibt wählbar.
- Kasten der Quest-Führung neu: oben die Gebietszeile (Quests hier, geschätzte Zeit, Stufe beim Verlassen); „Jetzt“ groß mit was und bei wem, Gebiet, Ort in der Nähe und Koordinaten, Entfernung und Zeit; „Als Nächstes“ mit den nächsten drei Schritten. Dein Questlog bleibt auf L und steht nicht mehr doppelt im Kasten.
- Die Quest-Führung plant mit Flugrouten und Schiffen: Die Reisezeit ist das Schnellste aus Laufen, Fliegen (alle Flugmeister, die du kennst) und Schiff/Zeppelin. Ist Fliegen schneller, bekommt der Plan einen eigenen Schritt „Fliegen: A › B“ mit Navi zum Flugmeister. Neu gerechnet wird nur, wenn sich wirklich etwas ändert – nie im Kampf.
- Neu: Leveln › Ausrüstung. Für jeden Platz das Beste, was du auf deiner Stufe bekommen kannst – aus Quests, Dungeons und Herstellung –, wie viel besser es ist und bis zu welcher Stufe es hält. Bei Hergestelltem steht, ob du es kannst, bald kannst oder wer aus der Gilde es dir herstellt.
- Leveln › Tagebuch mit Steckbrief oben: erledigte Quests (insgesamt und heute), besuchte Gebiete, heutige EP, Stufen und Geld, EP pro Stunde.
- Buffen in der Nähe funktioniert außerhalb des Kampfes ohne Strg+V: Guild Trip schaltet die freundlichen Spieler-Plaketten selbst ein (unsichtbar, beim Ausloggen zurückgestellt). In der Liste stehen nur Spieler in Zauber-Reichweite; wer wegläuft, wird grau. Ein Klick auf den Namen bufft jetzt zuverlässig, und das Fenster merkt sich seinen Platz. Neu: `/trip buffcheck`.
- Hauptfenster, Chat und Kasten der Quest-Führung lassen sich an jeder Kante und Ecke ziehen (die Kante leuchtet unter der Maus golden).
- Startseite: ruhiges Bild und ein frecher Tagesspruch. Dungeon-Seiten zeigen den echten Ladebildschirm.
- Minimap: höchstens 3 schlichte „!“ für die nächsten Questgeber, keine gelben Ziel-Ringe mehr.
- Schärfere Schrift: Das Hauptfenster rastet auf ganze Bildpunkte ein; Schrift auf hellen Knöpfen verschmiert nicht mehr; die Kopfzeile läuft nicht mehr unter „Zurück“.
- Weniger Speicher (rund 2 MB); `/trip speicher` zeigt, wie viel Guild Trip braucht.
- Behoben: Reiter „Leveln“ fehlte bei manchen (stattdessen alter Reiter „Quests“); Markierung blieb bei „Dungeons“ hängen; ersetzte WoW-Questliste kam nach /reload zurück; Lua-Fehler beim Anklicken eines Gildentermins.
- Entfernt: das Aussehen „Altes Buch“.
```

---

## 0.7.0-alpha (gebaut 17.11.2026)

```
## 0.7.0-alpha

**English**
- New: Buff players nearby. A small window lists every player in range who is missing one of your buffs – group, guild, friends and everyone else walking past (Guild Trip turns on friendly nameplates invisibly for this). One click on a name casts the buff in the right rank for their level; once it lands, they drop off the list. Paladins give one fitting blessing per player. Out of combat only (Options › Class).
- New: Quest partners nearby. When a guild member near you has the same open quests, a small window offers Invite, Navi and Whisper.
- New: Who needs the loot? When gear drops in your group, everyone with Guild Trip rates it for themselves – a window and the tooltip show "Bob (+30 %), Gildi (empty slot)".
- New: Help call. /trip sos [text] or your own key: guild members on your continent see the distance and "On my way!" with a Navi arrow to you.
- New: Guild request board. /trip auftrag: small requests ("Need 10 linen cloth"), "I'll help" and "Done"; requests also show under "Coming up".
- New: Dungeon recap after every dungeon – time (personal best in the guild passport), group, bosses, deaths and loot; optionally one line to guild chat.
- Quest guide: finishes one zone before moving on (same quests, better order); zone headings with steps and minutes; new "Zones" view with every quest per zone and its status (overview only).
- Quest mobs: the tooltip shows which quest you need a mob for and how far along you and your group/guild are; an icon on the nameplate marks quest mobs. Mob camps for your open quests on map and minimap – click one for a grind loop from camp to camp.
- Grinding advice: only when it really pays off – important quests in your zone come first, the next level has to unlock something (new trainer spells, new quests, a dungeon) and grinding has to get you there at least 25 % faster. The hint says what the level brings.
- Alliance fully supported: Alliance racials on your bars; neutral vendors/trainers in enemy capitals are no longer offered.
- Fixed: the loot window attributed loot to the wrong player.
- Mob data (levels, camps) from QuestieDB (with permission).

**Deutsch**
- Neu: Spieler in der Nähe buffen. Ein kleines Fenster zeigt alle Spieler in Reichweite, denen einer deiner Buffs fehlt – Gruppe, Gilde, Freunde und alle, die vorbeilaufen (Guild Trip schaltet dafür unsichtbar die freundlichen Namensplaketten ein). Ein Klick auf den Namen wirkt den Buff im passenden Rang für die Stufe; sitzt er, verschwindet der Spieler aus der Liste. Paladine vergeben je Spieler einen passenden Segen. Nur außerhalb des Kampfes (Optionen › Klasse).
- Neu: Questpartner in der Nähe. Hat ein Gildenmitglied in deiner Nähe dieselben offenen Quests, kommt ein Fenster mit Einladen, Navi und Flüstern.
- Neu: Wer braucht die Beute? Fällt in der Gruppe Ausrüstung, bewertet jeder mit Guild Trip sie für sich – Fenster und Tooltip zeigen „Bob (+30 %), Gildi (Platz frei)“.
- Neu: Hilferuf. /trip sos [Text] oder eigene Taste: Gildenmitglieder auf deinem Kontinent sehen die Entfernung und „Ich komme!“ mit Navi zu dir.
- Neu: Auftragsbrett der Gilde. /trip auftrag: kleine Gesuche („Brauche 10 Leinenstoff“), „Ich helfe“ und „Erledigt“; Aufträge stehen auch unter „Was steht an“.
- Neu: Dungeon-Rückblick nach jedem Dungeon – Dauer (Bestzeit im Gildenpass), Gruppe, Bosse, Tode und Beute; auf Wunsch eine Zeile in den Gildenchat.
- Quest-Führung: erst ein Gebiet fertig, dann das nächste (gleiche Quests, bessere Reihenfolge); Gebietsüberschriften mit Schritten und Minuten; neue Ansicht „Gebiete“ mit allen Quests je Gebiet und ihrem Stand (nur Übersicht).
- Questgegner: Der Tooltip zeigt, für welche Quest du einen Gegner brauchst und wie weit du und Gruppe/Gilde seid; ein Symbol an der Namensplakette markiert Questgegner. Lager der Gegner deiner offenen Quests auf Karte und Minimap – Klick startet eine Farm-Runde von Lager zu Lager.
- Monster hauen: nur noch, wenn es sich wirklich lohnt – wichtige Quests im Gebiet gehen vor, die nächste Stufe muss etwas freischalten (neue Lehrer-Zauber, neue Quests, ein Dungeon) und Farmen muss mindestens 25 % schneller dorthin bringen. Der Hinweis nennt, was die Stufe bringt.
- Allianz voll unterstützt: Allianz-Volksfähigkeiten auf den Leisten; neutrale Händler/Lehrer in feindlichen Hauptstädten werden nicht mehr angeboten.
- Behoben: Das Beute-Fenster hat Beute dem falschen Spieler zugeordnet.
- Gegnerdaten (Stufen, Lager) aus QuestieDB (mit Erlaubnis).
```

---

## 0.6.9-alpha (gebaut + hochgeladen 17.11.2026)

```
## 0.6.9-alpha

**English**
- New: Quest guide (levelling assistant) for twinks who want to reach 60 as fast as possible. New "Levelling" tab (replaces "Quests"; your quest log is a view there) with Plan | Skipped | Quest log. The plan shows a step-by-step plan (accept, do, turn in) with a Navi arrow per step. Always included: dungeon quests with all their prerequisite chains, class quests and important prerequisites. Everything else only if it gives more XP per minute than just grinding mobs (travel time from the Guild Trip road network, mob XP included, nearby quests bundled) or a real benefit: an upgrade for your class, a bigger bag, a lot of gold.
- "Why this quest?": XP, time, XP per minute compared to grinding and the reward, for every step. "Skipped" lists every left-out quest with its reason; "Skip it" / "Do it anyway" per quest.
- Three paces: Bare essentials (default), Balanced, Thorough. Elite and group quests show "Find group" (group finder).
- "Quest guide" box under the minimap: the next steps as a list (drag the bottom right corner to make it bigger – the bigger, the more steps; text size adjustable) with objective progress and a Navi arrow; movable, can be turned off, optionally text only without a frame. Optionally replaces the WoW quest tracker. Layout: NOW (the one step to do, large), TO PICK UP (new quests with their NPC – fills the space when you drag the box bigger), YOUR QUESTS (every quest in your log once, with progress; finished ones in green with whom to turn in to, unplanned ones greyed with the reason in the tooltip). Click a line to navigate there.
- All settings in one place: Options now has a list of sections on the left (General, Display, Reminders, Sharing, then one per module: Guild, Dungeons, Professions, Class, Levelling, Navi, Chat) and the settings of the chosen section on the right, with headings and scrolling. Every switch exists exactly once (several were doubled before). Gears jump straight to their section – e.g. the gear on the quest guide box opens Options › Levelling, the gear in the chat opens Options › Chat. Each module's on/off switch sits at the top of its section.
- Quest guide steps now name the NPC ("Accept X – at Name"), and the Navi arrow moves on to the next step by itself while you use the guide (can be turned off).
- Navi arrow turns smoothly now instead of in small jumps.
- Auto quests: planned quests are accepted and finished quests from your log turned in automatically (follow-ups included). With several rewards you always choose yourself. Hold Shift to do it yourself for that conversation. Escort quests and reputation/donation NPCs are never automated. Optionally also accept quests outside the guide. Off by default – turn it on under Options › Levelling.
- Vendors: repair automatically (optionally from guild funds first) and sell grey junk – Shift when opening the vendor skips it once. Off by default (Options › General › Vendors).
- Reward data from QuestieDB (with permission) and cmangos classic-db (GPL), item details from the game's own item table.
- Fixed: 188 escort and exploration quests were missing from the quest data (e.g. "The Defias Brotherhood" escort, "The Fargodeep Mine", the druid "Trial of the Lake") – they now show up everywhere (quest givers, map, guide). Holiday quests are left out properly instead.

**Deutsch**
- Neu: Quest-Führung (Leveling-Assistent) für Twinks, die so schnell wie möglich auf 60 wollen. Neuer Reiter „Leveln“ (ersetzt „Quests“; dein Questlog ist dort eine Ansicht) mit Plan | Ausgelassen | Questlog. Der Plan zeigt einen Plan Schritt für Schritt (annehmen, erledigen, abgeben) mit Navi-Pfeil. Immer dabei: Dungeon-Quests mit allen Vorquest-Ketten, Klassenquests und wichtige Vorquests. Alles andere nur, wenn es mehr EP pro Minute bringt als Monster hauen (Laufzeit aus dem Guild-Trip-Wegenetz, Gegner-EP eingerechnet, nahe Quests gebündelt) oder echten Mehrwert: Upgrade für deine Klasse, größere Tasche, viel Gold.
- „Warum diese Quest?“: EP, Zeit, EP pro Minute im Vergleich zum Monsterhauen und die Belohnung zu jedem Schritt. „Ausgelassen“ zeigt jede weggelassene Quest mit Grund; „Nicht machen“ / „Doch machen“ je Quest.
- Drei Tempo-Stufen: Nur das Nötigste (Standard), Ausgewogen, Gründlich. Elite-/Gruppenquests mit „Gruppe suchen“ (Gruppenfinder).
- Kasten „Quest-Führung“ unter der Minimap: die nächsten Schritte als Liste (unten rechts größer ziehen – je größer, desto mehr Schritte; Schriftgröße einstellbar) mit Zielfortschritt und Navi-Pfeil; verschiebbar, abschaltbar, wahlweise nur Text ohne Rahmen. Ersetzt auf Wunsch die WoW-Questliste. Aufteilung: JETZT (der eine Schritt, groß), NOCH ANNEHMEN (neue Quests mit NPC – füllt den Platz beim Größerziehen), DEINE QUESTS (jede Quest aus dem Log einmal mit Fortschritt; fertige grün mit Abgabe-NPC, nicht eingeplante grau mit Grund im Tooltip). Klick auf eine Zeile = Navi dorthin.
- Alle Einstellungen an einem Ort: Die Optionen haben links eine Liste der Bereiche (Allgemein, Darstellung, Erinnerungen, Teilen, dann je Modul: Gilde, Dungeons, Berufe, Klasse, Leveln, Navi, Chat) und rechts die Einstellungen des gewählten Bereichs mit Zwischenüberschriften und zum Scrollen. Jeden Schalter gibt es genau einmal (einige standen vorher doppelt da). Zahnräder springen direkt in ihren Bereich – z. B. das Zahnrad am Kasten der Quest-Führung öffnet Optionen › Leveln, das Zahnrad im Chat Optionen › Chat. Der An/Aus-Schalter eines Moduls steht oben in seinem Bereich.
- Die Schritte der Quest-Führung nennen jetzt den NPC („X annehmen – bei Name“), und der Navi-Pfeil springt von selbst zum nächsten Schritt, solange du die Führung benutzt (abschaltbar).
- Der Navi-Pfeil dreht sich jetzt fließend statt in kleinen Sprüngen.
- Automatische Quests: Eingeplante Quests werden angenommen und fertige Quests aus deinem Log abgegeben (Folgequests inklusive). Bei mehreren Belohnungen wählst du immer selbst. Shift gedrückt halten = in diesem Gespräch selbst machen. Begleitquests und Ruf-/Spenden-NPCs nie automatisch. Wahlweise auch Quests außerhalb der Führung annehmen. Standardmäßig aus – einschalten unter Optionen › Leveln.
- Händler: automatisch reparieren (wahlweise zuerst aus dem Gildengeld) und grauen Schrott verkaufen – Shift beim Öffnen des Händlers überspringt es einmal. Standardmäßig aus (Optionen › Allgemein › Händler).
- Belohnungsdaten aus QuestieDB (mit Erlaubnis) und cmangos classic-db (GPL), Gegenstandsangaben aus der Spieltabelle.
- Behoben: 188 Begleit- und Erkundungsquests fehlten in den Questdaten (z. B. die Begleitquest „Die Bruderschaft der Defias“, „Die Mine von Fargodeep“, die Druidenquest „Prüfung des Sees“) – jetzt überall dabei (Questgeber, Karte, Führung). Feiertagsquests werden dafür richtig aussortiert.
```

---

## 0.6.8-alpha (gebaut 17.11.2026)

```
## 0.6.8-alpha

**English**
- New window layout (Blizzard look): the main areas sit in a column on the left with our own gold icons instead of tabs at the bottom; the page name is shown large at the top with a short summary next to it (e.g. guild name and how many are online, class and level).
- Every page switches its views at the same spot, top right (Guild: Overview | Members, Dungeons: Dungeons | Groups | Trips, Professions: Recipes | Trainers, Class: Bars | Talents | Weapons, Navi: Guild | Trainers | Flight masters | Vendors, Options: General | Assists | Sharing | Modules | Reminders).
- No more doubled page titles – the space goes to the content (larger picture on the start page, longer guild and member lists).
- Guild Trip chat in the Blizzard look: real Blizzard frame with title, channels with our own gold icons and gold edge, unread counts as red pills (Trade muted), whispers with a shield in class colour, online dot and class/level/zone. Large header with a short summary (e.g. "12 of 40 online"); when whispering also Navi and Invite. Messages with grey time, coloured channel name and names in class colours; mentions of your name are highlighted in gold. New "Send" button. The loot window got the same frame, with item icons and who/when below.
- New option (Options › Assists › Navi): show the route as footprints instead of golden dots – left and right in turn, pointing the way, lighting up step by step on the minimap (calm on the world map). The dots stay the default.
- Dungeons: a hand-drawn map (our own drawing: coast, mountains, forest or steppe with a red route and compass) heads the selected dungeon. On the left, a selection with counts replaces the checkbox: for your level, all, with open quests, level ranges.
- New guild passport (Dungeons › Passport): every dungeon you enter and every guild trip you joined gives a stamp with date, runs and how many came along. Free fields suggest dungeons that fit your level and show the next trip. With "Share progress" your guild sees your passport and you see theirs.
- The book look stays exactly as it was (main window and chat).
- Quest database now comes from QuestieDB's Forever data (with kind permission of the Questie team): about 4,900 quests instead of 3,500, including new Forever quests, Forever-accurate positions and stricter prerequisites (all required quests, mutually exclusive quests, maximum level).
- Navi › Trainers and Vendors now list every trainer (class, profession, weapon master) and every vendor in the world with exact positions – no longer only the ones you or your guild have visited. Vendors show what they sell and whether they repair.
- Dungeon entrances for all classic dungeons are known from the start (both Stratholme gates, the Stockade in Forever's new Stormwind) – no need to have been there first.

**Deutsch**
- Neuer Fensteraufbau (Blizzard-Aussehen): Die Hauptbereiche stehen links als Leiste mit eigenen Goldsymbolen statt als Reiter unten; der Seitenname steht groß oben, daneben eine kurze Angabe (z. B. Gildenname und wie viele online sind, Klasse und Stufe).
- Jede Seite wechselt ihre Ansichten an derselben Stelle oben rechts (Gilde: Übersicht | Mitglieder, Dungeons: Dungeons | Gruppen | Ausflüge, Berufe: Rezepte | Lehrer, Klasse: Leisten | Talente | Bewaffnung, Navi: Gilde | Lehrer | Flugmeister | Händler, Optionen: Allgemein | Spielhilfen | Teilen | Module | Erinnerungen).
- Keine doppelten Seitentitel mehr – der Platz geht an den Inhalt (größeres Bild auf der Startseite, längere Gilden- und Mitgliederliste).
- Guild-Trip-Chat im Blizzard-Aussehen: echter Blizzard-Rahmen mit Titel, Kanäle mit eigenen Goldsymbolen und goldener Kante, Ungelesenes als rote Zahl (Handel gedämpft), Flüstern mit Wappenschild in Klassenfarbe, Online-Punkt und Klasse/Stufe/Gebiet. Große Kopfzeile mit kurzer Angabe (z. B. „12 von 40 online“), beim Flüstern zusätzlich Navi und Einladen. Nachrichten mit grauer Uhrzeit, farbigem Kanalnamen und Namen in Klassenfarbe; wer dich erwähnt, wird golden hervorgehoben. Neuer „Senden“-Knopf. Das Beute-Fenster hat denselben Rahmen, mit Gegenstandssymbol und darunter wer/wann.
- Neue Einstellung (Optionen › Spielhilfen › Navi): den Weg als Fußspuren statt goldener Punkte zeigen – links und rechts im Wechsel, in Laufrichtung, auf der Minimap Schritt für Schritt aufleuchtend (auf der Weltkarte ruhig). Standard bleiben die Punkte.
- Dungeons: Über dem gewählten Dungeon steht eine gezeichnete Landkarte (eigene Zeichnung: Küste, Berge, Wald oder Steppe mit roter Route und Kompassrose). Links ersetzt eine Auswahl mit Zählern das Häkchen: für deine Stufe, alle, mit offenen Quests, Stufenbereiche.
- Neu: Gilden-Reisepass (Dungeons › Reisepass): Jeder Dungeon, den du betrittst, und jeder Gildenausflug, zu dem du zugesagt hast, gibt einen Stempel mit Datum, Anzahl Läufe und wie viele dabei waren. Freie Felder schlagen passende Dungeons vor und zeigen den nächsten Ausflug. Mit „Fortschritt teilen“ sieht die Gilde deinen Pass – und du ihre.
- Das Buch-Aussehen bleibt genau wie bisher (Hauptfenster und Chat).
- Die Questdatenbank kommt jetzt aus den Forever-Daten von QuestieDB (mit freundlicher Erlaubnis des Questie-Teams): rund 4.900 statt 3.500 Quests, inklusive neuer Forever-Quests, Forever-genaue Positionen und genauere Vorquest-Prüfung (alle nötigen Quests, sich ausschließende Quests, Höchststufe).
- Navi › Lehrer und Händler zeigen jetzt alle Lehrer (Klasse, Beruf, Waffenmeister) und alle Händler der Welt mit genauer Position – nicht mehr nur die, bei denen du oder deine Gilde schon wart. Händler zeigen, was sie verkaufen und ob sie reparieren.
- Die Eingänge aller Classic-Dungeons sind von Anfang an bekannt (beide Tore von Stratholme, das Verlies im neuen Forever-Sturmwind) – man muss nicht erst dort gewesen sein.
```

---

## 0.6.7-alpha (gebaut 17.11.2026)

```
## 0.6.7-alpha

**English**
- New "What's new" window after an update (once per version; /trip neu shows it again) – with a clear nudge to turn on sharing: the checkboxes are right there plus "Turn everything on". If sharing is still off at login, a short chat hint reminds you (/trip teilen opens the settings).
- Guild Trip chat can now replace the WoW chat (optional, chat settings › "Replace the WoW chat with this one"): the WoW chat is hidden, Enter and / open the Guild Trip chat. Not shown there: loot, experience, combat log. Back any time with the checkbox or /trip wowchat. Locked while ElvUI, Prat & co. manage the chat.
- Real route guidance without any extra add-on: the new "Guild Trip | Walking network" knows precomputed walking paths (roads, bridges, passes) between quest givers, trainers, vendors, flight masters and docks. The arrow now points to the next turn instead of straight through mountains, shows the remaining distance along the path, and golden dots show the way on minimap and world map (the next turn is a ring, also set as WoW waypoint). If a flight is worth it, the arrow first leads you to the flight master. Paths computed with Shortest Path Forever by cjber (GPL) – thanks! If Shortest Path Forever itself is installed, it keeps guiding as before.
- Quest database: quest givers and objectives in Mulgore, Eastern Plaguelands, Redridge Mountains and Stormwind now sit in the right spot (Forever re-measured these maps).
- Navi: on arrival the arrow turns green over the last 100 yards and says "Arrived" with a soft sound; fixed targets fade out after a moment.
- Navi "there and back": heading to a vendor, trainer, weapon master or flight master while another target is active? After your stop the arrow automatically continues to the previous target.
- Navi after death: as a ghost the arrow leads to your corpse, then back to your previous target (can be turned off in Options › Modules).
- Own waypoints: shift+click on the world map, or /trip way 45.2 60.1 [zone] (also /way, unless TomTom or another add-on uses it).
- Plays nicely with Polestar: while it runs, Guild Trip never starts its arrow on its own (corpse, trip start) – only when you click.
- Guild Trip is now free software under the GNU GPL v3 or later; third-party parts are credited in THIRD_PARTY.md.
- Quest database (new add-on "Guild Trip | Questdaten", from pfQuest, MIT): the "!" on map and minimap now also shows quest givers you have never met – only quests that fit your level, race and class, with prerequisites done. Quests the game knows no location for get one from the database (objective or turn-in). Your own and your guild's finds still take priority (Forever differs from Classic in places).
- Click the "?" or "…" next to a quest in the objective tracker and the navi points you there (objective, or the turn-in once done). Can be turned off in Options › Modules.
- New loot window (button in the chat window or /trip beute): shows which item dropped and who got it – names in class colors, hover for the item tooltip, filter by rarity (default green and better).
- Guild Trip chat looks nicer in both themes: coloured dots per channel, flashing unread pills, a proper input field with placeholder, calmer message area, empty-state text, more spacing. Item links and other coloured text are now always readable on the book's parchment.

**Deutsch**
- Neues „Neu in dieser Version“-Fenster nach einem Update (einmal je Version; /trip neu zeigt es erneut) – mit deutlichem Hinweis aufs Teilen: die Häkchen stehen gleich dabei, dazu „Alles einschalten“. Ist Teilen beim Einloggen noch aus, erinnert ein kurzer Chat-Hinweis (/trip teilen öffnet die Einstellungen).
- Der Guild-Trip-Chat kann jetzt den WoW-Chat ersetzen (freiwillig, Chat-Einstellungen › „WoW-Chat durch diesen ersetzen“): Der WoW-Chat wird ausgeblendet, Enter und / öffnen den Guild-Trip-Chat. Dort nicht zu sehen: Beute, Erfahrung, Kampflog. Jederzeit zurück per Haken oder /trip wowchat. Gesperrt, solange ElvUI, Prat & Co. den Chat verwalten.
- Echte Wegführung ohne Zusatz-Addon: Das neue „Guild Trip | Wegenetz“ kennt vorab berechnete Laufwege (Straßen, Brücken, Pässe) zwischen Questgebern, Lehrern, Händlern, Flugmeistern und Anlegern. Der Pfeil zeigt jetzt zur nächsten Abbiegung statt quer durchs Gebirge, die Entfernung ist der Restweg, und goldene Punkte zeigen den Weg auf Minimap und Weltkarte (die nächste Abbiegung als Ring, zusätzlich als WoW-Wegpunkt). Lohnt sich ein Flug, führt der Pfeil erst zum Flugmeister. Wege berechnet mit Shortest Path Forever von cjber (GPL) – danke! Ist Shortest Path Forever selbst installiert, führt weiter dieses.
- Questdatenbank: Questgeber und Ziele in Mulgore, den Östlichen Pestländern, dem Rotkammgebirge und Sturmwind stehen jetzt an der richtigen Stelle (Forever hat diese Karten neu vermessen).
- Navi: Kurz vor dem Ziel wird der Pfeil grün, bei Ankunft kommt „Angekommen“ mit leisem Ton; feste Ziele blenden sich danach aus.
- Navi „hin und zurück“: Unterwegs kurz zum Händler, Lehrer, Waffenmeister oder Flugmeister? Danach zeigt der Pfeil von selbst wieder zum vorherigen Ziel.
- Navi nach dem Tod: Als Geist führt der Pfeil zu deiner Leiche, danach zurück zum vorherigen Ziel (abschaltbar in Optionen › Module).
- Eigene Wegpunkte: Umschalt+Klick auf die Weltkarte oder /trip way 45.2 60.1 [Gebiet] (auch /way, solange TomTom o. Ä. den Befehl nicht hat).
- Verträgt sich mit Polestar: Läuft es, startet Guild Trip seinen Pfeil nie von selbst (Leiche, Ausflugsbeginn) – nur auf Klick.
- Guild Trip ist jetzt freie Software unter der GNU GPL v3 oder später; fremde Teile sind in THIRD_PARTY.md genannt.
- Questdatenbank (neues Addon „Guild Trip | Questdaten“, aus pfQuest, MIT): Das „!“ auf Karte und Minimap zeigt jetzt auch Questgeber, bei denen du noch nie warst – nur Quests, die zu Stufe, Volk und Klasse passen und deren Vorquests erledigt sind. Quests, für die das Spiel keinen Ort kennt, bekommen einen aus der Datenbank (Ziel bzw. Abgabe). Eigene und Gilden-Funde haben weiter Vorrang (Forever weicht stellenweise von Classic ab).
- Klick auf „?“ oder „…“ neben einer Quest in der Zielverfolgung: Das Navi zeigt dorthin (Ziel, bzw. Abgabe, wenn fertig). Abschaltbar in Optionen › Module.
- Neues Beute-Fenster (Knopf im Chatfenster oder /trip beute): zeigt, welcher Gegenstand gefallen ist und wer ihn bekommen hat – Namen in Klassenfarbe, Tooltip beim Drüberfahren, Filter nach Seltenheit (Vorgabe grün und besser).
- Guild-Trip-Chat sieht in beiden Aussehen hübscher aus: farbige Punkte je Kanal, blinkende Zähler-Pillen, richtiges Eingabefeld mit Platzhalter, ruhigerer Nachrichtenbereich, Text bei leerem Gespräch, mehr Luft. Gegenstandslinks und andere bunte Texte sind auf dem Pergament des Buchs jetzt immer lesbar.
```

---

## 0.6.6-alpha (gebaut 16.11.2026)

```
## 0.6.6-alpha

**English**
- Bar 1 now follows the order of play for every spec: just press 1, 2, 3, 4 … ("Set up bars" moves your spells and macros; spots for spells you haven't learned yet stay free and fill up automatically).
- Minimap: quest icons are no longer drawn on top of your player arrow when you are already at the spot.
- Options › Sharing: long descriptions no longer run out of the window.
- Gear rating in the item tooltip: "Guild Trip: better / worse for you (spec)" based on the stat priority of your play style, compared with what you wear in that slot; also tells you when your class can't wear an armor type. Enchants on your worn item count too – if only the enchant tips the scale, the line says so. The line names the deciding reason, e.g. "better for you – +4 Spirit (your most important stat)". Can be turned off in Options › Modules.
- Remembers loot: when you loot gear (green and better), Guild Trip notes which enemy dropped it (boss, elite, rare) and where. The item tooltip then shows "Guild Trip: drops from … – zone". Shared with the developer via "Share spell data" and part of the starter pack – the basis for a future "best gear for you and where to get it" view.
- Class page: the order of play now shows key numbers in gold instead of a second row of small icons – much tidier. The trainer card explains on hover why it needs one visit to your class trainer.
- Trainer preview per class instead of per character: one visit to the class trainer with any character counts for all characters of that class – and ships with the starter pack, so new players see it right away.
- "Share spell data" now also sends your finds (class trainer lists, vendors, quest givers, trainers, dungeon entrances – no names) to the Guild Trip developer in your guild, so they make it into the starter pack for everyone.
- Class guide sharpened for Warrior, Paladin and Shaman: Arms gets Slam as filler and Sweeping Strikes for groups, Fury gets Whirlwind on bar 1 and a clear stance order, Protection keeps Demoralizing Shout up. Retribution opens with Seal of the Crusader + Judgement, keeps Seal of Command and switches to Righteousness at 3 stacks of Unsealed Wrath; Exorcism against undead for Retribution and Protection. Elemental gets Fire Nova and Magma Totem for groups, Enhancement uses Fire Nova instead of Chain Lightning, Restoration starts with Riptide.
- Guild trips, step 3: 15 minutes before a trip you signed up for you get a reminder; at the start the navi points you to the meeting point (unless you are already there). From 30 minutes before, the trip card turns into an arrival board: for everyone signed up it shows the distance to the meeting point and an estimated arrival – or "other continent" / "no location" (members need "Share my position"). Warlocks see whom to summon. Can be turned off in Options › Modules.
- Class page › Weapons: which weapon types your class can use, which ones you already know and which weapon master teaches the rest – click a row for the navi to the nearest one. When you talk to a weapon master, Guild Trip remembers what he really teaches in Forever and shares it with your guild via "Share recipes" (until then the list shows the Classic trainers, marked "per Classic").
- Own sounds: reminders and notices now ring a small Guild Trip bell instead of the raid warning; when a guild trip starts you hear three rising chimes. Try them with /trip klang. Turned off together with "Sound for notifications".
- Navi everywhere as a small green arrow instead of "Navi" buttons (members, Coming up, Navi targets, quests, dungeon entrance and quest giver, trip meeting point, travel prep, weapons, map search). Only the arrow starts the navi – clicking a row no longer does; the tooltip tells you where it leads, a grey arrow means no location is known yet.
- Name menu: click a character name (guild members, member list, Navi targets, trip participants) to open a small menu – Navi to (if they share their position), whisper, invite to group, poke, add friend. Offline members only offer what works offline.
- Events are created and answered entirely inside Guild Trip – the WoW calendar is never opened: "Create event" plans a guild trip with your own title (quest run, guild meeting, raid …) or a dungeon, including sign-up, reminder, navi to the meeting point and arrival board. WoW calendar events (e.g. from guild members without Guild Trip) can be accepted, marked maybe or declined right in the event view; your status is shown. Clicking an entry in "Coming up" opens the event or trip directly.
- New (optional): Guild Trip chat – like a messenger. Tabs (All, Guild, Group, Trade, Nearby and your own), whispers as separate conversations with unread counters that flash. Every conversation writes only where it belongs: guild tab to guild chat, a whisper only to that person, trade only to trade. Tab in the input jumps to the next conversation; item/quest/player links are clickable, clicking a name opens the name menu (now also with Ignore and Report). Blizzard's message filters and ignore list apply. Own subtle sounds – only for messages in a conversation you're not looking at (whisper on; guild, group and "sent" off by default), each switchable in the chat settings (cog in the chat window) and following the WoW effects volume. Works alongside ElvUI, Prat, Chatter, Glass and similar: they're detected, the chat settings show a hint (avoid double sounds) and a plain flat look is used by default (switchable). Open with /trip chat or via the minimap button menu; the WoW chat stays as it is.
- Book look: new thumb index – small, worn leather tabs with embossed gold symbols (house, banner, calendar, gate, hammer, shield, "!", compass, cog) instead of large labels; hovering slides a tab out and shows its name. The pages now have torn edges.
- Book look: aged ink – faded sepia instead of fresh black, slightly bled edges and worn, rubbed spots over the pages, as if the book were thousands of years old (still readable). Can be turned off in Options › Modules.
- New event window ("Create event" in the calendar or "Plan trip"): four numbered boxes – 1 What (type: dungeon, raid, quests, meeting, PvP, farming, party, other; title or destination; note), 2 When (day, start and duration, repeat weekly, reminder), 3 Where (your location, dungeon entrance, capital or later), 4 Who (spots, tanks/healers/DPS, level range). Only type, title and day are required; a one-line summary shows what will be announced. The trip card then shows which roles are still missing ("T 1/1 · H 0/1 · DD 2/3").
- Fixed a Lua error in the navi arrow tooltip (Widgets.lua:254).
- Calendar tidied up: no second heading, wider right column (day view without cut-off times/names, "Upcoming" and "Coming up" one below the other), filters no longer overlap, two equally sized buttons at the bottom.
- The box "Going on in the guild" is now called "Coming up".
- Fixed a Lua error with quest icons on the minimap ("QuestPins.lua:204 … 'sy' (a nil value)").
- Talent plans checked against the Forever talent tree: Arms Warrior, Arcane Mage and Shadow Priest no longer try talents before their row is unlocked (points would have gone into another tree); Hunters: "Lightning Reflexes" is now found correctly.
- Guild trips now also show up in the calendar (month grid, day view, "Upcoming") and in "Coming up" – with a navi button to the meeting point. Clicking a trip opens it in Dungeons › Trips to sign up.
- Guild Trip chat: a small speech bubble above the WoW chat opens it (with a counter for unread whispers; shift+drag to move, can be turned off), and you can set your own key under Key Bindings › AddOns.
- Guild Trip chat: names in class colors (in the book look a darker version that stays readable on parchment). The book chat is calmer: thin ink lines between list, history and input, selection in red instead of gold/orange bars.
- Guild Trip chat settings (cog) in two columns, with new options: background transparency, fade out when the mouse is away, line spacing, fade old lines, lock window.
- Pages that get too full (Options › Modules, Game aids) now continue on a second page – "Page 1 of 2" with ‹ › to turn.
- Book look: the thumb index no longer shows WoW's own white/gold label on hover; the "Guild Trip" header only appears on the start page; the Class page buttons (Bars, Talents, Weapons) no longer cross the fold.

**Deutsch**
- Leiste 1 folgt jetzt bei jeder Ausrichtung dem Ablauf: einfach 1, 2, 3, 4 … drücken („Leisten einrichten“ verschiebt Zauber und Makros; Plätze für noch nicht gelernte Zauber bleiben frei und füllen sich automatisch).
- Minimap: Quest-Symbole liegen nicht mehr auf deinem Spielerpfeil, wenn du schon am Ziel stehst.
- Optionen › Teilen: Lange Beschreibungen laufen nicht mehr aus dem Fenster.
- Ausrüstung bewerten im Gegenstands-Tooltip: „Guild Trip: besser / schlechter für dich (Ausrichtung)“ nach der Werte-Rangfolge deines Spielstils, verglichen mit dem, was du im gleichen Platz trägst; sagt auch, wenn deine Klasse eine Rüstungsart nicht tragen kann. Verzauberungen auf deinem getragenen Teil zählen mit – gibt nur die Verzauberung den Ausschlag, steht das dabei. Die Zeile nennt den entscheidenden Grund, z. B. „besser für dich – +4 Willenskraft (dein wichtigster Wert)“. Abschaltbar in Optionen › Module.
- Beute merken: Beim Plündern von Ausrüstung (grün und besser) merkt sich Guild Trip, welcher Gegner sie fallen ließ (Boss, Elite, Rar) und wo. Der Gegenstands-Tooltip zeigt dann „Guild Trip: fällt bei … – Gebiet“. Geht über „Zauberdaten teilen“ an den Entwickler und ins Startpaket – Grundlage für eine spätere Übersicht „beste Ausrüstung für dich und wo es sie gibt“.
- Klassen-Seite: Der Ablauf zeigt jetzt goldene Tastennummern statt einer zweiten Reihe kleiner Symbole – viel aufgeräumter. Die Lehrer-Karte erklärt beim Drüberfahren, warum sie einmal einen Besuch beim Klassenlehrer braucht.
- Lehrer-Vorschau je Klasse statt je Charakter: Ein Besuch beim Klassenlehrer mit irgendeinem Charakter gilt für alle Charaktere dieser Klasse – und kommt ins Startpaket, neue Spieler sehen sie sofort.
- „Zauberdaten teilen“ schickt jetzt auch deine Funde (Klassenlehrer-Listen, Händler, Questgeber, Lehrer, Dungeon-Eingänge – ohne Namen) an den Guild-Trip-Entwickler deiner Gilde, damit sie ins Startpaket für alle kommen.
- Klassen-Ratgeber für Krieger, Paladin und Schamane nachgeschärft: Waffen bekommt Zerschmettern als Füller und Weitreichende Stöße für Gruppen, Furor Wirbelwind auf Leiste 1 und eine klare Haltungs-Reihenfolge, Schutz hält den Demoralisierungsruf. Vergeltung eröffnet mit Siegel des Kreuzfahrers + Richturteil, hält Siegel des Befehls und wechselt bei 3 Stapeln Entfesselter Zorn auf Rechtschaffenheit; Exorzismus gegen Untote bei Vergeltung und Schutz. Elementar bekommt Feuernova und Magmatotem für Gruppen, Verstärkung nutzt Feuernova statt Kettenblitz, Wiederherstellung beginnt mit Springflut.
- Gildenausflüge, Stufe 3: 15 Minuten vor einem Ausflug, zu dem du angemeldet bist, kommt eine Erinnerung; zum Start zeigt das Navi den Weg zum Treffpunkt (außer du stehst schon da). Ab 30 Minuten vorher wird die Ausflugs-Karte zur Ankunftstafel: Für alle Angemeldeten stehen Entfernung zum Treffpunkt und ungefähre Ankunft da – oder „anderer Kontinent“ / „kein Standort“ (dafür braucht es „Meine Position teilen“). Hexer sehen, wen sie beschwören sollten. Abschaltbar in Optionen › Module.
- Klassen-Seite › Bewaffnung: welche Waffenarten deine Klasse tragen kann, welche du schon beherrschst und welcher Waffenmeister die übrigen lehrt – Klick auf eine Zeile startet das Navi zum nächsten. Sprichst du einen Waffenmeister an, merkt sich Guild Trip, was er in Forever wirklich lehrt, und teilt es über „Rezepte teilen“ mit deiner Gilde (bis dahin stehen die Classic-Lehrer da, markiert mit „laut Classic“).
- Eigene Klänge: Erinnerungen und Hinweise klingen jetzt nach einem kleinen Guild-Trip-Glöckchen statt nach der Raid-Warnung; beginnt ein Gildenausflug, hörst du drei aufsteigende Glockenschläge. Probehören mit /trip klang. Aus zusammen mit „Ton bei Benachrichtigungen“.
- Navi überall als kleiner grüner Pfeil statt „Navi“-Knöpfen (Mitglieder, Was steht an, Navi-Ziele, Quests, Dungeon-Eingang und Questgeber, Ausflugs-Treffpunkt, Reisevorbereitung, Bewaffnung, Kartensuche). Nur der Pfeil startet das Navi – ein Klick auf die Zeile nicht mehr; der Tooltip sagt, wohin, ein grauer Pfeil heißt: noch kein Ort bekannt.
- Namens-Menü: Klick auf einen Charakternamen (Gilde, Mitgliederliste, Navi-Ziele, Ausflugs-Teilnehmer) öffnet ein kleines Menü – Navi zu (wenn die Position geteilt wird), Flüstern, In Gruppe einladen, Anstupsen, Als Freund hinzufügen. Bei Offline-Mitgliedern nur, was offline geht.
- Termine entstehen und werden beantwortet nur noch in Guild Trip – der WoW-Kalender öffnet sich nie: „Termin erstellen“ plant einen Gildenausflug mit eigenem Titel (Questrun, Gildentreffen, Raid …) oder einem Dungeon, samt Anmeldung, Erinnerung, Navi zum Treffpunkt und Ankunftstafel. WoW-Termine (z. B. von Mitgliedern ohne Guild Trip) kannst du in der Terminansicht zusagen, auf „vielleicht“ setzen oder absagen; dein Stand steht dabei. Ein Klick in „Was steht an“ öffnet den Termin bzw. Ausflug direkt.
- Neu (freiwillig): Guild-Trip-Chat – wie ein Messenger. Reiter (Alle, Gilde, Gruppe, Handel, In der Nähe und eigene), Flüstern als eigene Gespräche mit Zähler für Ungelesenes, der blinkt. Jedes Gespräch schreibt nur dorthin, wo es hingehört: Gilde in den Gildenchat, Flüstern nur an diese Person, Handel nur in den Handel. Tab im Eingabefeld springt zum nächsten Gespräch; Gegenstands-, Quest- und Spielerlinks sind anklickbar, ein Klick auf einen Namen öffnet das Namens-Menü (jetzt auch mit Ignorieren und Melden). Blizzards Nachrichtenfilter und Ignorierliste gelten. Eigene, dezente Klänge – nur für Nachrichten in einem Gespräch, das du gerade nicht ansiehst (Flüstern an; Gilde, Gruppe und „gesendet“ zunächst aus), je einzeln in den Chat-Einstellungen abschaltbar (Zahnrad im Chatfenster), sie folgen der Effekt-Lautstärke von WoW. Läuft neben ElvUI, Prat, Chatter, Glass & Co.: Sie werden erkannt, die Chat-Einstellungen zeigen einen Hinweis (doppelte Töne vermeiden), und ein schlichtes, flaches Aussehen ist dann Vorgabe (umschaltbar). Öffnen mit /trip chat oder über das Menü am Minimap-Knopf; der WoW-Chat bleibt, wie er ist.
- Buch-Aussehen: neues Daumenregister – kleine, abgegriffene Lederreiter mit geprägtem Goldsymbol (Haus, Banner, Kalender, Tor, Hammer, Schild, „!“, Kompass, Zahnrad) statt großer Beschriftung; beim Drüberfahren gleitet der Reiter heraus und zeigt den Namen. Die Seiten sind am Rand eingerissen.
- Buch-Aussehen: gealterte Tinte – verblasstes Sepia statt frischem Schwarz, leicht ausgelaufene Ränder und abgegriffene Stellen über den Seiten, als wäre das Buch tausende Jahre alt (trotzdem lesbar). Abschaltbar in Optionen › Module.
- Neues Termin-Fenster („Termin erstellen“ im Kalender oder „Ausflug planen“): vier nummerierte Kästen – 1 Was (Art: Dungeon, Raid, Quests, Treffen, PvP, Farmen, Fest, Anderes; Titel oder Ziel; Notiz), 2 Wann (Tag, Beginn und Dauer, wöchentlich wiederholen, Erinnerung), 3 Wo (dein Standort, Dungeon-Eingang, Hauptstadt oder später), 4 Wer (Plätze, Tanks/Heiler/DDs, Stufenbereich). Pflicht sind nur Art, Titel und Tag; eine Zeile fasst zusammen, was angekündigt wird. Die Ausflugs-Karte zeigt danach, welche Rollen noch fehlen („T 1/1 · H 0/1 · DD 2/3“).
- Lua-Fehler im Tooltip des Navi-Pfeils behoben (Widgets.lua:254).
- Kalender aufgeräumt: keine zweite Überschrift, breitere rechte Spalte (Tagesansicht ohne abgeschnittene Zeiten/Namen, „Demnächst“ und „Was steht an“ untereinander), Filter überlappen nicht mehr, unten zwei gleich große Knöpfe.
- Der Kasten „In der Gilde los“ heißt jetzt „Was steht an“.
- Lua-Fehler bei Quest-Symbolen auf der Minimap behoben („QuestPins.lua:204 … 'sy' (a nil value)“).
- Talentpläne gegen den Forever-Talentbaum geprüft: Krieger Waffen, Magier Arkan und Priester Schatten wollen Talente nicht mehr vor der Freischaltung ihrer Reihe (die Punkte wären sonst in einen anderen Baum gewandert); Jäger: „Blitzartige Reflexe“ wird jetzt richtig gefunden.
- Gildenausflüge erscheinen jetzt auch im Kalender (Monatsraster, Tagesansicht, „Demnächst“) und in „Was steht an“ – mit Navi-Knopf zum Treffpunkt. Ein Klick auf den Ausflug öffnet ihn unter Dungeons › Ausflüge zum Anmelden.
- Guild-Trip-Chat: Eine kleine Sprechblase oben am WoW-Chat öffnet ihn (mit Zähler für ungelesenes Flüstern; Umschalt+Ziehen verschiebt sie, abschaltbar), außerdem eine eigene Taste unter Tastaturbelegung › AddOns.
- Guild-Trip-Chat: Namen in Klassenfarbe (im Buch-Aussehen eine dunklere Fassung, die auf Pergament lesbar bleibt). Der Buch-Chat ist ruhiger: feine Tintenlinien zwischen Liste, Verlauf und Eingabe, Auswahl in Rot statt gold/oranger Balken.
- Chat-Einstellungen (Zahnrad) zweispaltig, mit neuen Möglichkeiten: Durchsichtigkeit des Hintergrunds, Ausblenden ohne Maus, Zeilenabstand, alte Zeilen verblassen, Fenster festsetzen.
- Zu volle Seiten (Optionen › Module, Spielhilfen) gehen jetzt auf einer zweiten Seite weiter – „Seite 1 von 2“ mit ‹ › zum Blättern.
- Buch-Aussehen: Das Daumenregister zeigt beim Drüberfahren keine weiß-goldene WoW-Beschriftung mehr; „Guild Trip“ steht nur noch auf der Startseite; die Knöpfe der Klassen-Seite (Leisten, Talente, Bewaffnung) liegen nicht mehr über der Falz.
```

---

## 0.6.5-alpha (gebaut 15.11.2026)

```
## 0.6.5-alpha – Quests, vendors, class guide for all classes

**English**
- Buff reminder now also watches your pet: hunters get "Call Pet", "Revive Pet" when it died and "Feed Pet" when it is unhappy; warlocks get a summon (Voidwalker with a soul shard, otherwise Imp); mages with the Water Elemental talent get their elemental. Click the icon to cast – only outside combat, not while flying or mounted.
- Quests page: see who in your guild has the same quest. Turn on "Share quests" in Options › Sharing – the list gets a GUILD column, the details show each member's progress ("Thrall 5/8, Rehgar done"). If the game knows no location for one of your quests, the location of a guild member is used for the Navi. Only shared with your own checkbox, nothing is saved.
- Find a group for elite quests: on the Quests page, elite and group quests get a "Find group" button. Your listing appears in Dungeons › Groups; guild members who have the same quest get a chat note and the "!" on the minimap button.
- Quest icons on the world map and minimap: a gold ring with a dot marks the objective area, a ring with a tick shows where to turn in. Hover for progress, click to start the Navi. Can be turned off in Options › Game aids › Navi.
- Quest givers ("!"): Guild Trip remembers where you were offered new quests (with "Share quests" also your guild's finds) and shows a "!" on the map and minimap – only for quests you have not done yet and that fit your level. Hover shows the quests, click starts the Navi. Off automatically when Questie is installed (it shows its own).
- Druid: cat and bear form bars. New "Forms" view on the Class page shows both bars with their order of use; "Set up bars" now also fills the cat bar (slots 73-84) and bear bar (97-108), including Forever's new abilities (Power Shift, Primal Bite, Feral Charge, Lacerate) once learned. Warrior stance bars are never touched.
- Performance: Professions and Class pages open much faster and no longer stall – item names are requested only once, page refreshes are bundled, the buff reminder no longer re-reads your whole spellbook and talent tree on every aura change, and the quest location search stops as soon as every quest has a location.
- Plays nicer with map addons (e.g. OpenMaps): the guild map search starts collapsed and stays on the map's own layer, map icons no longer float above other windows.
- Navi › Trainers: choose which trainers to show – class trainers, all professions or a single profession, weapon trainers, other. Your choice is remembered.
- Vendor directory in the Navi: every vendor you open is remembered with location and offer, sorted into groups (vials, thread & dyes, trade goods, food & drink, reagents, ammo, recipes, bags, weapons, armor, repair). New "Vendors" view with a filter – click to start the Navi. With "Share vendor finds" (Options › Sharing) the guild fills the directory together.
- Dungeons page: the "Trips" switch no longer slides under the dungeon card; "Also open for" shows as many names as fit (full list on hover); the data credit is no longer cut off.
- Navi to dungeon entrances: "To entrance" on the dungeon card. Classic dungeons start with approximate entrances; every dungeon you enter is remembered exactly (and shared with "Share dungeon progress"). Other continent? The Navi leads you to the zeppelin or ship first.
- Options › Modules is now a checkbox list: every module and its single features can be switched on or off (e.g. quest icons, quest givers, vendor directory, buff reminder, talent notice, guild map search). A module switched off no longer starts at all after reloading.
- Guild map search on the world map is readable again in the book look (own dark box) and sits reliably on top of the map.
- "What's on in the guild": a profession rank you can learn now ("Fishing: Journeyman") gets a "Navi" button to the nearest trainer who teaches that rank. Trainers you talk to remember which ranks they teach. These ranks are shared with the guild (with "Share recipes") and shown in Navi › Trainers ("teaches Journeyman, Expert"); the filter can show only trainers known to teach a rank.
- Class page › Trainer: instead of just "Level 18", it now shows what comes next ("Then: Renew (Rank 3), Heal …"), or what you can learn right now. Hover for the full list by level. Guild Trip remembers this from your last visit to the class trainer.
- Class guide reworked for all 9 classes and 27 specs, based on the current WoW Forever guides: own combat bar per spec, order of play including procs (e.g. Missile Barrage, Heating Up, Fingers of Frost, Nightfall, Maelstrom Weapon) and the buffs to have up, dungeon and raid versions, and a talent plan for levels 10–60 for every spec (new Forever talents included, every row unlocked in time).
- Play style picker on the Class page: hover a style to see its pros and cons. (The old picker in Options only ever showed "automatic" – fixed.)
- Dungeon/raid: hover "Stats" to see which food, elixir and potion fit your role.
- Race tips for all races including Alliance and Skyborne (passive racials), class tips now rotate.
- "Set up bars" now also swaps two macros onto their right places when both spells are in the plan; a macro that stays is named in chat. Rogue: Pick Pocket is now labeled "Steal".
- Starter pack: trainers, vendors, quest givers and dungeon entrances found by Guild Trip players ship with the add-on (growing with every version).

**Deutsch**
- Die Buff-Erinnerung achtet jetzt auch auf deinen Begleiter: Jäger bekommen „Tier rufen“, „Tier wiederbeleben“, wenn es gestorben ist, und „Tier füttern“, wenn es unglücklich ist; Hexenmeister einen Dämon (Leerwandler mit Seelensplitter, sonst Wichtel); Magier mit Wasserelementar-Talent ihren Elementar. Klick aufs Symbol wirkt den Zauber – nur außerhalb des Kampfes, nicht im Flug oder auf dem Reittier.
- Quest-Seite: Sieh, wer in deiner Gilde dieselbe Quest hat. „Quests teilen“ in Optionen › Teilen einschalten – die Liste bekommt eine Spalte GILDE, die Details zeigen den Fortschritt jedes Mitglieds („Thrall 5/8, Rehgar fertig“). Kennt das Spiel für eine deiner Quests keinen Ort, nutzt das Navi den Ort eines Gildenmitglieds. Geteilt wird nur mit eigenem Häkchen, gespeichert wird nichts.
- Gruppe für Elite-Quests: Auf der Quest-Seite haben Elite- und Gruppenquests einen Knopf „Gruppe suchen“. Dein Gesuch erscheint unter Dungeons › Gruppen; Gildenmitglieder mit derselben Quest bekommen einen Hinweis im Chat und das „!“ am Minimap-Knopf.
- Quest-Symbole auf Weltkarte und Minimap: Goldring mit Punkt = Zielgebiet, Ring mit Haken = hier abgeben. Maus drüber zeigt den Fortschritt, Klick startet das Navi. Abschaltbar in Optionen › Spielhilfen › Navi.
- Questgeber („!“): Guild Trip merkt sich, wo du neue Quests angeboten bekommen hast (mit „Quests teilen“ auch die Funde deiner Gilde), und zeigt dort ein „!“ auf Karte und Minimap – nur für Quests, die du noch nicht hattest und die zu deiner Stufe passen. Maus drüber zeigt die Quests, Klick startet das Navi. Automatisch aus, wenn Questie installiert ist (das zeigt eigene).
- Druide: Katzen- und Bärenleiste. Neue Ansicht „Gestalten“ auf der Klassen-Seite zeigt beide Leisten mit Ablauf; „Leisten einrichten“ belegt jetzt auch die Katzenleiste (Plätze 73–84) und Bärenleiste (97–108), samt Forevers neuen Fähigkeiten (Machtverschiebung, Urtümlicher Biss, Wilde Attacke, Aufschlitzen), sobald gelernt. Krieger-Haltungsleisten bleiben unberührt.
- Leistung: Berufe- und Klassen-Seite öffnen deutlich schneller und hängen nicht mehr – Gegenstandsnamen werden nur einmal angefragt, Auffrischungen gebündelt, die Buff-Erinnerung liest nicht mehr bei jeder Aura-Änderung Zauberbuch und Talentbaum neu, die Quest-Ortssuche hört auf, sobald jede Quest einen Ort hat.
- Verträgt sich besser mit Karten-Addons (z. B. OpenMaps): Die Gilden-Kartensuche startet eingeklappt und bleibt auf der Ebene der Karte, Kartensymbole liegen nicht mehr über anderen Fenstern.
- Navi › Lehrer: Auswahl, welche Lehrer gezeigt werden – Klassenlehrer, alle Berufe oder ein bestimmter Beruf, Waffenlehrer, Sonstige. Die Wahl wird gemerkt.
- Händler-Verzeichnis in der Navi: Jeder Händler, den du öffnest, wird mit Ort und Angebot gemerkt und in Gruppen sortiert (Phiolen, Faden & Farbstoffe, Handwerkswaren, Essen & Trinken, Reagenzien, Munition, Rezepte, Taschen, Waffen, Rüstung, Reparieren). Neue Ansicht „Händler“ mit Auswahl – Klick startet das Navi. Mit „Händler-Funde teilen“ (Optionen › Teilen) füllt die Gilde das Verzeichnis gemeinsam.
- Dungeon-Seite: Der Umschalter „Ausflüge“ rutscht nicht mehr unter die Dungeon-Karte; „Auch offen bei“ zeigt so viele Namen, wie passen (alle beim Drüberfahren); die Quellenangabe wird nicht mehr abgeschnitten.
- Navi zum Dungeon-Eingang: „Zum Eingang“ auf der Dungeon-Karte. Classic-Dungeons haben ungefähre Startwerte; jeden Dungeon, den du betrittst, merkt sich Guild Trip genau (und teilt ihn mit „Dungeon-Fortschritt teilen“). Anderer Kontinent? Das Navi führt erst zum Zeppelin oder Schiff.
- Optionen › Module ist jetzt eine Häkchen-Liste: Jedes Modul und seine Einzelfunktionen lassen sich an- und ausschalten (z. B. Quest-Symbole, Questgeber, Händler-Verzeichnis, Buff-Erinnerung, Talent-Hinweis, Gildensuche auf der Karte). Ein ausgeschaltetes Modul startet nach dem Neuladen gar nicht mehr.
- Die Gildensuche auf der Weltkarte ist im Buch-Aussehen wieder lesbar (eigener dunkler Kasten) und liegt zuverlässig über der Karte.
- „In der Gilde los“: Eine jetzt lernbare Berufsstufe („Angeln: Geselle“) bekommt einen Knopf „Navi“ zum nächsten Lehrer, der diese Stufe lehrt. Lehrer, die du ansprichst, merken sich, welche Stufen sie lehren. Diese Stufen gehen mit „Rezepte teilen“ an die Gilde und stehen in Navi › Lehrer („lehrt Geselle, Experte“); die Auswahl kann nur Lehrer zeigen, die eine Stufe nachweislich lehren.
- Klassen-Seite › Lehrer: statt nur „Stufe 18“ steht jetzt da, was dann kommt („Dann: Erneuerung (Rang 3), Heilung …“) bzw. was du gerade lernen kannst. Maus drüber zeigt alles nach Stufe. Guild Trip merkt sich das beim letzten Besuch beim Klassenlehrer.
- Klassen-Ratgeber für alle 9 Klassen und 27 Ausrichtungen neu, nach den aktuellen WoW-Forever-Guides: eigene Kampfleiste je Ausrichtung, Ablauf mit Auslösern (z. B. Geschosssalve, Aufwärmen, Eisige Finger, Einbruch der Nacht, Waffe des Mahlstroms) und den Buffs vorab, Dungeon- und Raid-Varianten sowie ein Talentplan Stufe 10–60 für jede Ausrichtung (inkl. neuer Forever-Talente, jede Reihe rechtzeitig frei).
- Spielstil-Auswahl auf der Klassen-Seite: Maus über einen Stil zeigt Vor- und Nachteile. (Die alte Auswahl in den Optionen zeigte nur „automatisch“ – behoben.)
- Dungeon/Raid: Maus über „Werte“ zeigt passendes Essen, Elixier und Trank für deine Rolle.
- Volks-Tipps für alle Völker inkl. Allianz und Himmelsgeborene (passive Volksfähigkeiten), Klassen-Tipps wechseln sich ab.
- „Leisten einrichten“ tauscht jetzt auch zwei Makros auf ihre richtigen Plätze, wenn beide Zauber im Plan stehen; ein Makro, das liegen bleibt, wird im Chat genannt. Schurke: Taschendiebstahl heißt jetzt „Stehlen“.
- Startpaket: Lehrer, Händler, Questgeber und Dungeon-Eingänge, die Guild-Trip-Spieler gefunden haben, kommen mit dem Addon (wächst mit jeder Version).
```

---

## 0.6.4-alpha (gebaut 14.11.2026)

```
## 0.6.4-alpha – Quests and travel legs

**English**
- **New tab "Quests":** all quests in your log with level, progress for every objective and an "(Elite)" mark for group quests. Finished quests are green and listed first.
- **Navi to your quests:** "Navi" points the golden arrow to the quest objective – or to the turn-in once the quest is done. The location comes straight from the game, also for quests in other zones and on the other continent.
- **Travel in legs:** if your target is on the other continent, the arrow first leads you to the nearest zeppelin or boat ("Leg 1") and switches to the real target automatically once you arrive.

**Deutsch**
- **Neuer Reiter „Quests“:** alle Quests aus deinem Log mit Stufe, Fortschritt für jedes Ziel und „(Elite)“ bei Gruppenquests. Fertige Quests sind grün und stehen oben.
- **Navi zu deinen Quests:** „Navi“ lässt den goldenen Pfeil zum Questziel zeigen – oder zur Abgabe, wenn die Quest erledigt ist. Der Ort kommt direkt aus dem Spiel, auch für Quests in anderen Gebieten und auf dem anderen Kontinent.
- **Reisen in Etappen:** Liegt dein Ziel auf dem anderen Kontinent, führt dich der Pfeil zuerst zum nächsten Zeppelin oder Schiff („Etappe 1“) und schaltet nach der Ankunft von selbst auf das eigentliche Ziel um.
```

---

## 0.6.3-alpha (gebaut 14.11.2026)

```
## 0.6.3-alpha – Readable again, new logo

**English**
- New logo: crossed axes on a shield with a GT medallion.
- Fixed: in the Blizzard look many texts turned dark brown/red after switching pages and were hard to read.
- Navi arrow: lines below the arrow no longer overlap with long target names, and all text has an outline so it stays readable on bright ground.
- Golden player arrow now only replaces the minimap icon; the world map (and map addons like OpenMap) keep their own arrow.

**Deutsch**
- Neues Logo: gekreuzte Äxte auf einem Schild mit GT-Medaillon.
- Behoben: Im Blizzard-Aussehen wurden nach einem Seitenwechsel viele Texte dunkelbraun/-rot und waren kaum lesbar.
- Navi-Pfeil: Die Zeilen unter dem Pfeil überdecken sich bei langen Zielnamen nicht mehr, und alle Texte haben einen Rand – gut lesbar auch auf hellem Boden.
- Der goldene Spielerpfeil ersetzt nur noch das Symbol auf der Minimap; die Weltkarte (auch Karten-Addons wie OpenMap) behält ihren eigenen Pfeil.
```

---

## 0.6.2-alpha (gebaut 14.11.2026)

```
## 0.6.2-alpha – Guild trips

**English**
- **New: guild trips** (Dungeons tab → "Trips"). Plan a dungeon trip with day, time and meeting point (the spot where you stand when you announce it). Your guild sees it right away and can sign up with their role ("I'm coming", "Maybe", "Sign off"). The leader gets a notice for every sign-up, and "Navi to meeting point" points everyone there.
- **Trip prep:** for each dungeon quest you see who carries it (has it in their quest log and can share it in the dungeon), which quests nobody has picked up yet (click a quest = navi to the quest giver) and who is still missing a prerequisite. One copy per group is enough – only prerequisites and class quests are needed by everyone. Only members who share their dungeon progress (Options → Sharing) are included.
- **Class guide checked against real Forever data:** every class now knows the new talent abilities Forever added (e.g. Arcane Blast, Ice Lance, Incinerate, Holy Shock, Wild Growth, Riptide, Mutilate). They get a spot from key 9 onwards and only appear once you have learned the talent.
- **Racial abilities (Horde):** active racials get their own spot on key 12 (bar 1 cooldown, bar 2 emergency, bar 3 utility). If you already have them somewhere on your bars, they stay where they are. Passive racials appear as a tip.
- Fixed: setting up the bars could put spells on the wrong keys when a plan skips spots.

**Deutsch**
- **Neu: Gildenausflüge** (Reiter Dungeons → „Ausflüge“). Plane einen Dungeon-Ausflug mit Tag, Uhrzeit und Treffpunkt (die Stelle, an der du beim Ankündigen stehst). Die Gilde sieht ihn sofort und meldet sich mit ihrer Rolle an („Ich komme“, „Vielleicht“, „Abmelden“). Der Leiter bekommt zu jeder Anmeldung einen Hinweis, „Navi zum Treffpunkt“ führt alle hin.
- **Reisevorbereitung:** Für jede Dungeon-Quest siehst du, wer sie trägt (hat sie im Questlog und kann sie im Dungeon teilen), welche Quest noch niemand geholt hat (Klick auf die Quest = Navi zum Questgeber) und wem noch eine Vorquest fehlt. Eine Quest reicht pro Gruppe – nur Vorquests und Klassenquests braucht jeder selbst. Berücksichtigt werden Mitglieder, die ihren Dungeon-Fortschritt teilen (Optionen › Teilen).
- **Klassen-Ratgeber mit echten Forever-Daten geprüft:** Jede Klasse kennt jetzt die neuen Talent-Fähigkeiten von Forever (z. B. Arkanschlag, Eislanze, Verbrennen, Heiliger Schock, Wildwuchs, Springflut, Verstümmeln). Sie bekommen einen Platz ab Taste 9 und erscheinen erst, wenn du das Talent gelernt hast.
- **Volksfähigkeiten (Horde):** Aktive Volksfähigkeiten bekommen ihren eigenen Platz auf Taste 12 (Leiste 1 Stärkephase, Leiste 2 Notfall, Leiste 3 Hilfe). Liegen sie schon irgendwo auf deinen Leisten, bleiben sie dort. Passive erscheinen als Tipp.
- Behoben: „Leisten einrichten“ konnte Zauber auf falsche Tasten legen, wenn ein Plan Plätze auslässt.
```

---

## 0.6.1-alpha (gebaut 14.11.2026, Stand Buch 14)

```
## 0.6.1-alpha – Class guide for all classes

**English**
- The class guide now covers all classes: Warrior, Rogue, Hunter, Mage, Warlock, Paladin, Shaman and Druid join the Priest – with suggested bars (combat, emergency, utility), flow, stat priority, buffs and tips for all three specs. Talent plans for these classes will follow.
- The flow below bar 1 is now shown as icons with arrows instead of key numbers.
- Calendar overhaul: event icons instead of cut-off names, running WoW events as a thin bar, day view with full names, "Coming up" also shows when events start or end, filters with colour legend (WoW events, guild, own, resets) and a "Create event" button that opens Blizzard's calendar.
- Dungeons and Groups are now one tab: switch between "Dungeons" and "Groups (n)" at the top left. "Find group", chat notices and the minimap "!" open the groups view directly.
- New page Options → Sharing: every switch for what Guild Trip shares with your guild (position, dungeon progress, recipes, spell data) in one place.
- Alliance: the navigation tip for other continents now names Alliance ships instead of Horde zeppelins, and the trainer directory has its own list of Alliance trainers (Stormwind, Ironforge, Darnassus; approximate positions until a guild member visits them).
- New guild page: guild name, members, online count and message of the day at the top; "Online now" with class icons, level and zone (click = navi to members who share their position, right-click = whisper); "Going on in the guild" with upcoming guild events, group requests and due trainer visits.
- New navi page: current target with distance and travel tip at the top; pick a target from the guild, trainers (your class trainer first) or your known flight masters, nearest first; arrow settings in one line at the bottom.
- Preview: new look "Old book" (Options → Display → Look): the whole window becomes an open book – worn leather cover with blind tooling, two aged parchment pages with a centre fold (start page with an illuminated initial, wax-seal link and table of contents), a thumb index of leather tabs, an old-print typeface (IM FELL English), buttons as ink links, section headings with ornamental rules, parchment drop-down menus, every page laid out as a two-page spread (guild list like a ledger across both pages) and fully readable lists. The daily overview and notices become loose sheets of parchment.
- New page Options → Game aids: all settings of the class guide (spec, situation, buff reminder, automatic talents, keep bars up to date), the navigation arrow and the group finder (role, notices) in one place. All sharing switches are now only in Options → Sharing.
- Sounds: page turning, opening/closing the book, ticking boxes and seal links use matching in-game sounds (switch: menu sounds). /trip klang plays them all as a preview.
- Fixed: the checkbox "Keep bars up to date automatically" appeared next to the minimap.
- Fixed: spending talent points no longer shows a red error message.

**Deutsch**
- Der Klassen-Ratgeber gilt jetzt für alle Klassen: Krieger, Schurke, Jäger, Magier, Hexenmeister, Paladin, Schamane und Druide kommen zum Priester dazu – mit Leisten-Vorschlag (Kampf, Notfall, Hilfe), Ablauf, Werte-Reihenfolge, Buffs und Tipps für alle drei Ausrichtungen. Talentpläne für diese Klassen folgen.
- Der Ablauf unter Leiste 1 erscheint jetzt als Symbole mit Pfeilen statt als Tastennummern.
- Kalender überarbeitet: Event-Symbole statt abgeschnittener Namen, laufende WoW-Events als dünner Streifen, Tagesansicht mit vollen Namen, „Demnächst“ zeigt auch, wann Events beginnen oder enden, Filter mit Farblegende (WoW-Events, Gilde, Eigene, Resets) und ein Knopf „Termin erstellen“, der Blizzards Kalender öffnet.
- Dungeons und Gruppen sind jetzt ein Reiter: oben links zwischen „Dungeons“ und „Gruppen (n)“ umschalten. „Gruppe suchen“, Chat-Hinweise und das „!“ an der Minimap öffnen direkt die Gruppen-Ansicht.
- Neue Seite Optionen → Teilen: alle Schalter dafür, was Guild Trip mit deiner Gilde teilt (Position, Dungeon-Fortschritt, Rezepte, Zauberdaten), an einem Ort.
- Allianz: Der Navi-Tipp für andere Kontinente nennt jetzt Allianz-Schiffe statt Horde-Zeppeline, und das Lehrer-Verzeichnis hat eine eigene Liste mit Allianz-Lehrern (Sturmwind, Eisenschmiede, Darnassus; Positionen ungefähr, bis ein Gildenmitglied sie besucht).
- Neue Gilde-Seite: oben Gildenname, Mitglieder, Online-Zahl und Nachricht des Tages; „Jetzt online“ mit Klassensymbol, Stufe und Gebiet (Klick = Navi zu Mitgliedern, die ihre Position teilen, Rechtsklick = anflüstern); „In der Gilde los“ mit nächsten Gildenterminen, Gruppengesuchen und fälligen Lehrerbesuchen.
- Neue Navi-Seite: oben das aktuelle Ziel mit Entfernung und Reisetipp; Ziele aus Gilde, Lehrern (eigener Klassenlehrer zuerst) oder bekannten Flugmeistern wählen, die nächsten zuerst; Pfeil-Einstellungen unten in einer Zeile.
- Probe: neues Aussehen „Altes Buch“ (Optionen → Darstellung → Aussehen): das ganze Fenster wird ein aufgeschlagenes Buch – abgegriffener Ledereinband mit Blindprägung, zwei gealterte Pergamentseiten mit Falz (Startseite mit Initiale, Wachssiegel-Link und Inhaltsverzeichnis), ein Daumenregister aus Lederreitern, alte Druckschrift (IM FELL English), Knöpfe als Tintenlinks, Überschriften mit Zierlinie, Auswahlmenüs aus Pergament, jede Seite als Doppelseite (Gildenliste wie ein Kassenbuch über beide Seiten) und vollständig lesbare Listen. Tagesüberblick und Hinweise werden lose Pergamentblätter.
- Neue Seite Optionen → Spielhilfen: alle Einstellungen des Klassen-Ratgebers (Ausrichtung, Situation, Buff-Erinnerung, Talente automatisch, Leisten aktuell halten), des Navi-Pfeils und des Gruppenfinders (Rolle, Hinweise) an einem Ort. Alle Teilen-Schalter stehen nur noch unter Optionen → Teilen.
- Klänge: Umblättern, Buch öffnen/schließen, Häkchen und Siegel-Links mit passenden Klängen aus dem Spiel (Schalter: Menüklänge). /trip klang spielt alle zur Probe vor.
- Behoben: Das Häkchen „Leisten automatisch aktuell halten“ erschien neben der Minimap.
- Behoben: Beim Setzen von Talentpunkten erscheint keine rote Fehlermeldung mehr.
```

---

## 0.6.0-alpha (Paket gebaut: dist/GuildTrip_0.6.0-alpha_CurseForge.zip)

```
## 0.6.0-alpha – English interface

**English**
- Guild Trip now speaks English: the whole interface (home, calendar, guild, guild map, Navi, dungeons, groups, professions, class guide, options, chat messages) is translated.
- New option "Sprache / Language" (Options → More settings): Automatic (follows your game language), Deutsch or English. Changing it asks to reload the interface.
- New: situations for the class guide – Levelling, Dungeon, Raid (automatic in instances): flow, stats and tips change, your bar spots stay the same.
- New: learning order at your class trainer – spells sorted by your plan (combat first), with costs and your gold; "Learn recommended" buys them after a confirmation.
- New: talent points by plan – a notice when a point is free and a "Spend next point" button (one point, with confirmation); fully automatic only if you tick it.
- New: buff reminder above your bars (out of combat): shows missing or expiring buffs – buffs from other players count – click an icon to cast it.
- With the English interface, dungeon names are shown in English even on a German game client. Quest titles, profession and recipe names come from the game and follow your game language.

**Deutsch**
- Guild Trip spricht jetzt auch Englisch: die ganze Oberfläche (Startseite, Kalender, Gilde, Gildenkarte, Navi, Dungeons, Gruppen, Berufe, Klassen-Ratgeber, Optionen, Chatmeldungen) ist übersetzt.
- Neue Option „Sprache / Language“ (Optionen → Weitere Einstellungen): Automatisch (folgt der Spielsprache), Deutsch oder English. Nach dem Wechsel fragt Guild Trip, ob die Oberfläche neu geladen werden soll.
- Neu: Situationen im Klassen-Ratgeber – Leveln, Dungeon, Raid (in Instanzen automatisch): Ablauf, Werte und Tipps passen sich an, die Plätze auf deinen Leisten bleiben gleich.
- Neu: Lern-Reihenfolge beim Klassenlehrer – Zauber nach deinem Plan sortiert (Kampf zuerst), mit Kosten und deinem Gold; „Empfohlene lernen“ kauft sie nach Rückfrage.
- Neu: Talentpunkte nach Plan – Hinweis bei freiem Punkt und Knopf „Nächsten Punkt setzen“ (ein Punkt, mit Rückfrage); ganz automatisch nur per Häkchen.
- Neu: Buff-Erinnerung über den Leisten (außerhalb des Kampfes): zeigt fehlende oder bald auslaufende Buffs – Buffs von anderen Spielern zählen mit – Klick aufs Symbol wirkt den Buff.
- Mit englischer Oberfläche erscheinen Dungeon-Namen auch auf einem deutschen Spiel auf Englisch. Questtitel, Berufs- und Rezeptnamen kommen aus dem Spiel und folgen der Spielsprache.
```

---

## 0.5.4-alpha (Paket gebaut: dist/GuildTrip_0.5.4-alpha_CurseForge.zip, enthält 0.5.3)

```
## 0.5.4-alpha

**English**
- New tab "Klasse" – class guide, priest first:
  - Suggested action bars: bar 1 combat (keys 1–8), bar 2 emergency & healing, bar 3 utility. Fixed spots; spells you learn later keep their place free.
  - "Leisten einrichten" sets up your bars (out of combat, after confirmation), "Rückgängig" restores them. Macros are never touched – a macro for a planned spell is used. Unplanned class spells leave your bars and are listed for experimenting.
  - Talent tree with suggested order and the next point highlighted; next trainer visit, stat priority, one short tip.
- New for all classes: newly learned ranks replace the previous highest rank on all bars automatically (after combat; macros and lower ranks stay; can be switched off).
- New: `/trip bug` – ready-to-copy bug report (no names). Paste it into the comments.
- Optional: "Zauberdaten teilen" sends your spells and talents (no names) to the Guild Trip developer in your guild to help build guides for more classes.
- Smaller saved-data file; `/trip help` only shows player commands.

⚠️ Interface currently German only – English is coming with 0.6.0.

**Deutsch**
- Neuer Reiter „Klasse“ – Klassen-Ratgeber, zuerst Priester:
  - Vorschlag für die Aktionsleisten: Leiste 1 Kampf (Tasten 1–8), Leiste 2 Notfall & Heilung, Leiste 3 Hilfe. Feste Plätze; später gelernte Zauber halten ihren Platz frei.
  - „Leisten einrichten“ richtet die Leisten ein (außerhalb des Kampfes, nach Rückfrage), „Rückgängig“ holt die alte Belegung zurück. Makros werden nie angerührt – ein Makro für einen eingeplanten Zauber wird genutzt. Nicht eingeplante Klassenzauber kommen von den Leisten und stehen zum Ausprobieren auf der Seite.
  - Talentbaum mit vorgeschlagener Reihenfolge und markiertem nächsten Punkt; nächster Lehrerbesuch, Werte-Reihenfolge, ein kurzer Tipp.
- Neu für alle Klassen: Neu gelernte Ränge ersetzen auf allen Leisten automatisch den bisher höchsten Rang (nach dem Kampf; Makros und niedrigere Ränge bleiben; abschaltbar).
- Neu: `/trip bug` – fertiger Fehlerbericht zum Kopieren (ohne Namen). Einfach in die Kommentare einfügen.
- Freiwillig: „Zauberdaten teilen“ schickt deine Zauber und Talente (ohne Namen) an den Guild-Trip-Entwickler deiner Gilde, damit Ratgeber für weitere Klassen entstehen.
- Kleinere Speicherdatei; `/trip hilfe` zeigt nur noch Spielerbefehle.
```

---

## 0.5.2-alpha (Paket gebaut: dist/GuildTrip_0.5.2-alpha_CurseForge.zip)

```
## 0.5.2-alpha

**English**
- Choices are now real dropdown menus: profession filter, trainer type, group role and arrow style.
- On/off settings are now checkboxes: share recipes, share progress, group notifications, lock arrow, golden player arrow.

⚠️ Interface currently German only.

**Deutsch**
- Auswahlen sind jetzt echte Dropdown-Menüs: Beruf-Filter, Lehrer-Art, Gruppenrolle und Pfeil-Aussehen.
- An/Aus-Einstellungen sind jetzt Häkchen: Rezepte teilen, Fortschritt teilen, Gruppen-Hinweise, Pfeil festsetzen, goldener Spielerpfeil.
```

---

## 0.5.1-alpha (erste öffentliche Datei)

```
## 0.5.1-alpha – First public alpha

⚠️ Interface currently German only.

**English**
- Calendar as a month sheet with calendar weeks, world events, guild events and reminders
- Guild: member list, guild map, guide arrow to members (opt-in)
- Dungeons: all Forever dungeons with quests, prerequisites, class quests and a guild-only group finder
- Professions: guild recipe search, ask crafters, trainer directory

Command: /trip – bugs and feature requests welcome in the comments!

**Deutsch**
- Kalender als Monatsblatt mit Kalenderwochen, WoW-Events, Gildenterminen und Erinnerungen
- Gilde: Mitgliederliste, Gildenkarte, Navi-Pfeil zu Mitgliedern (nur mit Freigabe)
- Dungeons: alle Forever-Dungeons mit Quests, Vorquests, Klassenquests und gildeninternem Gruppenfinder
- Berufe: Rezeptsuche in der Gilde, Handwerker anfragen, Lehrer-Verzeichnis

Befehl: /trip – Fehler und Wünsche gern in die Kommentare!
```
