-- Guild Trip: Auktionshaus-Preise merken und beim Haendler vergleichen (28.11.2026, Nutzer-Wunsch).
-- Forever bietet nur die NEUE Schnittstelle C_AuctionHouse (Probe /trip ahcheck 28.11.: kein Block).
--  * Preise kommen aus deinen eigenen Suchen im Auktionshaus und – nur auf Klick – aus der
--    Komplett-Abfrage (ReplicateItems, Knopf "Preise holen" / /trip ahpreise).
--  * Tooltip: Zeile "Auktionshaus" mit Alter des Preises.
--  * Beim Haendler: Hinweis, welche NICHT gebundenen, nicht grauen Sachen im Auktionshaus deutlich mehr
--    bringen (nach 5 % Gebuehr). Verkauft und stellt NICHTS ein. Standard an (Nutzer 28.11.).
local _, ONE = ...
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end

local A = {CUT = .05, DEPOSIT = .15, MAX_AGE = 7 * 86400, SCAN_COOLDOWN = 15 * 60, SCAN_TIMEOUT = 90,
    CHUNK = 400, SHOW = 5, MIN_GAIN = 100, MIN_FACTOR = 1.25, open = false}
ONE.Auction = A

local function Try(fn, ...)
    if type(fn) ~= "function" then return nil end
    local r = (function(...) return {n = select("#", ...), ...} end)(pcall(fn, ...))
    if r[1] then return unpack(r, 2, math.max(2, r.n)) end
    A.lastError = tostring(r[2])
    return nil
end
-- Mitschrift fuer die Fehlersuche (Spieltest 28.11.2026: "Preise geholt", gespeichert war nichts)
-- db.auction.diag = {Ereignis = Anzahl, ..., scan = {...}, error = letzter Fehler}; /trip ahstatus zeigt es
function A.Note(key, value)
    local db = A.DB and A.DB()
    if not db then return end
    db.diag = type(db.diag) == "table" and db.diag or {}
    if value == nil then db.diag[key] = (db.diag[key] or 0) + 1 else db.diag[key] = value end
    if A.lastError then db.diag.error = A.lastError end
end
local function After(sec, fn) if C_Timer and C_Timer.After then C_Timer.After(sec, fn) else fn() end end
local function Now() return (rawget(_G, "time") and time()) or 0 end
local function AH() return rawget(_G, "C_AuctionHouse") or {} end
local function Money(c) return ONE.Vendor and ONE.Vendor.Money(c) or tostring(c) end

if ONE.RegisterFeature then
    ONE:RegisterFeature("core.ahCompare", {label = "Auktionshaus-Preise merken und beim Händler vergleichen",
        tooltip = "Merkt sich Preise aus deinen Suchen im Auktionshaus (oder per Knopf „Preise holen“). Zeigt sie im Tooltip und nennt beim Händler, was im Auktionshaus deutlich mehr bringt. Verkauft und stellt nichts ein.",
        get = function() return not (ONE.db and ONE.db.ahCompare == false) end,   -- Standard AN (Nutzer 28.11.2026)
        set = function(on) if ONE.db then ONE.db.ahCompare = on and true or false end end})
end
if ONE.RegisterFeature then
    ONE:RegisterFeature("core.ahAuto", {label = "Auktionshaus-Preise beim Öffnen automatisch holen",
        tooltip = "Öffnest du das Auktionshaus und sind deine Preise älter als eine Stunde, holt Guild Trip sie von selbst (wie der Knopf „Preise holen“). Nur Abfrage – kauft und verkauft nichts.",
        get = function() return not (ONE.db and ONE.db.ahAuto == false) end,   -- Standard AN (Nutzer 28.11.2026: QoL-Abfragen an)
        set = function(on) if ONE.db then ONE.db.ahAuto = on and true or false end end})
end
local function On() return ONE.FeatureOn and ONE:FeatureOn("core.ahCompare") end
local function AutoOn() return On() and not (ONE.FeatureOn and not ONE:FeatureOn("core.ahAuto")) end
A.AUTO_AGE = 3600   -- Preise aelter als 1 Stunde: beim Oeffnen neu holen
-- Spieltest 06.12.2026 16:04 (zweites Mal): Die automatische Abfrage lief schon, dann ging es zum Verkaufen –
-- solange die Abfrage beim Server laeuft, liefert WoW keine Anzahlung (Fehler SellFrame.lua:477). Darum
-- startet die Automatik erst, wenn man so lange im Kaufen-Reiter bleibt; wer zum Verkaufen geht, wird in
-- diesem Besuch gar nicht mehr gestoert.
A.AUTO_WAIT = 8

-- Verkaufen-Reiter offen? Spieltest 06.12.2026: Solange Guild Trip alle Preise holt, wirft Blizzards
-- Einstellen-Fenster Fehler (Anzahlung nil, Blizzard_AuctionHouseSellFrame.lua:477) und der Stapel
-- laesst sich nicht einstellen. Darum: nie beim Verkaufen anfangen, beim Wechsel zum Verkaufen das
-- Lesen anhalten und einmal Bescheid sagen.
function A.Selling()
    local f, modes = rawget(_G, "AuctionHouseFrame"), rawget(_G, "AuctionHouseFrameDisplayMode")
    if not f then return false end
    if type(f.GetDisplayMode) == "function" and type(modes) == "table" then
        local ok, m = pcall(f.GetDisplayMode, f)
        if ok and m ~= nil then return m == modes.CommoditiesSell or m == modes.ItemSell end
    end
    -- Rueckfall: sichtbare Verkaufen-Rahmen
    for _, key in ipairs({"CommoditiesSellFrame", "ItemSellFrame"}) do
        local sf = f[key]
        if type(sf) == "table" and type(sf.IsVisible) == "function" and sf:IsVisible() then return true end
    end
    return false
end
function A:WatchMode()
    local f = rawget(_G, "AuctionHouseFrame")
    if self.modeHooked or not (f and type(f.SetDisplayMode) == "function" and hooksecurefunc) then return end
    self.modeHooked = true
    hooksecurefunc(f, "SetDisplayMode", function()
        -- Verkaufen-Reiter in diesem Besuch geoeffnet (auch kurz zwischen zwei Sekunden-Pruefungen): kein Auto-Holen
        if A.Selling() then A.soldVisit = A.visit end
        if A.scanning and A.Selling() and not A.scanning.warned then
            A.scanning.warned = true
            local text = T("Guild Trip holt gerade die Auktionshaus-Preise. Bitte mit dem Einstellen kurz warten, bis „Auktionshaus-Preise gemerkt“ erscheint – sonst meldet WoW einen Fehler.")
            if ONE.Notify then ONE:Notify(text, {source = T("Auktionshaus")}) else ONE:Print(text) end
        end
    end)
end

function A.DB()
    local db = ONE.db
    if not db then return nil end
    db.auction = type(db.auction) == "table" and db.auction or {}
    db.auction.prices = type(db.auction.prices) == "table" and db.auction.prices or {}
    return db.auction
end

-- Preis je Stueck merken: {kupfer, zeit}
function A.Record(itemID, unit, when)
    local db = A.DB()
    if not (db and type(itemID) == "number" and type(unit) == "number" and unit > 0) then return false end
    local old = db.prices[itemID]
    when = when or Now()
    if old and old[2] and old[2] > when then return false end
    db.prices[itemID] = {math.floor(unit + .5), when}
    return true
end
function A.Price(itemID)
    local db = A.DB()
    local p = db and itemID and db.prices[itemID]
    if not p then return nil end
    return p[1], Now() - (p[2] or 0)
end

function A.Age(sec)
    sec = math.max(0, sec or 0)
    if sec < 3600 then return T("vor %d Min.", math.max(1, math.floor(sec / 60))) end
    if sec < 86400 then return T("vor %d Std.", math.floor(sec / 3600)) end
    return T("vor %d Tagen", math.floor(sec / 86400))
end

function A.ItemID(link)
    if type(link) == "number" then return link end
    if type(link) ~= "string" then return nil end
    return tonumber(link:match("item:(%d+)"))
end

-- ===== Eigene Suchen im Auktionshaus =====
function A:OnBrowse()
    if not On() then return 0 end
    local res = Try(AH().GetBrowseResults)
    A.Note("browse", {at = Now(), results = type(res) == "table" and #res or -1})
    if type(res) ~= "table" then return 0 end
    local n, when = 0, Now()
    local ids = {}
    for _, r in ipairs(res) do
        local id = r.itemKey and r.itemKey.itemID
        if id and A.Record(id, r.minPrice, when) then n = n + 1 ids[#ids + 1] = id end
    end
    -- eigene Suchen gesammelt weitergeben (Ergebnisse kommen in Schueben): 5 s nach der letzten
    if #ids > 0 and A.Share then
        A.searchIDs = A.searchIDs or {}
        for _, id in ipairs(ids) do A.searchIDs[#A.searchIDs + 1] = id end
        A.searchGen = (A.searchGen or 0) + 1
        local gen = A.searchGen
        After(5, function()
            if gen ~= A.searchGen or not A.searchIDs then return end
            local list = A.searchIDs
            A.searchIDs = nil
            A.Share:SendPrices(Now(), list)
        end)
    end
    return n
end

-- ===== Komplett-Abfrage (nur auf Klick) =====
function A:Scan(quiet)
    if not On() then
        ONE:Print(T("Erst einschalten: Optionen › Allgemein › Händler › Auktionshaus-Preise merken.")) return false
    end
    if not A.open then ONE:Print(T("Dafür das Auktionshaus öffnen.")) return false end
    if A.scanning then ONE:Print(T("Preise werden schon geholt …")) return false end
    if A.Selling() then
        if not quiet then ONE:Print(T("Preise holen geht nicht, während der Verkaufen-Reiter offen ist (sonst stört es das Einstellen). Erst zum Reiter „Kaufen“ wechseln.")) end
        return false
    end
    local db = A.DB()
    local wait = (db.scanAt or 0) + A.SCAN_COOLDOWN - Now()
    if wait > 0 then
        if not quiet then ONE:Print(T("Das Spiel erlaubt die Komplett-Abfrage nur alle 15 Minuten – noch %d Min.", math.ceil(wait / 60))) end
        return false
    end
    if type(AH().ReplicateItems) ~= "function" then ONE:Print(T("Komplett-Abfrage gibt es hier nicht.")) return false end
    A.scanning = {started = Now()}
    local run = A.scanning
    Try(AH().ReplicateItems)
    A.Note("scan", {at = Now(), step = "angefragt"})
    if not quiet then ONE:Print(T("Hole alle Auktionshaus-Preise … (dauert etwas, Fenster offen lassen)")) end
    -- falls das Spiel das Ereignis REPLICATE_ITEM_LIST_UPDATE nicht schickt: alle 3 s selbst nachsehen
    local function Poll()
        if A.scanning ~= run or run.reading then return end
        local n = Try(AH().GetNumReplicateItems) or 0
        if n > 0 then A.Note("poll") A:ReadScan() return end
        if Now() - run.started < A.SCAN_TIMEOUT then After(3, Poll) end
    end
    After(3, Poll)
    After(A.SCAN_TIMEOUT, function()
        if A.scanning == run and not run.reading then
            A.scanning = nil
            ONE:Print(T("Keine Antwort vom Auktionshaus – später noch einmal versuchen."))
        end
    end)
    return true
end

-- Ergebnis in Haeppchen lesen (es koennen sehr viele Angebote sein)
function A:ReadScan()
    local run = A.scanning
    if not run or run.reading then return end
    run.reading = true
    local C = AH()
    local total = Try(C.GetNumReplicateItems) or 0
    A.Note("scan", {at = Now(), step = "lesen", total = total})
    local best, offers, i = {}, 0, 0
    local function Step()
        if A.scanning ~= run then return end
        -- beim Verkaufen anhalten (stoert sonst das Einstellen), danach weiterlesen
        if A.Selling() and A.open then After(1, Step) return end
        local stop = math.min(total, i + A.CHUNK)
        while i < stop do
            -- Index beginnt bei 0
            local _, _, count, _, _, _, _, _, _, buyout, _, _, _, _, _, _, itemID = Try(C.GetReplicateItemInfo, i)
            i = i + 1
            if itemID and buyout and buyout > 0 and (count or 0) > 0 then
                local unit = buyout / count
                if not best[itemID] or unit < best[itemID] then best[itemID] = unit end
                offers = offers + 1
            end
        end
        if i < total then After(0, Step) return end
        local when, items = Now(), 0
        for id, unit in pairs(best) do if A.Record(id, unit, when) then items = items + 1 end end
        local db = A.DB()
        if db then db.scanAt = when end
        A.scanning = nil
        A.Note("scan", {at = when, step = "fertig", total = total, offers = offers, items = items})
        if A.Share then A.Share:SendPrices(when) end
        ONE:Print(T("Auktionshaus-Preise gemerkt: %d Gegenstände aus %d Angeboten.", items, offers))
        -- wer beim Holen zum Verkaufen gewechselt hat, bekommt sichtbar Bescheid
        if run.warned and ONE.Notify then ONE:Notify(T("Auktionshaus-Preise gemerkt – du kannst jetzt einstellen."), {source = T("Auktionshaus")}) end
    end
    Step()
end

-- Knopf am Auktionshaus-Fenster (haengt UNTER dem Fenster, verdeckt nichts)
function A:Button()
    local frame = rawget(_G, "AuctionHouseFrame")
    if not (frame and CreateFrame) then return nil end
    if not self.button then
        local b = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
        b:SetSize(190, 22)
        b:SetPoint("TOPRIGHT", frame, "BOTTOMRIGHT", 0, -2)
        b:SetText(T("Guild Trip: Preise holen"))
        b:SetScript("OnClick", function() A:Scan() end)
        self.button = b
    end
    if On() then self.button:Show() else self.button:Hide() end
    return self.button
end

-- ===== Vergleich Haendler / Auktionshaus =====
local function Bound(bag, slot, info)
    if info.isBound ~= nil then return info.isBound and true or false end
    local CI, loc = rawget(_G, "C_Item"), rawget(_G, "ItemLocation")
    if not (CI and type(CI.IsBound) == "function" and loc and type(loc.CreateFromBagAndSlot) == "function") then return nil end
    local where = Try(loc.CreateFromBagAndSlot, loc, bag, slot)
    return where and Try(CI.IsBound, where) and true or false
end

-- Liste {id, link, count, vendor, ah, net, gain, age}, beste zuerst; zweiter Wert = Zahl mit bekanntem Preis
function A.Compare()
    local V = ONE.Vendor
    if not (V and V.SlotInfo) then return {}, 0 end
    local C = rawget(_G, "C_Container") or {}
    local slots = C.GetContainerNumSlots or rawget(_G, "GetContainerNumSlots")
    local byID, known = {}, 0
    for bag = 0, 4 do
        for slot = 1, Try(slots, bag) or 0 do
            local info = V.SlotInfo(bag, slot)
            local id = type(info) == "table" and (info.itemID or A.ItemID(info.hyperlink))
            if id and (info.quality or 0) >= 1 and Bound(bag, slot, info) == false then
                local unit, age = A.Price(id)
                if unit and age <= A.MAX_AGE then
                    local e = byID[id]
                    if not e then
                        e = {id = id, link = info.hyperlink, count = 0, unitVendor = V.SellPrice(info.hyperlink or id) or 0,
                            unit = unit, age = age}
                        byID[id] = e
                        known = known + 1
                    end
                    e.count = e.count + (info.stackCount or 1)
                end
            end
        end
    end
    local out = {}
    for _, e in pairs(byID) do
        e.vendor = e.unitVendor * e.count
        e.ah = e.unit * e.count
        e.net = math.floor(e.ah * (1 - A.CUT))
        e.deposit = math.floor(e.unitVendor * e.count * A.DEPOSIT)
        e.gain = e.net - e.vendor
        if e.gain >= A.MIN_GAIN and e.net >= e.vendor * A.MIN_FACTOR then out[#out + 1] = e end
    end
    table.sort(out, function(a, b) if a.gain ~= b.gain then return a.gain > b.gain end return a.id < b.id end)
    return out, known
end

local function Line(e)
    local name = e.link or (Try(GetItemInfo, e.id)) or ("#" .. e.id)
    return T("  %s x%d: Händler %s · Auktionshaus ca. %s nach Gebühr (%s)", name, e.count, Money(e.vendor), Money(e.net), A.Age(e.age))
end

function A:Report(all)
    local list, known = A.Compare()
    if #list == 0 then
        if all then
            ONE:Print(known > 0 and T("Nichts in deinen Taschen bringt im Auktionshaus deutlich mehr als beim Händler.")
                or T("Noch keine Auktionshaus-Preise zu deinen Sachen – im Auktionshaus suchen oder „Preise holen“."))
        end
        return 0
    end
    ONE:Print(T("Lieber ins Auktionshaus (nicht gebunden, Preise aus deinen Suchen):"))
    local show = all and #list or math.min(#list, A.SHOW)
    for i = 1, show do ONE:Print(Line(list[i])) end
    if show < #list then ONE:Print(T("  … und %d weitere: /trip ahvergleich", #list - show)) end
    if all then ONE:Print(T("Hinweis: Beim Einstellen fällt eine Anzahlung an (ca. 15 % des Händlerpreises), die du nur bei Verkauf zurückbekommst.")) end
    return #list
end

function A:OnMerchant()
    if not On() then return 0 end
    return self:Report(false)
end

-- ===== Tooltip =====
function A:OnTooltip(tooltip, data)
    if not On() or not (tooltip and tooltip.GetItem and tooltip.AddDoubleLine) then return false end
    local _, link = tooltip:GetItem()
    local unit, age = A.Price(A.ItemID(link))
    if not unit then
        if A.AddCraftLine(tooltip, link) then if tooltip.Show then tooltip:Show() end return true end
        return false
    end
    local n = (ONE.Vendor and ONE.Vendor.StackCount(data)) or 1
    local text = Money(unit * n) .. "  |cffaaaaaa(" .. A.Age(age) .. ")|r"
    tooltip:AddDoubleLine(T("Auktionshaus"), text, 1, .82, 0, 1, 1, 1)
    A.AddCraftLine(tooltip, link)
    if tooltip.Show then tooltip:Show() end
    return true
end
function A.AddCraftLine(tooltip, link)
    local line = A.CraftLine(A.ItemID(link))
    if line then tooltip:AddDoubleLine(T("Herstellen"), line, 1, .82, 0, 1, 1, 1) return true end
    return false
end

function A:OnEvent(event)
    A.Note(event)
    if event == "AUCTION_HOUSE_SHOW" then
        A.open = true
        local b = A:Button()
        A:WatchMode()
        -- automatisch holen, wenn die letzte Komplett-Abfrage aelter als 1 Stunde ist (kurz warten, bis das Fenster steht)
        if AutoOn() then
            local db = A.DB()
            if db and Now() - (db.scanAt or 0) >= A.AUTO_AGE then
                A.told = true
                -- erst anfangen, wenn man A.AUTO_WAIT Sekunden am Stueck im Kaufen-Reiter bleibt;
                -- einmal Verkaufen = in diesem Besuch nicht mehr automatisch holen
                local visit = (A.visit or 0) + 1
                A.visit = visit
                local waited = 0
                local function Try2()
                    if not A.open or A.scanning or A.visit ~= visit then return end
                    if A.Selling() or A.soldVisit == visit then
                        A.Note("auto", {at = Now(), step = "uebersprungen (Verkaufen)"})
                        return
                    end
                    waited = waited + 1
                    if waited < A.AUTO_WAIT then After(1, Try2) return end
                    ONE:Print(T("Auktionshaus-Preise sind älter als eine Stunde – Guild Trip holt sie neu (Fenster offen lassen)."))
                    A:Scan(true)
                end
                After(1, Try2)
            end
        end
        -- einmal je Sitzung sagen, wo es den Knopf gibt (Nutzer 28.11.: "ich finde den button nicht")
        if On() and not A.told then
            A.told = true
            ONE:Print(b and T("Auktionshaus-Preise: Knopf „Guild Trip: Preise holen“ unten rechts UNTER diesem Fenster (oder /trip ahpreise). Deine Suchen merkt Guild Trip sich von selbst.")
                or T("Auktionshaus-Preise holen: /trip ahpreise. Deine Suchen merkt Guild Trip sich von selbst."))
        end
    elseif event == "AUCTION_HOUSE_CLOSED" then
        A.open = false
    elseif event == "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED" or event == "AUCTION_HOUSE_BROWSE_RESULTS_ADDED" then
        A:OnBrowse()
    elseif event == "REPLICATE_ITEM_LIST_UPDATE" then
        A:ReadScan()
    end
end

-- ===== Wert eines Gegenstands (fuer Belohnungsfenster, Beutefenster, Taschen voll; 28.11.2026) =====
-- Liefert vendor (Haendler, gesamt), ah (Auktionshaus nach 5 % Gebuehr, gesamt, nil wenn unbekannt/
-- beim Aufheben gebunden/zu alt), best und where ("ah"/"vendor").
function A.Worth(link, count)
    count = math.max(1, tonumber(count) or 1)
    local id = A.ItemID(link)
    if not id then return nil end
    local V = ONE.Vendor
    local vendor = ((V and V.SellPrice and V.SellPrice(link)) or 0) * count
    local ah
    if On() then
        local fn = (C_Item and C_Item.GetItemInfo) or rawget(_G, "GetItemInfo")
        local bindType = select(14, Try(fn, link))
        local unit, age = A.Price(id)
        if unit and age <= A.MAX_AGE and bindType ~= 1 and bindType ~= 4 then ah = math.floor(unit * count * (1 - A.CUT)) end
    end
    local best, where = vendor, "vendor"
    if ah and ah > vendor then best, where = ah, "ah" end
    return {vendor = vendor, ah = ah, best = best, where = where}
end
-- kurzer Text: "2g 10s (Auktionshaus)" bzw. "35s" (Haendler); nil ohne Wert
function A.WorthText(link, count)
    local w = A.Worth(link, count)
    if not (w and w.best > 0) then return nil end
    if w.where == "ah" then return T("%s (Auktionshaus)", Money(w.best)) end
    return Money(w.best)
end

-- ===== Lohnt sich das Herstellen? (28.11.2026) =====
-- Zutaten (aus dem Berufsfenster gemerkt, ONE_Crafting) zu Auktionshaus-Preisen gegen den Wert des Ergebnisses.
-- Ergebnis je Herstellung: {cost, worth, gain, missing = Zahl Zutaten ohne Preis, n, recipe}
function A.Craft(itemID)
    local s = ONE.db and ONE.db.crafting
    local m = type(s) == "table" and type(s.make) == "table" and s.make[itemID]
    if type(m) ~= "table" or type(m.r) ~= "table" then return nil end
    local cost, missing = 0, 0
    local V = ONE.Vendor
    for _, r in ipairs(m.r) do
        local unit, age = A.Price(r[1])
        if unit and age <= A.MAX_AGE then cost = cost + unit * r[2]
        else missing = missing + 1 end
    end
    local w = A.Worth("item:" .. itemID, m.n or 1)
    local worth = w and w.best or 0
    return {cost = math.floor(cost + .5), worth = worth, gain = worth - math.floor(cost + .5), missing = missing,
        n = m.n or 1, recipe = m.recipe, where = w and w.where}
end
function A.CraftLine(itemID)
    local c = A.Craft(itemID)
    if not c or c.cost <= 0 or c.worth <= 0 then return nil end
    local gain = c.gain >= 0 and ("|cff40ff40+" .. Money(c.gain) .. "|r") or ("|cffff5050−" .. Money(-c.gain) .. "|r")
    local text = T("Zutaten ca. %s, Ergebnis ca. %s, Gewinn %s", Money(c.cost), Money(c.worth), gain)
    if c.missing > 0 then text = text .. " |cffaaaaaa" .. T("(%d Zutaten ohne Preis)", c.missing) .. "|r" end
    return text
end
-- Deine Rezepte mit dem meisten Gewinn (alle Zutaten mit Preis)
function A.BestCrafts(max)
    local s = ONE.db and ONE.db.crafting
    if type(s) ~= "table" or type(s.make) ~= "table" then return {} end
    local list = {}
    for itemID in pairs(s.make) do
        local c = A.Craft(itemID)
        if c and c.missing == 0 and c.cost > 0 and c.gain > 0 then c.itemID = itemID list[#list + 1] = c end
    end
    table.sort(list, function(a, b) if a.gain ~= b.gain then return a.gain > b.gain end return a.itemID < b.itemID end)
    for k = #list, (max or 10) + 1, -1 do list[k] = nil end
    return list
end
function A:ReportCrafts()
    local list = A.BestCrafts(10)
    if #list == 0 then
        ONE:Print(T("Noch keine Rechnung möglich: einmal das Berufsfenster öffnen und Auktionshaus-Preise holen."))
        return
    end
    ONE:Print(T("Lohnt sich zu Herstellen (Auktionshaus-Preise):"))
    for _, c in ipairs(list) do
        local name = select(2, Try((C_Item and C_Item.GetItemInfo) or rawget(_G, "GetItemInfo"), c.itemID)) or ("#" .. c.itemID)
        ONE:Print("  " .. T("%s: Zutaten %s, Ergebnis %s, Gewinn +%s", name, Money(c.cost), Money(c.worth), Money(c.gain)))
    end
end

-- ===== Taschen voll: was ist am wenigsten wert? (28.11.2026) – nur ein Hinweis, loescht nichts =====
if ONE.RegisterFeature then
    ONE:RegisterFeature("core.bagsFull", {label = "Taschen voll: am wenigsten Wertvolles nennen",
        tooltip = "Sind deine Taschen voll, nennt Guild Trip im Chat die drei Sachen, die am wenigsten wert sind (Händler oder Auktionshaus) – damit du weißt, was du wegwerfen kannst. Löscht nichts.",
        get = function() return not (ONE.db and ONE.db.bagsFull == false) end,   -- Standard AN (reiner Hinweis)
        set = function(on) if ONE.db then ONE.db.bagsFull = on and true or false end end})
end
A.BAGS_GAP = 600
function A.Cheapest(max)
    local V = ONE.Vendor
    if not (V and V.SlotInfo) then return {} end
    local C = rawget(_G, "C_Container") or {}
    local slots = C.GetContainerNumSlots or rawget(_G, "GetContainerNumSlots")
    local infoFn = (C_Item and C_Item.GetItemInfoInstant) or rawget(_G, "GetItemInfoInstant")
    local byID = {}
    for bag = 0, 4 do
        for slot = 1, Try(slots, bag) or 0 do
            local info = V.SlotInfo(bag, slot)
            local link = type(info) == "table" and info.hyperlink
            local id = link and (info.itemID or A.ItemID(link))
            if id and not info.hasNoValue then
                local classID = select(6, Try(infoFn, id))
                if classID ~= 12 then   -- Quest-Gegenstaende nie
                    local e = byID[id]
                    if not e then e = {id = id, link = link, count = 0} byID[id] = e end
                    e.count = e.count + (info.stackCount or 1)
                end
            end
        end
    end
    local list = {}
    for _, e in pairs(byID) do
        local w = A.Worth(e.link, e.count)
        if w and w.best > 0 then e.worth, e.where = w.best, w.where list[#list + 1] = e end
    end
    table.sort(list, function(a, b) if a.worth ~= b.worth then return a.worth < b.worth end return a.id < b.id end)
    for k = #list, (max or 3) + 1, -1 do list[k] = nil end
    return list
end
function A:OnBags()
    if ONE.FeatureOn and not ONE:FeatureOn("core.bagsFull") then return end
    local G = ONE.ns and ONE.ns.leveling and ONE.ns.leveling.Guide
    local free = G and G.FreeBagSlots and G.FreeBagSlots()
    if free == nil then
        local C = rawget(_G, "C_Container") or {}
        local fn = C.GetContainerNumFreeSlots or rawget(_G, "GetContainerNumFreeSlots")
        free = 0
        for bag = 0, 4 do
            local n, kind = Try(fn, bag)
            if type(n) == "number" and (not kind or kind == 0) then free = free + n end
        end
    end
    local full = free == 0
    if full and not A.wasFull and Now() - (A.bagsToldAt or 0) >= A.BAGS_GAP then
        local list = A.Cheapest(3)
        if #list > 0 then
            A.bagsToldAt = Now()
            local parts = {}
            for _, e in ipairs(list) do
                parts[#parts + 1] = e.link .. (e.count > 1 and (" x" .. e.count) or "") .. " (" .. Money(e.worth) .. ")"
            end
            ONE:Print(T("Taschen voll – am wenigsten wert: %s", table.concat(parts, ", ")))
        end
    end
    A.wasFull = full
end

-- ===== Mit der Gilde teilen (Nutzer 28.11.2026: "teilen ist ausdruecklich erwuenscht") =====
-- Praefix ONEAH1, nur Gilden-Addon-Kanal, nur Preise (Weltwissen, kein Personenbezug). Nachrichten:
--   H|zeit|anzahl          Beginn einer Preisliste (zeit = Zeitpunkt der Abfrage)
--   P|zeit|id:preis,...    Preise (Zahlen zur Basis 36, Stuecke <= 230 Zeichen)
--   REQ|zeit               "Wer hat Preise, die neuer sind als zeit?" (nach dem Einloggen)
-- Neuere Preise gewinnen immer (A.Record). Beim Empfang wird nichts gemeldet, /trip ahstatus zaehlt mit.
local Share = {prefix = "ONEAH1", queue = {}, chunk = 230, FRESH = 6 * 3600}
A.Share = Share
if ONE.RegisterFeature then
    ONE:RegisterFeature("core.ahShare", {label = "Auktionshaus-Preise mit der Gilde teilen",
        tooltip = "Schickt deine geholten Preise an Gildenmitglieder mit Guild Trip und übernimmt ihre, wenn sie neuer sind. So hat jeder aktuelle Preise, auch wer selten am Auktionshaus ist. Nur Preise, keine Namen.",
        get = function() return not (ONE.db and ONE.db.ahShare == false) end,   -- Standard AN (Nutzer 28.11.2026)
        set = function(on) if ONE.db then ONE.db.ahShare = on and true or false end end})
end
local function ShareOn() return On() and not (ONE.FeatureOn and not ONE:FeatureOn("core.ahShare")) end
local DIGITS = "0123456789abcdefghijklmnopqrstuvwxyz"
function Share.To36(n)
    n = math.floor(n)
    if n <= 0 then return "0" end
    local out = ""
    while n > 0 do
        local d = n % 36
        out = DIGITS:sub(d + 1, d + 1) .. out
        n = math.floor(n / 36)
    end
    return out
end
local function Me()
    local n = Try(UnitName, "player")
    return type(n) == "string" and n or "?"
end
local function Same(a, b)
    if type(a) ~= "string" or type(b) ~= "string" then return false end
    return (a:match("^[^-]+") or a):lower() == (b:match("^[^-]+") or b):lower()
end
function Share:Send(msg)
    local CI = rawget(_G, "C_ChatInfo")
    if not (CI and type(CI.SendAddonMessage) == "function") then return false end
    if not (rawget(_G, "IsInGuild") and Try(IsInGuild)) then return false end
    self.queue[#self.queue + 1] = msg
    if not self.ticker and C_Timer and type(C_Timer.NewTicker) == "function" then
        -- hoechstens 2–3 Nachrichten je Sekunde (der Gildenkanal drosselt sonst)
        self.ticker = C_Timer.NewTicker(.4, function()
            local m = table.remove(Share.queue, 1)
            if m then Try(CI.SendAddonMessage, Share.prefix, m, "GUILD") end
            if #Share.queue == 0 and Share.ticker then Share.ticker:Cancel() Share.ticker = nil end
        end)
    elseif not self.ticker then
        while #self.queue > 0 do Try(CI.SendAddonMessage, self.prefix, table.remove(self.queue, 1), "GUILD") end
    end
    return true
end
-- Preise mit genau diesem Zeitpunkt schicken (eine Komplett-Abfrage bzw. eine Suche)
function Share:SendPrices(when, ids)
    if not ShareOn() then return 0 end
    local db = A.DB()
    if not db then return 0 end
    local list = {}
    if ids then
        for _, id in ipairs(ids) do local p = db.prices[id] if p then list[#list + 1] = id end end
    else
        for id, p in pairs(db.prices) do if p[2] == when then list[#list + 1] = id end end
    end
    if #list == 0 then return 0 end
    table.sort(list)
    local stamp = Share.To36(when)
    self:Send("H|" .. stamp .. "|" .. #list)
    local parts, length, sent = {}, 0, 0
    for _, id in ipairs(list) do
        local piece = Share.To36(id) .. ":" .. Share.To36(db.prices[id][1])
        if length + #piece + 1 > self.chunk and #parts > 0 then
            self:Send("P|" .. stamp .. "|" .. table.concat(parts, ","))
            sent = sent + #parts
            parts, length = {}, 0
        end
        parts[#parts + 1] = piece
        length = length + #piece + 1
    end
    if #parts > 0 then self:Send("P|" .. stamp .. "|" .. table.concat(parts, ",")) sent = sent + #parts end
    return sent
end
function Share:Receive(prefix, msg, channel, sender)
    if prefix ~= self.prefix or channel ~= "GUILD" or type(msg) ~= "string" or type(sender) ~= "string" then return end
    if Same(sender, Me()) or #msg > 255 or not ShareOn() then return end
    local kind, a, b = msg:match("^(%u+)|([^|]*)|?(.*)$")
    local when = a and tonumber(a, 36)
    if not (kind and when) then return end
    if when > Now() + 600 then return end   -- Uhr in der Zukunft: nicht glauben
    if kind == "H" then
        self.heard = math.max(self.heard or 0, when)
    elseif kind == "P" then
        local n = 0
        for id, price in b:gmatch("(%w+):(%w+)") do
            id, price = tonumber(id, 36), tonumber(price, 36)
            if id and price and id > 0 and id < 10000000 and price > 0 and price < 1000000000 and A.Record(id, price, when) then n = n + 1 end
        end
        if n > 0 then
            A.Note("guildPrices", (((A.DB() or {}).diag or {}).guildPrices or 0) + n)
            local db = A.DB()
            if db and when > (db.guildAt or 0) then db.guildAt = when end
        end
    elseif kind == "REQ" then
        -- nur antworten, wer deutlich neuere Preise hat; wer zuerst sendet, gewinnt (die anderen hoeren "H" und lassen es)
        local db = A.DB()
        local mine = db and db.scanAt or 0
        if mine > when + 600 and Now() - mine < self.FRESH then
            self.heard = 0
            After(3 + math.random() * 12, function()
                if (Share.heard or 0) >= mine then return end
                Share:SendPrices(mine)
            end)
        end
    end
end
function Share:Initialize()
    local CI = rawget(_G, "C_ChatInfo")
    if not (CI and type(CI.RegisterAddonMessagePrefix) == "function") then return end
    Try(CI.RegisterAddonMessagePrefix, self.prefix)
    local f = CreateFrame("Frame")
    pcall(f.RegisterEvent, f, "CHAT_MSG_ADDON")
    f:SetScript("OnEvent", function(_, _, prefix, msg, channel, sender)
        if prefix == Share.prefix then pcall(Share.Receive, Share, prefix, msg, channel, sender) end
    end)
    -- nach dem Einloggen einmal fragen, ob jemand neuere Preise hat
    After(60 + math.random() * 60, function()
        if not ShareOn() then return end
        local db = A.DB()
        local have = math.max(db and db.scanAt or 0, db and db.guildAt or 0)
        if Now() - have > 3600 then Share:Send("REQ|" .. Share.To36(have)) end
    end)
end

function A.StatusLines()
    local db = A.DB() or {}
    local n = 0
    for _ in pairs(db.prices or {}) do n = n + 1 end
    local d = db.diag or {}
    local sc = d.scan
    local out = {T("Gemerkte Preise: %d", n),
        T("Ereignisse: Auktionshaus geöffnet %d, Suchergebnisse %d, Komplett-Liste %d",
            d.AUCTION_HOUSE_SHOW or 0, (d.AUCTION_HOUSE_BROWSE_RESULTS_UPDATED or 0) + (d.AUCTION_HOUSE_BROWSE_RESULTS_ADDED or 0),
            d.REPLICATE_ITEM_LIST_UPDATE or 0)}
    if type(sc) == "table" then
        out[#out + 1] = T("Letzte Komplett-Abfrage: %s, %d Angebote im Spiel, %d gelesen, %d gemerkt",
            T(sc.step or "?"), sc.total or 0, sc.offers or 0, sc.items or 0)
    end
    if d.guildPrices then out[#out + 1] = T("Von der Gilde erhalten: %d Preise", d.guildPrices) end
    if d.error then out[#out + 1] = T("Letzter Fehler: %s", tostring(d.error)) end
    return out
end
function A:Status()
    ONE:Print(T("Auktionshaus-Preise:"))
    for _, l in ipairs(A.StatusLines()) do ONE:Print("  " .. l) end
end

function A:Initialize()
    if self.started then return end
    self.started = true
    if ONE.RegisterSlash then
        ONE:RegisterSlash("ahpreise", function() A:Scan() end, T("Alle Auktionshaus-Preise holen (am Auktionshaus)"))
        ONE:RegisterSlash("herstellen", function() A:ReportCrafts() end, T("Welche deiner Rezepte sich lohnen (Auktionshaus-Preise)"))
        ONE:RegisterSlash("ahstatus", function() A:Status() end, T("Stand der Auktionshaus-Preise (Fehlersuche)"))
        ONE:RegisterSlash("ahvergleich", function() A:Report(true) end, T("Zeigen, was im Auktionshaus mehr bringt als beim Händler"))
    end
    local f = CreateFrame("Frame")
    for _, e in ipairs({"AUCTION_HOUSE_SHOW", "AUCTION_HOUSE_CLOSED", "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED",
        "AUCTION_HOUSE_BROWSE_RESULTS_ADDED", "REPLICATE_ITEM_LIST_UPDATE"}) do
        pcall(f.RegisterEvent, f, e)
    end
    f:SetScript("OnEvent", function(_, event) pcall(A.OnEvent, A, event) end)
    pcall(Share.Initialize, Share)
    -- Taschen voll: gebuendelt pruefen (BAG_UPDATE kommt in Schauern)
    local bags = CreateFrame("Frame")
    pcall(bags.RegisterEvent, bags, "BAG_UPDATE_DELAYED")
    bags:SetScript("OnEvent", function()
        if A.bagsPending then return end
        A.bagsPending = true
        After(.5, function() A.bagsPending = nil pcall(A.OnBags, A) end)
    end)
end
