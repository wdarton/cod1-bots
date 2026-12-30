# Milestone 4 results: difficulty, profiles and teamwork

Tested 2026-12-22 on `mp_carentan`, `mp_brecourt` and `mp_pavlov`. No new native code.

Settings with explanations: [`mod/codbots_example.cfg`](../mod/codbots_example.cfg).
Scripts: `_codbots_skill.gsc` (presets, controls, adaptation) and `_codbots_roster.gsc` (profiles, roles, weapons).

## Difficulty
Six separate controls (a seventh, [teamwork](teamwork.md), was added on 2026-12-30). Each comes from the first of these that sets it: the bot's profile, the host's setting, the preset. Health and weapon damage are never changed.

| Preset | Reaction | Accuracy | Awareness | Aggression | Tactics | Grenades |
|---|---|---|---|---|---|---|
| Greenhorn | 900 ms | 25 | 35 | 35 | 15 | 10 |
| Regular | 600 ms | 50 | 55 | 50 | 45 | 25 |
| Hardened | 400 ms | 70 | 75 | 60 | 70 | 35 |
| Veteran | 250 ms | 88 | 90 | 60 | 90 | 40 |

Tactics decides how much a bot sidesteps and uses cover, whether it moves on after a few shots, goes round to flank, and guesses where someone running will come out again. The guess uses only movement the bot saw, so doubling back fools it.

**The same 72 encounters for each preset** (12 per map, two runs, against an enemy who stands or walks and then slips away):

| Preset | First shot (median) | Shots that hit | Went to cover | Moved on after firing | Went round to flank |
|---|---|---|---|---|---|
| Greenhorn | 1.5 to 1.6 s | 60 % | 10 times | 0 | 0 |
| Regular | 1.2 s | 69 % | 25 | 2 | 0 |
| Hardened | 1.0 s | 85 % | 32 | 9 | 2 |
| Veteran | 0.9 s | 88 % | 47 | 12 | 10 |

The time includes raising the sights and aiming, which is the same for everyone. In a single run of about 100 shots, Hardened and Veteran can swap places on hit rate by chance.

Raising accuracy to 95 on Regular lifted the hit rate from 69 to 90 % and left reaction, aggression and tactics as they were.

Five Veterans against five Greenhorns, 1.6 minutes per map: 57 kills to 12.

## Roles and profiles
- Four roles: rifleman, assault, support, sniper. Shares per team can be set, or are chosen for the map and mode.
- Up to 16 named profiles, which count towards those shares.
- Weapons follow the server's rules first. A bot whose weapon is not allowed gets the next best legal one, the host is told, and it goes back once the limit is lifted.

## Adaptation
Off by default (`codbots_adapt 1`). Each person's fights against bots are judged after 5 and after 10. A clear trend moves the bots facing them by a quarter of the allowed range, from their next respawn. It changes reaction, accuracy and awareness only. Every person counts equally, and their record follows them if they change sides. Deathmatch never adapts.

## Acceptance checks
The full set ran twice on the finished code: 39 of 39 both times.

| Check | Result |
|---|---|
| Each preset shoots sooner, aims better, uses more cover and flanks more than the one below | PASS |
| Changing accuracy alone leaves reaction, aggression and tactics alone | PASS |
| Same health and same weapon damage on every preset | PASS |
| Eight bots: four riflemen, three assault, one named sniper who counts as the sniper | PASS on three maps, with German, American and Russian weapons |
| Mistakes in a profile are reported and ignored; the bot still joins | PASS |
| Scoped rifles banned, or only one weapon left: everyone carries something legal, and goes back afterwards | PASS |
| Everyone changes sides: right weapons for the new side, still four, three and one | PASS |
| A person beats Axis bots, another loses to Allied bots: only the bots facing each of them change, in the right direction | PASS |
| Waits for a trend, ignores even results, stays within the limit, counts each person once | PASS |
| Follows people who change sides; no human opponents, or switched off: back to the host's settings | PASS |
| Deathmatch straight after an adaptive team match, still switched on: nothing changes | PASS |

Also on the finished code: milestone 1 (15 checks), milestone 2 (33) and milestone 3 (48, twice) all pass, and twelve 12-bot matches ended normally with no script errors, no team kills and no frozen bots.

## Found and fixed along the way
- **Bots could freeze for the rest of their life.** After any failed route they waited half a second before trying again, but the wait restarted every frame. This was in milestones 2 and 3 as well.
- **Four spawn rooms on Pavlov had no way out** for bots, because the map reader misjudged steep stairs. All 504 spawn points on the three maps are now connected.
- Bots fired while touching an enemy, and the engine could send the round back into the shooter. They now use the rifle butt at that distance.
- Bots kept lowering their sights when a distant enemy flickered in and out of view, and never fired.
- A watchdog now logs `CODBOTS;stuck` and restarts any bot that has not moved for 20 seconds without a reason.

## Known limits
- `codbots_aimerror` and `codbots_turnrate` from milestone 3 are gone. Use `codbots_accuracy`.
- With the installed hit-damage mod nearly every body hit kills, so the fast-firing M1 Garand beats the bolt-action kar98k. Bot teams with American rifles won most test matches.
- Snipers and support gunners use the same movement as the others, apart from how long they stay and how far they close in.
- AWE's camper marker (in Deathmatch) and its switch-teams command (in Team Deathmatch) log script errors. They come from AWE's own code and did no visible harm.
- Very rarely a bot falls from a height or strays into a minefield during a fight.
- Adaptation was tested with scripted fights and stand-ins for people, not with real players.
