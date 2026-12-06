-- Project ONE Dungeons: Seite "Dungeons" im ONE-Fenster.
-- Seit 06.12.2026 (Nutzer: "dungeons neben-/untereinander mit bild, darauf klicken -> separate seite mit allen
-- pre-quests und quests, stufen, buff food etc."):
--   Uebersicht: Kacheln mit dem Ladebildschirm des Dungeons (Art.lua), 4 nebeneinander, scrollbar;
--               Suche und Auswahl (Fuer deine Stufe / Alle / Stufenbereiche) oben.
--   Detailseite: Kopfbild mit Zurueck, Navi zum Eingang, Gruppe suchen, Vorquests jetzt machen;
--               links Quests mit eingerueckten Vorquests (oder Bosse & Beute), darunter Einzelheiten;
--               rechts Stufen (Gruppensuche + Empfehlung), Vorbereitung je Rolle, Eingang.
local _, dungeons = ...
local ONE = _G.ProjectONE
local function Paint(tex, r, g, b, a) tex:SetColorTexture(r, g, b, a) end
-- Uebersetzung (ONE.T); ohne Sprachmodul bleibt der deutsche Text.
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end
local Page = {}
dungeons.Page = Page

local ICONS = {
    done = "Interface\\RaidFrame\\ReadyCheck-Ready",
    log = "Interface\\GossipFrame\\ActiveQuestIcon",
    open = "Interface\\GossipFrame\\AvailableQuestIcon",
    locked = "Interface\\GossipFrame\\AvailableQuestIcon",
}
local CHECK = "|TInterface\\RaidFrame\\ReadyCheck-Ready:12:12|t"
local STATUS_TEXT = {done = "Erledigt", log = "Im Questlog", open = "Annehmbar", locked = "Vorquests fehlen"}
local CLASS_NAMES = {PALADIN = "Paladin", MAGE = "Magier", WARLOCK = "Hexenmeister", SHAMAN = "Schamane",
    PRIEST = "Priester", WARRIOR = "Krieger", ROGUE = "Schurke", HUNTER = "Jäger", DRUID = "Druide"}
-- Stufen-Empfehlung: Beschriftung und Farbe des Abschnitts, der bei dieser Stufe beginnt
local ADVICE = {
    hard = {"schwer ab %d", {1, .35, .2}},
    medium = {"machbar ab %d", {1, .82, 0}},
    atLevel = {"passend ab %d", {.25, .75, .25}},
    easy = {"leicht ab %d", {.6, .6, .6}},
}

-- Masse der Uebersicht (Inhalt 726 breit): 4 Kacheln, rechts Platz fuer die Scrollleiste
Page.COLS, Page.TILE_H, Page.TILE_GAP = 4, 104, 10
-- Masse der Detailseite: Kopfbild (mit Reitern), links Questliste (QUEST_ROWS Zeilen) + Einzelheiten-Karte,
-- unten links die Quellenangabe (CREDIT_H), rechts eine Karte
Page.BANNER_H, Page.LEFT_W, Page.QUEST_ROWS, Page.CREDIT_H = 104, 440, 7, 16

local function Text(parent, font, x, y, width, role, text)
    local fs = parent:CreateFontString(nil, "OVERLAY", font)
    fs:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    fs:SetWidth(width)
    fs:SetJustifyH("LEFT")
    fs:SetText(T(text or ""))
    if role and ONE.Themes then ONE.Themes:RegisterText(fs, role) end
    return fs
end

local function Byte(v) return math.floor(math.max(0, math.min(1, v)) * 255 + .5) end
local function Hex(c) return string.format("|cff%02x%02x%02x", Byte(c[1]), Byte(c[2]), Byte(c[3])) end
-- Farben aus dem Aussehen (Blizzard oder Glas) statt fest verdrahtet
local DONE = {.55, .55, .55}
local function Palette()
    local p = ONE.Themes and ONE.Themes.Current and ONE.Themes:Current()
    return type(p) == "table" and p or {accent = {1, .82, 0}, text = {1, 1, 1}, soft = {.86, .84, .79}}
end
local function Color(fs, c) c = c or {1, 1, 1} fs:SetTextColor(c[1], c[2], c[3]) end
local function Accent(s) return Hex(Palette().accent or {1, .82, 0}) .. s .. "|r" end
local function Dim(s) return "|cff9d9d9d" .. s .. "|r" end
-- Scrollbereich (Blizzard-Leiste erscheint nur, wenn der Inhalt laenger ist)
local function ScrollBody(parent, x, y, w, h)
    local ok, s = pcall(CreateFrame, "ScrollFrame", nil, parent, "UIPanelScrollFrameTemplate")
    if not ok or not s then s = CreateFrame("ScrollFrame", nil, parent) end
    s:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    s:SetSize(w, h)
    local child = CreateFrame("Frame", nil, s)
    child:SetSize(w, h)
    if s.SetScrollChild then s:SetScrollChild(child) end
    return s, child
end
local function FitScroll(s, child, h, visible)
    child:SetHeight(math.max(visible, h))
    ONE.Kit.ShowScrollBar(s, h > visible)
    if h <= visible and s.SetVerticalScroll then s:SetVerticalScroll(0) end
end
-- Fehlender Questtitel ("?" bzw. "Quest 1234" aus der Datenbank): "wird geladen …" statt Platzhalter
function Page.Known(t)
    if type(t) ~= "string" or t == "" or t == "?" or t:match("^Quest %d+$") or t:match("^#%d+$") then
        return T("wird geladen …")
    end
    return t
end

-- Verlauf von dunkel (Anfang) nach klar: HORIZONTAL = links dunkel, VERTICAL = unten dunkel
local function Shade(tex, orientation, alpha)
    tex:SetColorTexture(1, 1, 1, 1)
    local done = type(CreateColor) == "function" and tex.SetGradient
        and pcall(tex.SetGradient, tex, orientation, CreateColor(0, 0, 0, alpha), CreateColor(0, 0, 0, .03))
    if not done and tex.SetGradientAlpha then
        done = pcall(tex.SetGradientAlpha, tex, orientation, 0, 0, 0, alpha, 0, 0, 0, .03)
    end
    if not done then tex:SetColorTexture(0, 0, 0, alpha * .6) end
end

-- duenner Rahmen aus vier Linien (fuer Kacheln: beim Drueberfahren gold)
local function Edges(frame, r, g, b, a)
    local e = {}
    for i, p in ipairs({{"TOPLEFT", "TOPRIGHT"}, {"BOTTOMLEFT", "BOTTOMRIGHT"}, {"TOPLEFT", "BOTTOMLEFT"}, {"TOPRIGHT", "BOTTOMRIGHT"}}) do
        local t = frame:CreateTexture(nil, "OVERLAY", nil, 1)
        t:SetPoint(p[1], frame, p[1], 0, 0)
        t:SetPoint(p[2], frame, p[2], 0, 0)
        if i <= 2 then t:SetHeight(1) else t:SetWidth(1) end
        e[i] = t
    end
    function e.Color(cr, cg, cb, ca) for i = 1, 4 do e[i]:SetColorTexture(cr, cg, cb, ca) end end
    e.Color(r, g, b, a)
    return e
end

function Page:QuestIcon(row, status, x)
    if not row.icon then
        row.icon = row:CreateTexture(nil, "ARTWORK")
        row.icon:SetSize(14, 14)
    end
    row.icon:SetPoint("LEFT", row, "LEFT", x or 6, 0)
    row.icon:SetTexture(ICONS[status] or ICONS.open)
    if row.icon.SetDesaturated then row.icon:SetDesaturated(status == "locked") end
    if row.icon.SetAlpha then row.icon:SetAlpha(status == "locked" and .45 or 1) end
    row.icon:Show()
end

-- Kurzinfo rechts in der Questzeile
function Page:QuestTag(q)
    local M = dungeons.Model
    if q.classOnly then return T(CLASS_NAMES[q.classOnly] or q.classOnly) end
    local done, total = M:PrereqState(q)
    if total > 0 then return T("Vorquests %d/%d", done, total) end
    if q.dungeonDrop then return T("im Dungeon") end
    return ""
end

-- Kette einer Quest: Vorquests (aelteste zuerst), die Quest, Folgeschritte. Gleichnamige Ketten
-- (z. B. 5x "Endlose Qual") bekommen "Teil n · Stufe x", sonst saehe es doppelt aus (Nutzer 30.11.2026).
function Page.Chain(q)
    local M = dungeons.Model
    local prereqs, follow = M:Prereqs(q), M:FollowUps(q)
    local titles = {}
    for _, p in ipairs(prereqs) do titles[#titles + 1] = Page.Known(p.ids and M:Title({ids = p.ids, name = p.name}) or p.name) end
    titles[#titles + 1] = Page.Known(M:Title(q))
    for _, id in ipairs(follow) do titles[#titles + 1] = Page.Known(M:Title({ids = {id}, name = M:DBTitle(id)})) end
    -- noch ladende Titel zaehlen nicht als "gleichnamig"
    local loading = T("wird geladen …")
    local count = {}
    for _, t in ipairs(titles) do count[t] = (count[t] or 0) + (t == loading and 0 or 1) end
    local chain = {prereqs = prereqs, follow = follow, titles = titles}
    -- i = Platz in der Kette (1 .. #prereqs = Vorquests, #prereqs + 1 = die Quest selbst)
    function chain.Part(i, ids)
        local t = titles[i]
        if not t then return loading end
        if not (count[t] > 1) then return t end
        local n = 0
        for k = 1, i do if titles[k] == t then n = n + 1 end end
        local lv = ids and (M:Levels({ids = ids}))
        return t .. " |cff9d9d9d(" .. (lv and T("Teil %d · Stufe %d", n, lv) or T("Teil %d", n)) .. ")|r"
    end
    chain.repeated = count[titles[#prereqs + 1]] > 1
    return chain
end

-- Wer/was eine Vorquest beginnt: Questgeber oder Startgegenstand (Beute)
function Page.PreGiver(p)
    if p.item then
        local it = dungeons.Bosses and dungeons.Bosses.Item(p.item)
        return (it and it.name) and T("beginnt mit %s (Beute)", dungeons.Bosses.Colored(it)) or T("beginnt mit einem Gegenstand (Beute)")
    end
    if p.db then return p.giver end
    local info = dungeons.QuestData and dungeons.QuestData.prereqInfo and dungeons.QuestData.prereqInfo[p.name]
    return info and info.giver and (info.giver .. (info.location and (", " .. info.location) or "")) or nil
end

-- Zeilen der Questliste: jede Quest, darunter eingerueckt ihre Vorquests (Nutzer 06.12.2026: "alle pre-quests")
function Page.QuestRows(quests)
    local rows = {}
    for _, q in ipairs(quests or {}) do
        local chain = Page.Chain(q)
        rows[#rows + 1] = {q = q, chain = chain}
        for i, p in ipairs(chain.prereqs) do rows[#rows + 1] = {q = q, pre = p, i = i, chain = chain} end
    end
    return rows
end

function Page:Build(panel)
    local M = dungeons.Model
    local store = M:Store()
    local W, H = ONE.UI.Layout.width, ONE.Geometry.tokens.contentHeight
    -- ohne Kopfzeilen-Leiste stehen oben links die drei Umschalter (BuildCombined)
    local top = ONE.UI.sidebar and 0 or 30
    local state = {selected = nil, quest = nil, pre = nil, view = "quests", mode = "grid"}
    self.state = state
    if not store.category then store.category = store.suitableOnly and "level" or "all" end

    local grid = CreateFrame("Frame", nil, panel)
    grid:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, 0)
    grid:SetSize(W, H)
    local detail = CreateFrame("Frame", nil, panel)
    detail:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, 0)
    detail:SetSize(W, H)
    detail:Hide()
    self.grid, self.detail = grid, detail

    -- ===== Uebersicht: Suche, Auswahl, Kacheln =====
    local okSearch, search = pcall(CreateFrame, "EditBox", nil, grid, "SearchBoxTemplate")
    if not okSearch or not search then search = CreateFrame("EditBox", nil, grid) end
    search:SetSize(240, 22)
    search:SetPoint("TOPLEFT", grid, "TOPLEFT", 4, -top)
    if search.SetAutoFocus then search:SetAutoFocus(false) end
    local category = ONE.Kit:Dropdown(grid, {point = "TOPLEFT", x = 256, y = -top, width = 230,
        options = function() return Page:CategoryOptions() end,
        get = function() return store.category end,
        set = function(v) store.category = v end,
        onChange = function() Page:Refresh() end})
    local count = grid:CreateFontString(nil, "OVERLAY", "GTFont_GameFontHighlightSmall")
    count:SetPoint("TOPRIGHT", grid, "TOPRIGHT", -4, -top - 5)
    count:SetJustifyH("RIGHT")
    if ONE.Themes then ONE.Themes:RegisterText(count, "soft") end
    self.count = count

    local gridTop = top + 32
    local listW = W - 24   -- rechts die Scrollleiste
    local cols, gap, tileH = Page.COLS, Page.TILE_GAP, Page.TILE_H
    local tileW = math.floor((listW - (cols - 1) * gap) / cols)
    Page.TILE_W = tileW
    local okScroll, gscroll = pcall(CreateFrame, "ScrollFrame", nil, grid, "UIPanelScrollFrameTemplate")
    if not okScroll or not gscroll then gscroll = CreateFrame("ScrollFrame", nil, grid) end
    gscroll:SetPoint("TOPLEFT", grid, "TOPLEFT", 0, -gridTop)
    gscroll:SetSize(listW, H - gridTop)
    local gchild = CreateFrame("Frame", nil, gscroll)
    gchild:SetSize(listW, 1)
    if gscroll.SetScrollChild then gscroll:SetScrollChild(gchild) end
    self.gscroll, self.gchild = gscroll, gchild
    local empty = Text(grid, "GTFont_GameFontHighlight", 8, -gridTop - 8, listW - 16, "soft")
    if empty.SetWordWrap then empty:SetWordWrap(true) end

    local tiles = {}
    self.tiles = tiles
    local function TileTip(t)
        local d = t.item
        if not (GameTooltip and d) then return end
        GameTooltip:SetOwner(t, "ANCHOR_RIGHT")
        GameTooltip:SetText(d.name)
        if d.en and d.en ~= d.name then GameTooltip:AddLine(d.en, .62, .62, .62) end
        GameTooltip:AddLine(T("Stufe %d–%d", d.min, d.max), 1, 1, 1)
        if d.hasData then
            GameTooltip:AddLine(T("%d von %d Quests erledigt", d.done, #d.quests), .8, .8, .8)
        else
            GameTooltip:AddLine(T("Noch keine Questdaten (neuer Forever-Dungeon)"), .7, .7, .7)
        end
        for _, n in ipairs(dungeons.Share and dungeons.Share:Needers(d.key) or {}) do
            GameTooltip:AddLine(T("Gilde: %s (%d) – %d offen", dungeons.Share.Short(n.name), n.level, n.open), .5, .9, .5)
        end
        GameTooltip:AddLine(T("Klicken: Quests, Stufen, Bosse und Vorbereitung"), .7, .7, .7)
        GameTooltip:Show()
    end
    local function MakeTile(i)
        local t = CreateFrame("Button", nil, gchild)
        t:SetSize(tileW, tileH)
        t.img = t:CreateTexture(nil, "BACKGROUND", nil, 1)
        t.img:SetAllPoints(t)
        t.lift = t:CreateTexture(nil, "BACKGROUND", nil, 2)
        t.lift:SetAllPoints(t)
        t.lift:Hide()
        t.shade = t:CreateTexture(nil, "BORDER", nil, 1)
        t.shade:SetPoint("BOTTOMLEFT", t, "BOTTOMLEFT", 0, 0)
        t.shade:SetPoint("BOTTOMRIGHT", t, "BOTTOMRIGHT", 0, 0)
        t.shade:SetHeight(math.floor(tileH * .75))
        Shade(t.shade, "VERTICAL", .9)
        t.edges = Edges(t, .79, .64, .29, .45)
        t.name = t:CreateFontString(nil, "OVERLAY", "GTFont_GameFontNormal")
        t.name:SetPoint("BOTTOMLEFT", t, "BOTTOMLEFT", 9, 24)
        t.name:SetWidth(tileW - 18)
        t.name:SetJustifyH("LEFT")
        -- eine Zeile; der volle Name steht im Kachel-Tooltip (kein zweiter Tooltip ueber der Kachel)
        if ONE.Fit then ONE.Fit:Line(t.name, false) end
        t.level = t:CreateFontString(nil, "OVERLAY", "GTFont_GameFontHighlightSmall")
        t.level:SetPoint("BOTTOMLEFT", t, "BOTTOMLEFT", 9, 8)
        t.level:SetJustifyH("LEFT")
        t.guild = t:CreateFontString(nil, "OVERLAY", "GTFont_GameFontHighlightSmall")
        t.guild:SetPoint("BOTTOMRIGHT", t, "BOTTOMRIGHT", -8, 8)
        t.guild:SetJustifyH("RIGHT")
        t.guild:SetTextColor(.5, .9, .5)
        t.badgeBg = t:CreateTexture(nil, "OVERLAY", nil, 2)
        t.badgeBg:SetPoint("TOPRIGHT", t, "TOPRIGHT", -6, -6)
        t.badgeBg:SetSize(22, 18)
        Paint(t.badgeBg, 0, 0, 0, .7)
        t.badge = t:CreateFontString(nil, "OVERLAY", "GTFont_GameFontNormalSmall")
        t.badge:SetPoint("CENTER", t.badgeBg, "CENTER", 0, 0)
        t:SetScript("OnClick", function(self) if self.item then Page:Open(self.item.key) end end)
        t:SetScript("OnEnter", function(self) self.edges.Color(1, .82, 0, 1) TileTip(self) end)
        t:SetScript("OnLeave", function(self)
            self.edges.Color(.79, .64, .29, .45)
            if GameTooltip then GameTooltip:Hide() end
        end)
        tiles[i] = t
        return t
    end
    local function FillTile(t, d)
        t.item = d
        if t.key ~= d.key then
            t.key = d.key
            Page.PaintBanner(t.img, t.lift, d.key, tileW, tileH)
        end
        local trivial = d.kind == "trivial"
        if t.img.SetDesaturated then t.img:SetDesaturated(trivial) end
        if t.img.SetAlpha then t.img:SetAlpha(trivial and .7 or 1) end
        t.name:SetText(d.name)
        t.name:SetTextColor(trivial and .75 or 1, trivial and .75 or .82, trivial and .75 or 0)
        t.level:SetText(Hex(d.color) .. T("Stufe %d–%d", d.min, d.max) .. "|r")
        if not d.hasData then
            t.badge:SetText("") t.badgeBg:Hide()
        elseif d.open == 0 then
            t.badge:SetText(CHECK) t.badgeBg:Show()
        else
            t.badge:SetText(tostring(d.open)) t.badgeBg:Show()
        end
        local needers = dungeons.Share and #dungeons.Share:Needers(d.key) or 0
        t.guild:SetText(needers > 0 and T("Gilde +%d", needers) or "")
    end

    -- ===== Detailseite: Kopfbild mit Name, Stufe, Gilde, Reitern und Knoepfen =====
    -- (06.12.2026 "aufgeraeumt": die Reiter Quests / Bosse & Beute sitzen unten im Kopfbild, darunter
    -- links Questliste + Einzelheiten-Karte, rechts EINE Karte mit Stufen, Vorbereitung und Eingang)
    local banner = detail:CreateTexture(nil, "BACKGROUND", nil, 2)
    banner:SetPoint("TOPLEFT", detail, "TOPLEFT", 0, 0)
    banner:SetSize(W, Page.BANNER_H)
    -- dunkle Bilder werden mit einer zweiten, addierten Lage aufgehellt (Art.lua)
    local bannerLift = detail:CreateTexture(nil, "BACKGROUND", nil, 3)
    bannerLift:SetAllPoints(banner)
    bannerLift:Hide()
    local shade = detail:CreateTexture(nil, "BACKGROUND", nil, 4)
    shade:SetAllPoints(banner)
    Shade(shade, "HORIZONTAL", .88)
    local edge = detail:CreateTexture(nil, "BORDER", nil, 2)
    edge:SetPoint("TOPLEFT", banner, "BOTTOMLEFT", 0, 0)
    edge:SetPoint("TOPRIGHT", banner, "BOTTOMRIGHT", 0, 0)
    edge:SetHeight(1)
    edge:SetColorTexture(.79, .64, .29, .6)
    local headW = W - 16 - 170   -- rechts stehen Pfeil und Knoepfe
    -- Name, darunter Stufe/Fortschritt, darunter die Gilde – untereinander gehaengt (groessere Schrift schiebt mit)
    local title = ONE.Kit:Text(detail, "", "title", "accent", 16, -10, headW, "line")
    local sub = ONE.Kit:Text(detail, "", "body", "text", 16, -38, headW, "line")
    sub:ClearAllPoints()
    sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -3)
    local guildLine = ONE.Kit:Text(detail, "", "small", "text", 16, -58, headW)
    guildLine:ClearAllPoints()
    guildLine:SetPoint("TOPLEFT", sub, "BOTTOMLEFT", 0, -3)
    -- volle Namensliste beim Drueberfahren (die Zeile zeigt nur, was hineinpasst)
    local guildHover = CreateFrame("Frame", nil, detail)
    guildHover:SetPoint("TOPLEFT", guildLine, "TOPLEFT", 0, 2)
    guildHover:SetSize(headW, 16)
    if guildHover.EnableMouse then guildHover:EnableMouse(true) end
    guildHover:SetScript("OnEnter", function(self)
        if not (GameTooltip and self.names and #self.names > 0) then return end
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
        GameTooltip:SetText(T("Auch offen bei:"), 1, .82, 0)
        for _, n in ipairs(self.names) do GameTooltip:AddLine(n, 1, 1, 1) end
        GameTooltip:Show()
    end)
    guildHover:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    if ONE.Fit then ONE.Fit:Line(guildLine, guildHover) end
    local function EntranceTip()
        local d = state.selected
        local e = d and dungeons.Entrances and dungeons.Entrances:Get(d.key)
        local from = e and dungeons.Entrances:SourceText(e.source) or ""
        return T("Navi zum Eingang"), e and (from ~= "" and T("Quelle: %s", from) or nil)
            or T("Noch unbekannt – betritt den Dungeon einmal, dann merkt Guild Trip sich den Eingang.")
    end
    local function GoEntrance() if state.selected and dungeons.Entrances then dungeons.Entrances:Navi(state.selected) end end
    local entrance = ONE.Widgets:NaviArrow(detail, 22, "TOPRIGHT", -16, -10, GoEntrance, EntranceTip)
    local seek = ONE.Widgets:Button(detail, T("Gruppe suchen"), 140, 22, "TOPRIGHT", -16, -44, function()
        if dungeons.Share and dungeons.Share.myAd then ONE.UI:OpenLink("groups")
        elseif state.selected then Page:OpenSeekDialog(state.selected) end
    end)
    -- Dungeon-Fokus der Quest-Fuehrung (Nutzer 30.11.2026: "Ja, so bauen"): der Kasten zeigt dann nur die Vorquests
    -- und Dungeonquests dieses Dungeons (mit Weg, Flug, Ruhestein, Schiff wie sonst); nochmal klicken beendet ihn
    local function LevGuide() local l = ONE.ns and ONE.ns.leveling return l and l.Guide end
    local function FocusOn(d)
        local G = LevGuide()
        local f = G and G.FocusState and G:FocusState()
        return f and d and f.key == d.key
    end
    local focusBtn = ONE.Widgets:Button(detail, T("Vorquests jetzt machen"), 140, 22, "TOPRIGHT", -16, -72, function()
        local G, d = LevGuide(), state.selected
        if not (G and d) then return end
        if FocusOn(d) then G:EndFocus() else G:SetFocus(d.key) end
        Page:Refresh()
    end)
    focusBtn:Hide()
    if focusBtn.SetScript then
        focusBtn:SetScript("OnEnter", function(self)
            if not GameTooltip then return end
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            if FocusOn(state.selected) then
                GameTooltip:SetText(T("Dungeon-Fokus beenden"))
                GameTooltip:AddLine(T("Die Quest-Führung zeigt wieder alle Quests."), 1, 1, 1, true)
            else
                GameTooltip:SetText(T("Vorquests jetzt machen"))
                GameTooltip:AddLine(T("Die Quest-Führung zeigt nur noch die Vorquests und Dungeon-Quests dieses Dungeons – mit dem kürzesten Weg. Endet von selbst, wenn alles erledigt ist."), 1, 1, 1, true)
            end
            GameTooltip:Show()
        end)
        focusBtn:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    end
    local function ApplyFocusBtn(d)
        local G = LevGuide()
        local fd = d and G and G.FocusIDs and G.FocusIDs(d.key)
        if not (fd and #fd.quests > 0) then focusBtn:Hide() return end
        focusBtn:SetText(FocusOn(d) and T("Fokus beenden") or T("Vorquests jetzt machen"))
        focusBtn:Show()
    end

    -- Umschalter Quests / Bosse & Beute unten links im Kopfbild
    local LW = Page.LEFT_W
    local tabY = -(Page.BANNER_H - 28)
    local questTab = ONE.Widgets:Button(detail, T("Quests"), 120, 22, "TOPLEFT", 16, tabY, function()
        state.view = "quests" Page:Refresh()
    end)
    local bossTab = ONE.Widgets:Button(detail, T("Bosse & Beute"), 150, 22, "TOPLEFT", 16 + 126, tabY, function()
        state.view = "bosses" Page:Refresh()
    end)
    local tabLine = detail:CreateTexture(nil, "ARTWORK")
    tabLine:SetHeight(2)
    if ONE.Themes and ONE.Themes.RegisterRule then ONE.Themes:RegisterRule(tabLine, "accent") else Paint(tabLine, 1, .82, 0, .9) end
    self.questTab, self.bossTab = questTab, bossTab
    -- Zurueck: der Zurueck-Knopf oben im Fenster fuehrt zuerst zu den Kacheln (Spielbild 06.12.2026: zwei
    -- "Zurueck"-Knoepfe uebereinander wirkten doppelt); nur ohne ihn ein eigener Knopf neben den Reitern
    if ONE.UI.RegisterBackHandler then
        ONE.UI:RegisterBackHandler("dungeons", function()
            return Page:IsDetail() and (Page.view == nil or Page.view == "dungeons")
        end, function() Page:ShowGrid() end)
        self.back = nil
    else
        self.back = ONE.Widgets:Button(detail, T("Zurück"), 84, 22, "TOPLEFT", 16 + 126 + 156, tabY, function() Page:ShowGrid() end)
    end

    -- ===== Detailseite links: Questliste, darunter Karte mit den Einzelheiten =====
    local gap = ONE.Kit.page and ONE.Kit.page.gap or 12
    local bodyY = -(Page.BANNER_H + gap)
    local listY = bodyY
    local listH = 22 + 20 * Page.QUEST_ROWS
    local nameW = LW - 24 - 6 - 50 - 96 - 40 - 24
    local questList = ONE.Kit:List(detail, {x = 0, y = listY, width = LW, height = listH, rowHeight = 20,
        columns = {
            {key = "name", title = "QUEST", width = nameW, indent = 20},
            {key = "level", title = "STUFE", width = 50, align = "CENTER"},
            {key = "tag", title = "HINWEIS", width = 96},
            {key = "guild", title = "GILDE", width = 40, align = "CENTER"},
        },
        render = function(row, it, cells)
            local q, p = it.q, it.pre
            local pal = Palette()
            local selected = state.quest == q and state.pre == p
            local indent = p and 16 or 0
            cells.name:SetPoint("LEFT", row, "LEFT", 6 + 20 + indent, 0)
            cells.name:SetWidth(nameW - 20 - indent)
            if p then
                local done = p.ids and M:IsDone(p.ids)
                Page:QuestIcon(row, done and "done" or "locked", 6 + indent)
                if not done and row.icon.SetAlpha then row.icon:SetAlpha(.3) end
                local title = it.chain.Part(it.i, p.ids)
                local nextStep = M:NextStep(q)
                if nextStep and nextStep.prereq == p then title = title .. " |cff40ff40" .. T("(als Nächstes)") .. "|r" end
                if p.ids and #p.ids > 1 then title = title .. " " .. Dim(T("(eine von %d)", #p.ids)) end
                cells.name:SetText(title)
                Color(cells.name, done and DONE or pal.soft)
                local lv = p.ids and (M:Levels({ids = p.ids}))
                cells.level:SetText(lv and tostring(lv) or "")
                Color(cells.level, pal.soft)
                cells.tag:SetText(p.item and T("Beute") or (Page.PreGiver(p) or ""))
                Color(cells.tag, pal.soft)
                cells.guild:SetText("")
            else
                local status = M:Status(q)
                Page:QuestIcon(row, status, 6)
                local title = Page.Known(M:Title(q))
                if it.chain.repeated then title = it.chain.Part(#it.chain.prereqs + 1, q.ids) end
                cells.name:SetText(title)
                Color(cells.name, status == "done" and DONE or pal.accent)
                cells.level:SetText(M:LevelText(q))
                Color(cells.level, pal.text)
                cells.tag:SetText(Page:QuestTag(q))
                Color(cells.tag, q.classOnly and {.4, .8, 1} or pal.soft)
                local needers = (dungeons.Share and state.selected) and #dungeons.Share:QuestNeeders(state.selected.key, q) or 0
                cells.guild:SetText(needers > 0 and ("+" .. needers) or "")
                cells.guild:SetTextColor(.5, .9, .5)
            end
            row.sel = row.sel or ONE.Kit:Selection(row)
            row.sel:Set(selected)
        end,
        onClick = function(_, it) state.quest, state.pre = it.q, it.pre Page:Refresh() end,
        onEnter = function(row, it)
            if not GameTooltip then return end
            local q, p = it.q, it.pre
            GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
            if p then
                GameTooltip:SetText(it.chain.Part(it.i, p.ids))
                GameTooltip:AddLine(T("Vorquest für „%s“", Page.Known(M:Title(q))), 1, .82, 0)
                local lv = p.ids and (M:Levels({ids = p.ids}))
                if lv then GameTooltip:AddLine(T("Stufe %d", lv), .9, .9, .9) end
                local giver = Page.PreGiver(p)
                if giver then GameTooltip:AddLine(p.item and giver or T("Questgeber: %s", giver), .9, .9, .9, true) end
                GameTooltip:AddLine(T((p.ids and M:IsDone(p.ids)) and "Erledigt" or "Noch offen"), 1, 1, 1)
            else
                GameTooltip:SetText(Page.Known(M:Title(q)))
                GameTooltip:AddLine(T(STATUS_TEXT[M:Status(q)] or ""), 1, 1, 1)
                local lv, minLv = M:Levels(q)
                if lv then GameTooltip:AddLine(minLv and T("Stufe %d · annehmbar ab %d", lv, minLv) or T("Stufe %d", lv), .9, .9, .9) end
                if dungeons.Share and state.selected then
                    for _, n in ipairs(dungeons.Share:QuestNeeders(state.selected.key, q)) do
                        GameTooltip:AddLine(T("Braucht auch: %s (%d)", dungeons.Share.Short(n.name), n.level), .5, .9, .5)
                    end
                end
            end
            GameTooltip:AddLine(T("Klicken für Details"), .7, .7, .7)
            GameTooltip:Show()
        end,
    })
    self.questList = questList
    local noData = ONE.Kit:Text(detail, "", "body", "soft", 8, listY - 30, LW - 16, "wrap")

    -- Einzelheiten der gewaehlten Zeile: Karte unter der Liste (scrollt, wenn der Text laenger ist)
    local creditY = -(H - Page.CREDIT_H)
    local infoY = listY - listH - gap
    local infoH = (H - Page.CREDIT_H - 6) + infoY
    local infoCard = ONE.Kit:Card(detail, 0, infoY, LW, infoH)
    local infoW = LW - 16 - 52                 -- rechts Platz fuer Scrollleiste und Navi-Pfeil
    local infoView = infoH - 24
    local infoScroll, infoChild = ScrollBody(infoCard, 16, -12, infoW, infoView)
    local infoHead = ONE.Kit:Text(infoChild, "", "body", "accent", 0, 0, infoW, "wrap")
    local info = ONE.Kit:Text(infoChild, "", "small", "text", 0, -22, infoW, "wrap")
    self.infoCard, self.info, self.infoHead = infoCard, info, infoHead
    -- kleiner Navi-Pfeil: fuehrt zum naechsten offenen Schritt – erst die Vorquests (Model:NextStep), dann der Questgeber
    local guide = ONE.Widgets:NaviArrow(infoCard, 20, "TOPRIGHT", -14, -12, function()
        local q = state.quest
        local navi = ONE.modules and ONE.modules.nav
        if not q then return end
        local step = M:NextStep(q)
        if step and step.dungeon then GoEntrance() return end
        if not (navi and type(navi.PointTo) == "function") then return end
        if step and step.map then
            navi:PointTo(step.npc or step.title, step.map, step.x, step.y)
            return
        end
        local mapID = M:MapFor(q)
        if mapID and q.x then navi:PointTo((q.giver or Page.Known(M:Title(q))), mapID, q.x, q.y) end
    end, function()
        local q = state.quest
        if not q then return nil end
        local step = M:NextStep(q)
        if step then
            local go = step.npc and T("Navi zu %s", step.npc) or T("Navi starten")
            if step.dungeon then return T("Navi zum Dungeon"), T("Vorquest „%s“ beginnt mit Beute im Dungeon", step.title) end
            if step.turnIn then return go, T("Vorquest „%s“ abgeben", step.title) end
            return go, T("Vorquest „%s“ annehmen", step.title)
        end
        return T("Navi zu %s", q.giver or Page.Known(M:Title(q))), q.location
    end)
    -- Quellenangabe (MIT bzw. GPL) unten links, einzeilig; voller Text beim Drueberfahren
    local questCredit = T("Quest-Daten: Forever Dungeon Quests (Sundee, MIT)")
    local credit = ONE.Kit:Text(detail, questCredit, "small", "soft", 0, creditY, LW, "line")

    local bossView = dungeons.Bosses and dungeons.Bosses:Build(detail, {x = 0, y = listY, width = LW,
        height = (H - Page.CREDIT_H - 6) + listY})

    -- ===== Detailseite rechts: eine Karte mit Stufen, Vorbereitung und Eingang =====
    local RX, RW = LW + gap, W - LW - gap
    local sideH = H + bodyY
    local side = ONE.Kit:Card(detail, RX, bodyY, RW, sideH)
    local SW = RW - 16 - 28                   -- rechts Platz fuer die Scrollleiste (nur wenn noetig)
    local sideView = sideH - 14 - 12
    local sideScroll, sideChild = ScrollBody(side, 16, -14, SW, sideView)
    self.side = side
    local function Section(text)
        local fs, rule = ONE.Kit:Section(sideChild, text, 0, 0, SW)
        return {fs = fs, rule = rule}
    end
    local function Place(region, x, y)
        region:ClearAllPoints()
        region:SetPoint("TOPLEFT", sideChild, "TOPLEFT", x, y)
    end
    -- Abschnitt an y setzen; liefert die Oberkante seines Inhalts
    local function PlaceSection(sec, y)
        Place(sec.fs, 0, y)
        Place(sec.rule, 0, y - 21)
        return y - 30
    end
    local function Height(fs) return math.max(12, math.floor((fs.GetStringHeight and fs:GetStringHeight() or 12) + .5)) end

    -- Stufen: Gruppensuche + Empfehlung der Questdaten als Farbbalken, die eigene Stufe als Strich
    local levels = {sec = Section("STUFEN")}
    levels.line = ONE.Kit:Text(sideChild, "", "small", "text", 0, 0, SW, "wrap")
    local barW = SW
    levels.segs = {}
    for i = 1, 3 do
        local s = sideChild:CreateTexture(nil, "ARTWORK")
        s:SetHeight(8)
        levels.segs[i] = s
    end
    levels.mark = sideChild:CreateTexture(nil, "OVERLAY")
    levels.mark:SetSize(3, 16)
    Paint(levels.mark, 1, 1, 1, 1)
    levels.note = ONE.Kit:Text(sideChild, "", "small", "soft", 0, 0, SW, "wrap")
    -- Vorbereitung je Rolle (Klassen-Modul) + naechster Essens-Haendler beim Eingang
    local prepCard = {sec = Section("VORBEREITUNG")}
    prepCard.body = ONE.Kit:Text(sideChild, "", "small", "text", 0, 0, SW, "wrap")
    prepCard.food = ONE.Kit:Text(sideChild, "", "small", "text", 0, 0, SW - 22, "wrap")
    -- Tooltip ueber dem ganzen Abschnitt (die Pfeile liegen hoeher und bleiben anklickbar)
    local prepHover = CreateFrame("Frame", nil, sideChild)
    prepHover:SetSize(SW, 30)
    if prepHover.EnableMouse then prepHover:EnableMouse(true) end
    prepHover:SetScript("OnEnter", function(self)
        if not GameTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:SetText(T("Vorbereitung für Dungeon und Raid"), 1, .82, 0)
        GameTooltip:AddLine(T("Passend zu deiner Stufe kaufen oder herstellen lassen – die Gilde hilft (Berufe)."), 1, 1, 1, true)
        GameTooltip:AddLine(T("Rolle aus deiner Ausrichtung auf der Klassen-Seite."), .7, .7, .7, true)
        GameTooltip:Show()
    end)
    prepHover:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    local foodArrow = ONE.Widgets:NaviArrow(sideChild, 16, "TOPRIGHT", 0, 0, function()
        local m = prepCard.vendor
        local navi = ONE.modules and ONE.modules.nav
        if m and navi and type(navi.PointTo) == "function" then navi:PointTo(m.name, m.mapID, m.x, m.y) end
    end, function()
        local m = prepCard.vendor
        return m and T("Navi zu %s", m.name) or T("Navi starten"), m and T("Essen & Trinken")
    end)
    -- Eingang (Gebiet + woher bekannt; der Pfeil fuehrt hin) + Schluessel
    local doorCard = {sec = Section("EINGANG")}
    levels.head, prepCard.head, doorCard.head = levels.sec.fs, prepCard.sec.fs, doorCard.sec.fs
    doorCard.body = ONE.Kit:Text(sideChild, "", "small", "text", 0, 0, SW - 22, "wrap")
    local doorArrow = ONE.Widgets:NaviArrow(sideChild, 16, "TOPRIGHT", 0, 0, GoEntrance, EntranceTip)
    doorCard.key = ONE.Kit:Text(sideChild, "", "small", "text", 0, 0, SW, "wrap", 3)
    self.cards = {levels = levels, prep = prepCard, door = doorCard}

    local function FillLevels(d, y)
        y = PlaceSection(levels.sec, y)
        local level = M:PlayerLevel()
        Place(levels.line, 0, y)
        levels.line:SetText(T("Gruppensuche: %s · du: %s", Hex(d.color) .. d.min .. "–" .. d.max .. "|r", "|cffffffff" .. level .. "|r"))
        local advice = M:Advice(d)
        y = y - Height(levels.line) - 6
        if not advice then
            for _, s in ipairs(levels.segs) do s:Hide() end
            levels.mark:Hide()
            Place(levels.note, 0, y)
            levels.note:SetText(T("Keine Empfehlung in den Questdaten – es gilt die Stufe der Gruppensuche."))
            return y - Height(levels.note)
        end
        local lo, hi = advice[1].level, advice[#advice].level
        local span = math.max(1, hi - lo)
        local function X(v) return math.floor((math.max(lo, math.min(hi, v)) - lo) / span * barW + .5) end
        local notes = {}
        for i, a in ipairs(advice) do
            local spec = ADVICE[a.key]
            local seg = levels.segs[i]
            if seg then
                if i < #advice then
                    local c = spec[2]
                    seg:SetColorTexture(c[1], c[2], c[3], .85)
                    Place(seg, X(a.level), y)
                    seg:SetWidth(math.max(1, X(advice[i + 1].level) - X(a.level)))
                    seg:Show()
                else
                    seg:Hide()
                end
            end
            -- Erklaerung in der Farbe des Abschnitts (die Zahlen stehen nur hier, der Balken bleibt schmal)
            notes[#notes + 1] = Hex(spec[2]) .. T(spec[1], a.level) .. "|r"
        end
        for i = #advice, 3 do levels.segs[i]:Hide() end
        levels.mark:ClearAllPoints()
        levels.mark:SetPoint("TOP", sideChild, "TOPLEFT", X(level), y + 4)
        levels.mark:Show()
        y = y - 16
        Place(levels.note, 0, y)
        -- zwei Zeilen zu je zwei Angaben (Spielbild 06.12.2026: "passend ab | 14" brach mitten im Eintrag um)
        local first, second = {}, {}
        for i, n in ipairs(notes) do if i <= 2 then first[#first + 1] = n else second[#second + 1] = n end end
        levels.note:SetText(table.concat(first, " · ") .. (#second > 0 and ("\n" .. table.concat(second, " · ")) or ""))
        return y - Height(levels.note)
    end
    local function FillPrep(d, y)
        local top = y
        local prep, role = M:Prep()
        prepCard.sec.fs:SetText(role and (T("VORBEREITUNG") .. " · " .. T(M.ROLE_NAMES[role] or role)) or T("VORBEREITUNG"))
        y = PlaceSection(prepCard.sec, y)
        if prep then
            Place(prepCard.body, 0, y)
            prepCard.body:SetText(Accent(T("Essen")) .. "  " .. T(prep.food) .. "\n" .. Accent(T("Elixier")) .. "  "
                .. T(prep.elixir) .. "\n" .. Accent(T("Trank")) .. "  " .. T(prep.potion))
            prepCard.body:Show()
            y = y - Height(prepCard.body) - 6
        else
            prepCard.body:SetText("")
            prepCard.body:Hide()
        end
        local m, dist = M:FoodVendor(d.key)
        prepCard.vendor = m
        Place(prepCard.food, 0, y)
        foodArrow:ClearAllPoints()
        foodArrow:SetPoint("TOPRIGHT", sideChild, "TOPRIGHT", 0, y + 1)
        if m then
            local zone = M:ZoneName(m.mapID)
            local nav = ONE.ns and ONE.ns.nav
            local far = dist and nav and nav.Travel and nav.Travel.FormatDistance and nav.Travel.FormatDistance(dist)
            prepCard.food:SetText(Accent(T("Essen & Trinken")) .. "  " .. m.name .. (zone and (", " .. zone) or "")
                .. (far and (" " .. Dim(T("(%s vom Eingang)", far))) or ""))
            foodArrow:Show()
        else
            prepCard.food:SetText(Dim(T("Kein Händler mit Essen und Trinken beim Eingang bekannt.")))
            foodArrow:Hide()
        end
        y = y - Height(prepCard.food)
        Place(prepHover, 0, top)
        prepHover:SetHeight(top - y)
        return y
    end
    local function FillDoor(d, y)
        y = PlaceSection(doorCard.sec, y)
        local e = dungeons.Entrances and dungeons.Entrances:Get(d.key)
        Place(doorCard.body, 0, y)
        doorArrow:ClearAllPoints()
        doorArrow:SetPoint("TOPRIGHT", sideChild, "TOPRIGHT", 0, y + 1)
        if e then
            -- Gebiet statt roher Koordinaten (die braucht nur das Navi); dahinter, woher der Eingang bekannt ist
            local zone = M:ZoneName(e.mapID)
            local from = dungeons.Entrances:SourceText(e.source)
            doorCard.body:SetText((zone or T("Eingang bekannt – der Pfeil führt hin"))
                .. (from ~= "" and ("  " .. Dim("· " .. from)) or ""))
            doorArrow:Show()
        else
            doorCard.body:SetText(T("Noch unbekannt – betritt den Dungeon einmal, dann merkt Guild Trip sich den Eingang."))
            doorArrow:Hide()
        end
        y = y - Height(doorCard.body)
        -- Hinweis in der Spielsprache (QuestNotes.lua; Spielbild 06.12.2026: stand englisch da)
        local keyNote = d.keyNote
        if dungeons.QuestNote then keyNote = dungeons.QuestNote(d.keyNote, ONE.Language and ONE:Language() or "de") end
        if keyNote and keyNote ~= "" then
            y = y - 6
            Place(doorCard.key, 0, y)
            doorCard.key:SetText(Accent(T("Schlüssel")) .. "  " .. keyNote)
            doorCard.key:Show()
            y = y - Height(doorCard.key)
        else
            doorCard.key:SetText("")
            doorCard.key:Hide()
        end
        return y
    end
    local function FillCards(d)
        local y = FillLevels(d, 0) - gap
        y = FillPrep(d, y) - gap
        y = FillDoor(d, y)
        FitScroll(sideScroll, sideChild, -y, sideView)
    end

    local function ApplyView(d)
        local hasBosses = d and dungeons.Bosses and dungeons.Bosses:For(d.key) ~= nil
        local nBosses = hasBosses and #(dungeons.Bosses:For(d.key)) or 0
        if not hasBosses then state.view = "quests" end
        questTab:SetText(d and d.hasData and T("Quests (%d)", #d.quests) or T("Quests"))
        bossTab:SetText(nBosses > 0 and T("Bosse & Beute (%d)", nBosses) or T("Bosse & Beute"))
        if hasBosses then bossTab:Show() else bossTab:Hide() end
        local bosses = state.view == "bosses" and bossView ~= nil
        local active = bosses and bossTab or questTab
        tabLine:ClearAllPoints()
        tabLine:SetPoint("TOPLEFT", active, "BOTTOMLEFT", 4, 0)
        tabLine:SetPoint("TOPRIGHT", active, "BOTTOMRIGHT", -4, 0)
        for _, b in ipairs({questTab, bossTab}) do
            if b == active then if b.LockHighlight then b:LockHighlight() end
            elseif b.UnlockHighlight then b:UnlockHighlight() end
        end
        if bosses then
            questList.box:Hide() infoCard:Hide()
            noData:SetText("")
            bossView:Show(d.key)
            credit:SetText(dungeons.Bosses:Credit(d.key))
        else
            if bossView then bossView:Hide() end
            questList.box:Show() infoCard:Show()
            credit:SetText(questCredit)
        end
    end

    local function Changed() Page:Refresh() end
    if search.HookScript then search:HookScript("OnTextChanged", Changed) end

    -- Einzelheiten einer Quest (Vorquests stehen schon in der Liste – hier nur der Stand).
    -- Liefert Kopf (Questname) und Text; fehlende Angaben werden weggelassen statt "?" zu zeigen.
    local function QuestText(q, chain)
        local lines = {}
        local status = M:Status(q)
        local head = chain.repeated and chain.Part(#chain.prereqs + 1, q.ids) or Page.Known(M:Title(q))
        local first = T(STATUS_TEXT[status] or "")
        if chain.repeated then first = first .. "  " .. Dim(T("(Teil %d von %d)", #chain.prereqs + 1, #chain.titles)) end
        lines[#lines + 1] = first
        if q.name and q.name ~= M:Title(q) then lines[#lines + 1] = Dim("(" .. q.name .. ")") end
        local lv, minLv = M:Levels(q)
        if lv then lines[#lines + 1] = minLv and T("Stufe %d · annehmbar ab %d", lv, minLv) or T("Stufe %d", lv) end
        local who = {}
        if q.giver and q.giver ~= "" then who[#who + 1] = T("Questgeber: %s", q.giver) end
        if q.location and q.location ~= "" then who[#who + 1] = T("Ort: %s", q.location) end
        if #who > 0 then lines[#lines + 1] = table.concat(who, "  ·  ") end
        if q.classOnly then lines[#lines + 1] = T("Nur für: %s", T(CLASS_NAMES[q.classOnly] or q.classOnly)) end
        local done, total = M:PrereqState(q)
        if total > 0 then
            local nextStep = M:NextStep(q)
            local nextTitle = nextStep and Page.Known(nextStep.title)
            lines[#lines + 1] = T("Vorquests: %d von %d erledigt", done, total)
                .. (nextTitle and ("  ·  |cff40ff40" .. T("als Nächstes: %s", nextTitle) .. "|r") or "")
        end
        if #chain.follow > 0 then
            local parts = {}
            for j, id in ipairs(chain.follow) do
                parts[#parts + 1] = (M:IsDone({id}) and CHECK .. " " or "") .. chain.Part(#chain.prereqs + 1 + j, {id})
            end
            lines[#lines + 1] = Accent(T("Danach geht die Kette weiter") .. ":") .. " " .. table.concat(parts, ", ")
        end
        if dungeons.Share and state.selected then
            local names = {}
            for _, n in ipairs(dungeons.Share:QuestNeeders(state.selected.key, q)) do names[#names + 1] = dungeons.Share.Short(n.name) end
            if #names > 0 then lines[#lines + 1] = "|cff80e680" .. T("Braucht auch: %s", table.concat(names, ", ")) .. "|r" end
        end
        -- Hinweise der Dungeon-Questdaten in der Spielsprache, Programmierer-Notizen ausgeblendet (QuestNotes.lua)
        local note = q.notes
        if dungeons.QuestNote then note = dungeons.QuestNote(q.notes, ONE.Language and ONE:Language() or "de") end
        if note and note ~= "" then lines[#lines + 1] = Dim(note) end
        return head, table.concat(lines, "\n")
    end
    -- Einzelheiten einer Vorquest
    local function PreText(q, p, i, chain)
        local lines = {}
        local done = p.ids and M:IsDone(p.ids)
        lines[#lines + 1] = T(done and "Erledigt" or "Noch offen")
        lines[#lines + 1] = T("Vorquest für „%s“ (Schritt %d von %d)", Page.Known(M:Title(q)), i, #chain.prereqs)
        local lv, minLv
        if p.ids then lv, minLv = M:Levels({ids = p.ids}) end
        if lv then lines[#lines + 1] = minLv and T("Stufe %d · annehmbar ab %d", lv, minLv) or T("Stufe %d", lv) end
        local giver = Page.PreGiver(p)
        if giver then lines[#lines + 1] = p.item and giver or T("Questgeber: %s", giver) end
        if p.ids and #p.ids > 1 then lines[#lines + 1] = T("Eine von %d Quests reicht.", #p.ids) end
        local nextStep = M:NextStep(q)
        if nextStep and nextStep.prereq == p then lines[#lines + 1] = "|cff40ff40" .. T("Das ist der nächste Schritt – der Pfeil führt hin.") .. "|r" end
        return chain.Part(i, p.ids), table.concat(lines, "\n")
    end
    -- Kopf + Text in die Einzelheiten-Karte (Kopf leer = nur der Hinweis)
    local function ShowInfo(head, body)
        infoHead:SetText(head or "")
        local y = 0
        if head and head ~= "" then
            infoHead:Show()
            y = -(Height(infoHead) + 4)
        else
            infoHead:Hide()
        end
        info:ClearAllPoints()
        info:SetPoint("TOPLEFT", infoChild, "TOPLEFT", 0, y)
        info:SetText(body or "")
        FitScroll(infoScroll, infoChild, -y + Height(info) + 6, infoView)
    end

    local function RefreshGrid()
        local query = string.lower(search.GetText and search:GetText() or "")
        local all = self.lastAll
        local items = {}
        for _, d in ipairs(all) do
            local hay = string.lower(d.name .. " " .. (d.en or ""))
            if Page.InCategory(d, store.category) and (query == "" or hay:find(query, 1, true)) then items[#items + 1] = d end
        end
        self.items = items
        count:SetText(#items == 1 and T("1 Dungeon") or T("%d Dungeons", #items))
        for i, d in ipairs(items) do
            local t = tiles[i] or MakeTile(i)
            local col, row = (i - 1) % cols, math.floor((i - 1) / cols)
            t:ClearAllPoints()
            t:SetPoint("TOPLEFT", gchild, "TOPLEFT", col * (tileW + gap), -row * (tileH + gap))
            FillTile(t, d)
            t:Show()
        end
        for i = #items + 1, #tiles do tiles[i].item = nil tiles[i]:Hide() end
        local rows = math.ceil(#items / cols)
        local h = math.max(1, rows * (tileH + gap) - gap)
        gchild:SetHeight(h)
        local fits = h <= H - gridTop
        ONE.Kit.ShowScrollBar(gscroll, not fits)
        if fits and gscroll.SetVerticalScroll then gscroll:SetVerticalScroll(0) end
        empty:SetText(#items == 0 and T("Kein Dungeon gefunden – Suche ändern oder oben eine andere Auswahl treffen.") or "")
    end

    local function RefreshDetail(d)
        title:SetText(d.name)
        Page.PaintBanner(banner, bannerLift, d.key, W, Page.BANNER_H)
        sub:SetText(((d.en and d.en ~= d.name) and (Dim(d.en) .. "   ·   ") or "")
            .. Hex(d.color) .. T("Stufe %d–%d", d.min, d.max) .. "|r"
            .. (d.hasData and ("   ·   " .. T("%d/%d erledigt", d.done, #d.quests)) or ""))
        ApplyFocusBtn(d)
        if dungeons.Entrances and dungeons.Entrances:Get(d.key) then entrance:Enable() else entrance:Disable() end
        seek:SetText(dungeons.Share and dungeons.Share.myAd and T("Mein Gesuch") or T("Gruppe suchen"))
        local S = dungeons.Share
        local needers = S and S:Needers(d.key) or {}
        guildHover.names = nil
        if #needers > 0 then
            local names = {}
            for _, n in ipairs(needers) do names[#names + 1] = Page:ClassName(n.class, S.Short(n.name)) .. " (" .. n.level .. ")" end
            guildHover.names = names
            -- so viele Namen, wie in die Zeile passen, Rest als "+n"
            local head = Accent(T("Auch offen bei:")) .. " "
            local shown = {}
            for i, name in ipairs(names) do
                shown[#shown + 1] = name
                local rest = #names - i
                guildLine:SetText(head .. table.concat(shown, " · ") .. (rest > 0 and ("  +" .. rest) or ""))
                local w = guildLine.GetStringWidth and guildLine:GetStringWidth() or 0
                if w > headW and #shown > 1 then
                    shown[#shown] = nil
                    guildLine:SetText(head .. table.concat(shown, " · ") .. "  +" .. (#names - #shown))
                    break
                end
            end
        elseif S and not S:IsSharing() then
            guildLine:SetText(Dim(T("Gilde: „Fortschritt teilen“ ist aus")))
        else
            guildLine:SetText(Dim(T("Gilde: niemand mit offenen Quests")))
        end
        M:RequestTitles(d.quests)
        local rows = Page.QuestRows(d.quests)
        -- auch Vorquest- und Folgequest-Titel nachladen (sonst stuende dort "wird geladen …")
        local more = {}
        for _, it in ipairs(rows) do
            if it.pre and it.pre.ids then more[#more + 1] = {ids = it.pre.ids} end
            if not it.pre then for _, id in ipairs(it.chain.follow) do more[#more + 1] = {ids = {id}} end end
        end
        M:RequestTitles(more)
        questList:SetItems(rows)
        if not d.hasData then
            noData:SetText(T("Für diesen Dungeon gibt es noch keine Questdaten. Er ist neu in WoW Forever – "
                .. "sobald die Quelle ihn ergänzt, erscheint er hier mit allen Quests."))
        elseif #d.quests == 0 then
            noData:SetText(T("Für deine Fraktion und Klasse gibt es hier keine Quests."))
        else
            noData:SetText("")
        end
        -- Auswahl halten, wenn es die Zeile noch gibt
        local current
        for _, it in ipairs(rows) do if it.q == state.quest and it.pre == state.pre then current = it end end
        if not current then state.quest, state.pre = nil, nil end
        if current then
            if current.pre then ShowInfo(PreText(current.q, current.pre, current.i, current.chain))
            else ShowInfo(QuestText(current.q, current.chain)) end
            local q = current.q
            local step = M:NextStep(q)
            local canGuide = ONE.modules and ONE.modules.nav ~= nil and (
                (step and (step.map ~= nil or (step.dungeon and dungeons.Entrances and dungeons.Entrances:Get(d.key) ~= nil)))
                or (not step and M:MapFor(q) ~= nil and q.x ~= nil))
            if canGuide then guide:Show() else guide:Hide() end
        else
            ShowInfo(nil, #d.quests > 0 and Dim(T("Zeile anklicken für Questgeber, Ort und Hinweise.")) or "")
            guide:Hide()
        end
        FillCards(d)
        ApplyView(d)
    end

    self.refresh = function()
        local all = M:Dungeons()
        self.lastAll = all
        if category and category.Refresh then category:Refresh() end
        -- Klick auf einen Dungeon-Namen im Chat (ChatNames.lua): genau diesen zeigen, auch wenn der Filter ihn ausblendet
        local want = Page.wantKey
        Page.wantKey = nil
        if want then state.mode, state.key, state.quest, state.pre, state.view = "detail", want, nil, nil, "quests" end
        local d
        if state.mode == "detail" then
            for _, x in ipairs(all) do if x.key == state.key then d = x end end
            if not d then state.mode = "grid" end
        end
        state.selected = d
        if d then
            grid:Hide()
            detail:Show()
            RefreshDetail(d)
        else
            detail:Hide()
            grid:Show()
            RefreshGrid()
        end
        if want then Page.UpdateBack() end
    end
    return self.refresh
end

-- Detailseite eines Dungeons oeffnen (Kachel, Chat-Link) bzw. zurueck zur Uebersicht
function Page:Open(key)
    local s = self.state
    if not s then self.wantKey = key return end
    if s.key ~= key then s.quest, s.pre, s.view = nil, nil, "quests" end
    s.mode, s.key = "detail", key
    if ONE.Sound and ONE.Sound.Play then ONE.Sound:Play("page") end
    self:Refresh()
    Page.UpdateBack()
end
function Page:ShowGrid()
    if self.state then self.state.mode = "grid" end
    self:Refresh()
    Page.UpdateBack()
end
-- Zurueck-Knopf oben im Fenster: sichtbar, sobald die Detailseite offen ist
function Page.UpdateBack()
    if ONE.UI and ONE.UI.UpdateBackButton then pcall(ONE.UI.UpdateBackButton, ONE.UI) end
end
function Page:IsDetail() return self.state ~= nil and self.state.mode == "detail" end

function Page:Refresh() if self.refresh then self.refresh() end end

-- Kopfbild: Ladebildschirm aus dem Client, sonst die gezeichnete Karte
function Page.PaintBanner(tex, lift, key, w, h)
    local aspect = w / math.max(1, h)
    if dungeons.Art and dungeons.Art:Apply(tex, key, aspect, lift) then return "picture" end
    if lift then lift:Hide() end
    tex:SetTexture("Interface\\AddOns\\ONE_Dungeons\\Textures\\Map" .. Page.MapVariant(key))
    -- Kartenbild 4:1 -> oben/unten etwas abschneiden statt verzerren
    local frac = math.min(1, (4 * h) / math.max(1, w))
    tex:SetTexCoord(0, 1, (1 - frac) / 2, 1 - (1 - frac) / 2)
    return "map"
end
-- Kartenbild je Dungeon: fest (aus dem Schluessel), eine von vier Landschaften
function Page.MapVariant(key)
    local h = 0
    for i = 1, #(key or "") do h = (h * 31 + key:byte(i)) % 9973 end
    return h % 4 + 1
end
-- Auswahl links: Kategorien mit Zaehlern
local BANDS = {{10, 19}, {20, 29}, {30, 39}, {40, 49}, {50, 60}}
function Page.InCategory(d, cat)
    if cat == "all" or cat == nil then return true end
    if cat == "level" then return d.suitable end
    if cat == "open" then return d.hasData and (d.open or 0) > 0 end
    local lo = tonumber(cat)
    if lo then
        for _, b in ipairs(BANDS) do if b[1] == lo then return d.min >= b[1] and d.min <= b[2] end end
    end
    return false
end
function Page:CategoryOptions()
    local all = self.lastAll or (dungeons.Model and dungeons.Model:Dungeons()) or {}
    local function Count(cat)
        local n = 0
        for _, d in ipairs(all) do if Page.InCategory(d, cat) then n = n + 1 end end
        return n
    end
    local level = dungeons.Model and dungeons.Model:PlayerLevel() or 0
    local out = {{value = "level", text = T("Für deine Stufe (%d) · %d", level, Count("level"))},
        {value = "all", text = T("Alle Dungeons · %d", Count("all"))},
        {value = "open", text = T("Mit offenen Quests · %d", Count("open"))}}
    for _, b in ipairs(BANDS) do
        local n = Count(tostring(b[1]))
        if n > 0 then out[#out + 1] = {value = tostring(b[1]), text = T("Stufe %d–%d · %d", b[1], b[2], n)} end
    end
    return out
end

function Page:ClassName(class, text)
    local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    if c and c.colorStr then return "|c" .. c.colorStr .. text .. "|r" end
    if c and c.r then return string.format("|cff%02x%02x%02x%s|r", Byte(c.r), Byte(c.g), Byte(c.b), text) end
    return text
end

-- Kleines Blizzard-Fenster: Gruppengesuch fuer den gewaehlten Dungeon.
function Page:OpenSeekDialog(d)
    local S = dungeons.Share
    if not S then return end
    local f = self.dialog
    if not f then
        -- Eigenes Blizzard-Fenster UEBER dem ONE-Fenster (hoehere Ebene), mit
        -- deckendem Hintergrund und Mausfang, damit nichts durchscheint oder durchklickt.
        -- Im Glas-Aussehen Glasfenster statt Blizzard-Holzrahmen (Nutzer 19.11.2026)
        local glass = ONE.Glass and ONE.Glass.Active and ONE.Glass:Active() and ONE.Themes and ONE.Themes.RegisterWindow
        local ok, frame = false, nil
        if not glass then ok, frame = pcall(CreateFrame, "Frame", "ProjectONEGroupDialog", UIParent, "BasicFrameTemplateWithInset") end
        f = ok and frame or CreateFrame("Frame", "ProjectONEGroupDialog", UIParent)
        f:SetSize(340, 236)
        f:SetPoint("CENTER", ONE.UI.frame or UIParent, "CENTER", 0, 0)
        f:SetFrameStrata("FULLSCREEN_DIALOG")
        if f.SetFrameLevel then f:SetFrameLevel(100) end
        if f.SetToplevel then f:SetToplevel(true) end
        if f.EnableMouse then f:EnableMouse(true) end
        local shade = f:CreateTexture(nil, "BACKGROUND", nil, -8)
        shade:SetPoint("TOPLEFT", f, "TOPLEFT", 3, -3)
        shade:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -3, 3)
        shade:SetColorTexture(.05, .04, .03, .97)
        if glass then shade:Hide() end
        if UISpecialFrames then table.insert(UISpecialFrames, "ProjectONEGroupDialog") end
        if ONE.UI.frame and ONE.UI.frame.HookScript then
            ONE.UI.frame:HookScript("OnHide", function() f:Hide() end)
        end
        f.title = Text(f, "GTFont_GameFontNormal", 14, -6, 300, "accent")
        Text(f, "GTFont_GameFontHighlight", 16, -36, 300, "text", T("Wen suchst du noch?"))
        f.roles = {}
        for i, key in ipairs({"T", "H", "D"}) do
            local okC, c = pcall(CreateFrame, "CheckButton", nil, f, "UICheckButtonTemplate")
            if not okC or not c then c = CreateFrame("CheckButton", nil, f) end
            c:SetSize(24, 24)
            c:SetPoint("TOPLEFT", f, "TOPLEFT", 14 + (i - 1) * 104, -56)
            local label = Text(f, "GTFont_GameFontHighlight", 0, 0, 70, "text", S:RoleName(key))
            label:ClearAllPoints()
            label:SetPoint("LEFT", c, "RIGHT", 2, 0)
            f.roles[key] = c
        end
        Text(f, "GTFont_GameFontHighlight", 16, -94, 300, "text", T("Notiz (optional):"))
        local okE, edit = pcall(CreateFrame, "EditBox", nil, f, "InputBoxTemplate")
        if not okE or not edit then edit = CreateFrame("EditBox", nil, f) end
        edit:SetSize(296, 22)
        edit:SetPoint("TOPLEFT", f, "TOPLEFT", 22, -114)
        if edit.SetAutoFocus then edit:SetAutoFocus(false) end
        if edit.SetMaxLetters then edit:SetMaxLetters(80) end
        f.note = edit
        Text(f, "GTFont_GameFontDisableSmall", 16, -146, 308, "soft",
            T("Alle Gildenmitglieder mit Guild Trip sehen dein Gesuch. Es endet nach 30 Minuten oder wenn du es schließt."))
        ONE.Widgets:Button(f, T("Gesuch aufgeben"), 150, 26, "BOTTOMLEFT", 14, 14, function()
            local roles = {}
            for _, key in ipairs({"T", "H", "D"}) do
                if f.roles[key].GetChecked and f.roles[key]:GetChecked() then roles[#roles + 1] = key end
            end
            if #roles == 0 then roles = {"T", "H", "D"} end
            S:PostAd(f.dungeon.key, table.concat(roles, ","), 1, f.note.GetText and f.note:GetText() or "")
            f:Hide()
            ONE.UI:OpenLink("groups")
        end)
        ONE.Widgets:Button(f, T("Abbrechen"), 120, 26, "BOTTOMRIGHT", -14, 14, function() f:Hide() end)
        if glass then
            ONE.Themes:RegisterWindow(f, nil, f.title)
            if ONE.Widgets.CloseButton then ONE.Widgets:CloseButton(f, "TOPRIGHT", -6, -6, function() f:Hide() end) end
            if ONE.Themes.StyleTree then ONE.Themes:StyleTree(f) end
        end
        self.dialog = f
    end
    f.dungeon = d
    f.title:SetText(T("Gruppe suchen: %s", d.name))
    for _, c in pairs(f.roles) do if c.SetChecked then c:SetChecked(false) end end
    if f.note.SetText then f.note:SetText("") end
    f:Show()
    return f
end

-- Startseiten-Kachel: bester Dungeon fuer die eigene Stufe mit offenen Quests.
function Page:Tile(card, body)
    local first = body:Text("", "body", "text")
    local second = body:Text("", "small", "soft")
    body:Action(T("Dungeons öffnen"), function() ONE.UI:OpenLink("dungeons") end)
    return function()
        local best
        for _, d in ipairs(dungeons.Model:Dungeons()) do
            if d.suitable and d.open > 0 and (not best or d.min < best.min) then best = d end
        end
        if best then
            first:SetText(best.name)
            second:SetText(best.open == 1 and T("1 Quest offen") or T("%d Quests offen", best.open))
        else
            first:SetText(T("Alles erledigt"))
            second:SetText(T("Keine offenen Dungeon-Quests"))
        end
    end
end

-- Ein Reiter fuer Dungeons und Gruppen: Umschalter oben links.
function Page:BuildCombined(panel)
    local W, H = ONE.UI.Layout.width, ONE.Geometry.tokens.contentHeight
    local dv = CreateFrame("Frame", nil, panel)
    dv:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, 0)
    dv:SetSize(W, H)
    local gv = CreateFrame("Frame", nil, panel)
    gv:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, 0)
    gv:SetSize(W, H)
    local tv = CreateFrame("Frame", nil, panel)
    tv:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, 0)
    tv:SetSize(W, H)
    self.embedded, dungeons.Groups.embedded = true, true
    local refreshD = self:Build(dv)
    local refreshG = dungeons.Groups:Build(gv)
    local refreshT = dungeons.TripsPage and dungeons.TripsPage:Build(tv)
    -- Die drei Umschalter muessen in die linke Spalte passen (290, im Buch die linke Seite);
    -- bis 0.6.4 ragte "Ausfluege" unter die rechte Karte.
    local L = false
    local span = L and L.width or 290
    local bw = math.floor((span - 8) / 3)
    local bD = ONE.Widgets:Button(panel, T("Übersicht"), bw, 24, "TOPLEFT", 0, -2, function() Page:ShowView("dungeons") end)
    local bG = ONE.Widgets:Button(panel, "Gruppen", bw, 24, "TOPLEFT", bw + 4, -2, function() Page:ShowView("groups") end)
    local bT = ONE.Widgets:Button(panel, "Ausflüge", span - 2 * (bw + 4), 24, "TOPLEFT", 2 * (bw + 4), -2, function() Page:ShowView("trips") end)
    self.combined = {dv = dv, gv = gv, tv = tv, refreshD = refreshD, refreshG = refreshG, refreshT = refreshT, bD = bD, bG = bG, bT = bT}
    -- 0.6.8: Reisepass als vierte Ansicht (nur Blizzard-Aussehen; im Buch bleibt alles wie es war)
    if dungeons.PassPage and not (false) and ONE.UI.sidebar then
        local pv = CreateFrame("Frame", nil, panel)
        pv:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, 0)
        pv:SetSize(W, H)
        self.combined.pv = pv
        self.combined.refreshP = dungeons.PassPage:Build(pv)
    end
    -- 0.6.8: mit Symbolleiste stehen die drei Ansichten oben in der Kopfzeile
    if ONE.UI.SetViews and ONE.UI:SetViews("dungeons", self:HeaderViews(), "dungeons") then
        ONE.UI:RetireButtons(bD, bG, bT)
        self.headerViews = true
    end
    return function() Page:RefreshCombined() end
end

function Page:HeaderViews(nG, nT)
    local function Go(key) Page:ShowView(key) end
    -- erste Unterseite heisst nicht wie der Bereich (Nutzer 23.11.2026), wie Startseite/Gilde: "Uebersicht"
    return {{key = "dungeons", label = T("Übersicht"), onClick = Go},
        {key = "groups", label = (nG or 0) > 0 and T("Gruppen (%d)", nG) or T("Gruppen"), onClick = Go},
        {key = "trips", label = (nT or 0) > 0 and T("Ausflüge (%d)", nT) or T("Ausflüge"), onClick = Go},
        self.combined and self.combined.pv and {key = "pass", label = T("Reisepass"), onClick = Go} or nil}
end

function Page:ShowView(view)
    -- "Übersicht" nochmal anklicken fuehrt von der Detailseite zurueck zu den Kacheln
    if view == "dungeons" and self.view == "dungeons" and self.state then self.state.mode = "grid" end
    self.view = view
    self:RefreshCombined()
    Page.UpdateBack()
end

function Page:RefreshCombined()
    local c = self.combined
    if not c then return end
    local S = dungeons.Share
    local n = S and type(S.Ads) == "function" and #S:Ads() or 0
    c.bG:SetText(n > 0 and T("Gruppen (%d)", n) or T("Gruppen"))
    local nt = dungeons.Trips and #dungeons.Trips:List() or 0
    c.bT:SetText(nt > 0 and T("Ausflüge (%d)", nt) or T("Ausflüge"))
    local view = (self.view == "groups" or self.view == "trips" or (self.view == "pass" and c.pv)) and self.view or "dungeons"
    if self.headerViews then ONE.UI:SetViews("dungeons", self:HeaderViews(n, nt), view) end
    local frames = {dungeons = c.dv, groups = c.gv, trips = c.tv, pass = c.pv}
    local buttons = {dungeons = c.bD, groups = c.bG, trips = c.bT}
    for key, f in pairs(frames) do if key == view then f:Show() else f:Hide() end end
    for key, b in pairs(buttons) do
        if key == view then if b.LockHighlight then b:LockHighlight() end
        elseif b.UnlockHighlight then b:UnlockHighlight() end
    end
    if view == "groups" then if c.refreshG then c.refreshG() end
    elseif view == "trips" then if c.refreshT then c.refreshT() end
    elseif view == "pass" then if c.refreshP then c.refreshP() end
    elseif c.refreshD then c.refreshD() end
end

function Page:Register()
    if not (ONE.UI and ONE.UI.AddTab and ONE.Kit) then return false end
    ONE.Kit:RegisterTile("dungeons", {title = "DUNGEONS", order = 25,
        build = function(card, body) return Page:Tile(card, body) end})
    local ok = ONE.UI:AddTab("dungeons", T("Dungeons"), function(panel) return self:BuildCombined(panel) end)
    -- Gilde-Seite "Was steht an": offene Gruppengesuche
    if ONE.UI.AddFeed then
        ONE.UI:AddFeed("groups", function()
            local S, out = dungeons.Share, {}
            for _, ad in ipairs(S:Ads()) do
                local fits = S:Fit(ad)
                out[#out + 1] = {icon = "Interface\\Icons\\INV_Sword_04", link = "groups", sort = fits and 5 or 20,
                    text = T("%s sucht Gruppe: %s", S.Short(ad.owner), S:DungeonName(ad.key))}
            end
            return out
        end)
    end
    -- Gruppenfinder: Rolle in Optionen › Dungeons (Hinweise = Funktion "dungeons.notify")
    if ONE.UI.AddSetting and dungeons.Share then
        local S = dungeons.Share
        local function Changed() if dungeons.Groups and dungeons.Groups.Refresh then dungeons.Groups:Refresh() end end
        ONE.UI:AddSetting({id = "groupRole", category = "dungeons", section = "Gruppen", order = 20, kind = "dropdown", width = 200,
            label = "Deine Rolle",
            tooltip = "Mit dieser Rolle meldest du dich bei Gruppengesuchen und Gildenausflügen an.",
            options = function()
                return {{value = "T", text = S:RoleName("T")}, {value = "H", text = S:RoleName("H")}, {value = "D", text = S:RoleName("D")}}
            end,
            get = function() return S:Settings().role or "D" end, set = function(v) S:Settings().role = v Changed() end})
    end
    if ONE.UI.AddShareOption then
        ONE.UI:AddShareOption({id = "dungeons", module = "dungeons", order = 20, label = "Dungeon-Fortschritt teilen",
            tooltip = "Gildenmitglieder mit Guild Trip sehen, welche Dungeon-Quests du noch offen hast. Dazu gehen von dir gefundene Dungeon-Eingänge an die Gilde.",
            get = function() return dungeons.Share:IsSharing() end, set = function(on) dungeons.Share:SetSharing(on) end})
    end
    -- frueherer Reiter "Gruppen": oeffnet jetzt die Gruppen-Ansicht hier
    if ONE.UI.AddAlias then ONE.UI:AddAlias("groups", "dungeons", function() Page.view = "groups" end) end
    -- Kalender/"Was steht an": direkt in die Ausfluege (TripsPage.selectId waehlt einen aus)
    if ONE.UI.AddAlias then ONE.UI:AddAlias("trips", "dungeons", function() Page.view = "trips" end) end
    return ok
end
