-- Offline-Test: Auktionshaus-Preise merken + Vergleich beim Haendler (ONE_Core/Auction.lua)
local root = arg[1] or "src"
local printed, cmds, handlers, timers = {}, {}, {}, {}
local ONE = {db = {}, features = {}}
function ONE:Print(s) printed[#printed + 1] = s end
function ONE:IsEnabled() return true end
function ONE:RegisterFeature(id, def) self.features[id] = def return true end
function ONE:FeatureOn(id) local d = self.features[id] return d and d.get() and true or false end
function ONE:RegisterSlash(n, fn) cmds[n] = fn return true end
_G.ProjectONE = ONE
local now = 1000000
time = function() return now end
local buttons = {}
CreateFrame = function(kind)
    local f = {shown = false}
    function f:RegisterEvent() end
    function f:SetScript(what, fn) self[what] = fn handlers[#handlers + 1] = self end
    function f:SetSize() end function f:SetPoint() end function f:SetText(t) self.text = t end
    function f:Show() self.shown = true end function f:Hide() self.shown = false end
    if kind == "Button" then buttons[#buttons + 1] = f end
    return f
end
C_Timer = {After = function(_, fn) timers[#timers + 1] = fn end}
local function RunTimers() local n = 0 while #timers > 0 and n < 1000 do n = n + 1 table.remove(timers, 1)() end end
IsShiftKeyDown = function() return false end
CanMerchantRepair = function() return false end

-- Taschen: id -> {quality, count, bound}
local bag = {
    {id = 10, q = 1, n = 20},             -- Stoff, AH 15c, Haendler 13c -> lohnt nicht
    {id = 11, q = 2, n = 1},              -- gruener Ring, AH 5g, Haendler 50s -> lohnt
    {id = 11, q = 2, n = 1},              -- zweiter Ring (zusammenzaehlen)
    {id = 12, q = 3, n = 1, bound = true},-- gebunden -> nie
    {id = 13, q = 0, n = 5},              -- grau -> nie
    {id = 14, q = 1, n = 10},             -- Kraut, AH 80c, Haendler 5c -> lohnt
    {id = 15, q = 1, n = 1},              -- kein AH-Preis
}
local vendor = {[10] = 13, [11] = 5000, [12] = 9000, [13] = 1, [14] = 5, [15] = 100}
C_Container = {GetContainerNumSlots = function(b) return b == 0 and #bag or 0 end,
    GetContainerItemInfo = function(b, s)
        local it = b == 0 and bag[s]
        if not it then return nil end
        return {itemID = it.id, quality = it.q, stackCount = it.n, isBound = it.bound or false, hyperlink = "|Hitem:" .. it.id .. "|h[I" .. it.id .. "]|h"}
    end}
C_Item = {GetItemInfo = function(id)
    id = type(id) == "string" and tonumber(id:match("item:(%d+)")) or id
    return "I" .. id, "link", 1, 1, 1, "", "", 1, "", 1, vendor[id] end}
C_CurrencyInfo = nil

local browse, replicate = {}, {}
C_AuctionHouse = {GetBrowseResults = function() return browse end,
    ReplicateItems = function() C_AuctionHouse.asked = (C_AuctionHouse.asked or 0) + 1 end,
    GetNumReplicateItems = function() return #replicate end,
    GetReplicateItemInfo = function(i) local r = replicate[i + 1] if r then -- 0-basiert
        return "N", nil, r[2], 1, true, 1, nil, 0, 0, r[3], 0, false, nil, "X", nil, 0, r[1] end end}

assert(loadfile(root .. "/ONE_Core/Vendor.lua"))("ONE_Core", ONE)
assert(loadfile(root .. "/ONE_Core/Auction.lua"))("ONE_Core", ONE)
local V, A = ONE.Vendor, ONE.Auction
V:Initialize()
assert(cmds.ahpreise and cmds.ahvergleich, "Befehle")
local function Fire(ev) for _, f in ipairs(handlers) do if f.OnEvent then f.OnEvent(f, ev) end end end

-- 1) Standard an (Nutzer 28.11.); ausgeschaltet: nichts merken, nichts melden
assert(ONE:FeatureOn("core.ahCompare"), "Standard an")
ONE.db.ahCompare = false
browse = {{itemKey = {itemID = 11}, minPrice = 50000}}
Fire("AUCTION_HOUSE_BROWSE_RESULTS_UPDATED")
assert(not (ONE.db.auction and ONE.db.auction.prices[11]), "aus: nichts gemerkt")
printed = {}
Fire("MERCHANT_SHOW")
assert(#printed == 0, "aus: kein Hinweis")
Fire("MERCHANT_CLOSED")

-- 2) an: Suche merkt Preise
ONE.db.ahCompare = true
browse = {{itemKey = {itemID = 10}, minPrice = 15}, {itemKey = {itemID = 11}, minPrice = 50000},
    {itemKey = {itemID = 12}, minPrice = 999999}, {itemKey = {itemID = 13}, minPrice = 500}, {itemKey = {itemID = 14}, minPrice = 80}}
Fire("AUCTION_HOUSE_BROWSE_RESULTS_UPDATED")
assert(A.Price(11) == 50000 and A.Price(10) == 15)
-- aelterer Preis ueberschreibt neueren nicht
assert(not A.Record(11, 1, now - 10) and A.Price(11) == 50000)

-- 3) Vergleich: Ring (2 Stueck) vor Kraut, Stoff/gebunden/grau/ohne Preis fehlen
local list, known = A.Compare()
assert(known == 3, "bekannte Preise: Stoff, Ring, Kraut -> " .. known)
assert(#list == 2 and list[1].id == 11 and list[2].id == 14, "Auswahl")
assert(list[1].count == 2 and list[1].vendor == 10000 and list[1].net == 95000, "Ring zusammengezaehlt, 5 % Gebuehr")
assert(list[2].net == 760 and list[2].vendor == 50)

-- 4) beim Haendler: Hinweis, verkauft nichts
printed = {}
Fire("MERCHANT_SHOW")
local all = table.concat(printed, "\n")
assert(all:find("Lieber ins Auktionshaus") and all:find("I11%]|h x2") and all:find("I14"), all)
assert(not all:find("I10%]") and not all:find("I12") and not all:find("I13"), all)
Fire("MERCHANT_CLOSED")
-- mehr als 5 -> "weitere"
A.SHOW = 1
printed = {}
A:OnMerchant()
assert(table.concat(printed, "\n"):find("und 1 weitere"), table.concat(printed, "\n"))
A.SHOW = 5

-- 5) alte Preise (ueber 7 Tage) zaehlen nicht
now = now + 8 * 86400
assert(#A.Compare() == 0, "alte Preise ignoriert")
printed = {}
cmds.ahvergleich()
assert(printed[1]:find("Noch keine Auktionshaus-Preise", 1, true), printed[1])

-- 6) Komplett-Abfrage: nur bei offenem AH, 0-basiert, in Haeppchen, billigstes Stueck je Gegenstand
printed = {}
cmds.ahpreise()
assert(printed[1]:find("Auktionshaus öffnen") and not C_AuctionHouse.asked)
assert(ONE:FeatureOn("core.ahAuto") and ONE:FeatureOn("core.ahShare"), "automatisch holen + teilen: Standard an")
ONE.db.ahAuto = false   -- hier den Knopf von Hand pruefen
AuctionHouseFrame = {}
Fire("AUCTION_HOUSE_SHOW")
assert(buttons[1] and buttons[1].shown and buttons[1].text:find("Preise holen"), "Knopf am Auktionshaus")
assert(table.concat(printed, "\n"):find("UNTER diesem Fenster", 1, true), "Hinweis, wo der Knopf ist")
local told = #printed
Fire("AUCTION_HOUSE_SHOW")
assert(#printed == told, "Hinweis nur einmal")
replicate = {}
for i = 1, 1000 do replicate[i] = {14, 10, 900} end   -- 90c je Stueck
replicate[1001] = {14, 20, 1200}                        -- 60c je Stueck (billigster)
replicate[1002] = {11, 1, 40000}
cmds.ahpreise()
assert(C_AuctionHouse.asked == 1)
Fire("REPLICATE_ITEM_LIST_UPDATE")
assert(#timers >= 1, "in Haeppchen")
RunTimers()
assert(A.Price(14) == 60 and A.Price(11) == 40000, "billigster Stueckpreis " .. tostring(A.Price(14)))
assert(printed[#printed]:find("2 Gegenst") and printed[#printed]:find("1002 Angeboten"), printed[#printed])
-- Sperre 15 Minuten
printed = {}
cmds.ahpreise()
assert(C_AuctionHouse.asked == 1 and printed[1]:find("15 Minuten"), printed[1])
now = now + 16 * 60
replicate = {}   -- diesmal keine Liste vom Spiel
cmds.ahpreise()
assert(C_AuctionHouse.asked == 2)
-- keine Antwort -> Meldung nach Zeitlimit
printed = {}
RunTimers()
assert(printed[#printed]:find("Keine Antwort"), tostring(printed[#printed]))
-- ohne Ereignis REPLICATE_ITEM_LIST_UPDATE: selbst nachsehen (alle 3 s) und lesen
now = now + 16 * 60
replicate = {[1] = {99, 1, 50}}
printed = {}
cmds.ahpreise()
RunTimers()
assert(printed[#printed]:find("1 Gegenst"), tostring(printed[#printed]))
-- Mitschrift fuer /trip ahstatus
local st = A.StatusLines()
assert(st[1]:find("Gemerkte Preise") and st[3]:find("fertig"), st[3])

-- 6b) Spieltest 06.12.: Preise holen stoert Blizzards Einstellen -> nie beim Verkaufen
AuctionHouseFrameDisplayMode = {Buy = {}, ItemSell = {}, CommoditiesSell = {}}
local modes = AuctionHouseFrameDisplayMode
local savedNow = now
AuctionHouseFrame.mode = modes.Buy
function AuctionHouseFrame:GetDisplayMode() return self.mode end
function AuctionHouseFrame:SetDisplayMode(m) self.mode = m end
hooksecurefunc = function(t, name, fn) local orig = t[name] t[name] = function(...) orig(...) fn(...) end end
Fire("AUCTION_HOUSE_SHOW")   -- haengt sich jetzt an den Reiterwechsel
assert(A.modeHooked, "Reiterwechsel beobachtet")
now = now + 16 * 60
AuctionHouseFrame:SetDisplayMode(modes.CommoditiesSell)
printed = {}
local asked = C_AuctionHouse.asked
cmds.ahpreise()
assert(C_AuctionHouse.asked == asked and printed[1]:find("Verkaufen-Reiter", 1, true), "beim Verkaufen nicht holen")
AuctionHouseFrame:SetDisplayMode(modes.Buy)
replicate = {[1] = {98, 1, 70}}
cmds.ahpreise()
assert(C_AuctionHouse.asked == asked + 1)
printed = {}
AuctionHouseFrame:SetDisplayMode(modes.ItemSell)
AuctionHouseFrame:SetDisplayMode(modes.CommoditiesSell)
assert(#printed == 1 and printed[1]:find("kurz warten", 1, true), "einmal Bescheid sagen")
Fire("REPLICATE_ITEM_LIST_UPDATE")
RunTimers()
assert(not A.Price(98) and A.scanning, "beim Verkaufen: Lesen angehalten")
AuctionHouseFrame:SetDisplayMode(modes.Buy)
RunTimers()
assert(A.Price(98) == 70 and not A.scanning, "danach weitergelesen")
-- automatisch (Spieltest 16:04, zweites Mal): erst nach A.AUTO_WAIT s am Stueck im Kaufen-Reiter;
-- wer in diesem Besuch zum Verkaufen geht, wird gar nicht mehr gestoert
ONE.db.ahAuto = true
now = now + 2 * 3600
AuctionHouseFrame:SetDisplayMode(modes.CommoditiesSell)
asked = C_AuctionHouse.asked
Fire("AUCTION_HOUSE_CLOSED")
Fire("AUCTION_HOUSE_SHOW")
RunTimers()
assert(C_AuctionHouse.asked == asked and not A.scanning, "automatisch nicht beim Verkaufen")
AuctionHouseFrame:SetDisplayMode(modes.Buy)
RunTimers()
assert(C_AuctionHouse.asked == asked, "dieser Besuch: nach Verkaufen nicht mehr automatisch")
-- neuer Besuch, kurz Kaufen, dann Verkaufen (vor Ablauf der Wartezeit) -> nicht holen
Fire("AUCTION_HOUSE_CLOSED")
Fire("AUCTION_HOUSE_SHOW")
for _ = 1, A.AUTO_WAIT - 3 do if #timers > 0 then table.remove(timers, 1)() end end
AuctionHouseFrame:SetDisplayMode(modes.CommoditiesSell)
RunTimers()
assert(C_AuctionHouse.asked == asked and not A.scanning, "zum Verkaufen gewechselt: nicht holen")
-- Pruefung 06.12.: kurz Verkaufen und zurueck zwischen zwei Sekunden-Pruefungen zaehlt auch
AuctionHouseFrame:SetDisplayMode(modes.Buy)
Fire("AUCTION_HOUSE_CLOSED")
Fire("AUCTION_HOUSE_SHOW")
if #timers > 0 then table.remove(timers, 1)() end
AuctionHouseFrame:SetDisplayMode(modes.ItemSell)
AuctionHouseFrame:SetDisplayMode(modes.Buy)
RunTimers()
assert(C_AuctionHouse.asked == asked and not A.scanning, "kurzer Verkaufen-Besuch: nicht holen")
-- neuer Besuch, im Kaufen-Reiter bleiben -> holen
AuctionHouseFrame:SetDisplayMode(modes.Buy)
Fire("AUCTION_HOUSE_CLOSED")
Fire("AUCTION_HOUSE_SHOW")
RunTimers()
assert(C_AuctionHouse.asked == asked + 1, "im Kaufen-Reiter geblieben: automatisch holen")
RunTimers()
ONE.db.ahAuto = false
now = savedNow

-- 7) Tooltip-Zeile mit Alter und Stapel
local lines = {}
local tt = {GetItem = function() return "I14", "|Hitem:14|h" end, AddDoubleLine = function(_, l, r) lines[#lines + 1] = l .. "=" .. r end}
assert(A:OnTooltip(tt, nil))
assert(lines[1]:find("^Auktionshaus=60c") and lines[1]:find("Min%."), lines[1])
ONE.db.ahCompare = false
assert(not A:OnTooltip(tt, nil), "aus: keine Zeile")
Fire("AUCTION_HOUSE_SHOW")
assert(not buttons[1].shown, "aus: Knopf versteckt")
print("OK test_auction_132")
