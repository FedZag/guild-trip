local _, ONE = ...

-- Uebersetzung (ONE.T); ohne Sprachmodul bleibt der deutsche Text.
local function T(text, ...) if ONE.T then return ONE.T(text, ...) end if select("#", ...) > 0 then return text:format(...) end return text end
-- /trip bug: Fehlerbericht zum Kopieren.
-- Sammelt Lua-Fehler aus Guild-Trip-Dateien (ONE_*) und Startfehler der Module,
-- merkt sich die letzten paar ueber /reload hinweg und zeigt alles in einem
-- Fenster mit markiertem Text (Strg+C). Keine Spieler-, Gilden- oder Realmnamen.
local BugReport = {}
ONE.BugReport = BugReport

BugReport.maxEntries = 8
BugReport.maxLength = 600
-- Wohin melden (Nutzer 08.12.2026: „button mit dem direkten link“, „ohne konto … über die website“): Addons koennen
-- keine Webseiten oeffnen, der Knopf zeigt den Link markiert zum Kopieren (Fenster aus Armory.lua).
-- Website-Formular braucht kein Konto, landet im Discord der Gilde (Adresse vom Nutzer freigegeben 08.12.2026).
BugReport.LINKS = {
    {"Ohne Konto (Website)", "https://hordentlich-planlos.de/fehler.html", "Formular, kein Konto nötig – kommt direkt bei den Entwicklern an."},
    {"CurseForge", "https://www.curseforge.com/wow/addons/guildtrip/comments", "Kommentare auf CurseForge (CurseForge-Konto nötig)."},
    {"GitHub", "https://github.com/FedZag/guild-trip/issues/new", "Neue Meldung auf GitHub (GitHub-Konto nötig)."},
}
function BugReport:ShowLink(i)
    local l = self.LINKS[i]
    if not l then return false end
    if ONE.Armory and ONE.Armory.ShowLink then
        return ONE.Armory:ShowLink(l[2], T(l[3]), T("Guild Trip – Fehler melden"))
    end
    ONE:Print(l[2])
    return true
end

local function Log()
    local db = ONE.db
    if not db then
        BugReport.pending = BugReport.pending or {}
        return BugReport.pending
    end
    db.bugLog = type(db.bugLog) == "table" and db.bugLog or {}
    return db.bugLog
end

local function Now()
    if type(date) == "function" then return date("%d.%m. %H:%M") end
    return "?"
end

-- Nur Fehler, die in unseren eigenen Dateien entstehen.
function BugReport:IsOurs(message)
    return type(message) == "string" and (message:find("ONE_%u%l") ~= nil)
end

function BugReport:Record(source, message)
    message = tostring(message or "?"):gsub("\r", "")
    if #message > self.maxLength then message = message:sub(1, self.maxLength) .. " …" end
    local log = Log()
    for _, entry in ipairs(log) do
        if entry.msg == message then
            entry.count, entry.time = (entry.count or 1) + 1, Now()
            return entry
        end
    end
    local entry = {source = source or "lua", msg = message, count = 1, time = Now()}
    table.insert(log, 1, entry)
    while #log > self.maxEntries do table.remove(log) end
    return entry
end

-- Fehler vor dem Laden der Einstellungen in die gespeicherte Liste uebernehmen.
function BugReport:Attach()
    local pending = self.pending
    self.pending = nil
    if pending then
        for i = #pending, 1, -1 do self:Record(pending[i].source, pending[i].msg) end
    end
end

function BugReport:Clear()
    if ONE.db then ONE.db.bugLog = {} end
    self.pending = nil
end

-- ===== Fehler seit dem Laden (1.0.7, Nutzer 09.12.2026: Gildenleute verdaechtigen nach dem Installieren sofort
-- Guild Trip und deinstallieren) =====
-- * „War das Guild Trip?“: /trip bug sagt klar, ob seit dem Laden ein Fehler aus Guild Trip kam – und nennt Fehler
--   ANDERER Addons mit Namen (Ordner aus dem Fehlertext).
-- * Keine roten Fehlerfenster aus Guild Trip: eigene Fehler gehen nicht an Blizzards Fehlerfenster, sondern in die
--   Liste fuer /trip bug; EINE ruhige Chatzeile je Sitzung. Wiederholt ein Teil Fehler, ein Hinweis, ihn statt
--   Guild Trip abzuschalten (Optionen › Allgemein › Teile von Guild Trip).
--   Weitergereicht wird nur, wenn der Spieler es will (Optionen › Allgemein, „für Tester“) oder ein Fehler-Sammler
--   wie BugGrabber/BugSack mitliest (der zeigt nichts ungefragt an).
BugReport.REPEAT = 10
BugReport.session = {ours = 0, byPart = {}, foreign = {}, hinted = {}}
-- Ordner -> Teil (Modul-ID wie in den Optionen)
BugReport.PART = {ONE_Guild = "guild", ONE_Dungeons = "dungeons", ONE_Nav = "nav", ONE_Routes = "nav",
    ONE_Crafting = "crafting", ONE_Classes = "classes", ONE_Chat = "chat", ONE_Leveling = "leveling",
    ONE_QuestDB = "leveling", ONE_Core = "core", ONE_Dev = "core"}
function BugReport.PartOf(message)
    local folder = type(message) == "string" and message:match("(ONE_%u%a+)")
    return folder and (BugReport.PART[folder] or "core") or nil
end
-- Name des fremden Addons aus dem Fehlertext ("Interface/AddOns/<Name>/…"); Spiel-eigene Teile = "Blizzard"
function BugReport.ForeignAddon(message)
    if type(message) ~= "string" then return nil end
    local name = message:match("[Aa][Dd][Dd][Oo][Nn][Ss][/\\]([^/\\]+)[/\\]")
    if not name or name:match("^ONE_") then return nil end
    if name:match("^Blizzard_") then return "Blizzard" end
    return name
end
-- Name eines Teils fuer Spieler ("Navi", "Gilde" …)
function BugReport.PartName(part)
    local c = ONE.UI and ONE.UI.MODULE_CATEGORY and ONE.UI.MODULE_CATEGORY[part]
    return T(c and c[1] or "Kern")
end
local function Later(fn)
    if C_Timer and C_Timer.After then C_Timer.After(0, function() pcall(fn) end) else pcall(fn) end
end
function BugReport:Noted(message)
    self:Record("lua", message)
    local s = self.session
    s.ours = s.ours + 1
    local part = BugReport.PartOf(message) or "core"
    s.byPart[part] = (s.byPart[part] or 0) + 1
    if not s.told then
        s.told = true
        Later(function() ONE:Print(T("Guild Trip hatte einen Fehler (Teil: %s). Dein Spiel läuft normal weiter – Details: /trip bug", BugReport.PartName(part))) end)
    end
    if part ~= "core" and s.byPart[part] >= self.REPEAT and not s.hinted[part] then
        s.hinted[part] = true
        Later(function() ONE:Print(T("Der Teil „%s“ meldet wiederholt Fehler. Stört er dich, schalte nur ihn aus (Optionen › Allgemein › Teile von Guild Trip) – der Rest läuft weiter. /trip bug zeigt Details.", BugReport.PartName(part))) end)
    end
end
function BugReport:NoteForeign(message)
    local name = BugReport.ForeignAddon(message)
    if not name then return end
    local f = self.session.foreign
    f[name] = (f[name] or 0) + 1
end
-- Eigene Fehler an Blizzards Fehlerfenster weiterreichen? Nur auf Wunsch oder wenn ein Fehler-Sammler mitliest.
function BugReport.PassOn()
    if rawget(_G, "BugGrabber") then return true end
    return ONE.db and ONE.db.errorPopups == true or false
end
-- Antwort auf „War das Guild Trip?“ (Chat und Fehlerbericht)
function BugReport:VerdictLines()
    local s, out = self.session, {}
    if s.ours == 0 then
        out[1] = T("Seit dem Laden kein Fehler aus Guild Trip.")
    else
        local parts = {}
        for part, n in pairs(s.byPart) do parts[#parts + 1] = ("%s %d"):format(BugReport.PartName(part), n) end
        table.sort(parts)
        out[1] = T("Seit dem Laden %d Fehler aus Guild Trip (%s).", s.ours, table.concat(parts, ", "))
    end
    local list = {}
    for name, n in pairs(s.foreign) do list[#list + 1] = {name = name, n = n} end
    table.sort(list, function(a, b) if a.n ~= b.n then return a.n > b.n end return a.name < b.name end)
    if #list == 0 then
        out[2] = T("Keine Fehler anderer Addons seit dem Laden.")
    else
        local parts = {}
        for i = 1, math.min(6, #list) do parts[i] = ("%s (%d)"):format(list[i].name, list[i].n) end
        out[2] = T("Fehler anderer Addons seit dem Laden: %s", table.concat(parts, ", "))
    end
    return out
end

-- Blizzards Fehlerbehandlung bleibt fuer alle anderen Fehler erhalten; eigene nur auf Wunsch (s. o.).
function BugReport:HookErrors()
    if self.hooked or type(geterrorhandler) ~= "function" or type(seterrorhandler) ~= "function" then return end
    self.hooked = true
    local previous = geterrorhandler()
    seterrorhandler(function(message, ...)
        local ours = BugReport:IsOurs(message)
        if ours then pcall(BugReport.Noted, BugReport, message) else pcall(BugReport.NoteForeign, BugReport, message) end
        if ours and not BugReport.PassOn() then return end
        if previous then return previous(message, ...) end
    end)
end

local function Try(fn, ...)
    if type(fn) ~= "function" then return nil end
    -- alle Rueckgabewerte durchreichen (nicht nur die ersten paar: online ist bei GetGuildRosterInfo der 9.)
    local r = {pcall(fn, ...)}
    if r[1] then return unpack(r, 2, math.max(2, table.maxn(r))) end return nil
end

-- Speicher je Guild-Trip-Teil (KB) – fuer Fehlerbericht und /trip speicher. {{name, kb}}, Summe
BugReport.ADDONS = {"ONE_Core", "ONE_Guild", "ONE_Nav", "ONE_Dungeons", "ONE_Crafting", "ONE_Classes", "ONE_Chat",
    "ONE_QuestDB", "ONE_Routes", "ONE_Leveling", "ONE_Dev"}
function BugReport.Memory()
    local update = rawget(_G, "UpdateAddOnMemoryUsage")
    local get = rawget(_G, "GetAddOnMemoryUsage")
    if type(update) ~= "function" or type(get) ~= "function" then return nil end
    pcall(update)
    local out, sum = {}, 0
    for _, name in ipairs(BugReport.ADDONS) do
        local ok, kb = pcall(get, name)
        if ok and type(kb) == "number" and kb > 0 then
            out[#out + 1] = {name, kb}
            sum = sum + kb
        end
    end
    return out, sum
end
function BugReport.MemoryLine()
    local list, sum = BugReport.Memory()
    if not list then return nil end
    local parts = {}
    for _, e in ipairs(list) do parts[#parts + 1] = ("%s %.1f"):format(e[1]:gsub("^ONE_", ""), e[2] / 1024) end
    return ("Memory: %.1f MB (%s)"):format(sum / 1024, table.concat(parts, ", "))
end

function BugReport:Build()
    local lines = {}
    local function Add(text) lines[#lines + 1] = text end
    Add("Guild Trip " .. tostring(ONE.version) .. " – Bug report / Fehlerbericht")
    for _, line in ipairs(BugReport:VerdictLines()) do Add(line) end
    local gameVersion, build = Try(GetBuildInfo)
    Add((T("Game: %s (%s) · Locale: %s · %s")):format(tostring(gameVersion or "?"), tostring(build or "?"),
        tostring(Try(GetLocale) or "?"), Try(date, "%Y-%m-%d") or "?"))
    local modules = {}
    for _, id in ipairs(ONE.moduleOrder or {}) do
        local def = ONE.modules[id]
        local state = def.error and "ERROR" or (ONE:IsEnabled(id) and "on" or "paused")
        modules[#modules + 1] = id .. "=" .. state
    end
    Add("Modules: " .. (#modules > 0 and table.concat(modules, ", ") or "-"))
    local mem = BugReport.MemoryLine()
    if mem then Add(mem) end
    -- Selbsttest nach Spiel-Updates (SelfTest.lua): fehlende Spielfunktionen
    local st = ONE.SelfTest
    if st then
        local ok, line = pcall(st.ReportLine, st)
        if ok and line then Add(line) end
    end
    for _, id in ipairs(ONE.moduleOrder or {}) do
        local def = ONE.modules[id]
        if def.error then Add("Start error " .. id .. ": " .. def.error) end
    end
    local log = Log()
    Add("")
    if #log == 0 then
        Add(T("Errors: none recorded / keine Fehler aufgezeichnet"))
    else
        Add(T("Errors (newest first):"))
        for _, entry in ipairs(log) do
            Add((T("[%s] %s%s: %s")):format(entry.time or "?", entry.source or "lua",
                (entry.count or 1) > 1 and (" x" .. entry.count) or "", entry.msg))
        end
    end
    Add("")
    Add(T("What happened? / Was ist passiert?"))
    Add("- ")
    return table.concat(lines, "\n")
end

function BugReport:CreateFrame()
    -- Glas-Aussehen: eigener Glasrahmen statt Blizzard-Vorlage (19.11.2026)
    local glass = ONE.Glass and ONE.Glass.Active and ONE.Glass:Active() and ONE.Themes and ONE.Themes.RegisterWindow
    local ok, frame
    if not glass then ok, frame = pcall(CreateFrame, "Frame", "GuildTripBugReport", UIParent, "BasicFrameTemplateWithInset") end
    if not ok or not frame then frame = CreateFrame("Frame", "GuildTripBugReport", UIParent) end
    frame:SetSize(560, 400)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    if type(UISpecialFrames) == "table" then table.insert(UISpecialFrames, "GuildTripBugReport") end

    local title = rawget(frame, "TitleText")
    if type(title) ~= "table" then
        title = frame:CreateFontString(nil, "OVERLAY", "GTFont_GameFontNormal")
        title:SetPoint("TOP", 0, -6)
    end
    title:SetText(T("Guild Trip – Fehler melden"))

    local hint = frame:CreateFontString(nil, "OVERLAY", "GTFont_GameFontHighlightSmall")
    hint:SetPoint("TOPLEFT", 14, -32)
    hint:SetPoint("TOPRIGHT", -14, -32)
    hint:SetJustifyH("LEFT")
    hint:SetText(T("So meldest du: 1. Unten wählen, wo – Link kopieren und im Browser öffnen. 2. Zurück im Spiel diesen Bericht kopieren (Strg+C) und dort einfügen. Kurz dazuschreiben, was du gemacht hast."))

    local okScroll, scroll = pcall(CreateFrame, "ScrollFrame", nil, frame, "UIPanelScrollFrameTemplate")
    if not okScroll or not scroll then scroll = CreateFrame("ScrollFrame", nil, frame) end
    scroll:SetPoint("TOPLEFT", 14, -78)
    scroll:SetPoint("BOTTOMRIGHT", -34, 80)

    local edit = CreateFrame("EditBox", nil, scroll)
    edit:SetMultiLine(true)
    edit:SetAutoFocus(false)
    edit:SetFontObject(GTFont_ChatFontNormal or GTFont_GameFontHighlightSmall)
    edit:SetWidth(500)
    edit:SetScript("OnEscapePressed", function() frame:Hide() end)
    -- Der Bericht bleibt unveraendert; Tippen setzt ihn zurueck, damit nichts verloren geht.
    edit:SetScript("OnTextChanged", function(self, userInput)
        if userInput and BugReport.text then self:SetText(BugReport.text); self:HighlightText() end
    end)
    scroll:SetScrollChild(edit)
    frame.edit = edit

    local Widgets = ONE.Widgets
    local function Button(text, x, callback, y, w)
        local b
        y, w = y or 12, w or 150
        if Widgets and Widgets.Button then
            b = Widgets:Button(frame, text, w, 24, "BOTTOMLEFT", x, y, callback)
        else
            b = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
            b:SetSize(w, 24); b:SetPoint("BOTTOMLEFT", x, y); b:SetText(text)
            b:SetScript("OnClick", callback)
        end
        return b
    end
    -- Reihe „Wo melden?“ ueber den anderen Knoepfen
    frame.links = {}
    for i, l in ipairs(BugReport.LINKS) do
        frame.links[i] = Button(T(l[1]), 14 + (i - 1) * 180, function() BugReport:ShowLink(i) end, 46, 172)
    end
    -- untere Reihe auf demselben Raster wie die Melde-Knoepfe (drei Spalten 172 breit, 8 Abstand)
    Button(T("Alles markieren"), 14, function() edit:SetFocus(); edit:HighlightText() end, 12, 172)
    Button(T("Liste leeren"), 194, function()
        BugReport:Clear()
        BugReport:Open()
        ONE:Print(T("Fehlerliste geleert."))
    end, 12, 172)
    Button(T("Schließen"), 374, function() frame:Hide() end, 12, 172)
    if glass then
        ONE.Themes:RegisterWindow(frame, nil, title)
        -- Textfeld auf einer eingelassenen Karte; das mehrzeilige Feld selbst bleibt ohne eigenen Rahmen
        edit.__oneGlassCtl = "skip"
        local card = CreateFrame("Frame", nil, frame)
        card:SetPoint("TOPLEFT", scroll, "TOPLEFT", -6, 6)
        card:SetPoint("BOTTOMRIGHT", scroll, "BOTTOMRIGHT", 26, -6)
        if card.SetFrameLevel and frame.GetFrameLevel then card:SetFrameLevel(math.max(0, frame:GetFrameLevel())) end
        ONE.Themes:RegisterPanel(card)
        if ONE.Widgets and ONE.Widgets.CloseButton then ONE.Widgets:CloseButton(frame, "TOPRIGHT", -6, -6, function() frame:Hide() end) end
        if ONE.Themes.StyleTree then ONE.Themes:StyleTree(frame) end
    end
    self.frame = frame
    return frame
end

function BugReport:Open()
    local frame = self.frame or self:CreateFrame()
    self.text = self:Build()
    frame.edit:SetText(self.text)
    frame:Show()
    frame.edit:SetFocus()
    frame.edit:HighlightText()
    return self.text
end

function BugReport:Slash(rest)
    rest = rest or ""
    if rest == "leeren" or rest == "clear" then
        self:Clear()
        ONE:Print(T("Fehlerliste geleert."))
    else
        for _, line in ipairs(self:VerdictLines()) do ONE:Print(line) end
        self:Open()
    end
end

-- Schon beim Laden mithoeren, damit Fehler anderer Guild-Trip-Teile beim Start nicht fehlen.
BugReport:HookErrors()
if ONE.RegisterFeature then
    ONE:RegisterFeature("core.errorPopups", {label = "Guild-Trip-Fehler sofort als Fenster zeigen (für Tester)",
        tooltip = "Aus (Standard): Fehler aus Guild Trip landen still in /trip bug, eine Zeile im Chat sagt Bescheid – kein rotes Fehlerfenster mitten im Spiel. An: WoW zeigt sie im Fehlerfenster (nur, wenn „Lua-Fehler anzeigen“ im Spiel eingeschaltet ist).",
        get = function() return ONE.db and ONE.db.errorPopups == true or false end,
        set = function(on) if ONE.db then ONE.db.errorPopups = on and true or false end end})
end

-- /trip leistung (28.11.2026, Klagen „WoW ruckelt mit Guild Trip“): wie viel Rechenzeit Guild Trip braucht.
-- Zeigt die letzte Neuplanung der Quest-Fuehrung (laengstes Stueck in einem Bild) und – wenn das Spiel es
-- misst – je Guild-Trip-Teil die Rechenzeit pro Bild (Schnitt und Spitze).
-- ===== Stoppuhr fuer einzelne Stellen (Leistung 28.11.2026) =====
-- Das Spiel nennt nur die Spitze je Addon-Teil. Damit klar wird, WELCHE Stelle sie verursacht, misst
-- ONE.Watch ausgewaehlte Funktionen (nicht die, die in Haeppchen rechnen) und merkt sich je Stelle die Spitze.
ONE.perf = ONE.perf or {}
local function Now()
    local f = rawget(_G, "debugprofilestop")
    if f then return f() end
    return os.clock() * 1000
end
ONE.PerfNow = Now
-- Stellen des laufenden Bildes (fuer den Ruckler-Messer unten): "Name ms", ab 2 ms, hoechstens 24
local frameNotes = {}
function ONE.PerfNote(label, ms)
    local e = ONE.perf[label]
    if not e then e = {worst = 0, count = 0} ONE.perf[label] = e end
    e.count = e.count + 1
    if ms > e.worst then e.worst = ms end
    if ms >= 2 and #frameNotes < 24 then frameNotes[#frameNotes + 1] = ("%s %.0f"):format(label, ms) end
end
local function Pass(label, t, ...)
    ONE.PerfNote(label, Now() - t)
    return ...
end
function ONE.Watch(tbl, key, label)
    if type(tbl) ~= "table" or type(tbl[key]) ~= "function" then return end
    local fn = tbl[key]
    if ONE.perfWrapped and ONE.perfWrapped[fn] then return end
    local wrapped = function(...) return Pass(label, Now(), fn(...)) end
    ONE.perfWrapped = ONE.perfWrapped or setmetatable({}, {__mode = "k"})
    ONE.perfWrapped[wrapped] = true
    tbl[key] = wrapped
end
-- die teuersten gemessenen Stellen (ab 5 ms), absteigend
function ONE.PerfTop(max)
    local list = {}
    for label, e in pairs(ONE.perf) do
        if e.worst >= 5 then list[#list + 1] = {label = label, worst = e.worst, count = e.count} end
    end
    table.sort(list, function(a, b) return a.worst > b.worst end)
    for k = #list, (max or 6) + 1, -1 do list[k] = nil end
    return list
end

-- Klartext oben in /trip leistung (1.0.7, Nutzer 09.12.2026: Ruckel-Verdacht schnell klaeren): rechnet Guild Trip
-- viel – und wer rechnet sonst am meisten? (Spiel-Messung C_AddOnProfiler, wenn vorhanden)
ONE.PERF_BUSY_MS = 1
function ONE.PerfVerdict()
    local P = rawget(_G, "C_AddOnProfiler")
    local E = rawget(_G, "Enum") and Enum.AddOnProfilerMetric
    local A = rawget(_G, "C_AddOns")
    local on = P and P.GetAddOnMetric and E and E.RecentAverageTime and (not P.IsEnabled or Try(P.IsEnabled))
    if not on then
        return {T("Das Spiel misst die Rechenzeit der Addons hier nicht – unten stehen Speicher und gemessene Ruckler.")}
    end
    local ours, list = 0, {}
    for _, name in ipairs(BugReport.ADDONS) do
        local ms = Try(P.GetAddOnMetric, name, E.RecentAverageTime)
        if type(ms) == "number" then ours = ours + ms end
    end
    list[#list + 1] = {name = "Guild Trip", ms = ours}
    if A and A.GetNumAddOns and A.GetAddOnInfo then
        for i = 1, Try(A.GetNumAddOns) or 0 do
            local name = Try(A.GetAddOnInfo, i)
            if name and not name:match("^ONE_") and (not A.IsAddOnLoaded or Try(A.IsAddOnLoaded, name)) then
                local ms = Try(P.GetAddOnMetric, name, E.RecentAverageTime)
                if type(ms) == "number" and ms > 0 then list[#list + 1] = {name = name, ms = ms} end
            end
        end
    end
    table.sort(list, function(a, b) return a.ms > b.ms end)
    local out = {}
    if ours < ONE.PERF_BUSY_MS then
        out[1] = T("Guild Trip rechnet kaum (im Schnitt %.2f ms pro Bild) – Ruckeln kommt sehr wahrscheinlich nicht von Guild Trip.", ours)
    else
        out[1] = T("Guild Trip rechnet gerade spürbar (im Schnitt %.2f ms pro Bild) – schick bitte /trip bug, dann sehen wir nach.", ours)
    end
    local parts = {}
    for i = 1, math.min(4, #list) do parts[i] = ("%s %.2f ms"):format(list[i].name, list[i].ms) end
    if #parts > 1 then out[2] = T("Am meisten rechnen gerade: %s", table.concat(parts, ", ")) end
    return out
end

function ONE.PerfLines()
    local out = {}
    for _, line in ipairs(ONE.PerfVerdict()) do out[#out + 1] = line end
    local lev = ONE.ns and ONE.ns.leveling
    local G = lev and lev.Guide
    local a = G and G.lastAsync
    if a then
        out[#out + 1] = T("Quest-Führung, letzte Neuplanung: %.0f ms verteilt auf %d Bilder, längstes Stück %.0f ms (%s)",
            a.total or 0, a.frames or 0, a.worst or 0, T(a.where or "?"))
    else
        out[#out + 1] = T("Quest-Führung: noch keine Neuplanung seit dem Laden")
    end
    local P = rawget(_G, "C_AddOnProfiler")
    local E = rawget(_G, "Enum") and Enum.AddOnProfilerMetric
    local on = P and P.GetAddOnMetric and E and (not P.IsEnabled or Try(P.IsEnabled))
    local top = ONE.PerfTop(6)
    if #top > 0 then
        local parts = {}
        for _, e in ipairs(top) do parts[#parts + 1] = ("%s %.0f ms"):format(T(e.label), e.worst) end
        out[#out + 1] = T("Teuerste Stellen seit dem Laden: %s", table.concat(parts, ", "))
    end
    -- Speicher je Teil (28.11.2026): einmal auf Abruf messen (UpdateAddOnMemoryUsage ist nur hier erlaubt teuer)
    local memFn = rawget(_G, "GetAddOnMemoryUsage") or (rawget(_G, "C_AddOns") and C_AddOns.GetAddOnMemoryUsage)
    Try(rawget(_G, "UpdateAddOnMemoryUsage"))
    local totalKB = 0
    local function Mem(name)
        local kb = memFn and Try(memFn, name)
        if type(kb) == "number" then totalKB = totalKB + kb return kb end
        return nil
    end
    local names = {"ONE_Core", "ONE_Guild", "ONE_Nav", "ONE_Dungeons", "ONE_Crafting", "ONE_Classes", "ONE_Chat",
        "ONE_QuestDB", "ONE_Routes", "ONE_Leveling"}
    if not on then out[#out + 1] = T("Rechenzeit je Teil: misst das Spiel hier nicht") end
    for _, name in ipairs(names) do
        local kb = Mem(name)
        local mem = kb and T(", Speicher %.1f MB", kb / 1024) or ""
        local avg = on and Try(P.GetAddOnMetric, name, E.RecentAverageTime)
        local peak = on and Try(P.GetAddOnMetric, name, E.PeakTime)
        if type(avg) == "number" and type(peak) == "number" then
            out[#out + 1] = T("%s: Schnitt %.2f ms, Spitze %.0f ms", (name:gsub("^ONE_", "")), avg, peak) .. mem
        elseif kb then
            out[#out + 1] = (name:gsub("^ONE_", "")) .. mem
        end
    end
    if totalKB > 0 then out[#out + 1] = T("Speicher gesamt: %.1f MB", totalKB / 1024) end
    for i, h in ipairs(ONE.db and type(ONE.db.hitches) == "table" and ONE.db.hitches or {}) do
        if i > 3 then break end
        out[#out + 1] = T("Ruckler %s: %d ms nach %s", tostring(h.at), h.ms or 0, tostring(h.ev or "?"))
            .. ((h.top and h.top ~= "") and (" – " .. h.top) or "") .. ((h.notes and h.notes ~= "") and (" – " .. h.notes) or "")
    end
    return out
end

-- ===== Ruckler-Messer (Spieltest 07.12.2026: „es bleibt alles hängen für ca. 1 Sekunde, wenn eine Quest abgeschlossen
-- ist oder angenommen wird“) – erst messen, dann beheben. Jedes Bild ab ONE.HITCH_MS wird in ONE.db.hitches gemerkt
-- (die letzten ONE.HITCH_KEEP, nach /reload lesbar und in /trip leistung): Dauer, letztes Quest-Ereignis davor, welche
-- gemessenen Guild-Trip-Stellen in dem Bild liefen (ONE.Watch/PerfNote), ob Lua dabei aufgeraeumt hat (Speicher
-- gesunken = Speicherbereinigung) und – wenn das Spiel misst – welche Addons (auch fremde) im Bild am laengsten rechneten.
-- Kostet je Bild nur eine Zeit- und eine Speicherabfrage.
ONE.HITCH_MS = 150
ONE.HITCH_KEEP = 12
local QUEST_EVENTS = {"QUEST_ACCEPTED", "QUEST_TURNED_IN", "QUEST_REMOVED", "QUEST_COMPLETE", "QUEST_DETAIL",
    "QUEST_FINISHED", "QUEST_PROGRESS", "PLAYER_LEVEL_UP", "QUEST_LOG_UPDATE"}
-- Addons mit der meisten Zeit im letzten Bild (Spiel-Messung C_AddOnProfiler, falls vorhanden): "Name ms, …"
function ONE.HitchAddons()
    local P = rawget(_G, "C_AddOnProfiler")
    local E = rawget(_G, "Enum") and Enum.AddOnProfilerMetric
    local A = rawget(_G, "C_AddOns")
    if not (P and P.GetAddOnMetric and E and E.LastTime and A and A.GetNumAddOns and A.GetAddOnInfo) then return nil end
    if P.IsEnabled and not Try(P.IsEnabled) then return nil end
    local list = {}
    for i = 1, Try(A.GetNumAddOns) or 0 do
        local name = Try(A.GetAddOnInfo, i)
        local loaded = name and (not A.IsAddOnLoaded or Try(A.IsAddOnLoaded, name))
        local ms = loaded and Try(P.GetAddOnMetric, name, E.LastTime)
        if type(ms) == "number" and ms >= 1 then list[#list + 1] = {name = name, ms = ms} end
    end
    table.sort(list, function(a, b) return a.ms > b.ms end)
    local parts = {}
    for i = 1, math.min(4, #list) do parts[i] = ("%s %.0f"):format(list[i].name, list[i].ms) end
    local all = P.GetOverallMetric and Try(P.GetOverallMetric, E.LastTime)
    if type(all) == "number" then parts[#parts + 1] = ("alle %.0f"):format(all) end
    return table.concat(parts, ", ")
end
function ONE.HitchRecord(ms, ev, ago, freedKB)
    if not ONE.db then return nil end
    local list = type(ONE.db.hitches) == "table" and ONE.db.hitches or {}
    ONE.db.hitches = list
    local okD, when = pcall(date, "%d.%m. %H:%M:%S")
    local h = {at = okD and when or "?", ms = math.floor(ms + .5), ev = ev, ago = ago and math.floor(ago * 10 + .5) / 10,
        notes = table.concat(frameNotes, ", "), gcMB = freedKB and freedKB >= 1024 and math.floor(freedKB / 1024 + .5) or nil,
        top = ONE.HitchAddons(), version = ONE.version}
    table.insert(list, 1, h)
    while #list > ONE.HITCH_KEEP do table.remove(list) end
    -- das Spiel zaehlt das Bild evtl. erst im naechsten: dann noch einmal nachsehen
    if C_Timer and C_Timer.After then C_Timer.After(0, function() h.topNext = ONE.HitchAddons() end) end
    return h
end
function ONE.HitchWatch()
    if ONE.hitchFrame or type(CreateFrame) ~= "function" then return end
    local f = CreateFrame("Frame")
    ONE.hitchFrame = f
    for _, e in ipairs(QUEST_EVENTS) do pcall(f.RegisterEvent, f, e) end
    for _, e in ipairs({"LOADING_SCREEN_ENABLED", "LOADING_SCREEN_DISABLED", "PLAYER_ENTERING_WORLD"}) do pcall(f.RegisterEvent, f, e) end
    local lastT, lastMem, lastEv, lastEvAt, loading, quietUntil = nil, nil, nil, nil, false, 0
    local function Clock() return Try(rawget(_G, "GetTime")) or 0 end
    local GC = rawget(_G, "collectgarbage")
    f:SetScript("OnEvent", function(_, event)
        if event == "LOADING_SCREEN_ENABLED" then loading = true return end
        if event == "LOADING_SCREEN_DISABLED" or event == "PLAYER_ENTERING_WORLD" then
            loading, quietUntil = false, Clock() + 5
            return
        end
        -- QUEST_LOG_UPDATE kommt nach jedem Kill: nur merken, wenn kein anderes Quest-Ereignis kurz davor war
        if event == "QUEST_LOG_UPDATE" and lastEvAt and Clock() - lastEvAt < 5 then return end
        lastEv, lastEvAt = event, Clock()
    end)
    f:SetScript("OnUpdate", function()
        local t = Now()
        local okM, mem = false, nil
        if GC then okM, mem = pcall(GC, "count") end
        mem = okM and type(mem) == "number" and mem or nil
        if lastT and not loading and Clock() > quietUntil and t - lastT >= ONE.HITCH_MS then
            local freed = lastMem and mem and lastMem - mem or nil
            pcall(ONE.HitchRecord, t - lastT, lastEv, lastEvAt and Clock() - lastEvAt or nil, freed)
        end
        lastT, lastMem = t, mem
        for i = #frameNotes, 1, -1 do frameNotes[i] = nil end
    end)
end
ONE.HitchWatch()
if ONE.RegisterSlash then
    ONE:RegisterSlash("leistung", function()
        ONE:Print(T("Leistung:"))
        for _, line in ipairs(ONE.PerfLines()) do ONE:Print("  " .. line) end
    end, T("Wie viel Rechenzeit Guild Trip braucht (gegen Ruckeln)"))
end

