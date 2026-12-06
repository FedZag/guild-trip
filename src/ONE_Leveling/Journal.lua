-- Guild Trip Quest-Fuehrung: Reisetagebuch (0.7.1).
-- Merkt sich je Charakter, was du erlebt hast – mit Datum, Uhrzeit und Ort:
--   * Quest abgegeben (mit Stufe der Quest)        * Stufe erreicht (und wie lange die Stufe gedauert hat)
--   * neues Gebiet zum ersten Mal betreten          * Dungeon-Lauf (aus dem Dungeon-Rueckblick)
-- Nur lokal gespeichert (ONE.db.journal), nichts wird geteilt oder in den Chat geschrieben.
-- Dazu (06.12.2026) eine Gesamt-Bilanz s.trip fuer das Buch „Deine Reise“ (Reise.lua): Zaehler, die nie
-- gekuerzt werden (die Liste haelt nur die letzten 2000 Eintraege).
-- Ansicht: Leveln › Tagebuch (neueste zuerst, je Tag eine Ueberschrift).
local _, lev = ...
local ONE = _G.ProjectONE
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end

local J = {max = 2000}
lev.Journal = J

local function Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    -- alle Rueckgabewerte durchreichen (nicht nur die ersten paar: online ist bei GetGuildRosterInfo der 9.)
    local r = {pcall(fn, ...)}
    if r[1] then return unpack(r, 2, math.max(2, table.maxn(r))) end return nil
end
local function G(name) return rawget(_G, name) end
local function Now() return Call(G("GetServerTime")) or (os and os.time and os.time()) or 0 end
-- Schalter: Optionen › Leveln › "Reisetagebuch führen" (db.leveling.journal, Vorgabe an)
local function FeatureOn()
    local db = lev.Guide and lev.Guide.DB and lev.Guide:DB()
    return not (db and db.journal == false)
end

-- Werte vom Spiel koennen im Kampf "geheim" sein (Forever): dann nicht vergleichen/rechnen
local function Plain(v)
    local check = G("issecretvalue")
    if type(check) == "function" then
        local ok, secret = pcall(check, v)
        if not ok or secret then return nil end
    end
    return v
end
J.Plain = Plain

local function CharKey()
    local name, realm = Call(G("UnitFullName"), "player")
    name = name or Call(G("UnitName"), "player") or "?"
    return (realm and realm ~= "") and (name .. "-" .. realm) or name
end

-- Eintraege dieser Figur (aelteste zuerst) + Merker (Stufen-Beginn, besuchte Gebiete)
function J:Store()
    ONE.db.journal = type(ONE.db.journal) == "table" and ONE.db.journal or {}
    local key = CharKey()
    local s = type(ONE.db.journal[key]) == "table" and ONE.db.journal[key] or {}
    ONE.db.journal[key] = s
    s.list = type(s.list) == "table" and s.list or {}
    s.zones = type(s.zones) == "table" and s.zones or {}
    s.days = type(s.days) == "table" and s.days or {}
    s.trip = type(s.trip) == "table" and s.trip or {}
    local tr = s.trip
    tr.levelTook = type(tr.levelTook) == "table" and tr.levelTook or {}
    tr.levelAt = type(tr.levelAt) == "table" and tr.levelAt or {}
    tr.zoneOrder = type(tr.zoneOrder) == "table" and tr.zoneOrder or {}
    tr.zoneSecs = type(tr.zoneSecs) == "table" and tr.zoneSecs or {}
    tr.dungeons = type(tr.dungeons) == "table" and tr.dungeons or {}
    for _, k in ipairs({"quests", "moneyEarned", "deaths", "playSecs"}) do tr[k] = tonumber(tr[k]) or 0 end
    tr.dungeons.count = tonumber(tr.dungeons.count) or 0
    if not tr.backfilled then J.Backfill(s) end
    tr.started = tr.started or Now()
    return s
end

-- ===== Gesamt-Bilanz der Reise (s.trip, nie gekuerzt) =====
-- Bilanz dieser Figur – nur, wenn das Tagebuch an ist (sonst nil: nichts aufschreiben)
function J:Trip()
    if not FeatureOn() then return nil end
    return self:Store().trip
end

-- Stufe zu einem Zeitpunkt aus den Stufen-Eintraegen schaetzen (fuer alte Tagebuecher)
local function LevelAtTime(list, t)
    local before, after
    for _, e in ipairs(list) do
        if e.kind == "level" and type(e.level) == "number" and type(e.t) == "number" then
            if e.t <= t then before = e.level elseif not after then after = e.level end
        end
    end
    return before or (after and after > 1 and after - 1) or nil
end

-- Einmal aus dem alten Tagebuch nachtragen (Figuren, die schon vor der Bilanz unterwegs waren)
J.BACKFILL_MAX_TOOK = 12 * 3600   -- laenger: alte Messung lief ueber Pausen (Uhrzeit statt Spielzeit)
function J.Backfill(s)
    local tr = s.trip
    tr.backfilled = true
    local list = s.list
    local started
    local function Earlier(t) if type(t) == "number" and t > 0 and (not started or t < started) then started = t end end
    local names = {}
    local firstLevel = true
    for _, e in ipairs(list) do
        Earlier(e.t)
        if e.kind == "quest" then tr.quests = tr.quests + 1
        elseif e.kind == "level" and type(e.level) == "number" then
            tr.levelAt[e.level] = tr.levelAt[e.level] or e.t
            -- erste Stufe im Tagebuch: Messung begann mitten in der Stufe (zu kurz) – weglassen
            local whole = not (firstLevel and #list < J.max)
            firstLevel = false
            if whole and type(e.took) == "number" and e.took > 0 and e.took <= J.BACKFILL_MAX_TOOK then
                tr.levelTook[e.level] = tr.levelTook[e.level] or e.took
            end
        elseif e.kind == "zone" and e.map then names[e.map] = names[e.map] or e.zone
        elseif e.kind == "dungeon" then J.CountDungeon(tr, e.name, e.secs, e.t) end
    end
    -- Gebiete in der Reihenfolge des ersten Besuchs
    local zones = {}
    for map, t in pairs(s.zones) do
        if type(t) == "number" and J.IsArea(map) then zones[#zones + 1] = {map = map, t = t} Earlier(t) end
    end
    table.sort(zones, function(a, b) if a.t ~= b.t then return a.t < b.t end return a.map < b.map end)
    if #tr.zoneOrder == 0 then
        for _, z in ipairs(zones) do
            tr.zoneOrder[#tr.zoneOrder + 1] = {map = z.map, zone = names[z.map] or J.ZoneName(z.map), t = z.t, level = LevelAtTime(list, z.t)}
        end
    end
    -- Spielzeit und Geld der letzten Tage (mehr kennt das alte Tagebuch nicht)
    for _, d in pairs(s.days) do
        if type(d) == "table" then
            tr.playSecs = tr.playSecs + math.max(0, tonumber(d.secs) or 0)
            tr.moneyEarned = tr.moneyEarned + math.max(0, tonumber(d.money) or 0)
        end
    end
    Earlier(s.levelStart)
    tr.started = tr.started or started
end

-- Dungeon in die Bilanz: Anzahl, erster, schnellster
function J.CountDungeon(tr, name, secs, t)
    local dg = tr.dungeons
    dg.count = (dg.count or 0) + 1
    if not dg.first then dg.first = {name = name, t = t or Now()} end
    secs = tonumber(secs)
    if secs and secs > 0 and (not dg.best or secs < (dg.best.secs or math.huge)) then dg.best = {name = name, secs = secs} end
end

-- ===== Tageswerte (Steckbrief, Nutzer 18.11.2026): EP, Geld, Stufen, Quests, Spielzeit je Tag =====
J.KEEP_DAYS = 30
function J.DayKey(t)
    local dateFn = G("date") or (os and os.date)
    return dateFn and dateFn("%Y-%m-%d", t or Now()) or "?"
end
function J:Day()
    local s = self:Store()
    local key = J.DayKey()
    local d = s.days[key]
    if type(d) ~= "table" then
        d = {xp = 0, money = 0, levels = 0, quests = 0, secs = 0}
        s.days[key] = d
        -- alte Tage weg
        local keys = {}
        for k in pairs(s.days) do keys[#keys + 1] = k end
        table.sort(keys)
        for i = 1, #keys - J.KEEP_DAYS do s.days[keys[i]] = nil end
    end
    return d
end
local function Clock() return Call(G("GetTime")) or 0 end
-- Tagebuch aus: nichts Laufendes merken (Pruefung 06.12.2026: sonst zaehlte die ausgeschaltete Zeit als Spielzeit)
function J:Pause() self.sessionStart, self.curZone, self.lastMoney, self.lastXP = nil, nil, nil, nil end
-- laufende Sitzung in den Tag buchen (beim Abmelden und vor dem Anzeigen)
function J:FlushTime()
    if not FeatureOn() then return self:Pause() end
    self:BookZone()
    if not self.sessionStart then return end
    local now = Clock()
    local tr = self:Trip()   -- vor dem Tag: beim ersten Mal wird aus den Tagen nachgetragen
    local d = self:Day()
    local add = math.max(0, now - self.sessionStart)
    d.secs = (d.secs or 0) + add
    if tr then tr.playSecs = tr.playSecs + add end
    self.sessionStart = now
end

-- Zeit im aktuellen Gebiet buchen (beim Gebietswechsel und in FlushTime)
function J:BookZone()
    local cur = self.curZone
    if not cur then return end
    local now = Clock()
    local tr = self:Trip()
    if tr then tr.zoneSecs[cur.map] = (tr.zoneSecs[cur.map] or 0) + math.max(0, now - cur.since) end
    cur.since = now
end
function J:OnXP()
    local xp, max, lvl = Call(G("UnitXP"), "player"), Call(G("UnitXPMax"), "player"), Call(G("UnitLevel"), "player")
    if not (xp and max and lvl) then return end
    local last = self.lastXP
    if last then
        local gain
        if lvl == last.lvl then gain = xp - last.xp
        elseif lvl == last.lvl + 1 then gain = (last.max - last.xp) + xp end
        if gain and gain > 0 then local d = self:Day() d.xp = (d.xp or 0) + gain end
    end
    self.lastXP = {xp = xp, max = max, lvl = lvl}
end
function J:OnMoney()
    local m = Plain(Call(G("GetMoney")))
    if type(m) ~= "number" then return end
    if self.lastMoney then
        local d = self:Day() d.money = (d.money or 0) + (m - self.lastMoney)
        -- Bilanz: nur Einnahmen zaehlen (Ausgaben nicht abziehen)
        local tr = self:Trip()
        if tr and m > self.lastMoney then tr.moneyEarned = tr.moneyEarned + (m - self.lastMoney) end
    end
    self.lastMoney = m
end

function J:OnDeath()
    local tr = self:Trip()
    if tr then tr.deaths = tr.deaths + 1 end
end

-- 3.200 statt 3200
local function Num(n)
    local s = tostring(math.floor(n + .5))
    local out = s:reverse():gsub("(%d%d%d)", "%1."):reverse()
    return (out:gsub("^%.", ""):gsub("^%-%.", "-"))
end
J.Num = Num
-- Geld kurz: "1 Gold 12 Silber", "+12 Silber", "-3 Kupfer"
function J.Money(c, signed)
    local neg = c < 0
    c = math.abs(math.floor(c))
    local g, si, k = math.floor(c / 10000), math.floor(c % 10000 / 100), c % 100
    local parts = {}
    if g > 0 then parts[#parts + 1] = T("%d Gold", g) end
    if si > 0 then parts[#parts + 1] = T("%d Silber", si) end
    if k > 0 and g == 0 then parts[#parts + 1] = T("%d Kupfer", k) end
    if #parts == 0 then parts[1] = T("%d Kupfer", 0) end
    return (neg and "-" or (signed and "+" or "")) .. table.concat(parts, " ")
end

-- Alle je erledigten Quests (auch aus der Zeit vor dem Tagebuch) – von WoW, kurz zwischengespeichert
function J.CompletedTotal()
    local now = Clock()
    if J.doneCache and now - J.doneCache[2] < 30 then return J.doneCache[1] end
    local n
    local C = G("C_QuestLog")
    local list = C and Call(C.GetAllCompletedQuestIDs)
    if type(list) == "table" then n = #list
    else
        local t = Call(G("GetQuestsCompleted"), {})
        if type(t) == "table" then n = 0 for _ in pairs(t) do n = n + 1 end end
    end
    if n then J.doneCache = {n, now} end
    return n
end

-- Steckbrief: drei Zeilen fuer den Kopf des Tagebuchs
function J:Profile()
    self:FlushTime()
    local s, d = self:Store(), self:Day()
    local name = Call(G("UnitName"), "player") or "?"
    local lvl = Call(G("UnitLevel"), "player")
    local cls = Call(G("UnitClass"), "player")
    local l1 = name:upper() .. (lvl and ("  ·  " .. T("Stufe %d", lvl)) or "") .. (cls and (" " .. cls) or "")
    local zones = 0
    for id in pairs(s.zones) do if J.IsArea(id) then zones = zones + 1 end end
    local total = J.CompletedTotal()
    local l2 = (total and (T("Erledigte Quests: %s", Num(total)) .. "  " .. T("(heute %d)", d.quests or 0)) or T("Quests heute: %d", d.quests or 0))
        .. "  ·  " .. T("Gebiete besucht: %d", zones)
    local parts = {T("%s EP", Num(d.xp or 0))}
    if (d.levels or 0) > 0 then parts[#parts + 1] = d.levels == 1 and T("1 Stufe") or T("%d Stufen", d.levels) end
    if (d.money or 0) ~= 0 then parts[#parts + 1] = J.Money(d.money, true) end
    local l3 = T("Heute: %s", table.concat(parts, " · "))
    if (d.secs or 0) >= 300 and (d.xp or 0) > 0 then l3 = l3 .. "  ·  " .. T("Ø %s EP pro Stunde", Num(d.xp / d.secs * 3600)) end
    return l1, l2, l3
end

-- Wo bin ich? mapID, x, y (0..1), Gebietsname
local function Here()
    local C = G("C_Map")
    local mapID = C and Call(C.GetBestMapForUnit, "player")
    local x, y
    if mapID and C.GetPlayerMapPosition then
        local pos = Call(C.GetPlayerMapPosition, mapID, "player")
        if type(pos) == "table" then
            x, y = pos.x, pos.y
            if x == nil and pos.GetXY then x, y = Call(pos.GetXY, pos) end
        end
    end
    local info = mapID and C and Call(C.GetMapInfo, mapID)
    return mapID, x, y, (type(info) == "table" and info.name) or Call(G("GetZoneText")) or ""
end

function J:Add(entry)
    if not FeatureOn() then return nil end
    local s = self:Store()
    local mapID, x, y, zone = Here()
    entry.t = entry.t or Now()
    entry.map, entry.zone = entry.map or mapID, entry.zone or zone
    entry.x = entry.x or (x and math.floor(x * 1000 + .5)) or nil
    entry.y = entry.y or (y and math.floor(y * 1000 + .5)) or nil
    s.list[#s.list + 1] = entry
    while #s.list > self.max do table.remove(s.list, 1) end
    if self.onChange then pcall(self.onChange) end
    return entry
end

-- Questname eines Eintrags: gespeichert oder (alte Eintraege mit Platzhalter / ohne Namen) neu nachgeschlagen
function J.QuestTitle(e)
    local t = e.title
    if t and t ~= "" and t ~= "Quest wird geladen …" and t ~= T("Quest wird geladen …") then return t end
    if e.id and lev.Guide and lev.Guide.Title then return lev.Guide.Title(e.id) end
    return "?"
end

-- ===== Ereignisse =====
function J:OnQuestTurnedIn(questID, xp)
    if type(questID) ~= "number" then return end
    local title = lev.Guide and lev.Guide.Title and lev.Guide.Title(questID) or nil
    -- Titel noch nicht geladen: nicht den Platzhalter speichern, sondern beim Anzeigen nachschlagen
    if title == T("Quest wird geladen …") then title = nil end
    local nav = ONE.ns and ONE.ns.nav
    local level = nav and nav.QuestLevels and nav.QuestLevels.Level(questID)
    local d = self:Day() d.quests = (d.quests or 0) + 1
    local tr = self:Trip()
    if tr then tr.quests = tr.quests + 1 end
    return self:Add({kind = "quest", id = questID, title = title, qlevel = level, xp = tonumber(xp)})
end

function J:OnLevelUp(level)
    level = tonumber(level)
    if not level then return end
    local s = self:Store()
    local now = Now()
    local took = s.levelStart and s.levelStartLevel == level - 1 and (now - s.levelStart) or nil
    s.levelStart, s.levelStartLevel = now, level
    local d = self:Day() d.levels = (d.levels or 0) + 1
    -- Bilanz: Dauer der Stufe als Spielzeit (ohne Pausen); gemessen erst ab dem ersten Aufstieg
    local tr = self:Trip()
    if tr then
        self:FlushTime()
        if tr.levelPlayLevel == level - 1 and tr.levelPlayAt then tr.levelTook[level] = math.max(0, tr.playSecs - tr.levelPlayAt) end
        tr.levelPlayAt, tr.levelPlayLevel = tr.playSecs, level
        tr.levelAt[level] = now
    end
    return self:Add({kind = "level", level = level, took = took})
end

-- Kontinent/Welt ist kein "Gebiet" (Spieltest 18.11.2026: "Neues Gebiet: Kalimdor")
function J.IsArea(mapID)
    local C = G("C_Map")
    local info = mapID and C and Call(C.GetMapInfo, mapID)
    local t = type(info) == "table" and info.mapType
    return not (type(t) == "number" and t < 3)
end

function J.ZoneName(mapID)
    local C = G("C_Map")
    local info = mapID and C and Call(C.GetMapInfo, mapID)
    return type(info) == "table" and info.name or nil
end

function J:OnZone()
    local mapID, _, _, zone = Here()
    -- bisheriges Gebiet abrechnen, neues Gebiet beginnt
    if not (self.curZone and self.curZone.map == mapID) then
        self:BookZone()
        self.curZone = (mapID and J.IsArea(mapID) and FeatureOn()) and {map = mapID, since = Clock()} or nil
    end
    if not mapID or not J.IsArea(mapID) then return end
    local s = self:Store()
    if s.zones[mapID] then return end
    s.zones[mapID] = Now()
    local tr = self:Trip()
    if tr then
        local lvl = Plain(Call(G("UnitLevel"), "player"))
        tr.zoneOrder[#tr.zoneOrder + 1] = {map = mapID, zone = zone, t = s.zones[mapID], level = type(lvl) == "number" and lvl or nil}
    end
    return self:Add({kind = "zone", map = mapID, zone = zone})
end

-- vom Dungeon-Rueckblick
function J:OnDungeon(run)
    if type(run) ~= "table" then return end
    local deaths = 0
    for _, d in pairs(run.deaths or {}) do deaths = deaths + d end
    local tr = self:Trip()
    if tr then J.CountDungeon(tr, run.name, run.secs) end
    return self:Add({kind = "dungeon", name = run.name, secs = run.secs, record = run.record, deaths = deaths,
        bosses = #(run.bosses or {})})
end

-- ===== Texte =====
local function Duration(secs)
    secs = math.max(0, math.floor(secs or 0))
    local h, m = math.floor(secs / 3600), math.floor(secs % 3600 / 60)
    if h > 0 then return T("%d Std. %d Min.", h, m) end
    return T("%d Min.", math.max(1, m))
end
J.Duration = Duration

function J.Text(e)
    if e.kind == "quest" then
        local lvl = e.qlevel and ("[" .. e.qlevel .. "] ") or ""
        return T("Quest abgegeben: %s", lvl .. J.QuestTitle(e)) .. (e.xp and e.xp > 0 and ("  |cff9d9d9d" .. T("+%d EP", e.xp) .. "|r") or "")
    elseif e.kind == "level" then
        return "|cffffd100" .. T("Stufe %d erreicht", e.level) .. "|r" .. (e.took and ("  |cff9d9d9d" .. T("(Stufe dauerte %s)", Duration(e.took)) .. "|r") or "")
    elseif e.kind == "zone" then
        return T("Neues Gebiet: %s", e.zone or "?")
    elseif e.kind == "dungeon" then
        return T("Dungeon: %s in %s", e.name or "?", Duration(e.secs)) .. (e.record and (" |cff40ff40" .. T("(Bestzeit)") .. "|r") or "")
            .. "  |cff9d9d9d" .. T("%d Bosse, %d Tode", e.bosses or 0, e.deaths or 0) .. "|r"
    end
    return "?"
end

-- Kurzer Rueckblick ueber alles: Quests, Stufen, Gebiete, Dungeons
function J:Summary()
    local n = {quest = 0, level = 0, zone = 0, dungeon = 0}
    for _, e in ipairs(self:Store().list) do n[e.kind] = (n[e.kind] or 0) + 1 end
    return T("%d Quests · %d Stufen · %d Gebiete · %d Dungeons", n.quest, n.level, n.zone, n.dungeon), n
end

-- Listeneintraege fuer die Seite: neueste zuerst, je Tag eine Ueberschrift
function J:Items(max)
    local list = self:Store().list
    local out, lastDay = {}, nil
    local dateFn = G("date") or (os and os.date)
    local shown = 0
    for i = #list, 1, -1 do
        local e = list[i]
        if not (e.kind == "zone" and not J.IsArea(e.map)) then
            local day = dateFn and dateFn("%d.%m.%Y", e.t) or ""
            if day ~= lastDay then
                lastDay = day
                out[#out + 1] = {key = "jd" .. i, header = true, text = day}
            end
            local clock = dateFn and dateFn("%H:%M", e.t) or ""
            local where = e.zone and e.zone ~= "" and ("  |cff9d9d9d· " .. e.zone .. "|r") or ""
            out[#out + 1] = {key = "j" .. i, entry = e, text = clock .. "  " .. J.Text(e) .. (e.kind ~= "zone" and where or ""),
                qid = e.kind == "quest" and e.id or nil}
            shown = shown + 1
            if max and shown >= max then break end
        end
    end
    return out
end

function J:Initialize()
    local f = CreateFrame("Frame")
    for _, ev in ipairs({"QUEST_TURNED_IN", "PLAYER_LEVEL_UP", "ZONE_CHANGED_NEW_AREA", "PLAYER_ENTERING_WORLD",
        "PLAYER_XP_UPDATE", "PLAYER_MONEY", "PLAYER_LOGOUT", "PLAYER_DEAD"}) do
        pcall(f.RegisterEvent, f, ev)
    end
    f:SetScript("OnEvent", function(_, event, a, b)
        -- ausgeschaltet: laufende Zeit/Gold/EP vergessen, damit die Pause beim Wiedereinschalten nicht mitzaehlt
        if not FeatureOn() then J:Pause() return end
        -- (wieder) eingeschaltet: Sitzung und Gebiet ab jetzt
        if not J.sessionStart and event ~= "PLAYER_LOGOUT" then
            J.sessionStart = Clock()
            if not J.curZone and event ~= "ZONE_CHANGED_NEW_AREA" and event ~= "PLAYER_ENTERING_WORLD" then J:OnZone() end
        end
        if event == "QUEST_TURNED_IN" then J:OnQuestTurnedIn(a, b)
        elseif event == "PLAYER_LEVEL_UP" then J:OnLevelUp(a)
        elseif event == "PLAYER_XP_UPDATE" then J:OnXP()
        elseif event == "PLAYER_MONEY" then J:OnMoney()
        elseif event == "PLAYER_LOGOUT" then J:FlushTime()
        elseif event == "PLAYER_DEAD" then J:OnDeath()
        else
            if not J.sessionStart then J.sessionStart = Clock() end
            if not J.lastXP then J:OnXP() end
            if not J.lastMoney then J:OnMoney() end
            -- Stufen-Beginn beim ersten Mal merken (ohne Eintrag), dann Gebiet pruefen
            local s = J:Store()
            local lvl = Call(G("UnitLevel"), "player")
            if not s.levelStart and lvl then s.levelStart, s.levelStartLevel = Now(), lvl end
            J:OnZone()
        end
    end)
    self.events = f
    -- Dungeon-Rueckblick meldet fertige Laeufe
    local dg = ONE.ns and ONE.ns.dungeons
    if dg and dg.Recap then
        local finish = dg.Recap.Finish
        dg.Recap.Finish = function(r, ...)
            local run = finish(r, ...)
            if run then pcall(J.OnDungeon, J, run) end
            return run
        end
    end
end
