// Milestone 4 tests. test_only: preset | roles | adapt
main()
{
	setCvar("codbots_count", ""); setCvar("codbots_fill", ""); // the second part of the adaptation test starts from an empty server
	setCvar("codbots_patrol", "0"); while(!isDefined(level.nav_ready) || !level.nav_ready) wait 0.1; wait 5; level.seed = 4711;
	if(getCvarInt("test_watch") > 0) { while(!isDefined(maps\mp\gametypes\_codbots_watch::human())) wait 0.5; wait 4; }
	only = getCvar("test_only");
	if(only == "preset") preset(); if(only == "roles") roles(); if(only == "adapt") { if(level.cb_ffa) adaptDm(); else adapt(); }
	logPrint("T;END\n"); iPrintLnBold("^2Test finished");
}
t(name, ok, note) { r = "FAIL"; if(ok) r = "PASS"; logPrint("T;" + r + ";" + name + ";" + note + "\n"); iPrintLn(r + " " + name); }
// The same sequence on every run, so every preset gets the same encounters.
rnd(n) { level.seed = (level.seed * 421 + 1663) % 7875; return level.seed % n; }
puppet(name, team)
{
	setCvar("codbots_nextname", name); p = addtestclient(); setCvar("codbots_nextname", ""); wait 0.2;
	p keys(0); p notify("menuresponse", game["menu_team"], team); wait 0.2;
	w = "kar98k_mp"; if(team == "allies") { w = "m1garand_mp"; if(game["allies"] == "russian") w = "mosin_nagant_mp"; } p.mygun = w;
	p notify("menuresponse", game["menu_weapon_" + team], w); wait 0.2; p thread maps\mp\gametypes\_codbots::answerAweMenu(); p thread stayAlive(); return p;
}
keys(bits) { self maps\mp\gametypes\_codbots::setInput(bits); }
stayAlive() { for(;;) { wait 0.1; if(self.sessionstate == "dead" || (self.sessionstate == "spectator" && isDefined(self.pers["weapon"]))) { self keys(64); wait 0.1; self keys(0); wait 0.4; } } }
clearView(a, b) { return (maps\mp\gametypes\_codbots_sight::clear(a + (0,0,60), b + (0,0,42), undefined) && maps\mp\gametypes\_codbots_sight::clear(a + (0,0,40), b + (0,0,20), undefined)); }
pair(lo, hi)
{
	for(k = 0; k < 6000; k++)
	{
		if(k % 200 == 199) wait 0.05;
		a = level.nav_o[rnd(level.nav_o.size)]; b = level.nav_o[rnd(level.nav_o.size)]; d = distance(a, b);
		if(d < lo || d > hi || a[2] - b[2] > 60 || b[2] - a[2] > 60 || !clearView(a, b)) continue;
		r[0] = a; r[1] = b; return r;
	}
	return undefined;
}
hiddenFrom(a, b) { for(k = 0; k < 800; k++) { o = level.nav_o[rnd(level.nav_o.size)]; if(distance(o, a) > 1500 && !clearView(a, o) && !clearView(b, o)) return o; } return level.nav_o[1]; }

// ---- presets: twelve encounters each. Six seconds in view, then the enemy slips away and the bot is watched for eight more.
preset()
{
	level.callbackPlayerDamage2 = level.callbackPlayerDamage; level.callbackPlayerDamage = ::noteDamage; level.firsts = ""; level.odd = 0;
	bot = maps\mp\gametypes\_codbots::addBot("Otto", "axis", "kar98k_mp"); foe = puppet("Foe", "allies");
	for(i = 0; i < 80 && (bot.sessionstate != "playing" || foe.sessionstate != "playing"); i++) wait 0.1; wait 0.5;
	iPrintLnBold("^3" + getCvar("codbots_difficulty") + "^7: the same encounters for every preset");
	first = 0; timed = 0; shots = 0; hits = 0; covers = 0; relocates = 0; flanks = 0; chased = 0; waited = 0; guessed = 0; n = 12; if(getCvarInt("test_rounds") > 0) n = getCvarInt("test_rounds");
	for(e = 0; e < n; e++)
	{
		q = pair(500, 1100); if(!isDefined(q)) break; away = hiddenFrom(q[0], q[1]);
		for(i = 0; i < 60 && bot.sessionstate != "playing"; i++) wait 0.1;
		bot.codbot_busy = true; bot maps\mp\gametypes\_codbots_nav::stopMoving(); bot keys(0); foe.health = 100000000; foe setOrigin(q[1] + (0,0,2)); bot setOrigin(q[0] + (0,0,2)); a = vectorToAngles(q[1] - q[0]); bot setPlayerAngles((0, a[1], 0)); foe setPlayerAngles((0, a[1] + 90, 0));
		bot setWeaponSlotClipAmmo("primary", 5); bot setWeaponSlotAmmo("primary", 60); bot.health = 100; wait 0.3;
		bot maps\mp\gametypes\_codbots_fight::reset(); s0 = bot.cb_shots; h0 = bot.cb_hits; c0 = bot.cb_covers; r0 = bot.cb_relocates; f0 = bot.cb_flanks; start = getTime(); fired = 0; bot.codbot_busy = undefined;
		for(i = 0; i < 120; i++)
		{
			if(e % 2 == 1) { if(i % 24 < 12) foe keys(65536); else foe keys(131072); } // every other enemy walks to and fro
			if(i == 60 && e % 3 == 0) bot.health = 40;
			wait 0.05; if(fired == 0 && bot.cb_shots > s0) fired = getTime() - start;
		}
		foe keys(0); if(fired > 0) { first = first + fired; timed++; } level.firsts = level.firsts + "," + fired;
		shots = shots + bot.cb_shots - s0; hits = hits + bot.cb_hits - h0; relocates = relocates + bot.cb_relocates - r0;
		foe setOrigin(away + (0,0,2)); bot.health = 100; done = false;
		for(i = 0; i < 80; i++) { wait 0.05; if(!done && bot.f_mode == "chase") { chased++; done = true; } if(!done && bot.f_mode == "hunt" && bot.f_go == "wait" && i > 25) { waited++; done = true; } if(i == 20 && isDefined(bot.f_guess)) guessed++; }
		covers = covers + bot.cb_covers - c0; flanks = flanks + bot.cb_flanks - f0;
	}
	if(timed == 0) timed = 1;
	logPrint("M4;" + bot.cb_difficulty + ";encounters=" + n + ";first=" + (int)(first / timed) + ";shots=" + shots + ";hits=" + hits + ";covers=" + covers + ";relocates=" + relocates + ";chases=" + chased + ";flanks=" + flanks + ";waits=" + waited + ";guesses=" + guessed + ";firsts=" + level.firsts + ";odd_damage=" + level.odd + ";health=" + bot.maxhealth
		+ ";reaction=" + bot.s["reaction"] + ";accuracy=" + bot.s["accuracy"] + ";awareness=" + bot.s["awareness"] + ";aggression=" + bot.s["aggression"] + ";tactics=" + bot.s["tactics"] + "\n");
}
noteDamage(eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc)
{
	if(sWeapon == "kar98k_mp") { want = 30; if(sHitLoc == "torso_upper" || sHitLoc == "torso_lower" || sHitLoc == "head" || sHitLoc == "neck" || sHitLoc == "helmet") want = 1200; if(iDamage != want && sHitLoc != "none" && sHitLoc != "gun") level.odd++; }
	self [[level.callbackPlayerDamage2]](eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc);
}

// ---- roles: eight bots, one of them a named sniper
roles()
{
	team = getCvar("test_team"); setCvar("codbots_team", team); setCvar("codbots_roles", "rifleman 50 assault 37.5 sniper 12.5");
	setCvar("codbots_profile1", "Otto Krause role=sniper difficulty=veteran aggression=20"); setCvar("codbots_profile2", "Wrong role=wizard accuracy=abc speed=9 difficulty=regular");
	setCvar("codbots_add", "8"); for(i = 0; i < 200; i++) { wait 0.1; if(ready(8)) break; } wait 1;
	c = count(team); o = named("Otto Krause"); scoped = level.cb_arm[game[team]]["sniper"][0];
	t("four_three_one", c["rifleman"] == 4 && c["assault"] == 3 && c["sniper"] == 1 && armed(team), line(team));
	t("named_sniper_counts", isDefined(o) && o.cb_role == "sniper" && o getWeaponSlotWeapon("primary") == scoped && o.cb_difficulty == "veteran" && (int)o.s["aggression"] == 20, "Otto Krause: " + o.cb_role + ", " + o getWeaponSlotWeapon("primary") + ", " + o.cb_difficulty + ", aggression " + o.s["aggression"]);
	w = named("Wrong"); t("bad_profile_survives", isDefined(w) && w.sessionstate == "playing" && w.cb_difficulty == "regular", "unknown role, bad number and unknown key ignored; joined as " + w.cb_role + " with accuracy " + w.s["accuracy"]);
	// the server takes scoped rifles away
	setCvar(level.cb_allow[scoped], "0"); wait 0.6; everyoneDies(); b = maps\mp\gametypes\_codbots_roster::bots(); bad = 0; for(i = 0; i < b.size; i++) if(b[i] getWeaponSlotWeapon("primary") == scoped || !(maps\mp\gametypes\_codbots_roster::isAllowed(b[i] getWeaponSlotWeapon("primary")))) bad++;
	o = named("Otto Krause"); t("scoped_rifles_banned", bad == 0 && o getWeaponSlotWeapon("primary") != scoped && o.sessionstate == "playing", "Otto Krause is still a " + o.cb_role + " and carries " + o getWeaponSlotWeapon("primary") + "; bots with an illegal weapon: " + bad);
	// and only leaves one weapon
	list = maps\mp\gametypes\_codbots_skill::split("rifleman assault support", " "); keep = level.cb_arm[game[team]]["rifleman"][0]; save = "";
	for(i = 0; i < list.size; i++) { l = level.cb_arm[game[team]][list[i]]; for(k = 0; k < l.size; k++) if(l[k] != keep) setCvar(level.cb_allow[l[k]], "0"); }
	wait 0.6; everyoneDies(); b = maps\mp\gametypes\_codbots_roster::bots(); bad = 0; for(i = 0; i < b.size; i++) if(b[i] getWeaponSlotWeapon("primary") != keep) bad++;
	t("only_one_weapon_left", bad == 0, "all eight carry " + keep + ", exceptions " + bad);
	for(i = 0; i < list.size; i++) { l = level.cb_arm[game[team]][list[i]]; for(k = 0; k < l.size; k++) setCvar(level.cb_allow[l[k]], "1"); } setCvar(level.cb_allow[scoped], "1"); wait 0.6; everyoneDies(); everyoneDies();
	c = count(team); t("back_to_normal", c["rifleman"] == 4 && c["assault"] == 3 && c["sniper"] == 1 && armed(team), line(team));
	// everyone changes sides through AWE's admin command
	other = "allies"; if(team == "allies") other = "axis"; setCvar("g_switchteam", "-1"); wait 1; for(i = 0; i < 100 && !ready(8); i++) wait 0.1; everyoneDies(); wait 0.5; b = maps\mp\gametypes\_codbots_roster::bots(); bad = 0;
	for(i = 0; i < b.size; i++) { w = b[i] getWeaponSlotWeapon("primary"); own = false; for(r = 0; r < level.cb_roles.size; r++) { l = level.cb_arm[game[other]][level.cb_roles[r]]; for(k = 0; k < l.size; k++) if(l[k] == w) own = true; } if(!own || b[i].pers["team"] != other) bad++; }
	c = count(other); o = named("Otto Krause"); t("after_changing_sides", bad == 0 && c["rifleman"] == 4 && c["assault"] == 3 && c["sniper"] == 1 && armed(other) && o.cb_role == "sniper", "now " + game[other] + ": " + line(other) + "; wrong weapons " + bad);
}
// Does everyone hold the first-choice weapon for their role?
armed(team) { b = maps\mp\gametypes\_codbots_roster::bots(); for(i = 0; i < b.size; i++) if(b[i] getWeaponSlotWeapon("primary") != level.cb_arm[game[team]][b[i].cb_role][0]) return false; return true; }
ready(n) { b = maps\mp\gametypes\_codbots_roster::bots(); if(b.size < n) return false; for(i = 0; i < b.size; i++) if(b[i].sessionstate != "playing" || b[i] getWeaponSlotWeapon("primary") == "none") return false; return true; }
everyoneDies() { b = maps\mp\gametypes\_codbots_roster::bots(); for(i = 0; i < b.size; i++) b[i] suicide(); wait 1.5; for(i = 0; i < 100 && !ready(b.size); i++) wait 0.1; wait 0.5; }
named(n) { b = maps\mp\gametypes\_codbots_roster::bots(); for(i = 0; i < b.size; i++) if(b[i].name == n) return b[i]; return undefined; }
count(team) { for(i = 0; i < level.cb_roles.size; i++) c[level.cb_roles[i]] = 0; b = maps\mp\gametypes\_codbots_roster::bots(); for(i = 0; i < b.size; i++) if(b[i].pers["team"] == team) c[b[i].cb_role]++; return c; }
line(team) { c = count(team); s = c["rifleman"] + " riflemen, " + c["assault"] + " assault, " + c["support"] + " support, " + c["sniper"] + " sniper ("; b = maps\mp\gametypes\_codbots_roster::bots(); for(i = 0; i < b.size; i++) s = s + " " + b[i] getWeaponSlotWeapon("primary"); return s + " )"; }

// ---- adaptation: scripted fights between bots and stand-ins for people
stage()
{
	setCvar("codbots_team", "axis"); setCvar("codbots_add", "3"); wait 3; setCvar("codbots_team", "allies"); setCvar("codbots_add", "2"); wait 2.5;
	level.ann = puppet("Ann", "allies"); level.ben = puppet("Ben", "allies"); level.cas = puppet("Cas", "axis"); level.ann.cb_ashuman = true; level.ben.cb_ashuman = true; level.cas.cb_ashuman = true;
	for(i = 0; i < 100 && !ready(5); i++) wait 0.1; b = maps\mp\gametypes\_codbots_roster::bots(); for(i = 0; i < b.size; i++) { b[i].codbot_busy = true; b[i] keys(0); } wait 0.5;
}
botOf(team) { b = maps\mp\gametypes\_codbots_roster::bots(); for(i = 0; i < b.size; i++) if(b[i].pers["team"] == team) return b[i]; }
beats(a, b, times) { for(n = 0; n < times; n++) { for(i = 0; i < 100 && (a.sessionstate != "playing" || b.sessionstate != "playing"); i++) wait 0.1; b.awe_invulnerable = undefined; b thread [[level.callbackPlayerDamage]](a, a, 1000, 0, "MOD_RIFLE_BULLET", "kar98k_mp", b.origin, (0,0,1), "torso_upper"); wait 0.3; } for(i = 0; i < 100 && b.sessionstate != "playing"; i++) wait 0.1; wait 0.3; }
// a person beats whichever bot of that team is up, so a run of fights does not take all day
sweep(h, team, times)
{
	n = 0; for(i = 0; i < times * 60 && n < times; i++)
	{
		wait 0.1; if(h.sessionstate != "playing") continue; b = maps\mp\gametypes\_codbots_roster::bots();
		for(k = 0; k < b.size && n < times; k++) if(b[k].pers["team"] == team && b[k].sessionstate == "playing") { b[k].awe_invulnerable = undefined; b[k] thread [[level.callbackPlayerDamage]](h, h, 1000, 0, "MOD_RIFLE_BULLET", "kar98k_mp", b[k].origin, (0,0,1), "torso_upper"); n++; wait 0.1; }
	}
}
cycle() { b = maps\mp\gametypes\_codbots_roster::bots(); for(i = 0; i < b.size; i++) b[i] suicide(); wait 1; for(i = 0; i < 100 && !ready(b.size); i++) wait 0.1; wait 0.9; }
show(team) { b = botOf(team); return team + " bots: reaction " + (int)(b.s["reaction"] + 0.5) + ", accuracy " + (int)(b.s["accuracy"] + 0.5) + ", awareness " + (int)(b.s["awareness"] + 0.5) + ", shift " + b.cb_shift; }
same(a, b) { d = a - b; if(d < 0) d = 0 - d; return (d < 0.6); }
isHost(b) { return (same(b.s["reaction"], 600) && same(b.s["accuracy"], 50) && same(b.s["awareness"], 55) && b.cb_shift == 0); }
adapt()
{
	setCvar("codbots_adapt", "1"); stage(); x = botOf("axis"); y = botOf("allies");
	t("starts_at_host_settings", isHost(x) && isHost(y), show("axis") + "; " + show("allies"));
	sweep(level.ann, "axis", 3); cycle(); t("waits_for_a_trend", isHost(x), "after three straight losses to Ann: " + show("axis"));
	sweep(level.ann, "axis", 2); cycle(); t("axis_gets_tougher", x.s["reaction"] < 600 && x.s["accuracy"] > 50 && isHost(y), "Ann (Allies) beat Axis bots 5 of 5: " + show("axis") + "; " + show("allies"));
	beats(y, level.cas, 5); cycle(); t("allies_ease_off", y.s["reaction"] > 600 && y.s["accuracy"] < 50 && x.s["reaction"] < 600, "Cas (Axis) lost 5 of 5 to Allied bots: " + show("allies") + "; " + show("axis"));
	sweep(level.ann, "axis", 5); cycle(); t("each_human_counts_once", same(x.cb_shift * 100, 25), "Ann fought 10 times and is at 0.5, Ben never fought: the average is " + x.cb_shift);
	sweep(level.ben, "axis", 2); beats(x, level.ben, 3); sweep(level.ben, "axis", 3); beats(x, level.ben, 2); cycle(); t("even_fights_change_nothing", same(x.cb_shift * 100, 25), "Ben won 5 of 10: " + show("axis"));
	// things that must not count
	n0 = 0; if(isDefined(level.ann.pers["cb_fights"])) n0 = level.ann.pers["cb_fights"]; beats(level.ann, level.cas, 2); beats(x, y, 2); level.ann suicide(); wait 1.5; n1 = 0; if(isDefined(level.ann.pers["cb_fights"])) n1 = level.ann.pers["cb_fights"];
	t("ignores_other_deaths", n0 == n1, "human against human, bot against bot and suicide leave the count at " + n1);
	level.ben.pers["cb_adapt"] = 0.75; sweep(level.ann, "axis", 15); sweep(level.ben, "axis", 10); cycle(); t("stays_within_limits", same(x.cb_shift, 1) && same(x.s["reaction"], 420) && same(x.s["accuracy"], 65), "after 25 more straight losses, with a 30 percent limit: " + show("axis") + ", tactics " + x.s["tactics"] + " of " + (45 + level.cb_nudge[x.cb_mood]["tactics"] + level.cb_nudge[x.cb_role]["tactics"]));
	// Ann changes sides: her record goes with her
	level.ann maps\mp\gametypes\_teams::ChangeTeam("axis"); wait 0.3; level.ann notify("menuresponse", game["menu_weapon_axis"], "kar98k_mp"); wait 1.5; cycle(); want = (level.ann.pers["cb_adapt"] + level.cas.pers["cb_adapt"]) / 2;
	t("follows_team_changes", same(y.cb_shift * 100, want * 100) && same(x.cb_shift * 100, level.ben.pers["cb_adapt"] * 100), "Ann now faces Allied bots: " + show("allies") + " (average of Ann and Cas), Axis bots face only Ben: " + x.cb_shift);
	// nobody left on the Allied side
	level.ben maps\mp\gametypes\_teams::ChangeTeam("axis"); wait 0.3; level.ben notify("menuresponse", game["menu_weapon_axis"], "kar98k_mp"); wait 1.5; cycle(); t("no_human_opponents", isHost(x), "no human faces the Axis bots: " + show("axis"));
	setCvar("codbots_adapt", "0"); wait 0.8; cycle(); t("switched_off", isHost(x) && isHost(y), show("axis") + "; " + show("allies"));
	setCvar("codbots_adapt", "1");
}
// Same server, straight after the adaptive team match, still switched on.
adaptDm()
{
	stage(); x = botOf("axis"); a = isHost(x); sweep(level.ann, "axis", 12); beats(botOf("allies"), level.cas, 6); cycle(); y = botOf("allies");
	t("deathmatch_stays_fixed", a && isHost(x) && isHost(y), "adaptation switched on, 12 losses and 6 wins: " + show("axis") + "; " + show("allies"));
}
