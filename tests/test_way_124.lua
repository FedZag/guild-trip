-- 0.7.1 Ausruestung auf deinem Weg: bestes Teil je Platz aus Quest/Dungeon/Herstellung,
-- Klassen-/Ruestungsgrenzen, Gilden-Hersteller, "haelt bis".
local root = arg[1] or "src"
local level, classFile = 15, "WARRIOR"
_G.UnitLevel = function() return level end
_G.UnitClass = function() return "Krieger", classFile end
_G.UnitFactionGroup = function() return "Horde" end
_G.GetLocale = function() return "deDE" end
_G.GetInventoryItemLink = function() return nil end
_G.GetNumGuildMembers = function() return 1 end
_G.GetGuildRosterInfo = function() return "Gildi-Forever", nil, nil, 30, nil, nil, nil, nil, true end
local ONE = { ns = {}, modules = {} }
_G.ProjectONE = ONE
assert(loadfile(root .. "/ONE_Core/PlayerMenu.lua"))("ONE_Core", ONE) -- ONE:Whisper
function ONE:Print() end
local lev = {}
assert(loadfile(root .. "/ONE_Leveling/GearData.lua"))("ONE_Leveling", lev)
assert(loadfile(root .. "/ONE_QuestDB/Data.lua"))("ONE_QuestDB", {})
assert(loadfile(root .. "/ONE_QuestDB/Services.lua"))("ONE_QuestDB", {})
local dungeons = {}
assert(loadfile(root .. "/ONE_Dungeons/Catalog.lua"))("ONE_Dungeons", dungeons)
ONE.ns.dungeons = dungeons
local W = assert(loadfile(root .. "/ONE_Leveling/Way.lua"))("ONE_Leveling", lev)
assert(lev.Way == W and W.Data())

-- Eintrag lesen
local it = W.Item(872)
assert(it.inv == 17 and it.req == 18 and it.quality == 3 and it.stats.str == 7, "Werte gelesen (Forever-Client 70790: Mindeststufe 18)")
assert(math.abs(it.stats.dps - (52 + 78) / 2 / 3.3) < .1, "Waffenschaden pro Sekunde")

-- Grenzen: Krieger unter 40 traegt Kette, aber keine Platte; Magier nur Stoff und Stab/Schwert/Dolch/Zauberstab
assert(W.MaxArmor("WARRIOR", 20) == 3 and W.MaxArmor("WARRIOR", 40) == 4)
assert(W.MaxArmor("HUNTER", 39) == 2 and W.MaxArmor("MAGE", 60) == 1)
assert(W.Usable({class = 4, sub = 3, inv = 5, stats = {}}, "WARRIOR", 20))
assert(not W.Usable({class = 4, sub = 4, inv = 5, stats = {}}, "WARRIOR", 20))
assert(not W.Usable({class = 4, sub = 2, inv = 5, stats = {}}, "MAGE", 20))
assert(W.Usable({class = 4, sub = 2, inv = 16, stats = {}}, "MAGE", 20), "Umhang zaehlt nicht als Ruestungsart")
assert(not W.Usable({class = 2, sub = 1, stats = {}}, "MAGE", 20) and W.Usable({class = 2, sub = 10, stats = {}}, "MAGE", 20))
assert(not W.Usable({class = 4, sub = 6, inv = 14, stats = {}}, "ROGUE", 20) and W.Usable({class = 4, sub = 6, inv = 14, stats = {}}, "SHAMAN", 20))
assert(not W.Usable({class = 4, sub = 0, inv = 2, classMask = 128, stats = {}}, "WARRIOR", 20), "Klassenmaske")

-- Plan: Krieger Stufe 15
local ctx = W:Context()
assert(ctx.weights and ctx.weights.str, "Grundgewichte ohne Klassenmodul")
local plan = W:Plan(ctx)
assert(#plan == #W.SLOTS)
local kinds, filled = {}, 0
for _, row in ipairs(plan) do
    if row.now then
        filled = filled + 1
        local item = row.now.item
        assert(W.ReqLevel(item) <= level, row.slot.key .. " ueber deiner Stufe")
        assert(W.Usable(item, "WARRIOR", level), row.slot.key .. " nicht tragbar")
        for _, s in ipairs(row.now.sources) do kinds[s.kind] = true assert(s.sure) end
        if row.holdsTo then assert(row.holdsTo > level) end
    end
    -- bald (auch fuer leere Plaetze, Nutzer 22.11.2026): erst ab einer hoeheren Stufe erreichbar, hoechstens HORIZON weiter
    if row.next then
        assert(row.next.at and row.next.at > level and row.next.at <= level + W.HORIZON, row.slot.key .. ": bald-Stufe")
        assert(W.ReqLevel(row.next.item) <= row.next.at, row.slot.key .. ": ab dieser Stufe tragbar")
    end
end
assert(filled >= 10, "fast jeder Platz gefuellt: " .. filled)
assert(kinds.d, "Dungeon-Beute wird vorgeschlagen")
assert(kinds.q, "Quest-Belohnungen werden vorgeschlagen")
-- Nutzer-Wunsch: auf Stufe 15 keine Quest-Belohnung als Bestes, wenn ein Dungeon klar Besseres hat
for _, row in ipairs(plan) do
    if row.now and row.now.sources[1].kind == "q" then
        for id in pairs(W.Data().items) do
            local o = W.Item(id)
            if o and W.SlotOf(o) == row.slot and W.Usable(o, "WARRIOR", level) and W.ReqLevel(o) <= level and o.score > row.now.item.score then
                local ok = false
                for _, s in ipairs(W:Sources(id, ctx)) do
                    if s.kind == "d" and s.sure and (not s.min or s.min <= level + 2) then ok = true end
                end
                assert(not ok, "Dungeon-Teil " .. id .. " ist besser als die Quest-Belohnung fuer " .. row.slot.key)
            end
        end
    end
end

-- Magier: nur Stoff, passende Waffen
classFile = "MAGE"
for _, row in ipairs(W:Plan(W:Context())) do
    if row.now then
        local i = row.now.item
        if i.class == 4 and i.inv ~= 16 then assert(not (i.sub >= 2 and i.sub <= 4), "Magier ohne Leder/Kette/Platte") end
        if i.class == 2 then assert(i.sub == 7 or i.sub == 10 or i.sub == 15 or i.sub == 19, "Magier-Waffe " .. i.sub) end
    end
end

-- Herstellung: Gildenmitglied kann das Rezept (Zauber), online zuerst; Anfrage-Text
local craftItem, craftSpell
for id, list in pairs(W.Data().src) do
    for _, s in ipairs(list) do
        if s[1] == "c" and s[2] == "Tailoring" then
            -- ein Rezept, das ein Horde-Lehrer beibringt
            for _, l in ipairs(W.Data().learn[s[4]] or {}) do
                if l[1] == "t" and W.NpcFits(l[2], "Horde") then craftItem, craftSpell = id, s[4] end
            end
        end
    end
    if craftItem then break end
end
assert(craftItem)
ONE.ns.crafting = {
    Recipes = {Catalog = function() return {{recipeID = craftSpell, itemID = craftItem, crafters = {{name = "Gildi-Forever", skill = 150}}}} end},
    Trainers = {MyProfessions = function() return {} end},
}
local c
for _, s in ipairs(W:Sources(craftItem, {faction = "Horde", level = 15})) do if s.kind == "c" then c = s end end
assert(c and c.status == "guild" and c.guild[1].online and c.prof == "Schneiderei", "Gilde kann es herstellen")
assert(W.SourceText(c):find("Gildi", 1, true))
-- eigener Beruf mit zu wenig Fertigkeit: "bald selbst" mit Lehrer
ONE.ns.crafting.Recipes.Catalog = function() return {} end
ONE.ns.crafting.Trainers.MyProfessions = function() return {Schneiderei = {skill = 1, max = 75}} end
for _, s in ipairs(W:Sources(craftItem, {faction = "Horde", level = 15})) do if s.kind == "c" then c = s end end
assert(c.status == "soon" or c.status == "learn", c.status)
assert(c.learn[1].kind == "t" and W.LearnText(c.learn[1]):find("Lehrer", 1, true), "Lehrer zuerst")
-- selbst gelernt
ONE.ns.crafting.Recipes.Catalog = function() return {{recipeID = craftSpell, crafters = {{name = "Ich", me = true}}}} end
for _, s in ipairs(W:Sources(craftItem, {faction = "Horde", level = 15})) do if s.kind == "c" then c = s end end
assert(c.status == "self")

-- Lehrer der falschen Fraktion fallen weg
local q = rawget(_G, "GuildTripQuestDB")
local hordeOnly, allyOnly
for npc, t in pairs(q.trainers) do
    if t[6] == 2 then hordeOnly = npc elseif t[6] == 1 then allyOnly = npc end
end
assert(W.NpcFits(hordeOnly, "Horde") and not W.NpcFits(hordeOnly, "Alliance") and not W.NpcFits(allyOnly, "Horde"))
assert(W.Money(12345) == "1 G 23 S" and W.Money(250) == "2 S" and W.Money(7) == "7 K")
-- Nutzer 19.11.2026: Halle der Thanen (Eingang bei Eisenschmiede) nicht fuer die Horde vorschlagen,
-- Ruinen von Lordaeron (vor Unterstadt) nicht fuer die Allianz
assert(W.EnemyDungeon("thanes", "Horde") and not W.EnemyDungeon("thanes", "Alliance"))
assert(W.EnemyDungeon("ruins", "Alliance") and not W.EnemyDungeon("ruins", "Horde"))
assert(not W.EnemyDungeon("dm", "Horde") and not W.EnemyDungeon("thanes", nil))
local function HasDungeon(id, faction, key)
    for _, s in ipairs(W:Sources(id, {faction = faction, level = 15})) do if s.kind == "d" and s.dungeon == key then return true end end
end
assert(not HasDungeon(270227, "Horde", "thanes") and HasDungeon(270227, "Alliance", "thanes"), "Thanen-Beute nur fuer Allianz")
-- Anfrage an Hersteller nur, wenn jemand online ist (22.11.2026)
local opened, printed
_G.ChatFrame_OpenChat = function(t) opened = t end
function ONE:Print(t) printed = t end
local off = {kind = "c", status = "guild", prof = "Ingenieurskunst", guild = {{name = "Miss-Realm", online = false}}}
assert(W.AskTarget(off) == nil and W:Ask(off, 4368) == false and not opened and printed:find("offline"), "offline: keine Anfrage")
assert(W.SourceText(off, true):find("(offline)", 1, true))
local on = {kind = "c", status = "guild", prof = "Ingenieurskunst", guild = {{name = "Anna-Realm", online = false}, {name = "Bert-Realm", online = true}}}
assert(W.AskTarget(on).name == "Bert-Realm", "erster, der online ist")
assert(W:Ask(on, 4368) and opened:find("^/w Bert%-Realm Hallo Bert,"), "Fluesterfenster an den Online-Hersteller")
assert(W.AskTarget({kind = "q"}) == nil)
-- Questreihe: beim ersten offenen Teil anfangen (Nutzer 22.11.2026: Stab von Orgrimmar = Ende von "Verborgene Feinde")
do
    local Q = rawget(_G, "GuildTripQuestDB")
    local saved = Q.q
    Q.q = {[1] = {1, 1}, [2] = {2, 2, nil, nil, nil, nil, nil, nil, {1}}, [3] = {3, 3, nil, nil, {2, 7}, nil, nil, nil, nil}, [7] = {3, 3}}
    local function Done(set) return function(id) return set[id] == true end end
    local st, part, total = W.ChainStart(3, Done({}))
    assert(st == 1 and part == 1 and total == 3, "Anfang der Reihe: " .. tostring(st))
    st, part = W.ChainStart(3, Done({[1] = true}))
    assert(st == 2 and part == 2, "Teil 1 erledigt -> Teil 2")
    st = W.ChainStart(3, Done({[7] = true}))
    assert(st == 3, "eine-von schon erledigt (andere Vorquest) -> direkt Teil 3")
    assert(W.ChainStart(1, Done({})) == 1)
    -- Klick: Meldung + Navi zum Anfang
    local note, navTo
    function ONE:Notify(t) note = t end
    local oldNavi = W.Navi
    W.Navi = function(_, s) navTo = s.quest end
    local oldCtx = W.Context
    W.Context = function() return {done = Done({})} end
    W:Get({kind = "q", quest = 3}, 4368)
    assert(navTo == 1 and note and note:find("Teil 1", 1, true), tostring(note))
    -- Belohnung nur ueber einen Dungeon: kein Navi (Nutzer 22.11.2026)
    lev.Planner = lev.Planner or {}
    local P = lev.Planner
    local oldDC = P.IsDungeonChain
    do
        P.IsDungeonChain = function() return true end
        navTo = nil
        W:Get({kind = "q", quest = 3}, 4368)
        assert(navTo == nil and note:find("kein Navi", 1, true), "Dungeon-Belohnung ohne Navi")
        P.IsDungeonChain = oldDC
    end
    local navD
    W.Navi = function() navD = true end
    W:Get({kind = "d", dungeon = "rfc", npc = 1}, 4368)
    assert(not navD and note:find("kein Navi", 1, true), "Dungeon-Beute ohne Navi")
    W:Get({kind = "c", status = "self", prof = "Schneiderei"}, 4368)
    assert(note:find("selbst herstellen", 1, true))
    W.Navi, W.Context, Q.q = oldNavi, oldCtx, saved
end
-- Beruf zum Tragen (Spieltest 22.11.2026: Fliegerbrille 4368 braucht Ingenieurskunst 100)
do
    local it = W.Item(4368)
    assert(it and it.reqSkill == 202 and it.reqRank == 100, "Fliegerbrille: Ingenieurskunst 100")
    assert(not W.SkillOK(it, {}) and not W.SkillOK(it, {[202] = 99}) and W.SkillOK(it, {[202] = 100}))
    assert(W.SkillOK(W.Item(60), {}), "ohne Voraussetzung immer")
    _G.GetProfessions = function() return 1, 2 end
    _G.GetProfessionInfo = function(i)
        if i == 1 then return "Ingenieurskunst", 0, 120, 150, 0, 0, nil end
        return "Schneiderei", 0, 94, 150, 0, 0, 197
    end
    local sk = W.MySkills()
    assert(sk[202] == 120 and sk[197] == 94, "Berufe nach Name und Fertigkeitslinie")
    _G.GetProfessions, _G.GetProfessionInfo = nil, nil
end
-- nur fuer bestimmte Voelker/Klassen (Nutzer 22.11.2026)
do
    local tauren = W.Item(4964)
    assert(tauren and tauren.raceMask == 32, "Tauren-Gegenstand")
    assert(W.RaceOK(tauren, "Tauren") and not W.RaceOK(tauren, "Troll") and W.RaceOK(tauren, "Himmelsgeboren"), "unbekanntes Volk nicht ausschliessen")
    local mage = W.Item(7509)
    assert(mage and mage.classMask == 128 and W.Usable(mage, "MAGE", 20) ~= false, "Magier darf")
    assert(not W.Usable(mage, "PRIEST", 20), "Priester nicht")
    local warrior = W.Item(6966)
    assert(warrior and not W.Usable(warrior, "MAGE", 20), "Krieger-Gegenstand nicht fuer Magier")
end
-- Dungeon irgendwo in der Reihe (Spieltest 22.11.2026: Stab von Orgrimmar, Belohnung in Orgrimmar, Teile im Ragefireabgrund)
do
    lev.Planner = lev.Planner or {}
    local P = lev.Planner
    local oldDC = P.IsDungeonChain
    local Q = rawget(_G, "GuildTripQuestDB")
    local saved = Q.q
    Q.q = {[1] = {1, 1}, [2] = {2, 2, nil, nil, nil, nil, nil, nil, {1}}, [3] = {3, 3, nil, nil, nil, nil, nil, nil, {2}}}
    P.IsDungeonChain = function(id) return id == 2 end
    local none = function() return false end
    assert(W.ChainDungeon(3, none), "Teil 2 im Dungeon -> Reihe zaehlt als Dungeon")
    assert(not W.ChainDungeon(3, function(q) return q <= 2 end), "Dungeon-Teil schon erledigt -> keine Dungeon-Reihe mehr")
    P.IsDungeonChain, Q.q = oldDC, saved
end
-- Beim Aufheben gebunden (Nutzer 07.12.2026): Ledergürtel des Grubenkämpfers (252428, Lederverarbeitung 60)
-- kann die Gilde nicht herstellen und das Auktionshaus nicht verkaufen – nur selbst herstellen
do
    assert(loadfile(root .. "/ONE_Leveling/GearBind.lua"))("ONE_Leveling", lev)
    W.bopSet = nil
    assert(W.BoP(252428) and not W.BoP(2314), "Bindung aus der Spieltabelle (2314 = beim Anlegen)")
    ONE.Auction = {Price = function() return 5000, 0 end, MAX_AGE = 3600}
    ONE.ns.crafting = {
        Recipes = {Catalog = function() return {{recipeID = 1255142, itemID = 252428, crafters = {{name = "Gildi-Forever", skill = 150}}}} end},
        Trainers = {MyProfessions = function() return {} end},
    }
    for _, s in ipairs(W:Sources(252428, {faction = "Horde", level = 15})) do
        assert(s.kind ~= "c" and s.kind ~= "a", "gebunden: keine Gilden-Herstellung, kein Auktionshaus (" .. s.kind .. ")")
    end
    -- selbst herstellen bleibt
    ONE.ns.crafting.Recipes.Catalog = function()
        return {{recipeID = 1255142, itemID = 252428, crafters = {{name = "Ich", skill = 80, me = true}}}}
    end
    local own
    for _, s in ipairs(W:Sources(252428, {faction = "Horde", level = 15})) do if s.kind == "c" then own = s end end
    assert(own and own.status == "self", "selbst herstellen bleibt")
    -- nicht gebunden (2314 Gehärtete Lederrüstung): Auktionshaus bleibt
    local ah
    for _, s in ipairs(W:Sources(2314, {faction = "Horde", level = 15})) do if s.kind == "a" then ah = s end end
    assert(ah, "ungebunden: Auktionshaus bleibt")
    ONE.Auction = nil
end
print("OK test_way_124")
