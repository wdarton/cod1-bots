# CoD 1 (GOTY 1.5) static baseline for the bot mod

All citations are `file:line` under `reference\`. "Files show" = read from script or asset text. "Inference" = not proven by the files; confirm in game.

**Confirmed at runtime (server console):** search order is `_cookable_grenades.pk3`, `zzz_p0_1sk_v2`, AWE client packages, `wcanka_awe_v1.4.4`, then `pakb` down to `pak0`.

Short names used below:
- `AWE\` = `wcanka_awe_v1.4.4\maps\MP\gametypes\`
- `TDM` = `AWE\tdm.gsc`
- `_awe` = `AWE\_awe.gsc`
- `_teams` = `pak9\maps\MP\gametypes\_teams.gsc` (highest package in `reference\` that has it)

## 1. AWE bot path (`scr_awe_bots`)

### Trace
| Step | What happens | Cite |
|---|---|---|
| Entry | TDM `Callback_StartGameType` calls `_awe::Callback_StartGameType`, which calls `startThreads()` | TDM:143; _awe:76-99 |
| First cvar read | `setupVariables()` calls `updateGametypeCvars(true)` | _awe:358 |
| Cvar | `level.awe_bots = cvardef("scr_awe_bots", 0, 0, 99, "int")`, re-read inside the cvar update loop | _awe:1337-1338 |
| Overrides | `scr_awe_bots_<gametype>` replaces the base name, then `<that name>_<mapname>` replaces it again, if non-empty | _awe:1678-1692 |
| Thread start | `thread addBotClients()`; ends on `level notify("awe_boot")` (fired at the top of `startThreads`) | _awe:103, 167-168, 5191 |
| Timing | `wait 5`, then polls once a second until the value is non-zero | _awe:5193-5195 |
| Spawn | Per bot: `addtestclient()`, `wait 0.5`, `isPlayer` check, team response, `wait 0.5`, weapon response | _awe:5197-5219 |
| Name | None set by script (engine assigns it) | _awe:5189-5221 |
| Team/weapon | By loop index: `i & 1` (odd) = axis; even = allies | _awe:5204-5217 |

### Menu responses sent to the test client (complete list)
| Index | Response 1 | Response 2 | Cite |
|---|---|---|---|
| odd (1, 3, ...) | `(game["menu_team"], "axis")` | `(game["menu_weapon_axis"], "kar98k_mp")` | _awe:5206-5208 |
| even (0, 2, ...) | `(game["menu_team"], "allies")` | `(game["menu_weapon_allies"], "mosin_nagant_mp")` if allies are russian, else `"springfield_mp"` | _awe:5212-5217 |

- **`scr_awe_bots 1` produces one Allies bot (springfield on Carentan), not an Axis kar98k bot.** Index 0 is even. A value of 2 gives one of each.
- No `serverinfo` close response is sent, and nothing answers any later menu (including AWE's secondary weapon menu) or presses use to respawn.
- The thread fires once per script load. The loop bound is re-evaluated each iteration, so raising the cvar during spawning adds more; raising it after the loop ends does nothing (files show).

### Map change / round restart
- TDM has no round restart: no `map_restart` call in TDM. Map end is `endMap()` then `exitLevel(false)` (TDM:1160-1218).
- There is no bot removal, reuse or existing-bot check in `addBotClients`.
- Inference, confirm in game: each new map load starts a new thread and adds `scr_awe_bots` more clients. Whether old test clients survive `exitLevel`, and whether their `pers` data survives, is engine behaviour. Survivors would get no new menu responses from the new thread for their slot.

### Stock-style `scr_numbots` path (inactive)
TDM has its own `addBotClients()` reading `scr_numbots` with the same team/weapon pattern (TDM:1401-1437), but the call is commented out (TDM:207).

## 2. Other AWE features that act on players
Defaults are the script defaults. The `awe_mod.cfg` column is the value in `CoD1\...\Main\awe_mod.cfg` (outside `reference\`, read only). **Whether the server execs that file is to be confirmed in game.** `AWE default_mp.cfg` sets only the stock-style cvars relevant here (`scr_friendlyfire 0` :110, `scr_forcerespawn 0` :112, `scr_killcam 1` :113, `scr_teambalance 0` :116).

| Feature | Cvar(s), default | awe_mod.cfg | Effect on a test bot | Cite |
|---|---|---|---|---|
| Anticamp | `scr_awe_anticamp_time` 0; `_method` 0; `_marktime` 90; `_fun` 0 | time 45 | Stationary (moved <=20 units in 1 s) for `time` samples: compass mark, or punishment if method >0; `_fun` adds drop/shellshock | _awe:1328-1329, 1436-1437, 3326-3388, 3397-3471 |
| Spawn protection | `scr_awe_spawn_protection` 0 s; `_range` 50; `_hud` 1 | 5 | `awe_invulnerable` makes TDM damage return early. Ends on timeout, moving > range, or pressing attack | _awe:1314, 1464-1465, 2659, 3654-3713; TDM:577 |
| Team balance | `scr_teambalance` "0" | not set | If >0: can refuse the axis join; autobalance can move the bot | TDM:110-112, 347-399, 1354-1372; _teams:2171-2235 |
| Teamkill | `scr_awe_teamkill_max` 3, `_warn` 1, `_method` 0, `_reflect` 1 | 3/1/1/1 | Only on same-team kills; marks killer to reflect damage | _awe:1422-1426, 1994-2014; TDM:594-622, 743-746 |
| Secondary weapon | `scr_awe_secondary_weapon[_<nation>]` ""; `_keepold` 1 | `"selectother"` | **With `select`/`selectother`, `spawnPlayer` opens a second weapon menu and blocks on `menuresponse`.** A bot never answers, so later spawn steps (ammo limit, monitor, spawn protection) do not run | _awe:1271-1276, 2645-2646, 2917-2944, 2976-3025 |
| Forced primary/pistol/grenade | `scr_awe_primary_weapon*`, `_pistol_type*`, `_grenade_type*` all "" | not set | Would override the kar98k (see also `rifles.cfg`, `rands.cfg`, `chamber.cfg` in Main) | _awe:1265-1288, 2904-2966 |
| Unknown-name handling | `scr_awe_unknown_method` 0; `_reflect` 1; `_name0..` "" | name0 set | Only if `self.name == "Unknown Soldier"` (or the assigned rename). Inference: test-client names will not match | _awe:1334-1335, 2685-2719, 3255-3271 |
| Tripwire | `scr_awe_tripwire` 0 | 3 | Placing needs the melee button. A bot walking near one can trigger it; 3 = safe for teammates | _awe:1309, 5716-5725, 6003-6040 |
| Mobile turrets | `scr_awe_turret_mobile` 0; `_penalty` 1 | 1/1 | Carrying a turret strips primaries. Inference: a bot never picks one up | _awe:1302, 1470, 3277-3297 |
| Welcome messages | `scr_awe_welcome0` "" | set | Text to the player only, once | _awe:866-885, 2666-2667 |
| Ambient mortars | `scr_awe_mortar` **3**; `_safety` 1 | 0 | On by default; aimed near a random playing player at a safety distance unless random mode | _awe:110-112, 1344-1350, 1506-1570 |
| Parachute | `scr_awe_parachutes` 0 | not set | `linkto`s the player and disables the weapon | _awe:1295, 2651-2653, 3562-3616 |
| Hit effects | `scr_awe_droponhandhit`, `_droponarmhit`, `_triponfoothit`, `_triponleghit`, `scr_awe_pophelmet` 50 | several set to 1 | A shot bot can drop its weapon or be forced prone (`cl_stance 2`) | _awe:1388, 2204-2217, 4279-4314 |
| Ammo / grenade count | `scr_awe_ammo_min/max` 100; `scr_awe_grenade_count` 0 | count 3 | Changes loadout only | _awe:1445-1450, 2791-2860 |

## 3. TDM lifecycle

| Function | TDM line | AWE hooks called |
|---|---|---|
| `Callback_StartGameType` | 139-209 | `_awe::Callback_StartGameType` :143 |
| `Callback_PlayerConnect` | 211-557 | none directly |
| `Callback_PlayerDisconnect` | 559-569 | `_awe::PlayerDisconnect` :562 |
| `Callback_PlayerDamage` | 571-694 | `awe_invulnerable` early return :577; `teamdamage` :600; `DoPlayerDamage` :604, :649 |
| `Callback_PlayerKilled` | 696-801 | `thread PlayerKilled` :704; `teamkill` :746 |
| `spawnPlayer` | 803-864 | `_awe::spawnPlayer` :861 (last statement) |
| `respawn` | 920-940 | none |
| `killcam` | 994-1093 (ends in `respawn` :1092) | none |

### Sequence to join axis with kar98k_mp
On Carentan `game["allies"]="american"`, `game["axis"]="german"` (`pak8\maps\MP\mp_carentan.gsc:9-10`), so `menu_team` = `team_americangerman` and `menu_weapon_axis` = `weapon_german` (TDM:166-168).

1. `self waittill("begin")` (TDM:214). A new client becomes spectator and is shown the serverinfo menu (TDM:259-270).
2. Loop `waittill("menuresponse", menu, response)` (TDM:273-275).
3. Human only: `(serverinfo_tdm, "close")` opens the team menu (TDM:277-281). A bot can skip this.
4. `(team_americangerman, "axis")`: balance check, sets `pers["team"]`, clears `pers["weapon"]`, opens `weapon_german` (TDM:286-425).
5. `(weapon_german, "kar98k_mp")`: `_teams::restrict()` (needs `scr_allow_kar98k` non-zero), sets `pers["weapon"]`, calls `spawnPlayer()` synchronously (TDM:458-495; _teams:1094-1096).

If a weapon is already set, a new choice only applies at next spawn (TDM:487-506). A repeat of the same weapon is ignored.

### What respawn waits for
- Death: `sessionstate="dead"`, drop weapon and health, `wait 2`, then killcam or respawn (TDM:714, 783-800).
- Killcam is skipped if `scr_killcam <= 0` or `scr_forcerespawn > 0` (TDM:794-795).
- `scr_forcerespawn <= 0` (script default "0", TDM:107-108): waits for `notify("respawn")`, which only `waitRespawnButton` sends, after `useButtonPressed()` is true (TDM:933-976). **A bot stays dead.**
- `scr_forcerespawn > 0`: a timer of that many seconds sends the notify; use also works (TDM:927-949).
- `respawn` does nothing if `pers["weapon"]` is undefined (TDM:922-923).

## 4. Player-control builtins in stock and AWE scripts
Searched all `.gsc` under `reference\`. "MP player" = called on a multiplayer client. Single-player scripts (`pak4\maps\*.gsc`, `pak5\animscripts`) do not prove MP behaviour.

| Builtin | Example | Target / note |
|---|---|---|
| `linkto` | _awe:3562 `self linkto(self.awe_anchor)`; `AWE\dem.gsc:3244` `player linkTo(self)` | **MP player** |
| `linkto` (tag) | _awe:3250 | entity linked **to** a player bone |
| `unlink` | _awe:3607; `AWE\dem.gsc:3291` | **MP player** |
| `enablelinkto` | `pak4\maps\dawnville.gsc:520` | non-player only |
| `setorigin` | `wcanka_awe_v1.4.4\module\_mod_b_doorblock.gsc:17` `eAttacker setOrigin(...)` | MP player (module; whether it is loaded was not checked). Otherwise SP `level.player` (`pak4\maps\airfield.gsc:123`) |
| `setplayerangles` | `pak4\maps\pegasusnight.gsc:407` | **SP player only; no MP use found** |
| `freezecontrols` | `pak4\maps\carride.gsc:1545` | **SP only (`level.player`, `self` in `_briefing`); no MP use found** |
| `setvelocity` | `pak4\maps\stalingrad.gsc:8637` | SP only |
| `spawn(origin, angles)` on a player | TDM:821 | MP player; sets position and facing |
| `attackbuttonpressed` | _awe:3689 | MP player (read only) |
| `usebuttonpressed` | TDM:970 | MP player (read only) |
| `meleebuttonpressed` | _awe:5722 | MP player (read only) |
| `bullettrace` | _awe:1552 | world trace, not a method |
| `sighttrace`, `bullettracepassed`, `sighttracepassed` | none found | |
| `getplayerangles`, `getvelocity` | none found | |
| `geteye` | `pak5\animscripts\look.gsc:99` | SP animscripts only |
| `isonground` | _awe:6928 | MP player |
| `getstance` | _awe:5736 | MP player |
| `disableweapon` / `enableweapon` | _awe:3569 / :3616 | MP player |
| `switchtoweapon` | _awe:3285 | MP player |
| `setspawnweapon`, `giveweapon` | TDM:839, :837 | MP player |
| `takeweapon` | _awe:3216 | MP player |
| `setweaponslotweapon` / `ammo` / `clipammo` | _awe:2811 / 2817 / 2814 | MP player |
| `dropitem`, `suicide`, `finishplayerdamage` | TDM:784, :404, :601 | MP player |

Inference: no script found here can make a player look, walk or fire. Whether these methods work on test clients is untested.

## 5. Grenade weapon files (`weapons\mp\`)
Stock = `pak0` (only stock package in `reference\` with these files). Files are single-line backslash-delimited, so citations are by file. Only differing fields are listed. **Confirmed: `_cookable_grenades` supplies all four at runtime.**

| File | Field | stock | AWE | _cookable_grenades (active) |
|---|---|---|---|---|
| all four | modeName | (empty) | Cookable | Cookable |
| all four | maxAmmo / startAmmo / clipSize | 3 | 999 | 999 |
| all four | cookOffHold | 0 | 1 | 1 |
| fraggrenade_mp | explosionInnerDamage / Outer | 120 / 5 | 220 / 15 | 120 / 5 |
| mk1britishfrag_mp | explosionInnerDamage / Outer | 120 / 5 | 200 / 20 | 120 / 5 |
| mk1britishfrag_mp | projectileSpeed | 960 | 775 | 960 |
| rgd-33russianfrag_mp | explosionInnerDamage / Outer | 120 / 5 | 220 / 20 | 120 / 5 |
| stielhandgranate_mp | explosionInnerDamage / Outer | 120 / 5 | 200 / 20 | 120 / 5 |

Scripts may change the carried grenade count after spawn (_awe:2827-2860).

## 6. `info\mp_lochit_dmgtable`
`pak5\info\mp_lochit_dmgtable` vs `zzz_p0_1sk_v2\info\mp_lochit_dmgtable` (single line each). **Confirmed: `zzz_p0_1sk_v2` takes precedence.**

| Location | stock | zzz (active) |
|---|---|---|
| none | 1 | 2 |
| helmet | 1.5 | 10 |
| head | 1.5 | 10 |
| neck | 1.5 | 10 |
| torso_upper | 0.9 | 10 |
| torso_lower | 0.8 | 10 |
| right_arm_upper / left_arm_upper | 0.6 | 0.25 |
| right_arm_lower / left_arm_lower | 0.5 | 0.25 |
| right_hand / left_hand | 0.4 | 0.25 |
| right_leg_upper / left_leg_upper | 0.6 | 0.25 |
| right_leg_lower / left_leg_lower | 0.5 | 0.25 |
| right_foot / left_foot | 0.4 | 0.25 |
| gun | 0 | 0 |

Inference: with these multipliers a rifle torso or head hit on the bot is an instant kill, and limb hits do little. `none` also doubles (explosions and other unlocated damage, assumed).
