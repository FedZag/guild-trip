-- Aufraeum-Waechter (Plan „Weg zu 1.0“, 07.12.2026): meldet
--   1. Funktionen, die nirgends aufgerufen werden (nur Dateien, die eine TOC wirklich laedt; Bindings.xml zaehlt mit),
--   2. englische Texte (EN["deutsch"]), deren deutscher Text im Code nicht mehr vorkommt.
-- Bekannte Ausnahmen stehen unten mit Grund. Faellt eine Ausnahme weg (Funktion wieder genutzt oder geloescht),
-- meldet der Test das auch – dann die Zeile streichen.
--
-- Arbeitsweise: Wortzaehl-Index statt Volltextsuche (sonst Minuten). Jede Datei wird einmal zerlegt in Code ohne
-- Kommentare und Text-Bausteine ("…", '…', [[…]]). Ueber Zeilen zusammengesetzte Texte ("a " .. "b") werden vorher
-- zusammengezogen, und ein Text zaehlt auch in Grossbuchstaben (("text"):upper()) – beides ging beim Aufraeumen
-- am 07.12. schief.
-- Grenze: eine Funktion mit Allerweltsnamen (Show, Update …) gilt als benutzt, sobald das Wort irgendwo vorkommt.
local root = arg[1] or "src"
local tests = root:gsub("src$", "") .. "tests"

-- Bekannte Ausnahmen: Name = Grund
local KEEP_FUNCTIONS = {
    OnAccept = "StaticPopupDialogs-Feld, ruft das Spiel auf",
    OnCancel = "StaticPopupDialogs-Feld, ruft das Spiel auf (Escape)",
    -- nur von Tests genutzt (Pruefhilfen oder kleine Bausteine, die der Test einzeln prueft)
    AddOption = "Weiterleitung fuer aeltere Aufrufe, Test 101",
    AssertAligned = "Pruefhilfe Raster, test_geometry_grid",
    BottomActionY = "Pruefhilfe Raster, test_geometry_grid",
    CycleFontScale = "Test 041",
    DayOptions = "Test 065",
    IsLink = "Test 173",
    MatchesSub = "Tests 097/188",
    MyClassName = "Test 097",
    PathLength = "Test 178",
    ReasonLine = "Test 080",
    ScaleHandles = "Test 116",
    SubOptions = "Test 097",
    TranslationCount = "Test 057",
    WalkDist = "Test 192",
}
local KEEP_TEXTS = {
}

local ADDONS = {"ONE_Core", "ONE_Guild", "ONE_Nav", "ONE_Dungeons", "ONE_Crafting", "ONE_Classes", "ONE_Chat",
    "ONE_QuestDB", "ONE_Routes", "ONE_Leveling", "ONE_Dev"}

local function read(path)
    local f = io.open(path, "rb")
    if not f then return nil end
    local s = f:read("*a")
    f:close()
    return s
end

local function unquote(raw)
    if not raw:find("\\", 1, true) then return raw:sub(2, -2) end
    local fn = loadstring("return " .. raw)
    local ok, v = pcall(fn or error)
    return ok and v or raw:sub(2, -2)
end

-- Zerlegen: Code (Texte durch \1<Nummer>\1 ersetzt, Kommentare weg) und Liste der Texte
local function scan(src)
    local code, strs = {}, {}
    local i, n = 1, #src
    while i <= n do
        local s = src:find("[%-\"'%[]", i)
        if not s then code[#code + 1] = src:sub(i) break end
        local c = src:sub(s, s)
        if c == "-" then
            if src:sub(s + 1, s + 1) == "-" then
                code[#code + 1] = src:sub(i, s - 1)
                local eq = src:match("^%[(=*)%[", s + 2)
                local e
                if eq then
                    local _, close = src:find("]" .. eq .. "]", s + 2, true)
                    e = close or n
                else
                    e = (src:find("\n", s + 2, true) or n + 1) - 1
                end
                code[#code + 1] = " "
                i = e + 1
            else
                code[#code + 1] = src:sub(i, s)
                i = s + 1
            end
        elseif c == "[" then
            local eq = src:match("^%[(=*)%[", s)
            if eq then
                local open = s + #eq + 2
                local close1, close2 = src:find("]" .. eq .. "]", open, true)
                close1, close2 = close1 or n + 1, close2 or n
                local body = src:sub(open, close1 - 1):gsub("^\r?\n", "")
                strs[#strs + 1] = body
                code[#code + 1] = src:sub(i, s - 1) .. " \1" .. #strs .. "\1 "
                i = close2 + 1
            else
                code[#code + 1] = src:sub(i, s)
                i = s + 1
            end
        else
            local pat = c == '"' and '[\\"\n]' or "[\\'\n]"
            local j = s + 1
            local q
            while true do
                q = src:find(pat, j)
                if not q then q = n break end
                local ch = src:sub(q, q)
                if ch == "\\" then j = q + 2 else break end
            end
            strs[#strs + 1] = unquote(src:sub(s, q))
            code[#code + 1] = src:sub(i, s - 1) .. " \1" .. #strs .. "\1 "
            i = q + 1
        end
    end
    code = table.concat(code)
    -- "a " .. "b" .. "c" zusammenziehen (die Teile bleiben ebenfalls stehen)
    local nextOf, isNext = {}, {}
    for a, rest in code:gmatch("\1(%d+)\1()") do
        local b = code:match("^%s*%.%.%s*\1(%d+)\1", rest)
        if b then nextOf[tonumber(a)], isNext[tonumber(b)] = tonumber(b), true end
    end
    for k in pairs(nextOf) do
        if not isNext[k] then
            local parts, x = {}, k
            while x do parts[#parts + 1] = strs[x] x = nextOf[x] end
            strs[#strs + 1] = table.concat(parts)
        end
    end
    return code, strs
end

local function addWords(count, text)
    for w in text:gmatch("[%a_][%w_]*") do count[w] = (count[w] or 0) + 1 end
end

-- Geladene Dateien je TOC
local words, defs, defWhere = {}, {}, {}
local files, xmls = {}, {}
for _, addon in ipairs(ADDONS) do
    local toc = read(root .. "/" .. addon .. "/" .. addon .. ".toc")
    assert(toc, "TOC fehlt: " .. addon)
    for line in toc:gmatch("[^\r\n]+") do
        local name = line:match("^%s*([^#%s][^\r\n]-%.lua)%s*$")
        if name then files[#files + 1] = root .. "/" .. addon .. "/" .. name:gsub("\\", "/") end
        local x = line:match("^%s*([^#%s][^\r\n]-%.xml)%s*$")
        if x then xmls[#xmls + 1] = root .. "/" .. addon .. "/" .. x:gsub("\\", "/") end
    end
    xmls[#xmls + 1] = root .. "/" .. addon .. "/Bindings.xml"
    addWords(words, toc) -- z. B. ## AddonCompartmentFunc: ProjectONE_Toggle
end
assert(#files > 100, "zu wenige geladene Dateien: " .. #files)

local literals = {}
local localeFiles = {}
for _, path in ipairs(files) do
    local src = assert(read(path), "fehlt: " .. path)
    local code, strs = scan(src)
    local isLocale = path:find("Locale_enUS%.lua$") ~= nil
    if isLocale then localeFiles[#localeFiles + 1] = path end
    local plain = code:gsub("\1%d+\1", " ")
    addWords(words, plain)
    for _, s in ipairs(strs) do
        addWords(words, s)
        if not isLocale then literals[s] = true end
    end
    local function def(name)
        local short = name:match("([%a_][%w_]*)$")
        if short then
            defs[short] = (defs[short] or 0) + 1
            defWhere[short] = defWhere[short] or path:gsub("^" .. root:gsub("%p", "%%%0") .. "/", "")
        end
    end
    for name in plain:gmatch("function%s+([%w_%.:]+)%s*%(") do def(name) end
    for name in plain:gmatch("([%a_][%w_]*)%s*=%s*function%s*%(") do def(name) end
    -- Schraegstrich-Befehle ruft das Spiel ueber SlashCmdList auf
    for name in plain:gmatch("SlashCmdList%.([%a_][%w_]*)%s*=") do words[name] = (words[name] or 0) + 1 end
end
for _, path in ipairs(xmls) do
    local x = read(path)
    if x then addWords(words, x) end
end

-- Woerter in den Tests (Funktion nur von Tests benutzt = eigene Meldung)
local testWords = {}
local p = io.popen('ls "' .. tests .. '"/*.lua 2>/dev/null')
for path in p:lines() do
    if not path:find("test_aufraeumen_217", 1, true) then
        local src = read(path)
        if src then
            local code, strs = scan(src)
            addWords(testWords, (code:gsub("\1%d+\1", " ")))
            for _, s in ipairs(strs) do addWords(testWords, s) end
        end
    end
end
p:close()

local problems = {}
local function report(text) problems[#problems + 1] = text end

-- 1. Funktionen
local unused = {}
for name, n in pairs(defs) do
    if (words[name] or 0) <= n then unused[#unused + 1] = name end
end
table.sort(unused)
local flagged = {}
for _, name in ipairs(unused) do
    flagged[name] = true
    if not KEEP_FUNCTIONS[name] then
        local how = (testWords[name] or 0) > 0 and "nur in Tests benutzt" or "nie aufgerufen"
        report(("Funktion %s (%s): %s"):format(name, defWhere[name], how))
    end
end
for name in pairs(KEEP_FUNCTIONS) do
    if not flagged[name] then report("Ausnahme nicht mehr noetig, streichen: Funktion " .. name) end
end

-- 2. Englische Texte: Locale-Dateien mit einer Attrappe laden, Schluessel = deutsche Texte
local upper = {}
for s in pairs(literals) do upper[s:upper()] = true end
local ONE = {EN = {}}
_G.ProjectONE = ONE
local keyFile = {}
for _, path in ipairs(localeFiles) do
    local before = {}
    for k in pairs(ONE.EN) do before[k] = true end
    local chunk = assert(loadfile(path))
    chunk("Test", ONE)
    for k in pairs(ONE.EN) do
        if not before[k] then keyFile[k] = path:gsub("^" .. root:gsub("%p", "%%%0") .. "/", "") end
    end
end
local unusedTexts = {}
for k in pairs(ONE.EN) do
    if type(k) == "string" and not literals[k] and not upper[k] then unusedTexts[#unusedTexts + 1] = k end
end
table.sort(unusedTexts)
local flaggedText = {}
for _, k in ipairs(unusedTexts) do
    flaggedText[k] = true
    if not KEEP_TEXTS[k] then report(("Text ohne Verwendung (%s): %q"):format(keyFile[k] or "?", k)) end
end
for k in pairs(KEEP_TEXTS) do
    if not flaggedText[k] then report(("Ausnahme nicht mehr noetig, streichen: Text %q"):format(k)) end
end

if #problems > 0 then
    error("Aufraeum-Waechter: " .. #problems .. " Fund(e)\n  " .. table.concat(problems, "\n  "), 0)
end
local nKeys = 0
for _ in pairs(ONE.EN) do nKeys = nKeys + 1 end
print(("OK: %d Dateien, %d Funktionen, %d englische Texte ohne ungenutzte Reste"):format(#files, (function()
    local c = 0 for _ in pairs(defs) do c = c + 1 end return c end)(), nKeys))
