-- Offline-Test 06.12.2026: Leveln › Ausruestung als Charakterbild (Spielbild Schurke 15: „#271202“ statt Namen,
-- abgeschnittene Texte, Liste scrollt trotz Platz; Nutzer: „lass dir was nettes einfallen“).
--  * je Platz eine Karte in zwei Spalten wie das Charakterfenster, Waffen unten, letzte Karte = Ueberblick
--  * Schild „+x %“ / „neu“ / „bald ab N“, leerer Platz zeigt das WoW-Platzsymbol
--  * Namen, die der Server noch nicht geschickt hat: „wird geladen …“ (nie „#Nummer“), neu zeichnen bei ITEM_DATA_LOAD_RESULT
--  * rechts „Wohin lohnt es sich?“: Verbesserungen nach Ziel gebuendelt (Way.Targets), Klick = Way:Get
local root = arg[1] or "src"
local level = 15
_G.UnitLevel = function() return level end
_G.UnitClass = function() return "Schurke", "ROGUE" end
_G.UnitRace = function() return "Mensch", "Human" end
_G.UnitFactionGroup = function() return "Alliance" end
_G.GetLocale = function() return "deDE" end
_G.GetInventoryItemLink = function() return nil end
_G.GetNumGuildMembers = function() return 0 end
_G.GetTime = function() return 100 end
local ONE = {ns = {}, modules = {}, db = {}}
_G.ProjectONE = ONE
function ONE:Print() end
function ONE:Notify(t) self.notified = t end

-- 1) Way.Targets: buendeln, sortieren, Text
local lev = {}
assert(loadfile(root .. "/ONE_Leveling/GearData.lua"))("ONE_Leveling", lev)
assert(loadfile(root .. "/ONE_QuestDB/Data.lua"))("ONE_QuestDB", {})
local dungeons = {}
assert(loadfile(root .. "/ONE_Dungeons/Catalog.lua"))("ONE_Dungeons", dungeons)
ONE.ns.dungeons = dungeons
local W = assert(loadfile(root .. "/ONE_Leveling/Way.lua"))("ONE_Leveling", lev)
local function Row(slot, item, plus, src) return {slot = {key = slot, name = slot}, now = {item = {id = item}, sources = {src}}, upgrade = true, plus = plus} end
local dm = {kind = "d", dungeon = "dm", npc = 646}
local plan = {
    Row("Beine", 1934, 24, dm),
    Row("Waffe", 1951, 100, {kind = "d", dungeon = "dm", npc = 645}),
    Row("Rücken", 10, 100, {kind = "a", price = 800}),
    Row("Hände", 11, 100, {kind = "a", price = 12200}),
    Row("Brust", 12, 27, {kind = "c", prof = "Lederverarbeitung", status = "guild", guild = {}}),
    {slot = {key = "x", name = "Kopf"}, now = {item = {id = 13}, sources = {dm}}, upgrade = false, plus = 0}, -- hast du: zaehlt nicht
}
local t = W.Targets(plan)
assert(#t == 3, "drei Ziele (Todesminen, Auktionshaus, Beruf): " .. #t)
assert(t[1].key == "a" and #t[1].rows == 2 and t[1].gain == 100 and t[1].price == 13000, "Auktionshaus vorn (2 Teile, neu)")
assert(t[2].key == "d:dm" and #t[2].rows == 2, "Todesminen: zwei Bosse, ein Ziel")
assert(W.TargetDetail(t[2]) == "Beine +24 % · Waffe neu", W.TargetDetail(t[2]))
assert(W.TargetDetail(t[1]):find("1 G 30 S", 1, true), "Preis summiert")
assert(t[3].label == "Lederverarbeitung – Gilde stellt her", t[3].label)

-- 2) Seite aufbauen mit nachgebauten Fenstern
local frames, events = {}, {}
local hintH -- Hoehe des Hinweises rechts (nil = unbekannt)
local function Obj(kind, parent)
    local o = {kind = kind, parent = parent, shown = true, scripts = {}, points = {}, w = 0, h = 0}
    return setmetatable(o, {__index = function(_, k)
        local m = ({
            SetText = function(s, v) s.text = v end, GetText = function(s) return s.text end,
            Show = function(s) s.shown = true end, Hide = function(s) s.shown = false end,
            SetShown = function(s, v) s.shown = v and true or false end, IsShown = function(s) return s.shown end,
            IsVisible = function(s) return s.shown end,
            SetScript = function(s, n, f) s.scripts[n] = f end, GetScript = function(s, n) return s.scripts[n] end,
            HookScript = function(s, n, f) s.scripts[n] = s.scripts[n] or f end,
            SetSize = function(s, w, h) s.w, s.h = w, h end, SetWidth = function(s, w) s.w = w end,
            SetHeight = function(s, h) s.h = h end, GetHeight = function(s) return s.h end, GetWidth = function(s) return s.w end,
            SetPoint = function(s, ...) s.points[#s.points + 1] = {...} end, ClearAllPoints = function(s) s.points = {} end,
            SetTexture = function(s, v) s.tex = v end, SetDesaturated = function(s, v) s.desat = v end,
            SetAlpha = function(s, a) s.alpha = a end, GetObjectType = function(s) return s.kind end,
            GetParent = function(s) return s.parent end,
            CreateFontString = function(s) return Obj("FontString", s) end,
            CreateTexture = function(s) return Obj("Texture", s) end,
            RegisterEvent = function(s, e) events[e] = s end,
            GetStringHeight = function(s) return s.text == "Mehrere Teile an einem Ort:" and hintH or nil end,
        })[k]
        return m or function() end
    end})
end
CreateFrame = function(kind, _, parent) local f = Obj(kind, parent) frames[#frames + 1] = f return f end
local names = {[1934] = nil}
C_Item = {GetItemNameByID = function(id) return names[id] end, RequestLoadItemDataByID = function() end,
    GetItemIconByID = function(id) return 1000 + id end}
C_Timer = {After = function(_, fn) fn() end}
ONE.Fit = {Line = function(_, fs) fs.oneLine = true return fs end}
assert(loadfile(root .. "/ONE_Leveling/Page.lua"))("ONE_Leveling", lev)
lev.Way = W
local parent = Obj("Frame")
parent.h = 420
local refresh = lev.Page:BuildGear(parent, 726, 401)
-- Plan nachbauen: Schurke 15 mit festen Zeilen (ein echter Plan haengt an Spieldaten)
W.Plan = function()
    local legs = Row("Beine", 1934, 24, dm)
    legs.slot.key, legs.now.item.quality = "legs", 2
    return {
        legs,
        {slot = {key = "head", name = "Kopf"}, next = {item = {id = 7413, quality = 2, req = 20}, sources = {dm}, at = 20}},
        {slot = {key = "trinket", name = "Schmuck"}},
    }
end
W.Context = function() return {level = 15, spec = "Kampf", ranks = {"Kritische Treffer"}} end
refresh()
-- Karten finden (Knoepfe mit .key)
local cards = {}
for _, f in ipairs(frames) do if f.kind == "Button" and rawget(f, "key") then cards[f.key] = f end end
assert(cards.head and cards.legs and cards.trinket and cards.summary and cards.weapon, "Karten fuer alle Plaetze + Ueberblick")
local count = 0 for _ in pairs(cards) do count = count + 1 end
assert(count == 16, "15 Plaetze + Ueberblick: " .. count)
-- Spalten: Kopf links, Haende rechts; Waffen unten
local function X(c) return c.points[1][4] end
local function Y(c) return c.points[1][5] end
assert(X(cards.head) == 0 and X(cards.hands) > 0 and Y(cards.head) == Y(cards.hands), "Kopf links, Haende rechts daneben")
assert(Y(cards.weapon) < Y(cards.wrist) and Y(cards.ranged) < Y(cards.weapon), "Waffen unten")
assert(cards.head.h >= 38 and cards.head.h <= 54 and cards.head.w > 200, "Kartengroesse")
-- Beine: Name wird noch geladen -> kein „#1934“
assert(cards.legs.name.text:find("wird geladen", 1, true) and not cards.legs.name.text:find("#", 1, true), cards.legs.name.text)
assert(cards.legs.badge.text:find("+24 %", 1, true) and cards.legs.accent.shown, "Schild und gruener Streifen")
assert(cards.legs.name.oneLine and cards.legs.src.oneLine, "einzeilig ueber Fit")
-- Kopf: bald
assert(cards.head.badge.text:find("bald ab 20", 1, true) and cards.head.icon.desat, "bald: grau")
-- Schmuck: leer -> Platzsymbol
assert(cards.trinket.icon.tex == "Interface\\PaperDoll\\UI-PaperDoll-Slot-Trinket", tostring(cards.trinket.icon.tex))
-- Ueberblick
assert(cards.summary.name.text:find("1 Plätze jetzt verbessern", 1, true) and cards.summary.src.text:find("1 bald", 1, true), cards.summary.name.text)
-- Name kommt nach: Ereignis zeichnet neu
assert(events.ITEM_DATA_LOAD_RESULT and events.GET_ITEM_INFO_RECEIVED, "beide Lade-Ereignisse")
names[1934] = "Bandana der Defias"
local ev = events.ITEM_DATA_LOAD_RESULT
ev.scripts.OnEvent(ev, "ITEM_DATA_LOAD_RESULT", 1934, true)
assert(cards.legs.name.text:find("Bandana der Defias", 1, true), "Name nachgeladen")
-- Klick auf eine Karte: Way:Get mit Quelle und Gegenstand
local got
W.Get = function(_, s, id) got = {s, id} end
cards.legs.scripts.OnClick(cards.legs)
assert(got and got[1] == dm and got[2] == 1934)
-- rechte Spalte: ein Ziel (Todesminen), Klick = Navi/Anleitung
local target
for _, f in ipairs(frames) do if f.kind == "Button" and rawget(f, "target") then target = f end end
assert(target and target.target.key == "d:dm" and target.title.text == "Todesminen" and target.count.text == "1 Teil", "Ziel Todesminen")
got = nil
target.scripts.OnClick(target)
assert(got and got[1] == dm)
-- Liste beginnt unter dem Hinweis – auch wenn er zwei Zeilen braucht (Spielbild 06.12.: lag darueber)
assert(target.points[1][5] == -46, "erste Zeile unter einzeiligem Hinweis: " .. tostring(target.points[1][5]))
hintH = 26
refresh()
assert(target.points[1][5] == -60, "erste Zeile unter zweizeiligem Hinweis: " .. tostring(target.points[1][5]))
hintH = nil
-- Seite hoeher (angehoben): Karten werden groesser, aber hoechstens 54
parent.h = 600
refresh()
assert(cards.head.h == 54, "hoechstens 54 hoch: " .. cards.head.h)
print("OK test_gearpage_210")
