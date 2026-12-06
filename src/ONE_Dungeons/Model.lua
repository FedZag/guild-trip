-- Project ONE Dungeons: Datenmodell (ohne Oberflaeche, offline testbar).
-- Verbindet Spiel-Daten (Dungeonnamen, Stufen, Quest erledigt/im Log,
-- deutsche Questtitel) mit den Quest-Daten aus Forever Dungeon Quests.
local _, dungeons = ...
local ONE = _G.ProjectONE
-- Uebersetzung (ONE.T); ohne Sprachmodul bleibt der deutsche Text.
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end
local Model = {maxTitleRequests = 40}
dungeons.Model = Model

local function Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    -- alle Rueckgabewerte durchreichen (nicht nur die ersten paar: online ist bei GetGuildRosterInfo der 9.)
    local r = {pcall(fn, ...)}
    if r[1] then return unpack(r, 2, math.max(2, table.maxn(r))) end return nil
end

function Model:Store()
    if not ONE.db then return {titles = {}} end
    ONE.db.dungeons = type(ONE.db.dungeons) == "table" and ONE.db.dungeons or {}
    local s = ONE.db.dungeons
    s.titles = type(s.titles) == "table" and s.titles or {}
    if s.suitableOnly == nil then s.suitableOnly = true end
    return s
end

function Model:PlayerLevel() return tonumber((Call(UnitLevel, "player"))) or 1 end
function Model:PlayerFaction() return (Call(UnitFactionGroup, "player")) or "Horde" end
function Model:PlayerClass()
    if type(UnitClass) ~= "function" then return nil end
    local ok, _, class = pcall(UnitClass, "player")
    return ok and class or nil
end

-- Quest-Status aus dem Spiel; mehrere austauschbare Quest-Nummern zaehlen gemeinsam.
function Model:IsDone(ids)
    if not (ids and C_QuestLog) then return false end
    for _, id in ipairs(ids) do
        if Call(C_QuestLog.IsQuestFlaggedCompleted, id) == true then return true end
    end
    return false
end
function Model:InLog(ids)
    if not (ids and C_QuestLog) then return false end
    for _, id in ipairs(ids) do
        local index = Call(C_QuestLog.GetLogIndexForQuestID, id)
        if type(index) == "number" and index > 0 then return true end
    end
    return false
end

-- Quest-Stufe und Mindeststufe aus der Questdatenbank (QuestieDB, ONE_QuestDB). Die Dungeon-Questdaten
-- (Forever Dungeon Quests) nennen meist die Mindeststufe als "level" (Nutzer 19.11.2026: Ruinen-Quests
-- standen mit 15 da, sind aber Stufe 22). Rueckgabe: Stufe, ab Stufe (nil, wenn unbekannt).
function Model:Levels(quest)
    local db = rawget(_G, "GuildTripQuestDB")
    local q = type(db) == "table" and db.q
    if type(q) == "table" then
        for _, id in ipairs(quest.ids or {}) do
            local e = q[id]
            if type(e) == "table" and tonumber(e[1]) and e[1] > 0 then
                local min = tonumber(e[2])
                return e[1], (min and min > 0 and min < e[1]) and min or nil
            end
        end
    end
    return quest.level, nil
end

function Model:LevelText(quest)
    local level, min = self:Levels(quest)
    if not level then return "" end
    return min and (level .. " |cff9d9d9d(" .. min .. ")|r") or tostring(level)
end

-- Deutscher Titel, falls das Spiel ihn kennt (im Log oder nachgeladen), sonst Quelle.
function Model:Title(quest)
    local store = self:Store()
    for _, id in ipairs(quest.ids or {}) do
        if store.titles[id] then return store.titles[id] end
        local title = C_QuestLog and Call(C_QuestLog.GetTitleForQuestID, id)
        if type(title) == "string" and title ~= "" then
            store.titles[id] = title
            return title
        end
    end
    return quest.name or "?"
end

-- Bittet das Spiel, fehlende Questtitel nachzuladen (Antwort: QUEST_DATA_LOAD_RESULT).
function Model:RequestTitles(quests)
    if not (C_QuestLog and type(C_QuestLog.RequestLoadQuestByID) == "function") then return 0 end
    local store, asked = self:Store(), 0
    for _, quest in ipairs(quests) do
        local id = quest.ids and quest.ids[1]
        if id and not store.titles[id] and asked < self.maxTitleRequests then
            self.requested = self.requested or {}
            if not self.requested[id] then
                self.requested[id] = true
                pcall(C_QuestLog.RequestLoadQuestByID, id)
                asked = asked + 1
            end
        end
    end
    return asked
end
function Model:OnQuestData(questID, success)
    if not success or type(questID) ~= "number" then return false end
    local title = C_QuestLog and Call(C_QuestLog.GetTitleForQuestID, questID)
    if type(title) == "string" and title ~= "" then
        self:Store().titles[questID] = title
        return true
    end
    return false
end

-- Sichtbar: eigene Fraktion (oder neutral) und eigene Klasse (oder keine Klassenquest).
function Model:Visible(quest)
    local faction = quest.faction
    if faction and faction ~= "Neutral" and faction ~= self:PlayerFaction() then return false end
    if quest.classOnly and quest.classOnly ~= self:PlayerClass() then return false end
    return true
end

-- Vorquests aus der Questdatenbank (QuestieDB, ONE_QuestDB): ganze Kette rueckwaerts ueber
-- e[9] (alle noetig) und e[5] (eine davon), aelteste zuerst (Nutzer 30.11.2026: "Zorn von Rath'mael"
-- zeigte keine Vorquests, die Dungeon-Questdaten kannten die Kette nicht). Danach die Vorquests der
-- Dungeon-Questdaten, die die Datenbank nicht kennt – aber nie Schritte, die NACH der Quest kommen
-- (Nutzer 26.11.2026: 5729/5730 im Flammenschlund; 30.11.: "Endlose Qual" 97291/97292).
-- Eintrag: {ids, name, giver, item = Startgegenstand}
local function QDB()
    local db = rawget(_G, "GuildTripQuestDB")
    return type(db) == "table" and type(db.q) == "table" and db or nil
end

local function DBTitle(db, id)
    return (type(db.titles) == "table" and db.titles[id]) or ("Quest " .. id)
end

local function DBGiver(db, e)
    local nr = type(e[6]) == "table" and e[6][1]
    local names = type(db.names) == "table" and db.names
    return nr and nr > 0 and names and names[nr] or nil
end

local function ChainBefore(db, id, out, seen, depth)
    local e = db.q[id]
    if type(e) ~= "table" or depth > 15 then return end
    local function Add(ids)
        local first = db.q[ids[1]]
        ChainBefore(db, ids[1], out, seen, depth + 1)
        out[#out + 1] = {ids = ids, name = DBTitle(db, ids[1]), giver = type(first) == "table" and DBGiver(db, first) or nil,
            item = type(first) == "table" and tonumber(first[16]) or nil, db = true}
    end
    for _, p in ipairs(type(e[9]) == "table" and e[9] or {}) do
        p = math.abs(p)
        if not seen[p] then seen[p] = true Add({p}) end
    end
    if type(e[5]) == "table" then
        local fresh = {}
        for _, p in ipairs(e[5]) do
            p = math.abs(p)
            if not seen[p] then seen[p] = true fresh[#fresh + 1] = p end
        end
        if #fresh > 0 then Add(fresh) end
    end
end

function Model:DBTitle(id)
    local db = QDB()
    return db and DBTitle(db, id) or ("Quest " .. id)
end

-- Schritte NACH der Quest (Folgequests e[12]): {id, …}
function Model:FollowUps(quest)
    local db, out, seen = QDB(), {}, {}
    if not db then return out end
    for _, id in ipairs(quest.ids or {}) do
        local e, steps = db.q[id], 0
        while type(e) == "table" and tonumber(e[12]) and e[12] > 0 and not seen[e[12]] and steps < 30 do
            seen[e[12]] = true
            out[#out + 1] = e[12]
            e, steps = db.q[e[12]], steps + 1
        end
    end
    return out
end

local prereqCache = setmetatable({}, {__mode = "k"})
function Model:Prereqs(quest)
    local cached = prereqCache[quest]
    if cached then return cached end
    local db = QDB()
    local out, seen, after = {}, {}, {}
    for _, id in ipairs(quest.ids or {}) do seen[id] = true end
    if db then
        for _, id in ipairs(self:FollowUps(quest)) do after[id] = true end
        for _, id in ipairs(quest.ids or {}) do ChainBefore(db, id, out, seen, 0) end
    end
    for _, p in ipairs(quest.prereqs or {}) do
        local skip = p.ids and #p.ids > 0
        for _, id in ipairs(p.ids or {}) do if not (after[id] or seen[id]) then skip = false end end
        if not skip then
            out[#out + 1] = p
            for _, id in ipairs(p.ids or {}) do seen[id] = true end
        end
    end
    if db then prereqCache[quest] = out end
    return out
end

function Model:PrereqState(quest)
    local done, total, unknown = 0, 0, 0
    for _, p in ipairs(self:Prereqs(quest)) do
        total = total + 1
        if not p.ids then unknown = unknown + 1
        elseif self:IsDone(p.ids) then done = done + 1 end
    end
    return done, total, unknown
end

-- done (erledigt) | log (im Questlog) | locked (Vorquests fehlen) | open (annehmbar)
function Model:Status(quest)
    if self:IsDone(quest.ids) then return "done" end
    if self:InLog(quest.ids) then return "log" end
    local done, total, unknown = self:PrereqState(quest)
    if total > 0 and done + unknown < total then return "locked" end
    return "open"
end

function Model:QuestTable(name)
    if not self.byName then
        self.byName = {}
        for _, d in ipairs((dungeons.QuestData or {}).dungeons or {}) do self.byName[d.name] = d end
    end
    return name and self.byName[name]
end

-- Name und Stufen eines Dungeons, wenn moeglich direkt aus der Gruppensuche.
function Model:GameInfo(entry)
    local name, min, max = entry.name, entry.min, entry.max
    if C_LFGList and type(C_LFGList.GetActivityInfoTable) == "function" and #entry.activities > 0 then
        local lo, hi
        for _, id in ipairs(entry.activities) do
            local info = Call(C_LFGList.GetActivityInfoTable, id)
            if type(info) == "table" then
                if #entry.activities == 1 and type(info.fullName) == "string" and info.fullName ~= "" then
                    name = info.fullName
                end
                local a, b = tonumber(info.minLevelSuggestion), tonumber(info.maxLevelSuggestion)
                if a and a > 0 then lo = lo and math.min(lo, a) or a end
                if b and b > 0 then hi = hi and math.max(hi, b) or b end
            end
        end
        min, max = lo or min, hi or max
    end
    return name, min, max
end

-- Farbe wie bei Quests: zu schwer rot/orange, passend gelb, leicht gruen, trivial grau.
function Model:Difficulty(min, max, level)
    level = level or self:PlayerLevel()
    if level < min - 2 then return "hard", {1, .1, .1} end
    if level < min then return "medium", {1, .5, .25} end
    if level <= max then return "fit", {1, .82, 0} end
    if level <= max + 5 then return "easy", {.25, .75, .25} end
    return "trivial", {.6, .6, .6}
end
function Model:IsSuitable(min, max, level)
    level = level or self:PlayerLevel()
    return level >= min - 2 and level <= max + 2
end

-- Alle Dungeons fuer diesen Charakter, inklusive Quest-Zaehlung.
function Model:Dungeons()
    local level, faction = self:PlayerLevel(), self:PlayerFaction()
    local list = {}
    for _, entry in ipairs(dungeons.Catalog or {}) do
        if not entry.faction or entry.faction == faction then
            local name, min, max = self:GameInfo(entry)
            local data = self:QuestTable(entry.quests)
            local quests = {}
            for _, q in ipairs(data and data.quests or {}) do
                if self:Visible(q) then quests[#quests + 1] = q end
            end
            local done = 0
            for _, q in ipairs(quests) do if self:IsDone(q.ids) then done = done + 1 end end
            local kind, color = self:Difficulty(min, max, level)
            -- Englische Oberflaeche: englischer Katalogname (auch auf deutschem Spiel)
            if ONE.Language and ONE:Language() == "en" and entry.en then name = entry.en end
            list[#list + 1] = {key = entry.key, entry = entry, name = name, en = entry.en, min = min, max = max,
                quests = quests, done = done, open = #quests - done, hasData = data ~= nil,
                keyNote = data and data.keyNote, advice = data and data.levels, kind = kind, color = color,
                suitable = self:IsSuitable(min, max, level)}
        end
    end
    return list
end

-- Stufen-Empfehlung der Dungeon-Questdaten (Forever Dungeon Quests: hard/medium/atLevel/easy) fuer die
-- Detailseite (Nutzer 06.12.2026: "stufen, buff food etc."): aufsteigend {key, level}, nil ohne Daten
Model.ADVICE_KEYS = {"hard", "medium", "atLevel", "easy"}
function Model:Advice(d)
    local lv = d and d.advice
    if type(lv) ~= "table" then return nil end
    local out = {}
    for i, k in ipairs(self.ADVICE_KEYS) do
        local v = tonumber(lv[k])
        if v then out[#out + 1] = {key = k, level = v, order = i} end
    end
    table.sort(out, function(a, b) if a.level ~= b.level then return a.level < b.level end return a.order < b.order end)
    return #out >= 2 and out or nil
end

-- Vorbereitung je Rolle aus dem Klassen-Modul (ONE_Classes Data.prep: Essen, Elixier, Trank) – dieselben Tipps
-- wie auf der Klassen-Seite. -> prep, Rolle (oder nil ohne Klassen-Modul)
Model.ROLE_NAMES = {caster = "Zauberer", melee = "Nahkampf", agile = "Nahkampf", hunter = "Jäger", tank = "Tank", healer = "Heiler"}
function Model:Prep()
    local classes = ONE.ns and ONE.ns.classes
    local data = classes and classes.Data
    if not (data and type(data.prep) == "table") then return nil end
    local guide = ONE.db and type(ONE.db.classGuide) == "table" and ONE.db.classGuide or {}
    local ok, p = pcall(function() return classes.Player and classes.Player:Read(guide.spec) end)
    if not (ok and type(p) == "table") then p = {classFile = self:PlayerClass()} end
    local def = type(data.classes) == "table" and data.classes[p.classFile or ""]
    local role = def and def.roles and (def.roles[p.spec or 0] or def.roles[1]) or "caster"
    local prep = data.prep[role] or data.prep.caster
    if not prep then return nil end
    return prep, role
end

-- Naechster bekannter Haendler mit Essen & Trinken beim Dungeon-Eingang (ONE_Nav Merchants: selbst gefunden,
-- von der Gilde, Questdatenbank), nur auf demselben Kontinent. -> Haendler {name, mapID, x, y}, Entfernung (Yards)
function Model:FoodVendor(key)
    local nav = ONE.ns and ONE.ns.nav
    local Mer, Tr = nav and nav.Merchants, nav and nav.Travel
    local e = key and dungeons.Entrances and dungeons.Entrances:Get(key)
    if not (Mer and Tr and e and type(Mer.List) == "function" and type(Tr.World) == "function") then return nil end
    local c, ex, ey = Tr.World(e.mapID, e.x, e.y)
    if not c then return nil end
    local best, bestD
    local ok, list = pcall(Mer.List, Mer, "food")
    for _, m in ipairs(ok and list or {}) do
        local mc, mx, my = Tr.World(m.mapID, m.x, m.y)
        if mc == c then
            local dist = Tr.Distance(ex, ey, mx, my)
            if dist and (not bestD or dist < bestD) then best, bestD = m, dist end
        end
    end
    return best, bestD
end

-- Gebietsname einer Karte aus dem Spiel
function Model:ZoneName(mapID)
    local info = mapID and C_Map and Call(C_Map.GetMapInfo, mapID)
    return type(info) == "table" and type(info.name) == "string" and info.name or nil
end

-- Dungeon-Fokus der Quest-Fuehrung (Nutzer 30.11.2026: "Ja, so bauen"): Vorquests und Dungeonquests eines Dungeons
-- (nur sichtbare, noch nicht erledigte; Beute-Quests im Dungeon nicht). Vorquests als Gruppen {id, …} ("eine von").
-- Rueckgabe {key, name, prereqs = {{id, …}, …}, quests = {{id, …}, …}} oder nil
function Model:FocusIDs(key)
    for _, d in ipairs(self:Dungeons()) do
        if d.key == key then
            local out, seen = {key = key, name = d.name, prereqs = {}, quests = {}}, {}
            for _, q in ipairs(d.quests) do
                if q.ids and not q.dungeonDrop and not self:IsDone(q.ids) then
                    out.quests[#out.quests + 1] = q.ids
                    for _, p in ipairs(self:Prereqs(q)) do
                        if p.ids and not seen[p.ids[1]] then
                            seen[p.ids[1]] = true
                            out.prereqs[#out.prereqs + 1] = p.ids
                        end
                    end
                end
            end
            return out
        end
    end
    return nil
end
-- Ist die Quest eine Vorquest eines Dungeons (dessen Dungeonquest noch offen ist)? -> key, Name
function Model:FocusOf(id)
    if type(id) ~= "number" then return nil end
    for _, d in ipairs(self:Dungeons()) do
        for _, q in ipairs(d.quests) do
            if q.ids and not q.dungeonDrop and not self:IsDone(q.ids) then
                for _, p in ipairs(self:Prereqs(q)) do
                    for _, pid in ipairs(p.ids or {}) do if pid == id then return d.key, d.name end end
                end
            end
        end
    end
    return nil
end

-- Ort eines NPCs aus der Questdatenbank: Karte, x, y (0–1), Name
local function NpcSpot(db, nr)
    local n = type(db.n) == "table" and db.n[nr]
    if type(n) ~= "table" or not (tonumber(n[2]) and tonumber(n[3])) then return nil end
    local names = type(db.names) == "table" and db.names
    return n[2], n[3] / 1000, n[4] / 1000, names and names[nr] or nil
end

-- Naechster offener Schritt fuer den Navi-Pfeil (Nutzer 30.11.2026: "ein Navi zu den Vorquests gibt es nicht"):
-- erste nicht erledigte Vorquest -> ihr Questgeber (im Questlog: ihr Abgeber); beginnt sie mit Beute
-- -> der Dungeon selbst. Alles erledigt -> nil (dann gilt der Questgeber der Dungeonquest).
-- Rueckgabe {prereq = Eintrag, title, npc, map, x, y, turnIn = bool, dungeon = bool}
function Model:NextStep(quest)
    local db = QDB()
    for _, p in ipairs(self:Prereqs(quest)) do
        if p.ids and not self:IsDone(p.ids) then
            local step = {prereq = p, title = self:Title({ids = p.ids, name = p.name})}
            local e = db and db.q[p.ids[1]]
            if self:InLog(p.ids) then
                step.turnIn = true
                local nr = type(e) == "table" and type(e[7]) == "table" and e[7][1]
                if nr and nr > 0 then step.map, step.x, step.y, step.npc = NpcSpot(db, nr) end
            elseif p.item then
                step.dungeon = true
            else
                local nr = type(e) == "table" and type(e[6]) == "table" and e[6][1]
                if nr and nr > 0 then step.map, step.x, step.y, step.npc = NpcSpot(db, nr) end
                step.npc = step.npc or p.giver
            end
            return step
        end
    end
    return nil
end

function Model:MapFor(quest)
    local zone = quest.zone
    return zone and dungeons.Zones and dungeons.Zones[zone] or nil
end
