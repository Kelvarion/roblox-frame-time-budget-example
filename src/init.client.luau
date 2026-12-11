--!strict
-- Prints a frame-time report every few seconds while you play. Remove it before you ship.

local RunService = game:GetService("RunService")

local FrameBudget = require(script:WaitForChild("FrameBudget"))

local budget = FrameBudget.new(300, 60)
local since = 0

RunService.Heartbeat:Connect(function(dt)
	budget:Add(dt)
	since += dt
	if since >= 5 then
		since = 0
		local stats = budget:Stats()
		local verdict = budget:Check()
		print(
			string.format(
				"frames %d | %.0f fps | p95 %.1f ms | worst %.1f ms | %s",
				stats.frames,
				stats.fps,
				stats.p95 * 1000,
				stats.worst * 1000,
				if verdict.ok then verdict.reason else "OVER BUDGET: " .. verdict.reason
			)
		)
	end
end)
