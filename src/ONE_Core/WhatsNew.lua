-- Guild Trip: "Neu in dieser Version" beim Einloggen (einmal je Version) + Hinweis aufs Teilen.
-- Guild Trip lebt davon, dass alle etwas teilen (Position, Rezepte, Quests, Funde). Standardmaessig ist alles aus –
-- darum zeigt dieses Fenster die Teilen-Haekchen gleich mit und bietet "Alles einschalten" an.
-- Ist nach dem Fenster noch etwas aus, kommt bei jedem Einloggen ein kurzer Chat-Hinweis (/trip teilen).
local _, ONE = ...
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end

local WhatsNew = {}
ONE.WhatsNew = WhatsNew

-- Neuigkeiten je Version (kurz, fuer Spieler). Neue Versionen oben ergaenzen.
WhatsNew.notes = {
    ["1.0.8"] = {
        "Quest-Führung mit Questdaten vom 15. Dezember; keine Stoff-Spenden mehr, um Stufe 59 ohne passende Quest geht es zum Monster hauen",
        "Navi-Pfeil: neues Wegenetz vom 12. Dezember – etwas kürzere Wege, bessere Laufwege in Städten",
        "Neue Seite Gilde › Bankrechte: alle Ränge und Fächer der Gildenbank in einer Tabelle (/trip bankrechte)",
        "Dungeons › Bosse & Beute jetzt für alle neun Forever-Dungeons; Ausrüstung auf deinem Weg kennt ihre Beute",
        "Raid-Skillungen aller Klassen nach der Raid-Öffnung geprüft und angepasst",
    },
    ["1.0.7"] = {
        "Etwas geht nicht? /trip bug sagt sofort, ob Guild Trip beteiligt war – oder welches andere Addon",
        "Keine roten Fehlerfenster mehr aus Guild Trip: eine ruhige Zeile im Chat, Einzelheiten in /trip bug",
        "Einzelne Teile von Guild Trip abschalten statt alles zu entfernen: Optionen › Allgemein › Teile von Guild Trip",
        "/trip leistung sagt in einem Satz, ob Guild Trip rechnet – und welches Addon am meisten",
        "Neue Figuren teilen von Anfang an mit der Gilde (deine bisherigen Einstellungen bleiben, wie sie sind)",
        "Grafik für deinen Rechner: Fenster mit Countdown beim Messen; Rückfragen von Guild Trip erscheinen immer vorn",
        "Wer dich wiederbelebt, bekommt automatisch ein /danke (Optionen › Klasse, auch ohne automatisches Annehmen)",
    },
    ["1.0.6"] = {
        "Quest-Führung mit frischen Questdaten (Stand 9. Dezember): fast 300 neue Quests, viele Zielorte korrigiert",
        "Quest-Führung bleibt im Gebiet, bis dort alle passenden Quests erledigt sind – kein Hin-und-her-Fliegen mehr",
        "Flugpunkte in der Mondlichtung, Gastwirte an der richtigen Stelle",
    },
    ["1.0.5"] = {
        "Neuer Reiter Klassisch (Sanduhr): Legacy-Punkte, was als Nächstes kommt, Herausforderungen, Bäume – und wer aus der Gilde was schon hat",
        "Klassisch › Erkunden: welche Orte dir für „Azeroth entdecken“ noch fehlen, mit Pfeil hin",
        "Navi › Sammeln: wo es Kräuter und Erze gibt, farbig nach deiner Fertigkeit, Pfeil zur nächsten Fundstelle, auf Wunsch Sammelrunde",
        "Eigene Tasten für Guild Trip, aufgeräumtes Minimap-Menü",
    },
    ["1.0.4"] = {
        "Neue Version da? Guild Trip sagt es dir – über Gildenmitglieder, einmal im Chat und am Minimap-Knopf",
        "Fehler melden ohne Konto: /trip bug oder Rechtsklick auf den Minimap-Knopf › Fehler melden",
        "Selbsttest nach Forever-Patches: Guild Trip sagt Bescheid, wenn ein Patch etwas Nötiges entfernt hat",
        "Zuverlässiger: Spielmeldungen über die Textvorlagen des Spiels, Chatverlauf braucht weniger Speicher",
    },
    ["1.0.3"] = {
        "Begleitquests: Der Begleiter bekommt einen Stern über den Kopf, der Quest-Kasten sagt, bei wem du bleiben sollst – und was zu tun ist, wenn es scheitert",
        "Berufe: Vor dem Anfragen prüft Guild Trip, ob du den Gegenstand nutzen kannst (Beruf, Klasse, Rüstung) – sonst fragt es erst nach",
        "Leveln: aufgeräumte Plan-Liste (nur Questnamen, Questgeber grau dahinter), Quest-Kasten so hoch wie sein Inhalt",
        "Viele kleine Schönheitskorrekturen: Abstände, Symbole mittig, nichts rutscht mehr aus Listen oder Rahmen",
    },
    ["1.0.2"] = {
        "Quest-Führung: Lua-Fehler im Quest-Kasten nach dem Abgeben behoben",
    },
    ["1.0.1"] = {
        "Berufe: Rezepte vom Winterhauchfest zeigen ihr Minimap-Symbol nur noch, solange das Fest läuft",
    },
    ["1.0.0"] = {
        "Guild Trip 1.0 – raus aus der Alpha. Danke an alle, die getestet und Rückmeldung gegeben haben!",
        "Quest-Führung: Nach dem Abgeben oder Annehmen springen Kasten und Navi-Pfeil sofort zum nächsten Schritt; am Questgeber bleibt der Pfeil stehen",
        "Ausrüstungs-Ratgeber: „Chance bei Treffer“-Effekte von Waffen zählen jetzt mit",
        "Aufgeräumt: alter, ungenutzter Code entfernt – Guild Trip ist schlanker",
    },
    ["0.9.8-alpha"] = {
        "Links zum WoW-Forever-Arsenal: Rechtsklick auf einen Namen › „Im Arsenal ansehen“ oder /trip arsenal",
        "Ausrüstungs-Ratgeber: Werte nur gegen Untote, Dämonen oder Wildtiere zählen im Alltag nicht mehr, in Stratholme und Scholomance voll",
        "Umschalt+Klick verlinkt Gegenstände aus Ausrüstung, Berufen und Dungeon-Beute in den Chat",
        "Quest-Führung: kein Ruckeln mehr, wenn ein Questziel erfüllt ist",
        "Lua-Fehler auf der Gilden-Seite behoben",
    },
    ["0.9.7-alpha"] = {
        "Alle Seiten in einem einheitlichen Stil: Karten mit gleichem Titel, Werkzeugzeile oben, Liste links und Einzelheiten rechts",
        "Klassen-Builds für alle Klassen mit den aktuellen WoW-Forever-Guides abgeglichen (Leisten, Abläufe, Talentpläne für Leveln, Dungeon und Raid)",
        "Talente: Das nächste Talent deines Plans leuchtet blau im WoW-Talentfenster",
        "Neue Ausrüstungs-Seite wie das Charakterfenster, mit „Wohin lohnt es sich?“",
        "Quest-Führung: nimmt am Stützpunkt alle Quests an, fertige Abgaben vor Ort kommen zuerst",
        "Neu: Leitfaden „Was Guild Trip kann“ (Minimap-Menü oder /trip leitfaden)",
    },
    ["0.9.6-alpha"] = {
        "Neu: „Deine Reise“ – ein Buch über deine ganze Levelreise: Route durch die Gebiete, Stufen, Dungeons und deine Zahlen (Leveln › Tagebuch oder /trip reise)",
        "Neu: Gildenchronik (Gilde › Chronik) und „Während du weg warst“ beim Einloggen – Stufen, Dungeons und Berufe deiner Gilde",
        "Neu: Fertigkeiten – Berufe und Waffen auf einen Blick, als Fenster oder als Randleiste mit Symbolen (Minimap-Menü oder /trip skills)",
        "Quest-Kasten aufgeräumt: Ziele in normaler Schrift mit Fortschritt rechts; WoWs Questmarkierung folgt der Quest-Führung (nur noch ein Pfeil-Ziel)",
        "Auktionshaus: automatische Preisabfrage wartet, bis du eine Weile im Kaufen-Reiter bist – Einstellen bleibt ungestört",
    },
    ["0.9.5-alpha"] = {
        "Neu: Dungeon-Seite mit Bildern – alle Dungeons als Kacheln, ein Klick öffnet eine eigene Seite mit Vorquests, Quests, Bossen & Beute, empfohlenen Stufen und Vorbereitung (Essen, Elixier, Trank)",
        "Neu: Optionen › Grafik › „Für deinen Rechner“ – passende Grafik und Bildraten-Grenze für deine Grafikkarte, mit „Wie vorher“ zum Zurücknehmen",
        "Talente: Knopf „Talente bestätigen“ auf der Klasse-Seite; alle Talentpläne gegen die aktuellen Talentbäume geprüft und korrigiert",
        "Navi: Wegenetz aus den neuesten Laufkarten neu gebaut (Höhlen, Tunnel, bessere Straßen, kürzere Umwege)",
        "Auktionshaus: Preise holen stört das Einstellen nicht mehr",
    },
    ["0.9.4-alpha"] = {
        "Neu: Ablauf-Leiste – dein Kampfablauf als Symbole samt Taste, frei verschiebbar, passend zu Stufe, Spielstil und Situation (einschalten unter Optionen › Klasse › Leisten)",
        "Klassen an Forever 1.60.1.71309 angepasst: neue Gleichgewicht-Talentpläne, Frost-Magier mit Eislanze auf Taste 2, Feuer- und Frostzauberschutz für alle Magier",
        "Quest-Kasten: Knopf zum Benutzen des Quest-Gegenstands; eine angefangene Quest bleibt oben, bis ihr Ziel erledigt ist",
        "Belohnungsfenster: sofort nutzbare Waffe vor einer, die man erst lernen muss",
        "Lange Auswahllisten (z. B. alle Personen bei Berufen) blättern mit dem Mausrad",
    },
    ["0.9.3-alpha"] = {
        "Begrüßung beim Einloggen: eine eigene, kurze Melodie zu deiner Klasse und „Willkommen zurück, Name!“ in Klassenfarbe (abschaltbar unter Optionen › Klänge, /trip begruessung zum Probehören)",
        "Rückmeldung aus dem Spiel: /trip feedback schickt Fehler, Wünsche und Ideen direkt an den Entwickler (in dessen Gilde)",
        "Navi-Pfeil: „Gilde in der Nähe“ erkennt Gildenmitglieder auch an der Namensplakette – auch ohne Guild Trip; dein eigener Name steht nicht mehr dabei",
        "Quest-Führung: Ruhestein und Teleport-Runen werden im neuen Spielclient richtig erkannt",
        "Belohnungsfenster: Hinweise wieder passend im Pergament-Look",
        "Chat: Quest-Links aus Questie werden echte Quest-Links; in der Randleiste öffnet ein Klick auf eine Blase mit Link direkt den Link",
    },
    ["0.9.2-alpha"] = {
        "Neue moderne Schrift (Noto Sans) in allen Guild-Trip-Fenstern – der Rest von WoW bleibt unverändert; zurück zur WoW-Schrift unter Optionen › Darstellung",
        "Listen mit gleich großer Schrift in allen Zeilen (zu lange Zeilen gekürzt, ganzer Text im Tooltip), mehr Zeilenabstand in längeren Texten",
        "Dungeons: Vorquests aus der Questdatenbank – ganze Kette mit Geber und Startgegenstand; gleichnamige Teile mit „Teil n“",
        "Dungeons: Navi führt zum nächsten offenen Schritt (Vorquest-Geber, Abgabe oder Dungeon); Hinweise der Dungeon-Quests auf Deutsch",
        "Quest-Führung: „Dungeon-Fokus“ – der Kasten zeigt nur Vor- und Dungeonquests eines Dungeons (Knopf auf der Dungeon-Seite)",
        "Quest-Führung: abgewählte Quests blockieren die Planung nicht mehr (Kasten blieb leer)",
        "Belohnungsfenster: der Guild-Trip-Hinweis überdeckt die Belohnungen nicht mehr",
        "Chat: Flüstern auffälliger – Blasen bleiben bis gelesen, rosa mit Brief, rote Zahl und WoWs Flüsterton (abschaltbar)",
    },
    ["0.9.1-alpha"] = {
        "Quest-Führung: Ruhestein (oder Teleport) und danach Fliegen wird jetzt eingeplant, wenn es schneller ist – vorher rechnete sie nach dem Ruhestein nur mit Laufen",
        "Quest-Führung: Laufwege zwischen Gebieten berücksichtigen Gebirge und Flüsse (Umwege aus dem Wegenetz)",
        "Quest-Führung: abgegebene Quests werden nie wieder vorgeschlagen, auch wenn Forever sie fälschlich erneut anbietet; „Gerade kein nächster Schritt“ deswegen behoben",
        "Quest-Führung: neue Ansicht „Abgebrochen“ – abgebrochene Quests mit Ort, wo du sie wieder bekommst, Navi und Suche; Suchfeld auch bei „Ausgelassen“",
        "Berufe: „Fehlt dir“ – Rezepte, die du noch nicht hast, mit Händler, Beute oder Truhe als Quelle und Navi; Hinweis, wenn du an einem Rezept vorbeikommst",
        "Berufe: Klick auf einen Namen zeigt alle Rezepte dieser Person; die Suche findet auch Namen",
        "Klassen-Ratgeber: „nächster Lehrer“ zeigt wieder die richtige Stufe (Ränge eines Zaubers fielen zusammen)",
        "Chat: Zeilen, die WoW selbst schreibt (Auktionshaus, /played, Stufenaufstieg …), erscheinen auch im Guild-Trip-Chat",
        "Quest-Kasten: Questtext im Tooltip zuverlässiger",
    },
    ["0.9.0-alpha"] = {
        "Kein Einfrieren mehr beim Annehmen und Abgeben von Quests: die Quest-Führung rechnet in kleinen Stücken über mehrere Bilder",
        "Navi: die Wegsuche rechnet ebenfalls in kleinen Stücken und ist deutlich schneller",
        "Belohnungsfenster: unter jeder Belohnung, ob sie besser für dich ist und was sie wert ist; darüber eine Empfehlung mit Grund – wählen musst du selbst",
        "Ausrüstung: Waffen werden als Paar verglichen – Nebenhand oder Einhandwaffe gegen deinen Zweihänder mit dem besten Gegenstück aus der Tasche, Zweihänder gegen Waffe und Nebenhand; Nebenhand-Waffen zählen mit halbem Schaden",
        "Auktionshaus: Preise holen per Knopf oder automatisch beim Öffnen (wenn älter als eine Stunde), Zeile im Tooltip, beim Händler ein Hinweis, was im Auktionshaus mehr bringt – verkauft nichts",
        "Auktionshaus-Preise werden mit der Gilde geteilt – die neuesten gewinnen",
        "Auktionshaus-Werte auch im Beutefenster, im Belohnungsfenster und auf der Ausrüstungsseite (als Quelle)",
        "Taschen voll: der Chat nennt die drei Sachen mit dem geringsten Wert – löscht nichts",
        "Berufe: „Lohnt sich das Herstellen?“ – Tooltip und /trip herstellen rechnen Zutaten gegen das Ergebnis",
        "Quest-Führung: bei vollen Taschen ist der Händler der nächste Schritt; wandernde Questgeber mit Laufweg im Navi",
        "Waffenkunde: Waffenmeister zeigen wieder alle Waffen, die sie lehren (z. B. Dolche bei Sayoc)",
        "/trip leistung zeigt Rechenzeit und Speicher je Teil von Guild Trip",
        "Fehler behoben: Lua-Fehler bei Bossrufen und Beute in Instanzen (geheime Werte von Forever); Schriftgrößen im Quest-Kasten",
    },
    ["0.8.9-alpha"] = {
        "Quest-Führung neu: Stützpunkt für Stützpunkt, live nach deiner echten Stufe statt einer festen Route; Quests bis 2 Stufen über deiner eigenen",
        "Chat: Dungeon-Namen und Abkürzungen (z. B. RFC, Todesminen) sind farbig – Tooltip mit Stufe und deinen Quests, Klick öffnet die Dungeon-Seite",
        "Chat: Kartenmarkierungen und getippte Koordinaten sind klickbar und starten das Navi; Umschalt+Klick auf die Weltkarte beim Tippen fügt einen Kartenlink ein",
        "Chat: Trennzeile im Gruppen-Reiter bei neuer Gruppe und beim Verlassen",
        "Klassen-Ratgeber: Stufen-Abläufe beim Leveln für alle Klassen und Ausrichtungen – nur Zauber, die du auf der Stufe schon hast",
        "Navi-Pfeil: neuer Glas-Stil und eine Zeile darunter mit Gilde in der Nähe und dem nächsten Ausflug",
        "Fenster: die passenden Optionen direkt im Rechtsklick-Menü (Navi-Pfeil, Quest-Kasten, Buffs, In der Nähe)",
        "Quest-Kasten: Tooltip der Questnamen zeigt Questziel und ganze Beschreibung",
        "Chat: Flüstern aus Blizzards Menüs landet im Guild-Trip-Chat; Gilden-Nachricht des Tages erscheint im Gilden-Reiter",
        "Randleiste: nach „Zum WoW-Chat“ führt die Leiste wieder zurück",
        "Dungeons: Folgequests zählen nicht mehr als Vorquests (Dungeon war fälschlich gesperrt)",
        "Fehler behoben: Lua-Fehler beim Ansprechen mancher NPCs (geheime Kennung von Forever)",
    },
    ["0.8.8-alpha"] = {
        "Quest-Führung: Sind die Quests der laufenden Runde schon im Log, wird erst die Runde im eigenen Gebiet fertig gemacht – kein Abstecher in ein anderes Gebiet und zurück",
        "/trip buffcheck nennt je Spieler den genauen Grund, warum er nicht in der Buff-Liste steht",
    },
    ["0.8.7-alpha"] = {
        "Quest-Führung: Warsongberichte und ähnliche Quests mit Zielen in einem höheren Gebiet bleiben im Log, bis die Route dorthin kommt – kein falsches „abgeben“ mehr",
        "Navi-Pfeil: Überschrift ohne „Zu“ bei Quests",
        "Chat: Link-Tooltips mit Guild-Trip-Wissen (Gegenstände und Quests), auch im WoW-Chat",
        "Randleiste: per Mausrad bis 100 Nachrichten zurückblättern, Knopf „Nach unten“ mit Zähler",
        "Gilden-Einladen-Knöpfe entfernt – Forever blockt das Einladen aus Addons",
    },
    ["0.8.6-alpha"] = {
        "Quest-Führung: Routen ohne komplette Dungeon-Läufe (nur Vorquests), Quests höchstens 5 Stufen unter dir – deutlich weniger Monsterhauen",
        "Quest-Führung: Flug zur Zeppelin-/Schiff-Abfahrt, wenn er sich lohnt; fertige Quests werden vor dem Gebietswechsel abgegeben",
        "Ausrüstung: Intelligenz und Zauberschaden zählen für Zauberer gleich, die Zeile nennt Gewinn und Verlust",
        "Chat: eigene Nachrichten im Fenster rechts, Emotes als Blase, Gegenstands-Tooltip beim Drüberfahren; Gruppe einladen bei Battle.net-Freunden",
        "Makro-Knöpfe nach „WoW-Chat ersetzen“ nicht mehr geblockt; Wappen der Randleiste bleibt beim Hinfahren stehen",
    },
    ["0.8.5-alpha"] = {
        "Chat-Randleiste: rastet an jedem Bildschirmrand und in den Ecken ein, unten über den Aktionsleisten; /trip leiste holt sie zurück",
        "Randleiste: Umriss beim Ziehen, Symbole atmen rot bei neuen Nachrichten, aktives Gespräch mit Leuchtstrich",
    },
    ["0.8.4-alpha"] = {
        "Quest-Führung als Schleife je Gebiet: alle Quests am Stützpunkt annehmen, Ziele der Reihe nach, alles abgeben – dann die nächste Runde",
        "Elite-Quests mit „GRUPPE“ im Kasten: keine Gruppe? Klick schiebt sie ans Ende der Runde, zweiter Klick nimmt sie raus",
        "Stufenlücken: einzelne Quests aus mehreren Gebieten per Flugmeister statt langem Monsterhauen; Ruhestein im Gasthaus jedes neuen Gebiets",
        "Chat: neuer Stil „Randleiste“ mit Symbolen und aufsteigenden Blasen; Gegenstands-Vorschläge beim Tippen von [",
        "Gilden-Einladen per Alt+Klick oder Wappen; Makro-Knöpfe wie /ginvite werden nicht mehr geblockt",
    },
    ["0.8.3-alpha"] = {
        "Quest-Führung: Routen für alle 46 Volk-Klasse-Paare von Forever, auch Himmelsgeborene; Questziele dort, wo die Gegner stehen",
        "Quests mit Zeitlimit: Restzeit im Kasten, Annehmen erst kurz vor dem Losgehen",
        "Kasten: Quests in derselben Gegend gemeinsam unter JETZT; Hinweis auf früher ausgelassene Quests am Weg und auf fehlende Questdaten",
        "Navi: rechnet alle 3 s neu und nimmt den kürzeren Weg; Fußspuren ohne gelbe Kreise",
        "Chat: Freundesliste mit Rechtsklick-Menü, Befehlsliste beim Tippen von /, letzte Eingaben mit Pfeiltasten, Quests per Umschalt+Klick in den Chat",
    },
    ["0.8.2-alpha"] = {
        "Quest-Führung: alle Routen neu geordnet – rund 15 % schneller bis 60, kaum noch Hin und Zurück",
        "Navi: steigt mitten auf Wegen ein und aus statt nur an festen Punkten",
        "Quest-Kasten: Quests außerhalb des Plans stehen unten in einem eigenen Abschnitt",
        "Taschen fast voll: Händler mit dem kleinsten Umweg zum nächsten Schritt",
        "Hinweis, wenn ein Geber für eine Dungeon-Quest direkt am Weg liegt",
    },
    -- Schnell-Fix nach 0.8.0: wer von 0.7.9 kommt, soll die Neuerungen von 0.8.0 trotzdem sehen
    ["0.8.1-alpha"] = {
        "Optionen: Suchfeld über allen Einstellungen, Minimap-Knopf als Schalter, alle Klänge an einem Ort",
        "Questlog: EP je Quest und Anteil an der Stufe; Erholt-EP in der Kopfzeile von Leveln",
        "Verkaufspreis im Gegenstands-Tooltip; Meine Figuren (Startseite): Gold, Stufe, Erholt und wer was in Tasche und Bank hat",
        "Navi: Lehrer mit Suchfeld, Koordinaten auf der Weltkarte, Restzeit im Flug",
        "Optionen › Allgemein › Anfragen (aus): Duelle und Einladungen von Fremden ablehnen, Wiederbelebung und Beschwörung annehmen",
        "Fix: Der Flug-Balken verschwindet nach der Landung von selbst",
    },
    ["0.8.0-alpha"] = {
        "Optionen: Suchfeld über allen Einstellungen, Minimap-Knopf als Schalter, alle Klänge an einem Ort",
        "Questlog: EP je Quest und Anteil an der Stufe; Erholt-EP in der Kopfzeile von Leveln",
        "Verkaufspreis im Gegenstands-Tooltip; Meine Figuren (Startseite): Gold, Stufe, Erholt und wer was in Tasche und Bank hat",
        "Navi: Lehrer mit Suchfeld, Koordinaten auf der Weltkarte, Restzeit im Flug",
        "Optionen › Allgemein › Anfragen (aus): Duelle und Einladungen von Fremden ablehnen, Wiederbelebung und Beschwörung annehmen",
    },
    ["0.7.9-alpha"] = {
        "Navi: Wege bevorzugen Straßen und gehen um Berge herum; richtiger Zeppelin oder richtiges Schiff zum anderen Kontinent",
        "Quest-Führung: eine feste, schnellste Route; Ziele nach dem, was noch offen ist",
        "Quest-Kasten: „Nicht im Plan“ als Abstecher mit Rückfrage",
        "Ausrüstung: nur Passendes für Klasse, Volk und Beruf; leere Plätze zeigen, was bald kommt",
    },
    ["0.7.8-alpha"] = {
        "Optionen › Grafik: versteckte Grafik-Einstellungen (Gras, Zoom, Wetter, Licht, Wasser, FPS) mit Vorlagen",
        "Chat: Antworten mit Zitat (Doppelklick auf eine Blase), fehlende WoW-Chatmeldungen im Guild-Trip-Chat",
        "Ausrüstung: Klick führt zum richtigen Ziel, „Anfragen“ bei Herstellern, die online sind; Ausrüstungs-Quests in der Route",
        "Lehrer: Unterkategorien, Ortsnamen, neutrale Lehrer markiert",
        "Keine abgeschnittenen Texte mehr – voller Text im Tooltip",
        "Schwebende Fenster: Zahnrad nur beim Drüberfahren, Rechtsklick öffnet die Einstellungen",
    },
    ["0.7.7-alpha"] = {
        "Chat: Knopf „Zum WoW-Chat“, zurück über die Sprechblase",
        "Quest-Kasten: NPC-Name bei mehreren Quests vorn, Questnamen in ihrer Farbe",
    },
    ["0.7.6-alpha"] = {
        "Quest-Führung mit festen Routen je Volk und Klasse – ein Gebiet nach dem anderen, Ziele zusammengefasst",
        "Quest-Kasten: Zahnrad öffnet eigenes Aussehen (WoW-Look, Kompakt, Minimal, Farben, Hintergrund)",
        "Ankunftsklang je Ziel-Art; eigene Questklänge wahlweise (Standard aus)",
        "Chat: mehr Farbvorlagen, eigene Blasen- und Textfarbe",
        "Fußspuren des Navis sind wieder da",
    },
    ["0.7.5-alpha"] = {
        "Chat: Battle.net-Nachrichten kommen an – Flüstern von Battle.net-Freunden mit eigenem Gespräch, antworten direkt dort",
        "Quest-Führung springt unterwegs nicht mehr um und nimmt nur Kurzes am Weg mit",
    },
    ["0.7.4-alpha"] = {
        "Neuer Chat im Messenger-Stil: Gesprächsliste, Sprechblasen, Emojis, Haken bei zugestelltem Flüstern; Einstellungen im Chat (Zahnrad)",
        "Quest-Führung plant wie eine Leveling-Route: Schleifen um Stützpunkte, fester Fahrplan, Lehrer, Flugpunkte, Ruhestein, Reisezauber",
        "Rechtsklick auf eine Quest im Kasten wählt sie ab; Weg querfeldein geradeaus (in Städten nicht)",
        "Klassen nach den Forever-Hotfixes aktualisiert; Arkan-Magier neu mit Ablauf je Stufe ab Stufe 1",
        "„Zauberdaten teilen“ bleibt angehakt; Schrott verkaufen geht wieder",
    },
    ["0.7.3-alpha"] = {
        "Dungeons: „Bosse & Beute“ – jeder Boss mit seiner Beute (Forever-Dungeons und alle klassischen), Umschalt+Klick verlinkt",
        "Chat lässt sich viel schmaler ziehen: Reiter oben, Flüstern links als Wappen; eigenes Aussehen unter Optionen › Chat",
        "ESC schließt den Chat nicht mehr; Dungeon-Quests zeigen die echte Quest-Stufe",
        "Quest-Führung: im Zielgebiet zeigt der Pfeil zum nächsten Fundort",
        "„Leisten automatisch aktuell halten“ ist jetzt standardmäßig aus (Optionen › Klasse)",
    },
    ["0.7.2-alpha"] = {
        "Raid-Skillungen für alle 27 Ausrichtungen (vorläufig bis 9.12.) und ab Stufe 60 „Raid-Vorbereitung“ unter Leveln › Ausrüstung",
        "Navi-Pfeil folgt echten Wegen auch zu Quest-Zielgebieten und sagt, wie viel Fliegen spart",
        "Chat behält seinen Verlauf nach /reload; Glas-Aussehen fertig (Häkchen, Regler, Auswahlfelder, runde Symbole)",
        "Für Buffs bedanken per WoW-Emote (Optionen › Klasse); Berufs-Links aus dem Chat merken (Optionen › Berufe, aus)",
        "Weniger Speicher; Quest-EP und Dungeon-Gegner werden still mitgeschrieben (/trip epdaten, /trip dungeondaten)",
    },
    ["0.7.1-alpha"] = {
        "Neues Aussehen „Glas“: durchsichtig, drei Spalten, runde leuchtende Symbole – Farben unter Optionen › Darstellung (Blizzard-Look bleibt wählbar)",
        "Kasten der Quest-Führung neu: Gebietszeile, „Jetzt“ groß mit Ort, Entfernung und Zeit, „Als Nächstes“ mit drei Schritten; plant mit Flugrouten",
        "Leveln › Ausrüstung und Tagebuch mit Steckbrief",
        "Buffen in der Nähe ohne Strg+V, nur Spieler in Reichweite, Klick bufft zuverlässig",
        "Hauptfenster, Chat und Kasten an jeder Kante ziehbar; schärfere Schrift",
    },
    ["0.7.0-alpha"] = {
        "Spieler in der Nähe buffen: Liste aller Spieler in Reichweite, ein Klick wirkt den Buff im passenden Rang",
        "Gilde: Questpartner in der Nähe, Hilferuf (/trip sos), Auftragsbrett (/trip auftrag), wer braucht die Beute?",
        "Quest-Führung: Gebiete am Stück, Ansicht „Gebiete“, Questgegner im Tooltip, Lager auf der Karte mit Farm-Runde",
        "Monster hauen nur, wenn es sich wirklich lohnt – mit Grund (neue Zauber, Quests, Dungeon)",
        "Dungeon-Rückblick mit Bestzeit im Gildenpass; Allianz voll unterstützt",
    },
    ["0.6.9-alpha"] = {
        "Neu: Quest-Führung für Twinks (Reiter „Leveln“) – nur Quests, die sich lohnen; Dungeon-, Klassen- und Vorquests immer",
        "Kasten „Quest-Führung“ unter der Minimap: Jetzt, Noch annehmen, Deine Quests – größer ziehen für mehr Schritte",
        "Alle Einstellungen an einem Ort: Optionen mit Bereichen je Modul",
        "Wahlweise: Quests automatisch annehmen/abgeben, reparieren, Schrott verkaufen (alles standardmäßig aus)",
        "Navi-Pfeil dreht sich fließend; 188 fehlende Begleit- und Erkundungsquests ergänzt",
    },
    ["0.6.8-alpha"] = {
        "Neuer Fensteraufbau im Blizzard-Stil: Bereiche links mit Goldsymbolen, Ansichten immer oben rechts",
        "Guild-Trip-Chat im Blizzard-Rahmen; Weg im Navi wahlweise als Fußspuren (Optionen › Spielhilfen › Navi)",
        "Questdatenbank aus QuestieDB (Forever): rund 4.900 Quests, auch neue Forever-Quests",
        "Alle Lehrer und Händler der Welt im Navi, alle Dungeon-Eingänge von Anfang an bekannt",
    },
    ["0.6.7-alpha"] = {
        "Echte Wegführung ohne Zusatz-Addon: Der Pfeil folgt Straßen und Pässen, goldene Punkte zeigen den Weg auf Minimap und Weltkarte",
        "Questdatenbank: „!“ auch bei Questgebern, bei denen du noch nie warst; Klick auf ? oder … in der Zielverfolgung startet das Navi",
        "Navi: Ankunft mit Ton, „hin und zurück“ bei Händler/Lehrer, Pfeil zur Leiche, eigene Wegpunkte (Umschalt+Klick, /way)",
        "Guild-Trip-Chat kann den WoW-Chat ersetzen (freiwillig), neues Beute-Fenster (/trip beute)",
        "Guild Trip ist jetzt freie Software (GNU GPL v3)",
    },
    ["0.6.6-alpha"] = {
        "Neuer Guild-Trip-Chat (freiwillig): Sprechblase am WoW-Chat, Reiter, Flüstern als eigene Gespräche",
        "Termine und Gildenausflüge planst und beantwortest du komplett in Guild Trip",
        "Klassen-Seite: Bewaffnung – welche Waffen du kannst und wo du sie lernst",
        "Klick auf einen Charakternamen öffnet ein Menü (Navi, Flüstern, Einladen …)",
        "Ausrüstung bewerten im Tooltip, Klassen-Ratgeber für Krieger, Paladin, Schamane nachgeschärft",
    },
}

local function Notes()
    return WhatsNew.notes[ONE.version]
end

-- Alle Teilen-Schalter, die gerade zu sehen sind
function WhatsNew:ShareOptions()
    local out = {}
    if not (ONE.UI and ONE.UI.shareOptions) then return out end
    for _, opt in ipairs(ONE.UI.shareOptions) do
        local on = (not opt.module or ONE:IsEnabled(opt.module)) and (not opt.visible or opt.visible())
        if on then out[#out + 1] = opt end
    end
    return out
end
function WhatsNew:SharesOff()
    local n = 0
    for _, opt in ipairs(self:ShareOptions()) do
        local ok, state = pcall(opt.get)
        if ok and not state then n = n + 1 end
    end
    return n
end

function WhatsNew:Build()
    if self.frame then return self.frame end
    local opts = self:ShareOptions()
    local notes = Notes() or {}
    local W = 560
    local noteH = 0
    local f = CreateFrame("Frame", "GuildTripWhatsNew", UIParent, "BackdropTemplate")
    f:SetFrameStrata("DIALOG")
    f:SetToplevel(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(self) self:StartMoving() end)
    f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
    f:SetClampedToScreen(true)
    f:SetPoint("CENTER", 0, 40)
    local bg = f:CreateTexture(nil, "BACKGROUND", nil, -7)
    bg:SetPoint("TOPLEFT", f, "TOPLEFT", 4, -4)
    bg:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -4, 4)
    bg:SetColorTexture(0.04, 0.08, 0.13, 1)
    local function Label(text, font, x, y, width, role)
        local fs = f:CreateFontString(nil, "OVERLAY", font or "GTFont_GameFontHighlight")
        fs:SetPoint("TOPLEFT", f, "TOPLEFT", x, y)
        fs:SetWidth(width or W - 44)
        fs:SetJustifyH("LEFT")
        if fs.SetWordWrap then fs:SetWordWrap(true) end
        fs:SetText(text)
        if ONE.Themes and ONE.Themes.RegisterText then ONE.Themes:RegisterText(fs, role or "text") end
        return fs
    end
    local title = Label("GUILD TRIP  |  " .. T("NEU IN %s", ONE.version or ""), "GTFont_GameFontNormal", 22, -16, W - 70, "accent")
    ONE.Widgets:CloseButton(f, "TOPRIGHT", -6, -6, function() f:Hide() end)

    local y = -46
    for _, line in ipairs(notes) do
        local bullet = Label("•  " .. T(line), "GTFont_GameFontHighlight", 26, y, W - 56)
        local h = bullet.GetStringHeight and bullet:GetStringHeight() or 18
        if type(h) ~= "number" or h < 16 then h = 18 end
        y = y - h - 6
    end
    -- Rueckmeldung (Nutzer 30.11.2026: die CurseForge-Beschreibung liest kaum jemand – das Fenster sieht jeder)
    y = y - 4
    local fb = Label(T("Fehler, Wünsche, Ideen? Jede Rückmeldung hilft: |cffffd100/trip feedback|r schickt sie direkt an den Entwickler (nur in der Gilde des Entwicklers) – oder schreib einen Kommentar auf CurseForge."),
        "GTFont_GameFontHighlightSmall", 22, y, W - 44 - 170, "soft")
    ONE.Widgets:Button(f, T("Rückmeldung schreiben"), 160, 24, "TOPRIGHT", -22, y + 2, function()
        if ONE.Feedback then ONE.Feedback:Open() end
    end)
    local fh = fb.GetStringHeight and fb:GetStringHeight() or 30
    if type(fh) ~= "number" or fh < 26 then fh = 30 end
    y = y - fh - 10
    f.checks = {}
    if #opts > 0 then
        y = y - 8
        Label(T("Teilen – damit alle etwas davon haben"), "GTFont_GameFontNormal", 22, y, W - 44, "accent")
        y = y - 26
        local intro = Label(T("Guild Trip wird besser, wenn deine Gilde zusammenlegt: Ihr seht euch auf der Karte, wisst, wer welches Rezept kann, und die Funde (Lehrer, Händler, Questgeber) landen im Startpaket für alle. Es wird nichts gesendet, solange ein Häkchen fehlt."),
            "GTFont_GameFontHighlightSmall", 22, y, W - 44, "soft")
        local h = intro.GetStringHeight and intro:GetStringHeight() or 44
        if type(h) ~= "number" or h < 20 then h = 44 end
        y = y - h - 10
        for _, opt in ipairs(opts) do
            f.checks[#f.checks + 1] = ONE.Kit:Check(f, {point = "TOPLEFT", x = 18, y = y, label = opt.label,
                tooltip = opt.tooltip and T(opt.tooltip), get = opt.get, set = opt.set})
            y = y - 26
        end
        y = y - 8
        f.all = ONE.Widgets:Button(f, T("Alles einschalten"), 190, 32, "TOPLEFT", 22, y, function()
            for _, o in ipairs(opts) do pcall(o.set, true) end
            for _, b in ipairs(f.checks) do if b.Refresh then b:Refresh() end end
            ONE:Print(T("Teilen ist an – danke! Du kannst es jederzeit unter Optionen › Teilen ändern."))
        end, "primary")
        ONE.Widgets:Button(f, T("Später"), 120, 32, "TOPLEFT", 226, y, function() f:Hide() end, "secondary")
        y = y - 42
    else
        ONE.Widgets:Button(f, T("Verstanden"), 140, 32, "TOPLEFT", 22, y - 6, function() f:Hide() end, "primary")
        y = y - 48
    end
    f:SetSize(W, -y + 14)
    if UISpecialFrames then table.insert(UISpecialFrames, "GuildTripWhatsNew") end
    ONE.Themes:RegisterWindow(f, bg, title)
    if ONE.Themes.StyleTree then ONE.Themes:StyleTree(f) end
    f:Hide()
    self.frame = f
    return f
end

function WhatsNew:Show()
    local f = self:Build()
    for _, b in ipairs(f.checks) do if b.Refresh then b:Refresh() end end
    f:Show()
end

-- Beim Einloggen: neue Version → Fenster; sonst, wenn Teilen noch aus ist → Chat-Hinweis
function WhatsNew:Check()
    if not ONE.db then return end
    -- Gilden-Teilen fuer neue Figuren (FirstRun.lua), vor allem anderen
    local FR = ONE.FirstRun
    if FR then pcall(FR.ApplyShareDefaults, FR) end
    -- Erstinstallation: Willkommensfenster statt Neuigkeiten (die Aenderungen von 1.0.x sagen Neuen nichts)
    if ONE.freshInstall and FR then
        ONE.db.seenVersion = ONE.version
        pcall(FR.Show, FR)
        return
    end
    if ONE.db.seenVersion ~= ONE.version and Notes() then
        ONE.db.seenVersion = ONE.version
        self:Show()
        return
    end
    ONE.db.seenVersion = ONE.version
    local off = self:SharesOff()
    if off > 0 then
        ONE:Print(T("%d Teilen-Funktionen sind noch aus – Guild Trip ist besser, wenn die Gilde teilt. /trip teilen öffnet die Einstellungen.", off))
    end
end

function WhatsNew:Initialize()
    if ONE.RegisterSlash then
        ONE:RegisterSlash("neu", function() WhatsNew:Show() end, T("Neuigkeiten dieser Version zeigen"))
        ONE:RegisterSlash("speicher", function()
            -- erst aufraeumen: sonst zaehlt WoW auch schon freigegebenen, noch nicht weggeraeumten Speicher mit
            local gc = rawget(_G, "collectgarbage")
            if gc then pcall(gc, "collect") end
            local line = ONE.BugReport and ONE.BugReport.MemoryLine and ONE.BugReport.MemoryLine()
            ONE:Print(line and (line:gsub("^Memory:", T("Speicher:"))) or T("Speicheranzeige ist hier nicht verfügbar."))
        end, T("Speicherbedarf von Guild Trip anzeigen"))
        ONE:RegisterSlash("teilen", function()
            if ONE.UI then ONE.UI:Navigate("sharing") end
        end, T("Teilen-Einstellungen öffnen"))
    end
    local login = CreateFrame("Frame")
    login:RegisterEvent("PLAYER_ENTERING_WORLD")
    login:SetScript("OnEvent", function(_, _, isInitialLogin, isReloadingUi)
        if not isInitialLogin or isReloadingUi or WhatsNew.started then return end
        WhatsNew.started = true
        local tries = 0
        local function Try()
            tries = tries + 1
            local blocked = (InCombatLockdown and InCombatLockdown())
                or (ONE.Welcome and ONE.Welcome.frame and ONE.Welcome.frame:IsShown())
                or (ONE.Welcome and ONE.Welcome.pendingLogin)
            if blocked and tries < 30 then C_Timer.After(3, Try) return end
            WhatsNew:Check()
        end
        C_Timer.After(5, Try)
    end)
end
