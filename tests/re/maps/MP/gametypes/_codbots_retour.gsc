// Bots in Retrieval, one case per round. test_cases is a list such as "p,r,c":
//   p  five attackers with nobody in the way: they should steal every object of the map and take it to its goal
//   r  the same, but whoever carries an object dies on the way: another one should pick it up where it lies, and deliver it
//   b  as p, but one of them stands in the goal all the time, the one the game's trigger notices first: the others deliver all the same
//   w  as p, but the carrier is held up for 20 seconds on the way: those who go along should come back and stay, and it is delivered in the end
//   f  somebody has dropped the object somewhere on the way to the goal: five attackers just starting out should find it there
//   c  a bot has just picked the object up and runs for the goal, and five defenders have only just started: do they cut it off?
//   n  five defenders with nobody coming: where do they stand, and do they stay by the object?
//   g  someone who is not a bot, on the attackers' side, takes the object and carries it: the bots should leave it to them and come along
//   t  can every object be picked up from every place that the bots use for it? Tried by someone of the defenders, for whom it stays where it is
// The other side has someone who is out of everyone's sight below the map, so that the round goes on.
main()
{
	while(!isDefined(level.codbots)) wait 0.05;
	list = maps\mp\gametypes\_codbots_skill::split(getCvar("test_cases"), ","); attack = (list[0] != "c" && list[0] != "n" && list[0] != "t"); mine = game["re_defenders"]; theirs = game["re_attackers"]; if(attack) { mine = game["re_attackers"]; theirs = game["re_defenders"]; }
	if(!isDefined(game["rt_on"]))
	{
		game["rt_on"] = true; wait 5.5; names[0] = "Bill"; names[1] = "Sam"; names[2] = "Joe"; names[3] = "Tom"; names[4] = "Walt"; k = getCvarInt("test_bots"); if(k < 1) k = 5;
		for(i = 0; i < k; i++) { maps\mp\gametypes\_codbots::addBot(names[i], mine, ""); wait 0.3; }
		if(list[0] == "c") maps\mp\gametypes\_codbots::addBot("Jack", theirs, ""); else { stranger(theirs); wait 0.2; } if(list[0] == "g" || list[0] == "t") stranger(mine);
		return;
	}
	if(!game["matchstarted"]) return;
	if(!isDefined(game["rt_n"])) game["rt_n"] = 0; n = game["rt_n"]; game["rt_n"] = n + 1; if(n >= list.size) { logPrint("RT;END\n"); return; }
	level thread menus(); what = list[n]; level.rt_what = what;
	while(!level.re_on) wait 0.05;
	s = strangers(theirs); for(i = 0; i < s.size; i++) s[i] thread below(i); level thread story();
	if(what == "r") level thread accidents(); if(what == "f") level thread lost(theirs); if(what == "b") level thread blocker(); if(what == "w") level thread heldUp(); if(what == "g") { l = strangers(mine); l[0] thread person(); } if(what == "c") { level thread chase(theirs, mine); return; } if(what == "n") { level thread posts(); return; } if(what == "t") { l = strangers(mine); l[0] thread touches(); return; }
	t0 = getTime(); while(!level.roundended && getTime() - t0 < 225000) wait 0.1;
	left = level.re_n - level.objectives_done;
	r = "ok"; if(left > 0) r = "FAIL"; logPrint("RT;" + what + ";" + r + ";" + (level.re_n - left) + " of " + level.re_n + " delivered;" + (getTime() - t0) * 0.001 + " s\n"); if(r == "FAIL") report(); if(!level.roundended) level thread maps\mp\gametypes\re::endRound("draw");
}
// How long everything took
story()
{
	t0 = getTime(); for(k = 0; k < level.re_n; k++) was[k] = "home";
	n = 0; with = 0; before = 0; idle = 0; f = 0;
	while(!level.roundended) { wait 0.1; f++; if(f % 10 == 0) for(k = 0; k < level.re_n; k++) if(level.re_state[k] == "carried" && isDefined(level.re_by[k])) { b = bots(); c = level.re_by[k]; for(i = 0; i < b.size; i++) { if(b[i] == c || b[i].pers["team"] != c.pers["team"]) continue; n++; if(distance(b[i].origin, c.origin) < 700) with++; else if(distance(b[i].origin, level.re_site[level.re_goal[k]]) < 1300) before++; if(isDefined(b[i].cb_speed) && b[i].cb_speed < 20) idle++; } }
		for(k = 0; k < level.re_n; k++) if(level.re_state[k] != was[k]) { was[k] = level.re_state[k]; logPrint("RTS;" + level.rt_what + ";" + k + ";" + was[k] + ";" + (getTime() - t0) * 0.001 + "\n"); } }
	if(n > 0) logPrint("RT;company;" + (int)(with * 100 / n) + " percent within 700 of the carrier, " + (int)(before * 100 / n) + " at the goal, " + (int)(idle * 100 / n) + " standing\n");
}
stranger(team)
{
	w["american"] = "m1garand_mp"; w["british"] = "enfield_mp"; w["russian"] = "mosin_nagant_mp"; w["german"] = "kar98k_mp";
	p = addtestclient(); wait 0.4; p notify("menuresponse", game["menu_team"], team); wait 0.3; p notify("menuresponse", game["menu_weapon_" + team], w[game[team]]);
}
strangers(team) { p = getEntArray("player", "classname"); o = []; for(i = 0; i < p.size; i++) if(!isDefined(p[i].codbot) && (!isDefined(team) || p[i].pers["team"] == team)) o[o.size] = p[i]; return o; }
bots(team) { p = getEntArray("player", "classname"); o = []; for(i = 0; i < p.size; i++) if(isDefined(p[i].codbot) && p[i].sessionstate == "playing" && (!isDefined(team) || p[i].pers["team"] == team)) o[o.size] = p[i]; return o; }
menus() { for(;;) { wait 0.25; s = strangers(); for(i = 0; i < s.size; i++) if(isDefined(s[i].awe_weaponselectmsg)) s[i] notify("menuresponse", game["menu_weapon_" + s[i].pers["team"]], "close"); } }
// Out of sight and out of reach
below(i)
{
	self.awe_invulnerable = true; if(!isDefined(self.rt_box)) self.rt_box = spawn("script_origin", (0,0,0)); self unlink(); self.rt_box.origin = level.re_site[0] + (i * 100, 0, -2500); self setOrigin(self.rt_box.origin); self linkTo(self.rt_box);
}
hold(bits) { setCvar("codbots_in" + self getEntityNumber(), 1073741824 + bits); }
// Whoever carries an object dies once, a third of the way along.
accidents()
{
	for(k = 0; k < level.re_n; k++) level thread accident(k);
}
accident(k)
{
	while(level.re_state[k] != "carried") { wait 0.1; if(level.roundended) return; } b = level.re_by[k]; t = getTime();
	while(isDefined(b) && level.re_state[k] == "carried" && maps\mp\gametypes\_codbots_re::along(k, b.origin) < level.re_len[k] * 0.33 && getTime() - t < 40000) wait 0.1;
	if(level.re_state[k] != "carried" || !isDefined(b)) return; logPrint("RT;accident;" + k + ";" + b.origin + ";" + b.nav_state + "\n"); b suicide();
}
heldUp()
{
	k = 0; while(level.re_state[k] != "carried") { wait 0.1; if(level.roundended) return; for(j = 0; j < level.re_n; j++) if(level.re_state[j] == "carried") k = j; } b = level.re_by[k];
	while(isDefined(b) && level.re_state[k] == "carried" && maps\mp\gametypes\_codbots_re::along(k, b.origin) < level.re_len[k] * 0.3) wait 0.1; if(level.re_state[k] != "carried") return;
	b.codbot_busy = true; b maps\mp\gametypes\_codbots_nav::stopMoving(); b maps\mp\gametypes\_codbots::setInput(0); near = 0; n = 0; moved = 0; logPrint("RT;held up;" + b.origin + "\n");
	for(t = 0; t < 40; t++) { wait 0.5; if(t < 24) continue; l = bots(); for(i = 0; i < l.size; i++) if(l[i] != b && isDefined(l[i].re_job) && l[i].re_job == "escort") { n++; if(distance(l[i].origin, b.origin) < 450) near++; if(isDefined(l[i].cb_speed) && l[i].cb_speed > 60) moved++; } }
	if(n == 0) n = 1; logPrint("RT;held up;those who go along: " + (int)(near * 100 / n) + " percent within 450 after 12 s, " + (int)(moved * 100 / n) + " percent on the move\n"); b.codbot_busy = undefined;
}
blocker()
{
	b = bots(); while(b.size < 5) { wait 0.1; b = bots(); } who = b[0]; for(i = 1; i < b.size; i++) if(b[i] getEntityNumber() < who getEntityNumber()) who = b[i]; l = level.re_near[level.re_goal[0]]; who.codbot_busy = true; who maps\mp\gametypes\_codbots_nav::stopMoving(); who maps\mp\gametypes\_codbots::setInput(0); who setOrigin(l[l.size - 1]["o"] + (0,0,2));
}
// Object 0 lies on the ground a good way along.
lost(team)
{
	l = level.re_pass[0]; s = l[(int)(l.size * 0.6)]; e = level.re_ent[0]; t = bulletTrace(s["o"] + (0,0,30), s["o"] + (0,0,-60), false, undefined); e.origin = t["position"]; e.trigger.origin = e.origin; logPrint("RT;lost;" + e.origin + "\n");
}
// A person on the attackers' side: stands at object 0, picks it up after a while and moves to the goal.
person()
{
	self hold(0); /* or the game presses keys for them at random */ self.awe_invulnerable = true; l = level.re_near[0]; self setOrigin(l[0]["o"] + (0,0,2)); level thread shares(self); wait 8;
	for(k = 0; k < 40 && level.re_state[0] == "home"; k++) { a = vectorToAngles(level.re_pos[0] + (0,0,4) - (self.origin + (0,0,60))); self setPlayerAngles((maps\mp\gametypes\_codbots_nav::wrap(a[0]), a[1], 0)); self hold(64); wait 0.1; self hold(0); wait 0.1; }
	who = "nobody"; if(isDefined(level.re_by[0])) who = level.re_by[0].name; logPrint("RT;person;picked up by " + who + ", that is me " + (isDefined(level.re_by[0]) && level.re_by[0] == self) + "\n"); level.rt_mine = true;
	box = spawn("script_origin", self.origin); self linkTo(box); q = level.re_pass[0]; at = self.origin;
	for(i = 0; i <= q.size; i++) { if(i < q.size) to = q[i]["o"]; else { g = level.re_near[level.re_goal[0]]; to = g[0]["o"]; } t = distance(at, to) / 170; box moveTo(to + (0,0,2), t); wait t; at = to; wait 0.5; }
	self unlink(); wait 1; self hold(65536); wait 0.5; self hold(0);
}
shares(who)
{
	k = 0; near = 0; took = 0; along = 0; n = 0;
	while(!level.roundended) { wait 0.5; b = bots(); if(!isDefined(level.rt_mine)) { for(i = 0; i < b.size; i++) if(isDefined(b[i].re_job) && b[i].re_job == "take") took++; k++; } else { for(i = 0; i < b.size; i++) { if(distance(b[i].origin, who.origin) < 700) near++; along++; } } }
	if(k == 0) k = 1; if(along == 0) along = 1; logPrint("RT;person;bots told to take it meanwhile " + took * 0.5 + " s;of the bots " + (int)(near * 100 / along) + " percent close by on the way\n");
}
// One attacker is put at object 0 at once and runs for it. The defenders have just come into the game, wherever that is on this map.
chase(team, mine)
{
	b = bots(team); if(b.size == 0) { logPrint("RT;c;FAIL;no thief\n"); level thread maps\mp\gametypes\re::endRound("draw"); return; } c = b[0]; c.re_what = 0; c.re_job = undefined; level.re_target = 0; elsewhere(mine); c.awe_invulnerable = true; l = level.re_near[0]; c setOrigin(l[0]["o"] + (0,0,2)); level.re_go[0] = true; t0 = getTime(); seen = 0; closest = 100000; d = bots(mine); for(i = 0; i < d.size; i++) logPrint("RTC;start " + (int)distance(d[i].origin, level.re_site[0]) + " from the object, " + (int)distance(d[i].origin, level.re_site[level.re_goal[0]]) + " from the goal\n");
	while(level.re_state[0] != "carried" && getTime() - t0 < 20000) wait 0.05; if(level.re_state[0] != "carried") { logPrint("RT;c;FAIL;not picked up\n"); report(); level thread maps\mp\gametypes\re::endRound("draw"); return; } t1 = getTime(); wait 2; c.awe_invulnerable = undefined; o = c.origin;
	while(!level.roundended && c.sessionstate == "playing" && getTime() - t1 < 150000)
	{
		wait 0.1; o = c.origin; d = bots(mine); for(i = 0; i < d.size; i++) { x = distance(d[i].origin, o); if(x < closest) closest = x; if(seen == 0 && d[i].f_visible) { seen = getTime() - t1; logPrint("RTC;first seen after " + seen * 0.001 + " s;" + (int)x + " away;" + (int)maps\mp\gametypes\_codbots_re::along(0, o) + " of " + level.re_len[0] + ";job " + d[i].re_job + "\n"); } }
	}
	done = (level.objectives_done > 0); r = "ok"; if(done) r = "FAIL"; e = "stopped"; if(done) e = "got away"; logPrint("RT;c;" + r + ";" + e + " at " + (int)maps\mp\gametypes\_codbots_re::along(0, o) + " of " + level.re_len[0] + ";after " + (getTime() - t1) * 0.001 + " s;seen after " + seen * 0.001 + ";closest " + (int)closest + "\n"); if(!level.roundended) level thread maps\mp\gametypes\re::endRound("draw");
}
// Where the defenders start right next to the object there is nothing to cut off: put them down somewhere else on the map.
elsewhere(team)
{
	d = bots(team); if(d.size == 0 || distance(d[0].origin, level.re_site[0]) > 1500) return; o = undefined;
	for(k = 0; k < 500 && !isDefined(o); k++) { w = randomInt(level.nav_inside); x = distance(level.nav_o[w], level.re_site[0]); if(x > 1500 && x < 3500) o = level.nav_o[w]; } if(!isDefined(o)) return; used = [];
	for(i = 0; i < d.size; i++) { best = -1; bd = 100000; for(w = 0; w < level.nav_inside; w++) { x = distance(level.nav_o[w], o); if(x < bd && !isDefined(used[w])) { bd = x; best = w; } } used[best] = true; d[i] setOrigin(level.nav_o[best] + (0,0,2)); if(d[i].nav_state == "moving") d[i] maps\mp\gametypes\_codbots_nav::stopMoving(); }
	wait 0.1;
}
touches()
{
	b = bots(); for(i = 0; i < b.size; i++) b[i] thread below(i + 2); self.awe_invulnerable = true; good = 0; all = 0; bad = ""; wait 1.5; self hold(64); wait 0.2; self hold(0); wait 0.3; // the first press only shows that they are there
	for(k = 0; k < level.re_n; k++)
	{
		self thread ears(level.re_ent[k]); l = level.re_near[k];
		for(i = 0; i < l.size; i++)
		{
			self setOrigin(l[i]["o"] + (0,0,2)); wait 0.4; e = self.origin + (0,0,60); a = vectorToAngles(level.re_pos[k] + (0,0,4) - e); self setPlayerAngles((maps\mp\gametypes\_codbots_nav::wrap(a[0]), a[1], 0)); wait 0.1; self.rt_got = false; self hold(64); wait 0.15; self hold(0); wait 0.15;
			all++; if(self.rt_got) good++; else { t = bulletTrace(e, level.re_pos[k] + (0,0,6), false, self); bad = bad + " " + k + ":" + self.origin + " eye " + (int)distance(e, level.re_pos[k]) + " blocked " + (int)distance(t["position"], level.re_pos[k]) + " before it"; }
		}
	}
	r = "ok"; if(good < all) r = "FAIL"; logPrint("RT;t;" + r + ";" + good + " of " + all + " places work" + bad + "\n"); level thread maps\mp\gametypes\re::endRound("draw");
}
ears(o) { self notify("ears"); self endon("ears"); for(;;) { o.trigger waittill("trigger", x); if(isDefined(x) && x == self) self.rt_got = true; } }
posts()
{
	wait 45; near = 0; n = 0; sum = 0; for(t = 0; t < 40; t++) { wait 1; b = bots(); for(i = 0; i < b.size; i++) { if(isDefined(b[i].re_job) && b[i].re_job == "post") continue; best = 100000; for(k = 0; k < level.re_n; k++) { d = distance(b[i].origin, level.re_site[k]); if(d < best) best = d; } if(best < 1100) near++; sum = sum + best; n++; } }
	r = "ok"; if(near < n * 0.8) r = "FAIL"; logPrint("RT;n;" + r + ";" + (int)(near * 100 / n) + " percent of the time within 1100 of an object, without those who go to meet the others, " + (int)(sum / n) + " on average\n"); if(r == "FAIL") report(); level thread maps\mp\gametypes\re::endRound("draw");
}
report()
{
	p = getEntArray("player", "classname");
	for(k = 0; k < level.re_n; k++) logPrint("RT;object;" + k + ";" + level.re_state[k] + ";" + level.re_pos[k] + "\n");
	for(i = 0; i < p.size; i++) if(isDefined(p[i].codbot)) { j = "none"; if(isDefined(p[i].re_job)) j = p[i].re_job; d = "none"; if(isDefined(p[i].re_dest)) d = p[i].re_dest; w = "-"; if(isDefined(p[i].re_what)) w = p[i].re_what; logPrint("RT;bot;" + p[i].name + ";" + p[i].sessionstate + ";" + p[i].origin + ";" + p[i].nav_state + ";job " + j + " at " + w + ";to " + d + "\n"); }
}
