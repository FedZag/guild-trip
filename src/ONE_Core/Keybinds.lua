local _, ONE = ...

-- Uebersetzung (ONE.T); ohne Sprachmodul bleibt der deutsche Text.
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end

-- Tastenbelegung (Esc › Optionen › Tastaturbelegung › AddOns › Guild Trip), 09.12.2026.
-- Alle Tasten stehen in ONE_Core/Bindings.xml unter einer Ueberschrift; Guild Trip legt selbst
-- keine Taste fest. GUILDTRIPCHAT_TOGGLE und GUILDTRIPHELP_CALL behalten ihre alten Namen,
-- damit schon vergebene Tasten erhalten bleiben. Fehlt ein Modul, sagt die Taste das im Chat.
local K = {}
ONE.Keys = K

local function Missing(text) ONE:Print(T(text)) end

K.ACTIONS = {
    {id = "GUILDTRIP_MAIN", name = "Zentrale öffnen/schließen", run = function()
        if ONE.UI and ONE.UI.frame then ONE.UI:Toggle() end
    end},
    {id = "GUILDTRIP_TRACKER", name = "Quest-Kasten ein/aus", run = function()
        local lev = ONE.modules.leveling
        if lev and lev.ToggleTracker and ONE:IsEnabled("leveling") then lev:ToggleTracker()
        else Missing("Die Quest-Führung ist nicht aktiv.") end
    end},
    {id = "GUILDTRIPCHAT_TOGGLE", name = "Guild-Trip-Chat öffnen/schließen", run = function()
        if ONE.modules.chat and ONE:IsEnabled("chat") and _G.GuildTripChat_Toggle then _G.GuildTripChat_Toggle()
        else Missing("Das Chat-Modul ist nicht aktiv.") end
    end},
    {id = "GUILDTRIP_MAP", name = "Gildenkarte", run = function()
        local g = ONE.modules.guild
        if g and g.OpenMap and ONE:IsEnabled("guild") then g:OpenMap() else Missing("Das Gildenmodul fehlt.") end
    end},
    {id = "GUILDTRIP_SKILLS", name = "Fertigkeiten", run = function()
        if ONE.Skills and ONE.Skills.Toggle then ONE.Skills:Toggle() end
    end},
    {id = "GUILDTRIP_LEGACY", name = "Klassisch (Legacy)", run = function()
        if ONE.Legacy and ONE.Legacy.Toggle then ONE.Legacy:Toggle() end
    end},
    {id = "GUILDTRIPHELP_CALL", name = "Hilferuf an die Gilde", run = function()
        if ONE.modules.guild and ONE:IsEnabled("guild") and _G.GuildTripHelp_Call then _G.GuildTripHelp_Call()
        else Missing("Das Gildenmodul fehlt.") end
    end},
    {id = "GUILDTRIP_BUG", name = "Fehler melden", run = function()
        if ONE.BugReport and ONE.BugReport.Open then ONE.BugReport:Open() end
    end},
}

K.BY_ID = {}
for _, a in ipairs(K.ACTIONS) do K.BY_ID[a.id] = a end

-- Bindings.xml ruft GuildTrip_Key("<id>") auf
function _G.GuildTrip_Key(id)
    local a = K.BY_ID[id]
    if a then a.run() end
end

_G.BINDING_HEADER_GUILDTRIP = "Guild Trip"
for _, a in ipairs(K.ACTIONS) do _G["BINDING_NAME_" .. a.id] = T(a.name) end
