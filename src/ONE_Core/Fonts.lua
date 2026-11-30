-- Guild Trip: eigene Schrift-Vorlagen (Nutzer 30.11.2026: "dem Stil entsprechend etwas moderner").
-- Je benutzter WoW-Vorlage (GameFontHighlightSmall …) gibt es eine Guild-Trip-Kopie "GTFont_<Name>" mit derselben
-- Farbe, aber moderner Schrift (Noto Sans, SIL OFL 1.1). Nur Guild-Trip-Fenster benutzen die Kopien – der Rest von WoW
-- bleibt unveraendert. Ein Schalter (Optionen › Darstellung) stellt auf die WoW-Schrift zurueck.
local _, ONE = ...
local Fonts = {}
ONE.Fonts = Fonts

Fonts.DIR = "Interface\\AddOns\\ONE_Core\\Fonts\\"
Fonts.FILE = {regular = Fonts.DIR .. "NotoSans-Medium.ttf", bold = Fonts.DIR .. "NotoSans-Bold.ttf"}
-- Noto Sans wirkt bei gleicher Punktgroesse etwas groesser als die WoW-Schrift (hoehere Kleinbuchstaben)
Fonts.SCALE = .94
Fonts.NAMES = {"GameFontNormal", "GameFontNormalSmall", "GameFontNormalLarge", "GameFontNormalHuge",
    "GameFontHighlight", "GameFontHighlightSmall", "GameFontHighlightLarge", "GameFontDisable", "GameFontDisableSmall",
    "NumberFontNormalSmall", "ChatFontNormal"}
-- etwas Luft zwischen umbrochenen Zeilen (Nutzer 30.11.2026: "manches wirkt zusammengequetscht"); einzeilige Texte
-- aendert das nicht
Fonts.SPACING = 2
Fonts.BOLD = {GameFontNormalLarge = true, GameFontNormalHuge = true, GameFontHighlightLarge = true}
Fonts.objects = {}

function Fonts.Modern()
    return not (ONE.db and ONE.db.modernFont == false)   -- Standard an
end
-- Schriftdatei fuer eigene SetFont-Aufrufe (Kit, Kasten): modern oder die der WoW-Vorlage
function Fonts.File(bold, fallback)
    if Fonts.Modern() then return bold and Fonts.FILE.bold or Fonts.FILE.regular end
    return fallback
end

function Fonts:Apply(name)
    local obj, base = self.objects[name], rawget(_G, name)
    if not (obj and base) then return end
    if obj.SetFontObject then obj:SetFontObject(base) end           -- Farbe, Schatten, Groesse wie WoW
    local ok, file, size, flags = pcall(base.GetFont, base)
    if not (ok and type(size) == "number") then return end
    -- Schriftgroesse aus Optionen › Darstellung (Kit) gilt fuer alle Guild-Trip-Texte
    local scale = (ONE.Kit and ONE.Kit.Settings and ONE.Kit.Settings().fontScale) or 1
    if obj.SetSpacing then pcall(obj.SetSpacing, obj, Fonts.SPACING) end
    if Fonts.Modern() then
        pcall(obj.SetFont, obj, Fonts.BOLD[name] and Fonts.FILE.bold or Fonts.FILE.regular, size * Fonts.SCALE * scale, flags or "")
    elseif math.abs(scale - 1) > .001 then
        pcall(obj.SetFont, obj, file, size * scale, flags or "")
    end
end
function Fonts:ApplyAll()
    for name in pairs(self.objects) do self:Apply(name) end
    if ONE.Kit and ONE.Kit.ApplyAllFonts then pcall(ONE.Kit.ApplyAllFonts, ONE.Kit) end
end

-- Vorlagen gleich beim Laden anlegen (andere Teile benutzen sie per Name)
if type(CreateFont) == "function" then
    for _, name in ipairs(Fonts.NAMES) do
        local obj = CreateFont("GTFont_" .. name)
        Fonts.objects[name] = obj
        Fonts:Apply(name)
    end
end
-- Einstellungen sind erst nach dem Laden der SavedVariables da: dann noch einmal anwenden
if type(CreateFrame) == "function" then
    local f = CreateFrame("Frame")
    pcall(f.RegisterEvent, f, "PLAYER_LOGIN")
    f:SetScript("OnEvent", function() Fonts:ApplyAll() end)
end

if ONE.RegisterFeature then
    ONE:RegisterFeature("core.modernFont", {label = "Moderne Schrift in Guild Trip",
        tooltip = "Guild-Trip-Fenster in einer modernen, gut lesbaren Schrift (Noto Sans). Aus: die normale WoW-Schrift. Der Rest von WoW bleibt immer unverändert.",
        get = function() return Fonts.Modern() end,
        set = function(on) if ONE.db then ONE.db.modernFont = on and true or false end Fonts:ApplyAll() end})
end
