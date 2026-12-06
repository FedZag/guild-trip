-- Guild Trip: Fenster „Fertigkeiten“ (06.12.2026).
-- SPIELTEST 06.12.2026: Forever kennt GetNumSkillLines/GetSkillLineInfo NICHT (moderner Client, belegt auch
-- durch die Entwickler-Probe CraftDiag) und verraet keine Waffen-Fertigkeiten. Darum zeigt das Fenster nur die
-- Berufe aus GetProfessions/GetProfessionInfo (Hauptberufe, Kochkunst, Angeln, Erste Hilfe). Der alte Weg
-- ueber die Fertigkeitenliste bleibt als Rueckfall fuer Clients, die ihn haben. Keine grauen Waffen-Kacheln mehr.
-- Nutzer: „im Chat wird dir angezeigt, dass du Streitkolben, Stäbe etc. levelst“ -> Waffen (und Verteidigung)
-- aus den Chat-Meldungen „Eure Fertigkeit in X hat sich auf N erhöht.“ (CHAT_MSG_SKILL, Vorlage SKILL_RANK_UP)
-- mitschreiben (ONE.db.skillsSeen[Figur][Name] = Wert). Hoechstwert Waffe/Verteidigung = 5 x Stufe.
-- Alle Fertigkeiten der Figur als Kacheln auf einen Blick, in drei Gruppen: Berufe (dazu Kochkunst, Erste Hilfe,
-- Angeln), Waffen (dazu Verteidigung) und Klasse & Sonstiges (z. B. Schlossknacken). Sprachen, Ruestungen und
-- Fertigkeiten mit Hoechstwert 1 (z. B. Reiten 1/1) bleiben weg.
-- Je Kachel: Symbol, Name, „145 / 150“ und ein duenner Balken.
--   * gold = Beruf fast an der Grenze seiner Stufe (75/150/225) -> „Beim Lehrer erhöhen“
--   * gruen = ganz voll (300/300 bzw. Waffe bei 5 x Stufe -> „voll“)
--   * kurzes Aufleuchten, wenn ein Wert steigt (SKILL_LINES_CHANGED / CHAT_MSG_SKILL, Vergleich mit dem letzten Stand)
--   * graue Kacheln: Waffen, die die Klasse lernen kann, aber noch nicht kann (nur mit ONE_Classes)
-- Klick: Beruf -> Berufe › Fehlt dir (ONE_Crafting), Waffe -> Klasse › Bewaffnung, graue Waffe -> Navi zum
-- Waffenmeister (ONE_Classes/ONE_Nav). Fehlt ein Modul, passiert beim Klick nichts.
-- Oeffnen: /trip skills (/trip fertigkeiten) und Minimap-Rechtsklick › Fertigkeiten. ESC schliesst.
-- Wahlweise als Randleiste (Symbole + Tooltip, frei verschiebbar, Standard links) – siehe „Randleiste“ unten.
-- Werte koennen im Kampf „geheim“ sein: dann bleibt der letzte Stand stehen, nach dem Kampf wird neu gelesen.
-- Nur Spiel-Funktionen lesen (GetNumSkillLines/GetSkillLineInfo) – keine Blizzard-Fenster anfassen.
local _, ONE = ...
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end

local S = {COLS = 3, TW = 118, TH = 58, GAP = 6, PAD = 12, TOP = 38, BOTTOM = 34, BAR = 26, MAXVIEW = 470,
    FLASH = 1.2, KEEP = 4, MAX_LINES = 100}
S.INNER = S.COLS * S.TW + (S.COLS - 1) * S.GAP
S.W = S.PAD + S.INNER + S.BAR + S.PAD
ONE.Skills = S

local function G(name) return rawget(_G, name) end
local function Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local r = {pcall(fn, ...)}
    if r[1] then return unpack(r, 2, math.max(2, table.maxn(r))) end return nil
end
-- geheime Werte (im Kampf) erkennen – nie vergleichen oder rechnen
local function Secret(v)
    local check = G("issecretvalue")
    if type(check) ~= "function" then return false end
    local ok, s = pcall(check, v)
    return not ok or s == true
end
local function Now() return tonumber(Call(G("GetTime"))) or 0 end
local ICON = "Interface\\Icons\\"

-- ===== Daten: Namen, Symbole, Gruppen =====
S.GROUPS = {{key = "prof", title = "Berufe"}, {key = "weapon", title = "Waffen & Verteidigung"}, {key = "other", title = "Klasse & Sonstiges"}}

-- Berufe (Spielnamen deutsch und englisch) -> Symbol; second = Nebenberuf
S.PROF = {
    ["Alchemie"] = "Trade_Alchemy", ["Alchemy"] = "Trade_Alchemy",
    ["Schmiedekunst"] = "Trade_BlackSmithing", ["Blacksmithing"] = "Trade_BlackSmithing",
    ["Verzauberkunst"] = "Trade_Engraving", ["Enchanting"] = "Trade_Engraving",
    ["Ingenieurskunst"] = "Trade_Engineering", ["Engineering"] = "Trade_Engineering",
    ["Kräuterkunde"] = "Trade_Herbalism", ["Herbalism"] = "Trade_Herbalism",
    ["Lederverarbeitung"] = "Trade_LeatherWorking", ["Leatherworking"] = "Trade_LeatherWorking",
    ["Bergbau"] = "Trade_Mining", ["Mining"] = "Trade_Mining",
    ["Kürschnerei"] = "INV_Misc_Pelt_Wolf_01", ["Skinning"] = "INV_Misc_Pelt_Wolf_01",
    ["Schneiderei"] = "Trade_Tailoring", ["Tailoring"] = "Trade_Tailoring",
    ["Kochkunst"] = "INV_Misc_Food_15", ["Cooking"] = "INV_Misc_Food_15",
    ["Erste Hilfe"] = "Spell_Holy_SealOfSacrifice", ["First Aid"] = "Spell_Holy_SealOfSacrifice",
    ["Angeln"] = "Trade_Fishing", ["Fishing"] = "Trade_Fishing",
}
S.SECOND = {["Kochkunst"] = true, ["Cooking"] = true, ["Erste Hilfe"] = true, ["First Aid"] = true,
    ["Angeln"] = true, ["Fishing"] = true}
-- Waffen-Fertigkeiten (Classic-Namen deutsch und englisch) -> Schluessel wie in ONE_Classes/Weapons.lua
S.WEAPON = {
    ["Äxte"] = "axe1", ["Einhandäxte"] = "axe1", ["Axes"] = "axe1", ["One-Handed Axes"] = "axe1",
    ["Zweihandäxte"] = "axe2", ["Two-Handed Axes"] = "axe2",
    ["Streitkolben"] = "mace1", ["Einhandstreitkolben"] = "mace1", ["Maces"] = "mace1", ["One-Handed Maces"] = "mace1",
    ["Zweihandstreitkolben"] = "mace2", ["Two-Handed Maces"] = "mace2",
    ["Schwerter"] = "sword1", ["Einhandschwerter"] = "sword1", ["Swords"] = "sword1", ["One-Handed Swords"] = "sword1",
    ["Zweihandschwerter"] = "sword2", ["Two-Handed Swords"] = "sword2",
    ["Stangenwaffen"] = "polearm", ["Polearms"] = "polearm",
    ["Stäbe"] = "staff", ["Staves"] = "staff",
    ["Dolche"] = "dagger", ["Daggers"] = "dagger",
    ["Faustwaffen"] = "fist", ["Fist Weapons"] = "fist",
    ["Bogen"] = "bow", ["Bögen"] = "bow", ["Bows"] = "bow",
    ["Armbrüste"] = "crossbow", ["Crossbows"] = "crossbow",
    ["Schusswaffen"] = "gun", ["Feuerwaffen"] = "gun", ["Guns"] = "gun",
    ["Wurfwaffen"] = "thrown", ["Thrown"] = "thrown",
    ["Zauberstäbe"] = "wand", ["Wands"] = "wand",
    ["Verteidigung"] = "defense", ["Defense"] = "defense",
    ["Unbewaffnet"] = "unarmed", ["Unarmed"] = "unarmed",
}
S.WEAPON_ICON = {
    axe1 = "INV_Axe_01", axe2 = "INV_Axe_09", mace1 = "INV_Mace_01", mace2 = "INV_Hammer_16",
    sword1 = "INV_Sword_04", sword2 = "INV_Sword_06", polearm = "INV_Spear_06", staff = "INV_Staff_08",
    dagger = "INV_Weapon_ShortBlade_01", fist = "INV_Gauntlets_04", bow = "INV_Weapon_Bow_05",
    crossbow = "INV_Weapon_Crossbow_01", gun = "INV_Weapon_Rifle_01", thrown = "INV_ThrowingKnife_02",
    wand = "INV_Wand_01", defense = "Ability_Defend", unarmed = "Ability_GolemThunderClap",
}
S.OTHER_ICON = {["Schlossknacken"] = "Spell_Nature_MoonKey", ["Schlösserknacken"] = "Spell_Nature_MoonKey",
    ["Lockpicking"] = "Spell_Nature_MoonKey"}
S.DEFAULT_ICON = "INV_Misc_QuestionMark"
-- Berufsstufen, an denen ein Lehrer (bzw. Buch/Quest) die Grenze anhebt
S.PROF_CAPS = {[75] = true, [150] = true, [225] = true}

-- Gruppe einer Zeile (nil = weglassen). header = Ueberschrift, unter der die Zeile im Spiel steht.
function S.Classify(header, name, maxRank)
    if type(name) ~= "string" or type(maxRank) ~= "number" or maxRank <= 1 then return nil end
    local h = type(header) == "string" and header:lower() or ""
    if name:match("^Sprache") or name:match("^Language") or h:find("sprache", 1, true) or h:find("language", 1, true) then
        return nil
    end
    if h:find("rüstung", 1, true) or h:find("armor", 1, true) then return nil end
    if S.PROF[name] then return "prof" end
    if S.WEAPON[name] then return "weapon" end
    if name:match("[Rr]eiten") or name:match("[Rr]iding") then return "other" end
    if h:find("beruf", 1, true) or h:find("profession", 1, true) or h:find("sekund", 1, true) or h:find("secondary", 1, true) then
        return "prof"
    end
    if h:find("waffe", 1, true) or h:find("weapon", 1, true) then return "weapon" end
    return "other"
end

function S.Icon(group, name)
    if group == "prof" and S.PROF[name] then return ICON .. S.PROF[name] end
    local key = S.WEAPON[name]
    if key and S.WEAPON_ICON[key] then return ICON .. S.WEAPON_ICON[key] end
    if S.OTHER_ICON[name] then return ICON .. S.OTHER_ICON[name] end
    return ICON .. S.DEFAULT_ICON
end

function S.Level()
    local lvl = Call(G("UnitLevel"), "player")
    lvl = (not Secret(lvl) and type(lvl) == "number") and lvl or 0
    return math.max(lvl, tonumber(S.levelSeen) or 0)
end

-- Zustand einer Kachel: state = "normal" | "trainer" | "max" | "missing", hint = kurzer Text oder nil
function S.State(row, level)
    if row.missing then return "missing", T("Beim Waffenmeister") end
    local rank, max = row.rank, row.max
    if row.group == "prof" then
        if max >= 300 and rank >= max then return "max", T("Gemeistert") end
        if S.PROF_CAPS[max] and rank >= max - 5 then return "trainer", T("Beim Lehrer erhöhen") end
    elseif row.group == "weapon" then
        if level and level > 0 and rank >= max and max == 5 * level then return "max", T("voll") end
    else
        if max >= 300 and rank >= max then return "max", T("Gemeistert") end
    end
    return "normal", nil
end

-- ===== Lesen =====
-- Liefert rows = {{name, rank, max, mod, group}} in Spiel-Reihenfolge, collapsed = eine Gruppe ist im
-- Spiel eingeklappt (ihre Zeilen fehlen dann). nil, "api" ohne Spiel-Funktion; nil, "secret" bei geheimen Werten.
-- Berufe (Forever): GetProfessions liefert Indizes (Haupt 1, Haupt 2, Archaeologie, Angeln, Kochen, Erste Hilfe)
function S:ReadProfessions()
    local listFn, infoFn = G("GetProfessions"), G("GetProfessionInfo")
    if type(listFn) ~= "function" or type(infoFn) ~= "function" then return nil end
    local list = {pcall(listFn)}
    if not list[1] then return nil end
    local rows = {}
    for i = 2, math.max(2, table.maxn(list)) do
        local index = list[i]
        if Secret(index) then return nil, "secret" end
        if type(index) == "number" then
            local name, icon, rank, max, _, _, _, mod = Call(infoFn, index)
            if Secret(name) or Secret(rank) or Secret(max) then return nil, "secret" end
            if type(name) == "string" and type(rank) == "number" and type(max) == "number" and max > 0 then
                mod = (not Secret(mod) and type(mod) == "number") and mod or 0
                rows[#rows + 1] = {name = name, rank = rank, max = max, mod = mod, group = "prof",
                    icon = (not Secret(icon) and (type(icon) == "number" or type(icon) == "string")) and icon or nil}
            end
        end
    end
    return rows, false
end

-- ===== Waffen aus Chat-Meldungen =====
-- Vorlage („Eure Fertigkeit in %s hat sich auf %d erhöht.“) -> Lua-Muster mit zwei Fangstellen
function S.Pattern(fmt)
    if type(fmt) ~= "string" or fmt == "" then return nil end
    local p = fmt:gsub("%%%d%$", "%%")                      -- %1$s -> %s
    p = p:gsub("([%(%)%.%+%-%*%?%[%]%^%$])", "%%%1")         -- Lua-Sonderzeichen schuetzen
    p = p:gsub("%%s", "(.+)"):gsub("%%d", "(%%d+)")
    return "^" .. p .. "$"
end
S.RANK_UP = {"Eure Fertigkeit in %s hat sich auf %d erhöht.", "Your skill in %s has increased to %d."}
function S.ParseRankUp(msg)
    if type(msg) ~= "string" or Secret(msg) then return nil end
    local list = {}
    local g = G("SKILL_RANK_UP")
    if type(g) == "string" then list[1] = g end
    for _, f in ipairs(S.RANK_UP) do list[#list + 1] = f end
    for _, fmt in ipairs(list) do
        local pat = S.Pattern(fmt)
        local name, rank
        if pat then name, rank = msg:match(pat) end
        if name and tonumber(rank) then return name, tonumber(rank) end
    end
end
function S.CharKey()
    local name, realm = Call(G("UnitFullName"), "player")
    name = name or Call(G("UnitName"), "player") or "?"
    if Secret(name) or Secret(realm) then return "?" end
    return (realm and realm ~= "") and (name .. "-" .. realm) or name
end
function S:Seen()
    if not ONE.db then self.seenTmp = self.seenTmp or {} return self.seenTmp end
    ONE.db.skillsSeen = type(ONE.db.skillsSeen) == "table" and ONE.db.skillsSeen or {}
    local key = S.CharKey()
    ONE.db.skillsSeen[key] = type(ONE.db.skillsSeen[key]) == "table" and ONE.db.skillsSeen[key] or {}
    return ONE.db.skillsSeen[key]
end
-- Chat-Meldung merken (Berufe nicht: die liefert GetProfessions genauer)
function S:OnRankUp(msg)
    local name, rank = S.ParseRankUp(msg)
    if not name or S.PROF[name] then return false end
    local seen = self:Seen()
    if (seen[name] or 0) < rank then seen[name] = rank end
    return true
end
function S:SeenRows(have)
    local rows, level, byKey = {}, S.Level(), {}
    for name, rank in pairs(self:Seen()) do
        if not (have and have[name]) and type(rank) == "number" then
            local key = S.WEAPON[name]
            local weapon = key ~= nil
            local max = (weapon and level > 0) and math.max(rank, 5 * level) or 0
            local row = {name = name, rank = rank, max = max, mod = 0, group = weapon and "weapon" or "other",
                key = key, fromChat = true}
            -- dieselbe Waffe unter zwei Namen (Äxte/Einhandäxte, Spielsprache gewechselt): nur einmal, hoechster Wert
            local old = key and byKey[key]
            if not old then
                rows[#rows + 1] = row
                if key then byKey[key] = row end
            elseif rank > old.rank then
                for k, v in pairs(row) do old[k] = v end
            end
        end
    end
    table.sort(rows, function(a, b) return a.name < b.name end)
    return rows
end

function S:Read()
    local profRows, profInfo = self:ReadProfessions()
    if profInfo == "secret" then return nil, "secret" end
    if profRows then
        local have = {}
        for _, r in ipairs(profRows) do have[r.name] = true end
        for _, r in ipairs(self:SeenRows(have)) do profRows[#profRows + 1] = r end
        return profRows, false
    end
    local numFn, infoFn = G("GetNumSkillLines"), G("GetSkillLineInfo")
    if type(numFn) ~= "function" or type(infoFn) ~= "function" then return nil, "api" end
    local n = Call(numFn)
    if Secret(n) then return nil, "secret" end
    if type(n) ~= "number" then return nil, "api" end
    local rows, header, collapsed = {}, nil, false
    for i = 1, math.min(n, self.MAX_LINES) do
        local name, isHeader, isExpanded, rank, _, mod, max = Call(infoFn, i)
        if Secret(name) or Secret(isHeader) or Secret(rank) or Secret(max) then return nil, "secret" end
        if isHeader then
            header = name
            if isExpanded == false then collapsed = true end
        elseif type(name) == "string" and type(rank) == "number" and type(max) == "number" then
            local group = S.Classify(header, name, max)
            if group then
                mod = (not Secret(mod) and type(mod) == "number") and mod or 0
                rows[#rows + 1] = {name = name, rank = rank, max = max, mod = mod, group = group, key = S.WEAPON[name]}
            end
        end
    end
    return rows, collapsed
end

-- Vergleich mit dem letzten Stand: gestiegene (und neu gelernte) Fertigkeiten leuchten kurz auf.
-- Beim allerersten Lesen leuchtet nichts.
S.flash = {}
function S:Track(rows)
    local first = self.last == nil
    self.last = self.last or {}
    local now = Now()
    for _, r in ipairs(rows) do
        local old = self.last[r.name]
        if not first and (old == nil or r.rank > old) then self.flash[r.name] = now end
        self.last[r.name] = r.rank
    end
end

-- neu lesen; false, wenn es gerade nicht geht (dann bleibt der letzte Stand)
function S:Update()
    local rows, info = self:Read()
    if not rows then
        self.blocked = info -- "api" oder "secret"
        return false
    end
    self.blocked = nil
    self:Track(rows)
    self.rows, self.collapsed = rows, info == true
    return true
end

-- ===== Einstellungen =====
function S:Store()
    if not ONE.db then self.tmp = self.tmp or {} return self.tmp end
    ONE.db.skillsWindow = type(ONE.db.skillsWindow) == "table" and ONE.db.skillsWindow or {}
    return ONE.db.skillsWindow
end
function S:ShowMissing() return self:Store().showMissing ~= false end

-- Waffen, die die Klasse lernen kann, aber noch nicht kann (graue Kacheln; nur mit ONE_Classes)
function S:Missing(rows)
    -- seit dem Spieltest 06.12.2026 aus: Forever verraet nicht, welche Waffen man kann
    if not self.WEAPONS then return {} end
    local Wp = ONE.Weapons
    if not (self:ShowMissing() and type(Wp) == "table" and type(Wp.byClass) == "table" and type(Wp.byKey) == "table") then
        return {}
    end
    local _, classFile = Call(G("UnitClass"), "player")
    if Secret(classFile) or type(classFile) ~= "string" then return {} end
    local have = {}
    for _, r in ipairs(rows or {}) do if r.key then have[r.key] = true end end
    local out = {}
    for _, key in ipairs(Wp.byClass[classFile] or {}) do
        local w = Wp.byKey[key]
        local known = w and type(Wp.Known) == "function" and Wp.Known(w)
        if w and not have[key] and known ~= true then
            out[#out + 1] = {name = T(w.name), key = key, group = "weapon", missing = true, rank = 0, max = 0, mod = 0}
        end
    end
    return out
end

-- Was das Fenster zeigt: Gruppen mit Kacheln, Summe, Hinweise
function S:Model()
    local rows = self.rows or {}
    local level = S.Level()
    local now = Now()
    local by = {}
    for _, g in ipairs(S.GROUPS) do by[g.key] = {} end
    local total = 0
    local function Add(r)
        local tile = {name = r.name, rank = r.rank, max = r.max, mod = r.mod or 0, group = r.group, key = r.key,
            missing = r.missing, second = S.SECOND[r.name] or nil, fromChat = r.fromChat}
        -- bekannte Berufe mit eigenem Symbol: das Spiel lieferte fuer Bergbau ein waffenartiges Bild (Spielbild
        -- 06.12.2026: „die Waffe ist Bergbau“); Spiel-Symbol nur fuer unbekannte Namen
        tile.icon = r.missing and (ICON .. (S.WEAPON_ICON[r.key] or S.DEFAULT_ICON))
            or (r.group == "prof" and S.PROF[r.name] and S.Icon("prof", r.name)) or r.icon or S.Icon(r.group, r.name)
        tile.state, tile.hint = S.State(tile, level)
        local t = self.flash[r.name]
        tile.flash = (not r.missing and t and now - t <= self.KEEP) and true or false
        if not r.missing then total = total + r.rank end
        local list = by[r.group] or by.other
        list[#list + 1] = tile
    end
    for _, r in ipairs(rows) do Add(r) end
    for _, r in ipairs(self:Missing(rows)) do Add(r) end
    local groups, count = {}, 0
    for _, g in ipairs(S.GROUPS) do
        if #by[g.key] > 0 then
            groups[#groups + 1] = {key = g.key, title = T(g.title), tiles = by[g.key]}
            count = count + #by[g.key]
        end
    end
    return {groups = groups, total = total, count = count, collapsed = self.collapsed, level = level,
        empty = count == 0, blocked = self.rows == nil and self.blocked or nil}
end

-- ===== Klick und Tooltip =====
local function UI() return ONE.UI end
function S:OpenProfession(tile)
    local crafting = ONE.ns and ONE.ns.crafting
    local ui = UI()
    if not (crafting and crafting.Recipes and ui and ui.tabs and ui.tabs.crafting and ui.Navigate) then return false end
    local store = Call(crafting.Recipes.Store, crafting.Recipes)
    if type(store) == "table" then
        store.view = "missing"
        -- Auswahl auf diesen Beruf, falls er in der Liste „Fehlt dir“ steht
        local Fd = crafting.Finder
        local mine = Fd and Call(Fd.MyProfessions, Fd)
        local match
        for _, p in ipairs(type(mine) == "table" and mine or {}) do if p.prof == tile.name then match = p.prof end end
        store.missFilter = match
    end
    return ui:Navigate("crafting") and true or false
end
function S:OpenWeapons()
    local ui = UI()
    if not (ui and ui.tabs and ui.tabs.classes and ui.Navigate and ONE.db) then return false end
    ONE.db.classGuide = type(ONE.db.classGuide) == "table" and ONE.db.classGuide or {}
    ONE.db.classGuide.view = "weapons"
    return ui:Navigate("classes") and true or false
end
-- Lehrer-Zeile einer grauen Waffe (Weapons:Rows kennt den naechsten Waffenmeister)
function S:TrainerRow(tile)
    local Wp = ONE.Weapons
    if not (Wp and Wp.Rows) then return nil end
    local _, classFile = Call(G("UnitClass"), "player")
    if Secret(classFile) then return nil end
    local rows = Call(Wp.Rows, Wp, classFile)
    for _, r in ipairs(type(rows) == "table" and rows or {}) do if r.key == tile.key then return r end end
end
function S:Click(tile)
    if not tile then return false end
    if tile.group == "prof" then return self:OpenProfession(tile) end
    if tile.group == "weapon" then
        if tile.missing then
            local Wp, row = ONE.Weapons, self:TrainerRow(tile)
            if row and Wp and Wp.Navi and Wp.Navi(row) then return true end
        end
        return self:OpenWeapons()
    end
    return false
end
-- Was ein Klick tut (fuer den Tooltip); nil = nichts
function S:ClickText(tile)
    local ui = UI()
    local tabs = ui and ui.tabs or {}
    if tile.group == "prof" and ONE.ns and ONE.ns.crafting and tabs.crafting then return T("Klick: Berufe › Fehlt dir") end
    if tile.group == "weapon" then
        if tile.missing then
            local row = self:TrainerRow(tile)
            if row and row.trainer and ONE.modules and ONE.modules.nav then return T("Klick: Navi zum Waffenmeister") end
        end
        if tabs.classes then return T("Klick: Klasse › Bewaffnung") end
    end
end

-- Tooltip-Zeilen: {{text, r, g, b}}
function S:TooltipLines(tile, level)
    level = level or S.Level()
    local lines = {}
    local function Add(text, r, g, b) lines[#lines + 1] = {text, r or 1, g or 1, b or 1} end
    if tile.fromChat then Add(T("Stand der letzten Meldung im Chat („Eure Fertigkeit in … hat sich erhöht“)."), .7, .7, .7) end
    if tile.missing then
        Add(T("Noch nicht gelernt."), .7, .7, .7)
        Add(T("Ein Waffenmeister bringt dir diese Waffe bei."))
        local Wp, row = ONE.Weapons, self:TrainerRow(tile)
        if row and Wp and Wp.TrainerText then
            local ok, text = pcall(Wp.TrainerText, row)
            if ok and type(text) == "string" then Add(text, .85, .93, 1) end
        end
    else
        if tile.max > 0 then Add(T("Fertigkeit: %d / %d", tile.rank, tile.max)) else Add(T("Fertigkeit: %d", tile.rank)) end
        if tile.mod and tile.mod ~= 0 then Add(T("Bonus (Volk oder Ausrüstung): %s", (tile.mod > 0 and "+" or "") .. tile.mod), .25, .9, .35) end
        if tile.group == "prof" then
            if tile.state == "max" then
                Add(T("Höchste Stufe erreicht."), .25, .9, .35)
            elseif tile.state == "trainer" then
                Add(T("Fast an der Grenze dieser Stufe. Lerne beim Lehrer die nächste – dann geht es bis %d.", tile.max + 75), 1, .82, 0)
                if tile.second and tile.max >= 150 then
                    Add(T("Kochkunst, Erste Hilfe und Angeln: höhere Stufen gibt es teils per Buch oder Quest."), .8, .8, .8)
                end
            else
                Add(T("Steigt beim Herstellen oder Sammeln. Grenze dieser Stufe: %d.", tile.max), .8, .8, .8)
            end
        elseif tile.group == "weapon" then
            if tile.state == "max" then
                if level >= 60 then Add(T("Höchste Stufe erreicht."), .25, .9, .35)
                else Add(T("Voll für deine Stufe. Mit der nächsten Stufe geht es bis %d.", 5 * (level + 1)), .25, .9, .35) end
            elseif tile.key == "defense" then
                Add(T("Steigt, wenn Gegner dich angreifen. Grenze: 5 Punkte je Stufe."), .8, .8, .8)
            else
                Add(T("Steigt, wenn du mit dieser Waffe kämpfst. Grenze: 5 Punkte je Stufe."), .8, .8, .8)
            end
        elseif tile.state == "max" then
            Add(T("Höchste Stufe erreicht."), .25, .9, .35)
        end
    end
    local click = self:ClickText(tile)
    if click then Add(click, .6, .8, 1) end
    return lines
end

-- ===== Aussehen (Zahnrad nur beim Drueberfahren, Rechtsklick-Menue – Regel fuer alle Zusatzfenster) =====
S.LOOK = {
    id = "skills", title = "Fertigkeiten: Aussehen", key = "look",
    store = function() return S:Store() end,
    defaultBg = "glass",
    roles = {{key = "head", label = "Überschriften", default = {1, .82, 0}}, {key = "text", label = "Text", default = {.92, .92, .92}}},
    scale = {get = function() return tonumber(S:Store().scale) or 1 end, set = function(v)
        S:Store().scale = math.max(.8, math.min(1.4, math.floor(v * 20 + .5) / 20))
        local f, new = S.frame, S:Store().scale
        if f and f.SetScale then
            -- Fenster bleibt an derselben Bildschirmstelle (Versatz gilt in Fenster-Einheiten, sonst wandert es)
            local old = tonumber(f.GetScale and f:GetScale()) or 1
            local x, y = f.GetLeft and f:GetLeft(), f.GetTop and f:GetTop()
            f:SetScale(new)
            if type(x) == "number" and type(y) == "number" and f.ClearAllPoints and new > 0 then
                x, y = x * old / new, y * old / new
                f:ClearAllPoints()
                f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x, y)
                S:Store().pos = {math.floor(x + .5), math.floor(y + .5)}
            end
        end
        if S.rail and S.rail.SetScale then S.rail:SetScale(S:Store().scale) S:PlaceRail() end
    end, step = .05},
    onChange = function() S:Render() S:RenderRail() end,
}

-- ===== Fenster =====
local function Label(parent, font, width, justify)
    local fs = parent:CreateFontString(nil, "OVERLAY", font)
    if fs.SetJustifyH then fs:SetJustifyH(justify or "LEFT") end
    if width then fs:SetWidth(width) end
    return fs
end

local function SavePos(f)
    local x, y = f.GetLeft and f:GetLeft(), f.GetTop and f:GetTop()
    if type(x) == "number" and type(y) == "number" then S:Store().pos = {math.floor(x + .5), math.floor(y + .5)} end
end

function S:Frame()
    if self.frame then return self.frame end
    local f = CreateFrame("Frame", "GuildTripSkills", UIParent)
    f:SetSize(self.W, 200)
    local pos = self:Store().pos
    if type(pos) == "table" and type(pos[1]) == "number" and type(pos[2]) == "number" then
        f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", pos[1], pos[2])
    else
        f:SetPoint("TOP", UIParent, "TOP", 0, -160)
    end
    if f.SetScale then f:SetScale(tonumber(self:Store().scale) or 1) end
    if f.SetFrameStrata then f:SetFrameStrata("DIALOG") end
    if f.SetToplevel then f:SetToplevel(true) end
    if f.SetClampedToScreen then f:SetClampedToScreen(true) end
    if f.SetMovable then f:SetMovable(true) end
    if f.EnableMouse then f:EnableMouse(true) end
    if f.RegisterForDrag then f:RegisterForDrag("LeftButton") end
    f:SetScript("OnDragStart", function(w) w:StartMoving() end)
    f:SetScript("OnDragStop", function(w) w:StopMovingOrSizing() SavePos(w) end)
    f.bg = f:CreateTexture(nil, "BACKGROUND")
    f.bg:SetAllPoints(f)
    f.bg:SetColorTexture(.10, .13, .19, .72)
    f.edges = {}
    for i, side in ipairs({{"TOPLEFT", "TOPRIGHT"}, {"BOTTOMLEFT", "BOTTOMRIGHT"}}) do
        local e = f:CreateTexture(nil, "BORDER")
        e:SetPoint(side[1], f, side[1], 0, 0)
        e:SetPoint(side[2], f, side[2], 0, 0)
        e:SetHeight(i == 1 and 1 or 2)
        f.edges[i] = e
    end
    f.title = Label(f, "GTFont_GameFontNormalLarge", 220)
    f.title:SetPoint("TOPLEFT", f, "TOPLEFT", self.PAD, -11)
    f.title:SetText(T("Fertigkeiten"))
    if ONE.Widgets and ONE.Widgets.CloseButton then
        ONE.Widgets:CloseButton(f, "TOPRIGHT", -4, -4, function() f:Hide() end)
    end
    -- Kacheln: eine Seite zum Scrollen (bei vielen Waffen, z. B. Krieger)
    local ok, scroll = pcall(CreateFrame, "ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
    if not ok or not scroll then scroll = CreateFrame("ScrollFrame", nil, f) end
    scroll:SetPoint("TOPLEFT", f, "TOPLEFT", self.PAD, -self.TOP)
    scroll:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -(self.PAD + self.BAR), self.BOTTOM)
    local child = CreateFrame("Frame", nil, scroll)
    child:SetSize(self.INNER, 10)
    if scroll.SetScrollChild then scroll:SetScrollChild(child) end
    f.scroll, f.child = scroll, child
    f.tiles, f.heads, f.rules = {}, {}, {}
    f.note = Label(child, "GTFont_GameFontHighlightSmall", self.INNER)
    if f.note.SetWordWrap then f.note:SetWordWrap(true) end
    -- Fuss: Summe aller gezeigten Werte
    f.total = Label(f, "GTFont_GameFontNormal", 220)
    f.total:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", self.PAD, 11)
    -- Zahnrad links neben dem Schliessen-Kreuz
    local gear = CreateFrame("Button", nil, f)
    gear:SetSize(16, 16)
    gear:SetPoint("TOPRIGHT", f, "TOPRIGHT", -36, -11)
    local gi = gear:CreateTexture(nil, "OVERLAY")
    gi:SetAllPoints(gear)
    gi:SetTexture("Interface\\Buttons\\UI-OptionsButton")
    gear:SetScript("OnClick", function() if ONE.WindowLook then ONE.WindowLook:Toggle(S.LOOK, f) end end)
    f.gear = gear
    if ONE.WindowLook and ONE.WindowLook.Attach then
        self.attach = ONE.WindowLook:Attach(f, gear, {def = S.LOOK, frameClick = true, label = f.title, title = "Fertigkeiten",
            menu = function() return S:MenuItems() end})
    end
    if UISpecialFrames then table.insert(UISpecialFrames, "GuildTripSkills") end -- ESC schliesst
    f:Hide()
    self.frame = f
    return f
end

-- Aufleuchten: gelbe Flaeche ueber der Kachel blendet in FLASH Sekunden aus
local function StopFlash(t)
    if not (t.glow and t.glowStart) then return end
    t.glowStart = nil
    t.glow:SetAlpha(0)
    t.glow:Hide()
    t:SetScript("OnUpdate", nil)
end
local function Flash(t)
    if not t.glow then return end
    t.glowStart = Now()
    t.glow:SetAlpha(.55)
    t.glow:Show()
    t:SetScript("OnUpdate", function(w)
        local p = (Now() - (w.glowStart or 0)) / S.FLASH
        if p >= 1 then
            w.glow:SetAlpha(0)
            w.glow:Hide()
            w:SetScript("OnUpdate", nil)
        else
            w.glow:SetAlpha(.55 * (1 - p))
        end
    end)
end
S.FlashTile = Flash

local COLORS = {
    normal = {bar = {.30, .60, .95}, value = {.92, .92, .92}},
    trainer = {bar = {1, .82, 0}, value = {1, .82, 0}, hint = {1, .82, 0}},
    max = {bar = {.25, .85, .35}, value = {.25, .9, .35}, hint = {.25, .9, .35}},
    missing = {bar = {.4, .4, .4}, value = {.55, .55, .55}, hint = {.55, .55, .55}},
}
S.COLORS = COLORS

function S:NewTile(parent)
    local TW, TH = self.TW, self.TH
    local t = CreateFrame("Button", nil, parent)
    t:SetSize(TW, TH)
    t.bg = t:CreateTexture(nil, "BACKGROUND")
    t.bg:SetAllPoints(t)
    t.edge = t:CreateTexture(nil, "BORDER")
    t.edge:SetPoint("TOPLEFT", t, "TOPLEFT", 0, 0)
    t.edge:SetPoint("TOPRIGHT", t, "TOPRIGHT", 0, 0)
    t.edge:SetHeight(1)
    t.edge:SetColorTexture(1, 1, 1, .12)
    t.icon = t:CreateTexture(nil, "ARTWORK")
    t.icon:SetSize(26, 26)
    t.icon:SetPoint("TOPLEFT", t, "TOPLEFT", 6, -6)
    if t.icon.SetTexCoord then t.icon:SetTexCoord(.08, .92, .08, .92) end
    t.name = Label(t, "GTFont_GameFontHighlightSmall", TW - 44)
    t.name:SetPoint("TOPLEFT", t, "TOPLEFT", 38, -6)
    if ONE.Fit and ONE.Fit.Line then ONE.Fit:Line(t.name, false) end -- einzeilig, notfalls enger; voller Name im Kachel-Tooltip
    t.value = Label(t, "GTFont_GameFontNormal", TW - 44)
    t.value:SetPoint("TOPLEFT", t, "TOPLEFT", 38, -21)
    if ONE.Fit and ONE.Fit.Line then ONE.Fit:Line(t.value, false) end -- einzeilig (Spieltest: „nicht gelernt“ brach um und lag ueber dem Hinweis)
    t.hint = Label(t, "GTFont_GameFontHighlightSmall", TW - 12)
    t.hint:SetPoint("TOPLEFT", t, "TOPLEFT", 6, -37)
    if ONE.Fit and ONE.Fit.Line then ONE.Fit:Line(t.hint, false) end -- einzeilig, notfalls enger; voller Name im Kachel-Tooltip
    t.barBg = t:CreateTexture(nil, "ARTWORK")
    t.barBg:SetPoint("BOTTOMLEFT", t, "BOTTOMLEFT", 6, 5)
    t.barBg:SetSize(TW - 12, 3)
    t.barBg:SetColorTexture(0, 0, 0, .55)
    t.bar = t:CreateTexture(nil, "OVERLAY")
    t.bar:SetPoint("BOTTOMLEFT", t, "BOTTOMLEFT", 6, 5)
    t.bar:SetSize(TW - 12, 3)
    t.glow = t:CreateTexture(nil, "OVERLAY", nil, 7)
    t.glow:SetAllPoints(t)
    t.glow:SetColorTexture(1, .82, 0, 1)
    if t.glow.SetBlendMode then t.glow:SetBlendMode("ADD") end
    t.glow:SetAlpha(0)
    t.glow:Hide()
    if t.RegisterForClicks then t:RegisterForClicks("LeftButtonUp", "RightButtonUp") end
    if t.RegisterForDrag then t:RegisterForDrag("LeftButton") end
    -- Ziehen an einer Kachel verschiebt das ganze Fenster
    t:SetScript("OnDragStart", function() if S.frame then S.frame:StartMoving() end end)
    t:SetScript("OnDragStop", function() if S.frame then S.frame:StopMovingOrSizing() SavePos(S.frame) end end)
    t:SetScript("OnClick", function(w, button)
        if button == "RightButton" then
            if S.attach and ONE.WindowLook and ONE.WindowLook.ContextMenu then ONE.WindowLook:ContextMenu(S.attach) end
            return
        end
        S:Click(w.tile)
    end)
    t:SetScript("OnEnter", function(w)
        if not (GameTooltip and w.tile) then return end
        GameTooltip:SetOwner(w, "ANCHOR_RIGHT")
        GameTooltip:AddLine(w.tile.name, 1, .82, 0)
        for _, l in ipairs(S:TooltipLines(w.tile)) do GameTooltip:AddLine(l[1], l[2], l[3], l[4], true) end
        GameTooltip:Show()
    end)
    t:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    return t
end

function S:FillTile(t, tile)
    t.tile = tile
    local c = COLORS[tile.state] or COLORS.normal
    t.icon:SetTexture(tile.icon)
    if t.icon.SetDesaturated then t.icon:SetDesaturated(tile.missing and true or false) end
    if t.icon.SetVertexColor then
        if tile.missing then t.icon:SetVertexColor(.6, .6, .6) else t.icon:SetVertexColor(1, 1, 1) end
    end
    t.bg:SetColorTexture(.05, .08, .13, tile.missing and .45 or .85)
    t.name:SetText(tile.name)
    local tr, tg, tb = .92, .92, .92
    if ONE.WindowLook and ONE.WindowLook.Color then tr, tg, tb = ONE.WindowLook.Color(S.LOOK, "text") end
    if tile.missing then t.name:SetTextColor(.55, .55, .55) else t.name:SetTextColor(tr, tg, tb) end
    if tile.missing then
        t.value:SetText(T("nicht gelernt"))
    else
        t.value:SetText(tile.max > 0 and ("%d / %d"):format(tile.rank, tile.max) or tostring(tile.rank))
    end
    t.value:SetTextColor(c.value[1], c.value[2], c.value[3])
    t.hint:SetText(tile.hint or "")
    if c.hint then t.hint:SetTextColor(c.hint[1], c.hint[2], c.hint[3]) end
    local w = self.TW - 12
    if tile.missing or tile.max <= 0 then
        t.bar:Hide()
    else
        t.bar:SetWidth(math.max(1, math.floor(w * math.min(1, tile.rank / tile.max) + .5)))
        t.bar:SetColorTexture(c.bar[1], c.bar[2], c.bar[3], 1)
        t.bar:Show()
    end
    if tile.flash then
        Flash(t)
        self.flash[tile.name] = nil -- einmal zeigen
    else
        StopFlash(t) -- wiederverwendetes Feld: altes Aufleuchten nicht auf die neue Fertigkeit tragen
    end
end

function S:Render()
    local f = self.frame
    if not f then return nil end
    local WL = ONE.WindowLook
    if WL and WL.ApplyBg then pcall(WL.ApplyBg, S.LOOK, f.bg, f.edges) end
    local hr, hg, hb = 1, .82, 0
    if WL and WL.Color then hr, hg, hb = WL.Color(S.LOOK, "head") end
    if f.title.SetTextColor then f.title:SetTextColor(hr, hg, hb) end
    local m = self:Model()
    self.model = m
    local y, usedT, usedH = 0, 0, 0
    for _, g in ipairs(m.groups) do
        usedH = usedH + 1
        local h = f.heads[usedH]
        if not h then
            h = Label(f.child, "GTFont_GameFontNormal", self.INNER)
            f.heads[usedH] = h
            local rule = f.child:CreateTexture(nil, "ARTWORK")
            rule:SetHeight(1)
            f.rules[usedH] = rule
        end
        if y > 0 then y = y + 6 end
        h:ClearAllPoints()
        h:SetPoint("TOPLEFT", f.child, "TOPLEFT", 0, -y)
        h:SetText(g.title)
        h:SetTextColor(hr, hg, hb)
        h:Show()
        local rule = f.rules[usedH]
        rule:ClearAllPoints()
        rule:SetPoint("TOPLEFT", f.child, "TOPLEFT", 0, -(y + 17))
        rule:SetWidth(self.INNER)
        rule:SetColorTexture(hr, hg, hb, .3)
        rule:Show()
        y = y + 22
        for i, tile in ipairs(g.tiles) do
            usedT = usedT + 1
            local t = f.tiles[usedT]
            if not t then t = self:NewTile(f.child) f.tiles[usedT] = t end
            local col, row = (i - 1) % self.COLS, math.floor((i - 1) / self.COLS)
            t:ClearAllPoints()
            t:SetPoint("TOPLEFT", f.child, "TOPLEFT", col * (self.TW + self.GAP), -(y + row * (self.TH + self.GAP)))
            self:FillTile(t, tile)
            t:Show()
        end
        y = y + math.ceil(#g.tiles / self.COLS) * (self.TH + self.GAP) - self.GAP
    end
    for i = usedT + 1, #f.tiles do f.tiles[i]:Hide() f.tiles[i].tile = nil end
    for i = usedH + 1, #f.heads do f.heads[i]:Hide() f.rules[i]:Hide() end
    -- Hinweise unter den Kacheln (leer, eingeklappt, im Kampf)
    local note
    if m.empty then
        note = m.blocked == "secret" and T("Im Kampf zeigt das Spiel keine Werte – gleich nach dem Kampf geht es weiter.")
            or T("Keine Fertigkeiten gefunden – das Spiel liefert gerade keine Liste.")
    elseif m.collapsed then
        note = T("Einige Gruppen sind im Fertigkeiten-Fenster von WoW eingeklappt – ihre Werte fehlen hier.")
    end
    if note then
        if y > 0 then y = y + 8 end
        f.note:ClearAllPoints()
        f.note:SetPoint("TOPLEFT", f.child, "TOPLEFT", 0, -y)
        f.note:SetText(note)
        f.note:SetTextColor(.62, .62, .62)
        f.note:Show()
        local nh = f.note.GetStringHeight and f.note:GetStringHeight()
        y = y + ((type(nh) == "number" and nh > 14) and math.ceil(nh) or 28)
    else
        f.note:Hide()
    end
    y = math.max(y, 10)
    f.child:SetHeight(y)
    local view = math.min(y, self.MAXVIEW)
    f:SetHeight(self.TOP + view + self.BOTTOM)
    if ONE.Kit and ONE.Kit.ShowScrollBar then ONE.Kit.ShowScrollBar(f.scroll, y > view + 1) end
    f.total:SetText(T("Gesamt: %d", m.total))
    f.total:SetTextColor(hr, hg, hb)
    return y
end

function S:IsShown() return self.frame and self.frame.IsShown and self.frame:IsShown() and true or false end

function S:Open()
    if not CreateFrame then return nil end
    self:Update()
    local f = self:Frame()
    f:Show()
    self:Render()
    return f
end

-- ===== Randleiste (Nutzer 06.12.2026: „als Randleiste darstellen mit Symbolen und Mouseover“, „Standard links“,
-- „wie die andere Randleiste frei platzierbar“) =====
-- Anzeige = Store().mode: "window" (Standard) oder "rail". Die Leiste zeigt je Fertigkeit ein Symbol mit kleinem
-- Wert und duennem Balken; Rand gold = beim Lehrer erhoehen, gruen = voll; Aufleuchten beim Anstieg; Tooltip wie
-- im Fenster. Ziehen verschiebt sie frei; nah an einem Rand rastet sie ein (links/rechts senkrecht, oben/unten
-- waagerecht, in einer Ecke bleibt sie, wie sie ist). Standard: linker Rand, neben der Chat-Leiste, falls die dort steht.
S.RAIL = {RADIUS = 10, ICON = 28, CELL = 33, STEP_V = 38, STEP_H = 34, GROUP = 8, PAD = 5, HANDLE = 0, NUM = 9, SNAP = 60, EDGE = 2, TOP = 150}

function S:Mode() return self:Store().mode == "rail" and "rail" or "window" end
function S:RailShown() return self.rail and self.rail.IsShown and self.rail:IsShown() and true or false end

-- Rahmen-Massstab gegenueber UIParent (Ankerabstaende sind in Rahmen-Einheiten)
local function Scale(f)
    local a = f and f.GetEffectiveScale and f:GetEffectiveScale()
    local u = UIParent and UIParent.GetEffectiveScale and UIParent:GetEffectiveScale()
    if type(a) == "number" and type(u) == "number" and a > 0 and u > 0 then return a / u end
    return 1
end

-- Nach dem Loslassen (Bildschirm-Einheiten): Anker {Punkt, Punkt, x, y} und waagerecht ja/nein.
-- Verankert wird an der naechsten Ecke, damit die Leiste vom Rand weg waechst.
function S.RailSnap(l, b, w, h, W, H, horiz)
    local R = S.RAIL
    local d = {left = l, right = W - (l + w), top = H - (b + h), bottom = b}
    local near = {}
    for k, v in pairs(d) do near[k] = v <= R.SNAP end
    local side = near.left or near.right
    local edge = near.top or near.bottom
    if side and not edge then horiz = false elseif edge and not side then horiz = true end
    local xs = (l + w / 2 > W / 2) and "RIGHT" or "LEFT"
    local ys = (b + h / 2 < H / 2) and "BOTTOM" or "TOP"
    local x = xs == "LEFT" and (near.left and R.EDGE or l) or (near.right and -R.EDGE or (l + w) - W)
    local y = ys == "TOP" and (near.top and -R.EDGE or (b + h) - H) or (near.bottom and R.EDGE or b)
    return {ys .. xs, ys .. xs, math.floor(x + .5), math.floor(y + .5)}, horiz and true or false
end

function S:PlaceRail()
    local f = self.rail
    if not (f and UIParent) then return end
    local p, k = self:Store().railPoint, Scale(f)
    f:ClearAllPoints()
    if type(p) == "table" and type(p[1]) == "string" and type(p[2]) == "string" and tonumber(p[3]) and tonumber(p[4]) then
        f:SetPoint(p[1], UIParent, p[2], p[3] / k, p[4] / k)
        return
    end
    -- Standard: linker Rand, oben; steht dort die Chat-Leiste, dann gleich rechts daneben
    local x = self.RAIL.EDGE
    local chatRail = G("GuildTripChatRail")
    if chatRail and chatRail.IsShown and chatRail:IsShown() and chatRail.GetRight then
        local r = chatRail:GetRight()
        if type(r) == "number" and r * Scale(chatRail) < 120 then x = r * Scale(chatRail) + 4 end
    end
    f:SetPoint("TOPLEFT", UIParent, "TOPLEFT", x / k, -self.RAIL.TOP / k)
end

function S:SnapRail()
    local f = self.rail
    if not (f and UIParent and f.GetLeft and UIParent.GetWidth) then return end
    local l, b, w, h = f:GetLeft(), f:GetBottom(), f:GetWidth(), f:GetHeight()
    local W, H = UIParent:GetWidth(), UIParent:GetHeight()
    for _, v in ipairs({l, b, w, h, W, H}) do if type(v) ~= "number" then return end end
    local k, st = Scale(f), self:Store()
    st.railPoint, st.railHoriz = S.RailSnap(l * k, b * k, w * k, h * k, W, H, st.railHoriz == true)
    self:PlaceRail()
    self:RenderRail()
end

function S:ResetRail()
    local st = self:Store()
    st.railPoint, st.railHoriz = nil, nil
    self:PlaceRail()
    self:RenderRail()
end

function S:SetMode(mode)
    local st = self:Store()
    st.mode = (mode == "rail") and "rail" or "window"
    if st.mode == "rail" then
        if self.frame then self.frame:Hide() end
        return self:OpenRail()
    end
    if self.rail then self.rail:Hide() end
    return self:Open()
end

function S:HideRail()
    self:Store().railHidden = true
    if self.rail then self.rail:Hide() end
end

-- Rechtsklick-Menue: Fenster und Leiste
function S:MenuItems()
    return {{text = "Anzeige", sub = {
        {text = "Als Fenster", selected = function() return S:Mode() == "window" end, func = function() S:SetMode("window") end},
        {text = "Als Randleiste", selected = function() return S:Mode() == "rail" end, func = function() S:SetMode("rail") end},
    }}}
end
function S:RailMenuItems()
    local items = self:MenuItems()
    items[#items + 1] = {text = "Zurück an den linken Rand", func = function() S:ResetRail() end}
    items[#items + 1] = {text = "Leiste ausblenden (/trip skills holt sie zurück)", func = function() S:HideRail() end}
    return items
end
function S:RailMenu()
    local WL = ONE.WindowLook
    if self.railAttach and WL and WL.ContextMenu then WL:ContextMenu(self.railAttach) end
end

-- Abgerundete Flaeche wie bei der Chat-Leiste (Nutzer 06.12.2026: „Ecken abrunden, genau wie beim Chat“):
-- Glas-Neunteiler (Round + RoundRing); Huellen mit SetColorTexture/SetShown, damit WindowLook.ApplyBg sie wie
-- eine einfache Textur faerbt. nil ohne ONE.Glass (dann eckig wie bisher).
function S.RoundedBg(f, radius)
    local Gl = ONE.Glass
    if not (Gl and Gl.Nine and type(Gl.tex) == "table" and Gl.tex.round and Gl.tex.roundRing) then return nil end
    local ok, fill = pcall(Gl.Nine, Gl, f, Gl.tex.round, .25, "BACKGROUND", -7)
    local ok2, ring = pcall(Gl.Nine, Gl, f, Gl.tex.roundRing, .25, "BACKGROUND", -6)
    if not (ok and ok2 and fill and ring) then return nil end
    fill:Place(radius, 0, f)
    ring:Place(radius, 0, f)
    local function Wrap(n)
        return {nine = n, SetColorTexture = function(_, r, g, b, a) n:SetColor(r, g, b, a) end,
            SetShown = function(_, on) n:SetShown(on and true or false) end,
            Show = function() n:SetShown(true) end, Hide = function() n:SetShown(false) end}
    end
    return Wrap(fill), {Wrap(ring)}
end

function S:RailFrame()
    if self.rail then return self.rail end
    local R = self.RAIL
    local f = CreateFrame("Frame", "GuildTripSkillsRail", UIParent)
    f:SetSize(R.ICON + 2 * R.PAD, R.HANDLE + R.CELL + 2 * R.PAD)
    self.rail = f
    if f.SetScale then f:SetScale(tonumber(self:Store().scale) or 1) end
    self:PlaceRail()
    if f.SetFrameStrata then f:SetFrameStrata("HIGH") end -- wie die Chat-Leiste: nie hinter den Aktionsleisten
    if f.SetClampedToScreen then f:SetClampedToScreen(true) end
    if f.SetMovable then f:SetMovable(true) end
    if f.EnableMouse then f:EnableMouse(true) end
    if f.RegisterForDrag then f:RegisterForDrag("LeftButton") end
    f:SetScript("OnDragStart", function(w) w:StartMoving() end)
    f:SetScript("OnDragStop", function(w) w:StopMovingOrSizing() S:SnapRail() end)
    f.bg, f.edges = S.RoundedBg(f, R.RADIUS)
    if not f.bg then
        f.bg = f:CreateTexture(nil, "BACKGROUND")
        f.bg:SetAllPoints(f)
        f.bg:SetColorTexture(.10, .13, .19, .72)
        f.edges = {}
        for i, side in ipairs({{"TOPLEFT", "TOPRIGHT"}, {"BOTTOMLEFT", "BOTTOMRIGHT"}}) do
            local e = f:CreateTexture(nil, "BORDER")
            e:SetPoint(side[1], f, side[1], 0, 0)
            e:SetPoint(side[2], f, side[2], 0, 0)
            e:SetHeight(i == 1 and 1 or 2)
            f.edges[i] = e
        end
    end
    -- Zahnrad am Anfang der Leiste (nur beim Drueberfahren sichtbar)
    local gear = CreateFrame("Button", nil, f)
    gear:SetSize(13, 13)
    -- in der Ecke ueber dem ersten Symbol statt eigenem Platz oben (Nutzer 06.12.2026: „oberer Abstand zum Rahmen“);
    -- sichtbar nur beim Drueberfahren, darum ueber den Symbolen
    gear:SetPoint("TOPRIGHT", f, "TOPRIGHT", 1, 1)
    if gear.SetFrameLevel and f.GetFrameLevel then
        local lvl = f:GetFrameLevel()
        if type(lvl) == "number" then gear:SetFrameLevel(lvl + 10) end
    end
    local gi = gear:CreateTexture(nil, "OVERLAY")
    gi:SetAllPoints(gear)
    gi:SetTexture("Interface\\Buttons\\UI-OptionsButton")
    gear:SetScript("OnClick", function() if ONE.WindowLook then ONE.WindowLook:Toggle(S.LOOK, f) end end)
    f.gear = gear
    f.icons = {}
    if ONE.WindowLook and ONE.WindowLook.Attach then
        self.railAttach = ONE.WindowLook:Attach(f, gear, {def = S.LOOK, frameClick = true, title = "Fertigkeiten",
            menu = function() return S:RailMenuItems() end})
    end
    f:Hide()
    return f
end

function S:NewRailIcon(parent)
    local R = self.RAIL
    local t = CreateFrame("Button", nil, parent)
    t:SetSize(R.ICON, R.CELL)
    t.ring = t:CreateTexture(nil, "BACKGROUND")
    t.ring:SetPoint("TOPLEFT", t, "TOPLEFT", -1, 1)
    t.ring:SetSize(R.ICON + 2, R.ICON + 2)
    t.icon = t:CreateTexture(nil, "ARTWORK")
    t.icon:SetSize(R.ICON, R.ICON)
    t.icon:SetPoint("TOPLEFT", t, "TOPLEFT", 0, 0)
    if t.icon.SetTexCoord then t.icon:SetTexCoord(.08, .92, .08, .92) end
    t.value = t:CreateFontString(nil, "OVERLAY", "GTFont_NumberFontNormalSmall")
    t.value:SetPoint("BOTTOMRIGHT", t.icon, "BOTTOMRIGHT", 0, 1)
    if t.value.SetJustifyH then t.value:SetJustifyH("RIGHT") end
    -- kleine Zahl mit dunklem Rand (Spielbild 06.12.2026: Zahl verdeckte fast das halbe Symbol)
    local file = t.value.GetFont and t.value:GetFont()
    if type(file) == "string" and t.value.SetFont then pcall(t.value.SetFont, t.value, file, R.NUM, "OUTLINE") end
    t.barBg = t:CreateTexture(nil, "ARTWORK")
    t.barBg:SetPoint("BOTTOMLEFT", t, "BOTTOMLEFT", 0, 0)
    t.barBg:SetSize(R.ICON, 3)
    t.barBg:SetColorTexture(0, 0, 0, .55)
    t.bar = t:CreateTexture(nil, "OVERLAY")
    t.bar:SetPoint("BOTTOMLEFT", t, "BOTTOMLEFT", 0, 0)
    t.bar:SetSize(R.ICON, 3)
    t.glow = t:CreateTexture(nil, "OVERLAY", nil, 7)
    t.glow:SetAllPoints(t.icon)
    t.glow:SetColorTexture(1, .82, 0, 1)
    if t.glow.SetBlendMode then t.glow:SetBlendMode("ADD") end
    t.glow:SetAlpha(0)
    t.glow:Hide()
    if t.RegisterForClicks then t:RegisterForClicks("LeftButtonUp", "RightButtonUp") end
    if t.RegisterForDrag then t:RegisterForDrag("LeftButton") end
    -- Ziehen an einem Symbol verschiebt die ganze Leiste
    t:SetScript("OnDragStart", function() if S.rail then S.rail:StartMoving() end end)
    t:SetScript("OnDragStop", function() if S.rail then S.rail:StopMovingOrSizing() S:SnapRail() end end)
    t:SetScript("OnClick", function(w, button)
        if button == "RightButton" then S:RailMenu() return end
        if w.tile and not w.tile.empty then S:Click(w.tile) end
    end)
    t:SetScript("OnEnter", function(w)
        if not (GameTooltip and w.tile) then return end
        local right = false
        local l = S.rail and S.rail.GetLeft and S.rail:GetLeft()
        local W = UIParent and UIParent.GetWidth and UIParent:GetWidth()
        if type(l) == "number" and type(W) == "number" then right = l * Scale(S.rail) > W / 2 end
        GameTooltip:SetOwner(w, right and "ANCHOR_LEFT" or "ANCHOR_RIGHT")
        GameTooltip:AddLine(w.tile.name, 1, .82, 0)
        if w.tile.empty then
            GameTooltip:AddLine(w.tile.note, .8, .8, .8, true)
        else
            if w.tile.hint then
                local c = COLORS[w.tile.state] and COLORS[w.tile.state].hint
                GameTooltip:AddLine(w.tile.hint, c and c[1] or 1, c and c[2] or 1, c and c[3] or 1)
            end
            for _, l2 in ipairs(S:TooltipLines(w.tile)) do GameTooltip:AddLine(l2[1], l2[2], l2[3], l2[4], true) end
        end
        GameTooltip:AddLine(T("Ziehen: Leiste verschieben · Rechtsklick: Menü"), .55, .55, .55)
        GameTooltip:Show()
    end)
    t:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    return t
end

function S:FillRailIcon(t, tile)
    t.tile = tile
    local c = COLORS[tile.state] or COLORS.normal
    t.icon:SetTexture(tile.icon)
    if tile.empty then
        t.value:SetText("")
        t.ring:Hide()
        t.bar:Hide()
        return
    end
    t.value:SetText(tostring(tile.rank))
    t.value:SetTextColor(c.value[1], c.value[2], c.value[3])
    if tile.state == "trainer" or tile.state == "max" then
        t.ring:SetColorTexture(c.bar[1], c.bar[2], c.bar[3], 1)
        t.ring:Show()
    else
        t.ring:Hide()
    end
    if tile.max <= 0 then
        t.bar:Hide()
    else
        t.bar:SetWidth(math.max(1, math.floor(self.RAIL.ICON * math.min(1, tile.rank / tile.max) + .5)))
        t.bar:SetColorTexture(c.bar[1], c.bar[2], c.bar[3], 1)
        t.bar:Show()
    end
    if tile.flash then
        Flash(t)
        self.flash[tile.name] = nil -- einmal zeigen
    else
        StopFlash(t) -- wiederverwendetes Feld: altes Aufleuchten nicht auf die neue Fertigkeit tragen
    end
end

-- Symbole setzen und Groesse anpassen; liefert die Zahl der Symbole
function S:RenderRail()
    local f = self.rail
    if not f then return nil end
    local R, st = self.RAIL, self:Store()
    local WL = ONE.WindowLook
    if WL and WL.ApplyBg then pcall(WL.ApplyBg, S.LOOK, f.bg, f.edges) end
    local m = self:Model()
    self.railModel = m
    local horiz = st.railHoriz == true
    local step = horiz and R.STEP_H or R.STEP_V
    local tiles = {}
    for gi, g in ipairs(m.groups) do
        for i, tile in ipairs(g.tiles) do
            tiles[#tiles + 1] = {tile = tile, gap = (gi > 1 and i == 1)}
        end
    end
    if #tiles == 0 then
        tiles[1] = {tile = {empty = true, name = T("Fertigkeiten"), icon = ICON .. S.DEFAULT_ICON,
            note = m.blocked == "secret" and T("Im Kampf zeigt das Spiel keine Werte – gleich nach dem Kampf geht es weiter.")
                or T("Noch keine Fertigkeiten bekannt. Berufe erscheinen sofort, Waffen, sobald sie im Kampf steigen.")}}
    end
    local pos = R.PAD + R.HANDLE
    for i, e in ipairs(tiles) do
        if e.gap then pos = pos + R.GROUP end
        local b = f.icons[i]
        if not b then b = self:NewRailIcon(f) f.icons[i] = b end
        b:ClearAllPoints()
        if horiz then b:SetPoint("TOPLEFT", f, "TOPLEFT", pos, -R.PAD) else b:SetPoint("TOPLEFT", f, "TOPLEFT", R.PAD, -pos) end
        self:FillRailIcon(b, e.tile)
        b:Show()
        pos = pos + step
    end
    for i = #tiles + 1, #f.icons do f.icons[i]:Hide() f.icons[i].tile = nil end
    local len = pos - (step - (horiz and R.ICON or R.CELL)) + R.PAD
    if horiz then f:SetSize(len, R.CELL + 2 * R.PAD) else f:SetSize(R.ICON + 2 * R.PAD, len) end
    return #tiles
end

function S:OpenRail()
    if not CreateFrame then return nil end
    self:Store().railHidden = nil
    self:Update()
    local f = self:RailFrame()
    f:Show()
    self:RenderRail()
    return f
end

function S:Toggle()
    if self:Mode() == "rail" then
        if self:RailShown() then self:HideRail() else self:OpenRail() end
        return
    end
    if self:IsShown() then self.frame:Hide() return end
    self:Open()
end

-- Ereignisse buendeln: viele Meldungen kurz hintereinander lesen die Liste nur einmal
function S:Schedule()
    if self.pending then return end
    self.pending = true
    local function Go()
        S.pending = false
        if S:Update() then
            if S:IsShown() then S:Render() end
            if S:RailShown() then S:RenderRail() end
        end
    end
    local timer = G("C_Timer")
    if timer and type(timer.After) == "function" then timer.After(.3, Go) else Go() end
end

function S:OnEvent(event, arg1)
    if event == "CHAT_MSG_SKILL" then pcall(S.OnRankUp, S, arg1) end
    if event == "PLAYER_LEVEL_UP" then
        local lvl = not Secret(arg1) and tonumber(arg1)
        if lvl then S.levelSeen = lvl end
    end
    -- Leiste nach dem Einloggen/Reload wieder zeigen (ausser ausgeblendet)
    if event == "PLAYER_ENTERING_WORLD" and self:Mode() == "rail" and not self:Store().railHidden and not self:RailShown() then
        pcall(self.OpenRail, self)
    end
    self:Schedule()
end

-- /trip skills [leiste|fenster|rand]
function S:Slash(rest)
    rest = type(rest) == "string" and rest:match("^%s*(%S*)") or ""
    if rest == "leiste" or rest == "rail" then return self:SetMode("rail") end
    if rest == "fenster" or rest == "window" then return self:SetMode("window") end
    if rest == "rand" or rest == "reset" then
        if self:Mode() ~= "rail" then self:SetMode("rail") end
        return self:ResetRail()
    end
    if rest == "zeigen" or rest == "show" then return self:Show() end
    return self:Toggle()
end
-- nur oeffnen, nie schliessen (Leitfaden „Zeig's mir“: sonst schloss ein zweiter Klick das Fenster bzw. blendete die
-- Leiste dauerhaft aus)
function S:Show()
    if self:Mode() == "rail" then
        if not self:RailShown() then self:OpenRail() end
        return
    end
    if not self:IsShown() then self:Open() end
end

function S:Initialize()
    if ONE.RegisterSlash then
        local function Go(rest) S:Slash(rest) end
        local help = T("Fertigkeiten: Berufe und Waffen auf einen Blick (dazu: leiste, fenster, rand)")
        ONE:RegisterSlash("skills", Go, help)
        ONE:RegisterSlash("fertigkeiten", Go, help)
    end
    if not CreateFrame or self.events then return end
    local f = CreateFrame("Frame")
    for _, ev in ipairs({"PLAYER_ENTERING_WORLD", "SKILL_LINES_CHANGED", "CHAT_MSG_SKILL", "PLAYER_LEVEL_UP", "PLAYER_REGEN_ENABLED"}) do
        pcall(f.RegisterEvent, f, ev)
    end
    f:SetScript("OnEvent", function(_, event, a1) S:OnEvent(event, a1) end)
    self.events = f
end
