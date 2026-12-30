// Teamwork, one case per server. test_case is one of:
//   c  call-outs: one of three bots sees an enemy whom the others cannot see. Somebody close by should come, to where the enemy was and not to where
//      they have gone since, and nobody from far away should notice. The same with teamwork 0: nobody comes
//   p  loose pairs: six bots with nobody to fight. Do they keep together, and keep moving? test_level sets codbots_teamwork
//   v  somebody who is not a bot gives orders with the game's voice messages and walks about: follow me, hold, regroup, fall back
//   w  the same person stands still: both flanks, move in, suppressing fire, and what becomes of an order when the person dies
//   r  a real game window (HOSTED=1): does the script take its player for a person, where does it think they look, and do bots listen to them?
//   m  orders in the modes with an objective: bots leave their job for the person, and take it up again afterwards. In modes with rounds "Move in!" sends all of them
main()
{
	while(!isDefined(level.codbots) || !isDefined(level.nav_ready) || !level.nav_ready) wait 0.05; c = getCvar("test_case"); if(c == "m") { modes(); return; } wait 5.5; level thread menus();
	if(c == "r") real(); if(c == "c") callOuts(); if(c == "p") pairs(); if(c == "v" || c == "w") voices(c);
	logPrint("TT;END\n");
}
t(name, ok, text) { r = "FAIL"; if(ok) r = "ok"; logPrint("TT;" + r + ";" + name + ";" + text + "\n"); }
add(n, team) { name[0] = "Otto"; name[1] = "Karl"; name[2] = "Fritz"; name[3] = "Hans"; name[4] = "Emil"; name[5] = "Kurt"; out = []; for(i = 0; i < n; i++) { w = "kar98k_mp"; if(i % 2 == 1) w = "mp40_mp"; out[i] = maps\mp\gametypes\_codbots::addBot(name[i], team, w); wait 0.35; } return out; }
stranger(team)
{
	w["american"] = "m1garand_mp"; w["british"] = "enfield_mp"; w["russian"] = "mosin_nagant_mp"; w["german"] = "kar98k_mp"; p = addtestclient(); wait 0.4; p notify("menuresponse", game["menu_team"], team); wait 0.4; p notify("menuresponse", game["menu_weapon_" + team], w[game[team]]);
	for(i = 0; i < 60 && p.sessionstate != "playing"; i++) wait 0.1; p.awe_invulnerable = true; return p;
}
menus() { for(;;) { wait 0.25; p = getEntArray("player", "classname"); for(i = 0; i < p.size; i++) if(!isDefined(p[i].codbot) && isDefined(p[i].awe_weaponselectmsg)) p[i] notify("menuresponse", game["menu_weapon_" + p[i].pers["team"]], "close"); } }
clearly(a, b) { return maps\mp\gametypes\_codbots_sight::clear(a + (0,0,60), b + (0,0,42), undefined); }
wp() { return level.nav_o[randomInt(level.nav_inside)]; }
keepStill() { self.codbot_busy = true; self maps\mp\gametypes\_codbots_nav::stopMoving(); self maps\mp\gametypes\_codbots::setInput(0); }
put(o) { self setOrigin(o + (0,0,2)); }
face(o) { a = vectorToAngles(o - self.origin); self setPlayerAngles((0, a[1], 0)); }
away(p) { p unlink(); if(!isDefined(p.tt_box)) p.tt_box = spawn("script_origin", (0,0,0)); p.tt_box.origin = level.nav_o[0] + (0,0,-3000); p setOrigin(p.tt_box.origin); p linkTo(p.tt_box); }

// ---- call-outs ----
callOuts()
{
	b = add(3, "axis"); wait 1; e = stranger("allies"); away(e); setCvar("codbots_teamwork", "100"); wait 1.5; good = 0; tries = 0; far = 0; text = "";
	for(r = 0; r < 5; r++)
	{
		if(r == 4) { setCvar("codbots_teamwork", "0"); wait 1.5; }
		// a: the one who sees them at q. m: somebody 500 to 1100 away who does not. f: somebody far off. z: where the enemy is after the call
		for(i = 0; i < 3; i++) b[i] keepStill(); q = undefined; for(k = 0; k < 4000 && !isDefined(q); k++) { if(k % 60 == 59) wait 0.05; u = wp(); v = wp(); d = distance(u, v); if(d < 450 || d > 900 || !clearly(u, v)) continue; m = wp(); d = distance(m, v); if(d < 500 || d > 1150 || distance(m, u) > 1500 || distance(m, u) < 250 || clearly(m, v) || abs(m[2] - v[2]) > 150) continue; q = v; }
		if(!isDefined(q)) { text = text + " [no place]"; continue; } f = m; for(k = 0; k < 400; k++) { x = wp(); if(distance(x, u) > distance(f, u) && !clearly(x, q)) f = x; } z = f;
		b[0] put(u); b[1] put(m); b[2] put(f); e unlink(); e put(q); b[0] face(q); wait 0.3; for(i = 0; i < 3; i++) { b[i] maps\mp\gametypes\_codbots_fight::reset(); b[i].tm_tongue = 0; b[i].tm_helps = undefined; b[i].health = 100; b[i].cb_role = "rifleman"; } level.tm_told = []; b[0].codbot_busy = undefined; b[0].codbot_hold = true;
		t0 = getTime(); for(i = 0; i < 200 && level.tm_told.size == 0; i++) wait 0.05; told = (level.tm_told.size > 0); for(i = 0; i < 40 && level.tm_calls.size == 0; i++) wait 0.05; if(level.tm_calls.size > 0) at = level.tm_calls[0]["pos"]; else at = q; away(e); wait 0.05; b[1].codbot_busy = undefined; b[2].codbot_busy = undefined; b[0].codbot_busy = true; b[0] maps\mp\gametypes\_codbots::setInput(0);
		view = false; near = 100000; went = false; noticed = false; for(i = 0; i < 280 && near > 170; i++) { wait 0.05; if(isDefined(b[1].tm_helps) && b[1].tm_helps > t0) went = true; if(b[2].f_heardtime > t0 || (isDefined(b[2].tm_helps) && b[2].tm_helps > t0)) noticed = true; d = distance(b[1].origin, at); if(d < near) near = d; if(i > 20 && clearly(b[1].origin, at)) view = true; } b[0].codbot_hold = undefined;
		if(r == 4) { t("teamwork 0", !told && !went, "called out " + told + ", came " + went); continue; }
		tries++; if(noticed && distance(f, u) > 2000) far++; if(told && went && (view || near < 420 || near < distance(m, q) * 0.5)) good++; text = text + " [told " + told + ", " + (int)distance(m, q) + " away, came " + went + " to within " + (int)near + ", saw the place " + view + ", place told off by " + (int)distance(at, q) + ", far one " + (int)distance(f, u) + " noticed " + noticed + "]";
	}
	t("somebody comes", tries > 0 && good * 4 >= tries * 3, good + " of " + tries + text); t("not heard far away", far == 0, far + " of " + tries);
}
abs(v) { if(v < 0) return 0 - v; return v; }

// ---- loose pairs ----
pairs()
{
	b = add(6, "axis"); wait 14; n = 0; close = 0; jam = 0; walked = 0; paired = 0; for(i = 0; i < b.size; i++) { b[i].tt_was = b[i].origin; b[i].tt_still = 0; } longest = 0;
	for(s = 0; s < 110; s++)
	{
		wait 0.5; for(i = 0; i < b.size; i++)
		{
			d = distance(b[i].origin, b[i].tt_was); walked = walked + d; b[i].tt_was = b[i].origin; if(d < 8 && b[i].cb_role != "sniper") b[i].tt_still = b[i].tt_still + 0.5; else b[i].tt_still = 0; if(b[i].tt_still > longest) longest = b[i].tt_still;
			if(!isDefined(b[i].tm_lead)) continue; paired++; n++; if(distance(b[i].origin, b[i].tm_lead.origin) < 800) close++; else if(s % 10 == 0) logPrint("TT;apart;" + b[i].name + ";" + (int)distance(b[i].origin, b[i].tm_lead.origin) + ";" + b[i].nav_state + ";leader " + b[i].tm_lead.nav_state + "\n");
		}
	}
	if(n == 0) n = 1; share = (int)(close * 100 / n); text = share + " percent of the time within 800 of the one they go with; " + (int)(paired / 110 * 10) * 0.1 + " of 6 go with somebody; " + (int)(walked / 6 / 55) + " units a second each; longest standstill " + longest + " s";
	if(getCvar("codbots_teamwork") == "0") t("on their own", paired == 0, text); else t("together", share >= 60 && walked / 6 / 55 > 60 && longest < 20, text);
}

// ---- a real player ----
real()
{
	me = undefined; while(!isDefined(me)) { wait 0.5; p = getEntArray("player", "classname"); for(i = 0; i < p.size; i++) if(p[i] getEntityNumber() == 0 && !isDefined(p[i].codbot)) me = p[i]; } w["american"] = "m1garand_mp"; w["british"] = "enfield_mp"; w["russian"] = "mosin_nagant_mp";
	wait 1; me notify("menuresponse", game["menu_serverinfo"], "close"); wait 0.5; me closeMenu(); me notify("menuresponse", game["menu_team"], "allies"); wait 0.5; me closeMenu(); me notify("menuresponse", game["menu_weapon_allies"], w[game["allies"]]); wait 0.5; me closeMenu(); wait 1; b = add(4, "allies"); wait 4; me.awe_invulnerable = true;
	t("a person", me.sessionstate == "playing" && maps\mp\gametypes\_codbots_skill::isHuman(me) && isDefined(me.tm_ears), me.name + " " + me.sessionstate);
	for(k = 0; k < 3; k++) { me setPlayerAngles((20 - k * 20, 60 + k * 90, 0)); wait 1; o = me maps\mp\gametypes\_codbots_team::lookAt(); a = vectorToAngles(o - me.origin); d = abs(maps\mp\gametypes\_codbots_fight::wrap(a[1] - me.angles[1])); logPrint("TT;looks;set " + (20 - k * 20) + " " + (60 + k * 90) + ";script reads " + me.angles + ";place " + (int)distance(o, me.origin) + " away, " + d + " degrees off\n"); }
	for(i = 0; i < 4; i++) { x = b[i] maps\mp\gametypes\_codbots_team::beside(maps\mp\gametypes\_codbots_team::cellNear(me.origin), me.origin, 150, 700, me.origin); b[i] maps\mp\gametypes\_codbots_nav::stopMoving(); if(isDefined(x)) b[i] put(level.nav_o[x]); }
	me speaks("quickcommands", "1"); wait 1; n = order(b, "follow"); wait 9; m = near(b, me.origin, 650); c = near(b, me.origin, 55); t("follow me", n == 4 && m >= 3 && c == 0, n + " told, " + m + " around the person, " + c + " too close"); me speaks("quickcommands", "8"); wait 1; t("regroup", order(b, "regroup") == 4, order(b, "regroup") + " told");
}

// ---- in the other modes ----
modes()
{
	g = getCvar("g_gametype"); rounds = (g == "sd" || g == "re"); mine = "axis"; theirs = "allies"; if(rounds) { mine = game["attackers"]; if(g == "re") mine = game["re_attackers"]; theirs = "allies"; if(mine == "allies") theirs = "axis"; }
	if(!isDefined(game["tt_on"]))
	{
		game["tt_on"] = true; wait 5.5; level thread menus(); n[0] = "Bill"; n[1] = "Sam"; n[2] = "Joe"; n[3] = "Tom"; for(i = 0; i < 4; i++) { maps\mp\gametypes\_codbots::addBot(n[i], mine, ""); wait 0.35; } if(g == "bel") { maps\mp\gametypes\_codbots::addBot("Walt", mine, ""); wait 0.4; maps\mp\gametypes\_codbots::addBot("Ned", mine, ""); wait 2.5; } // the game makes two of the first six the hunted
		p = stranger(mine); if(g != "bel") { e = stranger(theirs); if(!rounds) away(e); } if(rounds) return; // the round starts now
	}
	else level thread menus();
	p = undefined; for(i = 0; i < 200 && (rounds && !game["matchstarted"]); i++) wait 0.1; if(rounds && !game["matchstarted"]) return; wait 3; l = getEntArray("player", "classname"); for(i = 0; i < l.size; i++) if(!isDefined(l[i].codbot)) { if(l[i].pers["team"] == mine && !isDefined(p)) p = l[i]; else away(l[i]); l[i].awe_invulnerable = true; }
	if(!isDefined(p)) { t("person", false, "nobody on " + mine); logPrint("TT;END\n"); return; } p.cb_ashuman = true; p.nav_stuckcount = 0; p.nav_lost = 0; p.f_erry = 0; p.f_errp = 0; p.f_visible = false; p.cb_spawned = getTime(); p maps\mp\gametypes\_codbots_fight::reset(); setCvar("codbots_teamwork", "50");
	wait 5; b = side(mine); near0 = 0; for(i = 0; i < b.size; i++) { x = b[i] maps\mp\gametypes\_codbots_team::beside(maps\mp\gametypes\_codbots_team::cellNear(p.origin), p.origin, 120, 600, p.origin); if(isDefined(x) && !isDefined(b[i].cb_perch)) { b[i] maps\mp\gametypes\_codbots_nav::stopMoving(); b[i] put(level.nav_o[x]); } }
	p speaks("quickcommands", "1"); wait 1; n = order(b, "follow"); p walkTo(goal(p.origin, 700, 1500)); wait 8; b = side(mine); m = near(b, p.origin, 700); t("follow me in " + g, n >= b.size - 1 && m >= b.size - 1, n + " of " + b.size + " told, " + m + " with the person at the end");
	if(rounds) { p speaks("quickcommands", "2"); wait 1.2; go = false; if(g == "sd") { for(i = 0; i < level.sd_go.size; i++) if(level.sd_go[i]) go = true; } else for(i = 0; i < level.re_go.size; i++) if(level.re_go[i]) go = true; t("move in starts the attack", go && order(b, "follow") == 0, "go " + go + ", still following " + order(b, "follow")); }
	else { p.awe_invulnerable = undefined; p suicide(); }
	wait 9; b = side(mine); job = 0; busy = 0; for(i = 0; i < b.size; i++) { if(isDefined(b[i].sd_job) || isDefined(b[i].re_job) || isDefined(b[i].hq_job) || isDefined(b[i].bel_prey) || isDefined(b[i].bel_dest)) job++; if(!isDefined(b[i].tm_order)) busy++; } t("back to work in " + g, busy == b.size && job >= b.size - 1, job + " of " + b.size + " have a job again");
	logPrint("TT;END\n");
}
side(team) { p = getEntArray("player", "classname"); o = []; for(i = 0; i < p.size; i++) if(isDefined(p[i].codbot) && p[i].sessionstate == "playing" && p[i].pers["team"] == team) o[o.size] = p[i]; return o; }

// ---- orders ----
// The person walks by the same route data as bots, but is not one of them.
walkTo(o)
{
	w = maps\mp\gametypes\_codbots_team::cellNear(o); self maps\mp\gametypes\_codbots_nav::moveToWaypoint(w); t0 = getTime();
	while(getTime() - t0 < 60000 && (self.nav_state == "moving" || self.nav_state == "planning")) { self maps\mp\gametypes\_codbots_nav::navStep(); wait 0.05; level notify("tt_step"); } self maps\mp\gametypes\_codbots::setInput(0);
}
speaks(menu, n) { wait 2.2; self notify("menuresponse", game["menu_" + menu], n); wait 0.1; }
near(b, o, r) { n = 0; for(i = 0; i < b.size; i++) if(distance(b[i].origin, o) < r) n++; return n; }
order(b, what) { n = 0; for(i = 0; i < b.size; i++) if(isDefined(b[i].tm_order) && b[i].tm_order == what) n++; return n; }
company(b, p) { p endon("tt_there"); level.tt_n = 0; level.tt_near = 0; level.tt_push = 0; for(z = 1; ; z++) { wait 0.5; if(z % 3 == 0) { x = ""; for(i = 0; i < b.size; i++) { sp = 0; if(isDefined(b[i].cb_speed)) sp = (int)b[i].cb_speed; x = x + " [" + (int)distance(b[i].origin, p.origin) + " " + b[i].nav_state + " " + sp + "]"; } logPrint("TT;way;" + (int)p.origin[0] + " " + (int)p.origin[1] + " steps " + p.tm_steps + " speed " + (int)p.cb_speed + x + "\n"); } for(i = 0; i < b.size; i++) { level.tt_n++; d = distance(b[i].origin, p.origin); if(d < 700) level.tt_near++; if(d < 45) level.tt_push++; } } }
// A place some way off that can be walked to, roughly on the level.
goal(o, lo, hi) { for(k = 0; k < 600; k++) { q = wp(); d = distance(q, o); if(d > lo && d < hi && abs(q[2] - o[2]) < 260) return q; if(k % 100 == 99) wait 0.05; } return wp(); }
voices(c)
{
	setCvar("codbots_teamwork", "50"); p = stranger("axis"); p.cb_ashuman = true; p.nav_stuckcount = 0; p.nav_lost = 0; p.f_erry = 0; p.f_errp = 0; p.f_visible = false; p.cb_spawned = getTime(); p maps\mp\gametypes\_codbots_fight::reset(); b = add(4, "axis"); wait 2; for(i = 0; i < 4; i++) b[i].cb_role = "rifleman";
	start = goal(p.origin, 0, 100000); p put(start); w = maps\mp\gametypes\_codbots_team::cellNear(start); for(i = 0; i < 4; i++) { x = b[i] maps\mp\gametypes\_codbots_team::beside(w, start, 150, 700, start); b[i] maps\mp\gametypes\_codbots_nav::stopMoving(); if(isDefined(x)) b[i] put(level.nav_o[x]); } wait 0.5;
	if(c == "w") { still(b, p); return; }
	// follow me
	p speaks("quickcommands", "1"); wait 1; n = order(b, "follow"); g = goal(p.origin, 1200, 2600); wait 1.5; t0 = getTime(); level thread company(b, p); p walkTo(g); p notify("tt_there"); share = (int)(level.tt_near * 100 / (level.tt_n + 0.01)); sec = (getTime() - t0) * 0.001; wait 8; m = near(b, p.origin, 650); c = near(b, p.origin, 55);
	t("follow me", n == 4 && share >= 20 && m >= 3 && c <= 1, n + " of 4 follow; on the way (" + (int)sec + " s) " + share + " percent within 700; then " + m + " within 650, " + c + " too close; in each other's way " + level.tt_push);
	// hold this position
	at = p.origin; p speaks("quickcommands", "7"); wait 1; n = order(b, "hold"); p walkTo(goal(p.origin, 1200, 2400)); wait 8; m = near(b, at, 720); t("hold this position", n == 4 && m >= 3, n + " of 4 told, " + m + " still there when the person is " + (int)distance(at, p.origin) + " away");
	// regroup
	p speaks("quickcommands", "8"); wait 1; n = order(b, "regroup"); for(i = 0; i < 400 && near(b, p.origin, 560) < 4; i++) wait 0.1; m = near(b, p.origin, 560); sec = i * 0.1; t("regroup", n == 4 && m >= 3, n + " of 4 told, " + m + " there after " + sec + " s"); t0 = getTime(); while(order(b, "regroup") > 0 && getTime() - t0 < 47000) wait 0.2; t("free again after regrouping", order(b, "regroup") == 0, order(b, "regroup") + " still regrouping " + (getTime() - t0) * 0.001 + " s later");
	// fall back
	for(i = 0; i < 4; i++) { b[i] maps\mp\gametypes\_codbots_nav::stopMoving(); x = b[i] maps\mp\gametypes\_codbots_team::beside(maps\mp\gametypes\_codbots_team::cellNear(p.origin), p.origin, 100, 500, p.origin); if(isDefined(x)) b[i] put(level.nav_o[x]); } y = roomBehind(p); p setPlayerAngles((0, y, 0)); wait 0.3; f = anglesToForward((0, p.angles[1], 0)); p speaks("quickcommands", "3"); wait 1; n = order(b, "back"); best = 0; for(i = 0; i < 140; i++) { wait 0.1; m = 0; for(k = 0; k < 4; k++) if(vectorDot(b[k].origin - p.origin, f) < -120) m++; if(m > best) best = m; } t("fall back", n >= 3 && best >= 2, n + " told, " + best + " of them well behind the person");
}
still(b, p)
{
	// round the left, round the right, straight in
	for(s = 0; s < 3; s++)
	{
		for(i = 0; i < 4; i++) { if(isDefined(b[i].tm_order)) b[i] maps\mp\gametypes\_codbots_team::release(); b[i] maps\mp\gametypes\_codbots_nav::stopMoving(); }
		q = undefined; for(k = 0; k < 2500 && !isDefined(q); k++) { if(k % 100 == 99) wait 0.05; u = wp(); v = wp(); d = distance(u, v); if(d > 1000 && d < 1900 && clearly(u, v) && abs(u[2] - v[2]) < 120) { q = v; } } if(!isDefined(q)) continue;
		p put(u); p face(q); wait 0.2; for(i = 0; i < 4; i++) { x = b[i] maps\mp\gametypes\_codbots_team::beside(maps\mp\gametypes\_codbots_team::cellNear(u), u, 80, 400, u); if(isDefined(x)) b[i] put(level.nav_o[x]); b[i].tt_side = 0; b[i].tt_there = undefined; }
		k = "5"; name = "attack left flank"; if(s == 1) { k = "6"; name = "attack right flank"; } if(s == 2) { k = "2"; name = "move in"; } at = p maps\mp\gametypes\_codbots_team::lookAt(); f = vectorNormalize(at - p.origin); p speaks("quickcommands", k); wait 1; n = order(b, "go"); there = 0; sided = 0;
		for(i = 0; i < 400 && there < 4; i++) { wait 0.1; there = 0; for(j = 0; j < 4; j++) { v = b[j].origin - p.origin; side = v[0] * f[1] - v[1] * f[0]; if(!isDefined(b[j].tt_there) && abs(side) > abs(b[j].tt_side)) b[j].tt_side = side; if(distance(b[j].origin, at) < 420) b[j].tt_there = true; if(isDefined(b[j].tt_there)) there++; } }
		for(j = 0; j < 4; j++) if((s == 0 && b[j].tt_side < -100) || (s == 1 && b[j].tt_side > 100)) sided++; if(s == 2) t(name, n >= 3 && there >= 3, n + " told, " + there + " there after " + i * 0.1 + " s, " + (int)distance(at, u) + " away"); else t(name, n >= 3 && there >= 3, n + " told, " + there + " there after " + i * 0.1 + " s, " + sided + " by that side, " + (int)distance(at, u) + " away");
	}
	// suppressing fire
	q = undefined; for(k = 0; k < 2500 && !isDefined(q); k++) { if(k % 100 == 99) wait 0.05; u = wp(); v = wp(); d = distance(u, v); if(d > 600 && d < 1200 && clearly(u, v)) q = v; }
	if(isDefined(q)) { p put(u); p face(q); for(i = 0; i < 4; i++) { if(isDefined(b[i].tm_order)) b[i] maps\mp\gametypes\_codbots_team::release(); b[i] maps\mp\gametypes\_codbots_nav::stopMoving(); x = b[i] maps\mp\gametypes\_codbots_team::beside(maps\mp\gametypes\_codbots_team::cellNear(u), u, 80, 300, u); if(isDefined(x)) b[i] put(level.nav_o[x]); b[i].codbot_hold = undefined; } wait 0.4; for(i = 0; i < 4; i++) { b[i] setWeaponSlotClipAmmo("primary", 5); b[i].health = 100; } p speaks("quickcommands", "4"); fired = 0; shot = 0; for(i = 0; i < 60; i++) { wait 0.1; } for(i = 0; i < 4; i++) { c = b[i] getWeaponSlotClipAmmo("primary"); if(c != 5) fired++; if(b[i].health < 100) shot++; } t("suppressing fire", (fired > 0 || level.tm_sent == 0) && shot == 0, level.tm_sent + " of 4 can see the place, " + fired + " fired, " + shot + " hit a friend"); }
	// the person dies: everybody is free again
	p speaks("quickcommands", "1"); wait 1; n = order(b, "follow"); p.awe_invulnerable = undefined; p suicide(); wait 1.5; t("free when the person dies", n > 0 && order(b, "follow") == 0, n + " followed, now " + order(b, "follow"));
}
// The direction with most room behind.
roomBehind(p) { best = 0; y = 0; for(i = 0; i < 8; i++) { n = 0; f = anglesToForward((0, i * 45, 0)); for(k = 0; k < level.nav_cover.size; k++) { d = distance(level.nav_cover[k]["o"], p.origin); if(d > 400 && d < 1300 && vectorDot(vectorNormalize(level.nav_cover[k]["o"] - p.origin), f) < -0.7) n++; } if(n > best) { best = n; y = i * 45; } } return y; }
