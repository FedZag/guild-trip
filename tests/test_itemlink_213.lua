-- Offline-Test: Gegenstaende per Umschalt+Klick aus GT-Seiten in den Chat – GT-Chat oder WoW-Chat (Nutzer 07.12.2026)
local root = arg[1] or "src"
local ONE = {modules = {}}
local printed = {}
function ONE:Print(t) printed[#printed + 1] = t end
assert(loadfile(root .. "/ONE_Core/PlayerMenu.lua"))("ONE_Core", ONE)

-- 1) Link vom Spiel; sonst mit Name selbst gebaut; unbekannt -> nachladen, nil
local loaded = {}
C_Item = {
    GetItemInfo = function(id)
        if id == 4343 then return "Schlichte Leinenhose", "|cffffffff|Hitem:4343::::::::|h[Schlichte Leinenhose]|h|r", 1 end
        if id == 10 then return "Ohne Link", nil, 3 end
    end,
    RequestLoadItemDataByID = function(id) loaded[#loaded + 1] = id end,
}
assert(ONE:ItemLink(4343):find("|Hitem:4343:", 1, true), "Link vom Spiel")
assert(ONE:ItemLink("item:4343") == ONE:ItemLink(4343), "auch aus 'item:ID'")
assert(ONE:ItemLink(10) == "|cff0070dd|Hitem:10::::::::|h[Ohne Link]|h|r", "selbst gebaut mit Qualitaetsfarbe")
local given = "|cff1eff00|Hitem:5:0|h[X]|h|r"
assert(ONE:ItemLink(given) == given, "fertiger Link bleibt")
assert(ONE:ItemLink(999) == nil and loaded[1] == 999, "unbekannt: nachladen")

-- 2) Ziel: GT-Chat, sonst WoW-Eingabe, sonst WoW-Chat oeffnen (wie Quests)
local got = {}
ONE.modules.chat = {InsertLink = function(_, t) got.gt = t return got.gtOk end}
ChatFrameUtil = {InsertLink = function(t) got.wow = t return got.wowOk end, OpenChat = function(t) got.open = t end}
got.gtOk = true
assert(ONE:LinkItem(4343) and got.gt:find("Leinenhose", 1, true) and not got.wow, "GT-Chat")
got = {wowOk = true}
assert(ONE:LinkItem(4343) and got.wow:find("Leinenhose", 1, true) and not got.open, "WoW-Eingabefeld")
got = {}
assert(ONE:LinkItem(4343) and got.open:find("Leinenhose", 1, true), "WoW-Chat oeffnen")
got = {}
assert(not ONE:LinkItem(999) and printed[1] and not got.open, "noch nicht geladen: Hinweis, nichts gesendet")

-- 3) ItemClick: nur mit Umschalt; ohne Umschalt normaler Klick (false)
IsModifiedClick = function(k) return k == "CHATLINK" end
got = {gtOk = true}
assert(ONE:ItemClick(4343) and got.gt, "Umschalt+Klick verlinkt")
IsModifiedClick, IsShiftKeyDown = nil, function() return false end
got = {gtOk = true}
assert(not ONE:ItemClick(4343) and not got.gt, "normaler Klick bleibt normal")

-- 4) Alle Gegenstands-Seiten nutzen es (Quelltext-Pruefung)
local function Has(file, text)
    return assert(io.open(root .. "/" .. file)):read("*a"):find(text, 1, true) ~= nil
end
assert(Has("ONE_Leveling/Page.lua", "ONE:ItemClick(show.item.id)"), "Ausruestungskarten")
assert(Has("ONE_Leveling/Page.lua", "ONE:LinkToChat(table.concat(parts"), "Wohin lohnt es sich")
assert(Has("ONE_Crafting/Page.lua", "ONE:ItemClick(e.itemID)"), "Berufe-Liste")
assert(Has("ONE_Crafting/Page.lua", "ONE:ItemClick(e.item)"), "Fehlt dir")
assert(Has("ONE_Dungeons/Bosses.lua", "ONE:ItemClick("), "Dungeon-Beute")
print("OK test_itemlink_213")
