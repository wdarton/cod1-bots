# Bushes block the bots' view

Added 2026-12-22, after milestone 4. Reported by the user: bots saw and tracked people through bushes.

## Cause
Bots checked their view with the game's bullet trace. Bullets pass through bushes, so to the bots the bushes were not there. The milestone 3 tests only used walls.

## What changed
- `tools/nav/foliage.js` reads what the map makers marked as foliage and writes `_codbots_foliage_<map>.gsc`: 496 shapes on Carentan, 715 on Brecourt, none on Pavlov.
- `_codbots_sight.gsc` adds up how much greenery a line of sight runs through, weighed by how deep inside the bush it is. Too much, and the bot does not see.
- Camouflage nets, low grass and furniture are left out: they hide nobody.
- Someone who disappears into a bush is treated like someone who steps behind a wall. The bot remembers where they went in, may fire a few rounds there, throw a grenade, or go and look.
- Bullets still pass both ways. Hearing is unchanged: a rough place, never an exact one.

## How the limit was set
Pictures were taken with a real game client from random spots, with a person behind or beside greenery, and compared with the bots' verdict. The last 24 positions, half of them borderline on purpose:

| | Number |
|---|---|
| Verdict matches the picture | 20 |
| Partly visible to a person, hidden to the bot | 2 |
| Barely visible to a person, visible to the bot | 2 |

In doubt the bot does not see.

## Checks
Five full rounds of the combat tests on the finished code. The bush checks, on Carentan and Brecourt:

| Check | Result |
|---|---|
| Someone stands behind a bush, 250 to 1,000 units away, for four seconds: the bot does not notice or fire | 10 of 10, 50 separate spots. With bushes ignored, as before, it noticed every time |
| Seen in the open, then behind a bush and walking about: the bot keeps to the last place it saw, and notices when they come out | 10 of 10 |
| Shot from inside a bush: the bot turns that way but does not see the shooter | 10 of 10 |

All combat checks together: 265 of 266 passed. The miss was on Pavlov, which has no bushes: a bot did not get away from two of four grenades thrown at its feet. One test server of 70 did not start, so its four checks did not run.

Milestones 1, 2 and 4 pass. Eighteen 12-bot matches ended normally with no script errors, no team kills and no frozen bots. The extra work costs about 1 ms per 50 ms server frame with 12 bots on Brecourt.

Two things found while testing:
- Bots could clip their own hand by firing at almost touching distance. They now use the rifle butt up to 82 units instead of 66.
- The "shot from behind" test had failed now and then since milestone 3. The bots did turn towards the shooter; the hit had pushed them to where they could not see them. The test now judges the turn.

## Known limits
- Shapes are approximations. At the thin edge of a bush a bot can be a little better or worse than a person.
- Tall grass on Carentan does not hide anyone.
- Maps without generated data log `CODBOTS;sight;no foliage data`, and bots there still see through bushes. Milestone 6 has to run `node tools/nav/foliage.js <map>` for each new map and add it to the `switch` in `_codbots_sight.gsc`.
