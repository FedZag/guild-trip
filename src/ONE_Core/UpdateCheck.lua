-- Guild Trip: Hinweis auf eine neuere Version (08.12.2026, Nutzer: „ohne CurseForge herunterladen lassen und
-- auch aktuell halten“). Ein Addon kann nicht ins Internet – deshalb vergleichen Gildenmitglieder ihre Versionen:
--   * beim Einloggen (einmal, nach kurzer Wartezeit) schickt jeder „V|<version>“ in den Gildenkanal;
--   * jeder mit Guild Trip antwortet dem Absender einmal je Sitzung per Flüstern (unsichtbar) mit seiner Version
--     (seit 1.0.7 alle, nicht nur Neuere: so weiss auch ein neuer Spieler, wer aus der Gilde Guild Trip hat);
--   * hast du eine aeltere Version, erscheint EINMAL je neuer Version eine Chatzeile mit dem Weg zum Update,
--     und am Minimap-Knopf steht es, bis du aktualisiert hast.
-- Gesendet wird nur die Versionsnummer, nichts sonst.
local _, ONE = ...
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end

local U = {prefix = "ONEVER1", delay = 25, answered = {}}
ONE.UpdateCheck = U
U.WHERE = "github.com/FedZag/guild-trip/releases/latest"

local function Try(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a = pcall(fn, ...)
    if ok then return a end
end

-- "1.0.3" / "0.9.8-alpha" -> {1,0,3, pre} ; nil bei Unsinn
function U.Parse(v)
    if type(v) ~= "string" or #v > 24 then return nil end
    local a, b, c, rest = v:match("^(%d+)%.(%d+)%.?(%d*)(.*)$")
    if not a then return nil end
    return {tonumber(a), tonumber(b), tonumber(c) or 0, pre = rest ~= ""}
end
-- ist a neuer als b?
function U.Newer(a, b)
    local x, y = U.Parse(a), U.Parse(b)
    if not (x and y) then return false end
    for i = 1, 3 do
        if x[i] ~= y[i] then return x[i] > y[i] end
    end
    return y.pre and not x.pre   -- 1.0.0 ist neuer als 1.0.0-beta
end

function U:On() return not ONE.FeatureOn or ONE:FeatureOn("core.updateCheck") end

function U:Send(msg, channel, target)
    local CI = rawget(_G, "C_ChatInfo")
    if not (CI and type(CI.SendAddonMessage) == "function") then return false end
    if channel == "GUILD" and not Try(rawget(_G, "IsInGuild")) then return false end
    pcall(CI.SendAddonMessage, self.prefix, msg, channel, target)
    return true
end

function U:Announce()
    if not self:On() then return false end
    return self:Send("V|" .. tostring(ONE.version), "GUILD")
end

-- Hinweis: einmal je neuer Version im Chat, am Minimap-Knopf bis zum Update
function U:Notice(v)
    local db = ONE.db
    if not db then return end
    if not U.Newer(v, ONE.version) then return end
    if db.newestVersion and not U.Newer(v, db.newestVersion) then v = db.newestVersion end
    db.newestVersion = v
    local text = T("Neue Guild-Trip-Version %s verfügbar (du hast %s)", v, tostring(ONE.version))
    if ONE.MinimapButton and ONE.MinimapButton.SetAlert then ONE.MinimapButton:SetAlert("update", text) end
    if db.versionNotified == v then return end
    db.versionNotified = v
    if ONE.Print then
        ONE:Print(text .. " – " .. T("Update über die CurseForge-App oder als Datei: %s", U.WHERE))
    end
end

-- ===== Wer aus der Gilde nutzt Guild Trip? (1.0.7, Willkommensfenster und Leitfaden) =====
-- Jede Versionsmeldung verraet nur: dieser Spieler hat Guild Trip. Gemerkt je Gilde mit Zeitpunkt (30 Tage).
U.KEEP_DAYS = 30
U.listeners = {}
local function Short(name) return type(name) == "string" and (name:match("^[^-]+") or name) or nil end
local function GuildName()
    local g = Try(rawget(_G, "GetGuildInfo"), "player")
    return type(g) == "string" and g ~= "" and g or nil
end
local function Clock() local t = rawget(_G, "time") return type(t) == "function" and t() or 0 end
function U:Users()
    local db, g = ONE.db, GuildName()
    if not (db and g) then return nil end
    db.gtUsers = type(db.gtUsers) == "table" and db.gtUsers or {}
    db.gtUsers[g] = type(db.gtUsers[g]) == "table" and db.gtUsers[g] or {}
    return db.gtUsers[g]
end
function U:Saw(sender)
    local name, me = Short(sender), Short(Try(rawget(_G, "UnitName"), "player"))
    if not name or name == me then return end
    local users = self:Users()
    if not users then return end
    local fresh = users[name] == nil
    users[name] = Clock()
    if fresh then for _, fn in ipairs(self.listeners) do pcall(fn) end end
end
-- Zahl der Gildenmitglieder mit Guild Trip (ohne dich), gesehen in den letzten U.KEEP_DAYS Tagen; nil = keine Gilde
function U:GuildCount()
    local users = self:Users()
    if not users then return nil end
    local now, n = Clock(), 0
    for name, t in pairs(users) do
        if type(t) == "number" and now - t <= self.KEEP_DAYS * 86400 then n = n + 1 else users[name] = nil end
    end
    return n
end
function U:OnUsersChanged(fn) if type(fn) == "function" then self.listeners[#self.listeners + 1] = fn end end

function U:Receive(prefix, msg, channel, sender)
    if prefix ~= self.prefix or type(msg) ~= "string" or #msg > 40 or not self:On() then return end
    local v = msg:match("^V|(.+)$")
    if not (v and U.Parse(v)) then return end
    if channel == "GUILD" or channel == "WHISPER" then self:Saw(sender) end
    if U.Newer(v, ONE.version) then self:Notice(v) end
    -- Meldung im Gildenkanal: einmal je Sitzung leise mit der eigenen Version antworten (die anderen sehen, dass du
    -- Guild Trip hast, und eine aeltere Version erfaehrt von der neueren) – nach kurzer, zufaelliger Pause, damit nicht
    -- alle gleichzeitig antworten. Fluester-Antworten werden nie beantwortet (keine Schleife).
    local me = Short(Try(rawget(_G, "UnitName"), "player"))
    if channel == "GUILD" and type(sender) == "string" and Short(sender) ~= me and not self.answered[sender] then
        self.answered[sender] = true
        local function Answer() self:Send("V|" .. tostring(ONE.version), "WHISPER", sender) end
        local rnd = rawget(_G, "math") and math.random
        if C_Timer and C_Timer.After then C_Timer.After(1 + (rnd and rnd() * 5 or 0), Answer) else Answer() end
    end
end

function U:Initialize()
    if self.started then return end
    self.started = true
    -- schon aktualisiert? Hinweis weg
    local db = ONE.db
    if db and db.newestVersion and not U.Newer(db.newestVersion, ONE.version) then db.newestVersion = nil end
    if db and db.newestVersion and ONE.MinimapButton and ONE.MinimapButton.SetAlert then
        ONE.MinimapButton:SetAlert("update", T("Neue Guild-Trip-Version %s verfügbar (du hast %s)", db.newestVersion, tostring(ONE.version)))
    end
    local CI = rawget(_G, "C_ChatInfo")
    if CI and type(CI.RegisterAddonMessagePrefix) == "function" then pcall(CI.RegisterAddonMessagePrefix, U.prefix) end
    if type(CreateFrame) ~= "function" then return end
    local ev = CreateFrame("Frame")
    pcall(ev.RegisterEvent, ev, "CHAT_MSG_ADDON")
    pcall(ev.RegisterEvent, ev, "PLAYER_ENTERING_WORLD")
    ev:SetScript("OnEvent", function(_, event, ...)
        if event == "CHAT_MSG_ADDON" then pcall(U.Receive, U, ...)
        elseif not U.sent then
            U.sent = true
            local function Go() pcall(U.Announce, U) end
            -- (Erstinstallation: frueher melden, damit das Willkommensfenster die Gilden-Zahl bald zeigt)
            local wait = ONE.freshInstall and 6 or U.delay
            if C_Timer and C_Timer.After then C_Timer.After(wait, Go) else Go() end
        end
    end)
end

if ONE.RegisterFeature then
    ONE:RegisterFeature("core.updateCheck", {label = "Auf neue Guild-Trip-Versionen hinweisen",
        tooltip = "Guild Trip vergleicht beim Einloggen leise die Versionsnummer mit Gildenmitgliedern. Hat jemand eine neuere, steht einmal im Chat, wo du sie bekommst. Gesendet wird nur die Versionsnummer.",
        get = function() return not (ONE.db and ONE.db.updateCheck == false) end,   -- Standard AN (reiner Hinweis)
        set = function(on) if ONE.db then ONE.db.updateCheck = on and true or false end end})
end
