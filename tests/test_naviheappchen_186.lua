-- Offline-Test: Navi-Wegsuche in Haeppchen (Leistung 28.11.2026: Spitze 96 ms bei Nav)
local root = arg[1] or "src"
_G.ProjectONE = {db = {}}
local nav = {}
assert(loadfile(root .. "/ONE_Nav/Routes.lua"))("ONE_Nav", nav)
assert(loadfile(root .. "/ONE_Routes/Data.lua"))()
local R = nav.Routes
local net = R:Net(1)
R.EdgeIndex(net)
-- Linien werden einmal gelesen und gemerkt
local p1 = R.Poly(net, 5)
assert(R.Poly(net, 5) == p1 and net.poly[5] == p1, "Linie gemerkt")
local out = {}
R.EdgePoints(net, -5, out)
assert(out[#out] == p1[1] and #out == #p1 - 1, "rueckwaerts ohne Anfangspunkt")
-- gleiche Route am Stueck und in Haeppchen
local fx, fy, tx, ty = net.x[100] + 50, net.y[100] + 50, net.x[1900] + 50, net.y[1900] + 50
local whole = R:Find(1, fx, fy, tx, ty)
assert(whole and whole.length > 0)
R.async, R.SLICE_MS = true, 0
local h, r, done, frames = {}, nil, false, 0
while not done do r, _, done = R:FindStep(h, "new", 1, fx, fy, tx, ty) frames = frames + 1 end
assert(frames > 3, "ueber mehrere Bilder verteilt: " .. frames)
assert(r and math.abs(r.length - whole.length) < .001, "gleiches Ergebnis")
-- Steer: waehrend der Suche Luftlinie (nil), danach Route
local holder = {}
assert(R:Steer(holder, 1, fx, fy, tx, ty, 1) == nil and holder.findJob, "erst rechnen")
local p
local n = 0
for t = 1, 5000 do n = t p = R:Steer(holder, 1, fx, fy, tx, ty, 1) if p or not holder.findJob then break end end
assert(p and holder.route and not holder.findJob, "dann Route")
-- Neues Ziel waehrend der Suche: Auftrag beginnt neu
local h2 = {}
R:FindStep(h2, "new", 1, fx, fy, tx, ty)
local job = h2.findJob
R:FindStep(h2, "new", 1, fx, fy, tx + 500, ty)
assert(h2.findJob ~= job, "neues Ziel -> neuer Auftrag")
-- ausserhalb des Spiels (async aus) wie immer am Stueck
R.async = false
local r3, _, d3 = R:FindStep({}, "new", 1, fx, fy, tx, ty)
assert(d3 and r3, "am Stueck")
-- Index im Spiel je Bild begrenzt (Zeitbudget statt fester Kantenzahl)
local src = io.open(root .. "/ONE_Nav/Routes.lua"):read("*a")
assert(src:find("until Clock() - t > 3", 1, true), "Index-Haeppchen nach Zeit")
assert(io.open(root .. "/ONE_Nav/Init.lua"):read("*a"):find("nav.Routes.async = true", 1, true), "im Spiel eingeschaltet")
-- im Spiel rechnet der Auftrag jedes Bild selbst weiter (nicht nur, wenn der Pfeil fragt)
R.async = true
local q = {}
C_Timer = {After = function(_, f) q[#q + 1] = f end}
local h4 = {}
assert(select(3, R:FindStep(h4, "new", 1, fx, fy, tx, ty)) == false)
local ticks = 0
while #q > 0 and ticks < 100000 do table.remove(q, 1)() ticks = ticks + 1 end
assert(h4.findJob.finished, "ohne weitere Fragen fertig geworden")
local r4, _, d4 = R:FindStep(h4, "new", 1, fx, fy, tx, ty)
assert(d4 and r4 and math.abs(r4.length - whole.length) < .001 and not h4.findJob, "Ergebnis abgeholt")
-- verworfener Auftrag rechnet nicht weiter
local h5 = {}
R:FindStep(h5, "new", 1, fx, fy, tx, ty)
local old = h5.findJob
R:FindStep(h5, "new", 1, fx, fy, tx + 600, ty)
assert(old.dropped, "altes Ziel verworfen")
C_Timer = nil
print("OK test_naviheappchen_186")
