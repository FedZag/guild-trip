-- Plan-Pruefer im Dauerlauf (Verbesserung 1, Nutzer 08.12.2026: "1, 2, 4 und 5 bitte bauen"): spielt viele zufaellige
-- Spielverlaeufe mit echten Questdaten durch (annehmen, abgeben, Ziele erfuellen, abbrechen, Stufe steigt, neu planen)
-- und prueft nach JEDEM Schritt, ob der Plan stimmig ist und Kasten, Gebietszeile und Liste ohne Fehler zeichnen.
-- Fester Startwert: ein Fehler ist wiederholbar (Startwert und Schritt stehen in der Meldung).
-- In check.sh kurz (jede Neuplanung rechnet ~0,4 s); Dauerlauf von Hand:
--   PLAN_SEED=1 PLAN_RUNS=20 PLAN_STEPS=80 lua5.1 tests/test_planpruefer_224.lua src
local root = arg[1] or "src"
GetLocale = function() return "deDE" end
local function Stub()
    local o = {texts = {}, shown = true}
    return setmetatable(o, {__index = function(t, k)
        if k == "SetText" then return function(self, v) self.text = v end end
        if k == "GetText" then return function(self) return self.text end end
        if k == "Show" then return function(self) self.shown = true end end
        if k == "Hide" then return function(self) self.shown = false end end
        if k == "SetShown" then return function(self, v) self.shown = v and true or false end end
        if k == "IsShown" then return function(self) return self.shown end end
        if k == "GetHeight" or k == "GetWidth" or k == "GetStringWidth" then return function() return 100 end end
        if k == "CreateFontString" or k == "CreateTexture" then return function() return Stub() end end
        if k == "GetPoint" then return function() return "TOPRIGHT", nil, "TOPRIGHT", -5, -5 end end
        return function() end
    end})
end
CreateFrame = function() return Stub() end
UIParent = Stub()
C_Timer = {After = function(_, fn) fn() end}
local db = (function() assert(loadfile(root .. "/ONE_QuestDB/Data.lua"))() return GuildTripQuestDB.q end)()
assert(loadfile(root .. "/ONE_QuestDB/Names_deDE.lua"))()
-- Spielstand der Figur
local level, done, log, logOrder, complete = 15, {}, {}, {}, {}
for id, e in pairs(db) do if e[1] > 0 and e[1] < 10 then done[id] = true end end
local function LogAdd(id) if not log[id] then logOrder[#logOrder + 1] = id log[id] = true end end
local function LogDel(id)
    log[id], complete[id] = nil, nil
    for i = #logOrder, 1, -1 do if logOrder[i] == id then table.remove(logOrder, i) end end
end
C_QuestLog = {IsQuestFlaggedCompleted = function(id) return done[id] == true end,
    GetLogIndexForQuestID = function(id) for i, q in ipairs(logOrder) do if q == id then return i end end end,
    GetNumQuestLogEntries = function() return #logOrder end,
    GetInfo = function(i) return logOrder[i] and {questID = logOrder[i]} end,
    IsComplete = function(id) return complete[id] == true end,
    IsFailed = function() return false end}
UnitLevel = function() return level end
UnitClass = function() return "Schurke", "ROGUE" end
UnitRace = function() return "Mensch", "Human" end
UnitFactionGroup = function() return "Alliance" end
UnitName = function() return "Pruefer" end
UnitXP = function() return 0 end
UnitXPMax = function() return 8000 end
IsInGroup = function() return false end
local ONE = {db = {}, modules = {}, ns = {}, features = {}}
_G.ProjectONE = ONE
function ONE:Print() end
function ONE:IsEnabled() return true end
function ONE:RegisterFeature(id, def) self.features[id] = def return true end
function ONE:RegisterModule(id, def) self.modules[id] = def return true end
local px, py = .56, .47
ONE.ns.nav = {Travel = {PlayerMapPosition = function() return 1436, px, py end,
    World = function(m, x, y) return 0, (m % 50) * 3000 + x * 3000, y * 3000 end}}
ONE.modules.nav = {PointTo = function() return true end, DistanceTo = function() return 140 end}
ONE.ns.dungeons = {Catalog = {{key = "dm", name = "Todesminen", min = 17}}, Entrances = {Get = function() return {mapID = 1436, x = .425, y = .717} end}}
local lists = {}
ONE.Widgets = {Button = function() return Stub() end, NaviArrow = function() return Stub() end,
    ResizeHandles = function() local out = {} for i = 1, 8 do out[i] = Stub() end return out end}
ONE.Kit = {List = function(_, _, opts) local l = {box = Stub(), opts = opts} function l:SetItems(items) self.items = items end lists[#lists + 1] = l return l end,
    page = {width = 726, height = 437, gap = 12, toolbarH = 26}, card = {pad = 16, bottom = 12},
    Card = function() local c = Stub() c.inner = {width = 282} return c end,
    Text = function(_, _, text) local t = Stub() t.text = text return t end,
    Selection = function() return {Set = function() end} end}
ONE.Geometry = {tokens = {contentHeight = 437, actionHeights = {compact = 26}}}
ONE.UI = {Refresh = function() end}
local lev = {}
for _, f in ipairs({"Rewards", "Planner", "Guide", "Journal", "Page", "Tracker", "Settings", "AutoQuest", "Init"}) do assert(loadfile(root .. "/ONE_Leveling/" .. f .. ".lua"))("ONE_Leveling", lev) end
ONE.modules.leveling.Initialize()
local G, Tr = lev.Guide, lev.Tracker
local refresh = lev.Page:Build(Stub(), 726, 437, function() return "plan" end)
local planList = lists[#lists - 2]

local SEED = tonumber(os.getenv("PLAN_SEED") or "") or 20261208
local RUNS = tonumber(os.getenv("PLAN_RUNS") or "") or 2
local STEPS = tonumber(os.getenv("PLAN_STEPS") or "") or 20
local where = ""
local function Check(cond, msg) if not cond then error(("Plan-Pruefer %s: %s"):format(where, msg), 2) end end
local QUEST = {accept = true, turnin = true, obj = true}

-- Stimmigkeit des Plans; full = gerade neu geplant (dann gelten auch die Regeln gegen den Spielstand)
local function Verify(full)
    local plan = G.plan
    Check(type(plan) == "table" and type(plan.steps) == "table", "kein Plan")
    local steps, blocks = plan.steps, plan.blocks or {}
    local seen, count = {}, {}
    for i, st in ipairs(steps) do
        Check(type(st.kind) == "string", "Schritt " .. i .. " ohne Art")
        if QUEST[st.kind] then
            Check(type(st.actions) == "table" and #st.actions > 0, "Quest-Schritt " .. i .. " ohne Handlung")
        end
        if st.block then
            Check(blocks[st.block], "Schritt " .. i .. " zeigt auf fehlenden Block " .. st.block)
            count[st.block] = (count[st.block] or 0) + 1
        end
        for _, a in ipairs(st.actions or {}) do
            Check(type(a.id) == "number" and type(a.kind) == "string", "Handlung ohne id/Art in Schritt " .. i)
            if full and (a.kind == "accept" or a.kind == "turnin") then
                local key = a.kind .. a.id
                Check(not seen[key], ("%s %d doppelt (Schritt %d und %d)"):format(a.kind, a.id, seen[key] or 0, i))
                seen[key] = i
                Check(not done[a.id], ("%s %d schon abgegeben, steht aber im Plan"):format(a.kind, a.id))
                if a.kind == "accept" then Check(not log[a.id], ("annehmen %d, ist aber schon im Log"):format(a.id)) end
            end
        end
    end
    if full then
        -- abgeben nie vor annehmen
        for key, i in pairs(seen) do
            local id = tonumber(key:match("^turnin(%d+)$"))
            if id and seen["accept" .. id] then Check(seen["accept" .. id] <= i, "abgeben " .. id .. " vor annehmen") end
        end
    end
    local prevLast = 0
    for bi, b in ipairs(blocks) do
        if (b.steps or 0) > 0 then
            Check(b.first and b.last and b.first <= b.last and b.first >= 1 and b.last <= #steps, "Block " .. bi .. " Grenzen falsch")
            Check(b.first > prevLast, "Bloecke ueberlappen bei " .. bi)
            Check(steps[b.first].block == bi and steps[b.last].block == bi, "Block " .. bi .. " Rand passt nicht")
            Check(count[bi] == b.steps, ("Block %d zaehlt %s, hat %s"):format(bi, tostring(b.steps), tostring(count[bi])))
            prevLast = b.last
        else
            Check(not count[bi], "leerer Block " .. bi .. " hat Schritte")
        end
    end
    -- Anzeigen: duerfen nie scheitern und muessen Text liefern
    for i, st in ipairs(steps) do
        local ok, txt = pcall(G.ListText, G, st)
        Check(ok and type(txt) == "string" and txt ~= "", "Listentext Schritt " .. i .. ": " .. tostring(txt))
        local okT, e = pcall(G.BlockTitle, plan, st) Check(okT, "Blocktitel " .. i .. ": " .. tostring(e))
        okT, e = pcall(G.BlockTags, plan, st) Check(okT, "Blockzeit " .. i .. ": " .. tostring(e))
        if i <= 4 then okT, e = pcall(Tr.StepTip, plan, i) Check(okT, "Kurzinfo " .. i .. ": " .. tostring(e)) end
    end
    local ok, e = pcall(Tr.Update, Tr, plan) Check(ok, "Kasten: " .. tostring(e))
    ok, e = pcall(Tr.ZoneLine, plan) Check(ok, "Gebietszeile: " .. tostring(e))
    ok, e = pcall(refresh) Check(ok, "Seite: " .. tostring(e))
    Check(type(planList.items) == "table", "Seite ohne Liste")
end

local function Replan() local ok, e = pcall(G.Replan, G) Check(ok, "Neuplanung: " .. tostring(e)) Verify(true) end
-- eine Handlung so ausfuehren, wie das Spiel sie meldet
local function Act(a)
    if a.kind == "accept" then LogAdd(a.id)
    elseif a.kind == "turnin" then LogDel(a.id) done[a.id] = true
    elseif a.kind == "obj" then complete[a.id] = true end
    local ok, e = pcall(G.QuickAdvance, G, a.kind, a.id)
    Check(ok, "Sofort-weiter: " .. tostring(e))
    Verify(false)
end

local stats = {acts = 0, replans = 0, abandons = 0, levels = 0}
for run = 1, RUNS do
    math.randomseed(SEED + run)
    level, px, py = 12 + math.random(0, 6), .3 + math.random() * .4, .3 + math.random() * .4
    done, complete = {}, {}
    for id, e in pairs(db) do if e[1] > 0 and e[1] < level - math.random(2, 5) then done[id] = true end end
    log, logOrder = {}, {}
    where = ("Lauf %d (Startwert %d), Beginn"):format(run, SEED + run)
    Replan()
    for step = 1, STEPS do
        where = ("Lauf %d (Startwert %d), Schritt %d"):format(run, SEED + run, step)
        local r, steps = math.random(), G.plan.steps
        if r < .70 and #steps > 0 then
            -- meist den ersten Schritt, manchmal einen der naechsten (Spieler weicht ab)
            local st = steps[math.random() < .8 and 1 or math.random(1, math.min(5, #steps))]
            -- nur, was im Spiel geht: annehmen, wenn nicht schon im Log/abgegeben; Ziel und Abgabe nur aus dem Log
            for _, a in ipairs(st.actions or {}) do
                local okAct = (a.kind == "accept" and not log[a.id] and not done[a.id])
                    or ((a.kind == "turnin" or a.kind == "obj") and log[a.id])
                if okAct then Act(a) stats.acts = stats.acts + 1 break end
            end
            if math.random() < .35 then Replan() stats.replans = stats.replans + 1 end
        elseif r < .80 and #logOrder > 0 then
            LogDel(logOrder[math.random(1, #logOrder)]) stats.abandons = stats.abandons + 1
            Replan()
        elseif r < .88 and level < 60 then
            level = level + 1 stats.levels = stats.levels + 1
            Replan()
        else
            px, py = math.random(), math.random()
            Replan() stats.replans = stats.replans + 1
        end
    end
end
-- der Pruefer selbst: ein verdorbener Plan muss auffallen
do
    where = "Selbstprobe"
    local plan = G.plan
    local b = plan.blocks and plan.blocks[plan.steps[1] and plan.steps[1].block or 0]
    if b then
        local keep = b.first b.first = #plan.steps + 1
        assert(not pcall(Verify, false), "Pruefer erkennt kaputten Block nicht")
        b.first = keep
    end
    local st = plan.steps[1]
    local keep = st.actions st.actions = {}
    if QUEST[st.kind] then assert(not pcall(Verify, false), "Pruefer erkennt leeren Schritt nicht") end
    st.actions = keep
    for _, a in ipairs(st.actions or {}) do
        if a.kind == "accept" then log[a.id] = true assert(not pcall(Verify, true), "Pruefer erkennt Doppeltes nicht") log[a.id] = nil break end
    end
    Verify(true)
end
assert(stats.acts > RUNS * 5, "zu wenig gespielt: " .. stats.acts)
print(("Plan-Pruefer: %d Laeufe, %d Handlungen, %d Neuplanungen, %d Abbrueche, %d Stufen – stimmig"):format(RUNS, stats.acts, stats.replans, stats.abandons, stats.levels))
