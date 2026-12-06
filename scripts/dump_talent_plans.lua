-- Gibt die Talentplaene einer Klasse aus (Leveln + Situationen) fuer scripts/check_talent_order.py:  lua5.1 scripts/dump_talent_plans.lua PRIEST
local ONE = {db = {}} _G.ProjectONE = ONE
local c = {}
for _, f in ipairs({"Data.lua", "DataClasses.lua"}) do assert(loadfile("src/ONE_Classes/" .. f))("ONE_Classes", c) end
local cls = arg[1]
local def = c.Data.classes[cls]
local function out(label, t)
  if not t then return end
  local parts = {}
  for _, s in ipairs(t) do parts[#parts+1] = "{" .. s[1] .. ", " .. s[2] .. "}" end
  print(label .. "=" .. table.concat(parts, " "))
end
for i, b in ipairs(def.build) do
  out(def.specs[i], b.talents)
  for sit, o in pairs(b.situations or {}) do out(def.specs[i] .. "-" .. sit, o.talents) end
end
