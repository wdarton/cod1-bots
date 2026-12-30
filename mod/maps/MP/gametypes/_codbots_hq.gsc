// CodBots Headquarters: who goes into the radio's circle, who watches from around it, and what they look at.
// Places come from the generated _codbots_hq_<map>.gsc files; walking and fighting stay with _codbots_nav and _codbots_fight.
//
// Fairness rule, as in combat: bots use what the game shows every player. That is where the radio is or will be, whose it is,
// how long until the next wave, and, for the team that owns it, the red bar while someone is shutting it down.
// Who is standing there they have to see for themselves.
//
// Jobs: "in" stands inside the circle, "watch" covers it from close by. level.hq_state: "none", "soon" (the next place is known,
// the radio is not there yet), "open" (nobody's), or the team that owns it.
init()
{
	level.hq_on = false; level.hq_at = []; level.hq_in = []; level.hq_out = []; level.hq_view = []; level.hq_state = "none"; level.hq_order = 0; level.hq_alarm = false;
	if(getCvar("g_gametype") == "hq") level thread run();
}
addRadio(n, o) { level.hq_at[n] = o; level.hq_in[n] = []; level.hq_out[n] = []; level.hq_view[n] = []; }
addInside(n, o, w, j) { i = level.hq_in[n].size; level.hq_in[n][i]["o"] = o; level.hq_in[n][i]["w"] = w; level.hq_in[n][i]["next"] = j; }
addAround(n, o, full, low, w) { i = level.hq_out[n].size; level.hq_out[n][i]["o"] = o; level.hq_out[n][i]["w"] = w; level.hq_out[n][i]["low"] = low; level.hq_out[n][i]["full"] = full; }
addView(n, p, c) { i = level.hq_view[n].size; level.hq_view[n][i]["p"] = p; level.hq_view[n][i]["n"] = c; }

run()
{
	while(!isDefined(level.nav_ready)) wait 0.05;
	switch(getCvar("mapname"))
	{
		case "mp_bocage": maps\mp\gametypes\_codbots_hq_mp_bocage::main(); break;
		case "mp_brecourt": maps\mp\gametypes\_codbots_hq_mp_brecourt::main(); break;
		case "mp_carentan": maps\mp\gametypes\_codbots_hq_mp_carentan::main(); break;
		case "mp_chateau": maps\mp\gametypes\_codbots_hq_mp_chateau::main(); break;
		case "mp_dawnville": maps\mp\gametypes\_codbots_hq_mp_dawnville::main(); break;
		case "mp_depot": maps\mp\gametypes\_codbots_hq_mp_depot::main(); break;
		case "mp_harbor": maps\mp\gametypes\_codbots_hq_mp_harbor::main(); break;
		case "mp_hurtgen": maps\mp\gametypes\_codbots_hq_mp_hurtgen::main(); break;
		case "mp_neuville": maps\mp\gametypes\_codbots_hq_mp_neuville::main(); break;
		case "mp_pavlov": maps\mp\gametypes\_codbots_hq_mp_pavlov::main(); break;
		case "mp_powcamp": maps\mp\gametypes\_codbots_hq_mp_powcamp::main(); break;
		case "mp_railyard": maps\mp\gametypes\_codbots_hq_mp_railyard::main(); break;
		case "mp_rocket": maps\mp\gametypes\_codbots_hq_mp_rocket::main(); break;
		case "mp_ship": maps\mp\gametypes\_codbots_hq_mp_ship::main(); break;
		case "mp_stalingrad": maps\mp\gametypes\_codbots_hq_mp_stalingrad::main(); break;
		case "mp_tigertown": maps\mp\gametypes\_codbots_hq_mp_tigertown::main(); break;
		default: logPrint("CODBOTS;hq;no places known for " + getCvar("mapname") + ", bots fight but leave the radios alone\n"); return;
	}
	while(!level.nav_ready || !isDefined(level.radio)) wait 0.1;
	if(level.hq_built != level.nav_o.size) { logPrint("CODBOTS;hq;the places do not belong to this route data, run tools/nav/hq.js\n"); return; }
	found = 0;
	for(i = 0; i < level.radio.size; i++) for(k = 0; k < level.hq_at.size; k++) if(distance(level.radio[i].origin, level.hq_at[k]) < 24 && level.hq_in[k].size > 0) { level.radio[i].cb_no = k; found++; break; }
	logPrint("CODBOTS;hq;" + found + " of " + level.radio.size + " radios known\n");
	level.hq_on = true; was = ""; given = 0;
	for(;;)
	{
		now = getTime(); r = undefined; state = "none"; alarm = false;
		for(i = 0; i < level.radio.size; i++) if(!level.radio[i].hidden) { r = level.radio[i]; state = "open"; if(r.team != "none") state = r.team; }
		if(!isDefined(r) && isDefined(level.nextradio) && level.nextradio < level.radio.size) { r = level.radio[level.nextradio]; state = "soon"; }
		if(!isDefined(r) || !isDefined(r.cb_no) || game["state"] == "intermission") { state = "none"; level.hq_no = undefined; } else { level.hq_no = r.cb_no; level.hq_origin = r.origin; level.hq_radius = r.radius; } // 120, but 57 around one on Bocage and 93 around one on Tigertown
		if((state == "allies" && r.holdtime_axis > 0) || (state == "axis" && r.holdtime_allies > 0)) alarm = true;
		key = state; if(state != "none") key = level.hq_no + state;
		if(key != was || alarm != level.hq_alarm)
		{
			if(getCvarInt("codbots_navlog") > 0) { x = ""; if(alarm) x = ";alarm"; logPrint("HQ;" + key + x + "\n"); }
			if(key != was) { level.hq_order++; level.hq_since = now; } was = key; level.hq_state = state; level.hq_alarm = alarm; given = 0;
		}
		if(state != "none" && now - given >= 1000) { given = now; giveJobs("allies"); giveJobs("axis"); }
		wait 0.25;
	}
}
// Who goes in and who watches. The closest go in; people who are in the circle already count as well. Jobs change only when
// something else does, so that nobody turns round halfway.
giveJobs(team)
{
	p = getEntArray("player", "classname"); n = 0; bots = 0; there = 0; in = 0; b = [];
	for(i = 0; i < p.size; i++)
	{
		if(!isDefined(p[i].pers["team"]) || p[i].pers["team"] != team || p[i].sessionstate != "playing") continue; n++;
		if(!isDefined(p[i].codbot) || isDefined(p[i].tm_order)) { if(p[i] inCircle(0)) there++; continue; } // people, and bots who do what a person has told them
		if(isDefined(p[i].cb_perch)) continue; // cannot get down
		b[bots] = p[i]; bots++;
	}
	if(bots == 0) return;
	want = (int)((n + 1) / 2); // somebody's or nobody's: half of us go in, two of three if it is theirs
	if(level.hq_state == team) { want = 1; if(n >= 5) want = 2; if(level.hq_alarm) want = n; } else if(level.hq_state == "soon") want = (int)((n + 2) / 3); else if(level.hq_state != "open") want = (int)((n * 2 + 2) / 3);
	most = 0; l = level.hq_in[level.hq_no]; for(i = 0; i < l.size; i++) if(fits(l[i]["o"])) most++; if(want > most) want = most; // no more than there is room for
	want = want - there; if(want < 0) want = 0; if(want > bots) want = bots;
	for(i = 0; i < bots; i++) if(isDefined(b[i].hq_job) && b[i].hq_job == "in" && b[i].hq_joborder == level.hq_order) { if(in < want) in++; else b[i].hq_job = "watch"; }
	while(in < want)
	{
		best = undefined; bd = 1000000;
		for(i = 0; i < bots; i++)
		{
			if(isDefined(b[i].hq_job) && b[i].hq_job == "in" && b[i].hq_joborder == level.hq_order) continue;
			d = distance(b[i].origin, level.hq_origin); if(b[i].cb_role == "sniper") d = d + 3000; if(b[i].cb_role == "assault") d = d - 200;
			if(d < bd) { bd = d; best = b[i]; }
		}
		if(!isDefined(best)) break;
		best.hq_job = "in"; best.hq_joborder = level.hq_order; in++;
	}
	for(i = 0; i < bots; i++) if(!isDefined(b[i].hq_job) || b[i].hq_joborder != level.hq_order) { b[i].hq_job = "watch"; b[i].hq_joborder = level.hq_order; }
}
// The same test as the game's own, with room to spare if wanted.
inCircle(spare) { if(!isDefined(level.hq_no)) return false; z = self.origin[2] - level.hq_origin[2]; if(z < 0) z = 0 - z; return (z <= 50 && distance(self.origin, level.hq_origin) <= level.hq_radius - spare * level.hq_radius / 120); }
// Is this spot inside the circle, whatever size it has?
fits(o) { return (distance(o, level.hq_origin) <= level.hq_radius - 6); }
// Is another of us in the circle?
company() { p = getEntArray("player", "classname"); for(i = 0; i < p.size; i++) if(p[i] != self && p[i].sessionstate == "playing" && p[i].pers["team"] == self.pers["team"] && p[i] inCircle(0)) return true; return false; }
ours() { return (level.hq_state == self.pers["team"]); }

// ---- called by the think loop ----
newLife() { self.hq_react = undefined; self.hq_wait = undefined; self.hq_job = undefined; self.hq_dest = undefined; self.hq_rest = undefined; self.hq_seen = undefined; self.hq_going = undefined; }
// Something has changed: finish the thought, then drop the old errand. Called every frame while nothing else is going on.
check()
{
	if(!isDefined(level.hq_no) || !isDefined(self.hq_job)) { if(isDefined(self.hq_dest)) { self.hq_dest = undefined; self.hq_rest = undefined; if(self.nav_state == "moving") self maps\mp\gametypes\_codbots_nav::stopMoving(); } return; }
	task = level.hq_order; if(level.hq_alarm && ours()) task = task + 0.5; if(self.hq_job == "in") task = 0 - task;
	if(isDefined(self.hq_seen) && self.hq_seen == task)
	{
		// First of us in the circle: every second counts, so stop here and choose a better spot later.
		if(self.nav_state == "moving" && self.hq_job == "in" && isDefined(self.hq_dest) && self.hq_inside && !ours() && self inCircle(22) && self isOnGround() && !(self company())) { self maps\mp\gametypes\_codbots_nav::stopMoving(); self stay(); }
		return;
	}
	now = getTime(); if(!isDefined(self.hq_react)) { self.hq_react = now + 250 + randomInt(900); if(!isDefined(self.hq_seen)) self.hq_react = now + randomInt(400); return; }
	if(now < self.hq_react) return;
	self.hq_react = undefined; fresh = !isDefined(self.hq_seen); self.hq_seen = task;
	if(!fresh && self.hq_job == "in" && isDefined(self.hq_going) && self.hq_going == level.hq_no && isDefined(self.hq_dest) && self.hq_inside) return; // on the way in or there already: nothing to change
	self.hq_dest = undefined; self.hq_rest = undefined; self.codbot_pause = undefined; self.codbot_paused = undefined; self.codbot_yaw = undefined; if(self.nav_state == "moving" || self.nav_state == "planning" || self.nav_state == "arrived") self maps\mp\gametypes\_codbots_nav::stopMoving();
}
// Where to next, or what to do here. False if there is nothing to do about a radio just now.
place()
{
	if(!isDefined(level.hq_no)) { self.hq_rest = undefined; return false; }
	if(!isDefined(self.hq_job) || !isDefined(self.hq_seen)) return true; // back in the match a moment ago: the job comes within a second
	now = getTime();
	if(self.nav_state == "failed") { self.hq_dest = undefined; if(!isDefined(self.hq_wait)) { self.hq_wait = now + 400 + randomInt(400); return true; } if(now < self.hq_wait) return true; self.hq_wait = undefined; self.nav_state = "idle"; }
	if(isDefined(self.hq_dest) && (self.nav_state == "idle" || (!isDefined(self.hq_rest) && distance(self.origin, self.hq_dest) > 70))) self.hq_dest = undefined; // a fight came in between, or we took cover somewhere else: choose again from here
	if(isDefined(self.hq_dest))
	{
		if(!isDefined(self.hq_rest)) // just got here
		{
			self.hq_rest = now + 6000 + randomInt(9000); if(self.hq_inside) self.hq_rest = now + 5000 + randomInt(7000); if(self.cb_role == "sniper") self.hq_rest = now + 15000 + randomInt(12000);
			self.nav_crouch = (randomInt(100) < 55 || self.cb_role == "sniper"); if(!self.hq_inside && !self.hq_lowspot && self.cb_role != "sniper") self.nav_crouch = (randomInt(100) < 25); self.hq_look = 0;
		}
		self watch(now);
		if(now < self.hq_rest) return true;
		self.hq_dest = undefined; self.hq_rest = undefined;
	}
	inside = (self.hq_job == "in" || level.hq_out[level.hq_no].size == 0);
	if(self inCircle(0) && inside && self shift()) return true;
	return self choose(inside);
}
// Another spot in the circle, by a straight walk that does not leave it.
shift()
{
	list = level.hq_in[level.hq_no]; at = -1; for(i = 0; i < list.size; i++) if(distance(self.origin, list[i]["o"]) < 34) at = i;
	if(at < 0) // between the spots: to any that is in plain reach; and if nobody else is here, rather stay than leave the circle on the way
	{
		for(i = 0; i < list.size; i++) if(fits(list[i]["o"]) && !(self claimed(list[i]["o"])) && maps\mp\gametypes\_codbots_nav::open(self.origin, list[i]["o"])) { self go(list[i], true); self maps\mp\gametypes\_codbots_nav::stepTo(list[i]["o"], list[i]["w"]); return true; }
		if(self company()) return false; self stay(); return true;
	}
	start = randomInt(list.size); bit = 1; for(i = 0; i < start; i++) bit = bit * 2;
	for(k = 0; k < list.size; k++)
	{
		i = (start + k) % list.size; if(i == 0) bit = 1;
		if(i != at && (list[at]["next"] & bit) && fits(list[i]["o"]) && !(self claimed(list[i]["o"]))) { self go(list[i], true); self maps\mp\gametypes\_codbots_nav::stepTo(list[i]["o"], list[i]["w"]); return true; }
		bit = bit * 2;
	}
	self stay(); return true; // nowhere to go
}
// Right here, for a while.
stay() { self.hq_dest = self.origin; self.hq_inside = true; self.hq_lowspot = false; self.hq_rest = undefined; self.hq_going = level.hq_no; self.nav_state = "arrived"; }
// Inside: any free spot, rather a close one. Around it: snipers far off, others mixed.
choose(inside)
{
	list = level.hq_out[level.hq_no]; if(inside) list = level.hq_in[level.hq_no]; best = undefined; bs = 1000000;
	for(i = 0; i < list.size; i++)
	{
		o = list[i]["o"]; if(self claimed(o) || (inside && !fits(o))) continue;
		d = distance(self.origin, o); if(d < 40 && !inside) continue; // somewhere else than here
		s = randomInt(500); if(inside) s = s + d * 0.5; else if(self.cb_role == "sniper") s = s - distance(o, level.hq_origin); else s = s + d * 0.3;
		if(s < bs) { bs = s; best = list[i]; }
	}
	if(!isDefined(best)) { if(!inside) return self choose(true); return false; } // full: patrol
	self go(best, inside); self maps\mp\gametypes\_codbots_nav::moveToPlace(best["o"], best["w"]); return true;
}
go(spot, inside)
{
	self.hq_dest = spot["o"]; self.hq_inside = inside; self.hq_rest = undefined; self.hq_going = level.hq_no; self.hq_lowspot = false; if(isDefined(spot["low"]) && spot["low"] > spot["full"]) self.hq_lowspot = true;
	self.codbot_pause = undefined; self.codbot_paused = undefined; self.codbot_yaw = undefined;
}
claimed(o)
{
	p = getEntArray("player", "classname");
	for(i = 0; i < p.size; i++)
	{
		if(p[i] == self || p[i].sessionstate != "playing" || p[i].pers["team"] != self.pers["team"]) continue;
		if(distance(p[i].origin, o) < 34 || (isDefined(p[i].hq_dest) && distance(p[i].hq_dest, o) < 20)) return true;
	}
	return false;
}

// ---- keeping watch ----
// From one thing worth looking at to the next: where people come from, the circle itself, and now and then anywhere.
watch(now)
{
	quick = (level.hq_alarm && ours()); if(quick && self.hq_look > now + 900) self.hq_look = now;
	if(now >= self.hq_look)
	{
		self.hq_look = now + 1600 + randomInt(2600); eye = self maps\mp\gametypes\_codbots_fight::eye(); at = undefined; r = randomInt(100); close = 25; if(!self.hq_inside && !ours()) close = 55;
		if(quick) { self.hq_look = now + 500 + randomInt(500); close = 100; } // someone is at the radio: look round it
		if(r < close) { l = level.hq_in[level.hq_no]; for(k = 0; k < 4 && !isDefined(at); k++) { q = l[randomInt(l.size)]["o"] + (0,0,45); if(distance(eye, q) > 60 && clearly(eye, q, self)) at = q; } }
		if(!isDefined(at) && r < 85)
		{
			l = level.hq_view[level.hq_no]; bs = -1;
			for(k = 0; k < 4 && l.size > 0; k++) { v = l[randomInt(l.size)]; if(distance(eye, v["p"]) < 90 || !clearly(eye, v["p"], self)) continue; s = randomInt(10) + v["n"]; if(s > bs) { bs = s; at = v["p"]; } }
		}
		if(isDefined(at)) { a = vectorToAngles(at - eye); self.hq_yaw = a[1]; self.hq_pitch = maps\mp\gametypes\_codbots_nav::wrap(a[0]); } else { self.hq_yaw = self maps\mp\gametypes\_codbots::bestView(); self.hq_pitch = 0; }
	}
	top = 9; if(quick) top = 18; self maps\mp\gametypes\_codbots_nav::look(self.hq_yaw, self.hq_pitch, top);
}
clearly(a, b, who) { t = bulletTrace(a, b, false, who); return (t["fraction"] > 0.97); }

// ---- what combat asks ----
// Holding the circle: fight from here, do not run off for cover or after someone.
holds() { return (level.hq_on && isDefined(self.hq_job) && self.hq_job == "in" && self inCircle(0)); }
// A step to the side must not lead out of it.
allows(to) { z = to[2] - level.hq_origin[2]; if(z < 0) z = 0 - z; return (z <= 50 && distance(to, level.hq_origin) <= level.hq_radius - 4); }
// Is it worth going after someone who was last seen there? Close to the radio it is; otherwise the radio comes first.
worth(pos) { if(!isDefined(level.hq_no) || !isDefined(self.hq_job)) return true; if(self holds()) return false; return (distance(pos, level.hq_origin) < 500); }
