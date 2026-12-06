-- Offline-Test 0.9.4: Ablauf-Leiste (Rotation.lua) baut fuer jede Klasse/Ausrichtung/Situation/Stufe
-- sinnvolle Schritte aus dem Ablauf-Text: Symbole fuer gelernte Plaetze, Text-Schritte als Hinweis.
local root = arg[1] or "src"
local ONE = {db = {}}
_G.ProjectONE = ONE
local function Region() return setmetatable({}, {__index = function() return function() end end}) end
CreateFrame = function() return Region() end
UIParent = Region()
local c = {}
for _, f in ipairs({"Data.lua", "DataClasses.lua", "Player.lua", "Bars.lua", "Rotation.lua", "Page.lua"}) do
    assert(loadfile(root .. "/ONE_Classes/" .. f))("ONE_Classes", c)
end
local R = c.Rotation
c.Bars.MacroSlots = function() return {} end

-- Spieler, der alles kennt (bzw. nichts ueber `known`)
local function Fake(classFile, spec, level, situation, knowAll)
    return {classFile = classFile, spec = spec, level = level, situation = situation,
        Spell = function(_, ids)
            local id = type(ids) == "table" and ids[1] or ids
            return {id = id, name = "S" .. tostring(id), icon = "I" .. tostring(id), known = knowAll(id)}
        end}
end
local all = function() return true end
local total = 0
for cls, def in pairs(c.Data.classes) do
    for spec = 1, #def.specs do
        for _, sit in ipairs({"solo", "dungeon", "raid"}) do
            for _, lvl in ipairs({5, 15, 25, 40, 60}) do
                local m = R.Model(Fake(cls, spec, lvl, sit, all), def)
                assert(m, cls .. spec .. sit .. lvl .. ": kein Modell")
                assert(#m.steps + #m.notes >= 2, cls .. " " .. spec .. " " .. sit .. " " .. lvl .. ": leer")
                for _, st in ipairs(m.steps) do
                    assert(#st.entries >= 1 and #st.entries == #st.keys, cls .. ": Schritt ohne Symbol")
                    for _, k in ipairs(st.keys) do assert(k >= 1 and k <= 11, cls .. ": Taste " .. k) end
                    assert(not st.label:find("%(ab %d+%)"), cls .. ": (ab N) im Stichwort")
                end
                for _, n in ipairs(m.notes) do assert(not n:find("^Stufe"), cls .. ": Stufen-Ueberschrift im Hinweis: " .. n) end
                total = total + 1
            end
        end
    end
end

-- Schurke Kampf Stufe 15: Verstohlenheit (1) zuerst, dann Finsterer Stoss (2), Zerhaeckseln (3), Ausweiden (4)
local rogue = c.Data.classes.ROGUE
local m = R.Model(Fake("ROGUE", 2, 15, "solo", all), rogue)
local keys = {}
for _, st in ipairs(m.steps) do keys[#keys + 1] = table.concat(st.keys, "/") end
assert(table.concat(keys, ",", 1, 4) == "1,2,3,4", "Schurke Kampf 15: " .. table.concat(keys, ","))
assert(m.steps[1].label == "oder direkt angreifen", "erster Schritt: " .. m.steps[1].label)
assert(m.steps[1].entries[1].spellID == 1784, "Taste 1 = Verstohlenheit")
assert(m.steps[2].entries[1].spellID == 1752, "Taste 2 = Finsterer Stoss")
assert(#m.notes >= 1, "Hinweise (mehrere / fast tot) fehlen")

-- Ungelernte Zauber fallen weg (Tritt erst ab 12)
local m10 = R.Model(Fake("ROGUE", 2, 15, "solo", function(id) return id ~= 1766 end), rogue)
for _, st in ipairs(m10.steps) do for _, e in ipairs(st.entries) do assert(e.spellID ~= 1766, "Tritt ungelernt, trotzdem gezeigt") end end

-- Druide Katze: Gestalt-Leiste 7 liefert den Katzen-Ablauf
local druid = c.Data.classes.DRUID
local cat = R.Model(Fake("DRUID", 2, 40, "solo", all), druid, 7)
assert(cat.title == "Katzengestalt", "Katze: " .. tostring(cat.title))
assert(#cat.steps >= 5, "Katze: Schritte")

print(("OK test_rotation_198: %d Modelle geprueft"):format(total))
