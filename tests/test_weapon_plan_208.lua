-- Offline-Test 06.12.2026: Waffen passend zum Plan. Dolch-Faehigkeiten (Meucheln, Hinterhalt, Verstuemmeln)
-- fallen ohne Dolch aus dem Ablauf, bleiben aber auf der Leiste; die Empfehlung meldet unpassende Waffen.
-- Die Skillung wechselt dabei nie (Umskillen kostet Gold).
local root = arg[1] or "src"
local ONE = {db = {}}
_G.ProjectONE = ONE
local function Region() return setmetatable({}, {__index = function() return function() end end}) end
CreateFrame = function() return Region() end
UIParent = Region()
local c = {}
for _, f in ipairs({"Data.lua", "DataClasses.lua", "Player.lua", "Bars.lua", "Rotation.lua", "Page.lua", "Gear.lua"}) do
    assert(loadfile(root .. "/ONE_Classes/" .. f))("ONE_Classes", c)
end
local D, R = c.Data, c.Rotation
c.Bars.MacroSlots = function() return {} end

local DAGGERS = {main = "dagger", off = "dagger"}
local MIXED = {main = "dagger", off = "sword1"}
local SWORDS = {main = "sword1", off = "sword1"}

-- 1. Sperre je Faehigkeit
assert(D.WeaponBlock(8676, SWORDS) == "Braucht einen Dolch in der Haupthand.", "Hinterhalt ohne Dolch")
assert(D.WeaponBlock(53, {main = "sword1", off = "dagger"}), "Meucheln mit Dolch nur in der Nebenhand")
assert(D.WeaponBlock(53, MIXED) == nil, "Meucheln mit Dolch in der Haupthand geht")
assert(D.WeaponBlock(399956, MIXED) == "Braucht Dolche in beiden Händen.", "Verstuemmeln mit Schwert links")
assert(D.WeaponBlock(399956, DAGGERS) == nil, "Verstuemmeln mit zwei Dolchen")
assert(D.WeaponBlock(8676, nil) == nil, "unbekannte Waffen sperren nichts")
assert(D.WeaponBlock(1752, SWORDS) == nil, "Finsterer Stoss geht mit allem")
assert(D.WeaponBlock({8676}, SWORDS), "auch als Liste")

-- 2. Empfehlung je Ausrichtung
local rogue = D.classes.ROGUE
local function Wrong(spec, sit, w) return D.WeaponMismatch(D:Build(rogue, spec, sit, 30), w) end
assert(Wrong(2, "solo", DAGGERS):find("langsamen Haupthand"), "Kampf mit zwei Dolchen: Hinweis")
assert(Wrong(2, "solo", SWORDS) == nil and Wrong(2, "solo", {main = "mace1"}) == nil, "Kampf mit Schwert/Streitkolben passt")
assert(Wrong(1, "solo", DAGGERS) == nil, "Meucheln mit zwei Dolchen passt")
assert(Wrong(1, "solo", MIXED), "Meucheln mit Schwert links: Hinweis")
assert(Wrong(3, "solo", MIXED) == nil and Wrong(3, "solo", SWORDS), "Taeuschung leveln: Dolch rechts")
assert(Wrong(3, "raid", DAGGERS) and Wrong(3, "raid", SWORDS) == nil, "Taeuschung Raid: langsame Haupthand")
assert(Wrong(2, "solo", nil) == nil, "ohne Waffen-Abfrage kein Hinweis")
for spec = 1, 3 do
    for _, sit in ipairs({"solo", "dungeon", "raid"}) do
        local b = D:Build(rogue, spec, sit, 60)
        assert(b.weapons and b.weapons.text ~= "" and b.weapons.wrong ~= "", "Schurke " .. spec .. " " .. sit .. ": Empfehlung")
    end
end
-- Magier (06.12.2026): nur ein Tipp ohne Pruefung (kein Talent haengt an der Waffenart)
local mageW = D:Build(D.classes.MAGE, 1, "solo", 30).weapons
assert(mageW and mageW.text and not mageW.main, "Magier: Tipp ohne Pruefung")
assert(D.WeaponMismatch(D:Build(D.classes.MAGE, 3, "solo", 30), {main = "dagger"}) == nil, "Magier: nie ein Waffen-Hinweis")

-- 3. Ablauf: Meucheln/Hinterhalt nur mit Dolch; Leiste behaelt sie (ausgegraut)
local function Fake(spec, w)
    return {classFile = "ROGUE", spec = spec, level = 60, situation = "solo", weapons = w,
        Spell = function(_, ids)
            local id = type(ids) == "table" and ids[1] or ids
            return {id = id, name = "S" .. tostring(id), icon = "I" .. tostring(id), known = true}
        end}
end
local function Uses(m, id)
    for _, st in ipairs(m.steps) do for _, e in ipairs(st.entries) do if e.spellID == id then return true end end end
    return false
end
-- Stufe 60 Meucheln: 2 = Hinterhalt, 10 = Verstuemmeln (vorher 3 = Finsterer Stoss)
local md = R.Model(Fake(1, DAGGERS), rogue)
assert(Uses(md, 8676) and Uses(md, 399956), "Meucheln mit Dolchen: Hinterhalt und Verstuemmeln")
local m = R.Model(Fake(1, SWORDS), rogue)
assert(not Uses(m, 8676) and not Uses(m, 399956), "Meucheln mit Schwertern: kein Hinterhalt/Verstuemmeln im Ablauf")
assert(Uses(m, 1752), "Finsterer Stoss bleibt als Ersatz fuer Punkte")
local mm = R.Model(Fake(1, MIXED), rogue)
assert(Uses(mm, 8676) and not Uses(mm, 399956) and Uses(mm, 1752), "Dolch rechts, Schwert links")
-- Stufe 12: Meucheln (Platz 2) mit Schwert -> Finsterer Stoss als Ersatz
do
    local d12 = Fake(1, DAGGERS) d12.level = 12
    assert(Uses(R.Model(d12, rogue), 53), "Stufe 12 mit Dolch: Meucheln")
    local p12 = Fake(1, SWORDS) p12.level = 12
    local m12 = R.Model(p12, rogue)
    assert(not Uses(m12, 53) and Uses(m12, 1752), "Stufe 12 mit Schwert: Finsterer Stoss statt Meucheln")
end
-- Taeuschung: Hinterhalt auf der Leiste ausgegraut, Erdrosseln bleibt
for _, e in ipairs(c.Bars:Plan(Fake(3, SWORDS), D:Build(rogue, 3, "solo", 60))) do
    if e.spellID == 8676 then assert(e.blocked, "Taeuschung: Hinterhalt ohne Dolch gesperrt") end
    if e.spellID == 703 then assert(not e.blocked, "Erdrosseln geht mit jeder Waffe") end
end
local blocked, onBar = 0, 0
for _, e in ipairs(c.Bars:Plan(Fake(1, SWORDS), D:Build(rogue, 1, "solo", 60))) do
    if e.spellID == 8676 or e.spellID == 53 then onBar = onBar + 1 if e.blocked then blocked = blocked + 1 end end
end
assert(onBar == 2 and blocked == 2, "Leiste behaelt die Dolch-Faehigkeiten, ausgegraut")
-- Waffen unbekannt (alte Spielversion): alles wie bisher
assert(Uses(R.Model(Fake(1, nil), rogue), 399956), "ohne Waffen-Abfrage bleibt Verstuemmeln")

-- Krieger (06.12.2026): Schild-Faehigkeiten, Zweihand fuer Waffen, Nebenhand erst mit Beidhaendigkeit
do
    local war = D.classes.WARRIOR
    assert(D.WeaponBlock(23922, {main = "sword1"}) == "Braucht einen Schild.", "Schildschlag ohne Schild")
    assert(D.WeaponBlock(23922, {main = "sword1", off = "shield"}) == nil, "Schildschlag mit Schild")
    local function W(spec, w) return D.WeaponMismatch(D:Build(war, spec, "solo", 30), w) end
    assert(W(1, {main = "axe2"}) == nil and W(1, {main = "sword1", off = "shield"}), "Waffen: Zweihand")
    assert(W(2, {main = "sword1", off = "axe1", dual = true}) == nil, "Furor: zwei Einhandwaffen")
    assert(W(2, {main = "sword1", dual = false}) == nil, "Furor unter 20: Nebenhand zaehlt noch nicht")
    assert(W(2, {main = "sword1", dual = true}), "Furor mit Beidhaendigkeit, aber nur einer Waffe")
    assert(W(3, {main = "mace1", off = "shield"}) == nil and W(3, {main = "mace2"}), "Schutz: Schild")
end

-- Jaeger (06.12.2026): Fernkampf-Spezialisierungen Zweihand, Ueberleben zwei Einhandwaffen
do
    local hun = D.classes.HUNTER
    local function W(spec, w) return D.WeaponMismatch(D:Build(hun, spec, "solo", 30), w) end
    assert(W(1, {main = "staff"}) == nil and W(2, {main = "polearm"}) == nil, "Fernkampf: Zweihand passt")
    assert(W(1, {main = "sword1", off = "dagger", dual = true}), "Fernkampf: Einhand ist der Hinweis")
    assert(W(3, {main = "axe1", off = "dagger", dual = true}) == nil, "Ueberleben: zwei Einhandwaffen")
    assert(W(3, {main = "sword1", dual = false}) == nil, "Ueberleben unter 20: Nebenhand zaehlt noch nicht")
    assert(W(3, {main = "axe2"}), "Ueberleben: Zweihand ist der Hinweis")
end

-- 4. Schaden-Vergleich (Nutzer 06.12.2026: guter Dolch rechts, gekaufte Schwerter „ziemlich low“)
do
    local G = c.Gear
    local bag, worn = {}, {}
    local info = {}   -- Link -> {equipLoc, sub, dps}
    G.BagLinks = function() return bag end
    G.Info = function(l) local i = info[l] return i.loc, 2, i.sub end
    G.Stats = function(l) return {dps = info[l].dps} end
    G.WornStats = function(slot) return {dps = worn[slot]} end
    G.Cannot = function() return nil end
    G.DualWield = function() return true end
    GetInventoryItemLink = function(_, slot) return worn[slot] and ("[worn" .. slot .. "]") or nil end
    UnitLevel = function() return 20 end
    local function Add(name, loc, sub, dps) local l = "[" .. name .. "]" info[l] = {loc = loc, sub = sub, dps = dps} bag[#bag + 1] = l end
    local kampf = D:Build(rogue, 2, "solo", 20)
    local p = {weapons = {main = "dagger", off = "sword1"}}
    worn[16], worn[17] = 12.5, 7
    Add("Billiges Schwert", "INVTYPE_WEAPON", 7, 6.1)
    local a = G.WeaponAdvice(kampf, p)
    assert(a and a.state == "later" and a.hand == "main", "schwaches Schwert: nur Tipp fuer spaeter")
    local lines = c.Page.WeaponLines({wrong = kampf.weapons.wrong, advice = a})
    assert(#lines == 2 and not lines[1]:find("ff9060"), "ruhiger Tipp ohne Warnfarbe")
    Add("Gutes Schwert", "INVTYPE_WEAPON", 7, 14.2)
    Add("Toller Dolch", "INVTYPE_WEAPON", 15, 30)          -- Dolch passt nicht zu Kampf-Haupthand
    Add("Schild", "INVTYPE_SHIELD", 6, 0)
    a = G.WeaponAdvice(kampf, p)
    assert(a.state == "better" and a.link == "[Gutes Schwert]" and a.dps == 14.2 and a.worn == 12.5, "besseres Schwert gefunden")
    assert(c.Page.WeaponLines({advice = a})[1]:find("Gutes Schwert"), "Zeile nennt die Waffe")
    -- passt schon: kein Hinweis
    assert(G.WeaponAdvice(kampf, {weapons = {main = "sword1", off = "dagger"}}) == nil, "Schwert rechts: alles gut")
    -- Meucheln mit Schwert links: sucht einen Dolch fuer die Nebenhand
    local assa = D:Build(rogue, 1, "solo", 20)
    a = G.WeaponAdvice(assa, {weapons = {main = "dagger", off = "sword1"}})
    assert(a.state == "better" and a.hand == "off" and a.link == "[Toller Dolch]", "Meucheln: Dolch fuer links")
    assert(G.WeaponAdvice(kampf, {}) == nil, "ohne Waffen-Abfrage still")
end
print("OK test_weapon_plan_208")
