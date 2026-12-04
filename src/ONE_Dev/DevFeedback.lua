-- Guild Trip Entwickler: Rueckmeldungen aus /trip feedback empfangen (Gegenstueck zu ONE_Core/Feedback.lua).
-- Setzt die Stuecke zusammen, legt sie in GuildTripDevDB.feedback ab (mit Absender – die Spieler wissen das),
-- zeigt sie im Chat und bestaetigt dem Absender den Empfang ("OK:<id>"). /trip rueckmeldungen listet alle.
local ONE = _G.ProjectONE
if not ONE then return end
local DF = {prefix = "ONEFB1", pending = {}}
ONE.DevFeedback = DF

local function Store()
    local db = (ONE.DevDB and ONE:DevDB()) or ONE.db
    db.feedback = type(db.feedback) == "table" and db.feedback or {}
    return db.feedback
end
DF.Store = Store

function DF:Receive(prefix, msg, channel, sender)
    if prefix ~= self.prefix or channel ~= "WHISPER" or type(msg) ~= "string" or type(sender) ~= "string" then return end
    local id, count = msg:match("^H:(%w+):(%d+)$")
    if id then
        self.pending[sender .. id] = {id = id, count = tonumber(count), parts = {}, got = 0}
        return
    end
    local cid, index, payload = msg:match("^C:(%w+):(%d+):(.*)$")
    local job = cid and self.pending[sender .. cid]
    if not job then return end
    index = tonumber(index)
    if not job.parts[index] then job.parts[index], job.got = payload, job.got + 1 end
    if job.got < job.count then return end
    self.pending[sender .. cid] = nil
    local text = table.concat(job.parts)
    local version, body = text:match("^([^\n]*)\n(.*)$")
    local list = Store()
    local dup = false
    for _, e in ipairs(list) do if e.id == cid and e.from == sender then dup = true end end
    if not dup then
        list[#list + 1] = {id = cid, from = sender, v = version or "?", text = body or text,
            at = date and date("%Y-%m-%d %H:%M") or "?"}
        ONE:Print(("|cffffd100Rückmeldung von %s (%s):|r %s"):format(sender, version or "?", body or text))
    end
    local CI = rawget(_G, "C_ChatInfo")
    if CI and type(CI.SendAddonMessage) == "function" then pcall(CI.SendAddonMessage, self.prefix, "OK:" .. cid, "WHISPER", sender) end
end

function DF:List()
    local list = Store()
    if #list == 0 then ONE:Print("Noch keine Rückmeldungen.") return end
    ONE:Print(("%d Rückmeldungen:"):format(#list))
    for i = math.max(1, #list - 19), #list do
        local e = list[i]
        ONE:Print(("  %s  %s (%s): %s"):format(e.at or "?", e.from or "?", e.v or "?", e.text or ""))
    end
end

function DF:Initialize()
    local CI = rawget(_G, "C_ChatInfo")
    if CI and type(CI.RegisterAddonMessagePrefix) == "function" then pcall(CI.RegisterAddonMessagePrefix, self.prefix) end
    local f = CreateFrame("Frame")
    f:RegisterEvent("CHAT_MSG_ADDON")
    f:SetScript("OnEvent", function(_, _, ...) pcall(DF.Receive, DF, ...) end)
    if ONE.RegisterSlash then ONE:RegisterSlash("rueckmeldungen", function() DF:List() end, "Rückmeldungen der Spieler (Entwickler)") end
end
DF:Initialize()
