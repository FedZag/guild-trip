-- Guild Trip: Gildenchronik und „Während du weg warst“ (0.9.6).
-- Gemeinsame Zeitleiste der Gilde – nur von Mitgliedern, die Guild Trip nutzen:
--   * Stufe 10, 20, 30, 40, 50 und 60 erreicht
--   * Dungeon geschafft (Name, Zeit, neue Bestzeit ja/nein) – kommt aus dem Dungeon-Rückblick
--   * Beruf auf 75, 150, 225 oder 300
-- Eigene Meilensteine gehen nur raus, wenn „Meine Meilensteine mit der Gilde teilen“ an ist (Standard an).
-- Nie in den Chat – nur unsichtbare Addon-Nachrichten an die Gilde.
-- Gespeichert je Gilde: ONE.db.guildChronicle[Gildenname] = {list = {...}, seen = {[id] = true}}, höchstens 300.
-- Nachrichten (Präfix GTChron1, Kanal GUILD, höchstens 255 Bytes; Felder mit „|“ getrennt,
-- in den Feldern werden %, | und Zeilenumbrüche als %25, %7C, %0A geschrieben):
--   E|t|wer|klasse|art|a|b|c          neuer Meilenstein (wer = Absender)
--   S|seit|nr                         Abgleich beim Einloggen: „schickt mir, was neuer ist als seit“
--   A|nr                              „ich antworte auf nr“ – alle anderen lassen es dann
--   R|nr|t|wer|klasse|art|a|b|c|t|…   Antwort, mehrere Einträge je Nachricht (7 Felder je Eintrag)
-- art: L = Stufe (a = Stufe), D = Dungeon (a = Name, b = Sekunden, c = 1 bei neuer Bestzeit),
--      P = Beruf (a = Berufs-Kürzel oder Name, b = Fertigkeit)
-- Beim echten Einloggen (nicht nach /reload) fragt Guild Trip nach Verpasstem und zeigt danach
-- das Fenster „Während du weg warst“ (neue Einträge + Gildenausflüge der nächsten 7 Tage).
local _, guild = ...
local ONE = _G.ProjectONE
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end

local C = {prefix = "GTChron1", max = 300, syncMax = 20, limit = 255, fields = 7,
    syncDelay = 4, awayDelay = 14, burst = 8, refill = 1.1,
    answered = {}, queue = {}, pending = {}, stats = {sent = 0, received = 0}}
guild.Chronicle = C
C.LEVELS = {[10] = true, [20] = true, [30] = true, [40] = true, [50] = true, [60] = true}
C.STEPS = {75, 150, 225, 300}
-- Berufe: Kürzel auf dem Draht, damit deutsche und englische Spiele sich verstehen
C.PROFS = {
    {key = "alc", de = "Alchemie", en = "Alchemy"}, {key = "bs", de = "Schmiedekunst", en = "Blacksmithing"},
    {key = "enc", de = "Verzauberkunst", en = "Enchanting"}, {key = "eng", de = "Ingenieurskunst", en = "Engineering"},
    {key = "herb", de = "Kräuterkunde", en = "Herbalism"}, {key = "lw", de = "Lederverarbeitung", en = "Leatherworking"},
    {key = "mine", de = "Bergbau", en = "Mining"}, {key = "skin", de = "Kürschnerei", en = "Skinning"},
    {key = "tail", de = "Schneiderei", en = "Tailoring"}, {key = "cook", de = "Kochkunst", en = "Cooking"},
    {key = "aid", de = "Erste Hilfe", en = "First Aid"}, {key = "fish", de = "Angeln", en = "Fishing"},
}
local PROF_BY_KEY, PROF_BY_NAME = {}, {}
for _, p in ipairs(C.PROFS) do
    PROF_BY_KEY[p.key] = p
    PROF_BY_NAME[p.de:lower()], PROF_BY_NAME[p.en:lower()] = p, p
end

-- ===== Kleine Helfer =====
local function Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local r = {pcall(fn, ...)}
    if r[1] then return unpack(r, 2, math.max(2, table.maxn(r))) end return nil
end
local function G(name) return rawget(_G, name) end
-- Forever: im Kampf koennen Spielwerte „geheim“ sein – dann nicht vergleichen/verketten
local function Secret(v)
    local fn = G("issecretvalue")
    if type(fn) ~= "function" then return false end
    local ok, s = pcall(fn, v)
    return ok and s and true or false
end
local function Plain(v) if Secret(v) then return nil end return v end
local function Now() return tonumber(Call(G("GetServerTime"))) or (os and os.time and os.time()) or 0 end
local function Clock() return tonumber(Call(G("GetTime"))) or 0 end
local function Short(name)
    if type(name) ~= "string" or Secret(name) then return nil end
    return name:match("^[^-]+") or name
end
local function After(secs, fn)
    if C_Timer and type(C_Timer.After) == "function" then C_Timer.After(secs, fn) return true end
    return false
end
local function DateFn() return G("date") or (os and os.date) end
local function MyName() return Short(Plain(Call(G("UnitName"), "player"))) end
local function CharKey()
    local name, realm = Call(G("UnitFullName"), "player")
    name = Plain(name) or Plain(Call(G("UnitName"), "player")) or "?"
    realm = Plain(realm)
    return (type(realm) == "string" and realm ~= "") and (name .. "-" .. realm) or name
end
local function GuildName()
    if not Call(G("IsInGuild")) then return nil end
    local name = Plain(Call(G("GetGuildInfo"), "player"))
    return type(name) == "string" and name ~= "" and name or nil
end
-- UTF-8: nicht mitten in einem Umlaut abschneiden
local function Clip(text, max)
    text = tostring(text or ""):gsub("[\r\n]", " ")
    if #text <= max then return text end
    local cut = max
    while cut > 0 and text:byte(cut + 1) and text:byte(cut + 1) >= 128 and text:byte(cut + 1) < 192 do cut = cut - 1 end
    return text:sub(1, cut)
end
C.Clip = Clip

-- ===== Schalter =====
function C:SharingOn() return not (ONE.db and ONE.db.guildChronicleShare == false) end
function C:LoginWindowOn() return not (ONE.db and ONE.db.guildChronicleLogin == false) end

-- ===== Speicher =====
function C:Store()
    local g = GuildName()
    if not (g and ONE.db) then return nil end
    ONE.db.guildChronicle = type(ONE.db.guildChronicle) == "table" and ONE.db.guildChronicle or {}
    local s = ONE.db.guildChronicle[g]
    if type(s) ~= "table" then s = {} ONE.db.guildChronicle[g] = s end
    s.list = type(s.list) == "table" and s.list or {}
    s.seen = type(s.seen) == "table" and s.seen or {}
    return s
end
function C:List() local s = self:Store() return s and s.list or {} end
function C:Newest()
    local list = self:List()
    return list[#list] and list[#list].t or 0
end

-- ===== Kodieren / Lesen =====
function C.Esc(v)
    return (tostring(v == nil and "" or v):gsub("[%%|\r\n]", function(ch) return ("%%%02X"):format(ch:byte()) end))
end
function C.Unesc(v) return (tostring(v or ""):gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end)) end
-- Trennen, leere Felder bleiben erhalten ("a||b" -> {"a", "", "b"})
function C.Split(msg)
    local out, pos = {}, 1
    while true do
        local s = msg:find("|", pos, true)
        if not s then out[#out + 1] = msg:sub(pos) break end
        out[#out + 1] = msg:sub(pos, s - 1)
        pos = s + 1
    end
    return out
end
-- Id = wer + Serverzeit + Art (bei Berufen + Kürzel: zwei Berufe können in derselben Sekunde steigen)
function C.Id(e) return e.who .. "-" .. e.t .. "-" .. e.kind .. (e.kind == "P" and ("-" .. tostring(e.a)) or "") end

-- Felder eines Eintrags (gekürzt, maskiert) fuer eine Nachricht
function C.Fields(e)
    return {tostring(math.floor(tonumber(e.t) or 0)), C.Esc(Clip(e.who, 24)), C.Esc(Clip(e.class or "", 12)), tostring(e.kind or ""),
        C.Esc(Clip(e.a, 60)), C.Esc(Clip(e.b, 12)), C.Esc(Clip(e.c, 12))}
end
-- Eintrag aus p[i] .. p[i + 6] lesen und pruefen; nil bei Unsinn
function C.FromFields(p, i)
    i = i or 1
    local t = tonumber(p[i])
    -- keine Steuer-/Farbcodes aus fremden Nachrichten (|c, |T, |H …): Steuerzeichen weg, | wird /
    local function Clean(v) return (C.Unesc(v):gsub("%c", ""):gsub("|", "/")) end
    local who, class, kind = Clean(p[i + 1]), Clean(p[i + 2]), p[i + 3]
    local a, b, c = Clean(p[i + 4]), Clean(p[i + 5]), Clean(p[i + 6])
    -- Zeit muss echt sein: nicht unendlich, nicht weiter als einen Tag in der Zukunft (sonst sperrt ein Eintrag
    -- den Abgleich fuer alle und date() liefert nil)
    if not t or t < 1 or t ~= math.floor(t) or t > Now() + 86400 then return nil end
    if who == "" or #who > 24 or who:find("[%s%-]") then return nil end
    if #class > 12 or class:find("[^%u]") then class = "" end
    local e = {t = t, who = who, class = class, kind = kind}
    if kind == "L" then
        local lvl = tonumber(a)
        if not (lvl and C.LEVELS[lvl]) then return nil end
        e.a = lvl
    elseif kind == "D" then
        local secs = tonumber(b)
        if a == "" or not secs or secs < 0 or secs > 86400 then return nil end
        e.a, e.b, e.c = a, math.floor(secs), c == "1" and "1" or nil
    elseif kind == "P" then
        local skill = tonumber(b)
        if a == "" or not skill or skill < 1 or skill > 450 then return nil end
        e.a, e.b = a, math.floor(skill)
    else
        return nil
    end
    e.id = C.Id(e)
    return e
end
-- Live-Nachricht (nil, wenn sie nicht in 255 Bytes passt)
function C.Encode(e)
    local msg = "E|" .. table.concat(C.Fields(e), "|")
    if #msg > C.limit then return nil end
    return msg
end
-- Antwort auf einen Abgleich: so viele Einträge je Nachricht, wie in 255 Bytes passen
function C.Pack(nr, list)
    local out, cur, head = {}, nil, "R|" .. nr
    for _, e in ipairs(list) do
        local part = "|" .. table.concat(C.Fields(e), "|")
        if #head + #part <= C.limit then
            if cur and #cur + #part <= C.limit then cur = cur .. part
            else
                if cur then out[#out + 1] = cur end
                cur = head .. part
            end
        end
    end
    if cur then out[#out + 1] = cur end
    return out
end

-- ===== Eintragen =====
local function Changed()
    if ONE.UI and ONE.UI.Refresh and ONE.UI.frame and ONE.UI.frame.IsShown and ONE.UI.frame:IsShown() then
        pcall(ONE.UI.Refresh, ONE.UI)
    end
end
-- true, wenn neu (doppelte Ids werden ignoriert)
function C:Add(e)
    local s = self:Store()
    if not (s and type(e) == "table" and e.id) or s.seen[e.id] then return false end
    local list = s.list
    -- volle Liste und älter als der älteste Eintrag: würde sofort wieder fallen
    if #list >= self.max and list[1] and (tonumber(e.t) or 0) <= (tonumber(list[1].t) or 0) then return false end
    list[#list + 1] = e
    s.seen[e.id] = true
    -- nach Zeit sortiert halten (Abgleich liefert auch Älteres)
    local i = #list
    while i > 1 and (list[i - 1].t or 0) > (list[i].t or 0) do list[i - 1], list[i] = list[i], list[i - 1] i = i - 1 end
    -- nur die neuesten behalten
    while #list > self.max do
        local old = table.remove(list, 1)
        if old and old.id then s.seen[old.id] = nil end
    end
    return true
end
-- die neuesten bis zu max Einträge mit t > since (älteste zuerst)
function C:Newer(since, max)
    local list, out = self:List(), {}
    for i = #list, 1, -1 do
        local e = list[i]
        if (e.t or 0) <= (since or 0) then break end
        table.insert(out, 1, e)
        if max and #out >= max then break end
    end
    return out
end

-- ===== Gildenmitglieder =====
function C:IsMe(sender)
    if guild.Presence and guild.Presence.IsMe then return guild.Presence:IsMe(sender) end
    local me, s = MyName(), Short(sender)
    return me ~= nil and s ~= nil and me:lower() == s:lower()
end
function C:IsMember(name)
    local short = Short(name)
    if not short then return false end
    local now = Clock()
    if not self.roster or now - (self.rosterAt or 0) > 30 then
        local set, n = {}, 0
        for _, m in ipairs(guild.Roster and guild.Roster:Members() or {}) do
            local s = Short(m.name)
            if s then set[s:lower()] = m n = n + 1 end
        end
        self.roster, self.rosterAt, self.rosterCount = set, now, n
    end
    return self.roster[short:lower()] ~= nil
end
function C:Member(name)
    local short = Short(name)
    if not short then return nil end
    self:IsMember(short)
    return self.roster and self.roster[short:lower()]
end
-- Liste noch leer (direkt nach dem Einloggen): Nachrichten kurz aufheben, bei GUILD_ROSTER_UPDATE erneut prüfen
function C:FlushPending()
    self.roster = nil
    local list = self.pending
    self.pending = {}
    for _, m in ipairs(list) do self:Receive(m[1], m[2], m[3], m[4]) end
end

-- ===== Senden (gebremst: 8 sofort, danach etwa eine je Sekunde) =====
function C:Send(msg)
    if type(msg) ~= "string" or #msg > self.limit then return false end
    if not (C_ChatInfo and type(C_ChatInfo.SendAddonMessage) == "function") then return false end
    if not Call(G("IsInGuild")) then return false end
    self.queue[#self.queue + 1] = msg
    self:Pump()
    return true
end
function C:Pump()
    local now = Clock()
    self.tokens = math.min(self.burst, (self.tokens or self.burst) + math.max(0, now - (self.tokenAt or now)) / self.refill)
    self.tokenAt = now
    while #self.queue > 0 and self.tokens >= 1 do
        local msg = table.remove(self.queue, 1)
        Call(C_ChatInfo.SendAddonMessage, self.prefix, msg, "GUILD")
        self.stats.sent = self.stats.sent + 1
        self.tokens = self.tokens - 1
    end
    if #self.queue > 0 and not self.waiting then
        self.waiting = After(.5, function() C.waiting = nil C:Pump() end) or nil
    end
end

-- ===== Eigene Meilensteine =====
function C:Announce(kind, a, b, c)
    if not self:SharingOn() then return nil end
    local s = self:Store()
    local who = MyName()
    if not (s and who) then return nil end
    local _, class = Call(G("UnitClass"), "player")
    class = Plain(class)
    -- einmal durch Kodieren und Lesen: gleiche Kürzung und Prüfung wie bei allen anderen
    local e = C.FromFields(C.Split(table.concat(C.Fields({t = Now(), who = who, class = type(class) == "string" and class or "",
        kind = kind, a = a, b = b, c = c}), "|")), 1)
    if not e or not self:Add(e) then return nil end
    local msg = C.Encode(e)
    if msg then self:Send(msg) end
    Changed()
    return e
end
function C:OnLevel(level)
    level = tonumber(Plain(level))
    if level and C.LEVELS[level] then return self:Announce("L", level) end
end
function C:OnDungeon(run)
    if type(run) ~= "table" or type(run.name) ~= "string" or Secret(run.name) then return nil end
    return self:Announce("D", run.name, math.floor(tonumber(run.secs) or 0), run.record and "1" or "")
end
-- Dungeon-Rückblick melden lassen (ONE_Dungeons kann fehlen oder später laden)
function C:HookRecap()
    if self.recapHooked then return true end
    local dg = ONE.ns and ONE.ns.dungeons
    local R = dg and dg.Recap
    if not (R and type(R.Finish) == "function") then return false end
    local finish = R.Finish
    R.Finish = function(r, ...)
        local run = finish(r, ...)
        if run then pcall(C.OnDungeon, C, run) end
        return run
    end
    self.recapHooked = true
    return true
end

-- Berufe: Kürzel -> Fertigkeit (GetProfessions, sonst GetSkillLineInfo; ohne beides leer)
function C.ProfKey(name)
    if type(name) ~= "string" or Secret(name) then return nil end
    local p = PROF_BY_NAME[name:lower()]
    return p and p.key or nil
end
function C:MyProfessions()
    local out = {}
    if type(G("GetProfessions")) == "function" and type(G("GetProfessionInfo")) == "function" then
        local list = {Call(G("GetProfessions"))}
        for i = 1, 6 do
            local index = list[i]
            if type(index) == "number" then
                local name, _, skill = Call(G("GetProfessionInfo"), index)
                local key, rank = C.ProfKey(Plain(name)), tonumber(Plain(skill))
                if key and rank then out[key] = rank end
            end
        end
    end
    if next(out) == nil and type(G("GetNumSkillLines")) == "function" and type(G("GetSkillLineInfo")) == "function" then
        local n = tonumber(Call(G("GetNumSkillLines"))) or 0
        for i = 1, math.min(n, 80) do
            local name, isHeader, _, rank = Call(G("GetSkillLineInfo"), i)
            local key = not isHeader and C.ProfKey(Plain(name))
            rank = tonumber(Plain(rank))
            if key and rank then out[key] = rank end
        end
    end
    return out
end
function C:ProfStore()
    if not ONE.db then return {} end
    ONE.db.guildChronicleProf = type(ONE.db.guildChronicleProf) == "table" and ONE.db.guildChronicleProf or {}
    local key = CharKey()
    if type(ONE.db.guildChronicleProf[key]) ~= "table" then ONE.db.guildChronicleProf[key] = {} end
    return ONE.db.guildChronicleProf[key]
end
-- Vergleicht mit dem letzten bekannten Stand; neuer Beruf zählt erst ab dem nächsten Schritt
function C:CheckProfessions()
    local store, hits = self:ProfStore(), {}
    for key, skill in pairs(self:MyProfessions()) do
        local old = tonumber(store[key])
        store[key] = skill
        if old then
            local best
            for _, step in ipairs(C.STEPS) do if old < step and skill >= step then best = step end end
            if best then hits[#hits + 1] = self:Announce("P", key, best) end
        end
    end
    return hits
end
function C:ScheduleProfCheck(secs)
    if self.profWaiting then return end
    self.profWaiting = true
    if not After(secs or 1, function() C.profWaiting = nil pcall(C.CheckProfessions, C) end) then
        self.profWaiting = nil
        pcall(self.CheckProfessions, self)
    end
end

-- ===== Abgleich =====
function C:SendSync(try)
    -- Gildenname kommt beim Einloggen manchmal erst spaeter: bis zu 5 Mal nachfassen
    if not GuildName() then
        try = (try or 0) + 1
        if try <= 5 then After(5, function() C:SendSync(try) end) end
        return false
    end
    -- „schickt mir alles, was neuer ist als mein neuester Eintrag“
    local since = math.max(self:Newest(), 0)
    self.syncNr = (MyName() or "x"):sub(1, 6) .. (Now() % 100000)
    self.answered[self.syncNr] = true -- eigene Anfrage nie selbst beantworten
    return self:Send("S|" .. since .. "|" .. C.Esc(self.syncNr))
end
function C:OnSyncRequest(since, nr)
    if self.answered[nr] then return false end
    if #self:Newer(since, 1) == 0 then return false end
    local delay = 1 + (math.random and math.random() * 3 or 1.5)
    if not After(delay, function() C:Answer(nr, since) end) then self:Answer(nr, since) end
    return true
end
-- Antwort: nur, wenn noch niemand geantwortet hat; höchstens 20 Einträge
function C:Answer(nr, since)
    if self.answered[nr] then return 0 end
    self.answered[nr] = true
    local list = self:Newer(since, self.syncMax)
    if #list == 0 then return 0 end
    self:Send("A|" .. C.Esc(nr))
    for _, msg in ipairs(C.Pack(C.Esc(nr), list)) do self:Send(msg) end
    return #list
end

-- ===== Empfangen =====
function C:Receive(prefix, msg, channel, sender)
    if prefix ~= self.prefix or channel ~= "GUILD" or type(msg) ~= "string" or type(sender) ~= "string" then return end
    if Secret(msg) or Secret(sender) or #msg > self.limit then return end
    if self:IsMe(sender) then return end
    if not self:IsMember(sender) then
        -- Liste noch nicht geladen: aufheben und nach GUILD_ROSTER_UPDATE erneut prüfen
        if (self.rosterCount or 0) == 0 and #self.pending < 60 then
            self.pending[#self.pending + 1] = {prefix, msg, channel, sender}
            if guild.Roster then guild.Roster:Request() end
        end
        return
    end
    self.stats.received = self.stats.received + 1
    local p = C.Split(msg)
    local kind = p[1]
    if kind == "E" and #p == 8 then
        local e = C.FromFields(p, 2)
        -- nur eigene Meilensteine live melden (kein Melden für andere)
        if e and e.who:lower() == Short(sender):lower() and self:Add(e) then Changed() end
    elseif kind == "S" then
        local since, nr = tonumber(p[2]), p[3] and C.Unesc(p[3])
        if since and nr and nr ~= "" and #nr <= 16 then self:OnSyncRequest(since, nr) end
    elseif kind == "A" then
        if p[2] and p[2] ~= "" then self.answered[C.Unesc(p[2])] = true end
    elseif kind == "R" then
        if p[2] and p[2] ~= "" then self.answered[C.Unesc(p[2])] = true end
        local n, added = #p - 2, false
        if n > 0 and n % self.fields == 0 then
            for i = 3, #p, self.fields do
                local e = C.FromFields(p, i)
                if e and self:Add(e) then added = true end
            end
        end
        if added then Changed() end
    end
end

-- ===== Texte =====
local function ClassCode(class)
    local r, g, b = 1, 1, 1
    if guild.UI and guild.UI.ClassColor and class and class ~= "" then r, g, b = guild.UI.ClassColor(class)
    else
        local c = RAID_CLASS_COLORS and class and RAID_CLASS_COLORS[class]
        if c then r, g, b = c.r, c.g, c.b end
    end
    return ("|cff%02x%02x%02x"):format(math.floor(r * 255 + .5), math.floor(g * 255 + .5), math.floor(b * 255 + .5))
end
function C.ProfName(a)
    local p = PROF_BY_KEY[a]
    return p and T(p.de) or tostring(a or "?")
end
local function Minutes(secs) return math.max(1, math.floor((secs or 0) / 60 + .5)) end
-- „Anna hat Stufe 60 erreicht“ (Name in Klassenfarbe)
function C.Text(e)
    local name = ClassCode(e.class) .. (e.who or "?") .. "|r"
    if e.kind == "L" then return T("%s hat Stufe %d erreicht", name, tonumber(e.a) or 0)
    elseif e.kind == "D" then
        local line = T("%s: %s in %d Min.", name, e.a or "?", Minutes(e.b))
        if e.c == "1" then line = line .. " |cff40ff40" .. T("(neue Bestzeit)") .. "|r" end
        return line
    elseif e.kind == "P" then return T("%s ist jetzt %s %d", name, C.ProfName(e.a), tonumber(e.b) or 0)
    end
    return "?"
end
local DAYS = {"So", "Mo", "Di", "Mi", "Do", "Fr", "Sa"}
local function SameDay(a, b) return a.year == b.year and a.yday == b.yday end
-- „heute 20:15“, „gestern 09:30“, „morgen 20:00“, sonst „Fr 04.12. 20:00“
function C.When(t, now)
    local date = DateFn()
    if not date then return "" end
    now = now or Now()
    local d = date("*t", tonumber(t) or 0)
    if type(d) ~= "table" then return "" end
    local clock = ("%02d:%02d"):format(d.hour, d.min)
    if SameDay(d, date("*t", now)) then return T("heute %s", clock) end
    if SameDay(d, date("*t", now - 86400)) then return T("gestern %s", clock) end
    if SameDay(d, date("*t", now + 86400)) then return T("morgen %s", clock) end
    return ("%s %02d.%02d. %s"):format(T(DAYS[d.wday] or ""), d.day, d.month, clock)
end
-- Überschrift je Tag: „Heute · 06.12.2026“, „Gestern · …“, „Fr · 04.12.2026“
function C.DayTitle(t, now)
    local date = DateFn()
    if not date then return "" end
    now = now or Now()
    local d = date("*t", tonumber(t) or 0)
    if type(d) ~= "table" then return "" end
    local label = SameDay(d, date("*t", now)) and T("Heute") or SameDay(d, date("*t", now - 86400)) and T("Gestern")
        or T(DAYS[d.wday] or "")
    return ("%s · %02d.%02d.%04d"):format(label, d.day, d.month, d.year)
end

-- Zeilen fuer die Ansicht: neueste zuerst, je Tag eine Überschrift
function C:Items(now)
    local list, out, last = self:List(), {}, nil
    local date = DateFn()
    for i = #list, 1, -1 do
        local e = list[i]
        local day = date and date("%Y-%m-%d", tonumber(e.t) or 0) or ""
        if day ~= last then
            last = day
            out[#out + 1] = {key = "d" .. day, header = true, text = C.DayTitle(e.t, now)}
        end
        local clock = date and date("%H:%M", tonumber(e.t) or 0) or ""
        out[#out + 1] = {key = e.id, entry = e, text = "|cff9d9d9d" .. clock .. "|r  " .. C.Text(e)}
    end
    return out
end

-- ===== Ansicht „Chronik“ auf der Gilde-Seite =====
local function FS(parent, font, x, y, w, role)
    local fs = parent:CreateFontString(nil, "OVERLAY", font)
    fs:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    if w and fs.SetWidth then fs:SetWidth(w) end
    if fs.SetJustifyH then fs:SetJustifyH("LEFT") end
    if role and ONE.Themes and ONE.Themes.RegisterText then pcall(ONE.Themes.RegisterText, ONE.Themes, fs, role) end
    return fs
end
-- Ansicht Gilde › Chronik (Neuaufbau 06.12.2026): eine Karte ueber die ganze Seite – oben ein Satz,
-- was hier steht, darunter die Zeitleiste, unten "Optionen" und ob die eigenen Meilensteine geteilt werden.
function C:BuildView(panel)
    local Kit = ONE.Kit
    local W = Kit.page and Kit.page.width or 726
    local H = Kit.page and Kit.page.height or 437
    local PAD, BOTTOM = Kit.card.pad, Kit.card.bottom
    local title = FS(panel, "GTFont_GameFontNormalLarge", 0, -4, W, "accent")
    title:SetText(T("Gildenchronik"))
    local summary = FS(panel, "GTFont_GameFontHighlightSmall", 0, -30, W, "soft")
    local lift, top = 0, 52
    if ONE.UI and ONE.UI.LiftPage and ONE.UI:LiftPage(panel, 46) then lift, top = 46, 0 ONE.UI:RetireButtons(title, summary) end
    local CH = H - top
    local card = Kit:Card(panel, 0, -(lift + top), W, CH)
    local IW = W - 2 * PAD
    Kit:Text(card, "Meilensteine aus der Gilde – Stufen, Dungeons und Berufe von allen, die Guild Trip nutzen.",
        "small", "soft", PAD, -14, IW, "wrap", 2)
    local ACTY = -(CH - BOTTOM - 26)
    local LISTY = -42
    local list = Kit:List(card, {x = PAD, y = LISTY, width = IW, height = -ACTY - 8 + LISTY, rowHeight = 22,
        columns = {{key = "text", title = "CHRONIK", width = IW - 24 - 6, indent = 8}},
        render = function(row, it, cells)
            cells.text:SetText(it.text)
            -- Tagesueberschrift in Akzentfarbe, Eintraege in normaler Schrift (Farbrollen statt fester Werte)
            local th = ONE.Themes
            local pal = th and th.Current and th:Current() or {}
            local c = (Kit.TextColor and Kit:TextColor(pal, it.header and "accent" or "text")) or pal.text or {1, 1, 1}
            cells.text:SetTextColor(c[1], c[2], c[3])
        end,
        onClick = function(row, it)
            local e = it.entry
            if e and ONE.PlayerMenu and ONE.PlayerMenu.Open then
                local m = C:Member(e.who)
                ONE.PlayerMenu:Open(row, m and m.name or e.who, {online = m and m.online or false})
            end
        end,
        onEnter = function(row, it)
            local e = it.entry
            if not (e and GameTooltip) then return end
            GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
            GameTooltip:SetText(e.who)
            GameTooltip:AddLine(C.When(e.t), 1, 1, 1)
            GameTooltip:AddLine(T("Klick: Flüstern, Einladen …"), .8, .8, .8)
            GameTooltip:Show()
        end,
    })
    local empty = Kit:Text(card, "Noch keine Einträge. Schafft jemand aus der Gilde mit Guild Trip eine neue Zehnerstufe, einen Dungeon oder einen Berufsschritt (75, 150, 225, 300), steht es hier.",
        "small", "soft", PAD + 8, LISTY - 34, IW - 16, "wrap", 0)
    local options = Kit:CardAction(card, T("Optionen"), function()
        if ONE.UI and ONE.UI.OpenOptions then ONE.UI:OpenOptions("guild") end
    end)
    local share = Kit:Text(card, "", "small", "soft", PAD + 176 + 12, ACTY - 6, IW - 176 - 12, "line")
    C.viewLayout = {card = card, top = -(lift + top), height = CH, options = options}
    return function()
        local items = C:Items()
        list:SetItems(items)
        local n, people = 0, {}
        for _, e in ipairs(C:List()) do n = n + 1 people[e.who] = true end
        local p = 0
        for _ in pairs(people) do p = p + 1 end
        summary:SetText(GuildName() and T("%d Einträge von %d Mitgliedern", n, p) or T("Keine Gilde"))
        if lift > 0 and ONE.UI.SetContext then ONE.UI:SetContext("guild-chronicle", summary:GetText()) end
        if n == 0 then empty:Show() else empty:Hide() end
        share:SetText(C:SharingOn() and T("Deine Meilensteine werden mit der Gilde geteilt.")
            or T("Deine Meilensteine werden nicht geteilt (Optionen › Gilde)."))
    end
end

-- ===== Fenster „Während du weg warst“ =====
function C:WindowStore()
    if not ONE.db then return {} end
    ONE.db.guildChronicleWindow = type(ONE.db.guildChronicleWindow) == "table" and ONE.db.guildChronicleWindow or {}
    return ONE.db.guildChronicleWindow
end
C.LOOK = {
    id = "guildAway", title = "Während du weg warst: Aussehen", key = "look",
    store = function() return C:WindowStore() end,
    presets = {{value = "standard", bg = "glass", text = "Standard", tooltip = "Neues aus der Gilde und kommende Ausflüge."}},
    defaultPreset = "standard", defaultBg = "glass",
    roles = {
        {key = "title", label = "Überschrift", default = {1, .82, 0}},
        {key = "text", label = "Text", default = {.92, .92, .92}},
    },
    onChange = function() C:ApplyLook() end,
}
function C:ApplyLook()
    local f = self.frame
    local WL = ONE.WindowLook
    if not (f and WL) then return end
    if WL.ApplyBg then pcall(WL.ApplyBg, self.LOOK, f.bg, f.edges) end
    if WL.Color then
        local r, g, b = WL.Color(self.LOOK, "title")
        if r then f.title:SetTextColor(r, g, b) end
        r, g, b = WL.Color(self.LOOK, "text")
        if r then f.body:SetTextColor(r, g, b) f.sub:SetTextColor(r * .75, g * .75, b * .75) end
    end
end
local function Button(parent, label, width, point, x, y, fn, style)
    if ONE.Widgets and ONE.Widgets.Button then
        return ONE.Widgets:Button(parent, label, width, 22, point, x, y, fn, style)
    end
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(width, 22)
    b:SetPoint(point, parent, point, x, y)
    b:SetText(label)
    b:SetScript("OnClick", fn)
    return b
end
function C:Frame()
    if self.frame then return self.frame end
    local f = CreateFrame("Frame", "GuildTripWhileAway", UIParent)
    f:SetSize(380, 200)
    local pos = self:WindowStore().pos
    if type(pos) == "table" and type(pos[1]) == "number" then f:SetPoint("CENTER", UIParent, "CENTER", pos[1], pos[2])
    else f:SetPoint("TOP", UIParent, "TOP", 0, -140) end
    if f.SetFrameStrata then f:SetFrameStrata("DIALOG") end
    if f.SetClampedToScreen then f:SetClampedToScreen(true) end
    if f.SetMovable then f:SetMovable(true) end
    if f.EnableMouse then f:EnableMouse(true) end
    if f.RegisterForDrag then f:RegisterForDrag("LeftButton") end
    f:SetScript("OnDragStart", function(w) w:StartMoving() end)
    f:SetScript("OnDragStop", function(w)
        w:StopMovingOrSizing()
        local x, y = w:GetCenter()
        local ux, uy = UIParent:GetCenter()
        if x and ux then C:WindowStore().pos = {math.floor(x - ux + .5), math.floor(y - uy + .5)} end
    end)
    f.bg = f:CreateTexture(nil, "BACKGROUND")
    f.bg:SetAllPoints(f)
    if f.bg.SetColorTexture then f.bg:SetColorTexture(.10, .13, .19, .72) end
    f.edges = {}
    for i, side in ipairs({{"TOPLEFT", "TOPRIGHT"}, {"BOTTOMLEFT", "BOTTOMRIGHT"}}) do
        local e = f:CreateTexture(nil, "BORDER")
        e:SetPoint(side[1], f, side[1], 0, 0)
        e:SetPoint(side[2], f, side[2], 0, 0)
        e:SetHeight(i == 1 and 1 or 2)
        f.edges[i] = e
    end
    f.title = FS(f, "GTFont_GameFontNormalLarge", 12, -10, 330)
    f.title:SetText(T("Während du weg warst"))
    f.sub = FS(f, "GTFont_GameFontHighlightSmall", 12, -32, 356)
    f.body = FS(f, "GTFont_GameFontHighlightSmall", 12, -52, 356)
    if f.body.SetSpacing then f.body:SetSpacing(3) end
    f.open = Button(f, T("Chronik öffnen"), 140, "BOTTOMLEFT", 12, 10, function() C:OpenChronicle() end, "primary")
    f.close = Button(f, T("Schließen"), 100, "BOTTOMRIGHT", -12, 10, function() f:Hide() end)
    -- Zahnrad nur beim Drüberfahren, Rechtsklick-Menü (Regel für alle Zusatzfenster)
    local gear = CreateFrame("Button", nil, f)
    gear:SetSize(16, 16)
    gear:SetPoint("TOPRIGHT", f, "TOPRIGHT", -8, -8)
    local gi = gear:CreateTexture(nil, "ARTWORK")
    gi:SetAllPoints(gear)
    if gi.SetTexture then gi:SetTexture("Interface\\Buttons\\UI-OptionsButton") end
    gear:SetScript("OnClick", function() if ONE.WindowLook and ONE.WindowLook.Toggle then ONE.WindowLook:Toggle(C.LOOK, f) end end)
    f.gear = gear
    if ONE.WindowLook and ONE.WindowLook.Attach then
        ONE.WindowLook:Attach(f, gear, {def = C.LOOK, frameClick = true, title = "Während du weg warst", category = "guild",
            settings = {"guild.chronicleLogin", "guild.chronicleShare"}, menu = function()
                return {{text = "Chronik öffnen", func = function() C:OpenChronicle() end}}
            end})
    end
    if UISpecialFrames then table.insert(UISpecialFrames, "GuildTripWhileAway") end -- ESC schließt
    f:Hide()
    self.frame = f
    self:ApplyLook()
    return f
end
function C:OpenChronicle()
    if self.frame then self.frame:Hide() end
    if ONE.UI and ONE.UI.Navigate then ONE.UI:Navigate("guild-chronicle") end
end
-- Kommende Gildenausflüge (ONE_Dungeons, falls da) in den nächsten 7 Tagen
function C:UpcomingTrips(now)
    now = now or Now()
    local dm = ONE.modules and ONE.modules.dungeons
    if not (dm and type(dm.CalendarTrips) == "function") then return {} end
    local ok, trips = pcall(dm.CalendarTrips, dm)
    local out = {}
    for _, t in ipairs(ok and type(trips) == "table" and trips or {}) do
        if type(t.start) == "number" and t.start >= now and t.start <= now + 7 * 86400 then out[#out + 1] = t end
    end
    table.sort(out, function(a, b) return a.start < b.start end)
    return out
end
-- Neues seit dem letzten Abmelden (ohne eigene Einträge), neueste zuerst
function C:AwayEntries(now)
    now = now or Now()
    local since = self.since or (now - 7 * 86400)
    local me = MyName()
    local out = {}
    for _, e in ipairs(self:Newer(since)) do
        if not (me and e.who:lower() == me:lower()) then table.insert(out, 1, e) end
    end
    return out
end
C.AWAY_LINES = 8
function C:AwayLines(now)
    now = now or Now()
    local entries, trips = self:AwayEntries(now), self:UpcomingTrips(now)
    local lines = {}
    for i, e in ipairs(entries) do
        if i > self.AWAY_LINES then lines[#lines + 1] = T("… und %d weitere", #entries - self.AWAY_LINES) break end
        lines[#lines + 1] = "|cff9d9d9d" .. C.When(e.t, now) .. "|r  " .. C.Text(e)
    end
    if #trips > 0 then
        if #lines > 0 then lines[#lines + 1] = " " end
        lines[#lines + 1] = "|cffffd100" .. T("Kommende Gildenausflüge") .. "|r"
        for i, t in ipairs(trips) do
            if i > 4 then lines[#lines + 1] = T("… und %d weitere", #trips - 4) break end
            lines[#lines + 1] = "|cff9d9d9d" .. C.When(t.start, now) .. "|r  " .. tostring(t.name or "?")
        end
    end
    return lines, #entries, #trips
end
-- force = auch ohne Schalter (z. B. /trip chronik weg); Rückgabe true, wenn gezeigt
function C:ShowAway(force, now)
    if not force and not self:LoginWindowOn() then return false end
    now = now or Now()
    local lines, nEntries, nTrips = self:AwayLines(now)
    if nEntries == 0 and nTrips == 0 then return false end
    local f = self:Frame()
    f.sub:SetText(self.since and T("Seit deinem letzten Besuch (%s)", C.When(self.since, now)) or T("Aus den letzten 7 Tagen"))
    f.body:SetText(table.concat(lines, "\n"))
    local h = f.body.GetStringHeight and tonumber(f.body:GetStringHeight()) or nil
    f:SetHeight(math.max(130, 52 + (h and h > 0 and h or #lines * 15) + 46))
    self:ApplyLook()
    f:Show()
    return true
end

-- ===== Einloggen / Abmelden =====
function C:LastSeenStore()
    if not ONE.db then return {} end
    ONE.db.guildChronicleLastSeen = type(ONE.db.guildChronicleLastSeen) == "table" and ONE.db.guildChronicleLastSeen or {}
    return ONE.db.guildChronicleLastSeen
end
function C:SaveLastSeen() self:LastSeenStore()[CharKey()] = Now() end
-- Nur echtes Einloggen (isInitialLogin), nicht /reload
function C:OnEnteringWorld(isInitialLogin)
    self:HookRecap()
    self:ScheduleProfCheck(3)
    if isInitialLogin ~= true or self.loginDone then return false end
    self.loginDone = true
    self.since = tonumber(self:LastSeenStore()[CharKey()])
    if guild.Roster then guild.Roster:Request() end
    After(self.syncDelay, function() C:SendSync() end)
    After(self.awayDelay, function() pcall(C.ShowAway, C) end)
    return true
end
function C:OnEvent(event, a, b, c, d)
    if event == "CHAT_MSG_ADDON" then self:Receive(a, b, c, d)
    elseif event == "PLAYER_ENTERING_WORLD" then self:OnEnteringWorld(a)
    elseif event == "PLAYER_LEVEL_UP" then self:OnLevel(a)
    elseif event == "SKILL_LINES_CHANGED" or event == "CHAT_MSG_SKILL" then self:ScheduleProfCheck(1)
    elseif event == "GUILD_ROSTER_UPDATE" or event == "PLAYER_GUILD_UPDATE" then self:FlushPending()
    elseif event == "PLAYER_LOGOUT" then self:SaveLastSeen()
    end
end

-- Kurz auf der Gilde-Seite („In der Gilde los“): die zwei neuesten Einträge der letzten 24 Stunden
function C:FeedItems(now)
    now = now or Now()
    local out = {}
    local list = self:List()
    for i = #list, 1, -1 do
        local e = list[i]
        if (e.t or 0) < now - 86400 or #out >= 2 then break end
        out[#out + 1] = {icon = "Interface\\Icons\\INV_Misc_Book_09", link = "guild-chronicle", sort = 40 + #out / 10, text = C.Text(e)}
    end
    return out
end

function C:Initialize()
    if C_ChatInfo and type(C_ChatInfo.RegisterAddonMessagePrefix) == "function" then
        Call(C_ChatInfo.RegisterAddonMessagePrefix, self.prefix)
    end
    local f = CreateFrame("Frame")
    for _, ev in ipairs({"CHAT_MSG_ADDON", "PLAYER_ENTERING_WORLD", "PLAYER_LEVEL_UP", "SKILL_LINES_CHANGED", "CHAT_MSG_SKILL",
        "GUILD_ROSTER_UPDATE", "PLAYER_GUILD_UPDATE", "PLAYER_LOGOUT"}) do
        pcall(f.RegisterEvent, f, ev)
    end
    f:SetScript("OnEvent", function(_, event, ...) C:OnEvent(event, ...) end)
    self.events = f
    self:HookRecap()
    -- derselbe Schalter auch unter Optionen › Teilen (dort steht alles, was an die Gilde geht)
    if ONE.UI and ONE.UI.AddShareOption then
        ONE.UI:AddShareOption({id = "chronicle", module = "guild", order = 20, label = "Meine Meilensteine mit der Gilde teilen",
            tooltip = "Neue Zehnerstufe, geschaffte Dungeons und Berufsschritte erscheinen in der Gildenchronik der anderen Mitglieder mit Guild Trip.",
            get = function() return C:SharingOn() end,
            set = function(on) if ONE.db then ONE.db.guildChronicleShare = on and true or false end end})
    end
    if ONE.RegisterSlash then
        ONE:RegisterSlash("chronik", function(rest)
            if rest == "weg" or rest == "away" then
                if not C:ShowAway(true) then ONE:Print(T("Seit deinem letzten Besuch gibt es nichts Neues.")) end
            else
                C:OpenChronicle()
            end
        end, T("Gildenchronik öffnen: /trip chronik, Fenster „Während du weg warst“: /trip chronik weg"))
    end
end

-- Schalter in Optionen › Gilde (und „Teilen“ zusätzlich in Optionen › Teilen)
if ONE.RegisterFeature then
    ONE:RegisterFeature("guild.chronicleShare", {module = "guild", section = "Gildenchronik", order = 30,
        label = "Meine Meilensteine mit der Gilde teilen",
        tooltip = "Neue Zehnerstufe, geschaffte Dungeons (mit Zeit) und Berufsschritte (75, 150, 225, 300) erscheinen in der Gildenchronik – nur bei Mitgliedern mit Guild Trip, nie im Chat.",
        get = function() return C:SharingOn() end,
        set = function(on) if ONE.db then ONE.db.guildChronicleShare = on and true or false end end})
    ONE:RegisterFeature("guild.chronicleLogin", {module = "guild", section = "Gildenchronik", order = 31,
        label = "„Während du weg warst“ beim Einloggen zeigen",
        tooltip = "Nach dem Einloggen (nicht nach /reload) ein kleines Fenster mit dem, was in der Gilde passiert ist, und den Gildenausflügen der nächsten 7 Tage. Nur wenn es etwas Neues gibt.",
        get = function() return C:LoginWindowOn() end,
        set = function(on) if ONE.db then ONE.db.guildChronicleLogin = on and true or false end end})
end
