-- Erzeugt src/ONE_Leveling/ZoneDetour.lua: Umweg-Faktor zwischen zwei Gebieten (Wegenetz-Laenge / Luftlinie), damit die
-- Quest-Fuehrung Laufwege ueber Gebirge/Fluesse (Brachland -> Mulgore) nicht als Luftlinie x 1,3 unterschaetzt.
-- Im Spiel wird nichts gerechnet, nur nachgeschlagen (29.11.2026).
--   lua5.1 scripts/bake_zone_detour.lua <shortest-path-forever-Ordner>
local spf = assert(arg[1], "Ordner von shortest-path-forever angeben")
local root = "."
local spfns = {}
assert(loadfile(spf .. "/Data/Zones.lua"))("ShortestPathForever", spfns)
local Z = spfns.Zones
_G.ProjectONE = {db = {}}
local nav = {}
assert(loadfile(root .. "/src/ONE_Nav/Routes.lua"))("ONE_Nav", nav)
assert(loadfile(root .. "/src/ONE_Routes/Data.lua"))()
local R = nav.Routes
local DETOUR, TRUST, MINDIST, SAMPLES = 1.3, 1.15, 600, 8
-- Weltpunkt -> Gebiet (kleinster passender Rahmen, keine Staedte: die haben eigene Zuschlaege)
local function MapOf(c, wx, wy)
    local best, score
    for m, z in pairs(Z) do
        if z.map == c and not z.city and wx >= z.minX and wx <= z.maxX and wy >= z.minY and wy <= z.maxY then
            local u, v = (z.maxY - wy) / (z.maxY - z.minY), (z.maxX - wx) / (z.maxX - z.minX)
            local sc = math.max(math.abs(u - .5), math.abs(v - .5))
            if not score or sc < score then best, score = m, sc end
        end
    end
    return best
end
local out, lines = {}, 0
for c in pairs(GuildTripRoutes.R) do
    local net = R:Net(c)
    if net then
        local byZone = {}
        for n = 1, net.count do
            local m = MapOf(c, net.x[n], net.y[n])
            if m then byZone[m] = byZone[m] or {} table.insert(byZone[m], n) end
        end
        -- Stichprobe je Gebiet: gleichmaessig verteilte Knoten
        local samples = {}
        for m, list in pairs(byZone) do
            if #list >= 3 then
                local s = {}
                for k = 1, SAMPLES do s[#s + 1] = list[math.floor((k - .5) / SAMPLES * #list) + 1] end
                samples[m] = s
            end
        end
        for ma, sa in pairs(samples) do
            for mb, sb in pairs(samples) do
                if ma < mb then
                    local ratios = {}
                    for _, na in ipairs(sa) do
                        local field = R:Field(c, net.x[na], net.y[na])
                        for _, nb in ipairs(sb) do
                            local d = math.sqrt((net.x[na] - net.x[nb]) ^ 2 + (net.y[na] - net.y[nb]) ^ 2)
                            local nd = field and field[nb]
                            if nd and d >= MINDIST then ratios[#ratios + 1] = nd / d end
                        end
                    end
                    if #ratios >= 6 then
                        table.sort(ratios)
                        local med = ratios[math.floor(#ratios / 2) + 1]
                        if med > DETOUR * TRUST then
                            out[ma] = out[ma] or {} out[mb] = out[mb] or {}
                            local r = math.floor(med * 100 + .5) / 100
                            out[ma][mb], out[mb][ma] = r, r
                            lines = lines + 1
                        end
                    end
                end
            end
        end
    end
end
local keys = {}
for m in pairs(out) do keys[#keys + 1] = m end
table.sort(keys)
local f = assert(io.open(root .. "/src/ONE_Leveling/ZoneDetour.lua", "w"))
f:write("-- Guild Trip – ERZEUGT von scripts/bake_zone_detour.lua aus dem Wegenetz (ONE_Routes), NICHT von Hand aendern.\n")
f:write("-- Umweg-Faktor zwischen zwei Gebieten (Weglaenge / Luftlinie, Median), nur wo deutlich ueber 1,3.\n")
f:write("local _, lev = ...\nlev.ZONE_DETOUR = {\n")
for _, m in ipairs(keys) do
    local inner = {}
    local ks = {}
    for k in pairs(out[m]) do ks[#ks + 1] = k end
    table.sort(ks)
    for _, k in ipairs(ks) do inner[#inner + 1] = ("[%d] = %.2f"):format(k, out[m][k]) end
    f:write(("    [%d] = {%s},\n"):format(m, table.concat(inner, ", ")))
end
f:write("}\n")
f:close()
print(("ZoneDetour: %d Gebietspaare mit Umweg"):format(lines))
