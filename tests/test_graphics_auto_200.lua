-- Offline-Test 0.9.5: Optionen › Grafik › „Für deinen Rechner“ – Grafikkarte einordnen, Bildrate messen,
-- Vorschlag mit Rueckfrage, Sicherung („Wie vorher“), Vorlagen/Einloggen lassen die Grafikqualitaet in Ruhe.
local root = arg[1] or "src"
local printed = {}
local ONE = {db = {}, slashCommands = {}}
function ONE:Print(s) printed[#printed + 1] = s end
function ONE:RegisterSlash(name, fn) self.slashCommands[name] = fn return true end
_G.ProjectONE = ONE
function ONE:ShowPopup(n, ...) return StaticPopup_Show(n, ...) end -- wie ONE_Core/Core.lua (ohne Ebene)
local frames = {}
CreateFrame = function()
    local f = {RegisterEvent = function() end, UnregisterEvent = function() end, scripts = {}}
    function f:SetScript(what, fn) self.scripts[what] = fn end
    frames[#frames + 1] = f
    return f
end
local defaults = {graphicsQuality = "5", raidGraphicsQuality = "3", useMaxFPS = "0", maxFPS = "200", useMaxFPSBk = "0",
    maxFPSBk = "60", groundEffectDensity = "48", weatherDensity = "2"}
local cvars = {graphicsQuality = "9", raidGraphicsQuality = "6", useMaxFPS = "1", maxFPS = "60", useMaxFPSBk = "1",
    maxFPSBk = "30", groundEffectDensity = "48", weatherDensity = "2", gxAdapter = "NVIDIA GeForce RTX 4090 Laptop GPU",
    graphicsShadowQuality = "4", graphicsViewDistance = "9", raidGraphicsShadowQuality = "3", graphicsParticleDensity = "4"}
-- Werte je Stufe wie im Spiel (vereinfacht): Schatten hoechstens 4, Partikel = Stufe, Sichtweite = Stufe
GetGraphicsCVarValueForQualityLevel = function(cvar, q, raid)
    if cvar:find("ShadowQuality") then return math.min(q, 4) end
    return q
end
C_CVar = {
    GetCVar = function(n) return cvars[n] end,
    GetCVarDefault = function(n) return defaults[n] end,
    SetCVar = function(n, v) cvars[n] = tostring(v) return true end,
}
C_VideoOptions = {GetGxAdapterInfo = function()
    return {{name = "NVIDIA GeForce RTX 4090 Laptop GPU", isLowPower = false, isExternal = false}}
end}
assert(loadfile(root .. "/ONE_Core/Graphics.lua"))("ONE_Core", ONE)
local G = ONE.Graphics
G:Initialize()

-- 1) Grafikkarte einordnen
local function Tier(n, low) local t, l = G.Tier(n, low) return t, l end
assert(select(1, Tier("NVIDIA GeForce RTX 4090 Laptop GPU")) == 4 and select(2, Tier("NVIDIA GeForce RTX 4090 Laptop GPU")))
assert(Tier("NVIDIA GeForce RTX 3060") == 3 and not select(2, Tier("NVIDIA GeForce RTX 3060")))
assert(Tier("NVIDIA GeForce RTX 2060") == 2 and Tier("NVIDIA GeForce RTX 4050 Laptop GPU") == 2)
assert(Tier("NVIDIA GeForce GTX 1660 SUPER") == 2 and Tier("NVIDIA GeForce GTX 1050 Ti") == 1)
assert(Tier("AMD Radeon RX 7900 XTX") == 4 and Tier("AMD Radeon RX 6700 XT") == 3 and Tier("AMD Radeon RX 6600") == 2)
assert(Tier("Intel(R) UHD Graphics 620") == 1 and select(2, Tier("Intel(R) UHD Graphics 620")), "Onboard = schwach, wie Laptop")
assert(Tier("AMD Radeon(TM) Graphics") == 1)
assert(Tier("Intel(R) Arc(TM) A770 Graphics") == 3)
assert(Tier("Irgendwas") == nil and Tier(nil) == nil)
assert(Tier("NVIDIA GeForce RTX 3080", true) == 1, "Stromspar-Chip zaehlt als schwach")

-- 2) Vorschlag
-- Stufen intern 0..9 (Menue 1..10)
local rec = G.Recommend("NVIDIA GeForce RTX 4090 Laptop GPU", false, 43, "9")
assert(rec.graphicsQuality == 6 and rec.raidGraphicsQuality == 3, "starker Laptop -> intern 6 (Menue 7): " .. rec.graphicsQuality)
assert(rec.maxFPS == 60 and rec.maxFPSBk == 30 and rec.useMaxFPS == 1 and rec.useMaxFPSBk == 1, "Laptop: 60 / 30")
rec = G.Recommend("NVIDIA GeForce RTX 3060", false, 90, "4")
assert(rec.graphicsQuality == 6 and rec.maxFPS == 120, "Desktop darf hoeher")
rec = G.Recommend("NVIDIA GeForce GTX 1050 Ti", false, 25, "4")
assert(rec.graphicsQuality == 2, "schwache Karte ruckelt -> zwei Stufen unter der jetzigen")
rec = G.Recommend("NVIDIA GeForce RTX 3060", false, 25, "8")
assert(rec.graphicsQuality == 6, "starke Karte: Bildrate zaehlt nicht (Prozessor bremst)")
rec = G.Recommend(nil, false, 25, "6")
assert(rec.graphicsQuality == 4, "unbekannte Karte: nach Bildrate")
rec = G.Recommend(nil, false, 70, "6")
assert(rec.graphicsQuality == 6, "unbekannt und fluessig: bleibt")
assert(G.Recommend("Intel(R) UHD Graphics", true, 20, "1").graphicsQuality == 0, "nie unter 0 (Menue 1)")

-- 3) Rueckfrage zeigt nur Aenderungen
local lines = G.Changes(G.Recommend("NVIDIA GeForce RTX 4090 Laptop GPU", false, 43, "9"))
assert(#lines == 3 and lines[1]:find("Grafikqualität: 10 › 7", 1, true) and lines[2]:find("Schlachtzügen: 7 › 4", 1, true)
    and lines[3]:find("Schatten", 1, true), table.concat(lines, " | "))
local subs = G.SubChanges(G.Recommend("NVIDIA GeForce RTX 4090 Laptop GPU", false, 43, "9"))
assert(subs.graphicsViewDistance == 6 and subs.graphicsParticleDensity == 6 and subs.graphicsShadowQuality == nil
    and subs.raidGraphicsShadowQuality == nil and subs.graphicsSSAO == nil, "nur vorhandene, abweichende Unterpunkte")
assert(G.SubValue("graphicsParticleDensity", 0, false) == 1, "Partikel nie ganz aus")

-- 4) Knopf: 5 Sekunden messen, dann (ohne Spiel-Dialog) uebernehmen
local fps = 43
GetFramerate = function() return fps end
assert(G:AutoStart())
assert(printed[#printed]:find("5 Sekunden", 1, true))
assert(not G:AutoStart(), "nicht doppelt messen")
local f = G.measureFrame
for _ = 1, 60 do if f.scripts.OnUpdate then f.scripts.OnUpdate(f, .1) end end
assert(not G.measuring and f.scripts.OnUpdate == nil)
assert(cvars.graphicsQuality == "6" and cvars.raidGraphicsQuality == "3", "uebernommen")
assert(cvars.graphicsViewDistance == "6" and cvars.graphicsShadowQuality == "4", "Unterpunkte mit")
assert(printed[#printed]:find("Wie vorher", 1, true))
local store = ONE.db.graphics
assert(store.backup.graphicsQuality == "9" and store.backup.raidGraphicsQuality == "6" and store.preset == "auto")
assert(store.backup.graphicsViewDistance == "9" and store.autoCheck and store.autoCheck.subApi)

-- 5) Vorlage laesst die Grafikqualitaet stehen; Einloggen setzt sie nicht zurueck
assert(G:ApplyPreset("klar"))
assert(cvars.graphicsQuality == "6" and cvars.weatherDensity == "0")
store.reapply = true
cvars.graphicsQuality = "8" -- im WoW-Menue selbst geaendert
G:Reapply()
assert(cvars.graphicsQuality == "8", "selbst gewaehlte Grafikqualitaet bleibt")
-- „WoW-Standard“: Grafikqualitaet zurueck auf den eigenen alten Wert, nicht auf den Standard
G:ResetAll(false)
assert(cvars.graphicsQuality == "9" and cvars.graphicsViewDistance == "9" and cvars.weatherDensity == "2", "Qualitaet auf alten Wert, Wetter auf Standard")
-- „Wie vorher“
cvars.graphicsQuality = "7"
store.values.graphicsQuality = 7
G:ResetAll(true)
assert(cvars.graphicsQuality == "9" and cvars.raidGraphicsQuality == "6" and not G:HasBackup())

-- 6) passt schon: nichts fragen
cvars.graphicsQuality, cvars.raidGraphicsQuality, cvars.graphicsViewDistance, cvars.graphicsParticleDensity = "6", "3", "6", "6"
local r, changes = G:AutoFinish(43)
assert(r and changes == nil and printed[#printed]:find("passt schon", 1, true), "ohne Spiel-Dialog: Chat")
-- mit Spiel-Dialog: Fenster mit OK statt nur Chat (Nutzer 09.12.2026)
local shown
StaticPopupDialogs, StaticPopup_Show = {}, function(name) shown = name end
local nPrinted = #printed
G:AutoFinish(43)
local d = StaticPopupDialogs.GUILDTRIP_GRAPHICS_INFO
assert(shown == "GUILDTRIP_GRAPHICS_INFO" and d.button1 == "OK" and not d.button2 and d.text:find("passt schon", 1, true)
    and d.text:find("Bilder pro Sekunde", 1, true) and #printed == nPrinted, "Fenster statt Chat")
StaticPopupDialogs, StaticPopup_Show = nil, nil
-- Messen mit Fenster: Countdown 5 › 1, Fenster zu, dann Ergebnis; Abbrechen stoppt (Nutzer 09.12.2026: „einen timer“)
do
    local hidden, label = {}, {}
    function label:SetText(v) self.v = v end
    StaticPopupDialogs = {}
    StaticPopup_Show = function(name) shown = name return {text = label} end
    StaticPopup_Hide = function(name) hidden[#hidden + 1] = name end
    InCombatLockdown = nil
    local n0 = #printed
    assert(G:AutoStart())
    local md = StaticPopupDialogs.GUILDTRIP_GRAPHICS_MEASURE
    assert(shown == "GUILDTRIP_GRAPHICS_MEASURE" and md.text:find("Noch 5 Sekunden", 1, true) and md.button1 == "Abbrechen", "Fenster mit Countdown")
    assert(#printed == n0, "keine Chat-Zeile, wenn das Fenster da ist")
    local mf = G.measureFrame
    local seen = {}
    for _ = 1, 49 do mf.scripts.OnUpdate(mf, .1) seen[label.v or ""] = true end
    assert(seen[G.MeasureText(4)] and seen[G.MeasureText(2)] and seen[G.MeasureText(1)], "zaehlt herunter")
    assert(G.MeasureText(1):find("Noch 1 Sekunde", 1, true) and not G.MeasureText(1):find("Sekunden", 1, true), "Einzahl")
    mf.scripts.OnUpdate(mf, .2)
    assert(not G.measuring and hidden[1] == "GUILDTRIP_GRAPHICS_MEASURE", "Fenster zu nach der Messung")
    -- Abbrechen
    assert(G:AutoStart())
    StaticPopupDialogs.GUILDTRIP_GRAPHICS_MEASURE.OnAccept()
    assert(not G.measuring and mf.scripts.OnUpdate == nil and printed[#printed]:find("abgebrochen", 1, true), "Abbrechen stoppt")
    StaticPopupDialogs, StaticPopup_Show, StaticPopup_Hide = nil, nil, nil
end
-- echter Helfer aus Core.lua: Dialog VOR dem Guild-Trip-Fenster (Nutzer 09.12.2026: Fenster „taucht nicht auf“)
do
    local core = {}
    local src = assert(io.open(root .. "/ONE_Core/Core.lua")):read("*a")
    local body = assert(src:match("(function ONE:ShowPopup.-\nend\n)"), "ONE:ShowPopup in Core.lua")
    assert(loadstring("local ONE = ...\n" .. body))(core)
    local hooks = {}
    local dlg = {strata = "DIALOG"}
    function dlg:SetFrameStrata(v) self.strata = v end
    function dlg:GetFrameStrata() return self.strata end
    function dlg:Raise() self.raised = true end
    function dlg:HookScript(k, fn) hooks[k] = fn end
    StaticPopup_Show = function() return dlg end
    assert(core:ShowPopup("X") == dlg and dlg.strata == "FULLSCREEN_DIALOG" and dlg.raised, "nach vorne")
    hooks.OnHide(dlg)
    assert(dlg.strata == "DIALOG", "nach dem Schliessen alte Ebene")
    StaticPopup_Show = nil
end


-- 7) im Kampf nicht
InCombatLockdown = function() return true end
assert(G:AutoStart() == false and printed[#printed]:find("Kampf", 1, true))
InCombatLockdown = nil
print("OK test_graphics_auto_200")
