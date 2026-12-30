# CodBots 2.0

**To play, use [`release/CodBots-2.0.zip`](release/CodBots-2.0.zip)** and the README.txt inside it. This page is for working on the mod.

| Path | Purpose |
|---|---|
| `mod/` | The mod: server scripts plus `game_mp_x86.dll`. Hooks in through AWE's `_user_Ravir_admin.gsc`; no original file is edited |
| `native/` | C source of the DLL |
| `tests/`, `tools/` | Acceptance tests, and a server harness on loopback with its own folders |
| `release/` | The package, and its texts and start files in `release/src/` |
| `docs/` | Baseline, results, hashes of the original game files |
| `reference/` | Extracted game scripts for reading only. Do not redistribute |

- **See it for yourself:** double-click a file in `validate/`. Needs Node.js; the game opens in a window and nothing is copied into the game install
- The DLL in `mod/` is known to load under Smart App Control; accepted builds and their sources are kept in `native/accepted/`. `bash tools/build.sh` compiles to `native/build/` and never replaces it
- **Git:** `main` has the newest version. The 2.0 package was built from commit `91b7911`, 1.1 from `d40863f`. The game, extracted game files, the compiler and test output are not in git, see `.gitignore`
- Tests clean up after themselves: [closing the game after tests](docs/closing-tests.md), checked by `node tools/closetest.js`
- Acceptance test: `bash tools/m1test.sh 3`
- Route tests: `node tools/m2test.js [map...]` (Carentan, Brecourt and Pavlov if none is named), a soak test: `node tools/walktest.js 60 10 [map...]`, every ladder up and down: `node tools/laddertest.js`, and every single link of the route data: `node tools/linktest.js` (about nine minutes)
- Combat scenarios: `node tools/m3test.js`. Full matches in Deathmatch and Team Deathmatch: `node tools/matchtest.js`, in Headquarters: `MODES=hq node tools/matchtest.js 6 5 [map...]`. Bots visit every radio: `node tools/hqtest.js [map...]`. Search and Destroy: `MODES=sd node tools/matchtest.js 6 5 [map...]`, both bomb zones of every map: `node tools/sdtest.js [map...]`, what survives from round to round: `node tools/roundtest.js`. Retrieval: `MODES=re node tools/matchtest.js 6 5 [map...]`, stealing, dropping, finding and cutting off on every map: `node tools/retest.js [map...]`, rounds: `MODE=re node tools/roundtest.js`. Behind Enemy Lines: `MODES=bel node tools/matchtest.js 3 5 [map...]`, hunting, hiding, changing sides and adaptation: `CASES="h n e r a s" node tools/beltest.js [map...]`, settings and map changes: `node tools/belhost.js`. Teamwork: `CASES="c p v w msd mre mhq mbel" node tools/teamtest.js [map...]`. All of it on the finished code: `bash testenv/final.sh` Bot against a real client: `node tools/compare.js`
- Match controls: `node tools/m5test.js`, and with real game windows `node tools/m5client.js guest` or `host`
- Bushes and the bots' view: `node tools/m3test.js bush`
- Difficulty, roles and adaptation: `node tools/m4test.js`. Everything at once: `bash tools/regress.sh`
- Map change and restart test: `bash tools/maptest.sh 5`

- A match hosted from the game window, over several restarts: `node tools/hosttest.js sd` (opens a window for about a minute). Run it whenever something changes about how the scripts are loaded: dedicated servers do not show those mistakes
- The scripts reach the game as one archive, `zz_codbots_svr_.pk3`, see `tools/pack.js`. Single files are lost at the first restart of a hosted match
- Release: `node tools/release.js` builds the package and checks it for private data. `node tools/installtest.js` installs and removes it in a full copy of the game, `node tools/packagetest.js` uses its start files and updates from 1.1, `node tools/plainguest.js` joins without the mod, and `bash testenv/windows.sh` runs everything that opens a game window
- Performance: `JOBS=7 node tools/perftest.js all 30` for every mode on every map (about half an hour), `long` for many matches on one server, `client` for hosting in a window. `node testenv/perfsum.js all` sums it up

**Host controls:** type them in the console (`~`), or put them in a settings file and load it with `+exec`. All are explained in `mod/codbots_example.cfg`; `codbots_help 1` lists them. In short: `codbots_fill 8` keeps 8 players in the match, `codbots_add 2` and `codbots_remove Otto` change it by hand, `codbots_report 1` shows everything. Keep `scr_awe_bots 0`.

Bots play all six modes of the game on the 16 maps that came with it (Search and Destroy on the 14 that offer it). `codbots_patrol 0` keeps them where they start. On custom maps they hold their position. Results: [milestone 1](docs/milestone1-results.md), [milestone 2](docs/milestone2-results.md), [milestone 3](docs/milestone3-results.md), [milestone 4](docs/milestone4-results.md), [bushes](docs/bushes.md), [milestone 5](docs/milestone5-results.md), [the other 13 maps](docs/milestone6-maps.md), [Headquarters](docs/headquarters.md), [Search and Destroy](docs/search-and-destroy.md), [Retrieval](docs/retrieval.md), [Behind Enemy Lines](docs/behind-enemy-lines.md), [teamwork](docs/teamwork.md), [release 1.0](docs/release-1.0.md), [smoother movement](docs/smooth-movement.md), [release 1.1](docs/release-1.1.md), [release 2.0](docs/release-2.0.md).
