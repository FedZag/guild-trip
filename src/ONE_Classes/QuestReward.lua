-- Guild Trip: Hinweise im Belohnungsfenster beim Quest-Abgeben (Wunsch 28.11.2026).
-- Im Pergament: unter "Belohnung waehlen" ein Satz, welche du nehmen solltest und warum – oder welche am meisten
-- Gold bringt; unter jedem Belohnungsnamen besser/schlechter/nicht nutzbar + Preis (dunkle Farben).
-- Waehlt NIE selbst aus (Quest-Belohnungen nie automatisch). Bewertung = Gear:Judge (wie im Tooltip).
local _, classes = ...
local ONE = _G.ProjectONE
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end

local QR = {}
classes.QuestReward = QR

local function Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local r = (function(...) return {n = select("#", ...), ...} end)(pcall(fn, ...))
    if not r[1] then return nil end
    return unpack(r, 2, math.max(2, r.n))
end

-- Verkaufspreis (Kupfer) je Stueck; nil = noch nicht geladen
function QR.SellPrice(link)
    local fn = (C_Item and C_Item.GetItemInfo) or rawget(_G, "GetItemInfo")
    local name, _, _, _, _, _, _, _, _, _, price = Call(fn, link)
    if not name then return nil end
    return tonumber(price) or 0
end

-- Bewertet die Auswahl. choices = {{link=, count=, name=}, ...}
-- Ergebnis je Eintrag: r (Gear:Judge), sell (gesamt), learn; dazu best (Index) und gold (Index)
function QR.Evaluate(choices, p, def, build)
    local Gear = classes.Gear
    local out = {list = {}, missing = false}
    local bestScore, bestGold = nil, 0
    for i, c in ipairs(choices) do
        local e = {name = c.name, link = c.link}
        if c.link and Gear and def then
            local ok, r = pcall(Gear.Judge, Gear, c.link, p, def, build)
            e.r = ok and r or nil
            e.learn = Gear.WeaponToLearn and Gear.WeaponToLearn(c.link, p.classFile)
        end
        local price = c.link and QR.SellPrice(c.link)
        if price == nil then out.missing = true end
        e.sell = (price or 0) * math.max(1, tonumber(c.count) or 1)
        -- im Auktionshaus mehr wert (nicht beim Aufheben gebunden, Preis frisch)? Dann zaehlt das
        local A = ONE.Auction
        local w = c.link and A and A.Worth and A.Worth(c.link, c.count)
        if w and w.ah and w.ah > e.sell then e.sell, e.ah = w.ah, true end
        if e.sell > bestGold then bestGold, out.gold = e.sell, i end
        local v = e.r and e.r.verdict
        if v == "better" or v == "new" then
            -- frei gebliebener Platz zaehlt voll, sonst der Gewinn gegenueber dem Getragenen. Waffen, die du erst
            -- beim Waffenmeister lernen musst, nur wenn nichts sofort Nutzbares besser ist (Nutzer 05.12.2026: mit
            -- Fertigkeit 1 verfehlt man anfangs staendig – die sofort nutzbare Waffe geht vor)
            local score = (v == "new" and 1000 or 0) + (e.r.diff or 0) - (e.learn and 100000 or 0)
            if not bestScore or score > bestScore then bestScore, out.best = score, i end
        end
        out.list[i] = e
    end
    return out
end

-- Kurze Zeile unter dem Namen
-- zweiter Wert = kurze Fassung fuer schmale Knoepfe: nur der Preis, in der Farbe des Urteils
-- (Spielbild 30.11.2026: "Schlechter · 8s 92c" brach unter den Knopf um)
-- dunkle Farben fuer das helle Pergament (Spielbild 02.12.: helles Gelb/Gruen schlecht lesbar)
local C = {green = "1f6b1f", red = "9b1c1c", grey = "5c4c3c", gold = "7a5200"}
QR.COLORS = C
-- die Zeile unter dem Namen steht IM dunklen Namensfeld des Knopfs (Spielbild 05.12.2026: sie rutschte unter den
-- Knopf auf das Pergament und ueber die naechste Reihe) – dort helle Farben wie Blizzards Namen
local L = {green = "40ff40", red = "ff6060", grey = "c8c8c8", gold = "ffd100"}
QR.TAG_COLORS = L
function QR.Tag(e, isBest, isGold)
    local C = L
    local VERDICT_COLOR = {better = C.green, new = C.green, worse = C.red, same = C.grey, cannot = C.grey}
    local v = e.r and e.r.verdict
    local text
    if isBest then text = "|cff" .. C.green .. T("Nimm das") .. "|r"
    elseif (v == "better" or v == "new") and e.learn then text = "|cff" .. C.gold .. T("Erst lernen") .. "|r"
    elseif v == "better" or v == "new" then text = "|cff" .. C.green .. T("Besser für dich") .. "|r"
    elseif v == "worse" then text = "|cff" .. C.red .. T("Schlechter") .. "|r"
    elseif v == "same" then text = "|cff" .. C.grey .. T("Etwa gleich") .. "|r"
    elseif v == "cannot" then text = "|cff" .. C.grey .. T("Nicht nutzbar") .. "|r"
    end
    local short = text
    if e.sell and e.sell > 0 then
        local plain = QR.Money(e.sell) .. (e.ah and (" " .. T("AH")) or "")
        local m = isGold and ("|cff" .. C.gold .. plain .. "|r") or plain
        local color = isBest and C.green or VERDICT_COLOR[v or ""]
        short = color and ("|cff" .. color .. plain .. "|r") or m
        text = text and (text .. " · " .. m) or m
    end
    return text, short
end

function QR.Money(copper)
    local Tr = classes.Trainer
    if Tr and Tr.Money then return Tr.Money(copper) end
    return tostring(copper) .. "c"
end

-- Der Satz ueber den Belohnungen
function QR.Summary(ev)
    local best = ev.best and ev.list[ev.best]
    local gold = ev.gold and ev.list[ev.gold]
    local lines = {}
    if best then
        local why = classes.Gear and classes.Gear.MainReason and best.r.verdict == "better" and classes.Gear.MainReason(best.r)
        local text = best.r.verdict == "new" and T("Guild Trip: Nimm %s – der Platz ist bei dir noch frei", best.name or "?")
            or T("Guild Trip: Nimm %s – besser für dich", best.name or "?")
        if why then text = text .. ": " .. why end
        if best.r.partnerName then text = text .. " " .. T("(zusammen mit %s aus deiner Tasche)", best.r.partnerName) end
        -- "pro Sek." endet schon mit Punkt: keinen zweiten anhaengen (Spielbild 05.12.2026 "Sek..")
        if best.learn then text = text:gsub("%.$", "") .. ". " .. T("%s musst du erst beim Waffenmeister lernen", T(best.learn.name)) end
        lines[1] = "|cff" .. C.green .. text .. "|r"
        if gold and ev.gold ~= ev.best then
            lines[2] = "|cff" .. C.grey .. T("Am meisten Gold: %s (%s)", gold.name or "?", QR.Money(gold.sell)
                .. (gold.ah and (" " .. T("im Auktionshaus")) or "")) .. "|r"
        end
    elseif gold then
        lines[1] = "|cff" .. C.gold .. (gold.ah
            and T("Guild Trip: Nichts davon ist besser für dich – %s bringt im Auktionshaus am meisten (ca. %s nach Gebühr)", gold.name or "?", QR.Money(gold.sell))
            or T("Guild Trip: Nichts davon ist besser für dich – %s bringt beim Händler am meisten (%s)", gold.name or "?", QR.Money(gold.sell))) .. "|r"
    end
    if #lines == 0 then return nil end
    return table.concat(lines, "\n")
end

-- ---------------------------------------------------------------- Anzeige
-- Im Pergament (Nutzer 02.12.2026: "gerne gleich gut leserlich im pergament mit drin"). Blizzard baut das
-- Belohnungs-Layout NACH dem Ereignis noch einmal auf – fruehere Eingriffe (0.9.1/0.9.2) wurden ueberschrieben
-- (Satz unter den Knoepfen, Namen umgebrochen). Darum jetzt NACH Blizzards Aufbau: Nachhaken an
-- QuestInfo_Display (nur fuer das Abgabe-Fenster), dazu weiter das Ereignis als Rueckfall.

local function Button(i)
    local frame = rawget(_G, "QuestInfoFrame")
    local fn = rawget(_G, "QuestInfo_GetRewardButton")
    if fn and frame and frame.rewardsFrame then
        local b = Call(fn, frame.rewardsFrame, i)
        if b then return b end
    end
    return rawget(_G, "QuestInfoRewardsFrameQuestInfoItem" .. i)
end

local function ChooseText()
    local rf = rawget(_G, "QuestInfoRewardsFrame")
    return rf and rf.ItemChooseText or rawget(_G, "QuestInfoItemChooseText"), rf
end

-- alles wieder wie Blizzard es gebaut hat (die Knoepfe teilt sich auch das Questlog)
function QR:Restore()
    for b in pairs(self.touched or {}) do
        if b.oneTag then b.oneTag:Hide() end
        if b.oneCoin then b.oneCoin:Hide() end
        if b.oneCheck then b.oneCheck:Hide() end
        if b.oneName and b.Name then
            b.Name:ClearAllPoints()
            for _, pt in ipairs(b.oneName.points) do b.Name:SetPoint(unpack(pt)) end
            if b.Name.SetMaxLines and b.oneName.lines then b.Name:SetMaxLines(b.oneName.lines) end
            if b.Name.SetJustifyV and b.oneName.jv then b.Name:SetJustifyV(b.oneName.jv) end
            if b.Name.SetHeight and b.oneName.h then b.Name:SetHeight(b.oneName.h) end
            b.oneName = nil
        end
    end
    self.touched = {}
    for _, m in ipairs(self.moved or {}) do
        m.b:ClearAllPoints()
        for _, pt in ipairs(m.points) do m.b:SetPoint(unpack(pt)) end
    end
    -- nur zuruecknehmen, was noch von uns ist (hat Blizzard neu aufgebaut, steht dort schon das Original)
    local ct, rf = ChooseText()
    if ct and self.chooseOrig and ct.GetText and ct:GetText() == self.chooseSet then
        pcall(ct.SetText, ct, self.chooseOrig)
        if self.chooseHeight and ct.SetHeight then pcall(ct.SetHeight, ct, self.chooseHeight) end
    end
    if rf and self.addedHeight and rf.GetHeight and rf:GetHeight() == self.rfSet then
        pcall(rf.SetHeight, rf, rf:GetHeight() - self.addedHeight)
    end
    self.chooseOrig, self.chooseSet, self.chooseHeight, self.addedHeight, self.rfSet, self.moved = nil, nil, nil, nil, nil, nil
end

local function Mark(b, key, texture, point)
    if not b[key] then
        b[key] = b:CreateTexture(nil, "OVERLAY", nil, 7)
        b[key]:SetSize(16, 16)
        b[key]:SetTexture(texture)
    end
    local icon = b.Icon or (b.GetName and b:GetName() and rawget(_G, b:GetName() .. "IconTexture"))
    b[key]:ClearAllPoints()
    b[key]:SetPoint(point, icon or b, point, point:find("LEFT") and -3 or 3, 3)
    b[key]:Show()
end

function QR:Decorate(b, tag, isGold, short, isBest)
    if not (b and b.CreateFontString) then return end
    self.touched[b] = true
    local name = b.Name or (b.GetName and b:GetName() and rawget(_G, b:GetName() .. "Name"))
    if name and not b.oneName then
        b.Name = b.Name or name
        local pts = {}
        for k = 1, (name.GetNumPoints and name:GetNumPoints() or 0) do pts[k] = {name:GetPoint(k)} end
        b.oneName = {points = pts, lines = name.GetMaxLines and name:GetMaxLines() or nil,
            jv = name.GetJustifyV and name:GetJustifyV() or nil, h = name.GetHeight and name:GetHeight() or nil}
    end
    if not b.oneTag then
        b.oneTag = b:CreateFontString(nil, "OVERLAY", "GTFont_GameFontHighlightSmall")
        b.oneTag:SetJustifyH("LEFT")
        -- hell im dunklen Namensfeld, mit Schatten wie Blizzards Namen
        if b.oneTag.SetTextColor then b.oneTag:SetTextColor(.9, .9, .9) end
        if b.oneTag.SetShadowColor then b.oneTag:SetShadowColor(0, 0, 0, 1) end
        if ONE.Fit and ONE.Fit.Line then pcall(ONE.Fit.Line, ONE.Fit, b.oneTag)
        elseif b.oneTag.SetMaxLines then b.oneTag:SetMaxLines(1) end
    end
    local icon = b.Icon or (b.GetName and b:GetName() and rawget(_G, b:GetName() .. "IconTexture"))
    if name then
        -- Name auf eine Zeile oben, darunter unsere Zeile (voller Name steht im Tooltip)
        name:ClearAllPoints()
        if icon then name:SetPoint("TOPLEFT", icon, "TOPRIGHT", 8, -2) else name:SetPoint("TOPLEFT", b, "TOPLEFT", 48, -2) end
        name:SetPoint("RIGHT", b, "RIGHT", -4, 0)
        if name.SetMaxLines then name:SetMaxLines(1) end
        -- Blizzards Namensfeld ist so hoch wie der Knopf und mittig ausgerichtet: oben ausrichten und auf eine
        -- Zeile kuerzen, sonst haengt unsere Zeile unter dem Knopf (Spielbild 05.12.2026)
        local size = name.GetFont and select(2, name:GetFont()) or nil
        size = tonumber(size) or 12
        if name.SetJustifyV then name:SetJustifyV("TOP") end
        if name.SetHeight then name:SetHeight(size + 2) end
        b.oneTag:ClearAllPoints()
        b.oneTag:SetPoint("TOPLEFT", name, "TOPLEFT", 0, -(size + 3))
        b.oneTag:SetPoint("RIGHT", b, "RIGHT", -4, 0)
    else
        b.oneTag:ClearAllPoints()
        b.oneTag:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 48, 3)
    end
    b.oneTag:SetText(tag or "")
    -- passt die Zeile nicht: kurze Fassung (nur Preis in Urteilsfarbe)
    local room = b.GetWidth and (b:GetWidth() or 0) - 50 or 0
    if short and room > 0 and b.oneTag.GetStringWidth and (b.oneTag:GetStringWidth() or 0) > room then
        b.oneTag:SetText(short)
    end
    b.oneTag:SetShown(tag ~= nil)
    if isBest then Mark(b, "oneCheck", "Interface\\RaidFrame\\ReadyCheck-Ready", "TOPRIGHT")
    elseif b.oneCheck then b.oneCheck:Hide() end
    if isGold then Mark(b, "oneCoin", "Interface\\MoneyFrame\\UI-GoldIcon", "TOPLEFT")
    elseif b.oneCoin then b.oneCoin:Hide() end
end

-- Satz unter "Belohnung waehlen"; Textfeld waechst mit, Knoepfe darunter
function QR:PlaceSummary(text, n)
    local ct, rf = ChooseText()
    if not (text and ct and ct.GetText and ct.SetText) then return end
    local orig = ct:GetText() or ""
    local h0 = ct.GetStringHeight and ct:GetStringHeight() or 0
    self.chooseOrig = orig
    self.chooseSet = orig .. "\n" .. text
    ct:SetText(self.chooseSet)
    local h1 = ct.GetStringHeight and ct:GetStringHeight() or h0
    if ct.GetHeight and ct.SetHeight and h1 > h0 then
        self.chooseHeight = ct:GetHeight()
        ct:SetHeight(math.max(self.chooseHeight or 0, h1))
    end
    if rf and rf.GetHeight and rf.SetHeight and h1 > h0 then
        self.addedHeight = h1 - h0
        rf:SetHeight(rf:GetHeight() + self.addedHeight)
        self.rfSet = rf:GetHeight()
    end
    -- haengen die Knoepfe nicht am Text, alle um die Ueberlappung nach unten schieben
    -- (Knoepfe, die an einem anderen Belohnungs-Knopf haengen, wandern von selbst mit)
    local list, isChoice = {}, {}
    for i = 1, n do local b = Button(i) if b then list[#list + 1] = b isChoice[b] = true end end
    local bottom = ct.GetBottom and ct:GetBottom()
    local top = list[1] and list[1].GetTop and list[1]:GetTop()
    if not (top and bottom and top > bottom - 2) then return end
    local delta = top - bottom + 5
    self.moved = {}
    for _, b in ipairs(list) do
        local pts, own = {}, true
        for k = 1, (b.GetNumPoints and b:GetNumPoints() or 0) do
            pts[k] = {b:GetPoint(k)}
            if isChoice[pts[k][2]] then own = false end
        end
        if own and #pts > 0 and b.ClearAllPoints then
            self.moved[#self.moved + 1] = {b = b, points = pts}
            b:ClearAllPoints()
            for _, pt in ipairs(pts) do b:SetPoint(pt[1], pt[2], pt[3], pt[4] or 0, (pt[5] or 0) - delta) end
        end
    end
    if rf and rf.GetHeight and rf.SetHeight then
        self.addedHeight = (self.addedHeight or 0) + delta
        rf:SetHeight(rf:GetHeight() + delta)
        self.rfSet = rf:GetHeight()
    end
end

function QR:Apply(try)
    self:Restore()
    if ONE.FeatureOn and not ONE:FeatureOn("classes.questReward") then return end
    local n = Call(GetNumQuestChoices) or 0
    if n < 2 then return end
    local choices = {}
    for i = 1, n do
        local name, _, count = Call(GetQuestItemInfo, "choice", i)
        choices[i] = {name = name, count = count, link = Call(GetQuestItemLink, "choice", i)}
    end
    local store = ONE.db and ONE.db.classGuide or {}
    local p = classes.Player:Read(store.spec)
    local def = classes.Data.classes[p.classFile or ""]
    local build = def and classes.Data:Build(def, p.spec, p.situation)
    local ev = QR.Evaluate(choices, p, def, build)
    for i, e in ipairs(ev.list) do
        local tag, short = QR.Tag(e, ev.best == i, ev.gold == i and n > 1)
        self:Decorate(Button(i), tag, ev.gold == i, short, ev.best == i)
    end
    self:PlaceSummary(QR.Summary(ev), n)
    -- Gegenstaende noch nicht geladen: gleich noch einmal (hoechstens 3x)
    if ev.missing and (try or 0) < 3 and C_Timer and C_Timer.After then
        C_Timer.After(.5, function() if QR.open then QR:Apply((try or 0) + 1) end end)
    end
end

function QR:Initialize()
    if self.frame or not CreateFrame then return end
    self.touched = {}
    local f = CreateFrame("Frame")
    self.frame = f
    pcall(f.RegisterEvent, f, "QUEST_COMPLETE")
    pcall(f.RegisterEvent, f, "QUEST_FINISHED")
    local function Go() if QR.open then pcall(QR.Apply, QR) end end
    -- nach JEDEM Aufbau durch Blizzard noch einmal (nur das Abgabe-Fenster, nicht das Questlog)
    if type(hooksecurefunc) == "function" and type(rawget(_G, "QuestInfo_Display")) == "function" then
        hooksecurefunc("QuestInfo_Display", function(_, parent)
            local panel = rawget(_G, "QuestFrameRewardPanel")
            if QR.open and (parent == nil or panel == nil or parent == panel) then Go() end
        end)
    end
    f:SetScript("OnEvent", function(_, event)
        if event == "QUEST_FINISHED" then QR.open = nil pcall(QR.Restore, QR) return end
        QR.open = true
        if C_Timer and C_Timer.After then C_Timer.After(0, Go) else Go() end
    end)
end
