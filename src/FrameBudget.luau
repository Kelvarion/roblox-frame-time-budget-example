--!strict
-- Rolling frame-time statistics and a pass/fail check against a target frame rate. No Roblox services,
-- so Lune can test it: you feed it frame times (seconds) and read the numbers back.

local FrameBudget = {}
FrameBudget.__index = FrameBudget

export type Stats = {
	frames: number, -- how many frames are in the window
	average: number, -- seconds
	fps: number, -- 1 / average
	p95: number, -- seconds: 95 percent of frames were this fast or faster
	worst: number, -- seconds
	over: number, -- fraction of frames slower than the target frame time, 0 to 1
}

export type Verdict = { ok: boolean, reason: string }

-- `size` is how many recent frames to keep. `target` is the frame rate you want (default 60).
function FrameBudget.new(size: number?, target: number?)
	return setmetatable({
		size = math.max(1, math.floor(size or 300)),
		target = target or 60,
		times = {} :: { number },
		next = 1,
	}, FrameBudget)
end

-- Adds one frame time in seconds. Zero, negative, NaN and infinite values are ignored.
function FrameBudget.Add(self: any, seconds: number)
	if type(seconds) ~= "number" or seconds ~= seconds or seconds <= 0 or seconds == math.huge then
		return
	end
	self.times[self.next] = seconds
	self.next = self.next % self.size + 1
end

function FrameBudget.Stats(self: any): Stats
	local count = #self.times
	if count == 0 then
		return { frames = 0, average = 0, fps = 0, p95 = 0, worst = 0, over = 0 }
	end
	local sorted = table.clone(self.times)
	table.sort(sorted)
	local sum, over = 0, 0
	local limit = 1 / self.target
	for _, seconds in sorted do
		sum += seconds
		if seconds > limit then
			over += 1
		end
	end
	local average = sum / count
	return {
		frames = count,
		average = average,
		fps = 1 / average,
		p95 = sorted[math.max(1, math.ceil(count * 0.95))],
		worst = sorted[count],
		over = over / count,
	}
end

-- Is the window good enough? Needs a few frames first. `allowedOver` is the share of slow frames you accept.
function FrameBudget.Check(self: any, allowedOver: number?, minimumFrames: number?): Verdict
	local stats = FrameBudget.Stats(self)
	if stats.frames < (minimumFrames or 30) then
		return { ok = true, reason = "not enough frames yet" }
	end
	local allowed = allowedOver or 0.05
	if stats.over > allowed then
		return {
			ok = false,
			reason = string.format("%.0f%% of frames were slower than %.1f ms", stats.over * 100, 1000 / self.target),
		}
	end
	return { ok = true, reason = "within budget" }
end

function FrameBudget.Reset(self: any)
	table.clear(self.times)
	self.next = 1
end

return FrameBudget
