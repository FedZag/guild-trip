-- Offline-Test 0.9.6: Gildenchronik (gemeinsame Zeitleiste) und Fenster „Während du weg warst“.
-- Meilensteine (Zehnerstufen, Dungeons, Berufsschritte), Nachrichten (Maskierung, 255 Bytes), doppelte
-- Einträge, nur Gildenmitglieder, Abgleich mit nur EINER Antwort (höchstens 20 Einträge), Texte, Ansicht
-- und das Fenster beim Einloggen. Alle Namen sind erfunden.
local root = arg[1] or "src"
local function Region(kind, parent)
    local r = {kind = kind, parent = parent, shown = true, scripts = {}}
    setmetatable(r, {__index = function(_, k)
        if type(k) == "string" and k:match("^%u") and not k:match("^Get") and not k:match("^Is") then return function() end end
    end})
    function r:SetText(t) self.text = t end
    function r:GetText() return self.text end
    function r:Show() self.shown = true end
    function r:Hide() self.shown = false end
    function r:IsShown() return self.shown end
    function r:SetScript(e, fn) self.scripts[e] = fn end
    function r:CreateTexture() return Region("Texture", self) end
    function r:CreateFontString() return Region("FontString", self) end
    return r
end
CreateFrame = function(kind, _, parent) return Region(kind, parent) end
UIParent = Region("Frame")
UISpecialFrames = {}
date = os.date

-- Zeit: Server (Sekunden) und Spieluhr, Zeitgeber per Hand
local now = os.time({year = 2026, month = 12, day = 6, hour = 20, min = 0, sec = 0})
local clock = 1000
GetServerTime = function() return now end
GetTime = function() return clock end
local timers = {}
C_Timer = {After = function(secs, fn) timers[#timers + 1] = {at = clock + secs, fn = fn} end}
local function Run(secs)
    local stop = clock + secs
    while true do
        table.sort(timers, function(a, b) return a.at < b.at end)
        local t = timers[1]
        if not t or t.at > stop then break end
        table.remove(timers, 1)
        clock = math.max(clock, t.at)
        t.fn()
    end
    clock = stop
end

UnitName = function() return "Ichbin" end
UnitFullName = function() return "Ichbin", "Testwelt" end
UnitClass = function() return "Krieger", "WARRIOR" end
local inGuild = true
IsInGuild = function() return inGuild end
GetGuildInfo = function() return inGuild and "Die Testgilde" or nil end
local SECRET = setmetatable({}, {__tostring = function() return "geheim" end})
issecretvalue = function(v) return v == SECRET end
local sent = {}
C_ChatInfo = {SendAddonMessage = function(prefix, msg, ch) sent[#sent + 1] = {prefix = prefix, msg = msg, ch = ch} end,
    RegisterAddonMessagePrefix = function() return true end}
local roster = {}
local function Roster(...) roster = {} for _, n in ipairs({...}) do roster[#roster + 1] = {name = n .. "-Testwelt", online = true} end end
Roster("Ichbin", "Anna", "Ben", "Carla", "Dora")

local ONE = {db = {}, modules = {}, features = {}}
function ONE:Print() end
function ONE:RegisterFeature(id, def) self.features[id] = def end
_G.ProjectONE = ONE
local guild = {Roster = {Members = function() return roster end, Request = function() end}}
assert(loadfile(root .. "/ONE_Guild/Chronicle.lua"))("ONE_Guild", guild)
local C = guild.Chronicle
local function Plain(s) return (s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end
local function Count() return #C:List() end

-- 0) Schalter angemeldet, Standard an
assert(ONE.features["guild.chronicleShare"] and ONE.features["guild.chronicleLogin"])
assert(ONE.features["guild.chronicleShare"].get() == true and ONE.features["guild.chronicleLogin"].get() == true)

-- 1) Stufen: nur 10, 20, …, 60
assert(C:OnLevel(9) == nil and C:OnLevel(15) == nil and C:OnLevel(61) == nil and C:OnLevel(SECRET) == nil)
local e = C:OnLevel(10)
assert(e and e.kind == "L" and e.a == 10 and e.who == "Ichbin" and e.class == "WARRIOR", "Stufe 10")
assert(#sent == 1 and sent[1].prefix == "GTChron1" and sent[1].ch == "GUILD", "an die Gilde")
assert(sent[1].msg == "E|" .. now .. "|Ichbin|WARRIOR|L|10||", sent[1].msg)
assert(e.id == "Ichbin-" .. now .. "-L")
now = now + 60
assert(C:OnLevel(60) and Count() == 2)
-- Schalter aus: nichts gemeldet, nichts gesendet
ONE.features["guild.chronicleShare"].set(false)
now = now + 60
assert(C:OnLevel(20) == nil and Count() == 2 and #sent == 2)
ONE.features["guild.chronicleShare"].set(true)

-- 2) Dungeon aus dem Rueckblick (ONE_Dungeons kann fehlen)
assert(C:HookRecap() == false, "ohne ONE_Dungeons kein Fehler")
local runResult = {name = "Die Todesminen", secs = 2290, record = true}
ONE.ns = {dungeons = {Recap = {Finish = function() return runResult end}}}
assert(C:HookRecap() == true and C:HookRecap() == true)
now = now + 60
assert(ONE.ns.dungeons.Recap:Finish() == runResult, "Ergebnis bleibt")
local last = C:List()[Count()]
assert(last.kind == "D" and last.a == "Die Todesminen" and last.b == 2290 and last.c == "1")
assert(Plain(C.Text(last)) == "Ichbin: Die Todesminen in 38 Min. (neue Bestzeit)", Plain(C.Text(last)))
runResult = nil
local before = Count()
ONE.ns.dungeons.Recap:Finish()
assert(Count() == before, "zu kurzer Lauf: kein Eintrag")

-- 3) Berufe: Schritte 75/150/225/300, erster Blick nur merken
local profs = {{"Schmiedekunst", 70}, {"Bergbau", 149}}
GetProfessions = function() return 1, 2 end
GetProfessionInfo = function(i) return profs[i][1], "icon", profs[i][2], 300 end
assert(#C:CheckProfessions() == 0, "erster Stand: nur merken")
profs[1][2], profs[2][2] = 76, 151
now = now + 60
local hits = C:CheckProfessions()
assert(#hits == 2, "zwei Schritte")
local byKey = {}
for _, h in ipairs(hits) do byKey[h.a] = h.b end
assert(byKey.bs == 75 and byKey.mine == 150)
profs[1][2] = 230 -- zwei Schritte auf einmal (150 und 225): nur der hoechste
now = now + 60
hits = C:CheckProfessions()
assert(#hits == 1 and hits[1].b == 225 and Plain(C.Text(hits[1])) == "Ichbin ist jetzt Schmiedekunst 225", Plain(C.Text(hits[1])))
assert(#C:CheckProfessions() == 0, "kein Schritt: nichts")
-- Ersatzweg ueber die Fertigkeitenliste (Waffen und Ueberschriften zaehlen nicht)
GetProfessions = nil
GetNumSkillLines = function() return 4 end
local lines = {{"Berufe", true}, {"Kochkunst", false, false, 151}, {"Schwerter", false, false, 150}, {"First Aid", false, false, 75}}
GetSkillLineInfo = function(i) return lines[i][1], lines[i][2], lines[i][3], lines[i][4] end
local mine = C:MyProfessions()
assert(mine.cook == 151 and mine.aid == 75 and mine.Schwerter == nil and next(mine, next(mine, next(mine))) == nil)
GetNumSkillLines, GetSkillLineInfo = nil, nil
assert(next(C:MyProfessions()) == nil, "ohne Schnittstelle: leer, kein Fehler")

-- 4) Kodieren: Maskierung und 255 Bytes
local odd = {t = now, who = "Anna", class = "MAGE", kind = "D", a = "Kloster 50% | Bibliothek", b = 1800, c = ""}
local msg = C.Encode(odd)
assert(msg and not msg:find("50% ", 1, true) and select(2, msg:gsub("|", "")) == 7, msg)
local back = C.FromFields(C.Split(msg), 2)
assert(back and back.a == "Kloster 50% / Bibliothek" and back.b == 1800 and back.c == nil, "| wird / (keine Farbcodes)")
-- Haertung 0.9.7: Farb-/Bildcodes, Zeit unendlich oder in ferner Zukunft
local evil = C.FromFields(C.Split(C.Encode({t = now, who = "Anna", kind = "D", a = "|cffff0000Rot|r|TInterface\\x:0|t", b = 60})), 2)
assert(evil and not evil.a:find("|", 1, true), evil and evil.a)
assert(C.FromFields({"inf", "Anna", "", "L", "30", "", ""}) == nil, "unendlich")
assert(C.FromFields({tostring(now + 3 * 86400), "Anna", "", "L", "30", "", ""}) == nil, "Zukunft sperrt sonst den Abgleich")
assert(C.FromFields({tostring(now + 600), "Anna", "", "L", "30", "", ""}), "kleine Uhrabweichung ok")
assert(C.When(1e300) == "" and C.DayTitle(1e300) == "", "kaputte Zeit: kein Fehler")
local long = {t = now, who = "Anna", class = "MAGE", kind = "D", a = string.rep("ä", 80), b = 60}
msg = C.Encode(long)
assert(msg and #msg <= 255, "gekuerzt")
back = C.FromFields(C.Split(msg), 2)
assert(back.a == string.rep("ä", 30), "nicht mitten im Umlaut gekuerzt")
assert(C.Encode({t = now, who = string.rep("Anna", 6), class = "MAGE", kind = "D", a = string.rep("|", 70), b = 60, c = string.rep("|", 12)}) == nil,
    "ueber 255 Bytes (nach Maskierung): nicht senden")
assert(C.FromFields(C.Split("E|" .. now .. "|Anna|MAGE|L|11||"), 2) == nil, "Stufe 11 ist kein Meilenstein")
assert(C.FromFields(C.Split("E|" .. now .. "|Anna|MAGE|X|1||"), 2) == nil, "unbekannte Art")
assert(C.FromFields(C.Split("E|abc|Anna|MAGE|L|10||"), 2) == nil, "kaputte Zeit")

-- 5) Empfangen: doppelt nur einmal, nur Gildenmitglieder, kein Melden fuer andere
before = Count()
local annaMsg = "E|" .. (now - 30) .. "|Anna|MAGE|L|40||"
C:Receive("GTChron1", annaMsg, "GUILD", "Anna-Testwelt")
C:Receive("GTChron1", annaMsg, "GUILD", "Anna-Testwelt")
assert(Count() == before + 1, "doppelt nur einmal")
local function Find(id) for _, x in ipairs(C:List()) do if x.id == id then return x end end end
assert(Plain(C.Text(Find("Anna-" .. (now - 30) .. "-L"))) == "Anna hat Stufe 40 erreicht")
C:Receive("GTChron1", "E|" .. now .. "|Fremder|MAGE|L|50||", "GUILD", "Fremder-Testwelt")
C:Receive("GTChron1", "E|" .. now .. "|Anna|MAGE|L|50||", "GUILD", "Ben-Testwelt")
C:Receive("GTChron1", "E|" .. now .. "|Ben|ROGUE|L|50||", "WHISPER", "Ben-Testwelt")
C:Receive("GTChron1", "E|" .. now .. "|Ben|ROGUE|L|50||" .. string.rep("x", 250), "GUILD", "Ben-Testwelt")
C:Receive("ANDERS", "E|" .. now .. "|Ben|ROGUE|L|50||", "GUILD", "Ben-Testwelt")
assert(Count() == before + 1, "Fremde, falscher Absender, Fluestern, zu lang, anderes Praefix: nichts")
-- Mitgliederliste noch leer (direkt nach dem Einloggen): aufheben, spaeter pruefen
roster = {}
C.roster = nil
C:Receive("GTChron1", "E|" .. (now - 20) .. "|Ben|ROGUE|L|50||", "GUILD", "Ben-Testwelt")
assert(Count() == before + 1 and #C.pending == 1)
Roster("Ichbin", "Anna", "Ben", "Carla", "Dora")
C:OnEvent("GUILD_ROSTER_UPDATE")
assert(Count() == before + 2 and #C.pending == 0, "nach dem Laden der Liste angenommen")

-- 6) Abgleich: 30 weitere Eintraege, Anfrage -> nur EINE Antwort mit hoechstens 20 Eintraegen
for i = 1, 30 do
    C:Add(C.FromFields({tostring(now - 5000 + i), "Carla", "PRIEST", "D", "Burg Schattenfang", tostring(1200 + i), ""}, 1))
end
Run(10)
sent = {}
-- a) jemand anderes antwortet schneller: ich lasse es
C:Receive("GTChron1", "S|" .. (now - 6000) .. "|Dora12345", "GUILD", "Dora-Testwelt")
assert(#timers == 1 and #sent == 0, "Antwort wartet 1-4 Sekunden")
assert(timers[1].at - clock >= 1 and timers[1].at - clock <= 4)
C:Receive("GTChron1", "A|Dora12345", "GUILD", "Ben-Testwelt")
Run(5)
assert(#sent == 0, "schon beantwortet: nichts senden")
-- b) niemand antwortet: ich schicke A + Pakete
C:Receive("GTChron1", "S|" .. (now - 6000) .. "|Dora777", "GUILD", "Dora-Testwelt")
C:Receive("GTChron1", "S|" .. (now - 6000) .. "|Dora777", "GUILD", "Dora-Testwelt") -- doppelt angefragt
Run(30)
assert(sent[1].msg == "A|Dora777", sent[1] and sent[1].msg)
local got, fields, maxLen = {}, 0, 0
local answers = 0
for i = 2, #sent do
    local p = C.Split(sent[i].msg)
    if p[1] == "A" then answers = answers + 1 end
    if p[1] == "R" then
        assert(p[2] == "Dora777" and (#p - 2) % 7 == 0)
        maxLen = math.max(maxLen, #sent[i].msg)
        for k = 3, #p, 7 do got[#got + 1] = C.FromFields(p, k) end
    end
end
assert(answers == 0, "nur eine Antwort, auch bei doppelter Anfrage")
assert(#got == 20 and maxLen <= 255, "hoechstens 20 Eintraege, je Nachricht hoechstens 255 Bytes: " .. #got .. "/" .. maxLen)
assert(#sent - 1 < 20, "mehrere Eintraege je Nachricht")
local newest = C:List()[Count()]
assert(got[#got].id == newest.id, "die neuesten 20")
-- c) nichts Neueres: gar keine Antwort
sent, timers = {}, {}
C:Receive("GTChron1", "S|" .. (now + 999) .. "|Dora888", "GUILD", "Dora-Testwelt")
assert(#timers == 0 and #sent == 0)
-- d) Antwort empfangen (anderer Spieler): Eintraege kommen dazu, doppelte nicht
before = Count()
local pack = C.Pack("Anna1", {C.FromFields({tostring(now - 100), "Ben", "ROGUE", "P", "tail", "300", ""}, 1),
    C.FromFields({tostring(now - 90), "Anna", "MAGE", "L", "40", "", ""}, 1)})
assert(#pack == 1)
C:Receive("GTChron1", pack[1], "GUILD", "Carla-Testwelt")
C:Receive("GTChron1", pack[1], "GUILD", "Carla-Testwelt")
assert(Count() == before + 2, "Antwort aufgenommen, doppelt nicht")
assert(C.answered.Anna1 == true, "fremde Antwort gesehen")
assert(Plain(C.Text(Find("Ben-" .. (now - 100) .. "-P-tail"))) == "Ben ist jetzt Schneiderei 300")
-- e) hoechstens 300 Eintraege, die neuesten bleiben
for i = 1, 320 do C:Add(C.FromFields({tostring(now - 86400 - i), "Dora", "DRUID", "L", "10", "", ""}, 1)) end
assert(Count() == 300 and C:List()[300].t >= C:List()[1].t)
local seen = 0
for _ in pairs(C:Store().seen) do seen = seen + 1 end
assert(seen == 300, "gemerkte Ids passen zur Liste")

-- 7) Ansicht: neueste zuerst, je Tag eine Ueberschrift
local items = C:Items(now)
assert(items[1].header and items[1].text:find("^Heute · 06%.12%.2026"), items[1].text)
assert(items[2].entry and items[2].entry.t >= items[3].entry.t)
local headers = 0
for _, it in ipairs(items) do if it.header then headers = headers + 1 end end
assert(headers >= 2, "mehrere Tage")
assert(C.DayTitle(now - 86400, now):find("^Gestern"))
assert(C.When(now - 3600, now) == "heute " .. os.date("%H:%M", now - 3600) and C.When(now + 86400, now) == "morgen " .. os.date("%H:%M", now))
-- Seite bauen (Liste und Knoepfe als Attrappe)
local list
ONE.Kit = {List = function(_, _, opts) list = {opts = opts, SetItems = function(self, its) self.items = its end} return list end,
    page = {width = 726, height = 437, gap = 12, toolbarH = 26}, card = {pad = 16, bottom = 12},
    Card = function(_, parent, x, y, w, h) local f = Region("Frame", parent) f.x, f.y, f.w, f.h = x, y, w, h return f end,
    Text = function(_, parent, text) local fs = Region("FontString", parent) fs.text = text return fs end,
    CardAction = function(_, card, text, fn) local b = Region("Button", card) b.text = text b.scripts.OnClick = fn return b end}
ONE.Widgets = {Button = function(_, parent, text, w, h, point, x, y, fn) local b = Region("Button", parent) b.text = text b.scripts.OnClick = fn return b end}
local refresh = C:BuildView(Region("Frame"))
refresh()
assert(#list.items == #C:Items(), "Ansicht zeigt die Chronik")
assert(-C.viewLayout.top + C.viewLayout.height == 437, "Chronik-Karte endet unten an der Seite (726x437)")
local row = Region("Button")
row.cells = {text = Region("FontString")}
list.opts.render(row, list.items[2], row.cells)
assert(row.cells.text.text == list.items[2].text)

-- 8) Fenster „Während du weg warst“
-- frisch: nur echtes Einloggen, nicht /reload
ONE.db.guildChronicle = nil
C.frame, C.loginDone, timers, sent = nil, nil, {}, {}
local key = "Ichbin-Testwelt"
ONE.db.guildChronicleLastSeen = {[key] = now - 3600}
assert(C:OnEnteringWorld(false) == false and #timers == 1, "Neuladen: nur Berufe pruefen, kein Fenster")
timers = {}
-- Eintraege: 2 alte (vor dem Abmelden), 10 neue von anderen, 1 eigener
C:Add(C.FromFields({tostring(now - 7200), "Anna", "MAGE", "L", "30", "", ""}, 1))
C:Add(C.FromFields({tostring(now - 5000), "Ben", "ROGUE", "L", "30", "", ""}, 1))
for i = 1, 10 do C:Add(C.FromFields({tostring(now - 3000 + i * 60), i % 2 == 0 and "Carla" or "Dora", "PRIEST", "L", "20", "", ""}, 1)) end
C:Add(C.FromFields({tostring(now - 100), "Ichbin", "WARRIOR", "L", "60", "", ""}, 1))
assert(C:OnEnteringWorld(true) == true and C.since == now - 3600)
assert(C:OnEnteringWorld(true) == false, "nur einmal je Sitzung")
Run(5)
assert(sent[1] and sent[1].msg == "S|" .. (now - 100) .. "|" .. C.syncNr, sent[1] and sent[1].msg)
C:Receive("GTChron1", "S|" .. (now - 100) .. "|" .. C.syncNr, "GUILD", "Ichbin-Testwelt")
assert(#timers == 1, "eigene Anfrage nicht beantworten (nur das Fenster wartet)")
Run(10)
local f = C.frame
assert(f and f.shown, "Fenster nach dem Abgleich")
local body = Plain(f.body.text)
local n = select(2, body:gsub("\n", "\n")) + 1
assert(n == 9 and body:find("… und 2 weitere", 1, true), body)
assert(not body:find("Ichbin", 1, true) and not body:find("Anna", 1, true), "eigene und alte Eintraege nicht")
assert(body:find("Carla hat Stufe 20 erreicht", 1, true))
assert(Plain(f.sub.text):find("Seit deinem letzten Besuch", 1, true))
-- Knoepfe: Chronik oeffnen -> Gilde-Seite, Ansicht Chronik
local navigated
ONE.UI = {Navigate = function(_, id) navigated = id return true end}
f.open.scripts.OnClick()
assert(navigated == "guild-chronicle" and not f.shown)
-- nichts Neues und keine Ausfluege: kein Fenster
C.since = now
f:Hide()
assert(C:ShowAway(false, now) == false and not f.shown)
-- nur kommende Ausfluege (naechste 7 Tage): Fenster mit Ausflug
ONE.modules.dungeons = {CalendarTrips = function() return {
    {name = "Die Todesminen", start = now + 3600}, {name = "Zu spaet", start = now + 8 * 86400}, {name = "Vorbei", start = now - 60}} end}
assert(C:ShowAway(false, now) == true and f.shown)
body = Plain(f.body.text)
assert(body:find("Kommende Gildenausflüge", 1, true) and body:find("heute " .. os.date("%H:%M", now + 3600) .. "  Die Todesminen", 1, true)
    and not body:find("Zu spaet", 1, true) and not body:find("Vorbei", 1, true), body)
f.close.scripts.OnClick()
assert(not f.shown)
-- Schalter aus: kein Fenster
ONE.features["guild.chronicleLogin"].set(false)
assert(C:ShowAway(false, now) == false and not f.shown)
ONE.features["guild.chronicleLogin"].set(true)
-- Abmelden merkt die Zeit (auch beim Neuladen – dann zeigt es aber nichts)
now = now + 500
C:OnEvent("PLAYER_LOGOUT")
assert(ONE.db.guildChronicleLastSeen[key] == now)
-- ohne Gilde: nichts speichern, nichts senden
inGuild = false
sent = {}
assert(C:OnLevel(30) == nil and #sent == 0 and C:SendSync() == false)
-- Gildenname kam erst spaeter: Abgleich fasst nach
inGuild = true
Run(6)
assert(#sent == 1 and sent[1].msg:find("^S|"), "Abgleich nachgeholt")
-- volle Liste: aelter als der aelteste Eintrag wird nicht aufgenommen
local oldMax = C.max
C.max = #C:List()
local oldest = C:List()[1].t
assert(C:Add({id = "alt-1", t = oldest - 10, who = "Alt", kind = "L", a = 10}) == false)
assert(C:Add({id = "neu-1", t = now, who = "Neu", kind = "L", a = 10}) == true and C:List()[1].t >= oldest)
C.max = oldMax
print("OK test_chronik_204")
