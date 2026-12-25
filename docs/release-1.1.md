# CodBots 1.1: smoother movement

Built 2026-12-24 with `node tools/release.js`. Package: [`release/CodBots-1.1.zip`](../release/CodBots-1.1.zip) (22 files, 167 KB). Version 1.0 is still next to it. Nothing has been published.

What is new: bots run and turn more smoothly, brake before drops, get stuck less often and no longer block each other for good. Details and measurements: [smoother movement](smooth-movement.md). Settings, commands, start files and the DLL are the same as in [1.0](release-1.0.md).

## Tests on the final scripts

| Test | Result |
|---|---|
| Milestone 1 | 15 of 15 |
| Milestone 2, routes and cover | 35 of 35, two cases new |
| Milestone 3, combat | 53 of 54. One grenade check failed: 0 of 3 throws on Pavlov landed close enough. The throwing code is the same as in 1.0, and that group passed 15 of 15 when repeated |
| Milestone 4, difficulty and roles | 39 of 39; hit rates and reaction times in the same range as before |
| Milestone 5, match controls | 37 of 40, then 6 of 6 for the part that failed. The test had drawn a second bot called Otto by chance; it now uses a name that cannot be drawn |
| Real game window as guest and as host | 9 of 9 and 6 of 6 |
| Map change and restart | bot back each time |
| Soak: 10 bots per map for a minute | 95 arrivals, no failures |
| Six 12-bot matches | all ended normally, no script errors, no team kills |
| Install test on a full copy of the game | 8 of 8 |
| Server load with 16 bots | 23 to 26 % of one core, 1.0 had 24 to 27 % |

In one Pavlov match a bot with a submachine gun stood for 20 seconds shooting at an enemy 1500 units away. That is a choice in the combat code, not the movement, and was left alone.

## Not tested
- What it looks like to a person playing next to the bots. The figures say smoother; the eye decides.
- Everything listed under "Not tested" for [1.0](release-1.0.md).
