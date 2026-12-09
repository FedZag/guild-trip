local _, nav = ...
local ONE = _G.ProjectONE
-- Uebersetzung (ONE.T); ohne Sprachmodul bleibt der deutsche Text.
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end
-- Namensraum fuer das Entwickler-Addon ONE_Dev (Testwerkzeuge haengen sich hier an)
ONE.ns = ONE.ns or {}
ONE.ns.nav = nav

local function Paused()
    if ONE:IsEnabled("nav") then return false end
    ONE:Print(T("Das Navi-Modul ist pausiert (/trip modules)."))
    return true
end

local function Navi(rest)
    if Paused() then return end
    if rest == "" then
        ONE:Print(T("Navi: /trip navi <Name> | /trip navi probe | /trip navi stil | /trip navi aus | /trip navi fest | /trip navi mitte"))
        ONE:Print(T("Oder: Weltkarte öffnen (/trip map), Mitglied wählen, 'Navi zu …' klicken."))
        ONE:Print(T("Eigener Wegpunkt: Umschalt+Klick auf die Weltkarte oder /trip way 45.2 60.1 [Gebiet]."))
    elseif rest == "probe" then
        nav.Arrow:StartProbe()
    elseif rest == "stil" then
        nav.Arrow:Create()
        local style = nav.Arrow:ToggleStyle()
        ONE:Print(style == "blizzard" and T("Navi-Pfeil: Blizzard-Stil.") or style == "glass" and T("Navi-Pfeil: Glas-Stil.") or T("Navi-Pfeil: Guild-Trip-Stil (gold)."))
    elseif rest == "aus" or rest == "stop" then
        nav.Arrow:Stop(T("Navi beendet."))
    elseif rest == "fest" then
        nav.Arrow:Create()
        local locked = not nav.Arrow:Settings().locked
        nav.Arrow:SetLocked(locked)
        ONE:Print(locked and T("Navi-Pfeil festgesetzt.") or T("Navi-Pfeil kann verschoben werden."))
    elseif rest == "mitte" then
        nav.Arrow:Create()
        nav.Arrow:ResetPosition()
        ONE:Print(T("Navi-Pfeil zurück über die Spielfigur gesetzt."))
    else
        nav.Arrow:Start(rest)
    end
end

-- Einzelfunktionen (Optionen › Navi)
if ONE.RegisterFeature then
    ONE:RegisterFeature("nav.quests", {module = "nav", section = "Quest-Hilfen", order = 30, label = "Quest-Seite (Reiter Quests)", reload = true,
        tooltip = "Eigener Reiter mit deinen Quests, Fortschritt und Navi. Wirkt nach dem Neuladen."})
    ONE:RegisterFeature("nav.questMap", {module = "nav", section = "Quest-Hilfen", order = 31, label = "Quest-Symbole auf der Weltkarte",
        tooltip = "Zeigt die Zielgebiete deiner Quests auf der Weltkarte (Ring mit Punkt) und wo du fertige Quests abgibst (Ring mit Haken). Klick startet das Navi.",
        get = function() return nav.QuestPins:Settings().map end,
        set = function(on) nav.QuestPins:Settings().map = on and true or false nav.QuestPins:Refresh() end})
    ONE:RegisterFeature("nav.questMinimap", {module = "nav", section = "Quest-Hilfen", order = 32, label = "Quest-Symbole auf der Minimap",
        tooltip = "Zeigt Questziele und Abgaben deiner offenen Quests auf der Minimap.",
        get = function() return nav.QuestPins:Settings().minimap end,
        set = function(on) nav.QuestPins:Settings().minimap = on and true or false nav.QuestPins:Refresh() end})
    ONE:RegisterFeature("nav.mobInfo", {module = "nav", section = "Quest-Hilfen", order = 36, label = "Questgegner im Tooltip und an der Namensplakette",
        tooltip = "Zeigt im Tooltip eines Gegners, für welche Quest du ihn brauchst und wie weit du bist – dazu Gruppe und Gilde („Bob 7/10“). Ein kleines Symbol an der Namensplakette markiert Questgegner (gelb: du, blau: nur andere)."})
    ONE:RegisterFeature("nav.questLevels", {module = "nav", section = "Quest-Hilfen", order = 38, label = "Questlevel vor Questnamen",
        tooltip = "Zeigt die Stufe vor dem Questnamen – „[12] Die Volksmiliz“ – in der Quest-Führung, im Kasten unter der Minimap und in Quest-Links im Chat. Nur deine Anzeige: Was andere im Chat sehen, bleibt unverändert."})
    ONE:RegisterFeature("nav.questTip", {module = "nav", section = "Quest-Hilfen", order = 39, label = "Quest-Links mit Bezug zu dir",
        tooltip = "Im Tooltip eines Quest-Links (z. B. im Chat): schon erledigt oder im Questlog, passt die Stufe, EP, wo sie beginnt und wer in der Gilde sie hat. Klick auf den Link: Knopf „Navi zum Start“."})
    ONE:RegisterFeature("nav.givers", {module = "nav", section = "Quest-Hilfen", order = 33, label = "Questgeber (!) sammeln und zeigen",
        tooltip = "Merkt sich, wo du (und mit „Quests teilen“ deine Gilde) neue Quests angeboten bekommen hast, und zeigt dort ein „!“ – nur für Quests, die zu deiner Stufe passen. Ist Questie installiert, bleibt das aus, weil Questie eigene „!“ zeigt."})
    ONE:RegisterFeature("nav.giversMinimapAll", {module = "nav", section = "Quest-Hilfen", order = 34,
        -- Standard aus (Funktionen sind sonst standardmaessig an)
        get = function() return ONE.db and type(ONE.db.features) == "table" and ONE.db.features["nav.giversMinimapAll"] == true end,
        set = function(on)
            if not ONE.db then return end
            ONE.db.features = type(ONE.db.features) == "table" and ONE.db.features or {}
            ONE.db.features["nav.giversMinimapAll"] = on and true or false
        end,
        label = "Alle Questgeber auf der Minimap",
        tooltip = "Aus: Auf der Minimap stehen nur die Questgeber, die die Quest-Führung als Nächstes vorschlägt (höchstens 3, die nächsten zuerst). Alle anderen „!“ zeigt die Weltkarte. An: alle passenden Questgeber auch auf der Minimap."})
    ONE:RegisterFeature("nav.routes", {module = "nav", section = "Wegführung", order = 20, label = "Wegführung über das Guild-Trip-Wegenetz",
        tooltip = "Der Pfeil folgt vorab berechneten Laufwegen (Straßen, Brücken, Pässe) zwischen Questgebern, Lehrern, Händlern und Flugmeistern – ohne Zusatz-Addon. Ist Shortest Path Forever installiert, führt weiter dieses."})
    ONE:RegisterFeature("nav.routeDots", {module = "nav", section = "Wegführung", order = 21, label = "Weg als Punkte auf Minimap und Weltkarte",
        tooltip = "Folgt der Pfeil dem Wegenetz, zeigen goldene Punkte den Weg auf Minimap und Weltkarte, ein Ring die nächste Abbiegung."})
    ONE:RegisterFeature("nav.routeWaypoint", {module = "nav", section = "Wegführung", order = 23, label = "Nächste Abbiegung als WoW-Wegpunkt",
        tooltip = "Setzt die nächste Abbiegung als WoW-Wegpunkt – so siehst du sie auch in der Spielwelt. Einen eigenen Wegpunkt von dir überschreibt Guild Trip nicht."})
    ONE:RegisterFeature("nav.trackerNavi", {module = "nav", section = "Quest-Hilfen", order = 34, label = "Klick auf ? oder … in der Zielverfolgung startet das Navi",
        tooltip = "Klickst du in der Quest-Zielverfolgung auf das Fragezeichen oder die drei Punkte, zeigt der Pfeil zur Quest (Ziel bzw. Abgabe)."})
    ONE:RegisterFeature("nav.wowTrack", {module = "nav", section = "Quest-Hilfen", order = 35, label = "WoW-Questmarkierung folgt der Quest-Führung",
        tooltip = "WoW markiert dieselbe Quest wie JETZT in der Quest-Führung – sein Pfeil an der Minimap zeigt dann zum selben Ziel. Beim Annehmen, Reisen oder Flugpunkt holen ist WoWs Markierung aus. Klickst du selbst eine Quest in WoWs Liste an, gilt deine Wahl."})
    ONE:RegisterFeature("nav.arriveSound", {module = "nav", section = "Pfeil", order = 13, label = "Klang bei Ankunft",
        tooltip = "Kommst du am Ziel an, spielt Guild Trip einen kurzen Klang – je nach Ziel verschieden: Questgeber, Abgabe, Zielgebiet oder Flugmeister/Lehrer/Händler. Probehören: /trip klang"})
    ONE:RegisterFeature("nav.corpse", {module = "nav", section = "Pfeil", order = 14, label = "Nach dem Tod: Pfeil zur Leiche",
        tooltip = "Als Geist zeigt der Pfeil zu deiner Leiche; danach geht es zum vorherigen Ziel weiter. Aus, solange Polestar läuft (eigener Pfeil)."})
    ONE:RegisterFeature("nav.exploreChat", {module = "nav", section = "Erkunden", order = 50, label = "Neu entdeckte Orte im Chat",
        tooltip = "Entdeckst du einen Ort für „Azeroth entdecken“, steht im Chat, wie weit du im Gebiet bist – z. B. „Erkundet: Gadgetzan – Tanaris 6/20“. Welche Orte noch fehlen, zeigt Navi › Erkunden."})
    ONE:RegisterFeature("nav.exploreMap", {module = "nav", section = "Erkunden", order = 51, label = "Fehlende Orte auf der Weltkarte",
        tooltip = "Zeigt auf der Karte eines Gebiets die Orte, die dir für „Azeroth entdecken“ noch fehlen (Goldring mit Stern). Klick startet das Navi.",
        -- eigener Speicher (Standard an), damit die Karte beim Umschalten sofort neu zeichnet
        get = function() return not (ONE.db and type(ONE.db.features) == "table" and ONE.db.features["nav.exploreMap"] == false) end,
        set = function(on)
            if not ONE.db then return end
            ONE.db.features = type(ONE.db.features) == "table" and ONE.db.features or {}
            ONE.db.features["nav.exploreMap"] = on and true or false
            if nav.Explore then nav.Explore:RefreshMap() end
        end})
    ONE:RegisterFeature("nav.gatherMap", {module = "nav", section = "Sammeln", order = 55, label = "Fundstellen auf der Weltkarte",
        tooltip = "Hast du unter Navi › Sammeln eine Sorte gewählt (z. B. Königsblut), zeigt die Karte eines Gebiets ihre Fundstellen – grün Kräuter, grau Erze. Klick startet das Navi.",
        get = function() return not (ONE.db and type(ONE.db.features) == "table" and ONE.db.features["nav.gatherMap"] == false) end,
        set = function(on)
            if not ONE.db then return end
            ONE.db.features = type(ONE.db.features) == "table" and ONE.db.features or {}
            ONE.db.features["nav.gatherMap"] = on and true or false
            if nav.Gather then nav.Gather:RefreshMap() end
        end})
    ONE:RegisterFeature("nav.gatherRound", {module = "nav", section = "Sammeln", order = 56, label = "Sammelrunde: Pfeil springt zur nächsten Fundstelle",
        tooltip = "Startest du unter Navi › Sammeln den Pfeil zu einem Gebiet, zeigt er nach jeder Fundstelle von selbst zur nächsten im Gebiet, bis alle abgelaufen sind. Einsammeln tust du selbst.",
        -- Standard AUS (Automatik-Regel): eigener Speicher, an nur bei true
        get = function() return ONE.db and type(ONE.db.features) == "table" and ONE.db.features["nav.gatherRound"] == true or false end,
        set = function(on)
            if not ONE.db then return end
            ONE.db.features = type(ONE.db.features) == "table" and ONE.db.features or {}
            ONE.db.features["nav.gatherRound"] = on and true or false
        end})
    ONE:RegisterFeature("nav.merchants", {module = "nav", section = "Händler", order = 40, label = "Händler-Verzeichnis",
        tooltip = "Merkt sich Händler, die du öffnest, und zeigt sie im Navi unter „Händler“."})
end

ONE:RegisterModule("nav", {
    title = "Navigation",
    Initialize = function()
        -- Wegsuche im Spiel in Haeppchen ueber mehrere Bilder (Leistung 28.11.2026)
        if nav.Routes then nav.Routes.async = true end
        -- Stoppuhr fuer /trip leistung (welche Stelle macht die Spitze?)
        if ONE.Watch then
            ONE.Watch(nav.Arrow, "OnUpdate", "Navi: Pfeil")
            ONE.Watch(nav.Routes, "FindStep", "Navi: Wegsuche")
            ONE.Watch(nav.QuestPins, "RefreshMap", "Navi: Kartensymbole")
            ONE.Watch(nav.QuestPins, "RefreshMinimap", "Navi: Minimap-Symbole")
            ONE.Watch(nav.RouteDots, "RefreshMap", "Navi: Wegpunkte Karte")
            ONE.Watch(nav.RouteDots, "RefreshMinimap", "Navi: Wegpunkte Minimap")
            ONE.Watch(nav.QuestGivers, "OnEvent", "Navi: Questgeber")
            -- (07.12.2026, Ruckler beim Annehmen/Abgeben: alles, was nach Quest-Ereignissen am Stueck rechnet)
            ONE.Watch(nav.QuestPins, "Refresh", "Navi: Questorte neu lesen")
            ONE.Watch(nav.Quests, "Locations", "Navi: Questorte suchen")
            ONE.Watch(nav.QuestGivers, "Available", "Navi: verfügbare Quests")
            ONE.Watch(nav.MobInfo, "Rebuild", "Navi: Gegner-Info")
            ONE.Watch(nav.MobInfo, "RefreshPlates", "Navi: Namensplaketten")
        end
        nav.Flights:Initialize()
        nav.Page:Register()
        if not ONE.FeatureOn or ONE:FeatureOn("nav.quests") then nav.Quests:Register() end
        nav.QuestShare:Initialize()
        nav.MobInfo:Initialize()
        nav.QuestLevels:Initialize()
        nav.QuestGivers:Initialize()
        nav.QuestPins:Initialize()
        nav.RouteDots:Initialize()
        nav.Merchants:Initialize()
        nav.PlayerArrow:Initialize()
        nav.Waypoints:Initialize()
        nav.Coords:Initialize()
        nav.FlightTimer:Initialize()
        nav.Explore:Initialize()
        if nav.Gather then nav.Gather:Initialize() end
        ONE:RegisterSlash("navi", Navi, T("Richtungspfeil zu einem Gildenmitglied"))
    end,
    -- Navi › Lehrer oeffnen (z. B. aus Berufe): filter wie Page:TrainerFilter ("profession", "p:Alchemie" …)
    -- noOpen: nur einstellen (fuer UI:AddAlias, das selbst zur Seite wechselt)
    ShowTrainers = function(_, filter, noOpen)
        if filter then nav.Page:SetTrainerFilter(filter) end
        nav.Page.view = "trainers"
        if not noOpen and ONE.UI and ONE.UI.OpenLink then ONE.UI:OpenLink("nav") end
        return true
    end,
    -- Entfernung in Yards vom Spieler (gleicher Kontinent), sonst nil
    DistanceTo = function(_, mapID, x, y)
        local pc, px, py = nav.Travel.PlayerWorld()
        local tc, tx, ty = nav.Travel.World(mapID, x, y)
        if not (pc and tc and pc == tc) then return nil end
        -- wandernder Questgeber: Entfernung zum naechsten Punkt seines Laufwegs (wie der Pfeil)
        local nr = nav.QuestDB and nav.QuestDB.PatrolAt and nav.QuestDB.PatrolAt(mapID, x, y)
        local area = nr and nav.QuestDB.PatrolWorld(nr)
        if area and nav.Arrow and nav.Arrow.AreaNearest then
            local _, d = nav.Arrow.AreaNearest(area, pc, px, py)
            if d then return d end
        end
        return nav.Travel.Distance(px, py, tx, ty)
    end,
    -- Entfernung in Yards zwischen zwei Kartenpunkten; nil, "continent" bei
    -- verschiedenen Kontinenten, nil ohne Umrechnung
    DistanceBetween = function(_, mapA, xA, yA, mapB, xB, yB)
        local ac, ax, ay = nav.Travel.World(mapA, xA, yA)
        local bc, bx, by = nav.Travel.World(mapB, xB, yB)
        if not (ac and bc) then return nil end
        if ac ~= bc then return nil, "continent" end
        return nav.Travel.Distance(ax, ay, bx, by)
    end,
    -- opts: {service = true} fuer Abstecher (danach zurueck zum vorherigen Ziel)
    PointTo = function(_, label, mapID, x, y, opts)
        if Paused() then return false end
        return nav.Arrow:StartPoint(label, mapID, x, y, opts)
    end,
    -- Fuer den Gruppenfinder: wer in der Gilde hat diese Quest ("Thrall 5/8, ...")
    QuestHolders = function(_, questID)
        return nav.QuestShare and (nav.QuestShare:HoldersText(questID)) or ""
    end,
    -- Darf Guild Trip den Pfeil von selbst starten? Nein, wenn Polestar seinen eigenen Pfeil fuehrt.
    -- als Geist fuehrt der Pfeil zur Leiche – die Quest-Fuehrung schaltet dann nicht dazwischen
    AutoNaviAllowed = function() return nav.Waypoints.AutoAllowed() and not nav.Waypoints.IsGhost() end,
    StartTo = function(_, name)
        if Paused() then return false end
        return nav.Arrow:Start(name)
    end,
})
