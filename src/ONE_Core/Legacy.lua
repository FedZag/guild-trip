local _, ONE = ...

-- Uebersetzung (ONE.T); ohne Sprachmodul bleibt der deutsche Text.
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end

-- Guild Trip „Klassisch“ (Legacy-System von Forever), Nutzer 09.12.2026 „Ja, so bauen“.
-- Nur LESEN, nie Punkte ausgeben:
-- * Herausforderungen: Erfolge mit „1 Legacy-Punkt“ (65 Stueck). In den Spieldaten gibt es zwei Saetze
--   (normal/Hardcore); es gilt der, den das Erfolgsfenster zeigt (Kategorien durchgehen). Gruppe/Untergruppe =
--   Kategorie des Spiels (schon uebersetzt).
-- * Baeume: Talent-Konfiguration Typ 3 (C_Traits), Baeume 1187/1188/1189 mit Vorteilen und Raengen;
--   Punkte der Figur = Waehrung des Baums (frei, ausgegeben, hoechstens).
-- * „Als Naechstes“: die drei Herausforderungen, denen du am naechsten bist (Stufe deiner Figuren je Klasse,
--   Berufsfertigkeit, Teilziele, Erkunden).
-- * Hinweis im Chat: neuer Punkt verdient / Punkt frei (Schalter core.legacyHint).
-- Pruefbefehl der Entwickler-Fassung: /trip legacycheck (ONE_Dev/KlassischCheck.lua).
local L = {NEXT = 3, CONFIG_TYPE = 3}
ONE.Legacy = L

-- Erfolge mit Belohnung „1 Legacy-Punkt“ (Forever-Build 1.60.1.71309, beide Saetze)
L.IDS = {684, 61499, 61500, 61501, 61502, 61503, 61504, 61989, 61992, 61993, 61994, 61995, 61996, 61997, 61998,
    61999, 62000, 62001, 62002, 62003, 62004, 62005, 62006, 62007, 62008, 62009, 62010, 62011, 62012, 62013, 62014,
    62015, 62016, 62017, 62018, 62019, 62020, 62021, 62022, 62023, 62024, 62025, 62026, 62028, 62029, 62030, 62031,
    62032, 62033, 62034, 62035, 62041, 62042, 62043, 62044, 62045, 62046, 62047, 62048, 62049, 62054, 62382, 63340,
    63341, 63342, 63969, 63970, 63971, 63972, 63973, 63974, 63975, 63976, 63977, 63978, 63979, 63980, 63981, 63982,
    63983, 63984, 63985, 63986, 63987, 63988, 63989, 63990, 63991, 63992, 63993, 63994, 63995, 63996, 63997, 63998,
    63999, 64000, 64001, 64002, 64003, 64004, 64005, 64006, 64007, 64008, 64009, 64010, 64011, 64012, 64013, 64014,
    64015, 64016, 64017, 64018, 64019, 64020, 64021, 64022, 64023, 64024, 64025, 64026, 64027, 64028, 64029, 64030,
    64031, 64032, 64033}
L.SET1_MAX = 63342                      -- ohne Kategorien: erster Satz (normale Server)
L.EXPLORER = {[62382] = true, [64015] = true}
L.CLASS_LEVELS = {25, 45, 60}           -- Novize, Erfahren, Meister
L.TREES = {[1188] = "Abenteuer", [1187] = "Berufe", [1189] = "Einfallsreichtum"}   -- Namen im Spiel (Nutzer 09.12.2026)
L.TREE_ORDER = {1188, 1187, 1189}
L.CAP = 16                              -- hoechstens je Figur (Stand Start 04.11.2026)

if ONE.RegisterFeature then
    ONE:RegisterFeature("core.legacyHint", {label = "Klassisch: Hinweis bei neuem oder freiem Legacy-Punkt",
        tooltip = "Verdienst du einen Legacy-Punkt oder hast du beim Einloggen einen nicht ausgegeben, steht einmal eine Zeile im Chat. Guild Trip gibt nie selbst Punkte aus."})
end

local KNOWN = {}
for _, id in ipairs(L.IDS) do KNOWN[id] = true end
L.KNOWN = KNOWN

local function G(name) return rawget(_G, name) end
local function Try(fn, ...)
    if type(fn) ~= "function" then return nil end
    local r = {pcall(fn, ...)}
    if r[1] then return unpack(r, 2, math.max(2, table.maxn(r))) end return nil
end

function L.Available()
    return type(G("GetAchievementInfo")) == "function" and type(G("GetAchievementNumCriteria")) == "function"
end

-- ===== Herausforderungen =====
local function Criteria(id)
    local out = {}
    local n = tonumber(Try(G("GetAchievementNumCriteria"), id)) or 0
    for j = 1, n do
        local name, kind, done, qty, req = Try(G("GetAchievementCriteriaInfo"), id, j)
        out[#out + 1] = {name = type(name) == "string" and name or "", kind = kind, done = done == true,
            qty = tonumber(qty) or 0, req = tonumber(req) or 0}
    end
    return out
end

local function Challenge(id, group, sub, index)
    local _, name, _, done, _, _, _, desc = Try(G("GetAchievementInfo"), id)
    if type(name) ~= "string" then return nil end
    return {id = id, name = name, desc = type(desc) == "string" and desc or "", done = done == true,
        group = group, sub = sub, index = index, criteria = Criteria(id)}
end

-- Kategorien des Erfolgsfensters: {id = {name, parent}} und welche Herausforderungen darin stehen
local function FromCategories()
    local cats = Try(G("GetCategoryList"))
    if type(cats) ~= "table" then return nil end
    local info, order = {}, {}
    for _, cat in ipairs(cats) do
        local name, parent = Try(G("GetCategoryInfo"), cat)
        info[cat] = {name = type(name) == "string" and name or "?", parent = tonumber(parent) or -1}
        order[#order + 1] = cat
    end
    local list = {}
    for _, cat in ipairs(order) do
        local n = tonumber((Try(G("GetCategoryNumAchievements"), cat, true))) or 0
        local idx = 0
        for i = 1, n do
            local id = Try(G("GetAchievementInfo"), cat, i)
            if KNOWN[tonumber(id) or -1] then
                idx = idx + 1
                local c, p = info[cat], info[info[cat].parent]
                local group, sub = c.name, nil
                if p then group, sub = p.name, c.name end
                list[#list + 1] = {id = tonumber(id), group = group, sub = sub, index = idx}
            end
        end
    end
    return #list > 0 and list or nil
end

-- {challenges = {...}, groups = {{name, subs = {{name, items}}, items}}, done, total}
function L:Scan()
    if not L.Available() then self.data = nil return nil end
    local refs = FromCategories()
    if not refs then
        refs = {}
        for _, id in ipairs(L.IDS) do if id <= L.SET1_MAX then refs[#refs + 1] = {id = id, group = "?", index = 1} end end
    end
    local data = {challenges = {}, groups = {}, byID = {}, done = 0, total = 0}
    local groupOf = {}
    for _, r in ipairs(refs) do
        local c = Challenge(r.id, r.group, r.sub, r.index)
        if c then
            data.challenges[#data.challenges + 1] = c
            data.byID[c.id] = c
            data.total = data.total + 1
            if c.done then data.done = data.done + 1 end
            local g = groupOf[c.group]
            if not g then g = {name = c.group, subs = {}, subOf = {}, items = {}} groupOf[c.group] = g data.groups[#data.groups + 1] = g end
            if c.sub then
                local s = g.subOf[c.sub]
                if not s then s = {name = c.sub, items = {}} g.subOf[c.sub] = s g.subs[#g.subs + 1] = s end
                s.items[#s.items + 1] = c
            else
                g.items[#g.items + 1] = c
            end
        end
    end
    self.data = data
    return data
end
function L:Data() return self.data or self:Scan() end

-- ===== Baeume (nur lesen) =====
function L:ConfigID()
    local CT = G("C_Traits")
    local list = CT and Try(CT.GetConfigsByType, L.CONFIG_TYPE)
    return type(list) == "table" and list[1] or nil
end

local function PerkName(CT, cfg, node)
    local entry = node.entryIDs and node.entryIDs[1]
    local ei = entry and Try(CT.GetEntryInfo, cfg, entry)
    local di = type(ei) == "table" and ei.definitionID and Try(CT.GetDefinitionInfo, ei.definitionID)
    if type(di) ~= "table" then return nil, entry end
    local name = di.overrideName
    if (type(name) ~= "string" or name == "") and di.spellID then
        local CS = G("C_Spell")
        name = (CS and Try(CS.GetSpellName, di.spellID)) or Try(G("GetSpellInfo"), di.spellID)
    end
    return type(name) == "string" and name ~= "" and name or nil, entry
end

-- {points = {free, spent, max}, trees = {{id, name, perks = {{name, rank, max, entry}}, hidden}}}
function L:Trees()
    local CT = G("C_Traits")
    local cfg = self:ConfigID()
    if not (CT and cfg) then return nil end
    local out = {trees = {}}
    for _, tree in ipairs(L.TREE_ORDER) do
        local t = {id = tree, name = L.TREES[tree], perks = {}, hidden = 0}
        local nodes = Try(CT.GetTreeNodes, tree)
        for _, nodeID in ipairs(type(nodes) == "table" and nodes or {}) do
            local ni = Try(CT.GetNodeInfo, cfg, nodeID)
            if type(ni) == "table" and ni.ID and ni.ID ~= 0 then
                local name, entry = PerkName(CT, cfg, ni)
                -- verborgene Vorteile heissen im Spiel „Unbekannt“ (Unknown) – nur mitzaehlen
                if not name or name == "Unbekannt" or name == "Unknown" then t.hidden = t.hidden + 1
                else
                    t.perks[#t.perks + 1] = {name = name, rank = tonumber(ni.currentRank) or 0, max = tonumber(ni.maxRanks) or 0, entry = entry}
                end
            end
        end
        if not out.points then
            local cur = Try(CT.GetTreeCurrencyInfo, cfg, tree, false)
            local c = type(cur) == "table" and cur[1]
            if type(c) == "table" then
                out.points = {free = tonumber(c.quantity) or 0, spent = tonumber(c.spent) or 0, max = tonumber(c.maxQuantity) or 0}
            end
        end
        if #t.perks > 0 or t.hidden > 0 then out.trees[#out.trees + 1] = t end
    end
    return out
end

function L.PerkText(entry, rank)
    local CT = G("C_Traits")
    if not (CT and entry) then return nil end
    local text = Try(CT.GetTraitDescription, entry, math.max(1, rank or 1))
    return type(text) == "string" and text ~= "" and text or nil
end

-- ===== Was als Naechstes? =====
local CLASS_NAMES = {Krieger = "WARRIOR", ["Jäger"] = "HUNTER", Schurke = "ROGUE", Hexenmeister = "WARLOCK",
    Schamane = "SHAMAN", Magier = "MAGE", Priester = "PRIEST", Paladin = "PALADIN", Druide = "DRUID",
    Warrior = "WARRIOR", Hunter = "HUNTER", Rogue = "ROGUE", Warlock = "WARLOCK", Shaman = "SHAMAN",
    Mage = "MAGE", Priest = "PRIEST", Druid = "DRUID"}
function L.ClassFile(name)
    if CLASS_NAMES[name] then return CLASS_NAMES[name] end
    for _, list in ipairs({G("LOCALIZED_CLASS_NAMES_MALE"), G("LOCALIZED_CLASS_NAMES_FEMALE")}) do
        if type(list) == "table" then for file, loc in pairs(list) do if loc == name then return file end end end
    end
end

-- beste Figur einer Klasse (Meine Figuren)
function L.BestOfClass(classFile)
    local best
    for _, e in ipairs(ONE.Alts and ONE.Alts.List and ONE.Alts:List() or {}) do
        if e.c.class == classFile and (not best or (e.c.level or 0) > (best.c.level or 0)) then best = e end
    end
    return best
end

-- Fortschritt einer offenen Herausforderung: {share 0..1, text}
function L:Progress(c)
    if c.done then return nil end
    if c.group and c.sub and L.ClassFile(c.sub) and L.CLASS_LEVELS[c.index] then
        local need = L.CLASS_LEVELS[c.index]
        local best = L.BestOfClass(L.ClassFile(c.sub))
        if not best then return {share = 0, text = T("Stufe %d – noch keine Figur dieser Klasse", need)} end
        local lvl = tonumber(best.c.level) or 0
        return {share = math.min(lvl / need, .99), text = T("%s ist Stufe %d von %d", best.name, lvl, need), who = best.name}
    end
    if L.EXPLORER[c.id] then
        local nav = ONE.ns and ONE.ns.nav
        local d = nav and nav.Explore and nav.Explore.Data and nav.Explore:Data()
        if d and d.total > 0 then return {share = d.found / d.total, text = T("%d/%d Orte entdeckt", d.found, d.total)} end
        return nil
    end
    local crit = c.criteria
    if #crit == 1 and crit[1].req > 1 then
        local q, r = crit[1].qty, crit[1].req
        return {share = math.min(q / r, .99), text = ("%d/%d"):format(q, r)}
    end
    if #crit > 1 then
        local n, missing = 0, {}
        for _, x in ipairs(crit) do if x.done then n = n + 1 else missing[#missing + 1] = x.name end end
        local text = ("%d/%d"):format(n, #crit)
        -- rechts nur kurz (hoechstens drei Namen), die ganze Liste steht im Tooltip
        if #missing > 0 and #missing <= 3 then text = text .. " – " .. T("fehlt: %s", table.concat(missing, ", "))
        elseif #missing > 3 then text = text .. " – " .. T("fehlt noch %d", #missing) end
        return {share = n / #crit, text = text}
    end
    return nil
end

function L:Next(limit)
    local d = self:Data()
    local list = {}
    for _, c in ipairs(d and d.challenges or {}) do
        local p = self:Progress(c)
        if p and p.share > 0 then list[#list + 1] = {c = c, p = p} end
    end
    table.sort(list, function(a, b)
        if a.p.share ~= b.p.share then return a.p.share > b.p.share end
        return a.c.id < b.c.id
    end)
    local out = {}
    for i = 1, math.min(limit or L.NEXT, #list) do out[i] = list[i] end
    return out
end

-- ===== Hinweis im Chat =====
function L:HintOn() return not ONE.FeatureOn or ONE:FeatureOn("core.legacyHint") end
function L:CheckFree()
    if not self:HintOn() then return end
    local trees = self:Trees()
    local free = trees and trees.points and trees.points.free or 0
    if free > 0 and free ~= self.hintedFree then
        ONE:Print(free == 1 and T("Klassisch: Du hast 1 Legacy-Punkt frei – ausgeben im Klassisch-Fenster des Spiels.")
            or T("Klassisch: Du hast %d Legacy-Punkte frei – ausgeben im Klassisch-Fenster des Spiels.", free))
    end
    self.hintedFree = free
end
function L:OnEarned(id)
    id = tonumber(id)
    if not (id and KNOWN[id]) then return end
    local name = select(2, Try(G("GetAchievementInfo"), id))
    self.data = nil
    if self:HintOn() then ONE:Print(T("Neuer Legacy-Punkt: %s!", type(name) == "string" and name or "?")) end
    self:CheckFree()
    if self.Share then self.Share:SendMine() end
    -- Reiter offen: neu zeichnen (frueher Render() des Einzelfensters – gibt es seit dem Reiter nicht mehr)
    if self:IsShown() and ONE.UI and ONE.UI.Refresh then ONE.UI:Refresh() end
end

-- ===== Gilde: wer welche Herausforderung schon hat (Nutzer 09.12.2026 „Klassisch für die Gilde“) =====
-- Nachrichten (Kanal GUILD, Antwort per WHISPER):
--   S|<hex>  erledigte Herausforderungen des Absenders als Bitmaske ueber L.IDS (Erfolge gelten fuer den
--            ganzen Account). L.IDS darum nie umsortieren, neue Nummern nur hinten anhaengen.
--   REQ      „schickt mir euren Stand“ (nach dem Einloggen)
-- Gespeichert je Name mit Zeitpunkt; nach 30 Tagen ohne Nachricht faellt jemand heraus.
local Share = {prefix = "ONELG1", KEEP = 30 * 86400}
L.Share = Share
function Share.On() return not (ONE.db and ONE.db.legacyShare == false) end
local function Now() local t = G("time") return type(t) == "function" and t() or 0 end
local function Short(name) return type(name) == "string" and (name:match("^[^-]+") or name) or "?" end
local function Me() return Short(Try(G("UnitName"), "player")) end

function Share.Encode(done)
    local hex = {}
    for i = 1, #L.IDS, 4 do
        local v = 0
        for b = 0, 3 do
            local id = L.IDS[i + b]
            if id and done[id] then v = v + 2 ^ b end
        end
        hex[#hex + 1] = ("%x"):format(v)
    end
    return table.concat(hex)
end
function Share.Decode(hex)
    if type(hex) ~= "string" or hex == "" or hex:find("[^0-9a-f]") then return nil end
    local out = {}
    for k = 1, #hex do
        local v = tonumber(hex:sub(k, k), 16)
        for b = 0, 3 do
            if v % 2 == 1 then
                local id = L.IDS[(k - 1) * 4 + b + 1]
                if id then out[id] = true end
            end
            v = math.floor(v / 2)
        end
    end
    return out
end

function Share.Store()
    if not ONE.db then Share.tmp = Share.tmp or {} return Share.tmp end
    ONE.db.legacyGuild = type(ONE.db.legacyGuild) == "table" and ONE.db.legacyGuild or {}
    return ONE.db.legacyGuild
end

-- Gildenmitglieder mit bekanntem Stand: {{name, done = {[id] = true}}}, nach Namen
function Share.Peers()
    local out, now = {}, Now()
    local store = Share.Store()
    for name, e in pairs(store) do
        if type(e) == "table" and now - (e.at or 0) > Share.KEEP then store[name] = nil
        else
            local done = type(e) == "table" and Share.Decode(e.hex)
            if done then out[#out + 1] = {name = name, done = done} end
        end
    end
    table.sort(out, function(a, b) return a.name < b.name end)
    return out
end

function Share:Send(msg, channel, target)
    local CI = G("C_ChatInfo")
    if not (CI and type(CI.SendAddonMessage) == "function") then return false end
    if channel ~= "WHISPER" and not Try(G("IsInGuild")) then return false end
    Try(CI.SendAddonMessage, self.prefix, msg, channel or "GUILD", target)
    return true
end
function Share:MineHex()
    local d = L:Data()
    if not d then return nil end
    local done = {}
    for id, c in pairs(d.byID) do if c.done then done[id] = true end end
    return Share.Encode(done)
end
function Share:SendMine(channel, target)
    if not Share.On() then return false end
    local hex = self:MineHex()
    return hex and self:Send("S|" .. hex, channel, target) or false
end

function Share:Receive(prefix, msg, channel, sender)
    if prefix ~= self.prefix or type(msg) ~= "string" or #msg > 250 or type(sender) ~= "string" then return end
    if channel ~= "GUILD" and channel ~= "WHISPER" then return end
    local name = Short(sender)
    if name == Me() or not Share.On() then return end
    if msg == "REQ" then
        -- verteilt antworten, nur dem Fragenden
        local CT = G("C_Timer")
        local function Reply() Share:SendMine("WHISPER", sender) end
        if CT and CT.After then CT.After(2 + math.random() * 10, Reply) else Reply() end
        return
    end
    local hex = msg:match("^S|([0-9a-f]+)$")
    if hex and Share.Decode(hex) then
        Share.Store()[name] = {hex = hex, at = Now()}
        if L:IsShown() and ONE.UI and ONE.UI.Refresh then ONE.UI:Refresh() end
    end
end

-- Wer aus der Gilde hat c geschafft, wer noch nicht? (nur Mitglieder mit bekanntem Stand)
function Share.Who(c)
    local yes, no = {}, {}
    for _, p in ipairs(Share.Peers()) do
        if p.done[c.id] then yes[#yes + 1] = p.name else no[#no + 1] = p.name end
    end
    return yes, no
end

function Share:Initialize()
    if self.ready then return end
    self.ready = true
    local CI = G("C_ChatInfo")
    if CI and type(CI.RegisterAddonMessagePrefix) == "function" then Try(CI.RegisterAddonMessagePrefix, self.prefix) end
    if ONE.UI and ONE.UI.AddShareOption then
        ONE.UI:AddShareOption({id = "legacy", order = 35, label = "Klassisch-Fortschritt teilen",
            tooltip = "Gildenmitglieder mit Guild Trip sehen in Klassisch, welche Legacy-Herausforderungen du schon geschafft hast – und du ihre. So findet ihr Mitstreiter für Dungeons und Schlachtzüge. Gesendet wird nur, welche erledigt sind.",
            get = function() return Share.On() end,
            set = function(on) if ONE.db then ONE.db.legacyShare = on and true or false end if on then Share:SendMine() end end})
    end
    if type(CreateFrame) ~= "function" then return end
    local f = CreateFrame("Frame")
    pcall(f.RegisterEvent, f, "CHAT_MSG_ADDON")
    f:SetScript("OnEvent", function(_, _, prefix, msg, channel, sender)
        if prefix == Share.prefix then pcall(Share.Receive, Share, prefix, msg, channel, sender) end
    end)
    self.events = f
    -- nach dem Einloggen: eigenen Stand schicken und nach den anderen fragen
    local CT = G("C_Timer")
    local function Hello()
        if not Share.On() then return end
        Share:SendMine()
        Share:Send("REQ")
    end
    if CT and CT.After then CT.After(30 + math.random() * 30, Hello) end
end

-- ===== Reiter „Klassisch“ in der Zentrale =====
-- Nutzer 09.12.2026 „Ja, umbauen“: erst eigenes Fenster, jetzt Reiter wie Dungeons/Berufe (Nachschlagen
-- gehoert in die Zentrale). Oben „Dein Stand“ + „Als Naechstes“, darunter die Ansichten
-- Herausforderungen (Liste) und Baeume (drei Karten) – in der Kopfzeile wie beim Navi.
L.view = "challenges"
L.PAGE = {standW = 280, topH = 124, rowH = 22, perkH = 21, perks = 12}
L.TREE_TITLE = {[1188] = "ABENTEUER", [1187] = "BERUFE", [1189] = "EINFALLSREICHTUM"}

-- Tooltip einer Herausforderung: Name, Beschreibung, Teilziele
local function ChallengeTip(c)
    local tip = {c.name, c.desc}
    if #c.criteria > 1 then
        for _, x in ipairs(c.criteria) do tip[#tip + 1] = (x.done and T("erledigt") or T("offen")) .. " – " .. x.name end
    end
    return tip
end

local function ShowTip(owner, tip)
    if not (GameTooltip and tip) then return end
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    GameTooltip:SetText(tip[1], 1, .82, 0)
    for i = 2, #tip do if tip[i] and tip[i] ~= "" then GameTooltip:AddLine(tip[i], 1, 1, 1, true) end end
    GameTooltip:Show()
end
local function HideTip() if GameTooltip then GameTooltip:Hide() end end

-- Dein Stand: verdient (alle Figuren), ausgegeben/frei (diese Figur)
function L:Stand()
    local d = self:Data()
    if not d then return nil end
    local t = self:Trees()
    local p = t and t.points
    return {done = d.done, total = d.total, spent = p and p.spent, free = p and p.free}
end

-- Erkunden (ONE_Nav/Explore.lua): Ortsliste, wenn das Navi-Modul da ist
local function Explore()
    local X = ONE.ns and ONE.ns.nav and ONE.ns.nav.Explore
    return X and X.Available() and X.Items and X or nil
end
L.Explore = Explore

-- Herausforderung „Entdecker“: Klick oeffnet die Ansicht Erkunden
local function WithView(row, c)
    if L.EXPLORER[c.id] and Explore() and not c.done then
        row.view = "explore"
        row.tip[#row.tip + 1] = T("Klick: fehlende Orte zeigen")
    end
    return row
end

-- Gilde in Zeile und Tooltip: Spalte „2/4“, im Tooltip wer sie hat und wer noch nicht (zum Mitnehmen)
local function WithGuild(row, c, peers)
    if not (c and peers and #peers > 0) then return row end
    local yes, no = {}, {}
    for _, p in ipairs(peers) do if p.done[c.id] then yes[#yes + 1] = p.name else no[#no + 1] = p.name end end
    row.guild = ("%d/%d"):format(#yes, #peers)
    row.tip = row.tip or {c.name}
    if #yes > 0 then row.tip[#row.tip + 1] = T("Gilde – geschafft: %s", table.concat(yes, ", ")) end
    if #no > 0 then row.tip[#row.tip + 1] = T("Gilde – noch offen: %s", table.concat(no, ", ")) end
    return row
end

-- Als Naechstes: {text, right, tip}
function L:NextRows()
    local rows = {}
    local peers = Share.Peers()
    for _, e in ipairs(self:Next()) do
        rows[#rows + 1] = WithGuild(WithView({text = e.c.name, right = e.p.text, tip = ChallengeTip(e.c)}, e.c), e.c, peers)
    end
    return rows
end

-- Ansicht Herausforderungen: Gruppenkopf {head = true, text, right} und Zeilen {text, right, done, tip}
function L:ChallengeRows()
    local rows = {}
    local d = self:Data()
    if not d then return rows end
    local peers = Share.Peers()
    for _, g in ipairs(d.groups) do
        local n, all = 0, 0
        local function Count(list) for _, c in ipairs(list) do all = all + 1 if c.done then n = n + 1 end end end
        Count(g.items)
        for _, sub in ipairs(g.subs) do Count(sub.items) end
        rows[#rows + 1] = {head = true, text = g.name, right = ("%d/%d"):format(n, all)}
        for _, c in ipairs(g.items) do
            local p = self:Progress(c)
            rows[#rows + 1] = WithGuild(WithView({text = c.name, right = c.done and T("erledigt") or (p and p.text or T("offen")), done = c.done,
                tip = ChallengeTip(c)}, c), c, peers)
        end
        -- Untergruppen (Klassen, Berufe, PvP): eine Zeile je Untergruppe mit der naechsten offenen Stufe
        for _, sub in ipairs(g.subs) do
            local done, open = 0, nil
            for _, c in ipairs(sub.items) do if c.done then done = done + 1 elseif not open then open = c end end
            local right
            -- rechts kurz: Fortschritt zur naechsten Stufe, sonst nur ihr Name (Rest im Tooltip)
            if not open then right = T("alle erledigt")
            else
                local p = self:Progress(open)
                right = (p and p.share > 0) and p.text or open.name
            end
            local tip = {sub.name}
            for _, c in ipairs(sub.items) do
                local p = self:Progress(c)
                tip[#tip + 1] = (c.done and T("erledigt") or T("offen")) .. " – " .. c.name .. (p and (": " .. p.text) or "")
            end
            -- Gilde: fuer die naechste offene Stufe (alle erledigt: die letzte)
            rows[#rows + 1] = WithGuild({text = ("%s  %d/%d"):format(sub.name, done, #sub.items), right = right, done = not open, tip = tip},
                open or sub.items[#sub.items], peers)
        end
    end
    return rows
end

-- Ansicht Baeume: {id, title, spent, perks = {{text, right, done, tip}}, hidden}
function L:TreeCards()
    local t = self:Trees()
    local out = {}
    for _, tr in ipairs(t and t.trees or {}) do
        local card = {id = tr.id, title = L.TREE_TITLE[tr.id] or T(tr.name or "?"), spent = 0, perks = {}, hidden = tr.hidden}
        for _, p in ipairs(tr.perks) do
            card.spent = card.spent + p.rank
            card.perks[#card.perks + 1] = {text = p.name, right = ("%d/%d"):format(p.rank, p.max), done = p.rank > 0,
                tip = {p.name, L.PerkText(p.entry, math.max(1, p.rank)) or ""}}
        end
        out[#out + 1] = card
    end
    return out
end

-- Zeile mit Name links, Wert rechts und Tooltip (Als Naechstes, Vorteile der Baeume)
local function InfoRow(parent, x, y, width, height)
    local b = CreateFrame("Button", nil, parent)
    b:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    b:SetSize(width, height)
    local right = b:CreateFontString(nil, "OVERLAY", "GTFont_GameFontHighlightSmall")
    right:SetPoint("RIGHT", b, "RIGHT", 0, 0)
    right:SetJustifyH("RIGHT")
    local left = b:CreateFontString(nil, "OVERLAY", "GTFont_GameFontHighlight")
    left:SetPoint("LEFT", b, "LEFT", 0, 0)
    left:SetJustifyH("LEFT")
    if ONE.Fit then ONE.Fit:Line(left, b) ONE.Fit:Line(right, b) end   -- einzeilig, zu Langes enger + voller Text
    b.left, b.right = left, right
    b:SetScript("OnEnter", function(self) ShowTip(self, self.tip) end)
    b:SetScript("OnLeave", HideTip)
    b:SetScript("OnClick", function(self) if self.view then L.view = self.view ONE.UI:Refresh() end end)
    -- Breite je nach Inhalt: rechts so breit wie noetig, links der Rest
    function b:Fill(r, rightW)
        local rw = r.right and r.right ~= "" and (rightW or math.floor(width * .5)) or 0
        right:SetWidth(rw)
        left:SetWidth(width - rw - (rw > 0 and 8 or 0))
        left:SetText(r.text or "")
        right:SetText(r.right or "")
        if r.done then left:SetTextColor(.45, .9, .45) right:SetTextColor(.45, .9, .45)
        elseif r.soft then left:SetTextColor(.62, .62, .62) right:SetTextColor(.62, .62, .62)
        else left:SetTextColor(.92, .92, .92) right:SetTextColor(.78, .78, .78) end
        self.tip, self.view = r.tip, r.view
        self:Show()
    end
    return b
end

function L:Build(panel)
    local Kit, UI = ONE.Kit, ONE.UI
    local P = L.PAGE
    local W = UI.Layout and UI.Layout.width or Kit.page.width
    local H = ONE.Geometry and ONE.Geometry.tokens.contentHeight or Kit.page.height
    local GAP, TB, PAD = Kit.page.gap, Kit.page.toolbarH, Kit.card.pad

    -- oben links: Dein Stand
    local stand = Kit:Card(panel, 0, 0, P.standW, P.topH, "DEIN STAND")
    local innerS = P.standW - 2 * PAD
    local earned = Kit:Text(stand, "", "heading", "text", PAD, stand.bodyY, innerS, "line")
    local mine = Kit:Text(stand, "", "body", "text", PAD, stand.bodyY - 26, innerS, "line")
    local note = Kit:Text(stand, "", "small", "soft", PAD, stand.bodyY - 48, innerS, "wrap", 2)

    -- oben rechts: Als Naechstes (drei Zeilen)
    local nextW = W - P.standW - GAP
    local nxt = Kit:Card(panel, P.standW + GAP, 0, nextW, P.topH, "ALS NÄCHSTES")
    local nextRows = {}
    for i = 1, L.NEXT do nextRows[i] = InfoRow(nxt, PAD, nxt.bodyY - (i - 1) * P.rowH, nextW - 2 * PAD, P.rowH) end
    local nextEmpty = Kit:Text(nxt, "", "body", "soft", PAD, nxt.bodyY, nextW - 2 * PAD, "wrap", 2)

    -- Umschalter Herausforderungen | Baeume (ohne Symbolleiste als Knoepfe, sonst in der Kopfzeile)
    local y0 = -(P.topH + GAP)
    local function Go(key) L.view = key UI:Refresh() end
    local tabs = {
        challenges = ONE.Widgets:Button(panel, T("Herausforderungen"), 150, TB, "TOPLEFT", 0, y0, function() Go("challenges") end),
        explore = ONE.Widgets:Button(panel, T("Erkunden"), 110, TB, "TOPLEFT", 156, y0, function() Go("explore") end),
        trees = ONE.Widgets:Button(panel, T("Bäume"), 110, TB, "TOPLEFT", 272, y0, function() Go("trees") end),
    }
    local headerViews = UI.SetViews and UI:SetViews("legacy", {}) or false
    if headerViews then UI:RetireButtons(tabs.challenges, tabs.explore, tabs.trees) end
    local listY = headerViews and y0 or (y0 - TB - GAP)
    local listH = H + listY

    -- Ansicht Herausforderungen: Liste mit Gruppenkoepfen
    local nameW, guildW = 340, 60
    local list = Kit:List(panel, {x = 0, y = listY, width = W, height = listH, rowHeight = P.rowH,
        columns = {{key = "name", title = "Herausforderung", width = nameW},
            {key = "guild", title = "Gilde", width = guildW, align = "CENTER"},
            {key = "state", title = "Stand", width = W - 24 - 6 - 6 - 16 - nameW - guildW, align = "RIGHT"}},
        render = function(row, item, cells)
            cells.name:ClearAllPoints()
            cells.name:SetPoint("LEFT", row, "LEFT", item.head and 6 or 20, 0)
            cells.name:SetWidth(nameW - (item.head and 0 or 14))
            cells.name:SetText(item.text)
            cells.state:SetText(item.right or "")
            cells.guild:SetText(item.guild or "")
            cells.guild:SetTextColor(.56, .78, 1)
            if item.head then cells.name:SetTextColor(1, .82, 0) cells.state:SetTextColor(1, .82, 0)
            elseif item.done then cells.name:SetTextColor(.45, .9, .45) cells.state:SetTextColor(.45, .9, .45)
            else cells.name:SetTextColor(.92, .92, .92) cells.state:SetTextColor(.78, .78, .78) end
        end,
        onEnter = function(row, item) ShowTip(row, item.tip) end,
        onClick = function(_, item) if item.view then Go(item.view) end end})

    -- Ansicht Erkunden (bis 09.12.2026 Navi › Erkunden): Stand links, Auswahl rechts, Orte mit Navi-Pfeil
    local exploreBox = CreateFrame("Frame", nil, panel)
    exploreBox:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, listY)
    exploreBox:SetSize(W, listH)
    local dropW = 200
    local exploreInfo = Kit:Text(exploreBox, "", "small", "soft", 0, -6, W - dropW - GAP, "line")
    local exploreFilter = Kit:Dropdown(exploreBox, {point = "TOPLEFT", x = W - dropW, y = 0, width = dropW,
        options = function() local X = Explore() return X and X.FilterOptions() or {} end,
        get = function() local X = Explore() return X and X:Filter() or "here" end,
        set = function(v) local X = Explore() if X then X:SetFilter(v) end end,
        onChange = function() UI:Refresh() end})
    local placeY = -(TB + GAP)
    local NAMEW, DISTW, GOW = 220, 110, 36
    local places = Kit:List(exploreBox, {x = 0, y = placeY, width = W, height = listH + placeY, rowHeight = P.rowH,
        columns = {{key = "name", title = "Ort", width = NAMEW, indent = 8},
            {key = "info", title = "Gebiet", width = W - 24 - NAMEW - DISTW - GOW - 36},
            {key = "dist", title = "Entfernung", width = DISTW, align = "RIGHT"},
            {key = "go", title = "", width = GOW, align = "CENTER"}},
        render = function(row, it, cells)
            cells.name:SetText(it.name) cells.name:SetTextColor(1, .82, 0)
            cells.info:SetText(it.info or "") cells.info:SetTextColor(.78, .78, .78)
            cells.dist:SetText(it.distText or "") cells.dist:SetTextColor(.92, .92, .92)
            cells.go:SetText("")
            if not row.navi and ONE.Widgets.NaviArrow then
                row.navi = ONE.Widgets:NaviArrow(row, 16, "CENTER", 0, 0, function(self)
                    if self.item and self.item.go then self.item.go() UI:Refresh() end
                end, function(self) return self.item and T("Navi zu %s", self.item.name) or nil end)
                if row.navi.ClearAllPoints then row.navi:ClearAllPoints() end
                row.navi:SetPoint("CENTER", cells.go, "CENTER", 0, 0)
            end
            if row.navi then row.navi.item = it if it.go then row.navi:Show() else row.navi:Hide() end end
        end,
        onEnter = function(row, it)
            local tip = {it.name, it.info}
            if it.zone then
                local missing = {}
                for _, p in ipairs(it.zone.places) do if not p.done then missing[#missing + 1] = p.name end end
                if #missing > 0 then tip[#tip + 1] = T("Fehlt noch: %s", table.concat(missing, ", ")) end
                if it.next then tip[#tip + 1] = T("Pfeil: zum nächsten fehlenden Ort (%s)", it.next) end
            end
            if it.go then tip[#tip + 1] = T("Grüner Pfeil: Navi dorthin") end
            ShowTip(row, tip)
        end})
    local exploreEmpty = ONE.Widgets:EmptyState(exploreBox, {x = 24, y = placeY - 30, width = W - 48, height = 130,
        parentWidth = W, parentHeight = listH}, "", "")

    -- Ansicht Baeume: drei Karten nebeneinander
    local treeBox = CreateFrame("Frame", nil, panel)
    treeBox:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, listY)
    treeBox:SetSize(W, listH)
    local cardW = math.floor((W - 2 * GAP) / 3)
    local cards = {}
    for i = 1, 3 do
        local w = (i == 3) and (W - 2 * (cardW + GAP)) or cardW
        local c = Kit:Card(treeBox, (i - 1) * (cardW + GAP), 0, w, listH, " ")
        c.spentText = Kit:Text(c, "", "small", "soft", PAD, c.bodyY, w - 2 * PAD, "line")
        c.rows = {}
        for j = 1, P.perks do c.rows[j] = InfoRow(c, PAD, c.bodyY - 22 - (j - 1) * P.perkH, w - 2 * PAD, P.perkH) end
        c.more = Kit:Text(c, "", "small", "soft", PAD, 0, w - 2 * PAD, "line")
        cards[i] = c
    end
    local treesEmpty = Kit:Text(treeBox, T("Die Bäume sind in diesem Spiel nicht lesbar."), "body", "soft", 0, -8, W, "wrap", 2)

    return function()
        -- Daten frisch, wenn die Seite gezeigt wird (hoechstens alle 5 Sekunden neu einlesen)
        local now = (type(GetTime) == "function" and GetTime()) or 0
        if not L.data or now - (L.scanAt or 0) > 5 then L:Scan() L.scanAt = now end
        local X = Explore()
        if L.view == "explore" and not X then L.view = "challenges" end
        if X then tabs.explore:Show() else tabs.explore:Hide() end
        if headerViews then
            local items = {{key = "challenges", label = "Herausforderungen", onClick = Go}}
            if X then items[#items + 1] = {key = "explore", label = "Erkunden", onClick = Go} end
            items[#items + 1] = {key = "trees", label = "Bäume", onClick = Go}
            UI:SetViews("legacy", items, L.view)
        end
        for id, b in pairs(tabs) do
            if id == L.view then if b.LockHighlight then b:LockHighlight() end
            elseif b.UnlockHighlight then b:UnlockHighlight() end
        end
        local st = L:Stand()
        if not st then
            earned:SetText(T("Nicht verfügbar"))
            mine:SetText("")
            note:SetText(T("Die Erfolge sind in diesem Spiel nicht lesbar."))
        else
            earned:SetText(T("%d von %d Legacy-Punkten verdient", st.done, st.total))
            if st.spent then mine:SetText(T("Diese Figur: %d ausgegeben, %d frei", st.spent, st.free))
            else mine:SetText("") end
            if st.free and st.free > 0 then mine:SetTextColor(1, .82, 0) else mine:SetTextColor(.92, .92, .92) end
            note:SetText(T("Höchstens %d je Figur – ausgeben im Klassisch-Fenster des Spiels.", L.CAP))
        end
        local rows = st and L:NextRows() or {}
        for i, b in ipairs(nextRows) do
            if rows[i] then b:Fill(rows[i], math.floor((nextW - 2 * PAD) * .55)) else b:Hide() end
        end
        nextEmpty:SetText(#rows == 0 and T("Gerade nichts in Reichweite – such dir unten eine Herausforderung aus.") or "")

        local showTrees, showExplore = L.view == "trees", L.view == "explore"
        if showTrees then treeBox:Show() else treeBox:Hide() end
        if showExplore then exploreBox:Show() else exploreBox:Hide() end
        if showTrees or showExplore then list.box:Hide() else
            list.box:Show()
            -- Spalte „Gilde“ nur, wenn jemand aus der Gilde seinen Stand teilt
            if list.headers.guild then list.headers.guild:SetText(#Share.Peers() > 0 and T("Gilde") or "") end
            list:SetItems(L:ChallengeRows())
            return
        end
        if showExplore then
            if exploreFilter.Refresh then exploreFilter:Refresh() end
            local items = X:Items()
            places:SetItems(items)
            local d = X.data
            exploreInfo:SetText(d and T("Azeroth entdecken: %d/%d Orte · %d/%d Gebiete", d.found, d.total, d.zonesDone, #d.zones) or "")
            if #items > 0 then exploreEmpty:Hide() return end
            local title, hint = T("Hier gibt es nichts mehr zu entdecken."),
                T("Oben rechts „Dieser Kontinent“ oder „Alle Gebiete“ wählen. Hauptstädte zählen für „Azeroth entdecken“ nicht.")
            if X:Filter() == "here" and not X:CurrentZone() then
                title = T("Dieses Gebiet zählt nicht für „Azeroth entdecken“.")
                hint = T("Hauptstädte, Dungeons und Instanzen zählen nicht. Oben rechts „Dieser Kontinent“ oder „Alle Gebiete“ wählen.")
            elseif X:Filter() ~= "here" then
                title = T("Alles entdeckt!")
                hint = T("Auf diesem Kontinent fehlt dir kein Ort mehr.")
            end
            exploreEmpty:SetContent(title, hint)
            exploreEmpty:Show()
            return
        end
        local tc = L:TreeCards()
        if #tc == 0 then treesEmpty:Show() else treesEmpty:Hide() end
        for i, c in ipairs(cards) do
            local t = tc[i]
            if not t then c:Hide() else
                c:Show()
                c.title:SetText(T(t.title))
                c.spentText:SetText(t.spent == 1 and T("1 Punkt ausgegeben") or T("%d Punkte ausgegeben", t.spent))
                local cw = c.cardWidth - 2 * PAD
                for j, b in ipairs(c.rows) do
                    if t.perks[j] then b:Fill(t.perks[j], 40) else b:Hide() end
                end
                local shown = math.min(#t.perks, P.perks)
                c.more:ClearAllPoints()
                c.more:SetPoint("TOPLEFT", c, "TOPLEFT", PAD, c.bodyY - 22 - shown * P.perkH - 4)
                c.more:SetWidth(cw)
                c.more:SetText(t.hidden > 0 and T("+ %d noch verborgen", t.hidden) or "")
            end
        end
    end
end

function L:IsShown()
    local UI = ONE.UI
    return UI and UI.frame and UI.frame.IsShown and UI.frame:IsShown() and UI.activeTab == "legacy" and true or false
end
function L:Open()
    local UI = ONE.UI
    if not (UI and UI.frame and UI.tabs and UI.tabs.legacy) then return nil end
    self.data = nil
    if not UI.frame:IsShown() then UI:Show() end
    UI:Navigate("legacy")
    return UI.frame
end
function L:Toggle()
    if self:IsShown() then ONE.UI.frame:Hide() return end
    self:Open()
end

-- Kachel auf der Startseite
local function Tile(_, body)
    local first = body:Text("", "body", "text")
    local second = body:Text("", "small", "soft")
    body:Action(T("Klassisch öffnen"), function() L:Open() end)
    return function()
        local d = L:Data()
        if not d then first:SetText(T("Nicht verfügbar")) second:SetText("") return end
        first:SetText(T("%d/%d Legacy-Punkte", d.done, d.total))
        local nxt = L:Next(1)[1]
        second:SetText(nxt and T("Als Nächstes: %s – %s", nxt.c.name, nxt.p.text) or T("Alle Herausforderungen auf einen Blick"))
    end
end

function L:Initialize()
    if self.ready then return end
    self.ready = true
    if ONE.RegisterSlash then
        local function Go() L:Toggle() end
        ONE:RegisterSlash("klassisch", Go, T("Klassisch (Legacy): Punkte, Herausforderungen und Bäume"))
        ONE:RegisterSlash("legacy", Go, T("Klassisch (Legacy): Punkte, Herausforderungen und Bäume"))
    end
    if ONE.UI and ONE.UI.AddTab and L.Available() then
        ONE.UI:AddTab("legacy", T("Klassisch"), function(panel) return L:Build(panel) end)
        -- Sprung direkt zu Erkunden (Leitfaden); „nav-explore“ war der alte Weg ueber das Navi
        if ONE.UI.AddAlias then
            local function ToExplore() L.view = "explore" end
            ONE.UI:AddAlias("legacy-explore", "legacy", ToExplore)
            ONE.UI:AddAlias("nav-explore", "legacy", ToExplore)
        end
    end
    if L.Available() then Share:Initialize() end
    if ONE.Kit and ONE.Kit.RegisterTile and L.Available() then
        ONE.Kit:RegisterTile("klassisch", {title = "KLASSISCH", order = 40, build = Tile})
    end
    if CreateFrame and L.Available() then
        local f = CreateFrame("Frame")
        pcall(f.RegisterEvent, f, "ACHIEVEMENT_EARNED")
        pcall(f.RegisterEvent, f, "PLAYER_ENTERING_WORLD")
        f:SetScript("OnEvent", function(_, event, id)
            if event == "ACHIEVEMENT_EARNED" then L:OnEarned(id) return end
            -- nach dem Einloggen einmal: Punkt frei?
            if L.loginChecked then return end
            L.loginChecked = true
            local CT = G("C_Timer")
            if CT and CT.After then CT.After(12, function() L:CheckFree() end) else L:CheckFree() end
        end)
        self.events = f
    end
end
