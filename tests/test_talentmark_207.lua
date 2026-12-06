-- Offline-Test 06.12.2026: Markierung „als Naechstes“ im Talentfenster von WoW (ONE_Classes/Talents.lua) –
-- Fenster finden (bekannter Pfad oder Suche), Rahmen am richtigen Knopf, Tooltip-Zeile, aus bei 0 Punkten / Schalter /
-- geschlossenem Fenster, Option + Englisch + Probe.
local root = arg[1] or "src"

local Methods = {}
local function Obj(kind)
    return setmetatable({kind = kind, scripts = {}, hooks = {}, shown = true}, {__index = function(_, k)
        return Methods[k] or (type(k) == "string" and k:match("^%u") and not k:find("^GetTalent") and function() end) or nil
    end})
end
function Methods.SetScript(s, k, fn) s.scripts[k] = fn end
function Methods.HookScript(s, k, fn) s.hooks[k] = fn end
function Methods.Show(s) s.shown = true end
function Methods.Hide(s) s.shown = false end
function Methods.IsShown(s) return s.shown end
function Methods.IsVisible(s) return s.shown and (not s.parent or s.parent:IsVisible()) end
function Methods.SetParent(s, p) s.parent = p end
function Methods.GetParent(s) return s.parent end
function Methods.GetFrameLevel(s) return s.level or 5 end
function Methods.SetFrameLevel(s, l) s.level = l end
function Methods.CreateTexture() return Obj("tex") end
function Methods.GetObjectType(s) return s.kind end
function Methods.RegisterEvent(s, e) s.events = s.events or {} s.events[e] = true end
CreateFrame = function(kind, _, parent) local f = Obj(kind) f.parent = parent return f end
local now = 100
GetTime = function() return now end

local ONE = {db = {}, features = {}}
_G.ProjectONE = ONE
function ONE:FeatureOn(id) return not (self.db.features and self.db.features[id] == false) end
function ONE:Print() end
local c = {Player = {Path = function(path)
    local v = _G
    for part in path:gmatch("[^%.]+") do if type(v) ~= "table" then return nil end v = v[part] end
    return v
end, Invalidate = function() end}}
assert(loadfile(root .. "/ONE_Classes/Talents.lua"))("ONE_Classes", c)
local Tal = assert(c.Talents)
-- Plan-Attrappe: Gnadenstoss Rang 3 als Naechstes
local free = 1
function Tal:Next()
    return {free = free}, {14162, 3}, {name = "Gnadenstoß", node = 105708, ranks = 2, max = 3, canBuy = true}
end

-- 1) Fenster finden: bekannter Pfad
local buttons = {}
local function TalentUI()
    local ui = Obj("Frame")
    function ui:GetTalentButtonByNodeID(id) buttons[id] = buttons[id] or Obj("Button") buttons[id].parent = self return buttons[id] end
    return ui
end
assert(Tal.FindTalentUI() == nil, "ohne Fenster: nichts")
-- Bauvorlage zaehlt nicht (Spieltest 06.12.: Suche fand „TalentFrameBaseMixin“)
TalentFrameBaseMixin = {GetTalentButtonByNodeID = function() error("nodeIDToButton") end}
Tal.searchedAt = nil
assert(#Tal.FindTalentUIs() == 0, "Mixin ist kein Fenster")
-- bekannter Pfad
PlayerSpellsFrame = Obj("Frame")
PlayerSpellsFrame.TalentsFrame = TalentUI()
assert(Tal.FindTalentUI() == PlayerSpellsFrame.TalentsFrame and Tal.uiPath == "PlayerSpellsFrame.TalentsFrame")
-- Forever: Fenster ohne „Talent“-Namen ueber EnumerateFrames; dazu ein Berufe-Baum ohne diesen Knoten
PlayerSpellsFrame, Tal.uis, Tal.searchedAt, Tal.uiPath = nil, nil, nil, nil
local prof = Obj("Frame")
function prof:GetTalentButtonByNodeID() return nil end
local win = Obj("Frame")
local ui = TalentUI()
ui.parent = win
local all = {Obj("Frame"), prof, ui}
EnumerateFrames = function(f)
    if not f then return all[1] end
    for i, v in ipairs(all) do if v == f then return all[i + 1] end end
end
local found, foundBtn = Tal.FindTalentUI(105708)
assert(found == ui and foundBtn == buttons[105708], "sichtbarer Baum mit dem Knoten, nicht der Berufe-Baum")
assert(#Tal.FindTalentUIs() == 2, "beide Baeume gemerkt")

-- 2) Markieren: Rahmen am Knopf des naechsten Talents, ueber dem Knopf, pulsiert
local btn = Tal:Mark()
assert(btn == buttons[105708], "Knopf zum Knoten")
local m = Tal.mark
assert(m.shown and m.parent == btn and m.level > btn:GetFrameLevel() and #m.edges == 4, "Rahmen sichtbar am Knopf")
assert(m.scripts.OnUpdate, "pulsiert")
assert(ui.hooks.OnShow, "beim Oeffnen neu markieren")
-- Tooltip-Zeile nur am markierten Knopf
local lines = {}
GameTooltip = Obj("Frame")
function GameTooltip:AddLine(t) lines[#lines + 1] = t end
btn.hooks.OnEnter(btn)
assert(lines[1] == "Guild Trip: als Nächstes (Rang 3/3)", tostring(lines[1]))
local other = Obj("Button")
Tal:HookTooltip(other)
other.hooks.OnEnter(other)
assert(#lines == 1, "anderer Knopf: keine Zeile")

-- 3) aus: kein freier Punkt, Schalter aus, Fenster zu
free = 0
Tal:Mark()
assert(not m.shown and Tal.markButton == nil, "kein freier Punkt: keine Markierung")
free = 1
Tal:Mark()
assert(m.shown)
ONE.db.features = {["classes.talentMark"] = false}
Tal:Mark()
assert(not m.shown, "Schalter aus")
ONE.db.features = nil
win.shown = false
Tal:Mark()
assert(not m.shown, "Fenster zu")
win.shown = true
-- Knopf nicht gefunden (anderer Baum / Sekundaer): kein Fehler, keine Markierung
function ui:GetTalentButtonByNodeID() return nil end
assert(Tal:Mark() == nil and not m.shown)
-- 3b) Spieltest 06.12. „hier leuchtet nichts blau“: Knopf entsteht erst NACH dem Oeffnen -> Waechter markiert spaeter
local late
function ui:GetTalentButtonByNodeID() return late end
assert(Tal:Mark() == nil and not m.shown, "noch kein Knopf")
local w = assert(Tal.watch, "Waechter laeuft, sobald ein Talentfenster bekannt ist")
late = Obj("Button")
late.parent = ui
w.scripts.OnUpdate(w, .2)
assert(not m.shown, "nicht bei jedem Bild, nur alle 0,5 s")
w.scripts.OnUpdate(w, .4)
assert(m.shown and m.parent == late and Tal.markButton == late, "Knopf da: markiert")
-- Knopf wird beim Neuaufbau ausgetauscht: Rahmen wandert mit
local again = Obj("Button")
again.parent = ui
late = again
w.scripts.OnUpdate(w, .6)
assert(m.parent == again, "neuer Knopf")
win.shown = false
w.scripts.OnUpdate(w, .6)
assert(not m.shown, "Fenster zu: Rahmen weg")
win.shown = true

-- 3b) Beobachter bei offenem Fenster: sucht alle 0,5 s, solange kein Rahmen sitzt; sitzt er, nur alle 2 s
-- neu rechnen (Durchsicht 07.12.2026)
function ui:GetTalentButtonByNodeID(id) buttons[id] = buttons[id] or Obj("Button") buttons[id].parent = self return buttons[id] end
local calls, realNext = 0, Tal.Next
function Tal:Next() calls = calls + 1 return realNext(self) end
Tal.fullAt = nil
Tal:Mark()
local tick = assert(Tal.watch and Tal.watch.scripts.OnUpdate, "Beobachter laeuft")
assert(Tal.mark.shown)
calls = 0
now = now + .6 tick(Tal.watch, .6)
assert(calls == 1, "erste Runde rechnet")
now = now + .6 tick(Tal.watch, .6)
assert(calls == 1, "Rahmen sitzt: nicht alle 0,5 s neu")
now = now + 2 tick(Tal.watch, .6)
assert(calls == 2, "nach 2 s wieder")
Tal:HideMark()
now = now + .6 tick(Tal.watch, .6)
assert(calls == 3, "ohne Rahmen sofort weitersuchen")
-- Knopf wird beim Neuaufbau fuer einen anderen Knoten wiederverwendet: sofort neu, nicht erst nach 2 s
local reused = Tal.markButton
buttons[105708] = Obj("Button") buttons[105708].parent = ui
now = now + .6 tick(Tal.watch, .6)
assert(calls == 4 and Tal.markButton == buttons[105708] and Tal.markButton ~= reused, "Knopf getauscht: sofort neu")
Tal.Next = realNext
function ui:GetTalentButtonByNodeID() return late end

-- 4) Ereignisse, Option, Englisch, Probe
-- Oeffnen per Taste/Menue: gemerkt war nur ein unsichtbarer Baum -> neu suchen, dann markieren
local hooked = {}
hooksecurefunc = function(name, fn) hooked[name] = fn end
ToggleTalentFrame = function() end
Tal:Initialize()
assert(type(hooked.ToggleTalentFrame) == "function", "Taste N wird beobachtet")
prof.shown = false
Tal.uis, Tal.searchedAt = {prof}, nil
hooked.ToggleTalentFrame()
assert(#Tal.uis == 2 and m.shown and m.parent == again, "neu gesucht und markiert")
assert(Tal.frame.events.ADDON_LOADED and Tal.frame.events.TRAIT_NODE_CHANGED)
local init = assert(io.open(root .. "/ONE_Classes/Init.lua")):read("*a")
assert(init:find('"classes.talentMark"', 1, true) and init:find("Nächsten Punkt im WoW-Talentfenster markieren", 1, true))
local enCore = assert(io.open(root .. "/ONE_Core/Locale_enUS.lua")):read("*a")
assert(enCore:find('EN["Nächsten Punkt im WoW-Talentfenster markieren"]', 1, true))
local enCl = assert(io.open(root .. "/ONE_Classes/Locale_enUS.lua")):read("*a")
assert(enCl:find('EN["Guild Trip: als Nächstes (Rang %d/%d)"]', 1, true))
local dev = assert(io.open(root .. "/ONE_Dev/KampfCheck.lua")):read("*a")
assert(dev:find('RegisterSlash("talentfenster"', 1, true))
print("OK test_talentmark_207")
