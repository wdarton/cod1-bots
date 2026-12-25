# Milestone 1 results: can one bot really play?

Tested 2026-12-22 on CoD GOTY 1.5 (`CoDMP.exe` 2004-11-18), AWE 1.4.4, `_cookable_grenades`, `zzz_p0_1sk_v2`.
Host: headless dedicated server on loopback, `mp_carentan`, TDM, PunkBuster off. Later the same day a real game client also joined, without anyone playing it.
Static baseline: [baseline-static.md](baseline-static.md).

## Decision
**Go, using a host-side game DLL.** Scripts alone cannot do it. `mod/game_mp_x86.dll` loads the original game DLL, passes calls through, and lets scripts choose the input of test clients. It patches no engine code and needs no launcher. An earlier prototype that edited the running process from outside was dropped.

| Question | Result |
|---|---|
| What do stock test clients do? | The engine feeds them random fire, use and forward/back every frame |
| Can a script turn a bot? | Yes, `setPlayerAngles` holds |
| Can a script choose walking or firing? | **No.** `freezeControls` does not stop the random input; `linkto` drags the bot through walls |
| With the DLL? | Yes, every input below is real player input |

## Input map (measured)
| Input | Bits in `codbots_in<slot>` |
|---|---|
| fire / melee / use | 1 / 32 / 64 |
| aim down sights | 16 (24/24 hits, against 14/24 from the hip, 600-740 units) |
| reload / crouch | 2048 / 32768 |
| lean (one each way, inferred from worse aim and slower walking) | 4096, 8192 |
| forward / back | 65536 / 131072 |
| right / left | 262144 / 524288 |
| jump | 1048576 |
| weapon index | index * 4194304 (German grenade was 30 on Carentan) |
| prone | not found; 16384 slows walking but `getStance` stays "stand" |

Bit 2 stops the weapon from firing, so leave it clear.

The bits were measured with the earlier prototype, which used the same layout. The acceptance test re-checks fire, sights, use and forward with the DLL. Reload, crouch, lean, jump, melee, strafing and grenades have not been repeated with it.

## Acceptance checks
Final run: 15 of 15 passed twice, once with AWE's script defaults (ambient mortars off) and once with your `awe_mod.cfg` (password line removed).

| Check | Result |
|---|---|
| Exactly one Axis rifleman named Otto, kar98k; AWE adds no second bot | PASS |
| Walks round a corner by input, no teleport (largest 0.1 s step 22 units) | PASS |
| Turns to a visible target, fires, uses ammo, kills, scores | PASS |
| Shot dead by an opponent (Otto was unarmed for this step), respawns by pressing use | PASS |
| `clientkick <slot>` frees the slot; the next client inherits nothing | PASS with a second test client |
| Bot from the previous map frees its slot; a new bot can join | PASS (Carentan to Brecourt) |
| Bot rejoins its team after `map_restart` | PASS |
| Crouch, reload, throw a grenade | PASS in the prototype's input probes |
| Go prone | NOT WORKING, input not found |
| Use an objective | UNTESTED (the use button works) |
| A real game client takes the freed slot | PASS for slot, identity and cleared input. Hands-off and full-control steps need a person: run `validate/3` |
| Player-hosted match | Starts windowed, player and Otto both join. Fighting him needs a person: run `validate/1` |
| LAN guest, guest without the mod folder | UNTESTED |

## Engine findings
- A kicked test client never leaves the zombie state in stock 1.5, so its slot is lost. The DLL fixes this.
- After a map change, stock test clients stay stuck as `CNCT` and hold their slot. The DLL drops them. Bots are not re-added automatically yet.
- The engine loads the DLL only from `<install>/<fs_game>/`, not from `fs_homepath`.
- The "disconnect" notify did not reach scripts, so the mod watches the player entity.
- Test clients are rejected in the first few seconds of a map.

## Smart App Control
It is on, and it judges each unsigned file separately. It blocked a build of the earlier prototype. Every DLL build so far has loaded. A future build could still be blocked.
