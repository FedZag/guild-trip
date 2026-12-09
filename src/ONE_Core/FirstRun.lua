-- Guild Trip: Willkommen bei der Erstinstallation + Gilden-Teilen als Standard (1.0.7, Nutzer 09.12.2026:
-- „wollen wir den [Leitfaden] nach der erstinstallation mit einem gut sichtbaren pop-up fenster anbieten?“ und
-- „sollten wir vielleicht alles standardmäßig anschalten (teilen) und optional ausschalten lassen?“).
--  * Erstinstallation (ONE.freshInstall, Core.lua): beim ersten Einloggen EIN Fenster statt „Neu in dieser Version“
--    und Tagesueberblick – kurz, was Guild Trip ist, was es mit der Gilde teilt, Frage nach der Position, großer
--    Knopf „Leitfaden öffnen“. Der Leitfaden wird nur angeboten, nie ungefragt geoeffnet. /trip willkommen zeigt es
--    jederzeit (zum Nachsehen und Testen).
--  * Gilden-Teilen (Quests, Rezepte, Dungeon-Fortschritt, Händler-Funde, Meilensteine, Klassisch) ist fuer NEUE
--    Figuren an. Figuren, die Guild Trip schon kannte, behalten genau ihre Einstellung (wer etwas ausgeschaltet hat,
--    behaelt es). Die Position fragt das Willkommensfenster einmal ab; alles, was an den Entwickler geht
--    (Zauberdaten), bleibt aus.
local _, ONE = ...
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end

local FR = {W = 540}
ONE.FirstRun = FR

-- Teilen-Schalter, die fuer neue Figuren an sind (nur an die Gilde, nichts an Fremde oder den Entwickler)
FR.GUILD_DEFAULT = {quests = true, recipes = true, dungeons = true, merchants = true, chronicle = true, legacy = true}

local function Try(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b = pcall(fn, ...)
    if ok then return a, b end
end

local function ShareOption(id)
    for _, opt in ipairs(ONE.UI and ONE.UI.shareOptions or {}) do
        if opt.id == id then return opt end
    end
end
local function OptionUsable(opt)
    return opt and (not opt.module or ONE:IsEnabled(opt.module)) and (not opt.visible or Try(opt.visible)) and true or false
end

-- Kennt Guild Trip diese Figur schon (vor diesem Einloggen)? Figurenliste (Alts) oder ein gespeichertes Teilen-Haekchen.
function FR:CharKnown(name, realm)
    if not name then return false end
    if ONE.knownChars and realm and ONE.knownChars[realm .. "|" .. name] then return true end
    local db = ONE.db or {}
    local full = realm and (name .. "-" .. realm) or name
    local nav = type(db.nav) == "table" and db.nav or {}
    for _, key in ipairs({"questShare", "merchantShare"}) do
        local t = nav[key]
        if type(t) == "table" and (t[name] ~= nil or t[full] ~= nil) then return true end
    end
    return false
end

-- Beim ersten Einloggen einer Figur (je Figur einmal): neue Figur -> Gilden-Teilen an. Rueckgabe: Zahl eingeschalteter
function FR:ApplyShareDefaults()
    local db = ONE.db
    if not db then return 0 end
    local name = Try(rawget(_G, "UnitName"), "player")
    local realm = Try(rawget(_G, "GetRealmName"))
    if type(name) ~= "string" or name == "" then return 0 end
    local key = name .. "-" .. tostring(realm or "?")
    db.shareInit = type(db.shareInit) == "table" and db.shareInit or {}
    if db.shareInit[key] then return 0 end
    db.shareInit[key] = ONE.version or true
    if not ONE.freshInstall and self:CharKnown(name, realm) then return 0 end
    local n = 0
    for _, opt in ipairs(ONE.UI and ONE.UI.shareOptions or {}) do
        if self.GUILD_DEFAULT[opt.id] and OptionUsable(opt) and not Try(opt.get) then
            pcall(opt.set, true)
            n = n + 1
        end
    end
    -- neue Figur eines bekannten Kontos: offen sagen, was jetzt geteilt wird (Erstinstallation: das Fenster sagt es)
    if n > 0 and not ONE.freshInstall then
        ONE:Print(T("Diese Figur teilt mit deiner Gilde (nur mit Guild Trip): Quests, Rezepte, Dungeon-Fortschritt, Händler-Funde, Meilensteine und Klassisch. Ändern: /trip teilen"))
    end
    return n
end

-- Zeile „Wer aus deiner Gilde nutzt Guild Trip?“ (UpdateCheck zaehlt Versionsmeldungen der letzten 30 Tage)
function FR:GuildLine()
    local U = ONE.UpdateCheck
    local n = U and U.GuildCount and U:GuildCount()
    if n == nil then
        if not Try(rawget(_G, "IsInGuild")) then
            return T("Du bist gerade in keiner Gilde – Guild Trip macht am meisten Spaß mit einer Gilde, die es auch nutzt.")
        end
        return T("Wer aus deiner Gilde nutzt Guild Trip? Wird gerade gezählt …")
    end
    if n == 0 then
        if self.counting then return T("Wer aus deiner Gilde nutzt Guild Trip? Wird gerade gezählt …") end
        return T("Noch niemand aus deiner Gilde mit Guild Trip gesehen – erzähl ihnen davon!")
    end
    if n == 1 then return T("1 Spieler aus deiner Gilde nutzt Guild Trip schon.") end
    return T("%d Spieler aus deiner Gilde nutzen Guild Trip schon.", n)
end

function FR:Build()
    if self.frame then return self.frame end
    local W = self.W
    local f = CreateFrame("Frame", "GuildTripFirstRun", UIParent, "BackdropTemplate")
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
    local function Height(fs, min)
        local h = fs.GetStringHeight and fs:GetStringHeight() or min
        if type(h) ~= "number" or h < min then h = min end
        return h
    end
    local title = Label("GUILD TRIP  |  " .. T("WILLKOMMEN"), "GTFont_GameFontNormal", 22, -16, W - 70, "accent")
    ONE.Widgets:CloseButton(f, "TOPRIGHT", -6, -6, function() f:Hide() end)

    local y = -46
    local intro = Label(T("Schön, dass du da bist! Guild Trip ist dein Reisebegleiter für WoW Forever – zusammen mit deiner Gilde."),
        "GTFont_GameFontHighlight", 22, y, W - 44)
    y = y - Height(intro, 32) - 10   -- (zwei Zeilen bei dieser Breite)
    for _, line in ipairs({
        "Quest-Führung und ein Navi-Pfeil, der echten Wegen folgt",
        "Kalender, Gildenkarte, Dungeons mit Quests und Beute, Gruppensuche",
        "Berufe mit den Rezepten deiner Gilde, Klassen-Ratgeber mit Leisten und Talenten",
    }) do
        local b = Label("•  " .. T(line), "GTFont_GameFontHighlight", 26, y, W - 56)
        y = y - Height(b, 18) - 6
    end
    y = y - 4
    f.guild = Label(self:GuildLine(), "GTFont_GameFontHighlightSmall", 22, y, W - 44, "soft")
    y = y - 30

    Label(T("Teilen mit deiner Gilde"), "GTFont_GameFontNormal", 22, y, W - 44, "accent")
    y = y - 26
    local share = Label(T("Guild Trip teilt mit Gildenmitgliedern, die Guild Trip auch nutzen: deine Quests, Rezepte, Dungeon-Fortschritt, Händler-Funde, Meilensteine und Klassisch-Fortschritt. Nichts geht an Fremde. Ausschalten jederzeit unter Optionen › Teilen (/trip teilen)."),
        "GTFont_GameFontHighlightSmall", 22, y, W - 44, "soft")
    y = y - Height(share, 44) - 10
    local pos = ShareOption("position")
    if OptionUsable(pos) then
        f.position = ONE.Kit:Check(f, {point = "TOPLEFT", x = 18, y = y,
            label = T("Auch meine Position teilen (deine Gilde sieht dich auf der Karte)"),
            tooltip = pos.tooltip and T(pos.tooltip), get = pos.get, set = pos.set})
        y = y - 30
    end

    y = y - 8
    -- (Knopfreihe gleich breit; „Leitfaden öffnen“ hervorgehoben)
    f.guide = ONE.Widgets:Button(f, T("Leitfaden öffnen"), 200, 36, "TOPLEFT", 22, y, function()
        f:Hide()
        if ONE.Leitfaden and ONE.Leitfaden.Open then ONE.Leitfaden:Open() end
    end, "primary")
    ONE.Widgets:Button(f, T("Später"), 200, 36, "TOPLEFT", 234, y, function() f:Hide() end, "secondary")
    y = y - 48
    local foot = Label(T("Den Leitfaden findest du jederzeit im Minimap-Menü (Rechtsklick) oder mit /trip leitfaden. Etwas geht nicht mehr? |cffffd100/trip bug|r zeigt, ob Guild Trip beteiligt ist."),
        "GTFont_GameFontHighlightSmall", 22, y, W - 44, "soft")
    y = y - Height(foot, 30) - 14

    f:SetSize(W, -y)
    if UISpecialFrames then table.insert(UISpecialFrames, "GuildTripFirstRun") end
    if ONE.Themes and ONE.Themes.RegisterWindow then ONE.Themes:RegisterWindow(f, bg, title) end
    if ONE.Themes and ONE.Themes.StyleTree then ONE.Themes:StyleTree(f) end
    f:Hide()
    self.frame = f
    return f
end

function FR:Refresh()
    local f = self.frame
    if not f then return end
    if f.guild then f.guild:SetText(self:GuildLine()) end
    if f.position and f.position.Refresh then f.position:Refresh() end
end

function FR:Show()
    local f = self:Build()
    self:Refresh()
    f:Show()
    -- die Gilden-Zahl kommt erst nach den Antworten der anderen (UpdateCheck): kurz „wird gezählt“, dann das Ergebnis
    if not self.countStarted and C_Timer and C_Timer.After then
        self.countStarted, self.counting = true, true
        C_Timer.After(20, function() self.counting = false self:Refresh() end)
    end
    return f
end

function FR:Initialize()
    if self.ready then return end
    self.ready = true
    if ONE.RegisterSlash then
        ONE:RegisterSlash("willkommen", function() FR:Show() end, T("Willkommensfenster (wie bei der Erstinstallation) zeigen"))
        ONE:RegisterSlash("welcome", function() FR:Show() end, T("Willkommensfenster (wie bei der Erstinstallation) zeigen"))
    end
    local U = ONE.UpdateCheck
    if U and U.OnUsersChanged then U:OnUsersChanged(function() FR:Refresh() end) end
end
