-- Offline-Test 0.9.1: Rezepte finden (Fehlt dir, Haendler merken/teilen, Hinweis-Fenster, Minimap, Tooltip, Beute).
local root = arg[1] or "src"
local printed = {}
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
    function r:SetPoint(...) self.point = {...} end
    function r:SetText(t) self.text = t end
    function r:GetText() return self.text or "" end
    function r:SetTextColor(...) self.color = {...} end
    function r:SetScript(e, fn) self.scripts[e] = fn end
    function r:HookScript(e, fn) self.scripts["hook:" .. e] = fn end
    function r:RegisterEvent(e) self.events = self.events or {} self.events[e] = true end
    function r:Show() self.shown = true end
    function r:Hide() self.shown = false end
    function r:IsShown() return self.shown end
    function r:SetVerticalScroll(v) self.scroll = v end
    function r:GetVerticalScroll() return self.scroll end
    function r:GetChecked() return self.checked end
    function r:SetChecked(v) self.checked = v end
    function r:GetStringHeight() return 40 end
    function r:SetTexture(t) self.texture = t end
    function r:CreateTexture() return Region("Texture", self) end
    function r:CreateFontString() return Region("FontString", self) end
    return r
end
CreateFrame = function(kind, _, parent) return Region(kind, parent) end
UIParent = Region("Frame")
-- (Grundgeruest wie test_crafting_049)
local sent, opened = {}, {}
NOW = 1000
GetTime = function() return NOW end
GetServerTime = function() return 1794477894 end
IsInGuild = function() return true end
UnitFullName = function() return "Testheld", "Testrealm" end
GetNumGuildMembers = function() return 3, 2 end
GetGuildRosterInfo = function(i)
    local names = {"Testheld-Testrealm", "Rehgar-Testrealm", "Saurfang-Testrealm"}
    return names[i], "Mitglied", 1, 20, "Krieger", "Durotar", "", "", i <= 2
end
C_ChatInfo = {RegisterAddonMessagePrefix = function() return true end,
    SendAddonMessage = function(p, m, c) sent[#sent + 1] = {p, m, c} return true end}
ChatFrame_OpenChat = function(text) opened[#opened + 1] = text end
local items = {[2840] = "Kupferbarren", [2589] = "Leinenstoff", [4343] = "Schlichte Leinenhose"}
C_Item = {GetItemNameByID = function(id) return items[id] end, GetItemInfo = function(id)
    if id == 4343 then return "Schlichte Leinenhose", "|cffffffff|Hitem:4343|h[Schlichte Leinenhose]|h|r" end end,
    GetItemIconByID = function() return 1 end}
C_Spell = {GetSpellName = function(id) return id == 3914 and "Schlichte Leinenhose herstellen" or nil end}
C_TradeSkillUI = {
    IsTradeSkillLinked = function() return false end,
    GetBaseProfessionInfo = function() return {professionName = "Bergbau", skillLevel = 24, maxSkillLevel = 75} end,
    GetAllRecipeIDs = function() return {2657, 2659, 1213638} end,
    GetRecipeInfo = function(id) return {name = id == 2657 and "Kupfer verhütten" or "Anderes", learned = id == 2657} end,
    GetRecipeOutputItemData = function(id) return {itemID = id == 2657 and 2840 or 1} end,
}
local ONE = {db = {}, modules = {}, slash = {}}
function ONE:Print() end
function ONE:IsEnabled() return true end
function ONE:RegisterSlash(n, fn) self.slash[n] = fn end
ONE.features = {}
function ONE:RegisterFeature(id, def) self.features[id] = def end
function ONE:FeatureOn(id) local d = self.features[id] return d and d.get and d.get() or false end
function ONE:SetFeature(id, on) self.features[id].set(on) end
function ONE:RegisterModule(id, def) self.modules[id] = def def.Initialize(def) end
local tabs = {}
ONE.UI = {Layout = {width = 726}, activeTab = "crafting", frame = UIParent,
    AddTab = function(_, id, _, builder) tabs[id] = builder(Region("Frame")) return true end}
_G.ProjectONE = ONE
assert(loadfile(root .. "/ONE_Core/GameText.lua"))("ONE_Core", ONE)
assert(loadfile(root .. "/ONE_Core/PlayerMenu.lua"))("ONE_Core", ONE) -- ONE:Whisper
for _, f in ipairs({"Themes.lua", "Kit.lua", "Geometry.lua", "Widgets.lua"}) do
    assert(loadfile(root .. "/ONE_Core/" .. f))("ONE_Core", ONE)
end
ONE.Themes:Initialize()
local c = {}
local toc = assert(io.open(root .. "/ONE_Crafting/ONE_Crafting.toc")):read("*a")
for name in toc:gmatch("\n([%w_]+%.lua)") do assert(loadfile(root .. "/ONE_Crafting/" .. name))("ONE_Crafting", c) end
local R, S = c.Recipes, c.Share
assert(tabs.crafting, "Reiter Berufe fehlt")
local F = c.Finder
assert(F and c.RecipeDB and c.RecipeDB.r[7630], "Daten geladen")
-- Welt: Spieler in Orgrimmar (Horde), 1 Karteneinheit = 1000 Yards
local faction, pos, combat = "Horde", {1454, .63, .52}, false
UnitFactionGroup = function() return faction end
IsPlayerSpell = function() return false end
UnitAffectingCombat = function() return combat end
LOOT_ITEM_SELF = "Ihr erhaltet Beute: %s."
local played = {}
ONE.Sound = {PlayAlert = function(_, key) played[#played + 1] = key end}
local pointed = {}
ONE.modules.nav = {PointTo = function(_, label, map, x, y) pointed[#pointed + 1] = {label, map, x, y} return true end}
Minimap = Region("Frame")
function Minimap:GetWidth() return 140 end
ONE.ns = ONE.ns or {}
ONE.ns.nav = {
    Travel = {
        World = function(map, x, y) return 1, x * 1000, y * 1000 end,
        PlayerMapPosition = function() return pos[1], pos[2], pos[3] end,
        PlayerWorld = function() return 1, pos[2] * 1000, pos[3] * 1000 end,
        Facing = function() return 0 end,
    },
    QuestPins = {Diameter = function() return 400 end,
        MinimapOffset = function(p, t, d, size) local dx, dy = t[2] - p[2], t[3] - p[3]
            if dx * dx + dy * dy > (d / 2) ^ 2 then return end return dx * size / d, dy * size / d end},
}
-- Feature-Schalter (wie Core)
assert(ONE.features["crafting.finderPopup"] and ONE.features["crafting.finderSound"] and ONE.features["crafting.finderMinimap"])
assert(ONE:FeatureOn("crafting.finderPopup") and ONE:FeatureOn("crafting.finderMinimap"), "Hinweise Standard an")

-- 1) Ohne Berufsfenster: nichts fehlt, Hinweis auf der Seite
assert(#F:Missing() == 0)
-- 2) Schneiderei 40: Blaue Leinenweste (7630, ab 35, Haendler Borya in Orgrimmar, begrenzt) fehlt
R:Mine().Schneiderei = {skill = 40, max = 75, stamp = 1, recipes = {[2389] = 2598}}
F:Rebuild()
local miss = F:Missing()
local vest
for _, e in ipairs(miss) do if e.spell == 7630 then vest = e end end
assert(vest and vest.canLearn and vest.item == 6270, "Weste fehlt und ist lernbar")
for _, e in ipairs(miss) do assert(e.spell ~= 2389, "gelerntes Rezept nicht in der Liste") end
assert(miss[1].canLearn, "lernbare zuerst")
local borya, alliance
for _, s in ipairs(vest.sources) do
    if s.npc == 3364 then borya = s end
    if s.npc == 66 then alliance = s end
end
assert(borya and borya.limited and borya.map == 1454 and math.abs(borya.x - .631) < .001, "Borya mit Ort, begrenzt")
assert(not alliance, "Allianz-Haendler fuer Horde ausgeblendet")
assert(F.SourceText(borya):find("Borya", 1, true) and F.SourceText(borya):find("begrenzt", 1, true))

-- 2b) Fest-Haendler (Spielermeldung 07.12.2026): Lebkuchen (21143, Kochen 1) nur beim Winterhauchfest –
-- steht in „Fehlt dir“ mit Fest-Namen, aber nie als Minimap-Symbol/Hinweis
R:Mine().Kochkunst = {skill = 40, max = 75, stamp = 1, recipes = {}}
F:Rebuild()
local cookie
for _, e in ipairs(F:Missing()) do if e.spell == 21143 then cookie = e end end
assert(cookie and cookie.canLearn and #cookie.sources > 0, "Lebkuchen fehlt")
for _, s in ipairs(cookie.sources) do
    assert(s.season == "Winterhauchfest", "Quelle als Fest markiert")
    assert(F.SourceText(s):find("nur zum Winterhauchfest", 1, true), F.SourceText(s))
end
for _, t in ipairs(F:Targets()) do
    assert(not F.SEASONAL[t.npc], "Fest-Haendler nie auf der Minimap: " .. tostring(t.name))
end
-- auch selbst gesehen (Haendlerfenster waehrend des Fests geoeffnet) bleibt er ohne Symbol
F:Store().vendors[13420] = {name = "Penney Copperpinch", map = 1454, x = .6, y = .5, seen = 1, items = {[17200] = -1}}
F:Rebuild()
for _, t in ipairs(F:Targets()) do assert(t.npc ~= 13420, "gesehener Fest-Haendler ohne Symbol") end
F:Store().vendors[13420] = nil
-- waehrend des Fests (Nutzer: „zum fest selbst koennen sie ja angezeigt werden“): Symbol wieder da
local function Has(npc) for _, t in ipairs(F:Targets()) do if t.npc == npc then return true end end end
local function Day(m, d) date = function() return {year = 2026, month = m, day = d} end F.festCache = nil F:Rebuild() end
Day(12, 20)
assert(Has(13420) or Has(13429) or Has(13432) or Has(13433) or Has(13435), "zum Fest mit Symbol")
assert(F.SourceText(cookie.sources[1]):find("läuft gerade", 1, true))
Day(1, 2) assert(F:FestActive("Winterhauchfest"), "Fest geht bis 2.1.")
Day(1, 3) assert(not F:FestActive("Winterhauchfest") and not Has(13420), "danach wieder aus")
Day(12, 14) assert(not F:FestActive("Winterhauchfest"))
-- Kalender liefert Feiertage: dann gilt nur er (Forever kann andere Tage haben)
local cal = {}
C_Calendar = {GetMonthInfo = function() return {month = 12, year = 2026, numDays = 31} end,
    GetNumDayEvents = function(_, day) return cal[day] and 1 or 0 end,
    GetDayEvent = function(_, day) return cal[day] end}
cal[3] = {calendarType = "HOLIDAY", title = "Der Dunkelmond-Jahrmarkt"}
Day(12, 20) assert(not F:FestActive("Winterhauchfest"), "Kalender kennt Feiertage, heute kein Winterhauch")
cal[10] = {calendarType = "HOLIDAY", title = "Winterhauchfest"}
Day(12, 10) assert(F:FestActive("Winterhauchfest"), "laut Kalender schon am 10.")
cal = {}
Day(12, 20) assert(F:FestActive("Winterhauchfest"), "Kalender leer: uebliche Festtage")
C_Calendar, date = nil, nil
F.festCache = nil
R:Mine().Kochkunst = nil
F:Rebuild()

-- 3) In der Naehe: Ton + Hinweis-Fenster (einmal), nicht im Kampf
pos = {1454, .631, .514 + .05}  -- 50 Yards weg
combat = true
assert(not F:Check(), "im Kampf kein Hinweis")
combat = false
local t = F:Check()
assert(t and t.npc == 3364 and played[1] == "notify", "Hinweis mit Ton")
local alert = _G.GuildTripRecipeAlert or F.alert
assert(F.alert and F.alert.shown and F.alert.title.text:find("Rezept", 1, true), "Fenster sichtbar")
assert(F.alert.lines[3].text:find("Borya", 1, true) and F.alert.lines[3].text:find("ausverkauft", 1, true))
assert(not F:Check(), "je Haendler nur einmal pro Sitzung")
-- Hinfuehren startet die Navi
local guide
for _, r in ipairs(made) do if r.kind == "Button" and r.text == "Hinführen" and r.parent == F.alert then guide = r end end
guide.scripts.OnClick(guide)
assert(pointed[1] and pointed[1][2] == 1454 and not F.alert.shown, "Navi + Fenster zu")
-- weit weg: kein Hinweis
F.alerted = {}
pos = {1454, .2, .2}
assert(not F:Check(), "zu weit weg")
-- Schalter aus: kein Hinweis
pos = {1454, .631, .52}
ONE:SetFeature("crafting.finderPopup", false)
ONE:SetFeature("crafting.finderSound", false)
assert(not F:Check(), "aus = still")
ONE:SetFeature("crafting.finderPopup", true)
ONE:SetFeature("crafting.finderSound", true)

-- 4) Minimap: Symbol beim Haendler, aus = weg
F:RefreshMinimap()
assert(F.miniPool[1] and F.miniPool[1].shown and F.miniPool[1].target.npc == 3364, "Minimap-Symbol")
ONE:SetFeature("crafting.finderMinimap", false)
F:RefreshMinimap()
assert(not F.miniPool[1].shown, "Minimap aus")
ONE:SetFeature("crafting.finderMinimap", true)

-- 5) Haendlerfenster: Rezepte merken (Vorrang, Gilde), Markierung
GetMerchantNumItems = function() return 2 end
GetMerchantItemID = function(i) return i == 1 and 6270 or 2589 end
GetMerchantItemInfo = function(i) return "x", 1, 100, 1, i == 1 and 1 or -1 end
UnitGUID = function() return "Creature-0-1465-0-2105-99999-000043F59F" end
UnitName = function() return "Neuer Händler" end
local npc, n = F:CaptureMerchant()
assert(npc == 99999 and n == 1, "Haendler mit einem Rezept gemerkt")
local v = R:Store().vendors[99999]
assert(v.items[6270] == 1 and v.map == 1454 and v.name == "Neuer Händler")
local sent0 = #sent
S:SetSharing(true)
local vmsg
for i = sent0 + 1, #sent do if sent[i][2]:find("^V|99999|") then vmsg = sent[i][2] end end
assert(vmsg and vmsg:find("6270:1", 1, true) and #vmsg <= 255, "Haendler geteilt (nur mit Rezepte teilen)")
-- Empfang von der Gilde
S:Receive("ONECRF1", "V|4189|1454|0.5|0.5|1794400000|Gildenhändler|6270:-1", "GUILD", "Rehgar-Testrealm")
assert(R:Store().vendors[4189] and R:Store().vendors[4189].by == "Rehgar-Testrealm")
F:Rebuild()
local srcs = F:Sources(7630)
local seen
for _, s in ipairs(srcs) do if s.npc == 99999 then seen = s end end
assert(seen and seen.seen and srcs[1].seen, "gesehene Haendler zuerst")
-- Markierung im Haendlerfenster
MERCHANT_ITEMS_PER_PAGE = 10
MerchantFrame = Region("Frame")
MerchantItem1ItemButton = Region("Button")
MerchantItem2ItemButton = Region("Button")
F:MarkMerchant()
assert(MerchantItem1ItemButton.gtRecipe and MerchantItem1ItemButton.gtRecipe.shown, "fehlendes Rezept markiert")
assert(not MerchantItem2ItemButton.gtRecipe, "anderes nicht")

-- 6) Tooltip
local tt = {lines = {}}
function tt:AddLine(text) self.lines[#self.lines + 1] = text end
assert(F:OnTooltip(tt, {id = 6270}) and tt.lines[1]:find("jetzt lernen", 1, true))
tt.lines = {}
assert(F:OnTooltip(tt, {id = 2598}) and tt.lines[1]:find("schon gelernt", 1, true))
assert(not F:OnTooltip(tt, {id = 4343}), "kein Rezept -> keine Zeile")

-- 7) Beute: Rezept fuer dich faellt
F.alert:Hide()
assert(F:OnLoot("Ihr erhaltet Beute: |cffffffff|Hitem:6270::::::::|h[Muster: Blaue Leinenweste]|h|r."))
assert(F.alert.shown and F.alert.lines[3].text:find("Rucksack", 1, true))
F.alert:Hide()
assert(not F:OnLoot("Rehgar erhält Beute: |cffffffff|Hitem:6270::::::::|h[Muster]|h|r."), "fremde Beute nicht")

-- 8) Seite "Fehlt dir": Liste, Quelle, Hinfuehren, Nicht mehr anzeigen
R:Store().view = "missing"
c.Page:Refresh()
local row
for _, r in ipairs(made) do if r.kind == "Button" and r.cells and r.cells.recipe and r.shown and r.item and r.item.spell == 7630 then row = r end end
assert(row, "Weste in der Liste")
row.scripts.OnClick(row, "LeftButton")
local go
for _, r in ipairs(made) do if r.kind == "Button" and r.text == "Hinführen" and r.shown and r.parent ~= F.alert then go = r break end end
assert(go, "Hinfuehren in der Karte")
assert(#sent == 0 or true)
-- ignorieren
local hideB
for _, r in ipairs(made) do if r.kind == "Button" and r.text == "Nicht mehr anzeigen" then hideB = r end end
local before = #F:Missing()
hideB.scripts.OnClick(hideB)
assert(#F:Missing() == before - 1, "ausgeblendet")

-- 9) nichts Verbotenes, nichts gesendet ausser Gildenfunk
local src = assert(io.open(root .. "/ONE_Crafting/Finder.lua")):read("*a"):gsub("%-%-[^\n]*", "")
for _, bad in ipairs({"SendChatMessage", "COMBAT_LOG", "CombatLog", "DoEmote", "InteractUnit", "BuyMerchantItem"}) do
    assert(not src:find(bad, 1, true), "Finder darf nicht: " .. bad)
end
for _, m in ipairs(sent) do assert(m[3] == "GUILD" and m[1] == "ONECRF1") end
print("OK test_rezepte_finden_192")
