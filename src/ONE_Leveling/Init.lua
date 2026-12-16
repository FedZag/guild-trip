-- Guild Trip Quest-Fuehrung (Leveling-Assistent), Modul "leveling" (0.6.9).
-- Eigener Reiter "Leveln" (ersetzt den Reiter "Quests"; der Questlog ist dort eine Ansicht).
-- Alle Einstellungen stehen in Optionen › Leveln (Settings.lua), samt Modul-Hauptschalter.
local _, lev = ...
local ONE = _G.ProjectONE
ONE.ns = ONE.ns or {}
ONE.ns.leveling = lev

ONE:RegisterModule("leveling", {
    title = "Quest-Führung",
    Initialize = function()
        -- Stoppuhr fuer /trip leistung und den Ruckler-Messer (07.12.2026: Ruckler beim Annehmen/Abgeben)
        if ONE.Watch then
            ONE.Watch(lev.Tracker, "Update", "Kasten: neu aufbauen")
            ONE.Watch(lev.Journal, "Add", "Tagebuch: Eintrag")
            ONE.Watch(lev.WorkLog, "Scan", "Leveln: Sammelzeit")
            ONE.Watch(lev.XPLog, "OnTurnIn", "Leveln: EP merken")
        end
        lev.Page:Register()
        lev.Tracker:Initialize()
        lev.Guide:Initialize()
        lev.AutoQuest:Initialize()
        if lev.Escort then lev.Escort:Initialize() end
        if lev.Inside then lev.Inside:Initialize() end
        lev.Journal:Initialize()
        if lev.Reise then lev.Reise:Initialize() end
        if lev.XPLog then lev.XPLog:Initialize() end
        if lev.WorkLog then lev.WorkLog:Initialize() end
        if lev.Hearth then lev.Hearth:Initialize() end
    end,
    -- ONE_Nav: Reiter "Quests" nur ohne Fuehrung
    OwnsQuestTab = function() return not ONE.IsEnabled or ONE:IsEnabled("leveling") end,
    Replan = function() return lev.Guide:Replan() end,
    OpenSettings = function() lev.Settings:Open() end,
    -- Taste „Quest-Kasten ein/aus“ (ONE_Core/Keybinds.lua): gleiche Einstellung wie Optionen › Kasten anzeigen
    ToggleTracker = function()
        local S = lev.Settings
        S:Set("tracker", not S.Value({key = "tracker", default = true}))
    end,
})
