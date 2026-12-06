-- Offline-Test: Hinweise im Belohnungsfenster (Wunsch 28.11.2026)
local root = arg[1] or "src"
local ONE = {db = {}}
_G.ProjectONE = ONE
local c = {}
assert(loadfile(root .. "/ONE_Classes/Data.lua"))("ONE_Classes", c)
assert(loadfile(root .. "/ONE_Classes/DataClasses.lua"))("ONE_Classes", c)
assert(loadfile(root .. "/ONE_Classes/Gear.lua"))("ONE_Classes", c)
assert(loadfile(root .. "/ONE_Classes/Trainer.lua"))("ONE_Classes", c)
assert(loadfile(root .. "/ONE_Classes/QuestReward.lua"))("ONE_Classes", c)
local QR = c.QuestReward
local items = {
    ["item:1"] = {ITEM_MOD_INTELLECT_SHORT = 3},                         -- angelegt
    ["item:2"] = {ITEM_MOD_STAMINA_SHORT = 4},                           -- schlechter fuer Schatten
    ["item:3"] = {ITEM_MOD_INTELLECT_SHORT = 4, ITEM_MOD_SPIRIT_SHORT = 3}, -- besser
    ["item:4"] = {ITEM_MOD_STRENGTH_SHORT = 5},                          -- Platte
}
local info = {[1] = {"INVTYPE_WRIST", 4, 1}, [2] = {"INVTYPE_WRIST", 4, 1}, [3] = {"INVTYPE_WRIST", 4, 1}, [4] = {"INVTYPE_WRIST", 4, 4}}
local price = {[2] = 50, [3] = 30, [4] = 1500}
GetItemStats = function(link) return items[link:match("item:%d+")] end
GetItemInfoInstant = function(id) id = tonumber(tostring(id):match("%d+")) local i = info[id] return id, "", "", i[1], 0, i[2], i[3] end
GetItemInfo = function(link) local id = tonumber(link:match("%d+")) return "Teil" .. id, link, 2, 10, 1, "", "", 1, "", "", price[id] or 0 end
GetCoinTextureString = nil
local worn = {[9] = "item:1"}
GetInventoryItemLink = function(_, slot) return worn[slot] end
local def = c.Data.classes.PRIEST
local p = {classFile = "PRIEST", spec = 3}
local build = c.Data:Build(def, 3, "solo")
local choices = {{link = "item:2", name = "Ausdauerteil"}, {link = "item:3", name = "Geistteil"}, {link = "item:4", name = "Platte", count = 2}}
local ev = QR.Evaluate(choices, p, def, build)
assert(ev.best == 2, "das bessere Teil wird empfohlen")
assert(ev.gold == 3 and ev.list[3].sell == 3000, "Platte x2 bringt am meisten Gold")
assert(QR.Tag(ev.list[2], true, false):find("Nimm das", 1, true))
assert(QR.Tag(ev.list[1], false, false):find("Schlechter", 1, true) and QR.Tag(ev.list[1]):find("50c", 1, true))
assert(QR.Tag(ev.list[3], false, true):find("Nicht nutzbar", 1, true))
local s = QR.Summary(ev)
assert(s:find("Nimm Geistteil – besser für dich", 1, true) and s:find(": +3 Willenskraft (dein wichtigster Wert)", 1, true), s)
assert(s:find("Am meisten Gold: Platte (30s 0c)", 1, true), s)
-- nichts besser: Gold-Empfehlung
worn = {[9] = "item:3"}
ev = QR.Evaluate({{link = "item:2", name = "A"}, {link = "item:4", name = "B"}}, p, def, build)
assert(not ev.best and ev.gold == 2)
assert(QR.Summary(ev):find("Nichts davon ist besser für dich – B bringt beim Händler am meisten", 1, true))
-- Anzeige: Fenster-Attrappe, Name kommt nach Restore an seinen Platz zurueck, Quest wird nie gewaehlt
local function FS()
    local o = {pts = {}, text = "", shown = true}
    function o:SetText(t) self.text = t end
    function o:GetText() return self.text end
    function o:ClearAllPoints() self.pts = {} end
    function o:SetPoint(...) self.pts[#self.pts + 1] = {...} end
    function o:GetNumPoints() return #self.pts end
    function o:GetPoint(k) return unpack(self.pts[k]) end
    function o:SetMaxLines(n) self.lines = n end
    function o:GetMaxLines() return self.lines or 2 end
    function o:GetStringHeight() local _, n = self.text:gsub("\n", "") return 12 * (n + 1) end
    function o:SetJustifyH() end
    function o:SetShown(v) self.shown = v end
    function o:Show() self.shown = true end
    function o:Hide() self.shown = false end
    function o:SetSize() end
    function o:SetTexture() end
    function o:GetParent() return self.parent end
    return o
end
local buttons = {}
for i = 1, 3 do
    local b = FS()
    b.Name = FS()
    b.Name:SetPoint("LEFT", "NameFrame", "LEFT", 15, 0)
    -- Blizzard: Namensfeld so hoch wie der Knopf, mittig ausgerichtet
    b.Name.jv, b.Name.h = "MIDDLE", 38
    function b.Name:GetJustifyV() return self.jv end
    function b.Name:SetJustifyV(v) self.jv = v end
    function b.Name:GetHeight() return self.h end
    function b.Name:SetHeight(h) self.h = h end
    function b.Name:GetFont() return "Fonts\\FRIZQT__.TTF", 12 end
    b.Icon = FS()
    function b:CreateFontString() return FS() end
    function b:CreateTexture() return FS() end
    buttons[i] = b
end
local rf = FS()
rf.h = 100
function rf:GetHeight() return self.h end
function rf:SetHeight(h) self.h = h end
rf.ItemChooseText = FS()
rf.ItemChooseText:SetText("Wählt eine Belohnung:")
QuestInfoRewardsFrame = rf
QuestInfoFrame = {rewardsFrame = rf}
QuestInfo_GetRewardButton = function(_, i) return buttons[i] end
worn = {[9] = "item:1"}
GetNumQuestChoices = function() return 3 end
GetQuestItemInfo = function(_, i) return choices[i].name, nil, choices[i].count end
GetQuestItemLink = function(_, i) return choices[i].link end
local chose = false
GetQuestReward = function() chose = true end
c.Player = {Read = function() return p end}
QR.touched = {}
QR.open = true
local ct = rf.ItemChooseText
ct.h = 12
function ct:GetHeight() return self.h end
function ct:SetHeight(h) self.h = h end
function ct:GetBottom() return 500 - self.h end
buttons[1].pts = {{"TOPLEFT", rf, "TOPLEFT", 0, -30}}
buttons[2].pts = {{"LEFT", buttons[1], "RIGHT", 2, 0}}
buttons[3].pts = {{"TOPLEFT", buttons[1], "BOTTOMLEFT", 0, -2}}
buttons[1].GetTop = function(self) return 500 - 30 + (self.pts[1][5] + 30) end
for i = 1, 3 do
    buttons[i].GetWidth = function() return 140 end
    buttons[i].CreateFontString = function()
        local fs = FS()
        function fs:GetStringWidth() return #self.text * 6 end
        function fs:SetTextColor(r) self.color = r end
        function fs:SetShadowColor() end
        return fs
    end
end
QR:Apply()
-- im Pergament: Satz unter "Waehlt eine Belohnung", dunkles Gruen statt Hellgruen
assert(ct.text:find("Nimm Geistteil", 1, true) and ct.text:find("1f6b1f", 1, true) and not ct.text:find("40ff40", 1, true), ct.text)
assert(ct.h == 36 and rf.h > 124, "Textfeld und Rahmen wachsen: " .. ct.h .. "/" .. rf.h)
assert(buttons[1].pts[1][5] < -30 and 500 - 30 + (buttons[1].pts[1][5] + 30) <= ct:GetBottom() - 2, "Knoepfe unter dem Satz")
assert(buttons[2].pts[1][2] == buttons[1] and buttons[2].pts[1][5] == 0, "angehaengter Knopf unveraendert")
assert(buttons[2].Name.lines == 1, "Name einzeilig")
assert(buttons[2].oneCheck and buttons[2].oneCheck.shown, "Haken an der Empfehlung")
assert(buttons[3].oneCoin and buttons[3].oneCoin.shown, "Muenze an der Gold-Belohnung")
-- Spielbild 05.12.2026: Zeile rutschte unter den Knopf aufs Pergament -> Name oben, Zeile fest darunter im Knopf, hell
assert(buttons[1].oneTag.color and buttons[1].oneTag.color > .7, "Zeile hell im dunklen Namensfeld")
assert(buttons[2].Name.jv == "TOP" and buttons[2].Name.h == 14, "Name oben, eine Zeile hoch")
local tp = buttons[2].oneTag.pts[1]
assert(tp[1] == "TOPLEFT" and tp[2] == buttons[2].Name and tp[3] == "TOPLEFT" and tp[5] == -15, "Zeile fest unter dem Namen")
local short = buttons[1].oneTag.text
assert(not short:find("Schlechter", 1, true) and short:find("50c", 1, true) and short:find("ff6060", 1, true), short)
-- Blizzard baut neu auf (setzt Text/Hoehe zurueck) -> nichts doppelt, Hoehe nicht zweimal abgezogen
ct.text, ct.h, rf.h = "Wählt eine Belohnung:", 12, 100
buttons[1].pts = {{"TOPLEFT", rf, "TOPLEFT", 0, -30}}
QR:Apply()
local _, count = ct.text:gsub("Nimm Geistteil", "")
assert(count == 1 and rf.h > 124, "nach Neuaufbau genau einmal: " .. count .. "/" .. rf.h)
QR:Restore()
assert(ct.text == "Wählt eine Belohnung:" and ct.h == 12 and rf.h == 100, "Restore: " .. rf.h)
assert(buttons[1].pts[1][5] == -30, "Knopf zurueck")
assert(buttons[2].Name.pts[1][2] == "NameFrame" and buttons[2].Name.lines == 2 and not buttons[2].oneTag.shown)
assert(buttons[2].Name.jv == "MIDDLE" and buttons[2].Name.h == 38, "Restore: Blizzards Ausrichtung und Hoehe")
assert(not buttons[2].oneCheck.shown and not buttons[3].oneCoin.shown)
assert(not chose, "waehlt nie selbst")
-- abgeschaltet: nichts
ONE.FeatureOn = function() return false end
QR:Apply()
assert(ct.text == "Wählt eine Belohnung:")
-- Nachhaken an Blizzards Aufbau: nur Abgabe-Fenster, nur wenn offen
local hooked
hooksecurefunc = function(name, fn) if name == "QuestInfo_Display" then hooked = fn end end
QuestInfo_Display = function() end
QuestFrameRewardPanel = {}
CreateFrame = function() return {RegisterEvent = function() end, SetScript = function() end} end
QR.frame = nil
QR:Initialize()
assert(hooked, "an QuestInfo_Display nachgehakt")
local applied = 0
local realApply = QR.Apply
QR.Apply = function() applied = applied + 1 end
QR.open = true
hooked(nil, QuestFrameRewardPanel)
hooked(nil, {})            -- Questlog: nicht
QR.open = nil
hooked(nil, QuestFrameRewardPanel)
assert(applied == 1, "nur Abgabe-Fenster: " .. applied)
QR.Apply = realApply
-- Spielbild 05.12.2026: "pro Sek.." – kein doppelter Punkt vor dem Waffenmeister-Hinweis
local mr = c.Gear.MainReason
c.Gear.MainReason = function() return "+1.2 Waffenschaden pro Sek." end
local s2 = QR.Summary({best = 1, list = {{name = "Primitive Keule", r = {verdict = "better"}, learn = {name = "Einhandstreitkolben"}}}})
assert(s2:find("pro Sek. Einhandstreitkolben musst du erst", 1, true) and not s2:find("..", 1, true), s2)
c.Gear.MainReason = mr
-- Nutzer 05.12.2026: sofort nutzbare Waffe vor einer, die man erst lernen muss
local judge, wtl = c.Gear.Judge, c.Gear.WeaponToLearn
c.Gear.Judge = function(_, link) return {verdict = "better", diff = link == "item:2" and 5 or 1} end
c.Gear.WeaponToLearn = function(link) if link == "item:2" then return {name = "Einhandstreitkolben"} end end
local ev3 = QR.Evaluate({{link = "item:2", name = "Keule"}, {link = "item:3", name = "Dolch"}}, p, def, build)
assert(ev3.best == 2, "nutzbarer Dolch vor der Keule zum Lernen")
assert(QR.Tag(ev3.list[1], false, false):find("Erst lernen", 1, true), "Keule: erst lernen")
c.Gear.Judge = function(_, link) return link == "item:2" and {verdict = "better", diff = 5} or {verdict = "cannot"} end
local ev4 = QR.Evaluate({{link = "item:2", name = "Keule"}, {link = "item:4", name = "Platte"}}, p, def, build)
assert(ev4.best == 1 and QR.Summary(ev4):find("erst beim Waffenmeister lernen", 1, true), "nur die Lern-Waffe besser: trotzdem mit Hinweis")
c.Gear.Judge, c.Gear.WeaponToLearn = judge, wtl
print("OK test_questreward_185")
