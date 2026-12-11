# Roblox frame-time budget example

A small, tested Luau helper that keeps rolling frame-time statistics and tells you whether your game stays inside a frame-rate target.

MIT licensed. Free to copy into your game.

## What it gives you

- A window of the latest frame times (default 300 frames).
- Average, frames per second, the 95th percentile, the worst frame, and the share of frames slower than your target.
- `Check()`: a pass or fail with a reason, after enough frames. Useful for printing a warning in a test place.
- No Roblox services in the logic, so it runs under plain Lune.

## Files

- `src/FrameBudget.luau`: the helper
- `src/init.client.luau`: a LocalScript that prints a report every 5 seconds from `RunService.Heartbeat`
- `tests/framebudget.luau`: tests for steady frames, a spike, the window limit, bad values and the check

## Run the tests

```
rokit install
lune run tests/framebudget
```

## What this does not do

It measures how long frames take. It does not find the cause, and it does not look at your place's parts, lights or scripts. Use Studio's MicroProfiler to find the cause.

## Learn more

- Guide: [Roblox performance and lag checklist](https://kelvarionworks.com/roblox/performance-and-lag-checklist/)
- All free tools and guides: [kelvarionworks.com/roblox](https://kelvarionworks.com/roblox/)
- A static check of your place before it ships to phones (unanchored parts, shadow casters, legacy `wait()`, unchecked remotes), with a 0 to 100 score: [PulseAudit on the Creator Store](https://create.roblox.com/store/asset/113703683973641) ($14.99). It does not measure frame time; this sample does.
