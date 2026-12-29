# Milestone 5 results: managing matches from the console

Tested 2026-12-22. All settings with explanations: [`mod/codbots_example.cfg`](../mod/codbots_example.cfg). Script: `_codbots_match.gsc`.

## Controls
| Setting or command | What it does |
|---|---|
| `codbots_fill 8` | Keeps 8 players in the match, counting people |
| `codbots_count 7` | Always 7 bots |
| `codbots_axis 8`, `codbots_allies 0` | Bots per team |
| `codbots_add 2`, `2axis`, `Otto` | Adds, and raises the number above so it lasts |
| `codbots_remove 2`, `2axis`, `all`, `Otto`, `slot3` | Removes. Refuses to touch people |
| `codbots_reserve 1` | Slots always kept open for people |
| `codbots_balance`, `codbots_balance_max`, `codbots_move_humans` | Balancing, the largest difference, and whether people may be moved |
| `codbots_lock all`, `axis`, `allies`, names, or `lock=yes` in a profile | Bots that stay on their team |
| `codbots_report 1`, `codbots_help 1` | Prints to the host's console |
| `codbots_status`, `codbots_bots`, `codbots_problems` | Always up to date; also readable with rcon |

**Order of priority:** free slots and server rules, then locks and protected people, then balancing, then counts per team, then profiles.

**Problems are explained once and stay listed** until they are solved: numbers that are not numbers, two targets at once, more bots than slots, uneven teams that may not be evened out, unknown names, weapons the server does not allow.

## Decisions worth knowing
- The game's console passes on only one word after a command, unless it is in quotes. `codbots_add 2 axis` therefore only adds two bots; write `2axis` or `"2 axis"`. Found by an independent test of the release, see [release 1.0](release-1.0.md).
- The last target typed wins; the others are cleared, so what is shown is what is in force.
- Someone who has just connected counts at once, so there is room before they pick a team. After 45 seconds without a team they count as a spectator.
- A bot kicked with the game's own `clientkick` stays away. With `codbots_fill` another takes its place.
- While there are bots, the server's own balancing (`scr_teambalance`) is held at 0 and its limit is used instead, because it knows nothing of locks. It gets its value back when the bots are gone.
- Behind Enemy Lines is never balanced, and round-based modes only at the start of a round. Those modes are milestone 6, where it was tested: [Search and Destroy](search-and-destroy.md), [Behind Enemy Lines](behind-enemy-lines.md).

## A new DLL build
Scripts in this version of the game cannot remove a player. The DLL got two small additions: remove the bot in a given slot, which only works on test players, and print a line to the host's console. Windows accepted the build on the first try. The previous DLL is kept in `native/accepted/`.

## Acceptance checks
Two sets, both passing completely on the finished code.

**On test servers** (`node tools/m5test.js`, 39 checks, run four times in all):

| Check from the plan | Result |
|---|---|
| Fill to 8: one person and seven bots; a second person joins, six bots; they leave, seven again | PASS |
| Seven fixed bots: the second person makes nine | PASS |
| Two protected people against eight locked bots, the server's own balancing switched on: stays 8 v 2 and says why | PASS |
| Bots unlocked: becomes 5 v 5, both people stay where they were. With a limit of 2: 6 v 4 | PASS |
| The server's own balancing does not undo it, even when switched on again during the match | PASS |
| A locked bot moved by something else is brought back | PASS |
| Adding and removing by number, team, name and slot. People are never removed | PASS |
| Eight slots with two kept open: two people get in at the same moment, twice; all leave at once | PASS |
| Full server: a person cannot get in with nothing kept open, and can as soon as a bot is removed | PASS |
| Spectators do not count as players | PASS |
| Nine different mistakes in the settings are explained, and the list is empty once corrected | PASS |
| `map_restart`, map rotation through three maps and two modes, server started again: same number, same named bot, role and lock | PASS |

**With real game windows** (`node tools/m5client.js`):

| Check | Result |
|---|---|
| A guest types 14 different host commands, also through rcon, votes and chat: none has any effect. The same client with the server's rcon password can change settings | PASS |
| A real player joins, stays through a map change, quits: the bots make room and come back | PASS |
| A host types commands in the console of their own match and reads the answers there | PASS |

## Also fixed: jams on stairs
A repeated route test failed about one time in five on Pavlov's upper staircase. A bot sitting in cover there blocked the only way for its own team, and two bots meeting head-on both kept backing off. This was in the mod since milestone 2.
- Two bots that meet where only one fits: the one with the lower slot number goes first, the other steps aside and waits.
- An idle bot makes room for a teammate and then goes back to its place.
- A way a bot has slipped off twice is avoided for a minute, and a wedged bot no longer starts again from the same bad spot.

After the fix the Pavlov routes passed 16 times out of 16.

## Earlier milestones on the finished code
Milestones 1 (15 checks), 2 (33, twice) and 4 (39) pass. Milestone 3: 53 of 54; in one check a bot took too long to shoot an enemy after a teammate had moved out of the way. Twelve 12-bot matches ended normally with no script errors, no team kills and no frozen bots.

## Known limits
- Simultaneous joins and most departures were tested with stand-ins for people. The game allows one window per PC, so real players joined one at a time.
- If a player's game crashes, the server keeps them for a while, as it always did, and they count until then.
- The server ignores rcon commands that follow each other within half a second. That is part of the game.
- Not tested: a guest on another PC.
