-- Offline-Test: /trip feedback – Rueckmeldung an den Entwickler (Nutzer 30.11.2026)
local root = arg[1] or "src"
local now = 1000
time = function() return now end
date = function() return "2026-11-30 20:00" end
local timers = {}
C_Timer = {After = function(_, fn) timers[#timers + 1] = fn end}
local function Run() while #timers > 0 do table.remove(timers, 1)() end end
local sent = {}
C_ChatInfo = {RegisterAddonMessagePrefix = function() end, SendAddonMessage = function(p, m, ch, to) sent[#sent + 1] = {p, m, ch, to} end}
local frames = {}
CreateFrame = function() local f = {} function f:RegisterEvent() end function f:SetScript(_, fn) self.fn = fn end frames[#frames + 1] = f return f end
local printed = {}
local ONE = {db = {}, version = "0.9.3-alpha", slash = {}}
function ONE:Print(m) printed[#printed + 1] = m end
function ONE:RegisterSlash(n, fn) self.slash[n] = fn end
_G.ProjectONE = ONE
assert(loadfile(root .. "/ONE_Core/Feedback.lua"))("ONE_Core", ONE)
local FB = ONE.Feedback
FB:Initialize()
assert(ONE.slash.feedback, "/trip feedback")
-- 1) ohne Entwickler: wartet
assert(FB:Submit("Der Kasten ist super | aber zu klein"))
assert(#FB.Queue() == 1 and FB.Queue()[1].text == "Der Kasten ist super / aber zu klein", "Trennzeichen ersetzt")
assert(#sent == 0 and printed[#printed]:find("sobald der Entwickler da ist", 1, true))
-- 2) Entwickler meldet sich (HELLO): wird geschickt, in Stuecken
local long = string.rep("x", 500)
FB:Submit(long)
FB:Receive("ONECLS1", "HELLO", "GUILD", "Entwickler-Realm")
Run()
assert(#sent >= 4 and sent[1][1] == "ONEFB1" and sent[1][3] == "WHISPER" and sent[1][4] == "Entwickler-Realm")
assert(sent[1][2]:match("^H:%w+:1$"), sent[1][2])
-- 3) Entwickler-Seite: setzt zusammen, merkt, bestaetigt
local devONE = {db = {}, slash = {}}
function devONE:Print(m) printed[#printed + 1] = m end
function devONE:RegisterSlash(n, fn) self.slash[n] = fn end
function devONE:DevDB() return self.db end
_G.ProjectONE = devONE
assert(loadfile(root .. "/ONE_Dev/DevFeedback.lua"))()
local DF = devONE.DevFeedback
local acks = #sent
for _, m in ipairs(sent) do if m[1] == "ONEFB1" and m[3] == "WHISPER" then DF:Receive(m[1], m[2], "WHISPER", "Spieler-Realm") end end
local store = devONE.db.feedback
assert(#store == 2 and store[1].from == "Spieler-Realm" and store[1].v == "0.9.3-alpha" and store[1].text:find("Kasten ist super"))
assert(#store[2].text == 500, "lange Nachricht vollstaendig")
local oks = {}
for k = acks + 1, #sent do oks[#oks + 1] = sent[k][2] end
assert(#oks == 2 and oks[1]:match("^OK:"), "Empfang bestaetigt")
-- 4) Bestaetigung beim Spieler: aus der Warteschlange
_G.ProjectONE = ONE
for _, o in ipairs(oks) do FB:Receive("ONEFB1", o, "WHISPER", "Entwickler-Realm") end
assert(#FB.Queue() == 0, "nach Bestaetigung leer")
-- doppelt angekommen: nur einmal gemerkt
DF:Receive("ONEFB1", "H:abc:1", "WHISPER", "X") DF:Receive("ONEFB1", "C:abc:1:v\nhallo", "WHISPER", "X")
DF:Receive("ONEFB1", "H:abc:1", "WHISPER", "X") DF:Receive("ONEFB1", "C:abc:1:v\nhallo", "WHISPER", "X")
assert(#store == 3)
assert(io.open(root .. "/ONE_Core/WhatsNew.lua"):read("*a"):find("ONE.Feedback:Open()", 1, true), "Knopf im Neuigkeiten-Fenster")
print("OK test_rueckmeldung_194")
