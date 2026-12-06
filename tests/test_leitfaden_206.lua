-- Offline-Test 06.12.2026: Leitfaden „Was Guild Trip kann“ (ONE_Core/Leitfaden.lua) – Inhalte auf Englisch,
-- Suche, „Zeig's mir“ springt in Reiter / Optionen / Suche / Befehle, Fenster mit Zahnrad + Rechtsklick,
-- Zugaenge (/trip leitfaden, Minimap-Menue, Optionen-Knopf).
local root = arg[1] or "src"
GetLocale = function() return "deDE" end

local Methods = {}
local function Obj(kind)
    return setmetatable({kind = kind, scripts = {}, shown = true}, {__index = function(_, k)
        return Methods[k] or (type(k) == "string" and k:match("^%u") and function() end) or nil
    end})
end
function Methods.SetScript(s, k, fn) s.scripts[k] = fn end
Methods.HookScript = Methods.SetScript
function Methods.Show(s) s.shown = true end
function Methods.Hide(s) s.shown = false end
function Methods.IsShown(s) return s.shown end
function Methods.SetText(s, t) s.text = t end
function Methods.GetText(s) return s.text end
function Methods.SetHeight(s, h) s.h = h end
function Methods.GetStringHeight(s) return 14 end
function Methods.CreateTexture() return Obj("tex") end
function Methods.CreateFontString() return Obj("fs") end
CreateFrame = function(kind, name) local f = Obj(kind) if name then _G[name] = f end return f end
UIParent = Obj("Frame")
UISpecialFrames = {}

local ONE = {db = {}, modules = {}, slashCommands = {}}
_G.ProjectONE = ONE
assert(loadfile(root .. "/ONE_Core/Locale.lua"))("ONE_Core", ONE)
assert(loadfile(root .. "/ONE_Core/Locale_enUS.lua"))("ONE_Core", ONE)
function ONE:RegisterSlash(name, fn, help) self.slashCommands[name] = {handler = fn, help = help} return true end
local ran, ranRest = {}, {}
function ONE:RunSlash(name, rest) if not self.slashCommands[name] then return false end ran[#ran + 1] = name ranRest[#ranRest + 1] = rest return true end
local attached
ONE.WindowLook = {Attach = function(_, owner, gear, opts) attached = {owner = owner, opts = opts} return attached end,
    ApplyBg = function() end, Color = function() return 1, 1, 1 end, Toggle = function() end}
local buttons = {}
ONE.Widgets = {CloseButton = function() return Obj("Button") end,
    Button = function(_, parent, text, w) local b = Obj("Button") b.label = text buttons[#buttons + 1] = b return b end}
-- Haupt-UI-Attrappe
local nav, opened, settings = {}, {}, {}
ONE.UI = {tabs = {home = {}, calendar = {}, guild = {}, nav = {}, leveling = {}, dungeons = {}, crafting = {}},
    aliases = {groups = {}, trips = {}, ["nav-trainers"] = {}}, categories = {general = {}, look = {}, sharing = {}, nav = {}, leveling = {}},
    frame = Obj("Frame")}
ONE.UI.frame.shown = false
function ONE.UI:Navigate(id) nav[#nav + 1] = id return true end
function ONE.UI:Show() self.frame.shown = true end
function ONE.UI:OpenOptions(cat) opened[#opened + 1] = cat or "-" return true end
function ONE.UI:AddSetting(o) settings[#settings + 1] = o end
function ONE.UI:Refresh() end
ONE.BugReport = {Slash = function() ONE.bugOpened = true end}

assert(loadfile(root .. "/ONE_Core/Leitfaden.lua"))("ONE_Core", ONE)
local L = assert(ONE.Leitfaden)

-- 1) Inhalt: genug Kapitel, jeder Text hat Englisch (auch die Suchwoerter der Optionen-Suche)
assert(#L.CHAPTERS >= 10, "Kapitel je Bereich")
local items, missing = 0, {}
local function Need(t) if not ONE.EN[t] then missing[#missing + 1] = t end end
for _, ch in ipairs(L.CHAPTERS) do
    Need(ch.title)
    for _, it in ipairs(ch.items) do
        items = items + 1
        Need(it[1])
        if it[2] and it[2].search then Need(it[2].search) end
    end
end
local src = assert(io.open(root .. "/ONE_Core/Leitfaden.lua")):read("*a"):gsub("%-%-[^\n]*", "")
for t in src:gmatch('T%("([^"]+)"[,)]') do Need(t) end
for _, k in ipairs({"label", "tooltip"}) do for t in src:gmatch(k .. ' = "([^"]+)"') do Need(t) end end
Need(L.LOOK.title)
assert(items >= 30, "rund 30 Eintraege, sind " .. items)
assert(#missing == 0, "ohne Englisch:\n" .. table.concat(missing, "\n"))

-- 2) Modell: alles, Suche deutsch und englisch, Kapiteltitel trifft ganzes Kapitel, nichts gefunden
local all = L:Model("")
assert(#all == #L.CHAPTERS)
local hits = L:Model("randleiste")
local n = 0
for _, ch in ipairs(hits) do n = n + #ch.items end
assert(n >= 2, "Fertigkeiten + Chat als Randleiste")
ONE.db.language = "en"
local en = L:Model("side bar")
assert(#en >= 1 and en[1].items[1].text:find("side bar", 1, true), "Suche auf Englisch")
assert(L:Model("Zeitleiste")[1], "deutsches Wort findet auch bei englischer Anzeige")
ONE.db.language = nil
local dgc
for _, ch in ipairs(L:Model("dungeons")) do if ch.title == "Dungeons" then dgc = ch end end
assert(dgc and #dgc.items == 3, "Kapiteltitel zeigt das ganze Kapitel")
assert(#L:Model("xyzgibtsnicht") == 0)

-- 3) Springen
assert(L.Available({tab = "home"}) and L.Available({tab = "groups"}) and not L.Available({tab = "classes"}), "fehlendes Modul: kein Knopf")
assert(L.Go({tab = "nav-trainers"}) and nav[#nav] == "nav-trainers" and ONE.UI.frame.shown, "Hauptfenster auf + Reiter")
assert(L.Go({opt = "leveling"}) and opened[#opened] == "leveling")
assert(L.Go({opt = "chat"}) and opened[#opened] == "general", "unbekannter Bereich -> Allgemein")
ONE.UI.optionsSearchBox = Obj("EditBox")
assert(L.Go({search = "Auktionshaus"}) and ONE.UI.optionsSearch == "Auktionshaus" and ONE.UI.optionsSearchBox.text == "Auktionshaus")
assert(not L.Available({slash = "reise"}), "ohne Befehl kein Knopf")
ONE.slashCommands.reise = {handler = function() end}
assert(L.Go({slash = "reise"}) and ran[#ran] == "reise")
assert(L.Go({bug = true}) and ONE.bugOpened)
-- Fertigkeiten: „zeigen“ (nur oeffnen, nie zuklappen)
local skillGo
for _, ch in ipairs(L.CHAPTERS) do for _, it in ipairs(ch.items) do if it[2] and it[2].slash == "skills" then skillGo = it[2] end end end
ONE.slashCommands.skills = {handler = function() end}
assert(skillGo and skillGo.rest == "zeigen" and L.Go(skillGo) and ranRest[#ranRest] == "zeigen")
assert(not L.Go(nil) and not L.Available({}))

-- 4) Fenster: Kapitel, Knoepfe nur mit Ziel, ESC, Zahnrad + Rechtsklick, Suche filtert
local f = L:Open()
assert(f and f.shown and _G.GuildTripLeitfaden == f)
local inSpecial = false
for _, name in ipairs(UISpecialFrames) do if name == "GuildTripLeitfaden" then inSpecial = true end end
assert(inSpecial, "ESC schliesst")
assert(attached and attached.owner == f and attached.opts.def == L.LOOK and attached.opts.frameClick)
local shownHeads, shownBtns = 0, 0
for _, h in ipairs(f.pool.head) do if h.shown then shownHeads = shownHeads + 1 end end
for _, b in ipairs(f.pool.btn) do if b.shown then shownBtns = shownBtns + 1 end end
assert(shownHeads == #L:Model(""), "jedes Kapitel mit Ueberschrift")
local can = 0
for _, ch in ipairs(L:Model("")) do for _, it in ipairs(ch.items) do if it.can then can = can + 1 end end end
assert(shownBtns == can and can > 10, "„Zeig's mir“ nur, wo es ein Ziel gibt")
local lowered, raised = false, false
f.Lower = function() lowered = true end
ONE.UI.frame.Raise = function() raised = true end
f.pool.btn[1].scripts.OnClick()
assert(nav[#nav] == "home", "erster Knopf: Startseite")
assert(lowered and raised, "Ziel nach vorn, Leitfaden dahinter")
f.search.text = "dungeon"
f.search.scripts.OnTextChanged(f.search)
local visible = 0
for _, h in ipairs(f.pool.head) do if h.shown then visible = visible + 1 end end
assert(visible >= 1 and visible < shownHeads, "Suche filtert")
L:Toggle()
assert(not f.shown)

-- 5) Zugaenge
L:Initialize()
assert(ONE.slashCommands.leitfaden and ONE.slashCommands.guide)
ONE.slashCommands.leitfaden.handler("")
assert(f.shown, "/trip leitfaden oeffnet")
assert(#settings == 1 and settings[1].category == "general" and settings[1].kind == "button" and settings[1].onClick)
local mm = assert(io.open(root .. "/ONE_Core/MinimapButton.lua")):read("*a")
assert(mm:find('{T("Leitfaden"),function()', 1, true) and mm:find("ONE.Leitfaden:Toggle()", 1, true))
local toc = assert(io.open(root .. "/ONE_Core/ONE_Core.toc")):read("*a")
assert(toc:find("\nLeitfaden.lua", 1, true))
local core = assert(io.open(root .. "/ONE_Core/Core.lua")):read("*a")
assert(core:find("self.Leitfaden:Initialize()", 1, true))
print("OK test_leitfaden_206")
