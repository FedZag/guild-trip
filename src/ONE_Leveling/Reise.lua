-- Guild Trip Quest-Fuehrung: Buch „Deine Reise“ (06.12.2026).
-- Ein Fenster mit der ganzen Levelreise dieser Figur, als Kapitel auf einer Seite zum Scrollen:
--   Kopf (Name in Klassenfarbe, Klasse, Stufe, unterwegs seit, Spielzeit), „Deine Route“ (Gebiete in der
--   Reihenfolge des ersten Besuchs), „Deine Stufen“ (schnellste, langsamste, Schnitt), „Dungeons“, „In Zahlen“.
-- Daten: Bilanz s.trip aus dem Reisetagebuch (Journal.lua). Oeffnen: /trip reise, Knopf in Leveln › Tagebuch
-- und einmal von selbst bei Stufe 60 (Schalter in Optionen › Leveln, Standard an) – mit der Klassen-Melodie.
-- „Im Gildenchat teilen“ schickt EINE Zeile – nur auf Klick (Forever blockt Chat ohne Tastendruck/Klick).
local _, lev = ...
local ONE = _G.ProjectONE
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end

local R = {DELAY = 4, MAX = 60, W = 470, H = 560}
lev.Reise = R

local function Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local r = {pcall(fn, ...)}
    if r[1] then return unpack(r, 2, math.max(2, table.maxn(r))) end return nil
end
local function G(name) return rawget(_G, name) end
-- geheime Werte (im Kampf) nicht anfassen
local function Plain(v)
    local J = lev.Journal
    if J and J.Plain then return J.Plain(v) end
    return v
end
local function Date(fmt, t)
    local dateFn = G("date") or (os and os.date)
    return (dateFn and type(t) == "number") and dateFn(fmt, t) or "?"
end
local function Trip() return lev.Journal:Store().trip end

-- ===== Texte =====
-- lange Dauer: "4 Tage 3 Std." (dative: "in 4 Tagen 3 Std." fuer den Satz im Gildenchat)
function R.Long(secs, dative)
    secs = math.max(0, math.floor(tonumber(secs) or 0))
    local days = math.floor(secs / 86400)
    if days == 0 then return lev.Journal.Duration(secs) end
    local h = math.floor(secs % 86400 / 3600)
    if days == 1 then return T("1 Tag %d Std.", h) end
    return dative and T("%d Tagen %d Std.", days, h) or T("%d Tage %d Std.", days, h)
end

-- nur echte Gebiete (Kartentyp "Zone"), keine Dungeon-/Hoehlen-Karten
function R.IsRouteZone(map)
    local C = G("C_Map")
    local info = map and C and Call(C.GetMapInfo, map)
    local t = type(info) == "table" and info.mapType
    return not (type(t) == "number" and t ~= 3)
end

-- Gebiete in der Reihenfolge des ersten Besuchs, mit Zeit dort
function R:Route()
    local tr, out = Trip(), {}
    for _, z in ipairs(tr.zoneOrder) do
        if type(z) == "table" and z.map and R.IsRouteZone(z.map) then
            out[#out + 1] = {map = z.map, zone = z.zone or lev.Journal.ZoneName(z.map) or "?", level = z.level, t = z.t,
                secs = tonumber(tr.zoneSecs[z.map])}
        end
    end
    return out
end

-- schnellste/langsamste Stufe und Schnitt (nur ganz gemessene Stufen)
function R:LevelStats()
    local tr = Trip()
    local fast, slow, sum, n
    for level, secs in pairs(tr.levelTook) do
        level, secs = tonumber(level), tonumber(secs)
        if level and secs and secs > 0 then
            n, sum = (n or 0) + 1, (sum or 0) + secs
            if not fast or secs < fast.secs or (secs == fast.secs and level < fast.level) then fast = {level = level, secs = secs} end
            if not slow or secs > slow.secs or (secs == slow.secs and level < slow.level) then slow = {level = level, secs = secs} end
        end
    end
    return {fastest = fast, slowest = slow, avg = n and sum / n or nil, n = n or 0}
end

-- Quests: eigene Zaehlung oder die von WoW (enthaelt auch die Zeit vor dem Tagebuch) – die groessere
function R:Quests()
    local own = Trip().quests or 0
    local wow = lev.Journal.CompletedTotal and lev.Journal.CompletedTotal()
    return math.max(own, tonumber(wow) or 0)
end

function R:Header()
    local tr = Trip()
    local name = Plain(Call(G("UnitName"), "player"))
    name = type(name) == "string" and name or "?"
    local cls, classFile = Call(G("UnitClass"), "player")
    cls, classFile = Plain(cls), Plain(classFile)
    local lvl = Plain(Call(G("UnitLevel"), "player"))
    local colors = G("RAID_CLASS_COLORS")
    local c = type(classFile) == "string" and type(colors) == "table" and colors[classFile]
    local hex = c and (c.colorStr or (c.r and ("ff%02x%02x%02x"):format(math.floor(c.r * 255 + .5), math.floor(c.g * 255 + .5), math.floor(c.b * 255 + .5))))
    local nameText = hex and ("|c" .. hex .. name .. "|r") or name
    local l2 = (type(lvl) == "number" and T("Stufe %d", lvl) or "") .. (type(cls) == "string" and ((type(lvl) == "number" and " " or "") .. cls) or "")
    local l3 = T("Unterwegs seit %s", Date("%d.%m.%Y", tr.started)) .. "  ·  " .. T("Spielzeit: %s", R.Long(tr.playSecs))
    return nameText, l2, l3
end

-- Kapitel als Zeilen: {kind = "head"|"text"|"soft", text = ...}
function R:Chapters()
    local J, tr = lev.Journal, Trip()
    local rows = {}
    local function Head(text) rows[#rows + 1] = {kind = "head", text = text} end
    local function Line(text, kind) rows[#rows + 1] = {kind = kind or "text", text = text} end

    Head(T("Deine Route"))
    local route = self:Route()
    if #route == 0 then Line(T("Noch keine Gebiete aufgeschrieben."), "soft") end
    for i, z in ipairs(route) do
        local parts = {}
        if z.level then parts[#parts + 1] = T("mit Stufe %d", z.level) end
        if z.secs and z.secs >= 60 then parts[#parts + 1] = T("%s dort", J.Duration(z.secs)) end
        Line(i .. ". " .. z.zone .. (#parts > 0 and ("  |cff9d9d9d· " .. table.concat(parts, " · ") .. "|r") or ""))
    end

    Head(T("Deine Stufen"))
    local st = self:LevelStats()
    if st.n == 0 then
        Line(T("Noch keine ganze Stufe gemessen – die Messung beginnt beim nächsten Stufenaufstieg."), "soft")
    else
        Line(T("Am schnellsten: Stufe %d in %s", st.fastest.level, J.Duration(st.fastest.secs)))
        if st.n > 1 then Line(T("Am längsten: Stufe %d in %s", st.slowest.level, J.Duration(st.slowest.secs))) end
        Line(T("Im Schnitt: %s pro Stufe (%d Stufen gemessen)", J.Duration(st.avg), st.n))
    end
    if tr.levelAt[R.MAX] then Line(T("Stufe %d erreicht am %s", R.MAX, Date("%d.%m.%Y", tr.levelAt[R.MAX]))) end

    Head(T("Dungeons"))
    local dg = tr.dungeons
    if (dg.count or 0) == 0 then
        Line(T("Noch kein Dungeon abgeschlossen."), "soft")
    else
        Line(T("Abgeschlossen: %d", dg.count))
        if dg.first then Line(T("Der erste: %s am %s", dg.first.name or "?", Date("%d.%m.%Y", dg.first.t))) end
        if dg.best and dg.best.secs then Line(T("Schnellster Lauf: %s in %s", dg.best.name or "?", J.Duration(dg.best.secs))) end
    end

    Head(T("In Zahlen"))
    Line(T("Quests abgegeben: %s", J.Num(self:Quests())))
    Line(T("Gold verdient: %s", J.Money(tr.moneyEarned or 0)))
    Line(T("Tode: %d", tr.deaths or 0))
    Line(T("Gebiete besucht: %d", #route))
    Line(T("Spielzeit: %s", R.Long(tr.playSecs)))
    return rows
end

-- Eine Zeile fuer den Gildenchat (ohne Farbcodes)
function R:ShareLine()
    local tr = Trip()
    local lvl = Plain(Call(G("UnitLevel"), "player"))
    lvl = type(lvl) == "number" and lvl or 1
    return T("[Guild Trip] Meine Reise: Stufe %d in %s Spielzeit, %d Quests, %d Gebiete.",
        lvl, R.Long(tr.playSecs, true), self:Quests(), #self:Route())
end

-- Nur aus dem Klick auf „Im Gildenchat teilen“
function R:Share()
    if not Call(G("IsInGuild")) then return false end
    lev.Journal:FlushTime()
    Call(G("SendChatMessage"), self:ShareLine(), "GUILD")
    return true
end

-- ===== Aussehen (Zahnrad nur beim Drueberfahren, Rechtsklick-Menue – Regel fuer alle Zusatzfenster) =====
local function DB() return lev.Guide:DB() end
R.LOOK = {
    id = "reise", title = "Deine Reise: Aussehen", key = "reiseLook",
    store = function() return DB() end,
    defaultBg = "none",
    roles = {{key = "head", label = "Überschriften", default = {1, .82, 0}}, {key = "text", label = "Text", default = {.9, .9, .9}}},
    scale = {get = function() return DB().reiseFont or 1 end, set = function(v)
        DB().reiseFont = math.max(.8, math.min(1.5, math.floor(v * 20 + .5) / 20))
        R:Render()
    end, step = .05},
    onChange = function() R:Render() end,
}

-- ===== Fenster =====
local function Label(parent, font, role)
    local fs = parent:CreateFontString(nil, "OVERLAY", font)
    if fs.SetJustifyH then fs:SetJustifyH("LEFT") end
    if ONE.Themes and ONE.Themes.RegisterText then ONE.Themes:RegisterText(fs, role or "text") end
    return fs
end

function R:Frame()
    if self.frame then return self.frame end
    local W, H = self.W, self.H
    local f = CreateFrame("Frame", "GuildTripReise", UIParent)
    f:SetSize(W, H)
    f:SetPoint("CENTER", UIParent, "CENTER", 0, 30)
    if f.SetFrameStrata then f:SetFrameStrata("DIALOG") end
    if f.SetToplevel then f:SetToplevel(true) end
    if f.SetMovable then f:SetMovable(true) end
    if f.SetClampedToScreen then f:SetClampedToScreen(true) end
    if f.EnableMouse then f:EnableMouse(true) end
    if f.RegisterForDrag then f:RegisterForDrag("LeftButton") end
    f:SetScript("OnDragStart", function(w) w:StartMoving() end)
    f:SetScript("OnDragStop", function(w) w:StopMovingOrSizing() end)
    local bg = f:CreateTexture(nil, "BACKGROUND", nil, -7)
    bg:SetPoint("TOPLEFT", f, "TOPLEFT", 4, -4)
    bg:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -4, 4)
    bg:SetColorTexture(.04, .08, .13, 1)
    f.title = Label(f, "GTFont_GameFontNormal", "accent")
    f.title:SetPoint("TOPLEFT", f, "TOPLEFT", 18, -14)
    f.title:SetText(T("DEINE REISE"))
    ONE.Widgets:CloseButton(f, "TOPRIGHT", -4, -4, function() f:Hide() end)
    -- Kopf: Name, Stufe und Klasse, unterwegs seit
    f.name = Label(f, "GTFont_GameFontNormalLarge", "text")
    f.name:SetPoint("TOPLEFT", f, "TOPLEFT", 18, -38)
    f.name:SetWidth(W - 36)
    f.class = Label(f, "GTFont_GameFontHighlight", "text")
    f.class:SetPoint("TOPLEFT", f, "TOPLEFT", 18, -62)
    f.class:SetWidth(W - 36)
    f.since = Label(f, "GTFont_GameFontHighlightSmall", "soft")
    f.since:SetPoint("TOPLEFT", f, "TOPLEFT", 18, -82)
    f.since:SetWidth(W - 36)
    local rule = f:CreateTexture(nil, "ARTWORK")
    rule:SetPoint("TOPLEFT", f, "TOPLEFT", 14, -102)
    rule:SetSize(W - 28, 1)
    rule:SetColorTexture(1, .82, 0, .35)
    -- Kapitel: eine Seite zum Scrollen
    local ok, scroll = pcall(CreateFrame, "ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
    if not ok or not scroll then scroll = CreateFrame("ScrollFrame", nil, f) end
    scroll:SetPoint("TOPLEFT", f, "TOPLEFT", 18, -110)
    scroll:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -36, 46)
    local child = CreateFrame("Frame", nil, scroll)
    child:SetSize(W - 18 - 36, 10)
    if scroll.SetScrollChild then scroll:SetScrollChild(child) end
    f.scroll, f.child = scroll, child
    f.pool = {head = {}, text = {}}
    -- Toenung hinter den Kapiteln (Zahnrad: unsichtbar / Glas / dunkel)
    f.tint = f:CreateTexture(nil, "BACKGROUND", nil, 2)
    f.tint:SetPoint("TOPLEFT", scroll, "TOPLEFT", -6, 4)
    f.tint:SetPoint("BOTTOMRIGHT", scroll, "BOTTOMRIGHT", 26, -4)
    -- Knoepfe
    f.share = ONE.Widgets:Button(f, T("Im Gildenchat teilen"), 170, 24, "BOTTOMLEFT", 16, 14, function() R:Share() end)
    if f.share.HookScript then
        f.share:HookScript("OnEnter", function(b)
            if not GameTooltip then return end
            GameTooltip:SetOwner(b, "ANCHOR_TOP")
            if Call(G("IsInGuild")) then
                GameTooltip:AddLine(T("Schickt diese Zeile in den Gildenchat:"), 1, .82, 0)
                GameTooltip:AddLine(R:ShareLine(), 1, 1, 1, true)
            else
                GameTooltip:AddLine(T("Nur in einer Gilde."), 1, 1, 1, true)
            end
            GameTooltip:Show()
        end)
        f.share:HookScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    end
    f.close = ONE.Widgets:Button(f, T("Schließen"), 100, 24, "BOTTOMRIGHT", -16, 14, function() f:Hide() end)
    -- Zahnrad links neben dem Schliessen-Kreuz
    local gear = CreateFrame("Button", nil, f)
    gear:SetSize(16, 16)
    gear:SetPoint("TOPRIGHT", f, "TOPRIGHT", -38, -12)
    local gi = gear:CreateTexture(nil, "OVERLAY")
    gi:SetAllPoints()
    gi:SetTexture("Interface\\Buttons\\UI-OptionsButton")
    gear:SetScript("OnClick", function() if ONE.WindowLook then ONE.WindowLook:Toggle(R.LOOK, f) end end)
    f.gear = gear
    if ONE.WindowLook and ONE.WindowLook.Attach then
        ONE.WindowLook:Attach(f, gear, {def = R.LOOK, frameClick = true, label = f.title, title = "Deine Reise", category = "leveling",
            settings = {"lev.reiseAt60", "lev.journal"}})
    end
    if UISpecialFrames then table.insert(UISpecialFrames, "GuildTripReise") end
    if ONE.Themes and ONE.Themes.RegisterWindow then ONE.Themes:RegisterWindow(f, bg, f.title) end
    if ONE.Themes and ONE.Themes.StyleTree then ONE.Themes:StyleTree(f) end
    f:Hide()
    self.frame = f
    return f
end

-- Schrift einer Zeile auf die gewaehlte Groesse
local function Size(fs, scale)
    if not (fs.GetFont and fs.SetFont) then return end
    local file, size, flags = fs:GetFont()
    fs.__baseSize = fs.__baseSize or size
    if file and fs.__baseSize then pcall(fs.SetFont, fs, file, math.floor(fs.__baseSize * scale + .5), flags or "") end
end

function R:Render()
    local f = self.frame
    if not f then return end
    local WL = ONE.WindowLook
    lev.Journal:FlushTime()
    local name, l2, l3 = self:Header()
    f.name:SetText(name)
    f.class:SetText(l2)
    f.since:SetText(l3)
    if WL and WL.ApplyBg then pcall(WL.ApplyBg, R.LOOK, f.tint) end
    local scale = DB().reiseFont or 1
    local hr, hg, hb = 1, .82, 0
    local tr, tg, tb = .9, .9, .9
    if WL and WL.Color then hr, hg, hb = WL.Color(R.LOOK, "head") tr, tg, tb = WL.Color(R.LOOK, "text") end
    local used = {head = 0, text = 0}
    local y = 0
    local width = (f.child.GetWidth and f.child:GetWidth()) or (self.W - 54)
    for _, row in ipairs(self:Chapters()) do
        local kind = row.kind == "head" and "head" or "text"
        used[kind] = used[kind] + 1
        local fs = f.pool[kind][used[kind]]
        if not fs then
            fs = f.child:CreateFontString(nil, "OVERLAY", kind == "head" and "GTFont_GameFontNormal" or "GTFont_GameFontHighlight")
            if fs.SetJustifyH then fs:SetJustifyH("LEFT") end
            -- lange Zeilen brechen um (nichts wird abgeschnitten)
            if fs.SetWordWrap then fs:SetWordWrap(true) end
            f.pool[kind][used[kind]] = fs
        end
        if kind == "head" and y > 0 then y = y + math.floor(10 * scale) end
        fs:ClearAllPoints()
        fs:SetPoint("TOPLEFT", f.child, "TOPLEFT", kind == "head" and 0 or 8, -y)
        fs:SetWidth(width - (kind == "head" and 0 or 8))
        Size(fs, scale)
        fs:SetText(row.text)
        if kind == "head" then fs:SetTextColor(hr, hg, hb)
        elseif row.kind == "soft" then fs:SetTextColor(.62, .62, .62)
        else fs:SetTextColor(tr, tg, tb) end
        fs:Show()
        local lineH = math.floor((kind == "head" and 24 or 18) * scale)
        local h = fs.GetStringHeight and fs:GetStringHeight()
        y = y + ((type(h) == "number" and h + 4 > lineH) and math.ceil(h + 4) or lineH)
    end
    for kind, list in pairs(f.pool) do
        for i = used[kind] + 1, #list do list[i]:Hide() end
    end
    f.child:SetHeight(math.max(10, y))
    local viewH = (f.scroll.GetHeight and f.scroll:GetHeight()) or 0
    if ONE.Kit and ONE.Kit.ShowScrollBar then ONE.Kit.ShowScrollBar(f.scroll, y > viewH) end
    local guild = Call(G("IsInGuild")) and true or false
    if f.share.SetEnabled then f.share:SetEnabled(guild) end
    return y
end

function R:Open()
    if not CreateFrame then return nil end
    local f = self:Frame()
    f:Show()
    self:Render()
    return f
end

function R:Toggle()
    if self.frame and self.frame:IsShown() then self.frame:Hide() return end
    self:Open()
end

-- ===== Von selbst bei Stufe 60 (einmal je Figur, mit Klassen-Melodie) =====
function R:AutoOn()
    local db = lev.Guide and lev.Guide.DB and lev.Guide:DB()
    return not (db and db.reiseAt60 == false)
end

function R:Jingle()
    local GR = ONE.Greeting
    local _, classFile = Call(G("UnitClass"), "player")
    local file = GR and GR.File and GR.File(Plain(classFile))
    if file and type(G("PlaySoundFile")) == "function" then pcall(G("PlaySoundFile"), file, "Master") end
    return file
end

function R:OnLevelUp(level)
    level = tonumber(Plain(level))
    if level ~= R.MAX or not self:AutoOn() then return false end
    local tr = Trip()
    if tr.shown60 then return false end
    tr.shown60 = true
    local function Go() R:Open() R:Jingle() end
    local timer = G("C_Timer")
    if timer and type(timer.After) == "function" then timer.After(self.DELAY, Go) else Go() end
    return true
end

function R:Initialize()
    if ONE.RegisterSlash then
        ONE:RegisterSlash("reise", function() R:Toggle() end, T("Buch „Deine Reise“ zeigen (deine ganze Levelreise)"))
    end
    if not CreateFrame then return end
    local f = CreateFrame("Frame")
    pcall(f.RegisterEvent, f, "PLAYER_LEVEL_UP")
    f:SetScript("OnEvent", function(_, _, level) R:OnLevelUp(level) end)
    self.events = f
end
