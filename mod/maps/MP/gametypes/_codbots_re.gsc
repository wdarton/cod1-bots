// CodBots Retrieval: who steals the object, who carries it, who goes along, who guards it, and where to cut the carrier off.
// Places come from the generated _codbots_re_<map>.gsc files; walking and fighting stay with _codbots_nav and _codbots_fight.
//
// Fairness rule, as in combat: bots use what the game shows or says to every player of their side. Everyone is told when the object is
// picked up, dropped, returned or delivered, and sees on the compass where it lies and where it has to go. While it is being carried, only
// the attackers see where (everyone does with scr_re_showcarrier 1). The defenders then have to work it out as people do: they know where
// and when it was taken, where it has to go, and which ways lead there. How long ago that was says how far the thief can have got.
//
// level.re_phase: "none", "play", "over" (this round is decided). level.re_state[k]: "home", "carried", "dropped", "done"
// Jobs of the attackers: "take" picks it up, "cover" takes a place around it, "carry", "escort" stays with the carrier, "ahead" secures the goal.
// Jobs of the defenders: "in" keeps right beside it, "cover" takes a place around it, "post" watches the way to the goal some way off, "cut" lies in wait for the carrier.
// self.re_what is the object a bot is busy with. Sites: 0, 1, ... are the objects where they start, the goals come after them.
init()
{
	level.re_on = false; level.re_phase = "none"; level.re_site = []; level.re_near = []; level.re_out = []; level.re_view = []; level.re_goal = []; level.re_len = []; level.re_pass = []; level.re_wait = [];
	level.re_n = 0; level.re_switched = false; level.re_shown = false;
	if(getCvar("g_gametype") == "re") level thread run();
}
// The numbers in the map's file refer to its waypoints.
fits(n) { level.re_from0 = n; if(level.nav_o.size == n) return true; logPrint("CODBOTS;re;the places do not belong to this route data, run tools/nav/re.js\n"); level.re_bad = true; return false; }
addSite(n, o) { level.re_site[n] = o; level.re_near[n] = []; level.re_out[n] = []; level.re_view[n] = []; }
addNear(n, o, w) { i = level.re_near[n].size; level.re_near[n][i]["o"] = o; level.re_near[n][i]["w"] = w; }
addAround(n, o, full, low, w, a, x) { i = level.re_out[n].size; level.re_out[n][i]["o"] = o; level.re_out[n][i]["w"] = w; level.re_out[n][i]["full"] = full; level.re_out[n][i]["low"] = low; level.re_out[n][i]["allies"] = a; level.re_out[n][i]["axis"] = x; }
addView(n, p, a, x) { i = level.re_view[n].size; level.re_view[n][i]["p"] = p; level.re_view[n][i]["allies"] = a; level.re_view[n][i]["axis"] = x; }
addGoal(k, n, len) { level.re_goal[k] = n; level.re_len[k] = len; level.re_pass[k] = []; level.re_wait[k] = []; }
addPass(k, o, w, d, share, b) { i = level.re_pass[k].size; level.re_pass[k][i]["o"] = o; level.re_pass[k][i]["w"] = w; level.re_pass[k][i]["d"] = d; level.re_pass[k][i]["share"] = share; level.re_pass[k][i]["before"] = b; }
addWait(k, s, o, full, low, w) { i = level.re_wait[k].size; level.re_wait[k][i]["s"] = s; level.re_wait[k][i]["o"] = o; level.re_wait[k][i]["w"] = w; level.re_wait[k][i]["full"] = full; level.re_wait[k][i]["low"] = low; }

other(team) { if(team == "allies") return "axis"; return "allies"; }
attacks() { return (self.pers["team"] == game["re_attackers"]); }
players() { return getEntArray("player", "classname"); }
note(s) { if(getCvarInt("codbots_navlog") > 0) logPrint("RE;" + s + "\n"); }
timeLeft() { return level.roundlength * 60 - (getTime() - level.starttime) * 0.001; }
// Seconds it takes to get the object from where it is now to its goal.
wayTime(k) { return (level.re_len[k] - level.re_from[k]) / 170; }
clearly(a, b, who) { t = bulletTrace(a, b, false, who); return (t["fraction"] > 0.97); }
// The same for something that is solid itself, as the object is: as far as its near side will do.
upTo(a, b, who) { t = bulletTrace(a, b, false, who); return (t["fraction"] > 0.97 || distance(t["position"], b) < 26); }
ours(p) { return (isDefined(p.codbot) && isDefined(p.cb_ver)); } // a bot that has begun to think
alarmed() { return (isDefined(self.re_alarm) && self.re_alarm > getTime()); }

run()
{
	while(!isDefined(level.nav_ready) || !level.nav_ready) wait 0.05; // never, on a map without route data
	switch(getCvar("mapname"))
	{
		case "mp_bocage": maps\mp\gametypes\_codbots_re_mp_bocage::main(); break;
		case "mp_brecourt": maps\mp\gametypes\_codbots_re_mp_brecourt::main(); break;
		case "mp_carentan": maps\mp\gametypes\_codbots_re_mp_carentan::main(); break;
		case "mp_chateau": maps\mp\gametypes\_codbots_re_mp_chateau::main(); break;
		case "mp_dawnville": maps\mp\gametypes\_codbots_re_mp_dawnville::main(); break;
		case "mp_depot": maps\mp\gametypes\_codbots_re_mp_depot::main(); break;
		case "mp_harbor": maps\mp\gametypes\_codbots_re_mp_harbor::main(); break;
		case "mp_hurtgen": maps\mp\gametypes\_codbots_re_mp_hurtgen::main(); break;
		case "mp_neuville": maps\mp\gametypes\_codbots_re_mp_neuville::main(); break;
		case "mp_pavlov": maps\mp\gametypes\_codbots_re_mp_pavlov::main(); break;
		case "mp_powcamp": maps\mp\gametypes\_codbots_re_mp_powcamp::main(); break;
		case "mp_railyard": maps\mp\gametypes\_codbots_re_mp_railyard::main(); break;
		case "mp_rocket": maps\mp\gametypes\_codbots_re_mp_rocket::main(); break;
		case "mp_ship": maps\mp\gametypes\_codbots_re_mp_ship::main(); break;
		case "mp_stalingrad": maps\mp\gametypes\_codbots_re_mp_stalingrad::main(); break;
		case "mp_tigertown": maps\mp\gametypes\_codbots_re_mp_tigertown::main(); break;
		default: logPrint("CODBOTS;re;no places known for " + getCvar("mapname") + ", bots fight but leave the object alone\n"); return;
	}
	if(isDefined(level.re_bad) || !isDefined(level.retrieval_objective)) return;
	level.re_n = level.re_goal.size; found = 0;
	for(k = 0; k < level.re_n; k++) // which of the game's objects is which of ours
	{
		level.re_state[k] = "done"; level.re_order[k] = 0; level.re_since[k] = getTime(); level.re_from[k] = 0; level.re_go[k] = false; level.re_first[k] = 0; level.re_hot[k] = -100000; level.re_lost[k] = 0; level.re_man[k] = 0; level.re_pos[k] = level.re_site[k]; level.re_dnear[k] = []; level.re_dout[k] = [];
		for(i = 0; i < level.retrieval_objective.size; i++) { e = level.retrieval_objective[i]; if(!isDefined(e) || !isDefined(e.startorigin) || distance(e.startorigin, level.re_site[k]) > 40) continue; level.re_ent[k] = e; level.re_state[k] = "home"; found++; }
	}
	if(found == 0) { logPrint("CODBOTS;re;the objects are not where they were expected\n"); return; }
	level.re_target = randomInt(level.re_n); if(level.re_state[level.re_target] == "done") level.re_target = 0; r = randomInt(100); level.re_style = "gather"; if(r < 30) level.re_style = "rush"; else if(r < 55 && level.re_n > 1) level.re_style = "split"; level.re_sneak = (level.re_style != "rush" && randomInt(100) < 50); // one goes round by another way
	r = randomInt(100); level.re_deep = 0; if(r < 40) level.re_deep = 1; else if(r < 75) level.re_deep = 2; // defenders who go to meet them
	logPrint("CODBOTS;re;" + found + " objects known;attackers " + game["re_attackers"] + " " + level.re_style + " at " + level.re_target + ";" + level.re_deep + " go to meet them;sneak " + level.re_sneak + "\n");
	while(getTime() - level.cb_start < 1500) wait 0.05; // until the bots from the round before are known as such
	level.re_on = true; level.re_given = 0;
	for(;;)
	{
		now = getTime(); was = level.re_phase; level.re_shown = (getCvar("scr_re_showcarrier") != "0"); phase = "play";
		if(game["state"] == "intermission" || level.roundended || !game["matchstarted"]) phase = "over";
		if(phase != was) { level.re_phase = phase; note("phase;" + phase + ";" + (int)timeLeft() + " s left"); level.re_given = 0; }
		if(phase == "play")
		{
			for(k = 0; k < level.re_n; k++) look(k, now);
			if(now - level.re_given >= 1000) { level.re_given = now; losses(now); plan(now); giveJobs(game["re_attackers"], now); giveJobs(game["re_defenders"], now); }
		}
		wait 0.25;
	}
}
// What has become of object k? If that has changed, the whole server is told so, everyone's compass shows it, and the jobs are given out anew.
look(k, now)
{
	e = undefined; if(level.re_state[k] != "done") e = level.re_ent[k]; by = undefined; was = level.re_state[k]; is = "done";
	if(isDefined(e))
	{
		by = holder(e); if(isDefined(by)) is = "carried"; else if(distance(e.origin, e.startorigin) < 4) is = "home"; else is = "dropped";
	}
	if(is == "dropped" && was == "dropped" && distance(e.origin, level.re_pos[k]) > 6) { level.re_pos[k] = e.origin; level thread around(k); } // it was still falling
	if(is == "carried") inGoal(k, e, by, now); level.re_by[k] = by; if(is == was) return; level.re_given = 0;
	level.re_state[k] = is; level.re_since[k] = now; level.re_order[k]++; level.re_man[k] = 0;
	if(is == "carried") { level.re_from[k] = along(k, level.re_pos[k]); level.re_hot[k] = now; note("carried;" + k + ";" + by getEntityNumber() + ";" + by.origin + ";" + (int)level.re_from[k] + " of " + level.re_len[k] + ";" + (int)timeLeft() + " s left"); return; }
	if(isDefined(e)) level.re_pos[k] = e.origin; level.re_from[k] = along(k, level.re_pos[k]);
	if(is == "dropped") { level.re_go[k] = true; level.re_dnear[k] = []; level.re_dout[k] = []; level thread around(k); } if(is == "home") { level.re_go[k] = false; level.re_first[k] = 0; }
	if(is == "done" && level.re_target == k) for(j = 0; j < level.re_n; j++) if(level.re_state[j] != "done") level.re_target = j;
	note(is + ";" + k + ";" + level.re_pos[k] + ";" + (int)level.re_from[k] + " of " + level.re_len[k] + ";" + (int)timeLeft() + " s left");
}
// The game's own trigger notices one player at a time. If somebody else stands in the goal as well, it may take only them for the one who is there,
// and the object is not delivered for as long as they stay. The one in the highest slot counts, so it hits whoever hosts the match first of all. Bots
// keep out of the goal, and for anyone who has been in there with the object for a second this says so once more.
inGoal(k, e, by, now)
{
	if(!isDefined(e.goal) || !(by isTouching(e.goal))) { by.re_in = undefined; return; }
	if(!isDefined(by.re_in)) by.re_in = now; else if(now - by.re_in > 900) { note("in the goal;" + k + ";" + by getEntityNumber()); level thread insist(e.goal, by, false); level thread insist(e.goal, by, true); }
}
// Whenever the wrong one is there, the game's script looks away for 50 ms, looks again for a moment, and finds the wrong one again. To be heard in
// that moment one has to have waited just as long as it has: of two waits that end together, the one that began last ends first. At 40 updates a
// second there are two possible moments, 25 ms apart, so two of these run.
insist(goal, by, late)
{
	if(late) wait 0.025;
	for(i = 0; i < 5; i++) { wait 0.05; if(!isDefined(goal) || !isDefined(by) || !isPlayer(by) || !(by isTouching(goal))) return; goal notify("trigger", by); }
}
holder(e)
{
	p = players(); n = e.objnum; if(!isDefined(n)) return undefined;
	for(i = 0; i < p.size; i++) if(isDefined(p[i].objs_held) && p[i].objs_held > 0 && p[i].sessionstate == "playing" && isDefined(p[i].hasobj[n])) return p[i];
	return undefined;
}
// How far along the way to the goal is this, roughly?
along(k, o)
{
	best = 0; bd = distance(o, level.re_site[k]); l = level.re_pass[k];
	for(i = 0; i < l.size; i++) { d = distance(o, l[i]["o"]); if(d < bd) { bd = d; best = l[i]["d"]; } }
	if(distance(o, level.re_site[level.re_goal[k]]) < bd) best = level.re_len[k] - 100;
	return best;
}
// It lies somewhere on the ground: where to stand to pick it up, and places around from where it can be watched.
around(k)
{
	level notify("re_around" + k); level endon("re_around" + k); o = level.re_pos[k]; near = [];
	w = maps\mp\gametypes\_codbots_nav::nearest(o, true, undefined);
	if(isDefined(w)) for(a = 0; a < 360 && near.size < 5; a = a + 45)
	{
		f = anglesToForward((0, a + 20, 0)); q = o + (f[0] * 36, f[1] * 36, 0); t = bulletTrace(q + (0,0,40), q + (0,0,-40), false, undefined); if(t["fraction"] == 1 || t["fraction"] < 0.2) continue; q = t["position"];
		if(!upTo(q + (0,0,58), o + (0,0,6), undefined) || !maps\mp\gametypes\_codbots_nav::open(level.nav_o[w], q)) continue; i = near.size; near[i]["o"] = q; near[i]["w"] = w;
	}
	level.re_dnear[k] = near; out = []; taken = 0; wait 0.05;
	for(i = 0; i < level.nav_cover.size && out.size < 20; i++)
	{
		if(i % 60 == 59) wait 0.05; c = level.nav_cover[(i * 7 + 3) % level.nav_cover.size]; d = distance(c["o"], o); if(d < 130 || d > 800 || (c["full"] == 0 && c["low"] == 0) || !upTo(c["o"] + (0,0,58), o + (0,0,24), undefined)) continue;
		free = true; for(j = 0; j < out.size && free; j++) if(distance(out[j]["o"], c["o"]) < 90) free = false; if(!free) continue;
		j = out.size; out[j]["o"] = c["o"]; out[j]["w"] = c["w"]; out[j]["full"] = c["full"]; out[j]["low"] = c["low"]; out[j]["allies"] = 0; out[j]["axis"] = 0;
	}
	level.re_dout[k] = out; note("lies;" + k + ";" + o + ";" + near.size + " places to pick it up from;" + out.size + " around");
}
nearList(k) { if(level.re_state[k] == "dropped") return level.re_dnear[k]; return level.re_near[k]; }
outList(k) { if(level.re_state[k] == "dropped") return level.re_dout[k]; return level.re_out[k]; }
// Who has died, and where, is known to everyone.
losses(now)
{
	p = players();
	for(i = 0; i < p.size; i++)
	{
		if(!isDefined(p[i].re_what) || p[i].sessionstate == "playing" || isDefined(p[i].re_dead)) continue; p[i].re_dead = true; k = p[i].re_what;
		if(p[i].pers["team"] == game["re_attackers"]) level.re_lost[k]++; else if(isDefined(p[i].re_at) && distance(p[i].re_at, level.re_pos[k]) < 1300) level.re_hot[k] = now;
	}
	for(i = 0; i < p.size; i++) if(p[i].sessionstate == "playing") p[i].re_at = p[i].origin;
}

// ---- the attackers' plan ----
// Which object that can be picked up is this close? -1 if none.
objectAt(o, reach) { best = -1; for(k = 0; k < level.re_n; k++) { if(level.re_state[k] != "home" && level.re_state[k] != "dropped") continue; d = distance(o, level.re_pos[k]); if(d < reach) { reach = d; best = k; } } return best; }
plan(now)
{
	team = game["re_attackers"]; p = players(); left = timeLeft(); alive = 0; bots = 0; foes = 0; for(k = 0; k < level.re_n; k++) { group[k] = 0; near[k] = 0; man[k] = 0; }
	for(i = 0; i < p.size; i++)
	{
		if(p[i].sessionstate != "playing") continue; if(p[i].pers["team"] != team) { foes++; continue; } alive++; at = objectAt(p[i].origin, 1000);
		if(!isDefined(p[i].codbot)) { if(at >= 0) { man[at]++; near[at]++; group[at]++; } continue; }
		if(!ours(p[i]) || isDefined(p[i].tm_order)) continue; bots++; if(!isDefined(p[i].re_what)) continue; k = p[i].re_what; group[k]++; if(distance(p[i].origin, level.re_pos[k]) < 1750) near[k]++;
	}
	if(bots == 0) return;
	// People on our side have gone for another object: better all together. And after two men lost at one of them some try the other.
	s = level.re_target; o = -1; for(k = 0; k < level.re_n; k++) if(k != s && level.re_state[k] == "home") o = k;
	if(!level.re_switched && o >= 0 && level.re_state[s] == "home")
	{
		if(man[o] > 0 && man[s] == 0 && near[s] == 0) switchTo(o, "people went there"); else if(level.re_lost[s] >= 2 && alive <= level.re_lost[s] + 1 && left > wayTime(o) + 90 && randomInt(100) < 8) switchTo(o, "too many lost");
	}
	for(k = 0; k < level.re_n; k++) // most of them close enough? Then all go in together.
	{
		if(level.re_state[k] != "home" || level.re_go[k] || group[k] == 0) continue; if(near[k] > 0 && level.re_first[k] == 0) level.re_first[k] = now; late = (left < wayTime(k) + 60);
		if(level.re_style == "rush" || late || alive > foes || (near[k] > 0 && (near[k] * 10 >= group[k] * 6 || now - level.re_first[k] > 9000))) { if(near[k] > 0 || late) { level.re_go[k] = true; note("go;" + k + ";" + near[k] + " of " + group[k] + " there;" + (int)left + " s left"); } }
	}
}
switchTo(k, why) { level.re_switched = true; level.re_target = k; level.re_go[k] = false; level.re_first[k] = 0; p = players(); for(i = 0; i < p.size; i++) if(isDefined(p[i].codbot) && p[i].pers["team"] == game["re_attackers"] && !isDefined(p[i].re_work)) { p[i].re_what = undefined; p[i].re_job = undefined; } note("switch;" + k + ";" + why); }
// One of us who is not a bot stands right by it: theirs to take, unless they do not want it.
personAt(k, now)
{
	p = players(); here = false; for(i = 0; i < p.size; i++) if(!isDefined(p[i].codbot) && p[i].sessionstate == "playing" && p[i].pers["team"] == game["re_attackers"] && distance(p[i].origin, level.re_pos[k]) < 260) here = true;
	if(!here) { level.re_man[k] = 0; return false; } if(level.re_man[k] == 0) level.re_man[k] = now;
	return (now - level.re_man[k] < 10000);
}

// ---- who does what ----
giveJobs(team, now)
{
	p = players(); b = []; attack = (team == game["re_attackers"]); for(k = 0; k < level.re_n; k++) man[k] = 0;
	for(i = 0; i < p.size; i++)
	{
		if(p[i].sessionstate != "playing" || p[i].pers["team"] != team) continue;
		if(!isDefined(p[i].codbot)) { k = objectAt(p[i].origin, 900); if(k >= 0) man[k]++; continue; }
		if(!ours(p[i]) || isDefined(p[i].cb_perch) || isDefined(p[i].tm_order)) continue; b[b.size] = p[i];
	}
	if(b.size == 0) return;
	if(attack) share(b); else guard(b, man, now);
	for(k = 0; k < level.re_n; k++)
	{
		if(level.re_state[k] == "done") continue; list = []; for(i = 0; i < b.size; i++) if(b[i].re_what == k) list[list.size] = b[i]; if(list.size == 0) continue;
		if(level.re_state[k] == "carried")
		{
			if(!attack) { for(i = 0; i < list.size; i++) list[i].re_job = "cut"; continue; }
			c = level.re_by[k]; rest = []; for(i = 0; i < list.size; i++) if(isDefined(c) && list[i] == c) list[i].re_job = "carry"; else rest[rest.size] = list[i];
			if(isDefined(c)) assign(rest, "escort", (int)((rest.size + 1) / 2), c.origin, "ahead"); continue;
		}
		if(attack) { want = 0; if(level.re_go[k] && !personAt(k, now)) { want = 1; if(list.size >= 4) want = 2; } else if(level.re_state[k] == "home" && level.re_sneak && list.size >= 4 && !level.re_go[k]) want = 1; assign(list, "take", want, level.re_pos[k], "cover"); }
		else { want = 0; if(list.size >= 3) want = 1; if(level.re_state[k] == "dropped") want = (int)((list.size + 1) / 2); assign(list, "in", want, level.re_pos[k], "cover"); if(level.re_state[k] == "home" && level.re_pass[k].size > 1) posts(k, list); }
	}
}
// Of four or more, one or two go some way towards where the others come from. Not the ones who have just been called back.
posts(k, list)
{
	want = level.re_deep; if(list.size < 4 || getTime() - level.re_hot[k] < 15000) want = 0; if(want > list.size - 3) want = list.size - 3;
	for(i = 0; i < list.size && want > 0; i++) if(list[i].re_job == "cover" && isDefined(list[i].re_posted)) { list[i].re_job = "post"; want--; }
	for(i = 0; i < list.size && want > 0; i++) if(list[i].re_job == "cover" && list[i].cb_role != "sniper") { list[i].re_job = "post"; list[i].re_posted = true; want--; }
}
// Attackers: most go together, or half of them for the other object. Once one has been stolen two go along with it, and the rest see to the other.
share(b)
{
	for(k = 0; k < level.re_n; k++) have[k] = 0; free = []; s = level.re_target; o = -1;
	for(k = 0; k < level.re_n; k++) if(k != s && level.re_state[k] != "done") o = k;
	for(i = 0; i < b.size; i++)
	{
		c = undefined; for(k = 0; k < level.re_n; k++) if(level.re_state[k] == "carried" && isDefined(level.re_by[k]) && level.re_by[k] == b[i]) b[i].re_what = k; // whoever has it is busy with it
		if(isDefined(b[i].re_what) && level.re_state[b[i].re_what] != "done") { k = b[i].re_what; have[k]++; } else free[free.size] = b[i];
	}
	for(k = 0; k < level.re_n && o >= 0; k++)
	{
		j = s; if(k == s) j = o; if(level.re_state[k] != "carried" || level.re_state[j] == "carried") continue;
		for(i = 0; i < b.size && have[k] > 3; i++) if(isDefined(b[i].re_what) && b[i].re_what == k && b[i] != level.re_by[k] && (!isDefined(b[i].re_job) || b[i].re_job != "escort")) { b[i].re_what = j; b[i].re_job = undefined; have[k]--; have[j]++; }
	}
	if(free.size == 0) return;
	want = 0; if(o >= 0 && b.size >= 4 && level.re_style == "split" && !level.re_switched) want = (int)(b.size / 2);
	for(i = 0; i < free.size; i++) { free[i].re_job = undefined; if(o >= 0 && have[o] < want) { free[i].re_what = o; have[o]++; } else { free[i].re_what = s; have[s]++; } }
}
// Defenders: half and half, people included. When there is a fight at one object, or it is gone, all but one see to that, and come back later.
guard(b, man, now)
{
	live = 0; for(k = 0; k < level.re_n; k++) { have[k] = man[k]; if(level.re_state[k] != "done") { live++; one = k; } } if(live == 0) return;
	for(i = 0; i < b.size; i++)
	{
		if(isDefined(b[i].re_what) && level.re_state[b[i].re_what] == "done") { b[i].re_what = undefined; b[i].re_job = undefined; }
		if(isDefined(b[i].re_what)) { k = b[i].re_what; have[k]++; if((b[i].f_visible || now - b[i].f_hurttime < 1500) && distance(b[i].origin, level.re_pos[k]) < 1400) level.re_hot[k] = now; } // they call out
	}
	for(i = 0; i < b.size; i++)
	{
		if(isDefined(b[i].re_what)) continue; best = one; for(k = 0; k < level.re_n; k++) if(level.re_state[k] != "done" && (have[k] < have[best] || (have[k] == have[best] && randomInt(2) == 0))) best = k; b[i].re_what = best; have[best]++;
	}
	if(live < 2) return;
	total = have[0] + have[1]; for(k = 0; k < 2; k++) urgent[k] = (now - level.re_hot[k] < 15000 || level.re_state[k] != "home");
	hot = -1; if(urgent[0] != urgent[1]) { hot = 0; if(urgent[1]) hot = 1; }
	for(k = 0; k < 2; k++) // k: where to send someone
	{
		most = (int)((total + 1) / 2); if(hot == k) { most = total - 1; if(total == 1 || have[1 - k] == 0) most = total; } else if(hot >= 0) continue;
		if(have[k] >= most || (hot < 0 && have[1 - k] - have[k] < 2)) continue;
		best = undefined; bd = 1000000;
		for(i = 0; i < b.size; i++) { if(b[i].re_what == k || b[i].f_visible || (isDefined(b[i].re_sent) && now - b[i].re_sent < 12000)) continue; d = distance(b[i].origin, level.re_pos[k]); if(b[i].cb_role == "sniper") d = d + 800; if(d < bd) { bd = d; best = b[i]; } }
		if(isDefined(best)) { best.re_what = k; best.re_job = undefined; best.re_sent = now; have[k]++; have[1 - k]--; note("rotate;" + best getEntityNumber() + ";to " + k + ";hot " + hot); }
	}
}
// The ones closest to pos get the job, the others the rest. Whoever has it keeps it.
assign(list, job, want, pos, rest)
{
	in = 0; if(want > list.size) want = list.size;
	for(i = 0; i < list.size; i++) if(isDefined(list[i].re_job) && list[i].re_job == job) { if(in < want && !isDefined(list[i].re_unfit)) in++; else list[i].re_job = rest; }
	while(in < want)
	{
		best = undefined; bd = 1000000;
		for(i = 0; i < list.size; i++)
		{
			if(isDefined(list[i].re_job) && list[i].re_job == job) continue;
			d = distance(list[i].origin, pos); if(list[i].cb_role == "sniper") d = d + 2000; if(list[i].cb_role == "assault") d = d - 150; if(isDefined(list[i].re_unfit)) d = d + 4000;
			if(d < bd) { bd = d; best = list[i]; }
		}
		if(!isDefined(best)) break; best.re_job = job; best.re_unfit = undefined; in++;
	}
	for(i = 0; i < list.size; i++) if(!isDefined(list[i].re_job) || list[i].re_job != job) list[i].re_job = rest;
}

// ---- called by the think loop ----
newLife() { self.re_job = undefined; self.re_what = undefined; self.re_dest = undefined; self.re_rest = undefined; self.re_seen = undefined; self.re_react = undefined; self.re_wait = undefined; self.re_work = undefined; self.re_alarm = undefined; self.re_unfit = undefined; self.re_sent = undefined; self.re_tries = 0; self.re_dead = undefined; self.re_ambush = undefined; self.re_stay = 0; self.re_turn = 0; self.re_posted = undefined; self.re_grab = 0; self.re_not = undefined; self.re_ring = 1250 + randomInt(400); self.re_gathered = undefined; }
code()
{
	j = 0; job = self.re_job; if(job == "take") j = 1; if(job == "in") j = 2; if(job == "carry") j = 3; if(job == "escort") j = 4; if(job == "ahead") j = 5; if(job == "cut") j = 6; if(job == "post") j = 7;
	c = level.re_order[self.re_what] * 100 + self.re_what * 10 + j; if(self alarmed()) c = c + 0.5; if(self attacks() && level.re_go[self.re_what]) c = c + 100000; return c;
}
// The attackers do not trickle in one by one. They stop on their way, out of sight of the object, until enough of them are there.
gathers(k) { return (self attacks() && (self.re_job == "cover" || self.re_job == "take") && level.re_state[k] == "home" && !level.re_go[k] && distance(self.origin, level.re_pos[k]) > 1100); }
gather(k)
{
	self drop(); self.re_lowspot = false; o = level.re_pos[k];
	if(distance(self.origin, o) > self.re_ring + 60)
	{
		l = level.re_near[k]; q = l[randomInt(l.size)]; self.re_dest = q["o"]; if(self.re_job == "take") self.nav_wantflank = true; self maps\mp\gametypes\_codbots_nav::moveToPlace(q["o"], q["w"]); return true;
	}
	if(!isDefined(self.re_gathered)) // something to hide behind, right here?
	{
		self.re_gathered = true; best = undefined; bd = 330;
		for(i = 0; i < level.nav_cover.size; i++) { c = level.nav_cover[i]; d = distance(self.origin, c["o"]); if(d > bd || (c["full"] == 0 && c["low"] == 0) || distance(c["o"], o) < 1150 || self claimed(c["o"])) continue; bd = d; best = c; }
		if(isDefined(best)) { self go(best); self maps\mp\gametypes\_codbots_nav::moveToPlace(best["o"], best["w"]); return true; }
	}
	self.re_dest = self.origin; self.nav_state = "arrived"; return true;
}
// Something has changed: finish the thought, then drop the old errand. Called every frame while nothing else is going on.
check()
{
	if(level.re_phase != "play" || !isDefined(self.re_job)) { if(isDefined(self.re_dest)) { self.re_dest = undefined; self.re_rest = undefined; if(self.nav_state == "moving") self maps\mp\gametypes\_codbots_nav::stopMoving(); } return; }
	task = self code();
	if(isDefined(self.re_seen) && self.re_seen == task)
	{
		if(self.nav_state == "moving" && !isDefined(self.re_gathered) && isDefined(self.re_dest) && self gathers(self.re_what) && distance(self.origin, level.re_pos[self.re_what]) < self.re_ring) { self maps\mp\gametypes\_codbots_nav::stopMoving(); self drop(); return; }
		if(self.re_job == "escort" && self.nav_state == "moving" && getTime() > self.re_turn) // too far ahead of the carrier, or they have been held up?
		{
			self.re_turn = getTime() + 300; c = level.re_by[self.re_what]; if(!isDefined(c)) return; d = distance(self.origin, c.origin); back = (isDefined(self.nav_goal) && distance(self.nav_goal, c.origin) < 300); // on the way back to them
			held = (d > 600 && isDefined(c.cb_speed) && c.cb_speed < 20); if(!back && (held || self tooFar(c, self.re_what))) { self maps\mp\gametypes\_codbots_nav::stopMoving(); self drop(); }
		}
		return;
	}
	now = getTime(); if(!isDefined(self.re_react)) { self.re_react = now + 200 + randomInt(700); if(!isDefined(self.re_seen)) self.re_react = now + randomInt(900); if(self.re_job == "carry") self.re_react = now; return; }
	if(now < self.re_react) return;
	if(isDefined(self.re_taste) && self.re_job != "escort") { self.nav_taste = self.re_taste; self.re_taste = undefined; } // back to the streets this one likes
	self.re_react = undefined; if(isDefined(self.re_seen) && (int)(self.re_seen / 10) % 10 != (int)(task / 10) % 10) self.re_gathered = undefined; self.re_seen = task; self.re_ambush = undefined; self.re_tries = 0;
	self drop(); if(self.nav_state == "moving" || self.nav_state == "planning" || self.nav_state == "arrived") self maps\mp\gametypes\_codbots_nav::stopMoving();
}
drop() { self.re_dest = undefined; self.re_rest = undefined; self.codbot_pause = undefined; self.codbot_paused = undefined; self.codbot_yaw = undefined; }
place()
{
	if(level.re_phase != "play") { self.re_rest = undefined; return false; }
	if(!isDefined(self.re_job) || !isDefined(self.re_seen)) return true; // the job comes within a second
	now = getTime(); k = self.re_what;
	if(self.nav_state == "failed")
	{
		self.re_dest = undefined; if(!isDefined(self.re_wait)) { self.re_wait = now + 300 + randomInt(400); self.re_tries++; if(self.re_tries >= 3) { self.re_unfit = true; self.re_tries = 0; } return true; }
		if(now < self.re_wait) return true; self.re_wait = undefined; self.nav_state = "idle";
	}
	if(isDefined(self.re_dest) && (self.nav_state == "idle" || (!isDefined(self.re_rest) && distance(self.origin, self.re_dest) > 70))) self.re_dest = undefined; // a fight came in between: choose again from here
	if(self.re_job == "take" && (self inReach(k) || (isDefined(self.re_dest) && self.nav_state == "arrived" && self byIt(k)))) { self take(k); return true; } // where it cannot be seen for sure, trying will tell
	if(self.re_job == "carry") { if(isDefined(self.re_dest)) self.re_tries++; return self choose(now); } // in the goal the object would be gone by now: try another place in it
	if(isDefined(self.re_dest))
	{
		if(!isDefined(self.re_rest)) // just got here
		{
			self.re_rest = now + 6000 + randomInt(9000); if(self.cb_role == "sniper") self.re_rest = now + 14000 + randomInt(12000); self.re_look = 0; if(self.re_stay > now) self.re_rest = self.re_stay; if(self.re_job == "escort") self.re_rest = now + 400 + randomInt(500);
			self.nav_crouch = (randomInt(100) < 45 || self.cb_role == "sniper"); if(!self.re_lowspot && self.cb_role != "sniper") self.nav_crouch = (randomInt(100) < 25); if(self.re_job == "escort") self.nav_crouch = false;
		}
		self watch(now); if(now < self.re_rest) return true;
		self.re_dest = undefined; self.re_rest = undefined;
	}
	return self choose(now);
}
choose(now)
{
	k = self.re_what; job = self.re_job; self.re_stay = 0;
	if(job == "escort") return self escort(k);
	if(job == "cut") return self cutOff(k, now);
	if(job == "post" && self post(k)) return true;
	if(self gathers(k)) return self gather(k);
	site = k; if(job == "carry") { site = level.re_goal[k]; list = level.re_near[site]; } else if(job == "ahead") { site = level.re_goal[k]; list = level.re_out[site]; } else if(job == "take" || job == "in" || (self alarmed() && self.cb_role != "sniper")) list = nearList(k); else list = outList(k);
	if(list.size == 0 && job != "carry" && job != "ahead") { if(distance(self.origin, level.re_pos[k]) > 200 || job == "take") { self drop(); self.re_dest = level.re_pos[k]; self.re_lowspot = false; self maps\mp\gametypes\_codbots_nav::moveTo(level.re_pos[k]); return true; } }
	best = undefined; bs = 1000000; mine = self.pers["team"]; out = (job == "ahead" || (job == "cover" && !(self alarmed() && self.cb_role != "sniper"))); lies = (level.re_state[k] != "home");
	for(i = 0; i < list.size; i++)
	{
		o = list[i]["o"]; if(job != "carry" && self claimed(o)) continue; d = distance(self.origin, o); if(d < 40 && job != "take") continue; if(job == "take" && isDefined(self.re_not) && distance(o, self.re_not) < 20) continue; // did not work from here
		s = randomInt(500);
		if(!out) { s = s * 0.4 + d * 0.5; if(job == "take") s = s * 0.5; }
		else
		{
			if(self.cb_role == "sniper") s = s - distance(o, level.re_site[site]); else s = s + d * 0.35;
			if(!lies && self attacks()) { if(list[i][mine] > 80) s = s + 300 + list[i][mine]; } // on our side of it
			else if(!lies && list[i][other(mine)] < -900) s = s + 400; // not too far forward
		}
		if(s < bs) { bs = s; best = list[i]; }
	}
	if(!isDefined(best)) { if(job == "take") self.re_unfit = true; self drop(); self.re_dest = self.origin; self.re_lowspot = false; self.nav_state = "arrived"; return true; } // all taken: stay for a while
	self go(best); if(job == "take" && !level.re_go[k] && distance(self.origin, best["o"]) > 900) self.nav_wantflank = true; self maps\mp\gametypes\_codbots_nav::moveToPlace(best["o"], best["w"]); return true;
}
go(spot) { self drop(); self.re_dest = spot["o"]; self.re_lowspot = false; if(isDefined(spot["low"]) && spot["low"] > spot["full"]) self.re_lowspot = true; }
claimed(o)
{
	p = players();
	for(i = 0; i < p.size; i++)
	{
		if(p[i] == self || p[i].sessionstate != "playing" || p[i].pers["team"] != self.pers["team"]) continue;
		if(distance(p[i].origin, o) < 34 || (isDefined(p[i].re_dest) && distance(p[i].re_dest, o) < 20)) return true;
	}
	return false;
}

// Out on the way, up to some 2,000 units from the object.
post(k)
{
	w = level.re_wait[k]; best = undefined; bs = 1000000;
	for(i = 0; i < w.size; i++) { d = level.re_pass[k][w[i]["s"]]["d"]; if(d < 350 || d > 2100 || self claimed(w[i]["o"])) continue; s = randomInt(1000); if(distance(self.origin, w[i]["o"]) < 40) s = s + 2000; if(s < bs) { bs = s; best = w[i]; } }
	if(!isDefined(best)) return false; self go(best); self.re_ambush = best["s"]; self maps\mp\gametypes\_codbots_nav::moveToPlace(best["o"], best["w"]); return true;
}

// ---- picking it up ----
byIt(k) { return ((level.re_state[k] == "home" || level.re_state[k] == "dropped") && self isOnGround() && distance(self maps\mp\gametypes\_codbots_fight::eye(), level.re_pos[k]) < 100); }
inReach(k) { return (self byIt(k) && upTo(self maps\mp\gametypes\_codbots_fight::eye(), level.re_pos[k] + (0,0,6), self)); }
// Look at it and press the key, as a player would.
take(k)
{
	self.re_work = true; begun = getTime(); why = "nothing happened"; pressed = 0; note("take;" + self getEntityNumber() + ";" + distance(self.origin, level.re_pos[k]) + " away");
	for(f = 0; getTime() - begun < 2500; f++)
	{
		e = self maps\mp\gametypes\_codbots_fight::eye(); a = vectorToAngles(level.re_pos[k] + (0,0,4) - e); y = maps\mp\gametypes\_codbots_nav::wrap(a[1] - self.angles[1]); self maps\mp\gametypes\_codbots_nav::look(a[1], maps\mp\gametypes\_codbots_nav::wrap(a[0]), 22);
		bits = 0; if(y < 12 && y > -12 && f % 6 < 2) { bits = 64; pressed++; } self maps\mp\gametypes\_codbots::setInput(bits); wait 0.05;
		if(self.sessionstate != "playing") { why = "killed"; break; } if(level.roundended || level.re_phase != "play") { why = "over"; break; }
		h = undefined; if(isDefined(level.re_ent[k])) h = holder(level.re_ent[k]); if(isDefined(h)) { why = "done"; if(h != self) why = "someone else has it"; look(k, getTime()); break; }
		if(f % 2 == 0) self maps\mp\gametypes\_codbots_fight::perceive(); if(self.f_visible && getTime() >= self.f_since && getTime() - begun > 700) { why = "disturbed"; break; } // it takes half a second, so finish that first
	}
	self maps\mp\gametypes\_codbots::setInput(0); self.re_work = undefined; self.re_rest = undefined; self.re_dest = undefined; if(why == "nothing happened") { self.re_not = self.origin; self.re_tries++; if(self.re_tries >= 3) { self.re_unfit = true; self.re_tries = 0; } }
	note("take " + why + ";" + self getEntityNumber() + ";" + (getTime() - begun) + " ms;" + self getCurrentWeapon());
}

// It is within reach, and whoever is in view is some way off and not hitting: get it first, that takes half a second. True if it was tried.
grabs(d)
{
	if(level.re_phase != "play" || !isDefined(self.re_job) || self.re_job != "take" || d < 300 || getTime() - self.f_hurttime < 1000 || getTime() < self.re_grab || !(self inReach(self.re_what))) return false;
	self.re_grab = getTime() + 3000; if(self.nav_state == "moving") self maps\mp\gametypes\_codbots_nav::stopMoving(); self take(self.re_what); return true;
}

// ---- on the way ----
// Along with the carrier, by the same way, as far as the goal. Whoever gets too far ahead waits a moment, see check().
escort(k)
{
	c = level.re_by[k]; if(!isDefined(c)) return true; self drop(); self.re_lowspot = false; d = distance(self.origin, c.origin); q = self beforeGoal(k);
	if(!(self tooFar(c, k)))
	{
		if(isDefined(c.codbot) && c.nav_state == "moving") { if(!isDefined(self.re_taste)) self.re_taste = self.nav_taste; self.nav_taste = c.nav_taste; self.re_dest = q["o"]; self maps\mp\gametypes\_codbots_nav::moveToPlace(q["o"], q["w"]); return true; }
		if(!isDefined(c.codbot) && isDefined(c.cb_speed) && c.cb_speed > 60) { self.re_dest = q["o"]; self maps\mp\gametypes\_codbots_nav::moveToPlace(q["o"], q["w"]); return true; }
	}
	else if(isDefined(c.cb_speed) && c.cb_speed > 60) { self.re_dest = self.origin; self.nav_state = "arrived"; return true; } // they are coming
	if(d > 260) { self.re_dest = c.origin; self maps\mp\gametypes\_codbots_nav::moveTo(c.origin); return true; } // held up: back to them
	self.re_dest = self.origin; self.nav_state = "arrived"; return true;
}
// A place close to the goal, but not in it: that is for the carrier alone, see inGoal().
beforeGoal(k)
{
	g = level.re_goal[k]; l = level.re_out[g]; best = l[0]; bs = 1000000; for(i = 0; i < l.size; i++) { s = distance(l[i]["o"], level.re_site[g]); if(self claimed(l[i]["o"])) s = s + 2000; if(s < bs) { bs = s; best = l[i]; } }
	return best;
}
// Well ahead of the carrier?
tooFar(c, k)
{
	if(distance(self.origin, c.origin) < 380) return false;
	if(isDefined(c.codbot) && c.nav_state == "moving" && isDefined(c.nav_path) && isDefined(self.nav_path) && self.nav_i < self.nav_path.size) { w = self.nav_path[self.nav_i]; for(i = c.nav_i + 1; i < c.nav_path.size; i++) if(c.nav_path[i] == w) return true; }
	g = level.re_site[level.re_goal[k]]; return (distance(self.origin, g) < distance(c.origin, g) - 300);
}
// It is gone. The defenders know where from, since when, and where to: be somewhere on the way before the thief can be, or at the goal.
cutOff(k, now)
{
	if(level.re_shown && isDefined(level.re_by[k])) // everyone's compass shows the carrier: straight there
	{
		c = level.re_by[k]; if(distance(self.origin, c.origin) > 200) { self drop(); self.re_lowspot = false; self.re_dest = c.origin; self maps\mp\gametypes\_codbots_nav::moveTo(c.origin); return true; }
	}
	g = level.re_goal[k]; far = level.re_from[k] + (now - level.re_since[k]) * 0.19; l = level.re_pass[k]; can = [];
	for(s = 0; s < l.size && can.size < 3; s++) { if(l[s]["d"] < far + 150 || distance(self.origin, l[s]["o"]) * 1.35 > l[s]["d"] - far - 150) continue; can[can.size] = s; }
	home = distance(self.origin, level.re_site[g]) * 1.35; first = (home < level.re_len[k] - far); // at the goal before them?
	if(can.size > 0 && !(first && randomInt(100) < 30))
	{
		for(t = 0; t < 4; t++)
		{
			s = can[randomInt(can.size)]; if(waiting(k, s) >= 2) continue; best = undefined; bs = 1000000; w = level.re_wait[k];
			for(i = 0; i < w.size; i++) { if(w[i]["s"] != s || self claimed(w[i]["o"])) continue; d = distance(self.origin, w[i]["o"]) + randomInt(200); if(d < bs) { bs = d; best = w[i]; } }
			if(!isDefined(best)) continue;
			self go(best); self.re_ambush = s; self.re_stay = now + (int)((l[s]["d"] - far) / 0.19) + 6000 + randomInt(3000); note("cut off;" + self getEntityNumber() + ";at " + s + ";" + (int)far + " of " + (int)l[s]["d"]); self maps\mp\gametypes\_codbots_nav::moveToPlace(best["o"], best["w"]); return true;
		}
	}
	self.re_ambush = undefined;
	if(far > level.re_len[k] + 1500 && l.size > 0 && randomInt(100) < 40) // they should have been here long ago: some go and look
	{
		s = l[randomInt(l.size)]; if(distance(self.origin, s["o"]) > 300) { self drop(); self.re_lowspot = false; self.re_dest = s["o"]; self.re_stay = now + 15000 + randomInt(4000); self maps\mp\gametypes\_codbots_nav::moveToWaypoint(s["w"]); return true; }
	}
	best = undefined; bs = 1000000; w = level.re_out[g];
	for(i = 0; i < w.size; i++) { if(self claimed(w[i]["o"])) continue; d = distance(self.origin, w[i]["o"]); if(d < 40) continue; s = d * 0.5 + randomInt(400); if(self.cb_role == "sniper") s = randomInt(400) - distance(w[i]["o"], level.re_site[g]); if(s < bs) { bs = s; best = w[i]; } }
	if(!isDefined(best)) { self drop(); self.re_dest = self.origin; self.re_lowspot = false; self.nav_state = "arrived"; return true; }
	self go(best); self maps\mp\gametypes\_codbots_nav::moveToPlace(best["o"], best["w"]); return true;
}
waiting(k, s) { n = 0; p = players(); for(i = 0; i < p.size; i++) if(p[i] != self && isDefined(p[i].re_ambush) && p[i].sessionstate == "playing" && p[i].re_what == k && p[i].re_ambush == s && p[i].pers["team"] == self.pers["team"]) n++; return n; }

// ---- keeping watch ----
// From one thing worth looking at to the next: where the other side comes from, the object itself, and now and then anywhere.
watch(now)
{
	k = self.re_what; job = self.re_job; foe = other(self.pers["team"]); alarm = self alarmed(); if(!isDefined(self.re_look)) self.re_look = 0; if(alarm && self.re_look > now + 900) self.re_look = now;
	if(now >= self.re_look)
	{
		self.re_look = now + 1500 + randomInt(2500); eye = self maps\mp\gametypes\_codbots_fight::eye(); at = undefined; r = randomInt(100); site = k; if(job == "cut" || job == "ahead") site = level.re_goal[k]; if(alarm) self.re_look = now + 500 + randomInt(500);
		if(isDefined(self.re_ambush) && self.re_ambush < level.re_pass[k].size) // where the carrier will come from, or the others from the opposite side. Just sent to another object, the number may not fit it yet
		{
			q = level.re_pass[k][self.re_ambush]; self.re_look = now + 1200 + randomInt(1500); b = q["before"] + (0,0,45); c = q["o"] + (0,0,45); if(job == "post" && self.re_ambush + 1 < level.re_pass[k].size) { q = level.re_pass[k][self.re_ambush + 1]; b = q["before"] + (0,0,45); }
			if(r < 60 && clearly(eye, b, self)) at = b; else if(r < 85 && clearly(eye, c, self)) at = c; else if(clearly(eye, b, self)) at = b;
		}
		else if(r < 30) { if(site == k && level.re_state[k] == "dropped") q = level.re_pos[k] + (0,0,30); else { l = level.re_near[site]; q = l[randomInt(l.size)]["o"] + (0,0,45); } if(distance(eye, q) > 60 && clearly(eye, q, self)) at = q; }
		if(!isDefined(at) && r < 85 && !(site == k && level.re_state[k] == "dropped"))
		{
			l = level.re_view[site]; bs = -1;
			for(i = 0; i < 4 && l.size > 0; i++) { v = l[randomInt(l.size)]; if(distance(eye, v["p"]) < 90 || !clearly(eye, v["p"], self)) continue; s = randomInt(10) + v[foe]; if(s > bs) { bs = s; at = v["p"]; } }
		}
		if(isDefined(at)) { a = vectorToAngles(at - eye); self.re_yaw = a[1]; self.re_pitch = maps\mp\gametypes\_codbots_nav::wrap(a[0]); } else { self.re_yaw = self maps\mp\gametypes\_codbots::bestView(); self.re_pitch = 0; }
	}
	if(!isDefined(self.re_yaw)) return; top = 9; if(alarm) top = 18; self maps\mp\gametypes\_codbots_nav::look(self.re_yaw, self.re_pitch, top);
}

// ---- what combat asks ----
hurried()
{
	if(level.re_phase != "play" || !isDefined(self.re_job)) return false; if(self.re_job == "carry") return true; k = self.re_what;
	if(self attacks()) return (level.re_state[k] != "carried" && timeLeft() < wayTime(k) + 40);
	return (self.re_job == "cut");
}
// Go after someone who was last seen at pos? Whoever has the object never does; the others stay near it, or near the one who carries it.
worth(pos)
{
	if(level.re_phase != "play" || !isDefined(self.re_job)) return true;
	k = self.re_what; job = self.re_job; if(isDefined(self.re_work) || job == "carry") return false;
	if(job == "cut") return (distance(pos, self.origin) < 1300); // it may be the thief
	if(job == "escort") { c = level.re_by[k]; return (isDefined(c) && distance(pos, c.origin) < 650); }
	if(job == "ahead") return (distance(pos, self.origin) < 900);
	if(job == "take") return (distance(pos, self.origin) < 350); if(job == "post") return (distance(pos, self.origin) < 700);
	if(self attacks()) return (distance(pos, self.origin) < 900 && !(self hurried()));
	return (distance(pos, level.re_pos[k]) < 750);
}
// Keep running with someone in view, this far away? The one who has the object does near the goal, while they are far off and not hitting, and when
// one of ours is there to fight them.
runs(d)
{
	if(level.re_phase != "play" || !isDefined(self.re_job) || self.re_job != "carry" || self.nav_state != "moving") return false;
	if(distance(self.origin, level.re_site[level.re_goal[self.re_what]]) < 550) return true;
	if(getTime() - self.f_hurttime < 1500) return false; if(d > 1000) return true; if(d < 350) return false;
	p = players(); for(i = 0; i < p.size; i++) if(p[i] != self && p[i].sessionstate == "playing" && p[i].pers["team"] == self.pers["team"] && distance(p[i].origin, self.origin) < 600) return true;
	return false;
}
