# CodBots 1.0: first playable release

Built 2026-12-23 with `node tools/release.js`. Package: [`release/CodBots-1.0.zip`](../release/CodBots-1.0.zip) (22 files, 157 KB). Guide: [`README.txt`](../release/CodBots-1.0/README.txt), commands: [`COMMANDS.txt`](../release/CodBots-1.0/COMMANDS.txt).

Covers Carentan, Brecourt and Pavlov in Deathmatch and Team Deathmatch. The package has not been published anywhere.

## Package
- One folder, `codbots`, goes next to `Main`. Start files for a hosted match and a dedicated server are inside it, with a settings file and an example for a server.
- The tool refuses to build a package that contains a value from your own server settings, names this PC, its user or address, sets a password, or includes a file from the game. The only file from AWE is `_user_Ravir_admin.gsc` with one line added, and it is credited.
- Passwords in the examples are empty and commented out. A placeholder like "changeme" would end up in use.

## Installing and removing
Tested on a separate full copy of the game (`node tools/installtest.js`), 8 of 8 checks passed on the final package:

| Check | Result |
|---|---|
| Installing adds 19 files, all in `codbots`, and changes none | PASS |
| With the mod installed, the game started the usual way shows no trace of it: 386 settings and 14 packages identical | PASS |
| The mod runs from the package: 8 of 8 bots, no script errors. Your own settings stay as they are | PASS |
| After removal nothing is left, and settings, packages and search order equal the baseline | PASS |

Damage and grenades with the mod: a bot and a real game client fired the same shots. Hits (1200 head and body, 30 leg), grenade speed, fuse and damage were identical. The bot fires the kar98k slightly slower (1.6 s against 1.4 s).

## Joining without the mod
A real client with only the original files and downloads switched off joined a server with bots, stayed connected and downloaded nothing (`node tools/plainguest.js`). It worked through the loopback address and through this PC's network address (`lan`). **Guests need no files.**

## Performance
AMD Ryzen 7 7800X3D, 40 seconds per measurement (`node tools/perftest.js server` and `client`). Server work is due every 50 ms.

Dedicated server, average of three maps and two modes:

| Players | Processor (one core) | Memory | Longest pass of the server loop, usually |
|---|---|---|---|
| 0 | 20 % | 138 MB | 16 ms |
| 1 | 21 % | 138 MB | 16 ms |
| 8 | 22 % | 140 MB | 18 ms |
| 16 | 25 % | 143 MB | 19 ms, once 93 ms |

Hosting in a window, Team Deathmatch, picture limited to 250 per second:

| Players | Pictures per second | Slowest 1 % of frames | Longest server frame |
|---|---|---|---|
| host alone | 251 | 1 ms | below 1 ms |
| 8 | 251 | 1 to 2 ms | 10 ms |
| 16 | 249 to 250 | 2 to 3 ms | 12 ms |

No stuck bots and no script errors in 36 measurements. Three map changes in a row with 16 bots changed nothing. About a minute after a map change the server pauses once for 0.3 seconds. The original game without the mod does the same.

## Independent check
A second agent that knew nothing of the project installed and used the mod from the guide alone. It found what the project's own tests had missed:
- The console passes on only one word after a command, so `codbots_add 2 axis` ignored the team. Short forms (`2axis`, `slot3`, the start of a name) now work, and the documents say when quotes are needed.
- Semicolons in comments of the settings files ran as commands at every start. Removed, and the package tool checks for them.
- A wrong `codbots_team` was accepted silently. Replies did not reach hosts who use rcon; they can now read `codbots_answer`.
- A dozen unclear places in the guide.

It confirmed the fixes in a second round.

## Not tested
- A guest on another PC, over the internet or on a slower PC. The network test used this PC's own address.
- Several real people at once.
- Hosting performance with the host playing instead of watching, and hosting in Deathmatch.
- Whether Windows on another PC accepts the unsigned DLL. The guide says what happens if it does not.
- PunkBuster.

## Known limits
Listed for players in `README.txt`. For developers: the results pages of milestones [1](milestone1-results.md), [2](milestone2-results.md), [3](milestone3-results.md), [4](milestone4-results.md), [5](milestone5-results.md) and [bushes](bushes.md).
