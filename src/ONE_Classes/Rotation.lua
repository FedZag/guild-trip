local _, classes = ...
local ONE = _G.ProjectONE
-- Uebersetzung (ONE.T); ohne Sprachmodul bleibt der deutsche Text.
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end

-- Ablauf-Leiste (Nutzer 06.12.2026: „eine Skillvorschau über den Leisten, frei verschiebbar, mit der kompletten
-- Rotation“): kleine Symbolreihe mit dem Kampfablauf der eigenen Ausrichtung – passend zu Stufe, Situation
-- (Leveln/Dungeon/Raid) und beim Druiden zur Gestalt. Jeder Schritt = Symbol + Taste + kurzes Stichwort,
-- reine Text-Schritte („mehrere: Entrinnen“) stehen in einer Zeile darunter.
--  * Nur Anzeige (keine Blizzard-Knoepfe) – darf darum auch im Kampf sichtbar sein und verschoben werden.
--  * Liest im Kampf KEINE Werte (Forever sperrt viele davon); eine Live-Anzeige „jetzt/als Naechstes“ folgt
--    nur, wenn die Probe /trip kampfcheck zeigt, dass Energie/Kombopunkte lesbar sind.
--  * Standard AUS (Optionen › Klasse › Leisten oder Rechtsklick auf die Leiste).
local Rot = {size = 30, gap = 6, minLabel = 70}
classes.Rotation = Rot

local function Store()
    ONE.db.classGuide = type(ONE.db.classGuide) == "table" and ONE.db.classGuide or {}
    return ONE.db.classGuide
end
local function Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b = pcall(fn, ...)
    if ok then return a, b end
end
local function IsSecret(v)
    if type(issecretvalue) ~= "function" then return false end
    local ok, secret = pcall(issecretvalue, v)
    return ok and secret == true
end
local function InCombat() return type(InCombatLockdown) == "function" and InCombatLockdown() end

function Rot:Enabled() return Store().rotationBar == true end
function Rot:SetEnabled(on)
    Store().rotationBar = on and true or false
    self:Update()
end
function Rot:CombatOnly() return Store().rotationCombatOnly == true end
function Rot:Locked() return Store().rotationLocked == true end

-- Druide: Gestalt-Leiste (Katze = Leiste 7, Baer = Leiste 9 – Bonusleiste 1 bzw. 3)
function Rot.FormBar()
    local offset = Call(rawget(_G, "GetBonusBarOffset"))
    if type(offset) ~= "number" or IsSecret(offset) or offset <= 0 then return nil end
    return 6 + offset
end

-- Kurzes Stichwort: „(ab 12)“ u. ae. weg – der Schritt erscheint ohnehin erst, wenn der Zauber gelernt ist
local function Short(label)
    label = (label or ""):gsub("%s*%(ab %d+%)", ""):gsub("%s*%(from %d+%)", "")
    return (label:gsub("^%s+", ""):gsub("[%s,]+$", ""))
end

-- Reines Modell (ohne Fenster, testbar):
-- {title, before, steps = {{entries = {plan-Eintrag…}, keys = {n…}, label, text}}, notes = {Text…}}
function Rot.Model(p, def, formBar)
    if not (p and def) then return nil end
    local Data = classes.Data
    local build = Data:Build(def, p.spec, p.situation, p.level)
    if not build then return nil end
    local plan = classes.Bars:Plan(p, build)
    local barNo, flow, title = 1, build.flow, def.specs and def.specs[p.spec] or ""
    local form
    for _, fb in ipairs(formBar and build.forms or {}) do if fb.bar == formBar then form = fb end end
    local text
    if form then
        barNo, title = form.bar, form.title
        text = T(form.flow or "")
    else
        text = flow and T(flow) or ""
        if Data.RemapFlow then text = Data.RemapFlow(text, build.slotMap, build.slotFixed) end
    end
    local byPos, maxPos = {}, 0
    for _, e in ipairs(plan) do
        if e.bar == barNo and not e.race then
            byPos[e.pos] = e
            if e.pos > maxPos then maxPos = e.pos end
        end
    end
    local model = {title = T(title), steps = {}, notes = {}, situation = p.situation}
    local function Has(list, v) for _, x in ipairs(list) do if x == v then return true end end return false end
    local function Fallback(e)
        for _, id in ipairs(e.ids or {}) do
            local alt = Data.weaponFallback and Data.weaponFallback[id]
            for _, other in pairs(alt and byPos or {}) do
                if Has(other.ids or {}, alt) and other.known and not other.blocked then return other end
            end
        end
        return nil
    end
    local head, rest = text:match("^([^·]-)%s*·%s*(.*)$")
    if head and (head:find("^Vorher:") or head:find("^Before:")) then model.before, text = head, rest end
    -- Stufen-Text beginnt mit „Stufe 10–19 – vorher: …“: die Ueberschrift ist fuer die Leiste unnoetig
    text = text:gsub("^Stufe%s*%d+%s*–%s*%d+%s*–%s*", ""):gsub("^Level%s*%d+%s*–%s*%d+%s*–%s*", "")
    for token in (text .. " · "):gmatch("(.-)%s*·%s*") do
        token = token:gsub("%s*%(ab %d+%)", ""):gsub("%s*%(from %d+%)", "")
        if token ~= "" then
            local pos, label = classes.Page.ParseStep(token, maxPos)
            if #pos == 0 then
                -- „ab 8: 2 bei vollem Mana“, „Mana knapp: 4, sobald …“, „nah: 3, zurückgehen“: Bedingung, dann Platz
                local cond, n, tail = token:match("^(.-):%s*(%d%d?)%f[%D]%s*,?%s*(.*)$")
                if cond and not cond:find("^[Vv]orher$") and not cond:find("^[Bb]efore$") and tonumber(n) <= maxPos then
                    pos = {tonumber(n)}
                    label = (cond:find("^ab %d+$") or cond:find("^from %d+$")) and tail or cond
                end
            end
            local entries, keys = {}, {}
            for _, n in ipairs(pos) do
                local e = byPos[n]
                -- falsche Waffe (z. B. kein Dolch fuer Verstuemmeln): Ersatz von Leiste 1, sonst weglassen
                if e and e.known and e.blocked then e = Fallback(e) end
                if e and e.known and not e.blocked and not Has(keys, e.pos) then entries[#entries + 1] = e keys[#keys + 1] = e.pos end
            end
            if #entries > 0 then
                model.steps[#model.steps + 1] = {entries = entries, keys = keys, label = Short(label), text = token}
            elseif #pos == 0 then
                -- „vorher: 1 zum Anschleichen“ (erster Schritt eines Stufen-Texts) ist ein echter Schritt
                local lead, inner = token:match("^([Vv]orher:)%s*(.*)$")
                if not lead then lead, inner = token:match("^([Bb]efore:)%s*(.*)$") end
                local p2, l2 = {}, nil
                if inner then
                    p2, l2 = classes.Page.ParseStep(inner, maxPos)
                    -- „vorher: direkt angreifen oder 1“: Platz am Ende
                    local pre, n = inner:match("^(.-)%s*,?%s+(%d%d?)$")
                    if #p2 == 0 and pre and tonumber(n) <= maxPos then
                        p2 = {tonumber(n)}
                        l2 = pre:gsub("%s+oder$", ""):gsub("%s+or$", "")
                        l2 = (pre:find("oder$") and "oder " or pre:find(" or$") and "or " or "") .. l2
                    end
                end
                local e2, k2 = {}, {}
                for _, n in ipairs(p2) do
                    local e = byPos[n]
                    if e and e.known then e2[#e2 + 1] = e k2[#k2 + 1] = n end
                end
                if #e2 > 0 then
                    model.steps[#model.steps + 1] = {entries = e2, keys = k2, label = Short(l2), text = token}
                elseif not inner then
                    model.notes[#model.notes + 1] = Short(token)
                elseif Short(inner) ~= "" then
                    model.notes[#model.notes + 1] = Short(token)
                end
            end
            -- Schritte mit Platznummer, deren Zauber (noch) nicht gelernt ist, fallen weg
        end
    end
    return model
end

-- ===== Aussehen / Optionen am Fenster =====
Rot.LOOK = {
    id = "rotation", title = "Ablauf-Leiste: Aussehen", key = "rotationLook",
    store = function() return Store() end,
    defaultBg = "glassLight",
    roles = {{key = "head", label = "Überschrift", default = {1, .82, 0}},
        {key = "text", label = "Stichworte", default = {1, 1, 1}},
        {key = "note", label = "Hinweise", default = {.8, .8, .8}}},
    scale = {get = function() return Store().rotationScale or 1 end,
        set = function(v) Store().rotationScale = v Rot:ApplyLook() end, step = .05},
    onChange = function() Rot:ApplyLook() end,
}
function Rot:ApplyLook()
    local f, WL = self.frame, ONE.WindowLook
    if not f then return end
    if f.SetScale then f:SetScale(Store().rotationScale or 1) end
    if not WL then return end
    WL.ApplyBg(self.LOOK, f.bg)
    if f.title.SetTextColor then f.title:SetTextColor(WL.Color(self.LOOK, "head")) end
    if f.notes.SetTextColor then f.notes:SetTextColor(WL.Color(self.LOOK, "note")) end
    for _, b in ipairs(f.blocks) do if b.label.SetTextColor then b.label:SetTextColor(WL.Color(self.LOOK, "text")) end end
end

local function SavePos(f)
    f:StopMovingOrSizing()
    local x, y = f:GetLeft(), f:GetBottom()
    if type(x) == "number" and type(y) == "number" then Store().rotationPos = {x = x, y = y} end
end

function Rot:Menu()
    return {
        {text = "Nur im Kampf zeigen", checked = function() return Rot:CombatOnly() end,
            func = function() Store().rotationCombatOnly = not Rot:CombatOnly() Rot:Visibility() end},
        {text = "Position sperren", checked = function() return Rot:Locked() end,
            func = function() Store().rotationLocked = not Rot:Locked() end},
        {text = "Ablauf-Leiste ausblenden", func = function() Rot:SetEnabled(false) end},
    }
end

local function StartDrag(f) if not Rot:Locked() then f:StartMoving() end end

-- Ein Schritt: 1–2 Symbole mit Tastennummer, darunter das Stichwort
local function NewIcon(block, f)
    local b = CreateFrame("Button", nil, block)
    b:SetSize(Rot.size, Rot.size)
    b.tex = b:CreateTexture(nil, "ARTWORK")
    b.tex:SetAllPoints(b)
    if b.tex.SetTexCoord then b.tex:SetTexCoord(.07, .93, .07, .93) end
    b.border = b:CreateTexture(nil, "BORDER")
    b.border:SetPoint("TOPLEFT", b, "TOPLEFT", -1, 1)
    b.border:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 1, -1)
    if b.border.SetColorTexture then b.border:SetColorTexture(0, 0, 0, .8) end
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints(b)
    if hl.SetTexture then hl:SetTexture("Interface\\Buttons\\ButtonHilight-Square") end
    if hl.SetBlendMode then hl:SetBlendMode("ADD") end
    b.key = b:CreateFontString(nil, "OVERLAY", "GTFont_NumberFontNormalSmall")
    b.key:SetPoint("TOPLEFT", b, "TOPLEFT", 2, -2)
    if b.RegisterForDrag then b:RegisterForDrag("LeftButton") end
    b:SetScript("OnDragStart", function() StartDrag(f) end)
    b:SetScript("OnDragStop", function() SavePos(f) end)
    b:SetScript("OnMouseUp", function(_, button)
        if button == "RightButton" and Rot.attach and ONE.WindowLook then ONE.WindowLook:ContextMenu(Rot.attach) end
    end)
    b:SetScript("OnEnter", function(self)
        if not GameTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        if not (self.spellID and pcall(GameTooltip.SetSpellByID, GameTooltip, self.spellID)) then GameTooltip:SetText(self.name or "?") end
        if self.step and GameTooltip.AddLine then GameTooltip:AddLine(T("Ablauf: %s", self.step), 1, .82, 0, true) end
        if GameTooltip.AddLine then GameTooltip:AddLine(T("Ziehen: verschieben · Rechtsklick: Einstellungen"), .7, .7, .7) end
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    return b
end

local function NewBlock(f)
    local block = CreateFrame("Frame", nil, f)
    block.icons = {}
    block.label = block:CreateFontString(nil, "OVERLAY", "GTFont_GameFontHighlightSmall")
    block.label:SetJustifyH("CENTER")
    if block.label.SetJustifyV then block.label:SetJustifyV("TOP") end
    if block.label.SetMaxLines then block.label:SetMaxLines(2) end
    if block.label.SetWordWrap then block.label:SetWordWrap(true) end
    block.arrow = f:CreateFontString(nil, "OVERLAY", "GTFont_GameFontNormal")
    block.arrow:SetText("›")
    return block
end

function Rot:Frame()
    if self.frame then return self.frame end
    local f = CreateFrame("Frame", "GuildTripRotationBar", UIParent)
    f:SetSize(200, 60)
    local pos = Store().rotationPos
    if pos then f:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", pos.x, pos.y)
    else f:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, 150) end
    if f.SetMovable then f:SetMovable(true) end
    if f.SetClampedToScreen then f:SetClampedToScreen(true) end
    if f.EnableMouse then f:EnableMouse(true) end
    if f.RegisterForDrag then f:RegisterForDrag("LeftButton") end
    f:SetScript("OnDragStart", StartDrag)
    f:SetScript("OnDragStop", SavePos)
    f.bg = f:CreateTexture(nil, "BACKGROUND")
    f.bg:SetAllPoints(f)
    f.title = f:CreateFontString(nil, "OVERLAY", "GTFont_GameFontNormalSmall")
    f.title:SetPoint("TOPLEFT", f, "TOPLEFT", 6, -4)
    f.notes = f:CreateFontString(nil, "OVERLAY", "GTFont_GameFontHighlightSmall")
    f.notes:SetJustifyH("LEFT")
    if f.notes.SetWordWrap then f.notes:SetWordWrap(true) end
    f.blocks = {}
    -- Zahnrad (nur beim Drueberfahren) + Rechtsklick-Menue mit eigenen Schaltern
    local gear = CreateFrame("Button", nil, f)
    gear:SetSize(14, 14)
    gear:SetPoint("LEFT", f.title, "RIGHT", 4, 0)
    local gi = gear:CreateTexture(nil, "OVERLAY")
    gi:SetAllPoints()
    gi:SetTexture("Interface\\Buttons\\UI-OptionsButton")
    gear:SetScript("OnClick", function() if ONE.WindowLook then ONE.WindowLook:Toggle(Rot.LOOK, f) end end)
    f.gear = gear
    if ONE.WindowLook and ONE.WindowLook.Attach then
        self.attach = ONE.WindowLook:Attach(f, gear, {def = Rot.LOOK, label = f.title, frameClick = true, title = "Ablauf-Leiste",
            menu = function() return Rot:Menu() end, category = "classes", settings = {"classes.rotation", "classes.buffs"}})
    end
    self.frame = f
    return f
end

-- Sichtbarkeit: eingeschaltet, Klasse bekannt, ggf. nur im Kampf
function Rot:Visibility()
    local f = self.frame
    if not f then return end
    local show = self:Enabled() and self.model ~= nil and (#self.model.steps > 0 or #self.model.notes > 0)
    if show and self:CombatOnly() and not (self.inCombat or InCombat()) then show = false end
    if show then f:Show() else f:Hide() end
end

function Rot:Render(model)
    local f = self:Frame()
    local size, gap = self.size, self.gap
    local situation = classes.Data.situationNames and classes.Data.situationNames[model.situation or "solo"]
    f.title:SetText(T("Ablauf · %s", model.title) .. (situation and model.situation and model.situation ~= "solo"
        and (" · " .. T(situation)) or ""))
    local x, top = 8, -20
    local labelH = 24
    for i, step in ipairs(model.steps) do
        local block = f.blocks[i] or NewBlock(f)
        f.blocks[i] = block
        local iconsW = #step.entries * size + (#step.entries - 1) * 2
        local w = math.max(iconsW, self.minLabel)
        if i > 1 then
            block.arrow:ClearAllPoints()
            block.arrow:SetPoint("CENTER", f, "TOPLEFT", x + 2, top - size / 2)
            block.arrow:Show()
            x = x + 12
        else
            block.arrow:Hide()
        end
        block:ClearAllPoints()
        block:SetPoint("TOPLEFT", f, "TOPLEFT", x, top)
        block:SetSize(w, size + labelH)
        for j, e in ipairs(step.entries) do
            local icon = block.icons[j] or NewIcon(block, f)
            block.icons[j] = icon
            icon:ClearAllPoints()
            icon:SetPoint("TOPLEFT", block, "TOPLEFT", (w - iconsW) / 2 + (j - 1) * (size + 2), 0)
            icon.tex:SetTexture(e.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
            icon.key:SetText(tostring(step.keys[j] or ""))
            icon.spellID, icon.name, icon.step = e.spellID, e.name, step.text
            icon:Show()
        end
        for j = #step.entries + 1, #block.icons do block.icons[j]:Hide() end
        block.label:ClearAllPoints()
        block.label:SetPoint("TOP", block, "TOP", 0, -(size + 3))
        block.label:SetWidth(w + 4)
        block.label:SetText(step.label or "")
        block:Show()
        x = x + w + gap
    end
    for i = #model.steps + 1, #f.blocks do f.blocks[i]:Hide() f.blocks[i].arrow:Hide() end
    local width = math.max(x + 2, #model.steps > 0 and 180 or 300)
    local height = #model.steps > 0 and (-top + size + labelH) or -top
    if #model.notes > 0 then
        f.notes:ClearAllPoints()
        f.notes:SetPoint("TOPLEFT", f, "TOPLEFT", 8, -height)
        f.notes:SetWidth(width - 16)
        -- ohne Symbol-Schritte (Heiler in Dungeon/Raid: Ablauf nur als Text) je Hinweis eine Zeile
        f.notes:SetText(table.concat(model.notes, #model.steps > 0 and "  ·  " or "\n"))
        f.notes:Show()
        local h = f.notes.GetStringHeight and f.notes:GetStringHeight()
        height = height + ((type(h) == "number" and h > 0) and h or 12) + 4
    else
        f.notes:Hide()
    end
    f:SetSize(width, height + 4)
    self:ApplyLook()
end

-- Neu aufbauen (Daten lesen nur ausserhalb des Kampfes – im Kampf bleibt der zuletzt gebaute Ablauf stehen,
-- nur Gestaltwechsel des Druiden baut sofort um: die Gestalt-Leiste ist dann eine andere)
function Rot:Update(force)
    if not self:Enabled() then
        if self.frame then self.frame:Hide() end
        return
    end
    if InCombat() and not force then self.dirty = true self:Visibility() return end
    self.dirty = false
    local p = classes.Player:Read(Store().spec)
    local def = classes.Data.classes[p.classFile or ""]
    local model = def and Rot.Model(p, def, Rot.FormBar())
    self.model = model
    if model and (#model.steps > 0 or #model.notes > 0) then self:Render(model) else self:Frame() end
    self:Visibility()
    return model
end

function Rot:Initialize()
    local events = CreateFrame("Frame")
    for _, ev in ipairs({"PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED", "SPELLS_CHANGED",
        "PLAYER_LEVEL_UP", "UPDATE_BONUS_ACTIONBAR", "UPDATE_SHAPESHIFT_FORM", "ZONE_CHANGED_NEW_AREA",
        "GROUP_ROSTER_UPDATE", "TRAIT_CONFIG_UPDATED", "CHARACTER_POINTS_CHANGED", "PLAYER_TALENT_UPDATE",
        -- Waffe gewechselt: Dolch-Faehigkeiten (Meucheln, Hinterhalt) kommen dazu oder fallen weg
        "PLAYER_EQUIPMENT_CHANGED"}) do
        pcall(events.RegisterEvent, events, ev)
    end
    local pending = false
    events:SetScript("OnEvent", function(_, event)
        if event == "PLAYER_REGEN_DISABLED" then Rot.inCombat = true Rot:Visibility() return end
        if event == "PLAYER_REGEN_ENABLED" then Rot.inCombat = false end
        if event == "UPDATE_BONUS_ACTIONBAR" or event == "UPDATE_SHAPESHIFT_FORM" then
            -- Gestalt gewechselt: sofort (auch im Kampf – reine Anzeige, Daten aus dem Zwischenspeicher)
            if Rot:Enabled() then pcall(Rot.Update, Rot, true) end
            return
        end
        if pending then return end
        pending = true
        local function Go() pending = false Rot:Update() end
        if C_Timer and C_Timer.After then C_Timer.After(.4, Go) else Go() end
    end)
    self.events = events
end
