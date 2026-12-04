-- Guild Trip: Rueckmeldung direkt aus dem Spiel (Nutzer 30.11.2026: "vorausgesetzt, die Beschreibung liest
-- ueberhaupt jemand"). /trip feedback oeffnet ein Fenster; der Text geht per Addon-Nachricht an den Guild-Trip-
-- Entwickler, sobald er in DEINER Gilde online ist (er meldet sich mit "HELLO" auf ONECLS1, wie bei den Zauberdaten).
-- Bis dahin wartet die Nachricht (db.feedbackQueue). Der Entwickler bestaetigt den Empfang ("OK:<id>").
-- Mit Namen (es ist ein Fluestern an den Entwickler) – das sagt das Fenster vorher.
local _, ONE = ...
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end

local FB = {prefix = "ONEFB1", helloPrefix = "ONECLS1", chunk = 220, MAX = 600, DEV_FRESH = 600, gap = .4}
ONE.Feedback = FB

local function Try(fn, ...)
    if type(fn) ~= "function" then return nil end
    local r = (function(...) return {n = select("#", ...), ...} end)(pcall(fn, ...))
    if r[1] then return unpack(r, 2, math.max(2, r.n)) end
    return nil
end
local function Now() return Try(rawget(_G, "time")) or 0 end
local function Queue()
    if not ONE.db then return {} end
    ONE.db.feedbackQueue = type(ONE.db.feedbackQueue) == "table" and ONE.db.feedbackQueue or {}
    return ONE.db.feedbackQueue
end
FB.Queue = Queue

-- Text bereinigen: keine Trennzeichen der Nachrichten, hoechstens MAX Zeichen
function FB.Clean(text)
    text = tostring(text or ""):gsub("|", "/"):gsub("\r", ""):gsub("^%s+", ""):gsub("%s+$", "")
    if #text > FB.MAX then text = text:sub(1, FB.MAX) end
    return text
end

-- In die Warteschlange; sofort senden, wenn der Entwickler gerade bekannt ist
function FB:Submit(text)
    text = FB.Clean(text)
    if text == "" then return false end
    local q = Queue()
    local id = ("%x"):format(Now() % 1048576) .. ("%x"):format(math.random(0, 4095))
    q[#q + 1] = {id = id, t = Now(), text = text, v = ONE.version}
    if self:DevOnline() then
        self:Flush()
        ONE:Print(T("Danke! Deine Rückmeldung ist unterwegs zum Guild-Trip-Entwickler."))
    else
        ONE:Print(T("Danke! Gerade ist kein Guild-Trip-Entwickler in deiner Gilde online – die Rückmeldung wird geschickt, sobald der Entwickler da ist."))
    end
    return true
end

function FB:DevOnline()
    return self.dev ~= nil and Now() - (self.devSeen or 0) < self.DEV_FRESH
end

local function Send(msg, target)
    local CI = rawget(_G, "C_ChatInfo")
    if not (CI and type(CI.SendAddonMessage) == "function") then return false end
    return Try(CI.SendAddonMessage, FB.prefix, msg, "WHISPER", target) ~= nil or true
end
-- alle wartenden Rueckmeldungen an den Entwickler (in Stuecken, mit kleiner Pause)
function FB:Flush()
    if not self:DevOnline() or self.sending then return end
    local q = Queue()
    if #q == 0 then return end
    local msgs = {}
    for _, e in ipairs(q) do
        if not e.sent or Now() - e.sent > 300 then
            e.sent = Now()
            local payload = (e.v or "?") .. "\n" .. e.text
            local parts = {}
            for i = 1, #payload, self.chunk do parts[#parts + 1] = payload:sub(i, i + self.chunk - 1) end
            msgs[#msgs + 1] = ("H:%s:%d"):format(e.id, #parts)
            for i, p in ipairs(parts) do msgs[#msgs + 1] = ("C:%s:%d:%s"):format(e.id, i, p) end
        end
    end
    if #msgs == 0 then return end
    self.sending = true
    local dev, i = self.dev, 0
    local function Step()
        i = i + 1
        if not msgs[i] then FB.sending = nil return end
        Send(msgs[i], dev)
        if C_Timer and C_Timer.After then C_Timer.After(FB.gap, Step) else Step() end
    end
    Step()
end

local function Same(a, b)
    if type(a) ~= "string" or type(b) ~= "string" then return false end
    return (a:match("^[^-]+") or a):lower() == (b:match("^[^-]+") or b):lower()
end
function FB:Receive(prefix, msg, channel, sender)
    if type(msg) ~= "string" or type(sender) ~= "string" then return end
    if prefix == self.helloPrefix and msg == "HELLO" and channel == "GUILD" then
        self.dev, self.devSeen = sender, Now()
        self:Flush()
    elseif prefix == self.prefix and channel == "WHISPER" then
        local id = msg:match("^OK:(%w+)$")
        if id and Same(sender, self.dev) then
            local q = Queue()
            for k = #q, 1, -1 do if q[k].id == id then table.remove(q, k) end end
            ONE:Print(T("Deine Rückmeldung ist beim Guild-Trip-Entwickler angekommen. Danke!"))
        end
    end
end

-- ===== Fenster =====
function FB:Open()
    local f = self.frame or self:Build()
    f.edit:SetText("")
    f:Show()
    f.edit:SetFocus()
end
function FB:Build()
    local glass = ONE.Glass and ONE.Glass.Active and ONE.Glass:Active() and ONE.Themes and ONE.Themes.RegisterWindow
    local ok, f
    if not glass then ok, f = pcall(CreateFrame, "Frame", "GuildTripFeedback", UIParent, "BasicFrameTemplateWithInset") end
    if not ok or not f then f = CreateFrame("Frame", "GuildTripFeedback", UIParent) end
    f:SetSize(460, 300)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    if type(UISpecialFrames) == "table" then table.insert(UISpecialFrames, "GuildTripFeedback") end
    local title = rawget(f, "TitleText")
    if type(title) ~= "table" then
        title = f:CreateFontString(nil, "OVERLAY", "GTFont_GameFontNormal")
        title:SetPoint("TOP", 0, -8)
    end
    title:SetText(T("Guild Trip – Rückmeldung"))
    local hint = f:CreateFontString(nil, "OVERLAY", "GTFont_GameFontHighlightSmall")
    hint:SetPoint("TOPLEFT", 16, -34)
    hint:SetPoint("TOPRIGHT", -16, -34)
    hint:SetJustifyH("LEFT")
    if hint.SetWordWrap then hint:SetWordWrap(true) end
    hint:SetText(T("Fehler, Wunsch oder Idee? Ein paar Sätze reichen. Die Nachricht geht mit deinem Namen an den Guild-Trip-Entwickler, sobald der Entwickler in deiner Gilde online ist. Andere Gilden: bitte als Kommentar auf CurseForge."))
    local box = CreateFrame("Frame", nil, f, "BackdropTemplate")
    box:SetPoint("TOPLEFT", 14, -84)
    box:SetPoint("BOTTOMRIGHT", -14, 48)
    if box.SetBackdrop then
        pcall(box.SetBackdrop, box, {bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1})
        pcall(box.SetBackdropColor, box, 0, 0, 0, .45)
        pcall(box.SetBackdropBorderColor, box, 1, .82, 0, .35)
    end
    local edit = CreateFrame("EditBox", nil, box)
    edit:SetMultiLine(true)
    edit:SetAutoFocus(false)
    edit:SetFontObject(GTFont_GameFontHighlight or GameFontHighlight)
    edit:SetPoint("TOPLEFT", 8, -8)
    edit:SetPoint("BOTTOMRIGHT", -8, 8)
    if edit.SetMaxLetters then edit:SetMaxLetters(FB.MAX) end
    edit:SetScript("OnEscapePressed", function() f:Hide() end)
    f.edit = edit
    local count = f:CreateFontString(nil, "OVERLAY", "GTFont_GameFontDisableSmall")
    count:SetPoint("BOTTOMLEFT", 18, 20)
    edit:SetScript("OnTextChanged", function(self) count:SetText(("%d / %d"):format(#(self:GetText() or ""), FB.MAX)) end)
    local send = ONE.Widgets:Button(f, T("Senden"), 120, 26, "BOTTOMRIGHT", -14, 14, function()
        if FB:Submit(edit:GetText()) then f:Hide() end
    end, "primary")
    ONE.Widgets:Button(f, T("Abbrechen"), 110, 26, "BOTTOMRIGHT", -140, 14, function() f:Hide() end)
    if glass then ONE.Themes:RegisterWindow(f, nil, title) end
    if ONE.Themes and ONE.Themes.StyleTree then pcall(ONE.Themes.StyleTree, ONE.Themes, f) end
    f.send = send
    f:Hide()
    self.frame = f
    return f
end

function FB:Initialize()
    if self.started then return end
    self.started = true
    if ONE.RegisterSlash then
        ONE:RegisterSlash("feedback", function() FB:Open() end, T("Rückmeldung an den Guild-Trip-Entwickler schreiben"))
    end
    local CI = rawget(_G, "C_ChatInfo")
    if CI and type(CI.RegisterAddonMessagePrefix) == "function" then
        Try(CI.RegisterAddonMessagePrefix, FB.prefix)
        Try(CI.RegisterAddonMessagePrefix, FB.helloPrefix)
    end
    local ev = CreateFrame("Frame")
    pcall(ev.RegisterEvent, ev, "CHAT_MSG_ADDON")
    ev:SetScript("OnEvent", function(_, _, ...) pcall(FB.Receive, FB, ...) end)
end
