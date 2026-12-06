-- Probe (06.12.2026): Darf ein Addon in WoW Forever IM KAMPF Energie, Kombopunkte, Buffs und Abklingzeiten lesen?
-- Grundlage fuer die Live-Anzeige der Ablauf-Leiste („jetzt / als Naechstes“).
-- /trip kampfcheck  -> misst sofort (ausserhalb des Kampfes) und noch einmal 3 Sekunden nach Kampfbeginn.
-- Liest nur Werte, ruft nichts Geschuetztes auf. Ergebnis im Chat und in GuildTripDevDB.kampfCheck.
local ONE = _G.ProjectONE
if not ONE then return end
local function DevDB() return (ONE.DevDB and ONE:DevDB()) or ONE.db end

local KC = {}
ONE.KampfCheck = KC

local function Path(path)
    local t = _G
    for part in path:gmatch("[^%.]+") do
        if type(t) ~= "table" then return nil end
        t = rawget(t, part)
    end
    return t
end
local function Secret(v)
    local fn = rawget(_G, "issecretvalue")
    if type(fn) ~= "function" then return false end
    local ok, s = pcall(fn, v)
    return ok and s == true
end
-- Ergebnis eines Aufrufs: "fehlt", "Fehler", "GEHEIM" oder der Wert als Text
local function Probe(fn, ...)
    if type(fn) ~= "function" then return "fehlt" end
    local r = {pcall(fn, ...)}
    if not r[1] then return "Fehler" end
    local v = r[2]
    if Secret(v) then return "GEHEIM" end
    if type(v) == "table" then
        local parts = {}
        for _, k in ipairs({"name", "expirationTime", "applications", "startTime", "duration", "isEnabled"}) do
            local x = rawget(v, k)
            if x ~= nil then parts[#parts + 1] = k .. "=" .. (Secret(x) and "GEHEIM" or tostring(x)) end
        end
        return "{" .. table.concat(parts, ", ") .. "}"
    end
    return tostring(v)
end

-- Erster Zauber auf Leiste 1 Platz 2 (Hauptangriff), sonst Platz 1
local function BarSpell()
    for _, slot in ipairs({2, 1, 3}) do
        local ok, kind, id = pcall(rawget(_G, "GetActionInfo") or function() end, slot)
        if ok and kind == "spell" and type(id) == "number" then return id, slot end
    end
end

function KC:Measure(label)
    local spell, slot = BarSpell()
    local P = function(p) return Path(p) end
    local rows = {
        {"Energie/Mana/Wut", Probe(P("UnitPower"), "player")},
        {"Kombopunkte (UnitPower 4)", Probe(P("UnitPower"), "player", 4)},
        {"Kombopunkte (GetComboPoints)", Probe(P("GetComboPoints"), "player", "target")},
        {"Leben Ziel", Probe(P("UnitHealth"), "target")},
        {"Leben Ziel max", Probe(P("UnitHealthMax"), "target")},
        {"Eigener Buff 1", Probe(P("C_UnitAuras.GetAuraDataByIndex"), "player", 1, "HELPFUL")},
        {"Debuff am Ziel 1", Probe(P("C_UnitAuras.GetAuraDataByIndex"), "target", 1, "HARMFUL")},
        {"Abklingzeit Platz " .. tostring(slot), Probe(P("C_Spell.GetSpellCooldown"), spell or 0)},
        {"Benutzbar Platz " .. tostring(slot), Probe(P("C_Spell.IsSpellUsable"), spell or 0)},
        {"IsUsableAction " .. tostring(slot), Probe(P("IsUsableAction"), slot or 1)},
        {"Assistent (C_AssistedCombat)", type(P("C_AssistedCombat")) == "table" and "vorhanden" or "fehlt"},
        {"Assistent: nächster Zauber", Probe(P("C_AssistedCombat.GetNextCastSpell"))},
    }
    local out = {label = label, rows = {}}
    ONE:Print(("Kampf-Probe – %s:"):format(label))
    for _, r in ipairs(rows) do
        out.rows[#out.rows + 1] = r[1] .. ": " .. r[2]
        ONE:Print(("  %s: %s"):format(r[1], r[2]))
    end
    local db = DevDB()
    db.kampfCheck = db.kampfCheck or {}
    db.kampfCheck[label] = out
end

function KC:Run()
    self:Measure("außerhalb des Kampfes")
    if not self.events then
        local f = CreateFrame("Frame")
        f:SetScript("OnEvent", function()
            if not KC.armed then return end
            KC.armed = false
            local function Go() KC:Measure("im Kampf") ONE:Print("Kampf-Probe fertig – bitte die Zeilen „im Kampf“ abfotografieren.") end
            if C_Timer and C_Timer.After then C_Timer.After(3, Go) else Go() end
        end)
        pcall(f.RegisterEvent, f, "PLAYER_REGEN_DISABLED")
        self.events = f
    end
    self.armed = true
    ONE:Print("Jetzt einen Gegner anvisieren und angreifen – nach 3 Sekunden Kampf misst Guild Trip noch einmal.")
end

ONE:RegisterSlash("kampfcheck", function() KC:Run() end, "Prüfen, welche Werte Addons im Kampf lesen dürfen")
