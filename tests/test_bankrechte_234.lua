-- Offline-Test 1.0.8: Bankrechte-Übersicht (Gilde › Bankrechte, BankRights.lua).
-- Als Gildenmeister: Ranknamen + Gold-Häkchen direkt, Fachrechte und Gold-Limit nur per Mitlesen,
-- wenn Blizzards Gildenverwaltung einen Rang wählt (GuildControlSetRank ist für Addons GESPERRT,
-- Spieltest 13.12.2026). Als Mitglied nur die eigenen Rechte. Dazu die Texte.
-- Alle Namen sind erfunden.
local root = arg[1] or "src"
local function Region()
    local r = {scripts = {}}
    function r:RegisterEvent(ev) self.events = self.events or {} self.events[ev] = true end
    function r:SetScript(e, fn) self.scripts[e] = fn end
    return r
end
CreateFrame = function() return Region() end

-- Spielwelt: Gilde mit 4 Rängen und 2 Fächern
local leader, inGuild, numTabs, bankOn = true, true, 0, true
IsInGuild = function() return inGuild end
IsGuildLeader = function() return leader end
UnitName = function() return "Ichbin" end
GetGuildInfo = function() return "Die Testgilde", leader and "Chef" or "Mitglied", leader and 0 or 2, "Testwelt" end
GetServerTime = function() return 1765650000 end
C_GuildBank = {IsGuildBankEnabled = function() return bankOn end}
GetNumGuildBankTabs = function() return numTabs end
local TABS = {{"Allgemein", 1}, {"Raid", 2}}
-- eigene Rechte (Rang „Mitglied“): Allgemein ansehen + einlagern + 2 Stapel, Raid nicht sichtbar
GetGuildBankTabInfo = function(i)
    local t = TABS[i]
    if i == 1 then return t[1], t[2], true, true, 2, 2 end
    return t[1], t[2], false, false, 0, 0
end
CanGuildBankRepair = function() return true end
CanWithdrawGuildBankMoney = function() return false end
local RANKS = {"Chef", "Offizier", "Mitglied", "Rekrut"}
GuildControlGetNumRanks = function() return #RANKS end
GuildControlGetRankName = function(r) return RANKS[r] end
-- gesperrt: vom Addon aufgerufen -> „wurde geblockt“ (pcall fängt das im Spiel NICHT ab)
local selected, blizzard, blocked = 0, false, 0
GuildControlSetRank = function(r)
    if not blizzard then blocked = blocked + 1 error("ONE_Guild wurde geblockt") end
    selected = r
end
local hooks = {}
hooksecurefunc = function(name, fn)
    local orig = _G[name]
    hooks[name] = true
    _G[name] = function(...) local a = orig(...) fn(...) return a end
end
local function BlizzardSelects(r) blizzard = true GuildControlSetRank(r) blizzard = false end
-- Rechte je Rang (2..4) und Fach
local PERM = {
    [2] = {{true, true, 1000}, {true, true, 5}},
    [3] = {{true, true, 2}, {false, false, 0}},
    [4] = {{true, false, 0}, {false, false, 0}},
}
GetGuildBankTabPermissions = function(tab)
    local p = PERM[selected][tab]
    return p[1], p[2], false, p[3]
end
local GOLD = {[2] = 500, [3] = 20, [4] = 0}
GetGuildBankWithdrawGoldLimit = function() return GOLD[selected] end
local FLAGS = {[2] = {[15] = true, [16] = true}, [3] = {[15] = true}, [4] = {}}
C_GuildInfo = {GuildControlGetRankFlags = function(r) return FLAGS[r] end}

local slashes = {}
local ONE = {db = {}, UI = {Refresh = function() end}}
function ONE:RegisterSlash(name, fn) slashes[name] = fn end
_G.ProjectONE = ONE
local guild = {}
assert(loadfile(root .. "/ONE_Guild/BankRights.lua"))("ONE_Guild", guild)
local B = guild.BankRights
assert(B, "Modul da")

-- 0) Ereignisse und Befehle angemeldet
B:Initialize()
for _, ev in ipairs({"GUILDBANKFRAME_OPENED", "GUILDBANK_UPDATE_TABS", "GUILD_RANKS_UPDATE"}) do
    assert(B.events.events[ev], "Ereignis " .. ev)
end
assert(slashes.bankrechte and slashes.bankrights, "/trip bankrechte")
assert(hooks.GuildControlSetRank, "liest per hooksecurefunc mit")

-- 1) Bank noch nie geöffnet: Ränge schon bekannt, aber noch keine Tabelle
assert(B:Scan() == true and blocked == 0, "nie selbst GuildControlSetRank")
assert(B:Rows() == nil, "noch keine Zeilen (keine Fächer)")

-- 2) Gildenmeister öffnet die Bank: Namen + Gold-Häkchen da, Fachrechte noch „?“
numTabs = 2
assert(B:Scan() == true and blocked == 0)
local rec = ONE.db.guildBankRights["Die Testgilde@Testwelt"]
assert(rec and #rec.tabs == 2 and rec.tabs[1].name == "Allgemein", "Fächer gespeichert")
assert(#rec.ranks == 4 and rec.ranks[1].leader and rec.ranks[1].name == "Chef", "vier Ränge, erster = Gildenmeister")
assert(rec.ranks[2].repair and rec.ranks[2].withdraw and rec.ranks[3].repair and not rec.ranks[3].withdraw, "Gold-Häkchen ohne Rangwahl")
local rows, _, full, missing = B:Rows()
assert(full and #rows == 4 and rows[2].missing and rows[3].missing and rows[4].missing and not rows[1].missing, "Fachrechte noch offen")
assert(#missing == 3 and missing[1] == "Offizier", "fehlende Ränge genannt")
local g0, r0 = B.MoneyTexts(rows[2])
assert(g0 == "?" and r0 == "ja", "Gold noch unbekannt")

-- 2b) Blizzards Gildenverwaltung zeigt nacheinander die Ränge: wir lesen mit
BlizzardSelects(2) BlizzardSelects(3) BlizzardSelects(4)
assert(blocked == 0)
rows, _, full, missing = B:Rows()
assert(#missing == 0, "alle gelesen")
local off, mem, rek = rows[2], rows[3], rows[4]
assert(off.tabs[1].n == 1000 and off.tabs[2].n == 5 and off.gold == 500 and off.repair and off.withdraw, "Offizier")
assert(mem.tabs[1].v and mem.tabs[1].d and mem.tabs[1].n == 2 and not mem.tabs[2].v, "Mitglied")
assert(mem.repair == true and mem.withdraw == false and mem.gold == 20, "Mitglied: nur Reparieren bis 20 g")
assert(rek.tabs[1].v and not rek.tabs[1].d and rek.tabs[1].n == 0, "Rekrut sieht nur")
-- Rang 1 (Gildenmeister) gewählt: nichts speichern
BlizzardSelects(1)
assert(rec.seen[1] == nil)

-- 2c) Rang umbenannt: alte Daten passen nicht mehr -> wieder „?“
RANKS[3] = "Twink"
B:Scan()
rows, _, _, missing = B:Rows()
assert(rows[3].missing and #missing == 1 and missing[1] == "Twink", "umbenannter Rang neu lesen")
BlizzardSelects(3)
rows, _, _, missing = B:Rows()
assert(not rows[3].missing and #missing == 0)
RANKS[3] = "Mitglied"
B:Scan() BlizzardSelects(3)

-- 2d) Bank in dieser Sitzung zu (0 Fächer): Mitlesen behält die alten Fachdaten
numTabs = 0
BlizzardSelects(2)
assert(rec.seen[2].tabs and rec.seen[2].tabs[2].n == 5, "Fachdaten bleiben")
numTabs = 2

-- 3) Zeilen und Texte
rows, _, full = B:Rows()
assert(full and #rows == 4 and rows[1].mine, "Gildenmeister-Zeile ist meine")
assert(B.CellText(nil) == "–" and B.CellText({v = false}) == "–", "unsichtbar")
assert(B.CellText({v = true, d = false, n = 0}) == "sehen")
assert(B.CellText({v = true, d = true, n = 0}) == "rein")
assert(B.CellText({v = true, d = true, n = 3}) == "rein · 3 Stapel")
assert(B.CellText({v = true, d = true, n = 3}, true) == "rein · 3", "kurz")
assert(B.CellText({v = true, d = false, n = 1000}) == "beliebig")
assert(B.CellText({v = true, d = true, n = -1}, true) == "rein · beliebig")
assert(B.CellSentence({v = true, d = true, n = 2}) == "ansehen, einlagern, 2 Stapel pro Tag herausnehmen")
assert(B.CellSentence({v = false}) == "sieht das Fach nicht")
local g, r = B.MoneyTexts(off)
assert(g == "500 g" and r == "ja", "Offizier Gold")
g, r = B.MoneyTexts(mem)
assert(g == "–" and r == "bis 20 g", "Mitglied: nur Reparieren")
g, r = B.MoneyTexts(rek)
assert(g == "–" and r == "–", "Rekrut kein Gold")
g, r = B.MoneyTexts(rec.ranks[1])
assert(g == "beliebig" and r == "ja", "Gildenmeister")
assert(B.GoldText(-1) == "beliebig" and B.GoldText(250000) == "beliebig")

-- 4) Mitglied (kein Gildenmeister): nur eigene Rechte, Rang wird nie umgestellt
ONE.db = {}
leader = false
assert(B:Scan() == true)
BlizzardSelects(3)   -- als Mitglied: nichts mitlesen
assert(blocked == 0 and ONE.db.guildBankRights["Die Testgilde@Testwelt"].seen == nil, "als Mitglied nichts mitlesen")
rows, rec, full = B:Rows()
assert(not full and #rows == 1 and rows[1].name == "Mitglied" and rows[1].mine, "eigene Zeile")
assert(rows[1].tabs[1].n == 2 and not rows[1].tabs[2].v, "eigene Fachrechte")
g, r = B.MoneyTexts(rows[1])
assert(g == "–" and r == "ja", "eigenes Gold: nur ja/nein")

-- 4b) Daten des Gildenmeisters bleiben, wenn danach ein Mitglied-Twink liest
ONE.db = {}
leader = true
B:Scan()
leader = false
B:Scan()
rows, _, full = B:Rows()
assert(full and #rows == 4, "volle Tabelle bleibt")

-- 5) Gilde ohne Gildenbank / ohne Gilde
bankOn = false
assert(B:Scan() == false)
bankOn, inGuild = true, false
assert(B:Scan() == false and B:Rows() == nil)

-- 6) Nur lesen: die Datei ruft keine Änderungs-Funktionen auf
local src = assert(io.open(root .. "/ONE_Guild/BankRights.lua")):read("*a")
for _, fn in ipairs({"SetGuildBankTabPermissions", "SetGuildBankTabItemWithdraw", "SetGuildBankWithdrawGoldLimit",
    "GuildControlSetRankFlag", "GuildControlSaveRank", "BuyGuildBankTab"}) do
    assert(not src:find(fn, 1, true), "ändert nichts: " .. fn)
end

print("OK test_bankrechte_234")
