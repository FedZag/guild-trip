local _, classes = ...
local ONE = _G.ProjectONE
-- Uebersetzung (ONE.T); ohne Sprachmodul bleibt der deutsche Text.
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end

-- Talentpunkte nach Plan setzen – halbautomatisch.
--  * Freier Punkt: Hinweis im Chat und "!" am Minimap-Knopf (einmal je Stand).
--  * Knopf "Nächsten Punkt setzen": genau EIN Punkt, nach Rueckfrage.
--  * Haekchen "Talente automatisch nach Plan setzen" (Standard aus): setzt
--    freie Punkte selbst, einen nach dem anderen.
--  * Nur ausserhalb des Kampfes. Sperrt Forever das Setzen, sagt Guild Trip
--    das einmal und zeigt den Punkt nur noch an.
-- Zuruecksetzen von Talenten kostet beim Lehrer Gold – daher vorsichtig.
local Talents = {}
classes.Talents = Talents

local Path = classes.Player.Path

local function Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    -- alle Rueckgabewerte durchreichen (nicht nur die ersten paar: online ist bei GetGuildRosterInfo der 9.)
    local r = {pcall(fn, ...)}
    if r[1] then return unpack(r, 2, math.max(2, table.maxn(r))) end return nil
end

local function Store()
    ONE.db.classGuide = type(ONE.db.classGuide) == "table" and ONE.db.classGuide or {}
    return ONE.db.classGuide
end

local function InCombat() return type(InCombatLockdown) == "function" and InCombatLockdown() end

function Talents:AutoEnabled() return Store().autoTalents == true end
function Talents:SetAutoEnabled(on)
    Store().autoTalents = on and true or false
    if on then self:Check() end
end

-- Naechster Schritt laut Plan fuer den aktuellen Spieler.
-- Rueckgabe: p, step, talent (oder nil)
function Talents:Next()
    local store = Store()
    local p = classes.Player:Read(store.spec)
    local def = classes.Data.classes[p.classFile or ""]
    if not def then return p end
    local build = classes.Data:Build(def, p.spec, p.situation)
    local step, t = classes.Player.NextTalent(p, build and build.talents)
    return p, step, t
end

-- Kann jetzt ein Punkt gesetzt werden? (frei, kaufbar, nicht gesperrt)
function Talents:CanSpend(p, step, t)
    -- canPurchaseRank liefert Forever zuverlaessig (true/false)
    return p and step and t and (p.free or 0) > 0 and t.canBuy == true and not self.blocked
end

-- Genau einen Punkt setzen. Rueckgabe true/false.
function Talents:Spend(t)
    if InCombat() then ONE:Print(T("Talente bitte nach dem Kampf setzen.")) return false end
    local traits = Path("C_Traits")
    if not (t and t.config and t.node and type(traits) == "table") then return self:Blocked() end
    local ok
    if t.choice and type(traits.SetSelection) == "function" then
        ok = Call(traits.SetSelection, t.config, t.node, t.entry)
    elseif type(traits.PurchaseRank) == "function" then
        ok = Call(traits.PurchaseRank, t.config, t.node)
    end
    if not ok then return self:Blocked() end
    -- Bestaetigen: Ob Forever einen gekauften Punkt sofort uebernimmt oder erst nach
    -- "Bestaetigen" (wie das Talentfenster von WoW), war nicht immer gleich. Eine
    -- Bestaetigung ohne vorgemerkte Aenderung loest die rote Meldung "Talent kann
    -- nicht erlernt werden" aus. Daher:
    --  * Sagt das Spiel klar "vorgemerkt" (ConfigHasStagedChanges), sofort bestaetigen.
    --  * Sonst den Punkt als offen merken: Kommt keine Rueckmeldung "uebernommen"
    --    (TRAIT_CONFIG_UPDATED), zeigt die Klasse-Seite den Knopf "Talente bestaetigen".
    --    Die Automatik bestaetigt nach kurzer Wartezeit selbst.
    local staged = Path("C_Traits.ConfigHasStagedChanges")
    if type(staged) == "function" and Call(staged, t.config) == true then
        if not self:Commit(t.config, true) then return false end
    else
        self.pending = t.config
        Store().talentProbe = {stagedApi = type(staged) == "function", events = {}}
        if self:AutoEnabled() then
            local function Later() if self.pending then self:Commit(nil, true) end end
            if C_Timer and C_Timer.After then C_Timer.After(1.5, Later) end
        end
    end
    classes.Player:Invalidate()
    ONE:Print(T("Talentpunkt gesetzt: %s (Rang %d).", t.name or "?", (t.ranks or 0) + 1))
    self.notified = nil
    return true
end

-- Hat Guild Trip Punkte gesetzt, die das Spiel noch nicht uebernommen hat?
function Talents:Pending()
    if self.pending then return true end
    local staged = Path("C_Traits.ConfigHasStagedChanges")
    local config = Call(Path("C_ClassTalents.GetActiveConfigID"))
    return type(staged) == "function" and config ~= nil and Call(staged, config) == true
end

-- Vorgemerkte Punkte bestaetigen (Knopf "Talente bestaetigen" oder Automatik).
function Talents:Commit(config, quiet)
    if InCombat() then ONE:Print(T("Talente bitte nach dem Kampf setzen.")) return false end
    config = config or self.pending or Call(Path("C_ClassTalents.GetActiveConfigID"))
    local commit = Path("C_ClassTalents.CommitConfig") or Path("C_Traits.CommitConfig")
    local ok = type(commit) == "function" and config ~= nil and Call(commit, config)
    self.pending = nil
    classes.Player:Invalidate()
    if not ok then
        ONE:Print(T("Guild Trip konnte die Talente nicht bestätigen. Bitte im Talentfenster (Taste N) bestätigen."))
        return false
    end
    if not quiet then ONE:Print(T("Talente bestätigt.")) end
    return true
end

-- Forever laesst das Setzen nicht zu: einmal sagen, dann nur noch anzeigen.
function Talents:Blocked()
    if not self.blocked then
        ONE:Print(T("Forever lässt Guild Trip keine Talentpunkte setzen. Bitte im Talentfenster (Taste N) selbst setzen."))
    end
    self.blocked = true
    return false
end

-- Knopf auf der Klasse-Seite: Rueckfrage, dann einen Punkt setzen.
function Talents:AskAndSpend(onDone)
    local p, step, t = self:Next()
    if not self:CanSpend(p, step, t) then
        ONE:Print(T("Gerade gibt es keinen freien Talentpunkt nach Plan."))
        return false
    end
    classes.Bars:Confirm(T("Talentpunkt setzen: %s (Rang %d › %d)?\nZurücksetzen kostet beim Lehrer Gold.",
        t.name or "?", t.ranks or 0, (t.ranks or 0) + 1), function()
        self:Spend(t)
        if onDone then onDone() end
    end)
    return true
end

-- Bei neuem Stand pruefen: automatisch setzen oder Hinweis geben.
function Talents:Check()
    if InCombat() then self.waiting = true return end
    self.waiting = false
    local p, step, t = self:Next()
    local mini = ONE.MinimapButton
    if not self:CanSpend(p, step, t) then
        if mini and mini.ClearAlert then mini:ClearAlert("talent") end
        self.notified = nil
        return
    end
    if self:AutoEnabled() then
        -- einen Punkt setzen; der naechste folgt nach der Rueckmeldung des Spiels
        self:Spend(t)
        return
    end
    if ONE.FeatureOn and not ONE:FeatureOn("classes.talentHint") then return end
    local key = (t.name or "?") .. ":" .. tostring(t.ranks) .. ":" .. tostring(p.free)
    if self.notified == key then return end
    self.notified = key
    local text = T("Talentpunkt frei: %s (Rang %d/%d) – Klasse › „Nächsten Punkt setzen“.", t.name or "?", (t.ranks or 0) + 1, step[2])
    ONE:Print(text)
    if mini and mini.SetAlert then mini:SetAlert("talent", text, "classes") end
end

-- ===== Markierung im Talentfenster von WoW (Nutzer 06.12.2026: „kann ich den nächsten Punkt nicht auch im WoW-
-- Talentfenster angezeigt bekommen?“) =====
-- Nur aufgelegt: ein pulsierender Rahmen in Guild-Trip-Blau um das Talent, das laut Plan als Naechstes dran ist (WoW
-- selbst nutzt Gruen = moeglich, Gelb = voll), dazu eine Tooltip-Zeile. Am Fenster selbst wird nichts veraendert.
-- Nur, wenn ein Punkt frei ist. Optionen › Klasse › Talente.
Talents.MARK_COLOR = {.25, .75, 1}
-- bekannte Fenster (Blizzard 10.x/11.x); Forever kann ein eigenes haben -> sonst Suche ueber die globalen Rahmen
Talents.UI_PATHS = {"PlayerSpellsFrame.TalentsFrame", "ClassTalentFrame.TalentsTab", "ClassTalentFrame", "PlayerSpellsFrame"}
local function HasNodeLookup(v)
    local ok, fn = pcall(function() return v.GetTalentButtonByNodeID end)
    return ok and type(fn) == "function"
end
-- echtes Fenster, keine Bauvorlage (Spieltest 06.12.: die Suche fand „TalentFrameBaseMixin“ – nur eine Funktionsliste)
local function IsFrame(v)
    local ok, kind = pcall(function() return v:GetObjectType() end)
    return ok and type(kind) == "string"
end
local function Candidate(v) return type(v) == "table" and HasNodeLookup(v) and IsFrame(v) end
-- Alle Talentbaum-Fenster (Klasse, evtl. auch Berufs-Spezialisierung): bekannte Pfade, sonst alle Fenster des Spiels
-- (EnumerateFrames, auch ohne globalen Namen – bei Forever heisst das Fenster nicht „…Talent…“).
function Talents.FindTalentUIs()
    local list = Talents.uis
    if list and #list > 0 then return list end
    list = {}
    local seen = {}
    local function Add(v, name)
        if seen[v] or not Candidate(v) then return end
        seen[v] = true
        list[#list + 1] = v
        Talents.uiPath = Talents.uiPath or name
    end
    for _, path in ipairs(Talents.UI_PATHS) do Add(Path(path), path) end
    -- Suche hoechstens alle 2 Sekunden (das Fenster wird erst beim ersten Oeffnen geladen)
    local now = type(GetTime) == "function" and GetTime() or 0
    if #list == 0 and not (Talents.searchedAt and now - Talents.searchedAt < 2) then
        Talents.searchedAt = now
        local enum = rawget(_G, "EnumerateFrames")
        if type(enum) == "function" then
            local ok, f = pcall(enum)
            local n = 0
            while ok and f and n < 50000 do
                if HasNodeLookup(f) then
                    local okN, name = pcall(function() return f.GetDebugName and f:GetDebugName() or f:GetName() end)
                    Add(f, okN and name or "?")
                end
                ok, f = pcall(enum, f)
                n = n + 1
            end
        else
            for name, v in pairs(_G) do
                if type(name) == "string" and type(v) == "table" then
                    Add(v, name)
                    if IsFrame(v) then
                        for k, c in pairs(v) do if type(k) == "string" and type(c) == "table" then Add(c, name .. "." .. k) end end
                    end
                end
            end
        end
    end
    Talents.uis = #list > 0 and list or nil
    return list
end
-- das sichtbare Fenster, das einen Knopf fuer diesen Knoten hat
function Talents.FindTalentUI(nodeID)
    local first
    for _, ui in ipairs(Talents.FindTalentUIs()) do
        local okV, vis = pcall(function() return ui:IsVisible() end)
        if okV and vis then
            first = first or ui
            if not nodeID then return ui end
            local ok, btn = pcall(ui.GetTalentButtonByNodeID, ui, nodeID)
            if ok and type(btn) == "table" then return ui, btn end
        end
    end
    return first
end
local function Visible(f)
    local ok, on = pcall(function() return f:IsVisible() end)
    return ok and on == true
end
-- Rahmen aus vier Kanten, Kind des Talent-Knopfs (wandert mit Verschieben/Zoomen, verschwindet mit dem Fenster)
function Talents:MarkFrame(btn)
    local m = self.mark
    if not m then
        m = CreateFrame("Frame", nil, btn)
        m.edges = {}
        local c = Talents.MARK_COLOR
        for i = 1, 4 do
            local e = m:CreateTexture(nil, "OVERLAY", nil, 7)
            e:SetColorTexture(c[1], c[2], c[3], 1)
            m.edges[i] = e
        end
        local E = 3
        m.edges[1]:SetPoint("TOPLEFT", m, "TOPLEFT", 0, 0) m.edges[1]:SetPoint("TOPRIGHT", m, "TOPRIGHT", 0, 0) m.edges[1]:SetHeight(E)
        m.edges[2]:SetPoint("BOTTOMLEFT", m, "BOTTOMLEFT", 0, 0) m.edges[2]:SetPoint("BOTTOMRIGHT", m, "BOTTOMRIGHT", 0, 0) m.edges[2]:SetHeight(E)
        m.edges[3]:SetPoint("TOPLEFT", m, "TOPLEFT", 0, 0) m.edges[3]:SetPoint("BOTTOMLEFT", m, "BOTTOMLEFT", 0, 0) m.edges[3]:SetWidth(E)
        m.edges[4]:SetPoint("TOPRIGHT", m, "TOPRIGHT", 0, 0) m.edges[4]:SetPoint("BOTTOMRIGHT", m, "BOTTOMRIGHT", 0, 0) m.edges[4]:SetWidth(E)
        local t = 0
        m:SetScript("OnUpdate", function(frame, elapsed)
            t = t + (elapsed or 0)
            frame:SetAlpha(.55 + .45 * math.abs(math.sin(t * 3)))
        end)
        self.mark = m
    end
    if m:GetParent() ~= btn then m:SetParent(btn) end
    m:ClearAllPoints()
    m:SetPoint("TOPLEFT", btn, "TOPLEFT", -4, 4)
    m:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 4, -4)
    if m.SetFrameLevel and btn.GetFrameLevel then m:SetFrameLevel((btn:GetFrameLevel() or 1) + 10) end
    m:Show()
    return m
end
function Talents:HideMark()
    self.markButton, self.markText, self.markUI, self.markNode = nil, nil, nil, nil
    if self.mark then self.mark:Hide() end
end
-- Tooltip-Zeile am markierten Talent (Knoepfe werden wiederverwendet: nur am gerade markierten)
function Talents:HookTooltip(btn)
    self.hooked = self.hooked or {}
    if self.hooked[btn] or type(btn.HookScript) ~= "function" then return end
    self.hooked[btn] = true
    pcall(btn.HookScript, btn, "OnEnter", function(b)
        if Talents.markButton ~= b or not Talents.markText then return end
        local tip = rawget(_G, "GameTooltip")
        if not (tip and tip.IsShown and tip:IsShown()) then return end
        local c = Talents.MARK_COLOR
        tip:AddLine(Talents.markText, c[1], c[2], c[3])
        tip:Show()
    end)
end
function Talents:Mark()
    if ONE.FeatureOn and not ONE:FeatureOn("classes.talentMark") then return self:HideMark() end
    -- beim Oeffnen jedes Talentfensters neu markieren
    self.uiHooked = self.uiHooked or {}
    for _, f in ipairs(self.FindTalentUIs()) do
        if not self.uiHooked[f] and type(f.HookScript) == "function" then
            self.uiHooked[f] = true
            pcall(f.HookScript, f, "OnShow", function() Talents:Mark() end)
        end
    end
    if self.uis then self:Watch() end
    local ok, p, step, t = pcall(self.Next, self)
    if not (ok and p and step and t and t.node and (p.free or 0) > 0) then return self:HideMark() end
    local ui, btn = self.FindTalentUI(t.node)
    if not (ui and Visible(ui) and type(btn) == "table" and btn.GetFrameLevel) then return self:HideMark() end
    self:MarkFrame(btn)
    self.markButton, self.markUI, self.markNode = btn, ui, t.node
    self.markText = T("Guild Trip: als Nächstes (Rang %d/%d)", (t.ranks or 0) + 1, step[2])
    self:HookTooltip(btn)
    return btn
end

-- Spieltest 06.12.2026 („hier leuchtet nichts blau“): Das Talentfenster baut seine Knoepfe erst NACH dem Oeffnen auf
-- (und verteilt sie beim Neuaufbau neu) – ein einmaliger Versuch beim Oeffnen fand keinen Knopf. Darum: solange ein
-- Talentfenster offen ist, alle 0,5 s nachsehen (nur dann; bei geschlossenem Fenster nur ein IsVisible je Baum).
Talents.WATCH_EVERY = .5
Talents.WATCH_FULL = 2
function Talents:Watch()
    if self.watch then return self.watch end
    local w = CreateFrame("Frame")
    local acc = 0
    w:SetScript("OnUpdate", function(_, elapsed)
        acc = acc + (elapsed or 0)
        if acc < Talents.WATCH_EVERY then return end
        acc = 0
        local open = false
        for _, ui in ipairs(Talents.uis or {}) do if Visible(ui) then open = true break end end
        if open then
            -- Rahmen sitzt schon an einem sichtbaren Knopf: nur alle WATCH_FULL s neu rechnen (spart das Lesen
            -- von Plan und Figur zweimal pro Sekunde); sonst sofort weitersuchen (Knoepfe entstehen erst spaeter)
            local now = GetTime and GetTime() or 0
            -- (Knoepfe werden beim Neuaufbau getauscht/wiederverwendet: der Knoten muss noch zu genau diesem Knopf gehoeren)
            local placed = false
            local b, u = Talents.markButton, Talents.markUI
            if b and u and Talents.mark and Talents.mark:IsShown() and Visible(b) then
                local ok, cur = pcall(u.GetTalentButtonByNodeID, u, Talents.markNode)
                placed = ok and cur == b
            end
            if not placed or now - (Talents.fullAt or 0) >= Talents.WATCH_FULL then
                Talents.fullAt = now
                pcall(Talents.Mark, Talents)
            end
        elseif Talents.mark and Talents.mark:IsShown() then
            Talents:HideMark()
        end
    end)
    self.watch = w
    return w
end
-- Oeffnen ueber Taste N / Menue-Knopf: kurz danach suchen und markieren (auch wenn das Fenster noch nie gefunden wurde)
function Talents:HookOpeners()
    local function Soon()
        local function M()
            -- gemerkte Baeume ohne sichtbaren (z. B. nur Berufe-Baum gefunden): neu suchen
            if Talents.uis and not Talents.FindTalentUI() then Talents.uis, Talents.searchedAt = nil, nil end
            pcall(Talents.Mark, Talents)
        end
        if C_Timer and C_Timer.After then C_Timer.After(.3, M) C_Timer.After(1, M) else M() end
    end
    local hook = rawget(_G, "hooksecurefunc")
    if type(hook) == "function" then
        for _, name in ipairs({"ToggleTalentFrame", "ToggleClassTalentFrame", "ToggleClassTalentOrSpecFrame", "TalentFrame_LoadUI"}) do
            if type(rawget(_G, name)) == "function" then pcall(hook, name, Soon) end
        end
    end
    local micro = rawget(_G, "TalentMicroButton")
    if type(micro) == "table" and type(micro.HookScript) == "function" then pcall(micro.HookScript, micro, "OnClick", Soon) end
end

function Talents:Initialize()
    pcall(self.HookOpeners, self)
    local f = CreateFrame("Frame")
    for _, ev in ipairs({"ADDON_LOADED", "PLAYER_LEVEL_UP", "PLAYER_ENTERING_WORLD", "TRAIT_CONFIG_UPDATED", "PLAYER_TALENT_UPDATE",
        "CHARACTER_POINTS_CHANGED", "PLAYER_REGEN_ENABLED", "TRAIT_TREE_CURRENCY_INFO_UPDATED"}) do
        pcall(f.RegisterEvent, f, ev)
    end
    pcall(f.RegisterEvent, f, "TRAIT_NODE_CHANGED")
    local pending = false
    f:SetScript("OnEvent", function(_, event, a1, a2)
        -- Probe: welche Rueckmeldungen kommen nach dem Setzen? (fuer spaetere Fehlersuche)
        local probe = Store().talentProbe
        if type(probe) == "table" and type(probe.events) == "table" and #probe.events < 20 then
            probe.events[#probe.events + 1] = event
        end
        -- uebernommen (auch ueber das Talentfenster von WoW) oder neu geladen: nichts mehr offen
        if event == "TRAIT_CONFIG_UPDATED" or (event == "PLAYER_ENTERING_WORLD" and (a1 or a2)) then self.pending = nil end
        -- Talentfenster geladen / Punkt im Fenster vorgemerkt: Markierung gleich nachziehen
        if event == "ADDON_LOADED" then
            if type(a1) == "string" and (a1:find("Talent", 1, true) or a1:find("PlayerSpells", 1, true)) then
                local function M() pcall(Talents.Mark, Talents) end
                if C_Timer and C_Timer.After then C_Timer.After(.2, M) else M() end
            end
            return
        end
        if event == "TRAIT_NODE_CHANGED" then
            if self.mark and self.mark:IsShown() or self.uis then
                local function M() classes.Player:Invalidate() pcall(Talents.Mark, Talents) end
                if C_Timer and C_Timer.After then C_Timer.After(.1, M) else M() end
            end
            return
        end
        if event == "PLAYER_REGEN_ENABLED" and not self.waiting then return end
        if pending then return end
        pending = true
        local function Go() pending = false Talents:Check() pcall(Talents.Mark, Talents) end
        if C_Timer and C_Timer.After then C_Timer.After(1, Go) else Go() end
    end)
    self.frame = f
end
