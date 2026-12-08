-- Guild Trip Berufe: Rezepte finden, die du noch nicht kannst (Nutzer 29.11.2026).
--  * Liste "Fehlt dir" auf der Berufe-Seite (Page.lua): je eigenem Beruf die Rezept-Gegenstaende, die du nicht
--    gelernt hast, mit Quelle (Haendler / Beute / Weltbeute / Truhe) und "Hinfuehren".
--  * Haendler merken: oeffnest du ein Haendlerfenster, merkt sich Guild Trip dessen Rezepte (Vorrang vor der
--    Grundliste aus pfQuest, auch fuer Forever-Aenderungen); mit "Rezepte teilen" auch fuer die Gilde.
--  * Hinweis unterwegs: in der Naehe eines Haendlers mit einem Rezept, das du JETZT lernen kannst -> Ton +
--    verschiebbares Hinweis-Fenster ueber der Figur (nie im Kampf, je Haendler einmal pro Sitzung) und eigenes
--    Symbol auf der Minimap. Haendlerfenster: fehlende Rezepte markiert. Tooltip: "Noch nicht gelernt".
-- Addons koennen Haendlerwaren NICHT aus der Ferne lesen – nur beim offenen Haendlerfenster (MERCHANT_SHOW).
local _, crafting = ...
local ONE = _G.ProjectONE
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end
local F = {alertRadius = 60, miniRadius = 600, alerted = {}, worldCache = {}, miniPool = {}, maxSeenVendors = 300}
crafting.Finder = F

-- SkillLine-Nummern der Berufe (Spieltabelle) <- Berufsname im Spiel (deutsch/englisch)
F.LINES = {
    ["Schmiedekunst"] = 164, ["Blacksmithing"] = 164, ["Lederverarbeitung"] = 165, ["Leatherworking"] = 165,
    ["Alchemie"] = 171, ["Alchemy"] = 171, ["Schneiderei"] = 197, ["Tailoring"] = 197,
    ["Ingenieurskunst"] = 202, ["Engineering"] = 202, ["Verzauberkunst"] = 333, ["Enchanting"] = 333,
    ["Kochkunst"] = 185, ["Cooking"] = 185, ["Erste Hilfe"] = 129, ["First Aid"] = 129,
    ["Bergbau"] = 186, ["Mining"] = 186,
}

local function Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b, c, d = pcall(fn, ...)
    if ok then return a, b, c, d end
end
local function Secret(v)
    if type(issecretvalue) ~= "function" then return false end
    local ok, s = pcall(issecretvalue, v)
    return ok and s == true
end
local function DB() return crafting.RecipeDB or {r = {}, n = {}, de = {}, en = {}} end
local function Nav() return ONE.ns and ONE.ns.nav end

function F:Store()
    local s = crafting.Recipes:Store()
    s.vendors = type(s.vendors) == "table" and s.vendors or {}
    s.finder = type(s.finder) == "table" and s.finder or {}
    local f = s.finder
    f.ignore = type(f.ignore) == "table" and f.ignore or {}
    return s, f
end
-- Schalter (Optionen › Berufe): Hinweis-Fenster, Ton, Minimap – Standard AN (nur Hinweise, greifen nicht ein)
function F:On(key)
    local _, f = self:Store()
    return f[key] ~= false
end
function F:Set(key, on) local _, f = self:Store() f[key] = on and true or false self:Rebuild() end

function F.Faction()
    local fac = Call(UnitFactionGroup, "player")
    return fac == "Alliance" and 1 or fac == "Horde" and 2 or 0
end
function F.NpcName(npc)
    local db, lang = DB(), ONE.Language and ONE:Language() or "de"
    local s = crafting.Recipes:Store()
    local seen = type(s.vendors) == "table" and s.vendors[npc]
    if seen and seen.name then return seen.name end
    return (lang == "en" and db.en[npc]) or db.de[npc] or db.en[npc] or T("Händler %d", npc)
end
-- Rezept-Gegenstand -> Zauber (rueckwaerts, einmal gebaut)
function F:ByItem()
    if self.byItem then return self.byItem end
    local idx = {}
    for sp, r in pairs(DB().r) do idx[r[1]] = sp end
    self.byItem = idx
    return idx
end

-- Eigene Berufe mit SkillLine: {{prof, line, skill, learned = {[spell] = true}}}
function F:MyProfessions()
    local out = {}
    for prof, data in pairs(crafting.Recipes:Mine()) do
        local line = tonumber(data.line) or self.LINES[prof]
        if line then out[#out + 1] = {prof = prof, line = line, skill = tonumber(data.skill) or 0, learned = data.recipes or {}} end
    end
    table.sort(out, function(a, b) return a.prof < b.prof end)
    return out
end
function F.Known(p, spell)
    if p.learned[spell] then return true end
    return Call(IsPlayerSpell, spell) == true
end

-- Quellen eines Rezepts: {{kind = "vendor", npc, name, map, x, y, limited, seen}, {kind = "drop", npc, chance, …},
--   {kind = "world"}, {kind = "chest"}}; Haendler der eigenen Fraktion zuerst, im Spiel gesehene vor Grundliste
-- Haendler, die nur waehrend eines Festes da sind (Spielermeldung 07.12.2026: „sind manche rezepte, die auf der
-- minimap angezeigt werden saisonal?“ – Lebkuchen/Eierpunsch, Kochen ab 1, zeigten das ganze Jahr ein Symbol bei den
-- Winterhauch-Haendlern). Symbol und Hinweis nur, solange das Fest laeuft (Nutzer: „zum fest selbst koennen sie ja
-- angezeigt werden“); in „Fehlt dir“ immer, mit Fest-Namen.
F.SEASONAL = {[13420] = "Winterhauchfest", [13429] = "Winterhauchfest", [13432] = "Winterhauchfest",
    [13433] = "Winterhauchfest", [13435] = "Winterhauchfest"}
-- Erkennung: 1) WoW-Kalender (Feiertag heute, Titel enthaelt ein Muster) – sobald der Kalender in diesem Monat
-- ueberhaupt Feiertage liefert, gilt nur er; 2) sonst die ueblichen Festtage (Monat, Tag) von–bis.
F.FESTS = {Winterhauchfest = {pat = {"winterhauch", "winter veil"}, from = {12, 15}, to = {1, 2}}}
F.FEST_CACHE = 300
local function InWindow(f, month, day)
    local v, a, b = month * 100 + day, f.from[1] * 100 + f.from[2], f.to[1] * 100 + f.to[2]
    if a <= b then return v >= a and v <= b end
    return v >= a or v <= b
end
function F.FestFromCalendar(f, today)
    local C = rawget(_G, "C_Calendar")
    if not (C and C.GetMonthInfo and C.GetNumDayEvents and C.GetDayEvent) then return nil end
    local info = Call(C.GetMonthInfo, 0)
    if type(info) ~= "table" or info.month ~= today.month or info.year ~= today.year then return nil end
    local anyHoliday, active = false, false
    for day = 1, tonumber(info.numDays) or 31 do
        for i = 1, tonumber((Call(C.GetNumDayEvents, 0, day))) or 0 do
            local e = Call(C.GetDayEvent, 0, day, i)
            if type(e) == "table" and e.calendarType == "HOLIDAY" and type(e.title) == "string" then
                anyHoliday = true
                if day == today.day then
                    local title = e.title:lower()
                    for _, pat in ipairs(f.pat) do if title:find(pat, 1, true) then active = true end end
                end
            end
        end
    end
    if not anyHoliday then return nil end
    return active
end
function F:FestActive(name)
    local f = F.FESTS[name]
    if not f then return false end
    local now = crafting.Recipes and crafting.Recipes.Now() or 0
    self.festCache = self.festCache or {}
    local c = self.festCache[name]
    if c and now - c.t < F.FEST_CACHE then return c.on end
    local today = Call(date, "*t")
    local on = false
    if type(today) == "table" then
        on = F.FestFromCalendar(f, today)
        if on == nil then on = InWindow(f, today.month, today.day) end
    end
    self.festCache[name] = {t = now, on = on}
    return on
end
function F:Sources(spell)
    local r = DB().r[spell]
    if not r then return {} end
    local out, have = {}, {}
    local fac = self.Faction()
    local s = self:Store()
    for npc, v in pairs(s.vendors) do
        if type(v) == "table" and type(v.items) == "table" and v.items[r[1]] ~= nil and (not v.fac or v.fac == 0 or fac == 0 or v.fac == fac) then
            out[#out + 1] = {kind = "vendor", npc = npc, name = v.name, map = v.map, x = v.x, y = v.y,
                limited = (tonumber(v.items[r[1]]) or -1) >= 0, seen = v.seen, by = v.by, season = F.SEASONAL[npc]}
            have[npc] = true
        end
    end
    for part in (r[4] or ""):gmatch("[^,]+") do
        local npc, star = part:match("^(%d+)(%*?)$")
        npc = tonumber(npc)
        local n = npc and DB().n[npc]
        if n and not have[npc] and (n[1] == 3 or n[1] == 0 or fac == 0 or n[1] == fac) then
            out[#out + 1] = {kind = "vendor", npc = npc, name = self.NpcName(npc), map = n[2], x = n[3] / 1000, y = n[4] / 1000,
                limited = star == "*", season = F.SEASONAL[npc]}
        end
    end
    for part in (r[5] or ""):gmatch("[^,]+") do
        local npc, chance = part:match("^(%d+):([%d%.]+)$")
        npc = tonumber(npc)
        local n = npc and DB().n[npc]
        if n then out[#out + 1] = {kind = "drop", npc = npc, name = self.NpcName(npc), chance = tonumber(chance),
            map = n[2], x = n[3] / 1000, y = n[4] / 1000} end
    end
    if r[6] == 1 then out[#out + 1] = {kind = "world"} end
    if r[7] == 1 then out[#out + 1] = {kind = "chest"} end
    return out
end

-- Was fehlt dir? {spell, item, prof, line, rank, canLearn, sources}; lernbare zuerst, dann nach Fertigkeit
function F:Missing(profFilter)
    local _, f = self:Store()
    local out = {}
    for _, p in ipairs(self:MyProfessions()) do
        if not profFilter or profFilter == p.prof then
            for spell, r in pairs(DB().r) do
                if r[2] == p.line and not f.ignore[spell] and not self.Known(p, spell) then
                    local src = self:Sources(spell)
                    if #src > 0 then
                        out[#out + 1] = {spell = spell, item = r[1], prof = p.prof, line = p.line, rank = r[3],
                            canLearn = r[3] <= p.skill, sources = src}
                    end
                end
            end
        end
    end
    table.sort(out, function(a, b)
        if a.canLearn ~= b.canLearn then return a.canLearn end
        if a.rank ~= b.rank then return a.rank < b.rank end
        return a.spell < b.spell
    end)
    return out
end

function F.SourceText(src)
    if src.kind == "vendor" then
        return T("Händler %s", src.name or "?") .. (src.limited and (" · " .. T("begrenzter Vorrat")) or "")
            .. (src.season and (" · " .. (F:FestActive(src.season) and T("%s – läuft gerade", T(src.season))
                or T("nur zum %s", T(src.season)))) or "")
    elseif src.kind == "drop" then
        return T("Beute von %s (%s %%)", src.name or "?", tostring(src.chance or "?"))
    elseif src.kind == "world" then return T("Weltbeute (selten, überall)")
    elseif src.kind == "chest" then return T("Truhen")
    end
    return "?"
end
function F.AreaName(map)
    local info = map and C_Map and Call(C_Map.GetMapInfo, map)
    return type(info) == "table" and info.name or nil
end

-- ===== Haendler merken (MERCHANT_SHOW) =====
function F:CaptureMerchant()
    if type(GetMerchantNumItems) ~= "function" then return nil end
    local guid = Call(UnitGUID, "npc")
    if type(guid) ~= "string" or Secret(guid) then return nil end
    local npc = tonumber(guid:match("^Creature%-%d+%-%d+%-%d+%-%d+%-(%d+)%-"))
    if not npc then return nil end
    local byItem = self:ByItem()
    local items, count = {}, 0
    for i = 1, tonumber((Call(GetMerchantNumItems))) or 0 do
        local itemID = tonumber((Call(GetMerchantItemID, i)))
        if itemID and byItem[itemID] then
            local avail
            if C_MerchantFrame and type(C_MerchantFrame.GetItemInfo) == "function" then
                local info = Call(C_MerchantFrame.GetItemInfo, i)
                avail = type(info) == "table" and info.numAvailable or nil
            else
                -- direkt per pcall: Call() liefert nur 4 Werte, der Vorrat ist der 5.
                if type(GetMerchantItemInfo) == "function" then
                    local ok, _, _, _, _, n = pcall(GetMerchantItemInfo, i)
                    if ok then avail = n end
                end
            end
            items[itemID] = tonumber(avail) or -1
            count = count + 1
        end
    end
    local s = self:Store()
    if count == 0 then
        -- Haendler ohne (bekannte) Rezepte: fruehere Eintraege dieses Haendlers stimmen nicht mehr
        if s.vendors[npc] and not s.vendors[npc].by then s.vendors[npc] = nil end
        return npc, 0
    end
    local nav, map, x, y = Nav()
    if nav and nav.Travel then map, x, y = nav.Travel.PlayerMapPosition() end
    s.vendors[npc] = {name = Call(UnitName, "npc"), map = map, x = x and math.floor(x * 1000 + .5) / 1000,
        y = y and math.floor(y * 1000 + .5) / 1000, fac = self.Faction(), seen = crafting.Recipes.Now(), items = items}
    self:Prune()
    if crafting.Share and crafting.Share.SendVendor and crafting.Share:IsSharing() then pcall(crafting.Share.SendVendor, crafting.Share, npc, s.vendors[npc]) end
    self:Rebuild()
    return npc, count
end
-- gesehene Haendler: hoechstens maxSeenVendors (aelteste raus), Gilden-Funde verfallen nach 30 Tagen
function F:Prune()
    local s = self:Store()
    local list, now = {}, crafting.Recipes.Now()
    for npc, v in pairs(s.vendors) do
        if type(v) ~= "table" or (v.by and now - (tonumber(v.seen) or 0) > crafting.Recipes.maxGuildAge) then s.vendors[npc] = nil
        else list[#list + 1] = {npc = npc, seen = tonumber(v.seen) or 0} end
    end
    if #list > self.maxSeenVendors then
        table.sort(list, function(a, b) return a.seen > b.seen end)
        for i = self.maxSeenVendors + 1, #list do s.vendors[list[i].npc] = nil end
    end
end
-- vom Gildenfunk (Share.lua): ein Mitglied hat einen Haendler gesehen
function F:SetGuildVendor(npc, v, from)
    local s = self:Store()
    local mine = s.vendors[npc]
    if mine and not mine.by and (tonumber(mine.seen) or 0) >= (tonumber(v.seen) or 0) then return false end
    v.by = from
    s.vendors[npc] = v
    self:Rebuild()
    return true
end

-- ===== Haendlerfenster: fehlende Rezepte markieren =====
function F:MarkMerchant()
    if type(MERCHANT_ITEMS_PER_PAGE) ~= "number" or not _G.MerchantFrame then return end
    local page = tonumber(_G.MerchantFrame.page) or 1
    local need = self:NeedSet()
    for i = 1, MERCHANT_ITEMS_PER_PAGE do
        local button = _G["MerchantItem" .. i .. "ItemButton"]
        if button then
            local itemID = tonumber((Call(GetMerchantItemID, (page - 1) * MERCHANT_ITEMS_PER_PAGE + i)))
            local mark = itemID and need[itemID]
            if mark and not button.gtRecipe then
                local t = button:CreateTexture(nil, "OVERLAY", nil, 7)
                t:SetSize(16, 16)
                t:SetPoint("TOPRIGHT", button, "TOPRIGHT", 3, 3)
                t:SetTexture("Interface\\AddOns\\ONE_Crafting\\Textures\\RecipeMark.tga")
                button.gtRecipe = t
            end
            if button.gtRecipe then
                if mark then button.gtRecipe:Show() button.gtRecipe:SetVertexColor(mark == "now" and 1 or .6, mark == "now" and 1 or .6, mark == "now" and 1 or .6)
                else button.gtRecipe:Hide() end
            end
        end
    end
end
-- itemID -> "now" (jetzt lernbar) | "later" (Fertigkeit fehlt noch)
function F:NeedSet()
    if self.need then return self.need end
    local need = {}
    for _, e in ipairs(self:Missing()) do need[e.item] = e.canLearn and "now" or "later" end
    self.need = need
    return need
end

-- ===== Tooltip: Rezept gelernt? =====
function F:OnTooltip(tt, data)
    local itemID = type(data) == "table" and tonumber(data.id)
    if not itemID and tt and tt.GetItem then
        local _, link = Call(tt.GetItem, tt)
        itemID = type(link) == "string" and tonumber(link:match("item:(%d+)"))
    end
    local spell = itemID and self:ByItem()[itemID]
    if not spell then return false end
    local r = DB().r[spell]
    for _, p in ipairs(self:MyProfessions()) do
        if p.line == r[2] then
            if self.Known(p, spell) then tt:AddLine(T("Guild Trip: schon gelernt"), .5, .5, .5)
            elseif r[3] <= p.skill then tt:AddLine(T("Guild Trip: noch nicht gelernt – kannst du jetzt lernen"), .4, 1, .4)
            else tt:AddLine(T("Guild Trip: noch nicht gelernt (ab Fertigkeit %d, du hast %d)", r[3], p.skill), 1, .82, 0) end
            if tt.Show then tt:Show() end
            return true
        end
    end
    return false
end
function F:HookTooltips()
    local function Hook(tt, data) pcall(F.OnTooltip, F, tt, data) end
    local TDP, E = rawget(_G, "TooltipDataProcessor"), rawget(_G, "Enum")
    if TDP and TDP.AddTooltipPostCall and E and E.TooltipDataType and E.TooltipDataType.Item then
        TDP.AddTooltipPostCall(E.TooltipDataType.Item, function(tt, data)
            if tt == rawget(_G, "GameTooltip") or tt == rawget(_G, "ItemRefTooltip") then Hook(tt, data) end
        end)
        return
    end
    for _, tt in ipairs({rawget(_G, "GameTooltip"), rawget(_G, "ItemRefTooltip")}) do
        if tt and tt.HookScript then tt:HookScript("OnTooltipSetItem", function(t) Hook(t) end) end
    end
end

-- ===== Haendler in der Naehe: Hinweis-Fenster, Ton, Minimap =====
-- Haendler mit jetzt lernbaren Rezepten: {{npc, name, map, x, y, entries = {…}, limited}}
function F:Targets()
    if self.targets then return self.targets end
    local byNpc, list = {}, {}
    for _, e in ipairs(self:Missing()) do
        if e.canLearn then
            for _, src in ipairs(e.sources) do
                if src.kind == "vendor" and src.map and src.x and not (src.season and not self:FestActive(src.season)) then
                    local t = byNpc[src.npc]
                    if not t then
                        t = {npc = src.npc, name = src.name, map = src.map, x = src.x, y = src.y, entries = {}}
                        byNpc[src.npc] = t
                        list[#list + 1] = t
                    end
                    t.entries[#t.entries + 1] = {spell = e.spell, item = e.item, prof = e.prof, rank = e.rank, limited = src.limited}
                end
            end
        end
    end
    self.targets = list
    return list
end
function F:Rebuild()
    self.targets, self.need = nil, nil
    if self.pins then for _, pin in ipairs(self.miniPool) do pin:Hide() end end
    self.miniSig = nil
end

function F:World(t)
    local key = t.map .. ":" .. t.x .. ":" .. t.y
    local w = self.worldCache[key]
    if w == nil then
        local nav = Nav()
        local c, x, y
        if nav and nav.Travel then c, x, y = nav.Travel.World(t.map, t.x, t.y) end
        w = c and {c, x, y} or false
        self.worldCache[key] = w
    end
    return w or nil
end
function F.InCombat()
    return Call(InCombatLockdown) == true or Call(UnitAffectingCombat, "player") == true
end

-- alle 2 s: naechster Haendler im Umkreis -> Hinweis (einmal je Haendler und Sitzung)
function F:Check()
    if not (ONE.IsEnabled and ONE:IsEnabled("crafting")) then return end
    if not (self:On("popup") or self:On("sound")) then return end
    if self.InCombat() then return end
    local nav = Nav()
    if not (nav and nav.Travel) then return end
    local pc, px, py = nav.Travel.PlayerWorld()
    if not pc then return end
    local best, bestD
    for _, t in ipairs(self:Targets()) do
        if not self.alerted[t.npc] then
            local w = self:World(t)
            if w and w[1] == pc then
                local d = math.sqrt((w[2] - px) ^ 2 + (w[3] - py) ^ 2)
                if d <= self.alertRadius and (not bestD or d < bestD) then best, bestD = t, d end
            end
        end
    end
    if not best then return end
    self.alerted[best.npc] = true
    if self:On("sound") and ONE.Sound and ONE.Sound.PlayAlert then pcall(ONE.Sound.PlayAlert, ONE.Sound, "notify") end
    if self:On("popup") then self:ShowAlert(best, bestD) end
    return best
end

F.LOOK = {
    id = "recipeAlert", title = "Rezept-Hinweis: Aussehen", key = "look",
    store = function() local _, f = F:Store() return f end,
    presets = {{value = "standard", bg = "glass", text = "Standard", tooltip = "Rezept, Händler und Entfernung."}},
    defaultPreset = "standard", defaultBg = "glass",
    roles = {
        {key = "title", label = "Überschrift", default = {1, .82, 0}},
        {key = "text", label = "Text", default = {.9, .9, .9}},
    },
    onChange = function() F:ApplyLook() end,
}
function F:ApplyLook()
    local a = self.alert
    if not (a and ONE.WindowLook) then return end
    local WL = ONE.WindowLook
    if WL.ApplyBg and a.bg then pcall(WL.ApplyBg, self.LOOK, a.bg) end
    if WL.Color then
        local r, g, b = WL.Color(self.LOOK, "title")
        if r then a.title:SetTextColor(r, g, b) end
        r, g, b = WL.Color(self.LOOK, "text")
        if r then for _, l in ipairs(a.lines) do l:SetTextColor(r, g, b) end end
    end
end

function F:BuildAlert()
    if self.alert then return self.alert end
    local f = CreateFrame("Frame", "GuildTripRecipeAlert", UIParent)
    f:SetSize(300, 112)
    f:SetFrameStrata("MEDIUM")
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(w) w:StartMoving() end)
    f:SetScript("OnDragStop", function(w)
        w:StopMovingOrSizing()
        local _, st = F:Store()
        local x, y = w:GetCenter()
        local ux, uy = UIParent:GetCenter()
        if x and ux then st.pos = {math.floor(x - ux + .5), math.floor(y - uy + .5)} end
    end)
    f.bg = f:CreateTexture(nil, "BACKGROUND")
    f.bg:SetAllPoints()
    f.bg:SetColorTexture(.10, .13, .19, .72)
    f.icon = f:CreateTexture(nil, "ARTWORK")
    f.icon:SetSize(32, 32)
    f.icon:SetPoint("TOPLEFT", f, "TOPLEFT", 10, -10)
    f.title = f:CreateFontString(nil, "OVERLAY", "GTFont_GameFontNormal")
    f.title:SetPoint("TOPLEFT", f, "TOPLEFT", 50, -10)
    f.title:SetWidth(240)
    f.title:SetJustifyH("LEFT")
    f.lines = {}
    for i = 1, 3 do
        local l = f:CreateFontString(nil, "OVERLAY", "GTFont_GameFontHighlightSmall")
        l:SetPoint("TOPLEFT", f, "TOPLEFT", 50, -14 - i * 15)
        l:SetWidth(240)
        l:SetJustifyH("LEFT")
        if ONE.Fit and ONE.Fit.Line then ONE.Fit:Line(l) end
        f.lines[i] = l
    end
    f.guide = ONE.Widgets:Button(f, T("Hinführen"), 110, 22, "BOTTOMLEFT", 50, 8, function()
        local t = f.target
        local nav = ONE.modules and ONE.modules.nav
        if t and nav and nav.PointTo then nav:PointTo(t.name, t.map, t.x, t.y, {service = true}) end
        f:Hide()
    end)
    f.close = ONE.Widgets:Button(f, T("Schließen"), 90, 22, "BOTTOMRIGHT", -10, 8, function() f:Hide() end)
    -- Zahnrad nur beim Drueberfahren, Rechtsklick-Menue (Regel fuer alle Zusatzfenster)
    local gear = CreateFrame("Button", nil, f)
    gear:SetSize(16, 16)
    gear:SetPoint("TOPRIGHT", f, "TOPRIGHT", -6, -6)
    local gi = gear:CreateTexture(nil, "ARTWORK")
    gi:SetAllPoints()
    gi:SetTexture("Interface\\Buttons\\UI-OptionsButton")
    gear:SetScript("OnClick", function() if ONE.WindowLook and ONE.WindowLook.Toggle then ONE.WindowLook:Toggle(F.LOOK, f) end end)
    if ONE.WindowLook and ONE.WindowLook.Attach then
        ONE.WindowLook:Attach(f, gear, {def = F.LOOK, frameClick = true, title = "Rezept-Hinweis", category = "crafting",
            settings = {"crafting.finderPopup", "crafting.finderSound", "crafting.finderMinimap"}, menu = function()
                return {
                    {text = "Nicht mehr für diese Rezepte", func = function()
                        local _, st = F:Store()
                        for _, e in ipairs(f.target and f.target.entries or {}) do st.ignore[e.spell] = true end
                        F:Rebuild()
                        f:Hide()
                    end},
                    {text = "Ton", checked = function() return F:On("sound") end, func = function() F:Set("sound", not F:On("sound")) end},
                }
            end})
    end
    f:SetScript("OnUpdate", function(w, el)
        w.left = (w.left or 0) - el
        if w.left <= 0 and not (w.IsMouseOver and w:IsMouseOver()) then w:Hide() end
    end)
    f:Hide()
    self.alert = f
    self:ApplyLook()
    return f
end

function F:ShowAlert(t, dist)
    local f = self:BuildAlert()
    local _, st = self:Store()
    f:ClearAllPoints()
    if type(st.pos) == "table" then f:SetPoint("CENTER", UIParent, "CENTER", st.pos[1], st.pos[2])
    else f:SetPoint("CENTER", UIParent, "CENTER", 0, 170) end  -- ueber der Figur
    f.target = t
    local R = crafting.Recipes
    local first = t.entries[1]
    local icon = C_Item and Call(C_Item.GetItemIconByID, first.item)
    f.icon:SetTexture(icon or "Interface\\Icons\\INV_Scroll_03")
    f.title:SetText(#t.entries > 1 and T("%d Rezepte für dich", #t.entries) or T("Rezept für dich"))
    for i, l in ipairs(f.lines) do l:SetText("") end
    local limited = false
    for i, e in ipairs(t.entries) do
        if e.limited then limited = true end
        if i <= 2 then
            f.lines[i]:SetText((R:ItemLink(e.item) or R:ItemName(e.item) or R:Name(e.spell)) .. "  |cffaaaaaa(" .. e.prof .. " " .. e.rank .. ")|r")
        end
    end
    if #t.entries > 2 then f.lines[2]:SetText(f.lines[2]:GetText() .. T("  … +%d", #t.entries - 2)) end
    f.lines[3]:SetText(T("%s · %d m", t.name or "?", math.floor((dist or 0) * .9144 + .5))
        .. (limited and (" · " .. T("begrenzter Vorrat, evtl. ausverkauft")) or ""))
    f.left = 20
    f:Show()
    return f
end

-- Minimap: eigenes Symbol bei Haendlern mit Rezepten fuer dich (gleiche Rechnung wie die Questgeber-Symbole)
function F:RefreshMinimap()
    local mm = _G.Minimap
    local nav = Nav()
    local function HideAll() self.miniSig = nil for _, pin in ipairs(self.miniPool) do pin:Hide() end end
    if not (mm and nav and nav.Travel and nav.QuestPins) or not self:On("minimap") or not ONE:IsEnabled("crafting") then return HideAll() end
    local targets = self:Targets()
    if #targets == 0 then return HideAll() end
    local pc, px, py = nav.Travel.PlayerWorld()
    if not pc then return HideAll() end
    local rotate = type(GetCVar) == "function" and GetCVar("rotateMinimap") == "1"
    local facing = rotate and nav.Travel.Facing() or nil
    local size, diameter = mm:GetWidth(), nav.QuestPins:Diameter()
    local sig = ("%s:%.1f:%.1f:%.2f:%.0f:%.0f:%d"):format(tostring(pc), px, py, facing or -1, size or 0, diameter or 0, #targets)
    if self.miniSig == sig then return end
    self.miniSig = sig
    local n = 0
    for _, t in ipairs(targets) do
        local w = self:World(t)
        local sx, sy
        if w then sx, sy = nav.QuestPins.MinimapOffset({pc, px, py}, w, diameter, size, facing) end
        if sx then
            n = n + 1
            local pin = self.miniPool[n]
            if not pin then
                pin = CreateFrame("Frame", nil, mm)
                pin:SetSize(14, 14)
                pin:EnableMouse(true)
                pin.icon = pin:CreateTexture(nil, "ARTWORK")
                pin.icon:SetAllPoints()
                pin.icon:SetTexture("Interface\\AddOns\\ONE_Crafting\\Textures\\RecipeMark.tga")
                pin:SetScript("OnEnter", function(p)
                    if not (GameTooltip and p.target) then return end
                    GameTooltip:SetOwner(p, "ANCHOR_RIGHT")
                    GameTooltip:SetText(p.target.name or "?", 1, .82, 0)
                    for i, e in ipairs(p.target.entries) do
                        if i > 6 then break end
                        GameTooltip:AddLine((crafting.Recipes:ItemName(e.item) or crafting.Recipes:Name(e.spell))
                            .. (e.limited and (" " .. T("(begrenzt)")) or ""), 1, 1, 1)
                    end
                    GameTooltip:AddLine(T("Klick: Navi starten"), .6, .8, 1)
                    GameTooltip:Show()
                end)
                pin:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
                pin:SetScript("OnMouseUp", function(p, button)
                    local navi = ONE.modules and ONE.modules.nav
                    local t2 = p.target
                    if button == "LeftButton" and t2 and navi and navi.PointTo then navi:PointTo(t2.name, t2.map, t2.x, t2.y, {service = true}) end
                end)
                self.miniPool[n] = pin
            end
            pin.target = t
            local lim = false
            for _, e in ipairs(t.entries) do if e.limited then lim = true end end
            pin.icon:SetVertexColor(lim and 1 or .55, lim and .55 or 1, lim and .2 or .45)  -- begrenzt = orange, sonst gruen
            pin:SetFrameLevel((mm.GetFrameLevel and mm:GetFrameLevel() or 1) + 6)
            pin:ClearAllPoints()
            pin:SetPoint("CENTER", mm, "CENTER", sx, sy)
            pin:Show()
        end
    end
    for i = n + 1, #self.miniPool do self.miniPool[i]:Hide() end
end

-- Beute: ein Rezept fuer dich faellt dir zu -> dasselbe Hinweis-Fenster
function F:OnLoot(msg)
    if not self:On("popup") or Secret(msg) or type(msg) ~= "string" then return end
    -- nur eigene Beute (Vorlagen des Spiels ueber ONE.GameText; kennt das Spiel sie nicht, wird nicht gefiltert)
    local GT = ONE.GameText
    if GT and GT.Global("LOOT_ITEM_SELF") then
        local mine = false
        for _, name in ipairs({"LOOT_ITEM_SELF", "LOOT_ITEM_SELF_MULTIPLE", "LOOT_ITEM_PUSHED_SELF", "LOOT_ITEM_PUSHED_SELF_MULTIPLE"}) do
            if GT.Match(name, msg) then mine = true break end
        end
        if not mine then return end
    end
    local itemID = tonumber(msg:match("|Hitem:(%d+)"))
    local spell = itemID and self:ByItem()[itemID]
    if not spell then return end
    local r = DB().r[spell]
    for _, p in ipairs(self:MyProfessions()) do
        if p.line == r[2] and not self.Known(p, spell) then
            local f = self:ShowAlert({name = T("Beute"), entries = {{spell = spell, item = itemID, prof = p.prof, rank = r[3]}}}, 0)
            f.lines[3]:SetText(r[3] <= p.skill and T("Noch nicht gelernt – jetzt im Rucksack benutzen.")
                or T("Noch nicht gelernt – ab Fertigkeit %d (du hast %d).", r[3], p.skill))
            f.guide:Hide()
            if self:On("sound") and ONE.Sound and ONE.Sound.PlayAlert then pcall(ONE.Sound.PlayAlert, ONE.Sound, "notify") end
            return true
        end
    end
end

function F:Initialize()
    if ONE.RegisterFeature then
        local function Def(key, label, tooltip)
            ONE:RegisterFeature("crafting.finder" .. key:gsub("^%l", string.upper), {module = "crafting", section = "Rezepte finden",
                label = label, tooltip = tooltip, get = function() return F:On(key) end, set = function(on) F:Set(key, on) end})
        end
        Def("popup", "Hinweis-Fenster bei Rezepten für dich",
            "Kommst du an einem Händler vorbei, der ein Rezept hat, das du jetzt lernen kannst, erscheint ein verschiebbares Fenster über deiner Figur (nie im Kampf, je Händler einmal pro Sitzung). Auch bei Beute.")
        Def("sound", "Ton bei Rezepten für dich", "Kurzer Glockenton zum Hinweis-Fenster.")
        Def("minimap", "Händler mit Rezepten auf der Minimap", "Eigenes Symbol auf der Minimap: grün = Rezept für dich, orange = begrenzter Vorrat.")
    end
    self:Prune()
    self:HookTooltips()
    local ev = CreateFrame("Frame")
    for _, e in ipairs({"MERCHANT_SHOW", "MERCHANT_UPDATE", "CHAT_MSG_LOOT", "PLAYER_REGEN_ENABLED", "SKILL_LINES_CHANGED"}) do
        pcall(ev.RegisterEvent, ev, e)
    end
    ev:SetScript("OnEvent", function(_, event, msg)
        if not (ONE.IsEnabled and ONE:IsEnabled("crafting")) then return end
        if event == "MERCHANT_SHOW" then pcall(F.CaptureMerchant, F) pcall(F.MarkMerchant, F)
        elseif event == "MERCHANT_UPDATE" then pcall(F.MarkMerchant, F)
        elseif event == "CHAT_MSG_LOOT" then pcall(F.OnLoot, F, msg)
        else F:Rebuild() end
    end)
    if type(hooksecurefunc) == "function" and type(rawget(_G, "MerchantFrame_UpdateMerchantInfo")) == "function" then
        hooksecurefunc("MerchantFrame_UpdateMerchantInfo", function() pcall(F.MarkMerchant, F) end)
    end
    if C_Timer and C_Timer.NewTicker then
        self.ticker = C_Timer.NewTicker(2, function() pcall(F.Check, F) end)
        self.miniTicker = C_Timer.NewTicker(.2, function() pcall(F.RefreshMinimap, F) end)
    end
    if ONE.RegisterSlash then
        ONE:RegisterSlash("rezepte", function()
            local list = F:Missing()
            local now = 0
            for _, e in ipairs(list) do if e.canLearn then now = now + 1 end end
            ONE:Print(T("Rezepte finden: %d fehlen dir, %d davon kannst du jetzt lernen. Händler mit Rezepten für dich: %d.",
                #list, now, #F:Targets()))
        end, T("Fehlende Rezepte: Anzahl zeigen"))
    end
end
