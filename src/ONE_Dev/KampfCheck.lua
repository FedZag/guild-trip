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

-- Probe (06.12.2026): Was liest Guild Trip aus dem Talentbaum? (Meldung: Vorschlag fuer ein Talent, das schon voll ist)
-- /trip talentcheck -> alle Knoten mit Punkten (gekauft / aktuell / aktiv / max / kaufbar), freie Punkte und der
-- naechste Schritt laut Plan. Chat + GuildTripDevDB.talentCheck.
ONE:RegisterSlash("talentcheck", function()
    local C = rawget(_G, "C_Traits")
    local CT = rawget(_G, "C_ClassTalents")
    local cfg = CT and CT.GetActiveConfigID and select(2, pcall(CT.GetActiveConfigID))
    if not (C and cfg) then ONE:Print("Talent-Probe: kein Talentbaum lesbar.") return end
    local okS, staged = pcall(C.ConfigHasStagedChanges, cfg)
    local out = {config = cfg, staged = tostring(okS and staged), nodes = {}}
    ONE:Print(("Talent-Probe: Konfiguration %s, vorgemerkt %s"):format(tostring(cfg), out.staged))
    local okI, info = pcall(C.GetConfigInfo, cfg)
    for _, treeID in ipairs(okI and type(info) == "table" and info.treeIDs or {}) do
        local okN, nodes = pcall(C.GetTreeNodes, treeID)
        for _, nodeID in ipairs(okN and nodes or {}) do
            local _, n = pcall(C.GetNodeInfo, cfg, nodeID)
            if type(n) == "table" and ((n.ranksPurchased or 0) > 0 or (n.currentRank or 0) > 0 or (n.activeRank or 0) > 0) then
                local _, e = pcall(C.GetEntryInfo, cfg, n.entryIDs and n.entryIDs[1])
                local _, d = pcall(C.GetDefinitionInfo, type(e) == "table" and e.definitionID)
                local spell = type(d) == "table" and d.spellID
                local name = spell and C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(spell) or "?"
                local line = ("%s (%s) Knoten %d: gekauft %s, aktuell %s, aktiv %s, max %s, kaufbar %s, x %s y %s"):format(
                    name, tostring(spell), nodeID, tostring(n.ranksPurchased), tostring(n.currentRank), tostring(n.activeRank),
                    tostring(n.maxRanks), tostring(n.canPurchaseRank), tostring(n.posX), tostring(n.posY))
                out.nodes[#out.nodes + 1] = line
                ONE:Print("  " .. line)
            end
        end
    end
    local classes = ONE.ns and ONE.ns.classes
    if classes and classes.Talents then
        classes.Player:Invalidate()
        local ok, p, step, t = pcall(classes.Talents.Next, classes.Talents)
        out.free = ok and p and p.free
        out.next = ok and step and ("%s Ziel %s, gelesen %s/%s, kaufbar %s"):format(tostring(t and t.name or step[1]),
            tostring(step[2]), tostring(t and t.ranks), tostring(t and t.max), tostring(t and t.canBuy)) or "keiner"
        ONE:Print(("  Frei: %s · Nächster Schritt laut Guild Trip: %s"):format(tostring(out.free), out.next))
    end
    DevDB().talentCheck = out
end, "Prüfen, was Guild Trip aus dem Talentbaum liest")
