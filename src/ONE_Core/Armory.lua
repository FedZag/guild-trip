local _, ONE = ...

-- Links zum WoW-Forever-Arsenal (armorywowforever.com, Nutzer 07.12.2026: „das können wir doch sicherlich im
-- addon mit einbinden???“). Addons haben kein Internet: Guild Trip baut nur den Link und zeigt ihn markiert zum
-- Kopieren (Strg+C) – fuer jede Person (Namens-Menue), die eigene Gilde (Gilde › Mitglieder) und dich (/trip arsenal).
-- Muster der Seite (07.12.2026 nachgesehen):
--   Person: <basis>/<sprache>/c/forever/<region>/<server>/<Vorname>-<Nachname>   (UTF-8 in %XX)
--   Gilde:  <basis>/<sprache>/g/forever/<region>/<server>/<name-klein-mit-bindestrich>
-- Sprache: "/de" fuer Deutsch, Englisch ohne Vorsilbe. Region/Server (eu/us · normal/pvp/rp/pvp_rp) gibt das
-- Spiel nicht vollstaendig her: Region aus dem Spiel, Server-Art waehlbar (Optionen › Gilde), Standard „Normal“.
local Armory = {}
ONE.Armory = Armory

local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end
local function Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b = pcall(fn, ...)
    if ok then return a, b end
    return nil
end

Armory.BASE = "https://armorywowforever.com"
Armory.SERVERS = {
    {value = "eu:normal", text = "EU · Normal"}, {value = "eu:pvp", text = "EU · PvP"},
    {value = "eu:rp", text = "EU · RP"}, {value = "eu:pvp_rp", text = "EU · RP-PvP"},
    {value = "us:normal", text = "US · Normal"}, {value = "us:pvp", text = "US · PvP"},
    {value = "us:rp", text = "US · RP"}, {value = "us:pvp_rp", text = "US · RP-PvP"},
}

local function DB()
    if not ONE.db then return {} end
    ONE.db.armory = type(ONE.db.armory) == "table" and ONE.db.armory or {}
    return ONE.db.armory
end

-- Region aus dem Spiel (1 = Amerika, 3 = Europa), sonst aus der Einstellung „portal“; unbekannt = eu
function Armory.Region()
    local r = Call(rawget(_G, "GetCurrentRegion"))
    if r == 1 then return "us" end
    if r == 3 then return "eu" end
    local portal = Call(rawget(_G, "GetCVar"), "portal")
    if type(portal) == "string" and portal:lower() == "us" then return "us" end
    return "eu"
end
-- "eu:normal" – gewaehlt oder Region aus dem Spiel + Normal
function Armory.Server()
    local s = DB().server
    for _, o in ipairs(Armory.SERVERS) do if o.value == s then return s end end
    return Armory.Region() .. ":normal"
end

-- UTF-8-Bytes ausser Buchstaben/Ziffern/-/_/./~ als %XX
function Armory.Encode(s)
    return (s:gsub("[^%w%-_%.~]", function(c) return ("%%%02X"):format(c:byte()) end))
end
-- "Anna Wanderer", "Anna-Wanderer" -> "Anna-Wanderer". Forever-Namen sind Vor- und Nachname; im Spiel
-- erscheinen sie mit Leerzeichen (Gildenliste) oder mit Bindestrich (Name-„Server“-Form). Steht beides da
-- („Vorname Nachname-Server“), faellt der Teil hinter dem Bindestrich weg.
function Armory.Slug(name)
    if type(name) ~= "string" then return nil end
    name = name:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    name = name:match("^%s*(.-)%s*$")
    if name == "" then return nil end
    if name:find(" ", 1, true) and name:find("-", 1, true) then name = name:gsub("%-[^%-]*$", "") end
    name = name:gsub("%s+", "-")
    return name
end
function Armory.LangPrefix()
    local lang = ONE.Language and ONE:Language() or "de"
    return lang == "en" and "" or "/de"
end
function Armory.Path()
    local region, kind = Armory.Server():match("^(%a+):(.+)$")
    return "/forever/" .. region .. "/" .. kind
end
function Armory.CharacterURL(name)
    local slug = Armory.Slug(name)
    if not slug then return nil end
    return Armory.BASE .. Armory.LangPrefix() .. "/c" .. Armory.Path() .. "/" .. Armory.Encode(slug)
end
function Armory.GuildURL(guild)
    if type(guild) ~= "string" or guild:match("^%s*$") then return nil end
    local slug = guild:match("^%s*(.-)%s*$"):lower():gsub("%s+", "-")
    return Armory.BASE .. Armory.LangPrefix() .. "/g" .. Armory.Path() .. "/" .. Armory.Encode(slug)
end
-- Eigener voller Name: UnitFullName liefert in Forever Vorname + Nachname getrennt (Nachname an Server-Stelle)
function Armory.MyName()
    local first, last = Call(rawget(_G, "UnitFullName"), "player")
    if type(first) == "string" and first ~= "" then
        if type(last) == "string" and last ~= "" then return first .. " " .. last end
        return first
    end
    return Call(rawget(_G, "UnitName"), "player")
end
function Armory.MyGuild()
    return (Call(rawget(_G, "GetGuildInfo"), "player"))
end

-- ===== Fenster: Link markiert zum Kopieren =====
function Armory:Frame()
    if self.frame then return self.frame end
    local glass = ONE.Glass and ONE.Glass.Active and ONE.Glass:Active() and ONE.Themes and ONE.Themes.RegisterWindow
    local ok, f
    if not glass then ok, f = pcall(CreateFrame, "Frame", "GuildTripArmory", UIParent, "BasicFrameTemplateWithInset") end
    if not ok or not f then f = CreateFrame("Frame", "GuildTripArmory", UIParent) end
    f:SetSize(520, 150)
    f:SetPoint("CENTER", UIParent, "CENTER", 0, 120)
    -- ueber dem Guild-Trip-Fenster (DIALOG + Toplevel), sonst verschwindet es dahinter (Nutzer 07.12.)
    f:SetFrameStrata("FULLSCREEN_DIALOG")
    if f.SetToplevel then f:SetToplevel(true) end
    f:SetMovable(true)
    f:EnableMouse(true)
    if f.RegisterForDrag then f:RegisterForDrag("LeftButton") end
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    if type(UISpecialFrames) == "table" then table.insert(UISpecialFrames, "GuildTripArmory") end
    local title = rawget(f, "TitleText")
    if type(title) ~= "table" then
        title = f:CreateFontString(nil, "OVERLAY", "GTFont_GameFontNormal")
        title:SetPoint("TOP", 0, -6)
    end
    f.title = title
    local who = f:CreateFontString(nil, "OVERLAY", "GTFont_GameFontNormal")
    who:SetPoint("TOPLEFT", 16, -32)
    who:SetPoint("TOPRIGHT", -16, -32)
    who:SetJustifyH("LEFT")
    f.who = who
    local edit = CreateFrame("EditBox", nil, f, glass and nil or "InputBoxTemplate")
    edit:SetSize(480, 24)
    edit:SetPoint("TOPLEFT", 20, -56)
    edit:SetAutoFocus(true)
    edit:SetFontObject(GTFont_ChatFontNormal or GTFont_GameFontHighlightSmall)
    edit:SetScript("OnEscapePressed", function() f:Hide() end)
    edit:SetScript("OnEnterPressed", function() f:Hide() end)
    -- Der Link bleibt, wie er ist: Tippen setzt ihn zurueck und markiert ihn wieder
    edit:SetScript("OnTextChanged", function(self, userInput)
        if userInput and Armory.url then self:SetText(Armory.url) self:HighlightText() end
    end)
    edit:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
    if edit.HookScript then
        -- nach Strg+C kurz bestaetigen und schliessen
        edit:HookScript("OnKeyDown", function(_, key)
            if key == "C" and IsControlKeyDown and IsControlKeyDown() then
                if C_Timer and C_Timer.After then C_Timer.After(.1, function() f:Hide() end) end
                ONE:Print(T("Link kopiert – im Browser oder auf Discord einfügen."))
            end
        end)
    end
    f.edit = edit
    local hint = f:CreateFontString(nil, "OVERLAY", "GTFont_GameFontHighlightSmall")
    hint:SetPoint("TOPLEFT", 16, -88)
    hint:SetPoint("TOPRIGHT", -16, -88)
    hint:SetJustifyH("LEFT")
    hint:SetText(T("Link ist markiert: Strg+C drücken und im Browser einfügen. Addons können keine Webseiten öffnen."))
    f.hint = hint
    local W = ONE.Widgets
    if W and W.Button then
        f.close = W:Button(f, T("Schließen"), 120, 24, "BOTTOMRIGHT", -16, 12, function() f:Hide() end)
        f.server = W:Button(f, T("Server …"), 120, 24, "BOTTOMLEFT", 16, 12, function()
            f:Hide()
            if ONE.UI and ONE.UI.OpenOptions then ONE.UI:OpenOptions("guild") end
        end)
    end
    if glass then
        ONE.Themes:RegisterWindow(f, nil, title)
    end
    f:Hide()
    self.frame = f
    return f
end

-- Link zeigen; label = wer/was („Anna Wanderer“, „Gilde Die Wanderer“)
function Armory:Show(url, label)
    if not url then
        ONE:Print(T("Kein Name bekannt – Link nicht möglich."))
        return false
    end
    local f = self:Frame()
    self.url = url
    f.title:SetText(T("Guild Trip – Arsenal"))
    if f.server then f.server:Show() end
    f.who:SetText(label or "")
    f.edit:SetText(url)
    f:Show()
    if f.Raise then f:Raise() end
    f.edit:SetFocus()
    f.edit:HighlightText()
    return true
end
-- dasselbe Fenster fuer andere Links (Fehlerbericht: wohin melden), ohne Arsenal-Knopf „Server …“
function Armory:ShowLink(url, label, title)
    if not self:Show(url, label) then return false end
    local f = self.frame
    f.title:SetText(title or T("Guild Trip – Link"))
    if f.server then f.server:Hide() end
    return true
end
function Armory:ShowCharacter(name)
    return self:Show(self.CharacterURL(name), T("Arsenal: %s", (self.Slug(name) or "?"):gsub("%-", " ")))
end
function Armory:ShowGuild(guild)
    guild = guild or self.MyGuild()
    if not guild then ONE:Print(T("Du bist in keiner Gilde.")) return false end
    return self:Show(self.GuildURL(guild), T("Arsenal: Gilde %s", guild))
end

function Armory:Initialize()
    if ONE.PlayerMenu then
        ONE.PlayerMenu:Register({id = "armory", order = 80, label = "Im Arsenal ansehen",
            tooltip = "Link zur Seite der Figur auf armorywowforever.com (zum Kopieren).",
            run = function(name) Armory:ShowCharacter(name) end})
    end
    -- rest = kleingeschrieben, raw = wie getippt (Namen mit Grossbuchstaben)
    ONE:RegisterSlash("arsenal", function(rest, raw)
        rest = (rest or ""):match("^%s*(.-)%s*$")
        if rest == "gilde" or rest == "guild" then return Armory:ShowGuild() end
        if rest ~= "" then return Armory:ShowCharacter((raw or rest):match("^%s*(.-)%s*$")) end
        return Armory:ShowCharacter(Armory.MyName())
    end, T("Link zum WoW-Forever-Arsenal: ohne Name = du, „gilde“ = deine Gilde, sonst Vorname Nachname"))
    ONE:RegisterSlash("armory", function(rest, raw) return ONE.slashCommands.arsenal.handler(rest, raw) end)
    if ONE.UI and ONE.UI.AddSetting then
        ONE.UI:AddSetting({id = "armoryServer", category = "guild", section = "Arsenal", kind = "dropdown", order = 90,
            label = "Server fürs Arsenal", width = 200,
            tooltip = "Für die Links zu armorywowforever.com: Region und Server-Art deines Servers. Die Region kommt aus dem Spiel, die Server-Art (Normal, PvP, RP) kennt nur die Webseite.",
            options = function() return Armory.SERVERS end,
            get = function() return Armory.Server() end,
            set = function(v) DB().server = v end})
    end
end
