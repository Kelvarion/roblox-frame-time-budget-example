-- Run with Lune: lune run tests/framebudget
local FrameBudget = require("../src/FrameBudget")

local function check(name: string, ok: boolean)
	if not ok then
		error("FAILED: " .. name)
	end
	print("ok  " .. name)
end

local function near(a: number, b: number): boolean
	return math.abs(a - b) < 1e-9
end

do
	local budget = FrameBudget.new(10, 60)
	local stats = budget:Stats()
	check("an empty window reports zeros and no division by zero", stats.frames == 0 and stats.fps == 0 and stats.worst == 0)
	check("an empty window passes", budget:Check().ok)
end

do
	local budget = FrameBudget.new(10, 60)
	for _ = 1, 10 do
		budget:Add(0.01)
	end
	local stats = budget:Stats()
	check("steady frames: average and fps", near(stats.average, 0.01) and near(stats.fps, 100) and stats.frames == 10)
	check("steady frames: p95 and worst equal the frame time", near(stats.p95, 0.01) and near(stats.worst, 0.01) and stats.over == 0)
end

do
	local budget = FrameBudget.new(20, 60)
	for _ = 1, 19 do
		budget:Add(0.01)
	end
	budget:Add(0.5)
	local stats = budget:Stats()
	check("one spike shows in worst but not in p95 of 20 frames", near(stats.worst, 0.5) and near(stats.p95, 0.01))
	check("over counts frames slower than the target", near(stats.over, 1 / 20))
end

do
	local budget = FrameBudget.new(3, 60)
	for _, seconds in { 0.5, 0.5, 0.5, 0.01, 0.01, 0.01 } do
		budget:Add(seconds)
	end
	local stats = budget:Stats()
	check("the window keeps only the latest frames", stats.frames == 3 and near(stats.worst, 0.01))
end

do
	local budget = FrameBudget.new(10)
	for _, bad in { 0, -1, 0 / 0, math.huge } do
		budget:Add(bad)
	end
	check("bad frame times are ignored", budget:Stats().frames == 0)
	budget:Add("fast" :: any)
	check("a non-number is ignored", budget:Stats().frames == 0)
end

do
	local budget = FrameBudget.new(100, 60)
	for _ = 1, 20 do
		budget:Add(0.01)
	end
	check("too few frames passes with a reason", budget:Check(nil, 30).ok and budget:Check(nil, 30).reason == "not enough frames yet")
	for _ = 1, 20 do
		budget:Add(0.05)
	end
	local verdict = budget:Check()
	check("many slow frames fail the budget", not verdict.ok and string.find(verdict.reason, "50%%") ~= nil)
	check("a looser allowance passes the same frames", budget:Check(0.6).ok)
	budget:Reset()
	check("reset empties the window", budget:Stats().frames == 0)
end

print("all frame budget tests passed")
