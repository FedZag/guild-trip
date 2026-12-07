-- Offline-Test 07.12.2026: GameTooltip:SetText(text, r, g, b, alpha, wrap) – Forever bricht ab, wenn an der
-- Alpha-Stelle true/false steht („bad argument #5 to 'SetText'“, Gilde › Übersicht › In der Gilde los).
-- Sucht in allen Addon-Dateien SetText/AddLine-Aufrufe mit Wahrheitswert an Stelle 5 bzw. falscher Stelle.
local root = arg[1] or "src"
local bad = {}
local p = io.popen('find "' .. root .. '" -name "*.lua"')
for file in p:lines() do
    local n = 0
    for line in io.lines(file) do
        n = n + 1
        local code = line:gsub("%-%-.*$", "")
        -- SetText(x, a, b, c, true/false) = Wahrheitswert an der Alpha-Stelle
        for args in code:gmatch(":SetText(%b())") do
            local parts = {}
            for a in args:sub(2, -2):gmatch("[^,]+") do parts[#parts + 1] = a:match("^%s*(.-)%s*$") end
            if #parts == 5 and (parts[5] == "true" or parts[5] == "false") then
                bad[#bad + 1] = file .. ":" .. n .. ": " .. line:match("^%s*(.-)%s*$")
            end
        end
    end
end
p:close()
assert(#bad == 0, "SetText mit true/false als Alpha (richtig: text, r, g, b, 1, true):\n" .. table.concat(bad, "\n"))
print("OK test_tooltip_args_216")
