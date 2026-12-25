# Milestone 3 results: Deathmatch and Team Deathmatch

Tested 2026-12-22 on `mp_carentan`, `mp_brecourt` and `mp_pavlov`, in both modes. No new native code; the milestone 1 DLL is unchanged.

## How bots fight
All of it is in `mod/maps/MP/gametypes/_codbots_fight.gsc`.

| Part | Behaviour |
|---|---|
| Noticing | A forward view of about 120 degrees, plus anyone within arm's reach. Acts after a reaction delay |
| Hearing | Gunfire within 1,700 units and running feet within 330 give a rough place, at most once every 1.5 s |
| Being hit | Turns towards roughly where the shot came from |
| Choosing | Nearest enemy, favouring the current target and whoever just shot them. Everyone is an enemy in Deathmatch |
| Shooting | Limited turning speed; aim starts wide and settles. Sights beyond close range, bursts for automatic weapons |
| Moving | Sidesteps between shots, sometimes crouches, avoids walls, drops and losing sight of the target |
| Losing sight | Watches the last place seen, may throw a grenade, goes to look, searches, gives up |
| Hurt or empty | Goes to cover if some is close enough, reloads, comes back. Draws the pistol if the rifle is empty and the enemy is near |
| Grenades | Throws them 380 to 1,400 units; runs out of the path of ones that land nearby |

Bots never read the position of someone they cannot see, except to test whether that person can be seen or heard at that moment.

Host settings, until milestone 4 adds presets: `codbots_reaction` (500 ms), `codbots_aimerror` (2.4 degrees), `codbots_turnrate` (17 degrees per 0.05 s), `codbots_grenades` (30 %).

## Bot against human
One bot and one real game client took turns at the same spot with the same rifle and target (`node tools/compare.js`). The client was driven by a script, not a person.

| | Bot | Real client |
|---|---|---|
| Head / chest hit | 1200 / 1200 | 1200 / 1200 |
| Lower leg or foot hit | 30 | 30 |
| Time between kar98k shots | 1.6 s | 1.4 s |
| Grenade: speed, distance, fuse | 971, 1028 units, 4.4 s | 971, 1027 units, 4.4 s |
| Grenade damage at 130 units | 176 | 176 |

## Acceptance checks
Two full runs of the finished test set, on all three maps: 89 of 90 checks passed.

| Check | Result |
|---|---|
| Hits a standing target at close, middle and long range | 18 of 18. First shot after about 1 second |
| Enemy steps behind a wall and walks on: the bot keeps watching the old place, and notices when they return | 12 of 12, half of them in Deathmatch |
| Shot from behind: turns to face the shooter | 12 of 12, in about 0.4 s |
| Teammate stands in and crosses the line of fire, friendly fire on | 6 of 6. No teammate hit in 24 rounds |
| Deathmatch: players in the same uniform are enemies | 6 of 6 |
| Spawn protection: shots do nothing until it ends | 12 of 12 |
| Hurt: gets out of sight | 6 of 6. A round now and then takes longer than 12 s |
| Empty rifle: pistol, then back to a reloaded rifle | 5 of 6. Once it reloaded instead of drawing the pistol |
| Throws grenades near a chosen place | 6 of 6 |
| Survives grenades thrown at its feet | 6 of 6 |

Full matches with 12 bots and your `awe_mod.cfg` settings, played until the game ended them:

| Mode | Map | Ended | Kills | Script errors |
|---|---|---|---|---|
| TDM | Carentan | Time limit, Allies won | 20 (2 by grenade) | 0 |
| TDM | Brecourt | Time limit, Allies won | 21 | 0 |
| TDM | Pavlov | Time limit, Axis won | 30 | 0 |
| DM | Carentan | Score limit | 36 | 0 |
| DM | Brecourt | Score limit | 39 | 0 |
| DM | Pavlov | Score limit | 40 | 0 |

No team kills in any Team Deathmatch match. Milestone 1 (15 checks) and milestone 2 (33 checks) still pass.

## Found and fixed along the way
- A bot shot a teammate who stood in the line of fire. It checked only where the gun pointed at that instant, not where it was turning to.
- After a pistol kill, a bot could walk off with the pistol out and an empty rifle.
- Bots sidestepped out of sight of their own target.

## Known limits
- Grenades are rare on Brecourt, where most fights are beyond throwing range.
- Weapon choice means rifle, pistol or grenade. Bots do not pick up weapons or use mounted machine guns.
- All bots share the same skill settings. Presets, profiles and roles are milestone 4.
- Friendly fire was tested with the setting on and four staged rounds per map and run, not in a full match.
- Not tested: a person playing in a match, a guest on another PC.
