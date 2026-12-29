// CodBots navigation: route search, walking, recovery and cover. Knows how to get somewhere, never where to go.
// Map data comes from the generated _codbots_nav_<map>.gsc files.
//
//   bot moveTo(pos)        walk to pos            bot takeCover(threat[, reach])  hide from someone at threat
//   bot stopMoving()                              bot navStep()           call every frame while moving
//   bot.nav_state          "idle" "planning" "moving" "arrived" "failed"
init()
{
	level.nav_o = []; level.nav_r = []; level.nav_n = []; level.nav_to = []; level.nav_c = []; level.nav_f = [];
	level.nav_cover = []; level.nav_point = []; level.nav_spawn = []; level.nav_perch = []; level.nav_dip = []; level.nav_slim = []; level.nav_lad = []; level.nav_rung = []; level.nav_cell = []; level.nav_tile = []; level.nav_ready = false; level.nav_busy = false;
	bit = 1; for(i = 0; i < 8; i++) { level.nav_bit[i] = bit; bit = bit * 2; }
	switch(getCvar("mapname"))
	{
		case "mp_bocage": maps\mp\gametypes\_codbots_nav_mp_bocage::main(); break;
		case "mp_brecourt": maps\mp\gametypes\_codbots_nav_mp_brecourt::main(); break;
		case "mp_carentan": maps\mp\gametypes\_codbots_nav_mp_carentan::main(); break;
		case "mp_chateau": maps\mp\gametypes\_codbots_nav_mp_chateau::main(); break;
		case "mp_dawnville": maps\mp\gametypes\_codbots_nav_mp_dawnville::main(); break;
		case "mp_depot": maps\mp\gametypes\_codbots_nav_mp_depot::main(); break;
		case "mp_harbor": maps\mp\gametypes\_codbots_nav_mp_harbor::main(); break;
		case "mp_hurtgen": maps\mp\gametypes\_codbots_nav_mp_hurtgen::main(); break;
		case "mp_neuville": maps\mp\gametypes\_codbots_nav_mp_neuville::main(); break;
		case "mp_pavlov": maps\mp\gametypes\_codbots_nav_mp_pavlov::main(); break;
		case "mp_powcamp": maps\mp\gametypes\_codbots_nav_mp_powcamp::main(); break;
		case "mp_railyard": maps\mp\gametypes\_codbots_nav_mp_railyard::main(); break;
		case "mp_rocket": maps\mp\gametypes\_codbots_nav_mp_rocket::main(); break;
		case "mp_ship": maps\mp\gametypes\_codbots_nav_mp_ship::main(); break;
		case "mp_stalingrad": maps\mp\gametypes\_codbots_nav_mp_stalingrad::main(); break;
		case "mp_tigertown": maps\mp\gametypes\_codbots_nav_mp_tigertown::main(); break;
		default: logPrint("CODBOTS;nav;no routes for " + getCvar("mapname") + ", bots will hold their position\n"); return;
	}
	if(!isDefined(level.nav_inside)) level.nav_inside = level.nav_o.size; // waypoints anyone can get to
	level.nav_ready = true;
	logPrint("CODBOTS;nav;" + level.nav_o.size + " waypoints;" + level.nav_cover.size + " cover spots;" + level.nav_point.size + " patrol points\n");
}
addWaypoint(o, r) { i = level.nav_o.size; level.nav_o[i] = o; level.nav_r[i] = r; level.nav_n[i] = 0; }
addLink(a, b, c, f)
{
	k = level.nav_n[a]; level.nav_to[a][k] = b; level.nav_c[a][k] = c; level.nav_n[a] = k + 1;
	if(f > 0) level.nav_f[a + "_" + b] = f;
}
addCover(o, full, low, w) { i = level.nav_cover.size; level.nav_cover[i]["o"] = o; level.nav_cover[i]["full"] = full; level.nav_cover[i]["low"] = low; level.nav_cover[i]["w"] = w; }
addSpawn(o, w) { i = level.nav_spawn.size; level.nav_spawn[i]["o"] = o; level.nav_spawn[i]["w"] = w; }
addPerch(o) { level.nav_perch[level.nav_perch.size] = o; }
addDip(a, b, z) { level.nav_dip[a + "_" + b] = z; }
addNarrow(a, b) { level.nav_slim[a + "_" + b] = true; }
// Ladder between waypoints a (foot) and b (top): where to stand in front of it, and which way to face.
addLadder(a, b, o, y) { i = a + "_" + b; level.nav_lad[i]["o"] = o; level.nav_lad[i]["y"] = y; i = b + "_" + a; level.nav_lad[i]["o"] = o; level.nav_lad[i]["y"] = y; i = level.nav_rung.size; level.nav_rung[i]["o"] = o; level.nav_rung[i]["y"] = y; level.nav_rung[i]["a"] = a; level.nav_rung[i]["b"] = b; }
addPoint(w, k) { i = level.nav_point.size; level.nav_point[i]["w"] = w; level.nav_point[i]["kind"] = k; }

// ---- orders ----
moveTo(pos) { self orders(pos, undefined); }
moveToWaypoint(w) { self orders(level.nav_o[w], w); }
moveToPlace(pos, w) { self orders(pos, w); } // w: the waypoint to go there from
// A few steps straight to pos, without looking for a route. If something is in the way after all, the usual search takes over.
stepTo(pos, w) { self orders(pos, w, "straight"); }
// Go to pos by another way than the obvious one, if there is one that is not much longer.
flankTo(pos) { self.nav_wantflank = true; self orders(pos, undefined); } // set first: planning may finish at once
orders(pos, w, straight)
{
	self.nav_anyway = undefined; self.nav_flank = undefined; if(isDefined(self.nav_wantflank)) self.nav_flank = true; self.nav_wantflank = undefined;
	self.nav_goal = pos; self.nav_goalwp = w; self.nav_tries = 0; self.nav_replan = 0; self.nav_slips = []; self.nav_falls = 0; self.nav_yield = undefined; self.nav_rank = undefined; self.nav_block = []; if(!isDefined(self.nav_badstart)) self.nav_badstart = []; self.nav_crouch = false; self.nav_zone = []; self.nav_goals = undefined;
	if(isDefined(straight) && straight == "any") return; if(isDefined(straight)) { self notify("nav_plan"); route[0] = w; self.nav_final = pos; self.nav_prev = self.origin; self setOff(route); self.nav_i = 1; return; }
	self thread plan();
}
// for the log
whereTo()
{
	if(self.nav_state != "moving" || !isDefined(self.nav_path)) return "";
	x = " step " + self.nav_i + " of " + self.nav_path.size; if(self.nav_i < self.nav_path.size) x = x + " to " + level.nav_o[self.nav_path[self.nav_i]];
	if(isDefined(self.nav_keepview)) x = x + " keepview"; if(isDefined(self.nav_look)) x = x + " look"; if(isDefined(self.nav_yield)) x = x + " yield"; if(isDefined(self.v_spin)) x = x + " spin " + self.v_spin; if(isDefined(self.f_pitch)) x = x + " pitch " + self.f_pitch;
	return x + " view " + self.angles[1] + " wait " + (self.nav_wait - getTime()) + " still " + self.nav_still + " mark " + (getTime() - self.nav_marktime) + " spawned " + (getTime() - self.cb_spawned);
}
// Whichever of these waypoints is closest on foot, without coming near shun on the way. list: a true for the number of each.
// Everyone goes to one of their own, and nobody stops on a stair or in a doorway, where the others have to get past.
moveToAny(list, shun)
{
	self stopMoving(); self orders(self.origin, undefined, "any"); self.nav_goal = undefined; self.nav_goals = list; self.nav_anyway = true; self.nav_shun = shun; self.nav_reach = 1000000; self thread plan();
}
stopMoving()
{
	self notify("nav_plan");
	self.nav_state = "idle"; self.nav_path = undefined; self.nav_crouch = false; self.nav_climb = undefined;
}
// Go to the closest spot, by walking distance, that has something solid between it and the threat.
// Returns false if there is nothing suitable around; otherwise nav_state tells how it went.
takeCover(threat, reach)
{
	self.nav_reach = 2000; if(isDefined(reach)) self.nav_reach = reach; // longest walk worth making
	spots = []; n = 0;
	// places someone else holds or is already heading for
	taken = []; if(isDefined(self.f_left)) { taken[0] = self.f_left; self.f_left = undefined; } players = getEntArray("player", "classname");
	for(i = 0; i < players.size; i++)
	{
		p = players[i]; if(p == self || p.sessionstate != "playing") continue;
		taken[taken.size] = p.origin;
		if(isDefined(p.nav_goal) && isDefined(p.nav_state) && p.nav_state != "idle" && p.nav_state != "failed") taken[taken.size] = p.nav_goal;
	}
	for(i = 0; i < level.nav_cover.size; i++)
	{
		s = level.nav_cover[i];
		if(distance(self.origin, s["o"]) > self.nav_reach || distance(threat, s["o"]) < 200) continue;
		free = true; for(k = 0; k < taken.size && free; k++) if(distance(taken[k], s["o"]) < 50) free = false;
		if(!free) continue;
		a = vectorToAngles((threat[0], threat[1], 0) - (s["o"][0], s["o"][1], 0));
		side = level.nav_bit[(int)((a[1] + 22.5) / 45) % 8];
		low = !(s["full"] & side);
		if(low && !(s["low"] & side)) continue;
		h = 58; if(low) h = 40; // head height standing or crouched
		if(isDefined(spots[s["w"]])) continue;
		// hidden at the middle and at both shoulders, since we never stop on the exact spot
		v = vectorNormalize((threat[1] - s["o"][1], s["o"][0] - threat[0], 0)); x = v[0] * 14; y = v[1] * 14; eye = threat + (0,0,60);
		t = bulletTrace(eye, s["o"] + (0,0,h), false, undefined); if(t["fraction"] == 1) continue;
		t = bulletTrace(eye, s["o"] + (x,y,h), false, undefined); if(t["fraction"] == 1) continue;
		t = bulletTrace(eye, s["o"] + (0 - x,0 - y,h), false, undefined); if(t["fraction"] == 1) continue;
		spots[s["w"]] = i; lows[s["w"]] = low; n++;
	}
	if(n == 0) return false;
	self hideIn(spots, lows, self.nav_reach); return true;
}
// Go to one of these cover spots, whichever is closest on foot. spots: their numbers, lows: whether one has to duck there, both by waypoint.
hideIn(spots, lows, reach)
{
	self stopMoving(); self.nav_reach = reach;
	self.nav_goal = undefined; self.nav_goalwp = undefined; self.nav_tries = 0; self.nav_replan = 0; self.nav_slips = []; self.nav_falls = 0; self.nav_yield = undefined; self.nav_rank = undefined;
	self.nav_block = []; if(!isDefined(self.nav_badstart)) self.nav_badstart = []; self.nav_zone = [];
	self.nav_flank = undefined; self.nav_goals = spots; self.nav_lowspot = lows; self.nav_anyway = undefined;
	self thread plan();
}

// ---- route search ----
plan()
{
	self notify("nav_plan");
	self endon("nav_plan");
	self endon("disconnect");
	self.nav_state = "planning"; self.nav_path = undefined; self.nav_yield = undefined; self.nav_rank = undefined;
	if(!level.nav_ready) { self.nav_state = "failed"; return; }
	a = self whereAmI();
	b = self.nav_goalwp;
	if(isDefined(self.nav_goals)) b = -1; // any of several places, whichever is closest on foot
	else if(!isDefined(b)) b = nearest(self.nav_goal, true, undefined);
	if(!isDefined(a) || !isDefined(b)) { self.nav_state = "failed"; self.nav_lost++; return; }
	if(isDefined(self.nav_anyway)) self.nav_avoid = self.nav_shun; route = self search(a, b); self.nav_avoid = undefined;
	if(!isDefined(route)) { self.nav_state = "failed"; self.nav_lost++; return; }
	self.nav_lost = 0;
	if(isDefined(self.nav_flank) && b >= 0 && route.size > 3)
	{
		self.nav_flank = undefined; direct = self.nav_cost; self.nav_avoid = level.nav_o[route[(int)(route.size / 2)]];
		round = self search(a, b); self.nav_avoid = undefined;
		if(isDefined(round) && self.nav_cost < direct * 2 + 500) { route = round; self.cb_flanks++; }
	}
	if(b < 0)
	{
		b = route[route.size - 1]; self.nav_goalwp = b; // keep to this one from now on
		if(isDefined(self.nav_anyway)) self.nav_goal = level.nav_o[b]; else { c = level.nav_cover[self.nav_goals[b]]; self.nav_goal = c["o"]; self.nav_crouch = self.nav_lowspot[b]; } self.nav_goals = undefined;
	}
	self.nav_i = 0;
	self.nav_final = undefined;
	if(distance(self.nav_goal, level.nav_o[b]) > 4 && (isDefined(self.nav_goalwp) || open(level.nav_o[b], self.nav_goal))) self.nav_final = self.nav_goal;
	// Standing on the link to the second waypoint already: no need to go back to the first.
	if(route.size > 1 && self beside(level.nav_o[route[0]], level.nav_o[route[1]]) && distance(self.origin, level.nav_o[route[0]]) > 30) { self.nav_i = 1; self.nav_prev = level.nav_o[route[0]]; }
	else self.nav_prev = self.origin;
	self setOff(route);
}
// Everything the walking keeps in mind from step to step, as new.
setOff(route)
{
	self.nav_path = route; self.nav_was = (self.origin[0], self.origin[1], 0); self.nav_face = undefined; self.nav_slide = 0; self.nav_slideto = 0; self.nav_slidecheck = 0; self.nav_snag = 0; self.nav_caught = 0; self.nav_brake = 0; self.nav_jump = 0; self.nav_turns = 0; self.nav_pacing = 0; self.nav_hoveri = -1; self.nav_hoverat = 0; self.nav_climb = undefined; self.nav_climbi = -1; self.nav_lined = undefined; self.nav_pace = 0; self.nav_shoveuntil = 0;
	self.nav_mark = self.origin; self.nav_marktime = getTime(); self.nav_still = 0; self.nav_wait = 0; self.nav_side = 0; self.nav_sideuntil = 0; self.nav_hop = 0; self.nav_target = undefined;
	self.nav_state = "moving";
}
// The waypoint to start from. Sight checks miss player-only barriers, so prefer what the map data has checked:
// the link we are standing on, then the waypoint generated for the spawn point we are at, and only then a search.
isBad(w) { return (isDefined(self.nav_badstart[w]) && self.nav_badstart[w] > getTime()); }
whereAmI()
{
	now = getTime();
	if(isDefined(self.nav_from) && distance(self.origin, self.nav_seen) < 60)
	{
		u = self.nav_from; v = self.nav_to;
		if(isDefined(v) && !(isDefined(self.nav_block[u + "_" + v]) && self.nav_block[u + "_" + v] > now)) if(!self isBad(v) && self beside(level.nav_o[u], level.nav_o[v])) return v;
		if(!self isBad(u))
		{
			if(isDefined(v)) { if(self beside(level.nav_o[u], level.nav_o[v])) return u; }
			else if(distance(self.origin, level.nav_o[u]) < 50) return u;
		}
	}
	for(i = 0; i < level.nav_spawn.size; i++)
		if(distance((self.origin[0], self.origin[1], 0), (level.nav_spawn[i]["o"][0], level.nav_spawn[i]["o"][1], 0)) < 24 && level.nav_spawn[i]["o"][2] - self.origin[2] < 30 && self.origin[2] - level.nav_spawn[i]["o"][2] < 100)
			if(!(isDefined(self.nav_badstart[level.nav_spawn[i]["w"]]) && self.nav_badstart[level.nav_spawn[i]["w"]] > now)) return level.nav_spawn[i]["w"];
	x = floorTo(self.origin[0] + 8, 64); y = floorTo(self.origin[1] + 8, 64); z = floorTo(self.origin[2] + 14, 48); u = floorTo(self.origin[0] + 8, 32); v = floorTo(self.origin[1] + 8, 32);
	for(i = 0; i < 3; i++)
	{
		h = z; if(i == 1) h = z - 1; if(i == 2) h = z + 1;
		w = level.nav_tile[u + "_" + v + "_" + h]; if(isDefined(w) && !(isDefined(self.nav_badstart[w]) && self.nav_badstart[w] > now)) return w;
		w = level.nav_cell[x + "_" + y + "_" + h];
		if(isDefined(w) && !(isDefined(self.nav_badstart[w]) && self.nav_badstart[w] > now)) return w;
	}
	return nearest(self.origin, true, self.nav_badstart);
}
floorTo(v, size) { k = (int)(v / size); if(v < 0 && k * size != v) k--; return k; }
beside(a, b)
{
	p = (a[0], a[1], 0); q = (b[0], b[1], 0); o = (self.origin[0], self.origin[1], 0); len = distance(p, q); if(len < 1) return true;
	along = vectorDot(o - p, q - p) / len; if(along < -24 || along > len + 24) return false;
	k = along / len; z = a[2] + (b[2] - a[2]) * k - self.origin[2]; if(z > 26 || z < -60) return false; // more than a step below it is not on it
	return (distance(o, (p[0] + (q[0] - p[0]) * k, p[1] + (q[1] - p[1]) * k, 0)) < 36);
}
// Closest waypoint that can be walked to in a straight line (or just the closest if none can).
nearest(pos, check, bad)
{
	for(k = 0; k < 5; k++) { bi[k] = -1; bd[k] = 100000; }
	n = level.nav_o.size;
	for(i = 0; i < n; i++)
	{
		o = level.nav_o[i]; dz = o[2] - pos[2];
		if(dz > 90 || dz < -130) continue;
		if(isDefined(bad) && isDefined(bad[i]) && bad[i] > getTime()) continue;
		d = distance(o, pos) + dz * dz * 0.05;
		if(d >= bd[4]) continue;
		k = 4;
		while(k > 0 && bd[k - 1] > d) { bd[k] = bd[k - 1]; bi[k] = bi[k - 1]; k--; }
		bd[k] = d; bi[k] = i;
	}
	if(bi[0] < 0) return undefined;
	if(check) for(k = 0; k < 5; k++) if(bi[k] >= 0 && open(pos, level.nav_o[bi[k]])) return bi[k];
	return bi[0];
}
open(a, b)
{
	// Knee and chest height down the middle, then knee height along both shoulders.
	t = bulletTrace(a + (0,0,24), b + (0,0,24), false, undefined); if(t["fraction"] < 1) return false;
	t = bulletTrace(a + (0,0,48), b + (0,0,48), false, undefined); if(t["fraction"] < 1) return false;
	d = vectorNormalize((b[0] - a[0], b[1] - a[1], 0)); x = d[1] * 13; y = 0 - d[0] * 13;
	t = bulletTrace(a + (x,y,24), b + (x,y,24), false, undefined); if(t["fraction"] < 1) return false;
	t = bulletTrace(a - (x,y,-24), b - (x,y,-24), false, undefined); return (t["fraction"] == 1);
}
// A* with a binary heap, spread over several frames. One search runs at a time so many bots cannot stall the server.
search(a, b)
{
	while(level.nav_busy) wait 0.05;
	level.nav_busy = true; level.nav_owner = self; self thread freeSearch();
	if(!isDefined(self.nav_taste)) for(i = 0; i < 16; i++) self.nav_taste[i] = 1 + randomFloat(0.35); // bots differ in which streets they like
	goal = undefined; if(b >= 0) goal = level.nav_o[b];
	now = getTime();
	zones = 0; for(i = 0; i < self.nav_zone.size; i++) if(self.nav_zone[i]["until"] > now) { zone[zones] = self.nav_zone[i]["o"]; zones++; }
	done = []; g = []; g[a] = 0; from[a] = -1; hk[0] = 0; hn[0] = a; size = 1; count = 0; found = false;
	while(size > 0)
	{
		n = hn[0]; size--; k = hk[size]; m = hn[size]; i = 0; // take the smallest off the heap
		for(;;)
		{
			c = i * 2 + 1; if(c >= size) break;
			if(c + 1 < size && hk[c + 1] < hk[c]) c++;
			if(hk[c] >= k) break;
			hk[i] = hk[c]; hn[i] = hn[c]; i = c;
		}
		hk[i] = k; hn[i] = m;
		if(n == b || (b < 0 && isDefined(self.nav_goals[n]) && (!isDefined(self.nav_anyway) || self vacant(n)))) { b = n; found = true; break; }
		if(isDefined(done[n])) continue;
		if(b < 0 && g[n] > self.nav_reach) break; // cover farther off than this is no use
		done[n] = true;
		count++; if(count % 100 == 0) wait 0.05;
		links = level.nav_n[n]; taste = self.nav_taste[n % 16];
		for(l = 0; l < links; l++)
		{
			m = level.nav_to[n][l];
			if(isDefined(done[m])) continue;
			c = g[n] + level.nav_c[n][l] * taste;
			block = self.nav_block[n + "_" + m]; if(isDefined(block) && block > now) c = c + 15000;
			if(isDefined(self.nav_avoid) && distance(level.nav_o[m], self.nav_avoid) < 260) c = c + 2500;
			if(isDefined(self.nav_fear) && distance(level.nav_o[m], self.nav_fear) < 450) c = c + 1200; // rather not past there
			for(z = 0; z < zones; z++) if(passes(level.nav_o[n], level.nav_o[m], zone[z])) c = c + 15000;
			if(isDefined(g[m]) && g[m] <= c) continue;
			g[m] = c; from[m] = n; k = c; if(isDefined(goal)) k = k + distance(level.nav_o[m], goal);
			i = size; size++;
			while(i > 0) { p = (int)((i - 1) / 2); if(hk[p] <= k) break; hk[i] = hk[p]; hn[i] = hn[p]; i = p; }
			hk[i] = k; hn[i] = m;
		}
	}
	level.nav_busy = false; self notify("nav_searched");
	if(!found) return undefined;
	self.nav_cost = g[b];
	if(getCvarInt("codbots_navlog") > 0) logPrint("NAV;route;" + self getEntityNumber() + ";" + a + "->" + b + ";cost " + (int)g[b] + ";avoiding " + zones + ";looked at " + count + "\n");
	len = 0; for(n = b; n >= 0; n = from[n]) len++;
	for(n = b; n >= 0; n = from[n]) { len--; route[len] = n; }
	return route;
}
vacant(n)
{
	if(level.nav_r[n] < 20) return false; p = getEntArray("player", "classname");
	for(i = 0; i < p.size; i++) if(p[i] != self && p[i].sessionstate == "playing" && isDefined(p[i].nav_anyway) && isDefined(p[i].nav_goalwp) && p[i].nav_goalwp == n) return false;
	return true;
}
// Does a walk from a to b come within a body's width or so of o?
passes(a, b, o)
{
	len = distance(a, b); d = distance(a, o); if(d > len + 60) return false; k = 0;
	if(len > 1) { k = vectorDot(o - a, b - a) / (len * len); if(k < 0) k = 0; if(k > 1) k = 1; d = distance(a + maps\mp\_utility::vectorScale(b - a, k), o); }
	if(d >= 58) return false;
	if(distance(b, o) < distance(a, o) + 1 || distance(a, o) >= 58) return true;
	return (k > 0 && d < distance(a, o) - 6); // walking away from it is fine, but not if that leads past it first
}
// If the search is abandoned (new order, or the bot leaves), let the next one run.
freeSearch()
{
	self endon("nav_searched");
	self thread freeOnLeave();
	self waittill("nav_plan");
	level.nav_busy = false;
}
freeOnLeave()
{
	self notify("nav_leave"); self endon("nav_leave");
	bot = self; level thread watchOwner(bot);
}
watchOwner(bot)
{
	while(level.nav_busy && isDefined(level.nav_owner) && isDefined(bot) && level.nav_owner == bot) wait 0.25;
	if(level.nav_busy && !isDefined(level.nav_owner)) level.nav_busy = false;
}

// ---- walking ----
// Off the map data altogether: walk towards whatever looks open until some waypoint is near again.
wander()
{
	best = 0; yaw = randomInt(360);
	for(i = 0; i < 8; i++) { y = randomInt(360); f = anglesToForward((0, y, 0)); t = bulletTrace(self.origin + (0,0,30), self.origin + (f[0] * 600, f[1] * 600, 30), false, self); if(t["fraction"] > best) { best = t["fraction"]; yaw = y; } }
	for(i = 0; i < 30 && self.sessionstate == "playing" && !self.f_visible; i++)
	{
		self look(yaw, 0, 20);
		b = 65536; if(i % 12 < 4) b = b + 1048576; self press(b); wait 0.05;
	}
	self press(0); self.nav_lost = 0; self.nav_from = undefined;
}
navStep()
{
	if(self.nav_state != "moving") { self press(0); return; }
	if(self climbs()) return;
	// move on to the next waypoint once this one is reached or passed
	for(;;)
	{
		last = (self.nav_i >= self.nav_path.size - 1);
		if(self.nav_i >= self.nav_path.size) { t = self.nav_final; r = 10; }
		else { t = level.nav_o[self.nav_path[self.nav_i]]; r = level.nav_r[self.nav_path[self.nav_i]]; if(last && !isDefined(self.nav_final)) r = 20; }
		d = distance((self.origin[0], self.origin[1], 0), (t[0], t[1], 0)); dz = self.origin[2] - t[2];
		slack = 0; if(isDefined(self.nav_slide)) slack = self.nav_slide; if(slack < 0) slack = 0 - slack; // walking round someone
		passed = (d < r * 1.5 + 6 + slack && vectorDot(self.origin - t, t - self.nav_prev) > 0);
		if(self.nav_i >= self.nav_path.size || (last && !isDefined(self.nav_final))) passed = false; // the end of the route has to be hit, not just passed
		under = -30; if(r < 20) under = -14; if(self.nav_i > 0 && self.nav_i < self.nav_path.size) { f = level.nav_f[self.nav_path[self.nav_i - 1] + "_" + self.nav_path[self.nav_i]]; if(isDefined(f) && (f & 1)) under = -12; } // jumped at it, but not up yet
		above = 28; // being over a trench is not being in it, but a drop may carry us past the point before we land
		if(!last && self.nav_i > 0 && self.nav_i < self.nav_path.size && isDefined(level.nav_f[self.nav_path[self.nav_i - 1] + "_" + self.nav_path[self.nav_i]]))
		{
			above = 270; if(level.nav_f[self.nav_path[self.nav_i - 1] + "_" + self.nav_path[self.nav_i]] >= 4 && self isOnGround()) above = 28; // still standing at the top of it: walk on until we fall
		}
		// Right at it, but too low or too high to count: a little off will do after a moment. More than that is the wrong floor, so find another way.
		if(d < r + 4 && (dz > above || dz < under))
		{
			if(self.nav_hoveri != self.nav_i) { self.nav_hoveri = self.nav_i; self.nav_hoverat = getTime(); }
			else if(getTime() - self.nav_hoverat > 350)
			{
				if(dz < 45 && dz > -34) { above = 45; under = -34; }
				else if(getTime() - self.nav_hoverat > 1000)
				{
					if(self.nav_i > 0 && self.nav_i < self.nav_path.size) self.nav_block[self.nav_path[self.nav_i - 1] + "_" + self.nav_path[self.nav_i]] = getTime() + 30000; else if(self.nav_i == 0) self.nav_badstart[self.nav_path[0]] = getTime() + 20000;
					if(getCvarInt("codbots_navlog") > 0) logPrint("NAV;hover;" + self getEntityNumber() + ";" + self.nav_i + ";" + self.origin + ";" + t + "\n");
					self.nav_hoveri = -1; self.nav_from = undefined; self press(0); self thread plan(); return;
				}
			}
		}
		else if(self.nav_hoveri == self.nav_i) self.nav_hoveri = -1;
		// Someone is standing where we are going: next to them will do.
		beat = false; if(last && d < 38 && d >= r && self.nav_snag > 7) { q = self playerAhead(t); if(isDefined(q) && isDefined(q.cb_speed) && q.cb_speed < 40 && distance(q.origin, t) < 40) { d = 0; beat = true; } }
		if(!(d < r || passed) || dz > above || dz < under || (last && !(self isOnGround()))) break; // the end of the route counts once we stand on it
		if(beat) self.nav_i = self.nav_path.size;
		if(self.nav_i < self.nav_path.size) self.nav_prev = level.nav_o[self.nav_path[self.nav_i]]; else self.nav_prev = t;
		self.nav_i++; self.nav_hop = 0; self.nav_turns = 0;
		if(self.nav_i >= self.nav_path.size && (!isDefined(self.nav_final) || self.nav_i > self.nav_path.size))
		{
			self.nav_from = self.nav_path[self.nav_path.size - 1]; self.nav_to = undefined; self.nav_seen = self.origin;
			if(isDefined(self.nav_yield)) // only stepping aside: the real goal is still ahead
			{
				self press(0); self.nav_i = self.nav_path.size - 1; if(!(self standAside())) self thread plan();
				return;
			}
			self press(0); self.nav_state = "arrived"; self notify("nav_arrived");
			return;
		}
	}
	// Slipped off a ledge: the route is above us now, so start again from here.
	ground = t[2]; run = distance((self.nav_prev[0], self.nav_prev[1], 0), (t[0], t[1], 0));
	if(run > 1) { k = d / run; if(k > 1) k = 1; ground = t[2] + (self.nav_prev[2] - t[2]) * k; } // stairs: where we should be along the link
	if(self.nav_i > 0 && self.nav_i < self.nav_path.size) { dip = level.nav_dip[self.nav_path[self.nav_i - 1] + "_" + self.nav_path[self.nav_i]]; if(isDefined(dip)) ground = ground - dip; }
	if(self.nav_i >= self.nav_path.size && ground > self.nav_prev[2]) ground = self.nav_prev[2]; // the last bit, to a cover spot, can lead through a hollow the route data does not mention
	if(t[2] < self.nav_prev[2] && ground > t[2] + 16) ground = t[2] + 16; // on the way down: got there early, no harm done
	lost = 28; if(self.nav_i < self.nav_path.size && self.nav_i > 0 && isDefined(level.nav_f[self.nav_path[self.nav_i - 1] + "_" + self.nav_path[self.nav_i]])) lost = 36;
	if(self.nav_i >= self.nav_path.size && isDefined(self.nav_goalwp)) lost = 48; // the last few steps to a place the map data has checked: there is no ledge, but maybe a crater
	if(self.origin[2] < ground - lost && self isOnGround() && getTime() > self.nav_replan)
	{
		if(self.nav_i > 0 && self.nav_i < self.nav_path.size)
		{
			e = self.nav_path[self.nav_i - 1] + "_" + self.nav_path[self.nav_i]; if(!isDefined(self.nav_slips[e])) self.nav_slips[e] = 0; self.nav_slips[e]++;
			if(self.nav_slips[e] >= 2) { self.nav_block[e] = getTime() + 60000; self.nav_slips[e] = 0; }
		}
		self.nav_replan = getTime() + 1500; self.nav_from = undefined; self press(0); self.nav_falls++;
		if(getCvarInt("codbots_navlog") > 0) logPrint("NAV;slip;" + self getEntityNumber() + ";" + self.nav_i + ";" + self.origin + ";" + t + "\n");
		if(self.nav_falls >= 4) { self.nav_state = "failed"; return; } // not a place for us: go somewhere else
		self thread plan(); return;
	}
	// remember where on the map data we are, for the next plan
	if(self.nav_i > 0) { self.nav_from = self.nav_path[self.nav_i - 1]; self.nav_to = undefined; if(self.nav_i < self.nav_path.size) self.nav_to = self.nav_path[self.nav_i]; self.nav_seen = self.origin; }
	flags = 0; edge = undefined;
	if(self.nav_i > 0 && self.nav_i < self.nav_path.size)
	{
		edge = self.nav_path[self.nav_i - 1] + "_" + self.nav_path[self.nav_i];
		if(isDefined(level.nav_f[edge])) flags = level.nav_f[edge]; if(flags >= 8) flags = 0; // the climbing is done, the rest is walking
	}
	now = getTime(); if(now - self.cb_spawned < 1200) { self.nav_marktime = now; self.nav_mark = self.origin; } // the engine holds a new bot still for a second
	if(now - self.nav_marktime >= 500)
	{
		moved = distance(self.origin, self.nav_mark); self.nav_mark = self.origin; self.nav_marktime = now;
		// Shuffling about is not progress; getting closer to the waypoint is.
		if(!isDefined(self.nav_target) || self.nav_target != self.nav_i) { self.nav_target = self.nav_i; self.nav_best = d; self.nav_still = 0; self.nav_pacing = 0; }
		closer = (d < self.nav_best - 12); if(closer) { self.nav_best = d; self.nav_pacing = 0; self.nav_turns = 0; } else self.nav_pacing++;
		if(closer && self.nav_still > 0) self.nav_still--;
		if((moved < 14 || (!closer && (self.nav_still > 0 || self.nav_pacing > 5))) && now >= self.nav_wait && now >= self.nav_sideuntil) { self.nav_wedged = (moved < 1); if(!self unstick(t, edge)) return; }
	}
	if(now < self.nav_wait) { self press(0); return; }

	// ---- steering ----  Feet and view are worked out apart.
	// Feet: with room around, head for a point on the route well ahead and let the view do the steering, which rounds the
	// corners off. In tight places stay on the checked line between waypoints, heading for a point on it just ahead.
	aim = (t[0], t[1], 0); p = (self.nav_prev[0], self.nav_prev[1], 0); o = (self.origin[0], self.origin[1], 0); len = distance(p, aim); final = (self.nav_i >= self.nav_path.size); hop = (flags & 1);
	tight = (r < 20 || flags > 0 || final || now < self.nav_caught || (self.nav_i > 0 && level.nav_r[self.nav_path[self.nav_i - 1]] < 20) || (isDefined(edge) && isDefined(level.nav_slim[edge]))); off = 0; slide = 0; lat = 0;
	if(len > 30 && self.nav_i > 0)
	{
		u = vectorNormalize(aim - p); n = (0 - u[1], u[0], 0); along = vectorDot(o - p, u); lat = vectorDot(o - p, n);
		if(flags == 0 && !final && !(last && d < 60 && self takenBy(t))) slide = self passBy(p, u, n, along, lat, len, now);
		off = lat - slide; if(off < 0) off = 0 - off;
		if(!tight) ahead = r * 3; else { ahead = 52 - off * 2.5; if(ahead < 6) ahead = 6; if(now < self.nav_caught) ahead = 14; } // a chord this long stays inside the free space at the corner
		along = along + ahead; room = level.nav_r[self.nav_path[self.nav_i - 1]]; if(along < room && distance(o, p) <= room + 4) along = room; if(along < 0) along = 0;
		if(along < len) aim = p + maps\mp\_utility::vectorScale(u, along);
		else if(!tight)
		{
			aim = self routeAhead(t, ahead); aim = (aim[0], aim[1], 0);
			// The route doubles back and the way ahead is right here: go on with it instead of circling round the turning point.
			if(distance(aim, o) < 45 && self.nav_i + 1 < self.nav_path.size && dz < 28 && dz > -28 && !isDefined(level.nav_f[self.nav_path[self.nav_i] + "_" + self.nav_path[self.nav_i + 1]])) { self.nav_prev = t; self.nav_i++; self.nav_hop = 0; self.nav_turns = 0; }
		}
		aim = aim + maps\mp\_utility::vectorScale(n, slide);
	}
	if(flags >= 4 && dz > 28 && len > 1) aim = aim + maps\mp\_utility::vectorScale(vectorNormalize(aim - p), 30); // over the edge, not just up to it
	self.nav_slide = slide;
	a = vectorToAngles(aim - o); want = a[1];
	// Eyes: on the route well ahead, so the view leads through a corner; or on whatever needs watching.
	aside = (self.nav_side != 0 && now < self.nav_sideuntil); if(aside) want = want + self.nav_side;
	free = !isDefined(self.nav_keepview); // otherwise someone else is aiming
	if(free)
	{
		pitch = 0;
		if(isDefined(self.nav_look)) { l = vectorToAngles(self.nav_look - (self.origin + (0,0,60))); face = l[1]; pitch = wrap(l[0]); 
			if(isDefined(self.nav_glance)) // only a noise: run on with the view turned half towards it, unless it is behind us
			{
				x = wrap(face - a[1]); if(x > 115 || x < -115) x = 0; else if(x > 22) x = 45; else if(x < -22) x = -45; else x = 0;
				face = a[1] + x; if(x == 0) pitch = 0;
			}
		}
		else
		{
			if(!tight) self.nav_face = a[1];
			v = self routeAhead(t, 120); v = (v[0], v[1], 0); face = self.nav_face; if(!isDefined(face) || distance(v, o) > 40) { l = vectorToAngles(v - o); face = l[1]; }
			lead = 25; if(!tight) lead = 0; if(!aside) face = a[1] + within(wrap(face - a[1]), lead); self.nav_face = face;
		}
		self look(face, pitch, 22);
	}
	rel = wrap(want - self facing()); vel = o - self.nav_was; moving = distance(o, self.nav_was) * 20; self.nav_was = o;
	if(moving > 60 && !hop && flags < 4 && (r < 30 || self.nav_i == 0 || level.nav_r[self.nav_path[self.nav_i - 1]] < 30) && self edgeAhead(vectorNormalize(vel), 4 + moving * 0.14, t, o)) self.nav_brake = now + 150;
	if(moving < 70 * self.nav_pace) // pushing against something
	{
		self.nav_snag++; if(self.nav_snag > 2) self.nav_caught = now + 600; // caught on a corner: take the line exactly
		if(self.nav_snag % 6 == 2 && now > self.nav_shoveuntil) // and push past it at an angle, towards the line first, then to the other side
		{
			if(self.nav_snag > 6) self.nav_shove = 0 - self.nav_shove; else { self.nav_shove = 45; if(lat > 0) self.nav_shove = -45; }
			self.nav_shoveuntil = now + 250;
		}
		if(self.nav_snag == 3 && t[2] > self.origin[2] + 8 && now > self.nav_jump + 700 && self isOnGround() && !isDefined(self playerAhead(t))) self.nav_jump = now; // a step too high to walk up: hop, as anyone would
	}
	else self.nav_snag = 0;
	// How fast: flat out, but slower where a person would be, and never from full speed to nothing.
	pace = self easing(t, d, moving);
	if(free && !aside && !isDefined(self.nav_look) && (rel > 110 || rel < -110)) { pace = 0; self.nav_turns++; if(self.nav_turns < 8) { self.nav_marktime = now; self.nav_mark = self.origin; } } // turn round first, then run; turning again and again is being stuck
	else if(now < self.nav_brake && moving > 45) // running at an edge: slow down in time, and push back if the way turns off here
	{
		v = vectorNormalize(aim - o); if(vectorDot(v, vectorNormalize(vel)) < 0.7) { l = vectorToAngles(maps\mp\_utility::vectorScale(v, 100) - maps\mp\_utility::vectorScale(vel, 20)); rel = wrap(l[1] - self facing()); }
		else if(pace > 0.3) pace = 0.3;
	}
	else if(tight && d < 34 && moving > 135 && pace > 0.5 && self.nav_i + 1 < self.nav_path.size && r < 20 && flags == 0 && self turnsAfter(t, o)) pace = 0.5; // a corner into a jump or a low gap
	// Running on normally, the feet stay within 45 degrees of the view: that far one can run at full speed, and it rounds the corners off.
	else if(free && !aside && !hop && (!tight || (now >= self.nav_caught && rel < 70 && rel > -70)) && (!isDefined(self.nav_look) || isDefined(self.nav_glance))) rel = within(rel, 45);
	if(now < self.nav_shoveuntil && !aside && !hop) rel = wrap(rel + self.nav_shove);
	if(isDefined(self.nav_behind) && now < self.nav_behind && pace > 0.6) pace = 0.6; // on someone's heels
	self.nav_pace = pace; bits = 0;
	if((flags & 2) || (isDefined(self.nav_duck) && now < self.nav_duck) || self lowNear(d, distance(o, p))) bits = bits + 32768;
	if(now - self.nav_jump < 150) bits = bits + 1048576;
	else if(hop || now < self.nav_hop) { if((now % 600) < 300) bits = bits + 1048576; } // jump has to be released between hops
	self walk(bits, rel, pace);
}
// Just before or just after a low gap? Standing up with the shoulders still under it can wedge a player fast.
lowNear(d, gone)
{
	i = self.nav_i; n = self.nav_path.size;
	if(d < 22 && i + 1 < n) { f = level.nav_f[self.nav_path[i] + "_" + self.nav_path[i + 1]]; if(isDefined(f) && (f & 2)) return true; }
	if(gone < 28 && i > 1 && i <= n) { f = level.nav_f[self.nav_path[i - 2] + "_" + self.nav_path[i - 1]]; if(isDefined(f) && (f & 2)) return true; }
	return false;
}
// Walk this many degrees to the left of the view, at this share of full speed.
walk(bits, rel, pace)
{
	v = anglesToForward((0, rel, 0)); f = v[0]; r = 0 - v[1]; a = f; if(a < 0) a = 0 - a; b = r; if(b < 0) b = 0 - b; if(b > a) a = b;
	self.cb_go = " " + (int)(f * 127 * pace / a) + " " + (int)(r * 127 * pace / a); self press(bits); self.cb_go = undefined;
}
// Full speed until the end of the route is near, then let go and slide to rest on it, the way people stop. Creeping up to it
// would show the running animation in slow motion.
easing(t, d, moving)
{
	far = d; q = t; n = self.nav_path.size;
	for(i = self.nav_i + 1; i <= n && far < 40; i++)
	{
		if(i < n) b = level.nav_o[self.nav_path[i]]; else if(isDefined(self.nav_final)) b = self.nav_final; else break;
		far = far + distance((q[0], q[1], 0), (b[0], b[1], 0)); q = b;
	}
	if(far >= 40) return 1;
	if(self.nav_i < n && n > 1) // it lies at the bottom of a drop: go over the edge slowly, but do go
	{
		f = level.nav_f[self.nav_path[n - 2] + "_" + self.nav_path[n - 1]];
		if(isDefined(f) && f >= 4 && f < 8) { if(self.nav_i == n - 1 && self.origin[2] - t[2] > 28) return 0.35; far = far - 30; }
	}
	if(moving > 45 && far < moving * 0.16) return 0; return 0.6;
}
// Ladders. Up: stand in front, look up and walk into it. Down: walk backwards over the edge, facing the ladder.
// True while this takes care of the bot. nav_climb is set while it hangs on the ladder, where nobody can shoot.
climbs()
{
	if(self.nav_i < 1 || self.nav_i >= self.nav_path.size) { self.nav_climb = undefined; return false; }
	edge = self.nav_path[self.nav_i - 1] + "_" + self.nav_path[self.nav_i]; f = level.nav_f[edge]; if(!isDefined(f) || f < 8) { self.nav_climb = undefined; return false; }
	l = level.nav_lad[edge]; t = level.nav_o[self.nav_path[self.nav_i]]; s = level.nav_o[self.nav_path[self.nav_i - 1]]; now = getTime(); up = (f == 8); z = self.origin[2];
	if(up && z > t[2] - 10 && self isOnGround()) { self.nav_climb = undefined; return false; }
	if(!up && z < t[2] + 24 && self isOnGround()) // down: step back first, or the next turn takes us up the ladder again
	{
		self.nav_climb = undefined; if(!isDefined(self.nav_foot)) self.nav_foot = now; w = anglesToForward((0, l["y"], 0)); o = (self.origin[0], self.origin[1], 0);
		if(now - self.nav_foot > 500 || vectorDot(o - (l["o"][0], l["o"][1], 0), w) < -14) { self.nav_foot = undefined; return false; }
		self look(l["y"], 0, 22); a = vectorToAngles((0,0,0) - w); self.nav_marktime = now; self.nav_mark = self.origin; self walk(0, wrap(a[1] - self facing()), 0.7); return true;
	}
	self.nav_foot = undefined;
	if(self.nav_climbi != self.nav_i) { self.nav_climbi = self.nav_i; self.nav_climbat = now; self.nav_climbz = z; self.nav_climbed = now; }
	d = z - self.nav_climbz; if(!up) d = 0 - d; if(d > 12) { self.nav_climbz = z; self.nav_climbed = now; } else if(d < -60) self.nav_climbz = z; // fell off: from there again
	if(now - self.nav_climbed > 3000 || now - self.nav_climbat > 12000) // someone in the way, or not where we should be
	{
		if(getCvarInt("codbots_navlog") > 0) logPrint("NAV;ladder;" + self getEntityNumber() + ";" + edge + ";" + self.origin + "\n");
		self.nav_block[edge] = now + 20000; self.nav_climb = undefined; self.nav_from = undefined; self press(0); self thread plan(); return true;
	}
	self.nav_marktime = now; self.nav_mark = self.origin; self.nav_seen = self.origin;
	o = (self.origin[0], self.origin[1], 0); w = anglesToForward((0, l["y"], 0)); v = o - (l["o"][0], l["o"][1], 0); side = v[0] * w[1] - v[1] * w[0]; if(side < 0) side = 0 - side; to = l["o"]; pace = 1; pitch = -20;
	if(up)
	{
		on = (z > s[2] + 14 && side < 14 && !(self isOnGround())); if(on || (distance(o, to) < 9 && side < 5)) { reach = 40; if(on) reach = 18; to = to + maps\mp\_utility::vectorScale(w, vectorDot(v, w) + reach); pitch = -60; } // keep to its middle: the way out at the top can be narrow
		 else if(distance(o, to) < 9) pace = 0.25; else if(distance(o, to) < 40) pace = 0.6;
	}
	else
	{
		on = (z < s[2] - 7 && !(self isOnGround())); // first line up behind the ladder, then back over the edge
		if(!on && !isDefined(self.nav_climb)) { b = l["o"] + maps\mp\_utility::vectorScale(w, 44); if(side > 7 || !isDefined(self.nav_lined) || self.nav_lined != self.nav_i) { to = b; pace = 0.6; if(distance(o, b) < 9 && abs2(wrap(l["y"] - self.angles[1])) < 25) self.nav_lined = self.nav_i; else self.nav_lined = undefined; } }
		if(on) { to = o - maps\mp\_utility::vectorScale(w, 40); pace = 0.8; }
		else if(isDefined(self.nav_lined) && self.nav_lined == self.nav_i) // over the edge, and there straight down: the opening may be no wider than we are
		{
			to = l["o"]; far = distance(o, to); pace = 0.6; if(far < 28) pace = 0.25; if(vectorDot(v, w) < 2) { to = o - maps\mp\_utility::vectorScale(w, 40); pace = 0.13; }
		}
	}
	self.nav_climb = undefined; if(on && !(self isOnGround())) self.nav_climb = true;
	self look(l["y"], pitch, 22); a = vectorToAngles((to[0], to[1], 0) - o); rel = wrap(a[1] - self facing()); if(up && pitch == -60 && !on && (rel > 25 || rel < -25)) pace = 0; // face it first
	self walk(0, rel, pace); return true;
}
// Which way does somebody face who holds on to the ladder right here? Undefined if there is none that the map data knows.
ladderHere()
{
	for(i = 0; i < level.nav_rung.size; i++)
	{
		l = level.nav_rung[i]; o = l["o"]; if(distance((o[0], o[1], 0), (self.origin[0], self.origin[1], 0)) > 40) continue;
		if(self.origin[2] > level.nav_o[l["a"]][2] - 30 && self.origin[2] < level.nav_o[l["b"]][2] + 30) return l["y"];
	}
	return undefined;
}
abs2(v) { if(v < 0) return 0 - v; return v; }
// Does the floor end this far ahead in the direction we are moving, other than where the route drops down?
edgeAhead(dir, far, t, o)
{
	if(self.nav_i > 0 && self.nav_i + 1 < self.nav_path.size) { f = level.nav_f[self.nav_path[self.nav_i] + "_" + self.nav_path[self.nav_i + 1]]; if(isDefined(f) && f >= 4 && f < 8 && !(self turnsAfter(t, o))) return false; }
	if(!(self isOnGround())) return false;
	c = self.origin + maps\mp\_utility::vectorScale(dir, far); d = distance(o, (t[0], t[1], 0)); if(d > far) q = o + maps\mp\_utility::vectorScale((t[0], t[1], 0) - o, far / d); else q = self routeAhead(t, far);
	if(distance((q[0], q[1], 0), (c[0], c[1], 0)) < 14) return false; // the route runs straight on, along a wall top for example
	b = bulletTrace(self.origin + (0,0,30), c + (0,0,30), false, self); if(b["fraction"] < 1) return false;
	b = bulletTrace(c + (0,0,30), c + (0,0,-44), false, self); return (b["fraction"] == 1);
}
turnsAfter(t, o)
{
	if(!isDefined(level.nav_f[self.nav_path[self.nav_i] + "_" + self.nav_path[self.nav_i + 1]])) return false;
	n = level.nav_o[self.nav_path[self.nav_i + 1]]; n = vectorNormalize((n[0], n[1], 0) - (t[0], t[1], 0));
	return (vectorDot(n, vectorNormalize((t[0], t[1], 0) - o)) < 0.5);
}
within(v, most) { if(v > most) return most; if(v < 0 - most) return 0 - most; return v; }
// A point on the route this far on from the next waypoint's side of us.
routeAhead(t, far)
{
	far = far - distance((self.origin[0], self.origin[1], 0), (t[0], t[1], 0)); q = t;
	for(i = self.nav_i + 1; far > 0 && i < self.nav_path.size; i++)
	{
		b = level.nav_o[self.nav_path[i]]; s = distance(q, b); if(s > far) return q + maps\mp\_utility::vectorScale(b - q, far / s);
		far = far - s; q = b;
	}
	return q;
}
// Turn the view the way a hand on a mouse does: it gathers speed, slows down before the end, and never snaps.
look(yaw, pitch, top)
{
	now = getTime(); if(!isDefined(self.v_time) || now - self.v_time > 120) self.v_spin = 0; self.v_time = now;
	w = within(wrap(yaw - self.angles[1]) * 0.27, top); most = 2.5 + top * 0.2; w = self.v_spin + within(w - self.v_spin, most); self.v_spin = w;
	self.f_pitch = self.f_pitch + within((pitch - self.f_pitch) * 0.3, 7);
	self turnView(self.f_pitch, self.angles[1] + w);
}
// Bots think 20 times a second. If the server runs 40 frames a second, go half of the way now and the rest in the frame
// between, so that a turn reaches the other players as evenly as a person's does.
turnView(pitch, yaw)
{
	if(getCvarInt("sv_fps") != 40) { self setPlayerAngles((pitch, yaw, 0)); return; }
	half = wrap(yaw - self.angles[1]) * 0.5; was = pitch; if(isDefined(self.cb_pitch)) was = self.cb_pitch; self.cb_pitch = pitch;
	self setPlayerAngles(((was + pitch) * 0.5, self.angles[1] + half, 0)); self.cb_turned = getTime(); self.cb_face = yaw - half * 0.5; self thread restOfTurn(pitch, yaw, self.angles[1]);
}
restOfTurn(pitch, yaw, half)
{
	self notify("cb_turn"); self endon("cb_turn"); self endon("disconnect"); wait 0.025;
	d = wrap(self.angles[1] - half); if(self.sessionstate == "playing" && d < 1 && d > -1) self setPlayerAngles((pitch, yaw, 0)); // unless something else, a respawn for one, has turned us since
}
// Where the body faces until we think again, on average.
facing() { if(isDefined(self.cb_turned) && self.cb_turned == getTime()) return self.cb_face; return self.angles[1]; }
// Is someone standing right on this spot?
takenBy(t)
{
	pl = getEntArray("player", "classname"); for(i = 0; i < pl.size; i++) if(pl[i] != self && pl[i].sessionstate == "playing" && distance(pl[i].origin, t) < 26) return true;
	return false;
}
// Someone is in the way: pass them on one side, if there is floor there and no wall. Returns how far left of the line to walk.
passBy(p, u, n, along, lat, len, now)
{
	if(now >= self.nav_slidecheck)
	{
		self.nav_slidecheck = now + 150; self.nav_slideto = 0; close = 130; e = undefined; pl = getEntArray("player", "classname");
		for(i = 0; i < pl.size; i++)
		{
			if(pl[i] == self || pl[i].sessionstate != "playing") continue; v = pl[i].origin - self.origin; if(v[2] > 50 || v[2] < -50) continue;
			f = vectorDot(v, u); if(f < 4 || f > close) continue; side = vectorDot(pl[i].origin - p, n); if(side > 42 || side < -42) continue;
			if(isDefined(pl[i].cb_vel) && vectorDot(pl[i].cb_vel, u) > 110) { if(f < 42 && side - lat < 26 && side - lat > -26) self.nav_behind = now + 60; continue; } // going our way
			close = f; e = pl[i]; at = side;
		}
		if(isDefined(e))
		{
			gap = 40; if(isDefined(e.codbot) && comesAt(e, self)) gap = 24; // another bot steps aside as well
			r = at - gap; l = at + gap; if(l + 14 < 0 - r) { x = l; y = r; } else { x = r; y = l; } // on the right, unless the left is much closer
			if(self beside2(p, u, n, along, close, x)) self.nav_slideto = x; else if(self beside2(p, u, n, along, close, y)) self.nav_slideto = y;
		}
	}
	return self.nav_slide + within(self.nav_slideto - self.nav_slide, 7);
}
beside2(p, u, n, along, f, x)
{
	if(x > 52 || x < -52) return false; w = 16; if(x < 0) w = -16;
	c = p + maps\mp\_utility::vectorScale(u, along + f) + (0,0,self.origin[2]); b = c + maps\mp\_utility::vectorScale(n, x + w); m = c + maps\mp\_utility::vectorScale(n, x);
	t = bulletTrace(self.origin + (0,0,24), b + (0,0,24), false, self); if(t["fraction"] < 1) return false;
	t = bulletTrace(m + (0,0,24), m + (0,0,-30), false, self); return (t["fraction"] < 1);
}
// The movement keys closest to a direction relative to the view. Positive angles are to the left.
walkBits(rel)
{
	if(rel > 157 || rel < -157) return 131072;
	if(rel > 112) return 131072 + 524288; if(rel < -112) return 131072 + 262144;
	if(rel > 67) return 524288; if(rel < -67) return 262144;
	if(rel > 22) return 65536 + 524288; if(rel < -22) return 65536 + 262144;
	return 65536;
}
wrap(a) { while(a > 180) a = a - 360; while(a < -180) a = a + 360; return a; }

// Two bots that meet where only one fits: the one with the lower slot number goes first. Whoever steps aside takes on
// the other's rank meanwhile, so the ones behind make room as well.
// Whoever carries the object in Retrieval goes before everyone.
rank(p) { if(isDefined(p.re_job) && p.re_job == "carry") return -1; if(isDefined(p.nav_rank)) return p.nav_rank; return p getEntityNumber(); }
goesFirst(a, b) { x = rank(a); y = rank(b); if(x == y) return (a getEntityNumber() < b getEntityNumber()); return (x < y); }
comesAt(p, me)
{
	if(!isDefined(p.codbot) || !isDefined(p.nav_state) || p.nav_state != "moving" || !isDefined(p.nav_path) || p.nav_i >= p.nav_path.size) return false;
	to = level.nav_o[p.nav_path[p.nav_i]] - p.origin; v = me.origin - p.origin; return (vectorDot((to[0], to[1], 0), (v[0], v[1], 0)) > 0);
}
idles(p, me)
{
	if(!isDefined(p.codbot) || !isDefined(p.nav_state) || p.nav_state == "moving" || p.nav_state == "planning" || isDefined(p.codbot_hold) || isDefined(p.codbot_busy) || p.f_visible || isDefined(p.nav_yield) || p maps\mp\gametypes\_codbots_goal::holds()) return false;
	return !(p maps\mp\gametypes\_codbots_fight::isFoe(me));
}
// Is o in the way of someone walking from a to b?
blocks(a, b, o)
{
	len = distance(a, b); if(len < 1) return false; k = vectorDot(o - a, b - a) / (len * len); if(k < 0) k = 0; if(k > 1) k = 1;
	d = distance(a + maps\mp\_utility::vectorScale(b - a, k), o); return (d < 40 && d < distance(a, o) - 3);
}
// Walk to the closest waypoint that is not on their way, wait there until they are past, then carry on.
giveWay(p)
{
	if(!isDefined(self.nav_goal)) { self.nav_goal = self.origin; self.nav_goalwp = undefined; } // come back here afterwards
	if(!isDefined(self.nav_block)) self.nav_block = []; if(!isDefined(self.nav_badstart)) self.nav_badstart = []; if(!isDefined(self.nav_zone)) self.nav_zone = []; if(!isDefined(self.nav_slips)) self.nav_slips = []; if(!isDefined(self.nav_replan)) self.nav_replan = 0; if(!isDefined(self.nav_tries)) self.nav_tries = 0; if(!isDefined(self.nav_crouch)) self.nav_crouch = false;
	theirs = []; for(i = p.nav_i; i < p.nav_path.size && i < p.nav_i + 40; i++) theirs[p.nav_path[i]] = true;
	line[0] = p.origin; for(i = p.nav_i; i < p.nav_path.size && i < p.nav_i + 14; i++) line[line.size] = level.nav_o[p.nav_path[i]]; // the way they are about to take: another waypoint right next to it is no place to wait either
	a = undefined; if(isDefined(self.nav_from) && distance(self.origin, self.nav_seen) < 60) a = self.nav_from; if(!isDefined(a)) a = self whereAmI(); if(!isDefined(a)) return false;
	if(blocks(self.origin, level.nav_o[a], p.origin)) // they stand between us and it: start from another end of a link we are on
		for(l = 0; l < level.nav_n[a]; l++) { m = level.nav_to[a][l]; if(self beside(level.nav_o[a], level.nav_o[m]) && !blocks(self.origin, level.nav_o[m], p.origin)) { a = m; break; } }
	q[0] = a; from[a] = -1; end = -1; near = -1; n = 1; if(!isDefined(theirs[a]) && distance(level.nav_o[a], p.origin) > 60) { if(offLine(line, level.nav_o[a])) end = a; else near = a; }
	for(h = 0; h < n && h < 70 && end < 0; h++)
	{
		u = q[h];
		for(l = 0; l < level.nav_n[u]; l++)
		{
			m = level.nav_to[u][l]; if(isDefined(from[m]) || distance(level.nav_o[m], p.origin) < 50 || passes(level.nav_o[u], level.nav_o[m], p.origin)) continue;
			from[m] = u; q[n] = m; n++; if(!isDefined(theirs[m])) { if(offLine(line, level.nav_o[m])) { end = m; break; } if(near < 0) near = m; }
		}
	}
	if(end < 0) end = near; if(end < 0) return false;
	len = 0; for(m = end; m >= 0; m = from[m]) len++; for(m = end; m >= 0; m = from[m]) { len--; route[len] = m; }
	if(getCvarInt("codbots_navlog") > 0) logPrint("NAV;giveway;" + self getEntityNumber() + ";to " + p getEntityNumber() + ";" + self.origin + ";" + route.size + " back to " + level.nav_o[end] + "\n");
	self notify("nav_plan"); self setOff(route); self.nav_i = 0; self.nav_final = undefined; self.nav_prev = self.origin; self.nav_from = undefined;
	self.nav_rank = rank(p); self.nav_yield = p; self.nav_yieldat = self.origin; self.nav_yielduntil = getTime() + 9000;
	return true;
}
// Is o more than a body's width away from this line?
offLine(line, o)
{
	for(i = 1; i < line.size; i++)
	{
		a = line[i - 1]; b = line[i]; if(o[2] - a[2] > 60 || a[2] - o[2] > 60) continue; a = (a[0], a[1], 0); v = (b[0], b[1], 0) - a; len = distance((0,0,0), v); if(len < 1) continue;
		k = vectorDot((o[0], o[1], 0) - a, v) / (len * len); if(k < 0) k = 0; if(k > 1) k = 1; if(distance(a + maps\mp\_utility::vectorScale(v, k), (o[0], o[1], 0)) < 38) return false;
	}
	return true;
}
// Standing aside. True while there is still someone to wait for.
standAside()
{
	p = self.nav_yield; gone = (!isDefined(p) || !isPlayer(p) || p.sessionstate != "playing" || !isDefined(p.nav_state) || p.nav_state != "moving");
	if(!gone) gone = (!comesAt(p, self) && distance(p.origin, self.nav_yieldat) > 90); // past us, or gone another way
	if(!gone && getTime() < self.nav_yielduntil) return true;
	self.nav_yield = undefined; self.nav_rank = undefined; return false;
}
// Not getting anywhere. Wait for a player to pass, then try to get round or over, then look for another way.
unstick(t, edge)
{
	self.nav_still++; self.nav_stuckcount++; now = getTime();
	p = self playerAhead(t);
	if(getCvarInt("codbots_navlog") > 0) { e = "start"; if(isDefined(edge)) e = edge; w = "wall"; if(isDefined(p)) w = "player"; if(isDefined(p) && isDefined(p.nav_state)) { x = "0"; if(comesAt(p, self)) x = "1"; y = "0"; if(isDefined(p.nav_yield)) y = "1"; w = w + " " + p getEntityNumber() + " " + p.nav_state + " comes " + x + " yields " + y + " rank " + rank(p) + " mine " + rank(self) + " at " + (int)p.origin[0] + " " + (int)p.origin[1] + " " + (int)p.origin[2]; } logPrint("NAV;stuck;" + self getEntityNumber() + ";" + e + ";" + w + ";" + self.nav_still + ";" + self.origin + "\n"); }
	if(isDefined(p) && distance(self.origin, self.nav_goal) < 60) // someone is on our destination: next to them will do
	{
		self.nav_yield = undefined; self.nav_rank = undefined; // no use stepping aside from here
		self press(0); self.nav_state = "arrived"; self notify("nav_arrived"); return false;
	}
	if(isDefined(p) && (self.nav_still == 1 || !isDefined(self.nav_other))) { self.nav_other = p; self.nav_otherpos = p.origin; }
	if(isDefined(p) && self.nav_still == 1) { self.nav_wait = now + 600; return true; }
	if(!isDefined(p) && self.nav_still == 1) { self.nav_hop = now + 500; return true; }
	if(isDefined(p) && self.nav_still >= 2 && idles(p, self)) // a teammate doing nothing makes room, but do not go on asking for ever
	{
		if(!isDefined(self.nav_asked) || now - self.nav_asked > 20000) self.nav_asked = now;
		if(now - self.nav_asked < 6000 && p giveWay(self)) { self.nav_still = 1; self.nav_wait = now + 500; return true; }
	}
	if(isDefined(p) && self.nav_still >= 2 && comesAt(p, self))
	{
		if(goesFirst(p, self)) { if(self giveWay(p)) return true; }
		else if(!isDefined(self.nav_patience) || now - self.nav_patience > 20000) self.nav_patience = now;
		if(!goesFirst(p, self) && now - self.nav_patience < 7000) { self.nav_still = 1; self.nav_wait = now + 300; return true; } // they will make room
	}
	if(!isDefined(p) && self.nav_still == 2 && self.nav_wedged && self getStance() == "stand") { self.nav_duck = now + 1200; self.nav_hop = 0; return true; } // has not moved at all: crouch out of it
	if(self.nav_still == 2) { self.nav_side = 60; if(randomInt(2) == 0) self.nav_side = -60; self.nav_sideuntil = now + 450; self.nav_hop = now + 450; return true; }
	if(isDefined(p) && self.nav_still == 3 && randomInt(100) < 60) // face to face: one of us has to back off
	{
		self.nav_side = 180; self.nav_sideuntil = now + 500 + randomInt(900);
		return true;
	}
	if(!isDefined(p) && self.nav_still == 3 && self.nav_tries > 0) // wedged: jump about in some other direction
	{
		self.nav_side = 90 + randomInt(180); self.nav_sideuntil = now + 900; self.nav_hop = now + 900; if(randomInt(2) == 0) { self.nav_hop = 0; self.nav_duck = now + 900; } // jumping, or crouching out of it
		return true;
	}
	if(isDefined(p) && (!isDefined(self.nav_other) || p != self.nav_other || distance(p.origin, self.nav_otherpos) > 20))
	{
		self.nav_still = 1; self.nav_other = p; self.nav_otherpos = p.origin; // they are moving too: give it another try
		self.nav_side = 75; if(randomInt(2) == 0) self.nav_side = -75; self.nav_sideuntil = now + 400;
		return true;
	}
	if(isDefined(edge))
	{
		self.nav_block[edge] = now + 20000;
		if(isDefined(p)) // someone is standing there: avoid the whole spot, longer each time
		{
			z = undefined;
			for(i = 0; i < self.nav_zone.size; i++) if(self.nav_zone[i]["until"] < now || distance(self.nav_zone[i]["o"], p.origin) < 60) { z = i; break; }
			if(!isDefined(z)) z = self.nav_zone.size; if(z > 5) z = randomInt(6);
			self.nav_zone[z]["o"] = p.origin; self.nav_zone[z]["until"] = now + 90000; // long enough to finish a detour
		}
	}
	else if(self.nav_path.size > self.nav_i) self.nav_badstart[self.nav_path[self.nav_i]] = now + 20000;
	self.nav_tries++;
	limit = 5; if(isDefined(p)) limit = 9;
	if(self.nav_tries > limit) { self press(0); self.nav_state = "failed"; self notify("nav_failed"); return false; }
	self press(0); self thread plan();
	return false;
}
playerAhead(t)
{
	players = getEntArray("player", "classname"); dir = vectorNormalize((t[0], t[1], 0) - (self.origin[0], self.origin[1], 0));
	for(i = 0; i < players.size; i++)
	{
		p = players[i]; if(p == self || p.sessionstate != "playing") continue;
		v = p.origin - self.origin;
		if(distance(p.origin, self.origin) < 60 && vectorDot((v[0], v[1], 0), dir) > 10) return p;
	}
	return undefined;
}
press(bits) { x = 0; if(isDefined(self.nav_extra)) x = self.nav_extra; self maps\mp\gametypes\_codbots::setInput(bits + x); } // nav_extra: fire, sights, weapon
