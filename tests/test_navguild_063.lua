-- Offline-Test 0.6.1: Navi-Ziele (Gilde, Lehrer, Flugmeister) und die
-- Neuigkeiten-Liste der Gilde-Seite ("Was steht an").
local root = arg[1] or "src"
local ONE = {db = {}, modules = {}}
_G.ProjectONE = ONE

-- Navi-Seite ohne Fenster laden; Welt: x/y direkt in Metern, Spieler bei 0,0 auf Kontinent 1
local nav = {}
local started
nav.Travel = {
    World = function(mapID, x, y) if mapID == 99 then return 0, x, y end return 1, x * 1000, y * 1000 end,
    PlayerWorld = function() return 1, 0, 0 end,
    Distance = function(ax, ay, bx, by) return math.sqrt((ax - bx) ^ 2 + (ay - by) ^ 2) end,
    FormatDistance = function(d) return math.floor(d) .. " m" end,
}
nav.Arrow = {
    Start = function(_, name) started = {"peer", name} end,
    StartPoint = function(_, label) started = {"point", label} end,
    StartWorld = function(_, label, c, x, y) started = {"world", label, c, x, y} end,
}
nav.Flights = {
    Nodes = function() return {
        [1] = {name = "Orgrimmar, Durotar", continent = 1, x = 300, y = 400},
        [2] = {name = "Crossroads, Brachland", continent = 1, x = 30, y = 40},
        [3] = {name = "Unbekannt, Irgendwo", continent = 1, x = 1, y = 1},
    } end,
    Known = function() return {[1] = true, [2] = true} end,
}
assert(loadfile(root .. "/ONE_Nav/Page.lua"))("ONE_Nav", nav)
local Page = nav.Page

-- Gilde: live teilende Mitglieder, naechste zuerst
ONE.modules.guild = {
    LivePeers = function() return {{name = "Fern-Realm", mapID = 1, x = .9, y = .9}, {name = "Nah-Realm", mapID = 1, x = .01, y = .01},
        {name = "Weg-Realm", mapID = 99, x = 1, y = 1}} end,
    DescribePeer = function() return {region = "Durotar"} end,
}
UnitName = function() return "Ich" end
local base = ONE.modules.guild.LivePeers
ONE.modules.guild.LivePeers = function() local l = base() l[#l + 1] = {name = "Ich-Realm", mapID = 1, x = 0, y = 0} return l end
local g = Page:Targets("guild")
assert(#g == 3 and g[1].name == "Nah" --[[ ohne "Ich" ]] and g[2].name == "Fern" and g[3].name == "Weg", "Gilde nach Entfernung")
assert(g[3].distText == "anderer Kontinent")
g[1].go()
assert(started[1] == "peer" and started[2] == "Nah-Realm")

-- Lehrer: nur der eigene Klassenlehrer (oben), Berufe und Waffen nach Entfernung
UnitClass = function() return "Priester", "PRIEST" end
ONE.modules.crafting = {AllTrainers = function() return {
    {npc = "Bergbau-Lehrer", kind = "profession", what = "Bergbau", map = 1, x = .1, y = .1, area = "Orgrimmar, Tal der Ehre"},
    {npc = "Priester-Lehrer", kind = "class", what = "Priester", map = 1, x = .5, y = .5},
    {npc = "Krieger-Lehrer", kind = "class", what = "Krieger", map = 1, x = .01, y = .01},
    {npc = "Ohne Ort", kind = "weapon", what = "Waffenmeister"},
} end}
local t = Page:Targets("trainers")
assert(#t == 2, "fremde Klassenlehrer und Lehrer ohne Position fehlen: " .. #t)
assert(t[1].name == "Priester-Lehrer" and t[2].name == "Bergbau-Lehrer", "eigener Klassenlehrer zuerst")
t[2].go()
assert(started[1] == "point" and started[2] == "Bergbau-Lehrer")

-- Flugmeister: nur bekannte, naechster zuerst, Pfeil ueber Weltkoordinaten
local f = Page:Targets("flights")
assert(#f == 2 and f[1].name == "Crossroads" and f[1].info == "Brachland", "Flugmeister: " .. tostring(f[1] and f[1].name))
f[1].go()
assert(started[1] == "world" and started[3] == 1 and started[4] == 30)

-- Neuigkeiten-Liste: Eintraege aller Module, sortiert, Fehler eines Moduls stoeren nicht
local UI = {feeds = {}}
local src = assert(io.open(root .. "/ONE_Core/UI.lua")):read("*a")
local feedCode = src:match("(function UI:AddFeed.-\nend\nfunction UI:FeedItems.-\nend)\n")
assert(feedCode, "AddFeed/FeedItems fehlen im Kern")
assert(loadstring("local UI = ...\n" .. feedCode))(UI)
UI:AddFeed("a", function() return {{text = "spaeter", sort = 30}, {text = "zuerst", sort = 5}} end)
UI:AddFeed("kaputt", function() error("absichtlich") end)
UI:AddFeed("b", function() return {{text = "Mitte", sort = 10}, {kein = "text"}} end)
local items = UI:FeedItems()
assert(#items == 3 and items[1].text == "zuerst" and items[2].text == "Mitte" and items[3].text == "spaeter")

-- 06.12.2026: Aufteilung der Navi-Seite (Gestaltungsregeln) – Ziel-Karte oben (Kit:Card), Werkzeugzeile nur
-- bei Lehrern/Haendlern, sonst beginnt die Liste direkt unter der Karte (kein leeres Band); alles in 726 x 437.
-- Quests: Liste links, Detail rechts, Ziele untereinander (jede Zeile haengt an der vorigen).
do
    local made = {}
    local function Region(kind, parent)
        local r = {kind = kind, parent = parent, shown = true, scripts = {}}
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
        function r:SetText(t) self.text = t end
        function r:GetText() return self.text or "" end
        function r:SetScript(e, fn) self.scripts[e] = fn end
        function r:HookScript(e, fn) self.scripts["hook:" .. e] = fn end
        function r:Show() self.shown = true end
        function r:Hide() self.shown = false end
        function r:IsShown() return self.shown end
        function r:GetVerticalScroll() return 0 end
        function r:GetStringHeight() return (self.text or "") == "" and 0 or 16 end
        function r:CreateTexture() return Region("Texture", self) end
        function r:CreateFontString() return Region("FontString", self) end
        return r
    end
    CreateFrame = function(kind, _, parent) return Region(kind, parent) end
    UIParent = Region("Frame")
    GetServerTime = function() return 1 end
    UnitLevel = function() return 20 end
    UnitFactionGroup = function() return "Horde" end
    function ONE:IsEnabled() return true end
    function ONE:Print() end
    local views
    ONE.UI = {Layout = {width = 726}, frame = UIParent, sidebar = UIParent, Refresh = function() end,
        SetViews = function(_, id, items) views = items return true end,
        RetireButtons = function(_, ...) for i = 1, select("#", ...) do local b = select(i, ...) b:Hide() b.Show = function() end end end}
    for _, f in ipairs({"Themes.lua", "Kit.lua", "Geometry.lua", "Fit.lua", "Widgets.lua"}) do
        assert(loadfile(root .. "/ONE_Core/" .. f))("ONE_Core", ONE)
    end
    ONE.Themes:Initialize()
    nav.Arrow.Stop = function() end
    nav.Merchants = {Filter = function() return "all" end, FilterOptions = function() return {{value = "all", text = "Alle"}} end,
        SetFilter = function() end, List = function() return {} end, Store = function() return {} end, CatText = function() return "" end, CATEGORIES = {}}
    local K, W, H = ONE.Kit, 726, ONE.Geometry.tokens.contentHeight
    local function Inside(panel, what)
        for _, r in ipairs(made) do
            if r.parent == panel and r.shown and r.point and r.point[1] == "TOPLEFT" and r.point[2] == panel and r.w and r.h then
                local x, y = r.point[4], r.point[5]
                assert(x >= 0 and y <= 0 and x + r.w <= W and -y + r.h <= H,
                    ("%s: %s ragt hinaus (%s,%s) %sx%s"):format(what, r.kind, x, y, r.w, r.h))
            end
        end
    end
    local function Shown(list) return list.box.shown end

    -- 1) mit Symbolleiste
    made = {}
    local panel = Region("Frame")
    Page.view = "guild"
    ONE.modules.guild.LivePeers = function() return {} end
    local refresh = Page:Build(panel)
    refresh()
    local card = Page.goalCard
    assert(card.cardHeight == Page.LAYOUT.cardH and card.point[5] == 0 and card.w == W, "Ziel-Karte oben, volle Breite")
    assert(card.title and card.title.text == "AKTUELLES ZIEL", "Kit:Card mit Titel")
    for _, r in ipairs(made) do   -- Ziel-Text und Tipp liegen unter der Titellinie und in der Karte
        if r.parent == card and r.kind == "FontString" and r ~= card.title and r.point and r.point[2] == card then
            assert(r.point[5] <= K.card.bodyY and r.point[4] + (r.w or 0) <= card.w, "Text in der Karte unter der Linie")
        end
    end
    local belowCard = -(Page.LAYOUT.cardH + K.page.gap)
    for _, view in ipairs({"guild", "flights"}) do
        Page.view = view refresh()
        local list = Page.activeList
        assert(list == Page.lists.plain and Shown(list) and not Shown(Page.lists.tools), view .. ": Liste ohne Werkzeugzeile")
        assert(list.opts.y == belowCard, view .. ": Liste beginnt direkt unter der Ziel-Karte (kein leeres Band): " .. list.opts.y)
        assert(-list.opts.y + list.opts.height == H, view .. ": Liste reicht bis zum unteren Rand")
        assert(not Page.searchBox.shown, view .. ": keine Suche")
        Inside(panel, view)
        if view == "guild" then
            assert(Page.empty.shown and Page.empty.point[5] == belowCard - 30, "leere Liste: Hinweis unter den Spaltenkoepfen")
        else
            assert(not Page.empty.shown, "Flugmeister bekannt: kein Leer-Hinweis")
        end
    end
    Page.view = "trainers" refresh()
    local tl = Page.activeList
    assert(tl == Page.lists.tools and Shown(tl) and not Shown(Page.lists.plain), "Lehrer: Liste unter der Werkzeugzeile")
    assert(Page.toolY == belowCard and tl.opts.y == belowCard - K.page.toolbarH - K.page.gap and -tl.opts.y + tl.opts.height == H)
    assert(Page.searchBox.shown and Page.searchBox.point[5] <= belowCard and Page.searchBox.point[5] - 22 >= tl.opts.y, "Suche in der Werkzeugzeile")
    Inside(panel, "trainers")
    Page.view = "merchants" refresh()
    assert(Page.activeList == Page.lists.tools and not Page.searchBox.shown, "Haendler: Auswahl, keine Suche")
    Inside(panel, "merchants")
    assert(views and #views == 4 and views[1].key == "guild", "Ansichten in der Kopfzeile")

    -- 2) ohne Symbolleiste (Buch): Ansichts-Knoepfe in eigener Zeile, Liste darunter
    made = {}
    ONE.UI.SetViews = function() return false end
    local book = Region("Frame")
    Page.view = "guild"
    local refreshBook = Page:Build(book)
    refreshBook()
    assert(Page.toolY == belowCard - K.page.toolbarH - K.page.gap and Page.activeList.opts.y == Page.toolY, "Buch: Liste unter den Knoepfen")
    Inside(book, "Buch Gilde")
    Page.view = "trainers" refreshBook()
    Inside(book, "Buch Lehrer")

    -- 3) Quests (eingebettet im Reiter Leveln): Liste links, Detail rechts ab y = 0 in voller Hoehe
    assert(loadfile(root .. "/ONE_Nav/Quests.lua"))("ONE_Nav", nav)
    local Q = nav.Quests
    local objectives = {}
    for i = 1, 8 do objectives[i] = {text = "Ziel Nummer " .. i .. ": 0/5", finished = i == 1} end
    Q.Log = function() return {{id = 1, title = "Eine sehr lange Elite-Quest mit langem Namen", level = 22, elite = true, objectives = objectives},
        {id = 2, title = "Kurz", level = 20, objectives = {}}} end
    Q.Locations = function() return {} end
    made = {}
    local box = Region("Frame")
    box:SetSize(W, H)
    local refreshQ = Q:Build(box, true)
    refreshQ()
    assert(Q.list.opts.y == 0 and Q.list.opts.height == H, "Questlog eingebettet: ab y = 0, volle Hoehe")
    assert(Q.card.point[5] == 0 and Q.card.cardHeight == H and Q.card.point[4] == Q.LAYOUT.leftW + K.page.gap
        and Q.card.point[4] + Q.card.cardWidth == W, "Detail rechts, gleiche Oberkante, buendig rechts")
    Inside(box, "Quests")
    local cols = Q.list.opts.columns
    -- 6 Pixel Rand rechts seit 08.12.2026 (Kit.FitColumns): 196 statt 202
    assert(cols[1].width >= 190, "Quest-Titel hat Platz: " .. cols[1].width)
    -- Ziele haengen untereinander (nicht feste 20er-Zeilen) und alles bleibt ueber den Knoepfen
    local chain, prev = 0, nil
    for _, r in ipairs(made) do
        if r.parent == Q.card and r.kind == "FontString" and type(r.text) == "string" and r.text:find("Ziel Nummer", 1, true) then
            if prev then assert(r.point[2] == prev and r.point[3] == "BOTTOMLEFT", "Ziel haengt am vorigen") end
            prev, chain = r, chain + 1
        end
    end
    assert(chain == 8, "alle 8 Ziele sichtbar: " .. chain)
    assert(Q.detailUsed <= Q.detailRoom, ("Detail passt in die Karte: %d > %d"):format(Q.detailUsed, Q.detailRoom))
    -- eigene Seite mit Symbolleiste (angehoben): Inhalt ab -lift
    made = {}
    local own = Region("Frame")
    own.__oneLifted = 54
    Q:Build(own)()
    assert(Q.list.opts.y == -54 and Q.list.opts.height == H, "eigene Quest-Seite: ab -lift, Fensterhoehe gleich")
end
print("OK test_navguild_063 (inkl. Seitenaufteilung)")
