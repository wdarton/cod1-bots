# CodBots 2.0: all maps, all modes, teamwork

Built 2026-12-30 with `node tools/release.js`. Package: [`release/CodBots-2.0.zip`](../release/CodBots-2.0.zip) (10 files, 734 KB). Guide: [`README.txt`](../release/CodBots-2.0/README.txt), commands: [`COMMANDS.txt`](../release/CodBots-2.0/COMMANDS.txt). Versions 1.0 and 1.1 are still next to it. Nothing has been published.

This is milestone 7 for the full set: performance, installation and removal.

## New since 1.1
- [The other 13 maps](milestone6-maps.md), so all 16
- [Headquarters](headquarters.md), [Search and Destroy](search-and-destroy.md), [Retrieval](retrieval.md) and [Behind Enemy Lines](behind-enemy-lines.md)
- [Teamwork](teamwork.md): call-outs, loose pairs, orders by voice message
- [40 updates a second](smooth-movement.md) instead of 20
- The scripts are one archive. As single files they were lost when a match hosted from the game window restarted, and the bots stood still
- **Guests never download anything.** The archive is called `zz_codbots_svr_.pk3`. According to the patch notes of 1.5, the game never downloads packages with `_svr_` in the name. With the old name a guest who had downloads switched on fetched the scripts without needing them

## Performance
AMD Ryzen 7 7800X3D, 40 updates a second, your own AWE settings, 30 seconds per measurement (`tools/perftest.js`, summed up by `testenv/perfsum.js`). An update is due every 25 ms.

**Dedicated server, every mode on every map that offers it.** 94 combinations with 8 and with 16 bots, and Team Deathmatch on all maps with none and one. 220 measurements, seven servers at a time, which makes the figures a little worse than they are for one alone.

| Players | Processor (one core) | Memory | 99 % of server passes | Longest pass, new rounds aside |
|---|---|---|---|---|
| 0 | 25 % | 150 MB | under 17 ms | 33 ms |
| 1 | 26 % | 151 MB | under 17 ms | 34 ms |
| 8 | 29 % | 154 MB | under 17 ms | 75 ms once, otherwise 45 ms |
| 16 | 33 % | 157 MB | under 19 ms | 40 ms |

- The modes hardly differ: 32 to 34 % with 16 bots. The heaviest are Deathmatch on POW Camp and Rocket with 36 %.
- No stuck bots and no script errors.
- **New rounds.** In Search and Destroy and Retrieval the game reads all scripts again at every new round, and nobody moves meanwhile. That takes about 0.22 seconds with the mod and 0.085 without it (`node tools/perftest.js restart`). The mod's part is the route data of all 16 maps, which a script cannot leave out. It is the only place where the mod costs time that can be noticed.

**Long runs.** Eight servers went through 24 matches each without a restart, with 16 bots and another map and mode every time: 184 changes, every combination at least twice. All 16 bots were there 192 of 192 times. Memory stayed at 251 MB from the first match to the last, no script errors, no limit of the script engine reached, nobody stuck (`node tools/perftest.js long 19`).

**Hosting in a window**, with the host in the match and the picture limited to 250 a second:

| Match | Pictures per second | Slowest 1 % of frames | Longest server frame |
|---|---|---|---|
| Host alone, Team Deathmatch on Carentan | 252 | 1 ms | below 1 ms |
| 8 players | 252 | 1 ms | 8 ms |
| 16 players | 252 | 3 ms | 1 ms |
| 16 players in the other five modes, on maps that were among the heaviest | 252 | 3 ms | 2 ms |

**Guests.** A guest on the same network hears from the server 40 times a second. With 16 bots that is 8.7 KB a second for each guest, at 20 updates 5.3 KB.

## Installing, updating and removing
On a separate full copy of the game (`node tools/installtest.js`):

| Check | Result |
|---|---|
| Installing adds 6 files, all in `codbots`, and changes none | PASS |
| With the mod installed, the game started the usual way shows no trace of it: all 386 settings and 14 packages as before | PASS |
| The mod runs from the package, 8 of 8 bots, no script errors. Your own settings stay as they are, except that the server runs at 40 updates | PASS |
| After removal nothing is left, and settings, packages and search order equal the baseline | PASS |

Through the package's own start files (`node tools/packagetest.js`):

| Check | Result |
|---|---|
| Every choice in `Play with bots.cmd`: 6 modes times 16 maps | 96 of 96 start the right match, or say that the game has no Search and Destroy there |
| `Dedicated server.cmd` with the example settings, through its whole map list | 16 of 16 maps with 8 bots each, no errors |
| Updating from 1.1 as the guide says, with the old settings file | Runs as 2.0, number and difficulty of the bots from the old file |
| Copying it over 1.1 without deleting the old folder first | Runs as 2.0 as well. The new scripts win over the old ones |
| A match hosted from the menu in a window, then restarted | Headquarters on Ship, 7 bots and the host, bots carry on after the restart |

The original game: 117 of 117 files unchanged.

**Damage and grenades** with the mod, a bot against a real game client at the same spot (`node tools/compare.js`): the same damage (1200 for head and body, 30 for the legs), the same 1.4 seconds between shots, the same grenade speed, fuse and damage. The rifle scatters from the hip for both: of 24 shots the bot hit with 21, the client with 23. With one shot each, as the test used to do it, the bot once seemed unable to hit head and legs.

## Joining without the mod
A real client with only the original files joined through this PC's network address, stayed connected and downloaded nothing, with downloads switched off and with downloads switched on (`node tools/plainguest.js lan`, `DOWNLOAD=1`). **Guests need no files.**

## Independent check
Another agent that knew nothing of the project installed, used and removed the mod from the guide alone, on a separate copy of the game, without a game window. Installing, all six modes on eight maps, the start file for a server and removing worked the first time, without a script error. It tried every command with right and wrong values, and found what the project's own tests had missed. All of this is fixed:

- **`codbots_add 2` with a number per team set** put both bots on Axis, even when Axis was already ahead. They now go to the smaller team one by one.
- **`codbots_remove 2` when more bots were asked for than there is room for** changed nothing, because others came in their place. Now it is always two fewer.
- **The report over rcon lost its list of problems** when there were many bots. Problems now come before the bots, and a report that is cut off says so.
- **A mistake in `codbots_roles` stayed in the list of problems** after it had been corrected. Every change now has all settings looked at again.
- `codbots_voice`, `codbots_adapt`, `codbots_adapt_range` and `codbots_adapt_fights` accepted nonsense in silence. Negative numbers were called "not a number". `Hardened` with a capital H was refused.
- A bot with a made-up name could be called Otto next to the Otto Krause of the settings file, so that `codbots_remove Otto` took the wrong one.
- Six unclear places in the guide: how to stop a server, how to read an answer over rcon, how to check the files, Search and Destroy in a map list with Chateau and Ship, and others.

**After these fixes**, on the finished code: match controls 45 of 45 (4 of them new, for the cases above), difficulty and roles 39 of 39, milestone 1 15 of 15, map change 3 of 3, rounds in Search and Destroy and Retrieval 18 of 18 each, Behind Enemy Lines settings 9 of 9, installing 8 of 8, package 8 of 8, and with a game window 45 of 45. All 94 combinations of map and mode once more with 16 bots: all of them there every time, no script errors. The performance figures and the comparison of damage are from before the fixes, which do not concern fighting or walking.

## Not tested
- A guest on another PC, over the internet or on a slower PC. The network test used this PC's own address. The plan asks for a session with somebody outside the network before claiming that it works over the internet, so the guide says it is untested.
- Several real people at once.
- Slower processors.
- Whether Windows on another PC accepts the unsigned DLL. The guide says what happens if it does not.
- A game installed in "Program Files". What the guide says about it follows from how Windows treats old programs there.
- PunkBuster.

## Known limits
Listed for players in `README.txt`. For developers: the results pages of milestones [1](milestone1-results.md), [2](milestone2-results.md), [3](milestone3-results.md), [4](milestone4-results.md), [5](milestone5-results.md), [bushes](bushes.md), and the pages listed at the top.
