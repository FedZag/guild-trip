-- Offline-Test 06.12.2026: Gilde (Übersicht, Mitglieder) und Kalender (Monat, Detail) im neuen Raster –
-- alles bleibt innerhalb der Seite 726 x 437 (angehobene Gilde-Seiten: ab y = -46), Karten mit 12 Abstand,
-- keine Platzhalter „?“. Echte Optik nur im Spiel.
local root = arg[1] or "src"
local made = {}
local function Region(kind, parent)
    local r = {kind = kind, parent = parent, shown = true, scripts = {}, scroll = 0}
    made[#made + 1] = r
    setmetatable(r, {__index = function(_, k)
        if type(k) == "string" and k:match("^%u") and not k:match("^Get") and not k:match("^Is") then
            return function() end
        end
    end})
    function r:SetSize(w, h) self.w, self.h = w, h end
    function r:SetWidth(w) self.w = w end
    function r:SetHeight(h) self.h = h end
    function r:SetPoint(...) self.point = {...} end
    function r:ClearAllPoints() self.point = nil end
    function r:SetAllPoints(rel) self.all = rel or self.parent end
    function r:SetText(t) self.text = t end
    function r:GetText() return self.text or "" end
    function r:SetTextColor(...) self.color = {...} end
    function r:SetScript(e, fn) self.scripts[e] = fn end
    function r:HookScript(e, fn) self.scripts["hook:" .. e] = fn end
    function r:Show() self.shown = true end
    function r:Hide() self.shown = false end
    function r:IsShown() return self.shown end
    function r:GetVerticalScroll() return self.scroll end
    function r:SetVerticalScroll(v) self.scroll = v end
    function r:GetStringHeight() return 30 end
    function r:GetChecked() return self.checked end
    function r:GetFrameLevel() return 2 end
    function r:CreateTexture() return Region("Texture", self) end
    function r:CreateFontString() return Region("FontString", self) end
    return r
end
CreateFrame = function(kind, _, parent) return Region(kind, parent) end
UIParent = Region("Frame")
IsInGuild = function() return true end
GetGuildRosterMOTD = function() return "Donnerstag 20 Uhr Gildenabend am Brunnen in Orgrimmar. Bitte pünktlich sein und Tränke mitbringen, danach gemeinsam in die Höhlen." end

local ONE = {db = {}, modules = {}}
function ONE:Print() end
function ONE:IsEnabled() return true end
local contexts = {}
local sidebar = true
ONE.UI = {Layout = {width = 726}, frame = UIParent,
    RegisterBackHandler = function() end, UpdateBackButton = function() end, Refresh = function() end,
    LiftPage = function(_, panel, dy)
        if not sidebar or panel.__oneLifted then return false end
        panel.__oneLifted = dy
        return true
    end,
    RetireButtons = function(_, ...) for i = 1, select("#", ...) do local b = select(i, ...) b:Hide() b.Show = function() end end end,
    SetViews = function(self, id, items) self.viewSets = self.viewSets or {} self.viewSets[id] = {items = items} end,
    SetContext = function(_, id, text) contexts[id] = text end,
    FeedItems = function()
        local out = {}
        for i = 1, 12 do out[i] = {icon = "Interface\\Icons\\INV_Misc_Note_01", text = "Neuigkeit " .. i .. ": ein recht langer Text, der sicher in zwei Zeilen umbricht", link = "guild"} end
        return out
    end,
}
_G.ProjectONE = ONE
for _, f in ipairs({"Themes.lua", "Kit.lua", "Geometry.lua", "Fit.lua", "Widgets.lua"}) do
    assert(loadfile(root .. "/ONE_Core/" .. f))("ONE_Core", ONE)
end
ONE.Themes:Initialize()
local members = {}
for i = 1, 30 do
    members[i] = {name = "Spieler" .. i .. "-Realm", online = i <= 14, level = 10 + i, class = "MAGE", classLabel = "Magier",
        rank = i == 1 and "Gildenmeisterin der Horde" or "Mitglied", zone = i % 2 == 0 and "Brachland" or "Durotar"}
end
local guild = {
    Calendar = {events = {}, status = "Keine Termine", RequestRefresh = function() end,
        GetCurrentTime = function() return {year = 2026, month = 11, monthDay = 12, hour = 10, minute = 0} end,
        GetDay = function() return {} end, CanAnswer = function() return true end, StatusText = function() return "angemeldet" end},
    Guild = {GetInfo = function() return {name = "Die Testgilde", rank = "Mitglied", members = 30} end},
    Roster = {Members = function() return members end, OnlineCount = function() return 14 end, Request = function() end},
}
assert(loadfile(root .. "/ONE_Guild/UI.lua"))("ONE_Guild", guild)
local UI = guild.UI
local W, H, GAP = 726, 437, ONE.Kit.page.gap

-- Absolute Lage (TOPLEFT an TOPLEFT des Eltern-/Bezugsrahmens) relativ zum Panel
local function Abs(r, panel)
    if r == panel then return 0, 0 end
    if r.all then return Abs(r.all, panel) end
    local p = r.point
    if not p then return nil end
    local rel, x, y
    if type(p[2]) == "table" then
        if p[1] ~= "TOPLEFT" or p[3] ~= "TOPLEFT" then return nil end
        rel, x, y = p[2], p[4] or 0, p[5] or 0
    else
        if p[1] ~= "TOPLEFT" then return nil end
        rel, x, y = r.parent, p[2] or 0, p[3] or 0
    end
    if not rel then return nil end
    local px, py = Abs(rel, panel)
    if not px then return nil end
    return px + x, py + y
end
local function Inside(r, panel)
    while r do if r == panel then return true end r = r.parent or r.all end
    return false
end
-- Alles Sichtbare mit bekannter Groesse liegt in [0, 726] x [top, top - 437]
local function CheckPage(panel, top, label)
    local checked = 0
    for _, r in ipairs(made) do
        if r ~= panel and r.shown ~= false and Inside(r, panel) and r.w and (r.kind ~= "Texture") then
            local x, y = Abs(r, panel)
            if x then
                assert(x >= -0.01 and x + r.w <= W + 0.01, string.format("%s: %s ragt seitlich heraus (%s, %s, %s breit) %s",
                    label, r.kind, x, y, r.w, tostring(r.text)))
                assert(y <= top + 0.01, string.format("%s: %s oberhalb des Seitenanfangs (%s) %s", label, r.kind, y, tostring(r.text)))
                if r.h then
                    assert(-y + r.h <= -top + H + 0.01, string.format("%s: %s ragt unten heraus (y %s, %s hoch) %s",
                        label, r.kind, y, r.h, tostring(r.text)))
                end
                checked = checked + 1
            end
        end
    end
    assert(checked > 20, label .. ": zu wenig geprueft (" .. checked .. ")")
    return checked
end
local function NoPlaceholder(label)
    for _, r in ipairs(made) do
        if r.kind == "FontString" and type(r.text) == "string" then
            assert(not r.text:find("%?$") and r.text ~= "?", label .. ": Platzhalter im Text: " .. r.text)
        end
    end
end

-- 1) Kalender (nicht angehoben): Werkzeugzeile oben, Karten ab -38, unten bündig
local cal = Region("Frame")
cal:SetSize(W, H)
local refresh = UI:BuildCalendar(cal)
refresh()
local L = UI.calendarLayout
local month, day, info = L.cards[1], L.cards[2], L.cards[3]
assert(month.point[5] == -(ONE.Kit.page.toolbarH + GAP) and day.point[5] == month.point[5], "gleiche Oberkante beider Spalten")
assert(day.point[4] == month.w + GAP, "Spaltenabstand 12")
assert(-month.point[5] + month.h == H, "Monatskarte endet unten an der Seite")
assert(-info.point[5] + info.h == H and info.point[5] == day.point[5] - day.h - GAP, "Demnächst-Karte unter dem Tag, unten bündig")
assert(day.point[4] + day.w == W, "rechte Spalte endet an der Seitenkante")
CheckPage(cal, 0, "Kalender")
-- Detailansicht: kein zweiter Zurück-Knopf, Antwortknöpfe in der Karte
for _, r in ipairs(made) do assert(r.text ~= "Zurück zur Übersicht", "Doppelter Zurück-Knopf") end
UI.OpenCalendarEvent({title = "Gildenabend", calendarType = "GUILD_EVENT", description = "Treffen am Brunnen",
    startTime = {year = 2026, month = 11, monthDay = 13, hour = 20, minute = 0}})
assert(L.detail.shown and not L.list.shown, "Detailansicht offen")
CheckPage(cal, 0, "Kalender-Detail")
-- Ausflug ohne Leitung/Namen: keine „?“-Platzhalter
date = date or os.date
ONE.modules.dungeons = {CalendarTrips = function() return {{id = "t", start = os.time({year = 2026, month = 11, day = 20, hour = 20}), coming = 2}} end}
local trip = UI.TripEntries()[1]
assert(trip.title == "Gildenausflug" and not trip.description:find("?", 1, true), trip.title .. " / " .. trip.description)
ONE.modules.dungeons = nil
NoPlaceholder("Kalender")

-- 2) Gilde-Übersicht (angehoben um 46): Inhalt ab y = -46, Karten bis -483
made = {}
local gp = Region("Frame")
gp:SetSize(W, H)
gp.__oneTopPanel = true
local grefresh = UI:BuildGuild(gp)
grefresh()
local G = UI.guildLayout
assert(G.top == -46 and G.height == H, "Gilde beginnt bei y = -lift")
local left, motd, feed = G.cards[1], G.cards[2], G.cards[3]
assert(left.point[5] == -46 and motd.point[5] == -46 and motd.shown, "Nachricht des Tages oben rechts")
assert(feed.point[5] == -46 - motd.h - GAP and feed.h == H - motd.h - GAP, "In der Gilde los darunter, unten bündig")
assert(motd.point[4] == left.w + GAP, "Spaltenabstand 12")
CheckPage(gp, -46, "Gilde")
assert(contexts.guild and contexts.guild:find("Die Testgilde", 1, true), "Name und Zahlen in der Kopfzeile")
local shownFeed = 0
for _, r in ipairs(made) do if r.kind == "Button" and r.full and r.shown then shownFeed = shownFeed + 1 end end
assert(shownFeed >= 4, "genug Neuigkeiten sichtbar: " .. shownFeed)
-- ohne Nachricht des Tages: Neuigkeiten nehmen die ganze Spalte
GetGuildRosterMOTD = function() return "" end
grefresh()
assert(not motd.shown and feed.point[5] == -46 and feed.h == H, "ohne Nachricht keine leere Karte")
CheckPage(gp, -46, "Gilde ohne Nachricht")
NoPlaceholder("Gilde")

-- 3) Mitglieder (angehoben): Werkzeugzeile, Karte darunter, Spalten passen in die Liste
made = {}
local mp = Region("Frame")
mp:SetSize(W, H)
local mrefresh = UI:BuildGuildMembers(mp)
mrefresh()
local M = UI.membersLayout
assert(M.cards[1].point[5] == -46 - ONE.Kit.page.toolbarH - GAP and -M.cards[1].point[5] + M.cards[1].h == H + 46, "Mitglieder-Karte ab -38, unten bündig")
CheckPage(mp, -46, "Mitglieder")
local row
for _, r in ipairs(made) do if r.kind == "Button" and r.cells then row = r break end end
local right = 0
for _, cell in pairs(row.cells) do right = math.max(right, cell.point[4] + cell.w) end
assert(right <= row.w, "Spalten passen in die Zeile")
assert(contexts["guild-members"] == "30 Mitglieder · 14 online", tostring(contexts["guild-members"]))

-- 4) Ohne Symbolleiste: Titel oben, Karten darunter, trotzdem innerhalb der Seite
sidebar = false
made = {}
local np = Region("Frame")
np:SetSize(W, H)
UI:BuildGuild(np)()
CheckPage(np, 0, "Gilde ohne Leiste")
print("OK: 212 - Gilde/Mitglieder/Kalender im Raster 726x437, keine Platzhalter")
