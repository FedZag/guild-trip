-- Offline-Test: Auktionshaus-Preise automatisch holen und mit der Gilde teilen (Nutzer 28.11.2026)
local root = arg[1] or "src"
local now = 100000
time = function() return now end
local timers = {}
C_Timer = {After = function(_, fn) timers[#timers + 1] = fn end}
local function RunTimers() local n = 0 while #timers > 0 and n < 2000 do n = n + 1 table.remove(timers, 1)() end end
local frames = {}
CreateFrame = function()
    local f = {events = {}}
    function f:RegisterEvent(e) self.events[e] = true end
    function f:SetScript(_, fn) self.fn = fn end
    frames[#frames + 1] = f
    return f
end
local printed = {}
local ONE = {db = {}, T = nil, slash = {}}
function ONE:Print(m) printed[#printed + 1] = m end
function ONE:RegisterSlash(n, fn) self.slash[n] = fn end
function ONE:RegisterFeature() end
function ONE:FeatureOn() return true end
_G.ProjectONE = ONE
local sent = {}
C_ChatInfo = {RegisterAddonMessagePrefix = function() end, SendAddonMessage = function(p, m, ch) sent[#sent + 1] = {p, m, ch} end}
IsInGuild = function() return true end
UnitName = function() return "Testfigur" end
local asked = 0
local replicate = {}
C_AuctionHouse = {ReplicateItems = function() asked = asked + 1 end, GetNumReplicateItems = function() return #replicate end,
    GetReplicateItemInfo = function(i) local r = replicate[i + 1] return nil, nil, r[2], nil, nil, nil, nil, nil, nil, r[3], nil, nil, nil, nil, nil, nil, r[1] end}
assert(loadfile(root .. "/ONE_Core/Auction.lua"))("ONE_Core", ONE)
local A = ONE.Auction
A:Initialize()
local function Fire(event, ...) for _, f in ipairs(frames) do if f.events[event] and f.fn then f.fn(f, event, ...) end end end
-- 1) Auktionshaus oeffnen, Preise aelter als 1 Stunde -> holt von selbst
replicate = {{2589, 20, 300}, {4306, 1, 410}}
Fire("AUCTION_HOUSE_SHOW")
RunTimers()
assert(asked == 1, "automatisch geholt")
assert(A.Price(2589) == 15 and A.Price(4306) == 410)
-- 2) gleich wieder oeffnen: frisch -> nichts
Fire("AUCTION_HOUSE_CLOSED")
Fire("AUCTION_HOUSE_SHOW")
RunTimers()
assert(asked == 1, "frisch: nicht noch einmal")
-- 3) nach der Abfrage an die Gilde geschickt (Kopf + Preise, Basis 36); nach dem Einloggen kam eine Anfrage
assert(sent[1][2]:find("^REQ|"), "Anfrage nach dem Einloggen")
table.remove(sent, 1)
assert(#sent >= 2 and sent[1][1] == "ONEAH1" and sent[1][3] == "GUILD" and sent[1][2]:find("^H|"), tostring(sent[1] and sent[1][2]))
local P = sent[2][2]
assert(P:find("^P|") and P:find(A.Share.To36(2589) .. ":" .. A.Share.To36(15), 1, true), P)
-- 4) Empfang: neuere Preise eines anderen gewinnen, aeltere nicht
local S = A.Share
local later = A.Share.To36(now + 60)
Fire("CHAT_MSG_ADDON", "ONEAH1", "P|" .. later .. "|" .. S.To36(2589) .. ":" .. S.To36(12) .. "," .. S.To36(774) .. ":" .. S.To36(90), "GUILD", "Anderer-Realm")
assert(A.Price(2589) == 12 and A.Price(774) == 90, "neuer von der Gilde")
Fire("CHAT_MSG_ADDON", "ONEAH1", "P|" .. S.To36(now - 9999) .. "|" .. S.To36(2589) .. ":" .. S.To36(99), "GUILD", "Dritter")
assert(A.Price(2589) == 12, "aelterer Preis ueberschreibt nicht")
Fire("CHAT_MSG_ADDON", "ONEAH1", "P|" .. later .. "|" .. S.To36(2589) .. ":" .. S.To36(1), "GUILD", "Testfigur")
assert(A.Price(2589) == 12, "eigene Nachricht wird ignoriert")
Fire("CHAT_MSG_ADDON", "ONEAH1", "P|" .. S.To36(now + 99999) .. "|" .. S.To36(2589) .. ":" .. S.To36(1), "GUILD", "Zukunft")
assert(A.Price(2589) == 12, "Uhr in der Zukunft: nicht glauben")
-- 5) Anfrage nach dem Einloggen: nur wer neuere hat antwortet; hoert er vorher einen Kopf, schweigt er
sent = {}
Fire("CHAT_MSG_ADDON", "ONEAH1", "REQ|" .. S.To36(now - 7200), "GUILD", "Neuling")
Fire("CHAT_MSG_ADDON", "ONEAH1", "H|" .. S.To36(now + 10) .. "|5", "GUILD", "Schnellerer")
RunTimers()
assert(#sent == 0, "anderer war schneller")
Fire("CHAT_MSG_ADDON", "ONEAH1", "REQ|" .. S.To36(now - 7200), "GUILD", "Neuling")
RunTimers()
assert(#sent >= 2 and sent[1][2]:find("^H|"), "antwortet mit neueren Preisen")
-- 6) Status nennt Gilden-Preise
local st = table.concat(A.StatusLines(), "\n")
assert(st:find("Von der Gilde erhalten: 2 Preise", 1, true), st)
print("OK test_ahteilen_189")
