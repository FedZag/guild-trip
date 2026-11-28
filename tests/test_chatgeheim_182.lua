-- Lua-Fehler 27.11.2026 (Spieltest, Boss in einer Instanz): Chat.lua:421 „attempt to compare local 'author'
-- (a secret string value)“. Forever schickt Bossrufe mit geheimem Absender (teils auch geheimem Text).
-- Geheimer Absender -> Nachricht ohne Namen; geheimer Text -> auslassen; nie ein Lua-Fehler.
local root = arg[1] or "src"
date, time = os.date, function() return 1800000000 end
local secret = setmetatable({}, {__eq = function() error("attempt to compare a secret string value") end,
    __index = function() error("attempt to index a secret string value") end})
issecretvalue = function(v) return rawequal(v, secret) end
C_FriendList = {IsIgnored = function() return false end}
_G.ProjectONE = {db = {}}
local c = {}
assert(loadfile(root .. "/ONE_Chat/Chat.lua"))("ONE_Chat", c)
local Chat = c.Chat
local ok, e = pcall(Chat.OnEvent, Chat, "CHAT_MSG_MONSTER_YELL", "Ihr werdet sterben!", secret, "", "", "", "", 0, 0, "", 0, 5, secret)
assert(ok, tostring(e))
assert(e and e.text == "Ihr werdet sterben!" and e.author == "" and e.guid == nil, "Ruf ohne Namen")
ok, e = pcall(Chat.OnEvent, Chat, "CHAT_MSG_RAID_BOSS_EMOTE", secret, secret, "", "", "", "", 0, 0, "", 0, 6, "")
assert(ok and e == nil, "geheimer Text: ausgelassen, kein Fehler")
-- normale Nachrichten unberuehrt (auch leere Felder)
ok, e = pcall(Chat.OnEvent, Chat, "CHAT_MSG_MONSTER_SAY", "Hallo", "Thrall", "", "", "", "", 0, 0, "", 0, 7, nil)
assert(ok and e and e.author == "Thrall")
print("OK test_chatgeheim_182")
-- WoW-Chatzeile mit geheimem Text (Spieltest 27.11.2026, Chat.lua:633 'stack' geheim): still ignorieren
c.Hider = {Enabled = function() return true end}
debugstack = function() return secret end
assert(pcall(Chat.OnBlizzardLine, nil, "normal"), "geheimer Aufrufstapel")
assert(pcall(Chat.OnBlizzardLine, nil, secret), "geheimer Text")
assert(Chat.AddonFromStack(secret) == nil)
print("OK test_chatgeheim_182 (Teil 2)")
