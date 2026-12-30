// CodBots teamwork: call-outs between teammates, loose pairs, and what people on the team say with the game's own voice messages.
// Not in Deathmatch. Walking and fighting stay with _codbots_nav and _codbots_fight.
//
//   codbots_teamwork   0-100, one of the controls in _codbots_skill.gsc, so blank means: as the difficulty says. 0 switches all of it off
//   codbots_voice 1    bots say it when they call something out, and answer you. 0: they do the same, but in silence
//
// Fairness rule, as in combat: a call-out passes on only what the caller has seen or been hit by, as a rough place, a moment later, to
// those who are close enough to hear it, and it is forgotten after some ten seconds. The voice can be heard by everybody close by, so
// whoever has been called out by a bot can hear that, too.
//
//   bot.tm_lead    the one this bot keeps with               bot.tm_order  what somebody on the team has told it to do:
//   "follow" tm_who   "hold" around tm_at   "regroup" around tm_who for a while   "back" to somewhere behind them   "go" along tm_legs
init()
{
	g = getCvar("g_gametype"); level.tm_on = (g != "dm"); level.tm_pairs = (g == "tdm"); level.tm_calls = []; level.tm_told = []; level.tm_voice["axis"] = 0; level.tm_voice["allies"] = 0; level.tm_stamp = randomInt(1000000) + 1;
	if(getCvar("codbots_voice") == "") setCvar("codbots_voice", "1");
	if(level.tm_on) level thread run(); // pairs only in Team Deathmatch: the other modes have their own reasons to go together
}
note(msg) { if(getCvarInt("codbots_navlog") > 0) logPrint("TM;" + msg + "\n"); }
players() { return getEntArray("player", "classname"); }
side(p) { if(isDefined(p.pers["team"])) return p.pers["team"]; return "none"; }
roll(percent) { return (randomInt(100) < percent); }
alive(p) { return (isDefined(p) && isPlayer(p) && p.sessionstate == "playing" && !(level.cb_bel && isDefined(p.god) && p.god)); }
thinks(p) { return (isDefined(p.codbot) && isDefined(p.cb_ver) && isDefined(p.s)); } // a bot that has begun to think
eye(p) { h = 60; s = p getStance(); if(s == "crouch") h = 40; if(s == "prone") h = 12; return p.origin + (0,0,h); }
abs(v) { if(v < 0) return 0 - v; return v; }

run()
{
	n = 0;
	for(;;)
	{
		wait 0.1; now = getTime(); n++; if(level.tm_calls.size > 0) deliver(now);
		if(n % 2 == 0) trails(); if(n % 5 != 0) continue; p = players();
		for(i = 0; i < p.size; i++)
		{
			if(maps\mp\gametypes\_codbots_skill::isHuman(p[i])) { if(!isDefined(p[i].tm_ears) || p[i].tm_ears != level.tm_stamp) p[i] thread listen(); continue; }
			if(isDefined(p[i].tm_order) && !(p[i] stillOn(now))) p[i] release();
		}
		if(n % 10 == 0 && isDefined(level.nav_ready) && level.nav_ready && level.tm_pairs) { mates("axis"); mates("allies"); }
	}
}
newLife()
{
	self.tm_order = undefined; self.tm_who = undefined; self.tm_lead = undefined; self.tm_will = undefined; self.tm_dest = undefined; self.tm_rest = undefined; self.tm_goal = undefined; self.tm_react = undefined; self.tm_wait = undefined; self.tm_turn = 0; self.tm_look = 0;
	self.tm_fails = 0; self.tm_lag = undefined; self.tm_tongue = 0; self.tm_halt = 0; self.tm_again = 0; self.tm_stood = undefined; self.tm_settled = undefined; self.tm_covered = false; self.tm_start = 0; self.tm_from = undefined; self.tm_helps = undefined; if(isDefined(self.tm_taste)) { self.nav_taste = self.tm_taste; self.tm_taste = undefined; }
}

// Where somebody has walked whom bots keep with, a point every hundred units or so, and the waypoint to go there from. Going after them on
// their own way is surer than looking for a way to a place beside them, which may be behind a hedge.
trails()
{
	p = players();
	for(i = 0; i < p.size; i++)
	{
		if(!isDefined(p[i].tm_trail) || p[i].sessionstate != "playing" || !(p[i] isOnGround())) continue; l = p[i].tm_trail; n = l.size; o = p[i].origin; if(n > 0 && distance(l[n - 1]["o"], o) < 100) continue;
		w = undefined; if(n > 0) w = closest(l[n - 1]["w"], o); if(!isDefined(w) || distance(level.nav_o[w], o) > 200) w = cellNear(o); if(!isDefined(w) || distance(level.nav_o[w], o) > 400) continue;
		if(!(maps\mp\gametypes\_codbots_nav::open(level.nav_o[w], o))) { if(distance(level.nav_o[w], o) > 200) continue; o = level.nav_o[w]; }
		if(n >= 12) { for(k = 1; k < n; k++) l[k - 1] = l[k]; n--; } l[n]["o"] = o; l[n]["w"] = w; p[i].tm_trail = l; p[i].tm_steps++;
	}
}
// Of the waypoints a few links round w the one closest to o
closest(w, o)
{
	list[0] = w; seen[w] = true; best = w; bd = distance(level.nav_o[w], o);
	for(i = 0; i < list.size && list.size < 36; i++) for(k = 0; k < level.nav_n[list[i]] && list.size < 36; k++) { m = level.nav_to[list[i]][k]; if(isDefined(seen[m]) || m >= level.nav_inside) continue; seen[m] = true; list[list.size] = m; d = distance(level.nav_o[m], o); if(d < bd) { bd = d; best = m; } }
	return best;
}

// ---- voice ----
// The game's own voice messages: heard by everybody close by, read by the team. One of a team at a time.
say(menu, n, gap)
{
	now = getTime(); t = side(self); if(getCvarInt("codbots_voice") < 1 || self.sessionstate != "playing" || isDefined(self.awe_weaponselectmsg) || (t != "axis" && t != "allies") || now < level.tm_voice[t]) return;
	level.tm_voice[t] = now + gap; self notify("menuresponse", game["menu_" + menu], n);
}

// ---- call-outs ----
// Called by combat with an enemy in view, and when hit by somebody who is not. Not everybody thinks of it every time.
sees(t, now) { if(level.tm_on && now >= self.tm_tongue) self tell(t, t.origin, "seen", now); }
hit(now) { if(level.tm_on && now >= self.tm_tongue && isDefined(self.f_hurtpos)) self tell(undefined, self.f_hurtpos, "hit", now); }
tell(t, pos, how, now)
{
	self.tm_tongue = now + 3000; if(!isDefined(self.s) || self.s["teamwork"] < 1) return; key = side(self) + "x"; if(isDefined(t)) key = side(self) + t getEntityNumber();
	if(isDefined(level.tm_told[key]) && now - level.tm_told[key] < 7000) return; if(!roll(35 + self.s["teamwork"] * 0.6)) return;
	level.tm_told[key] = now; call(self, t, maps\mp\gametypes\_codbots_fight::roughly(pos, self.origin, 0.08), how, now); self say("quickstatements", "1", 12000);
}
call(by, t, pos, how, now) { c["by"] = by; c["t"] = t; c["pos"] = pos; c["how"] = how; c["team"] = side(by); c["at"] = now + 500 + randomInt(700); level.tm_calls[level.tm_calls.size] = c; }
deliver(now)
{
	l = level.tm_calls; level.tm_calls = []; for(i = 0; i < l.size; i++) { if(now < l[i]["at"]) level.tm_calls[level.tm_calls.size] = l[i]; else heardOf(l[i], now); }
}
// Those close enough turn an eye that way. One comes to help, or two if they work together well, best the one who keeps with the caller.
heardOf(c, now)
{
	if(!isDefined(c["by"]) || !isPlayer(c["by"])) return; if(isDefined(c["t"]) && !alive(c["t"])) return; // they have got them already, everybody could read that
	p = players(); list = []; there = 0; sum = 0; ears = 0;
	for(i = 0; i < p.size; i++)
	{
		if(p[i] == c["by"] || !thinks(p[i]) || !alive(p[i]) || side(p[i]) != c["team"] || distance(p[i].origin, c["by"].origin) > 2000 || p[i].s["teamwork"] < 1) continue;
		if(isDefined(p[i].tm_helps) && now - p[i].tm_helps < 9000 && distance(p[i].tm_helpat, c["pos"]) < 700) there++;
		if(p[i].f_visible || (isDefined(p[i].f_last) && now - p[i].f_lasttime < 4000) || (!together(p[i], c["by"]) && !roll(30 + p[i].s["teamwork"] * 0.7))) continue; ears++;
		if(distance(p[i].origin, c["pos"]) < 1500) { p[i].f_heardtime = now; p[i].f_heard = c["pos"]; } // as if they had heard a shot there
		if(p[i] canHelp(c["pos"])) { list[list.size] = p[i]; sum = sum + p[i].s["teamwork"]; }
	}
	if(list.size == 0) { note("call;" + c["how"] + ";" + ears + " heard it;nobody to come"); return; }
	want = 1; if(roll(sum / list.size - 20)) want = 2; want = want - there; sent = 0;
	while(sent < want)
	{
		best = undefined; bd = 1000000; for(i = 0; i < list.size; i++) { if(isDefined(list[i].tm_helps) && list[i].tm_helps == now) continue; d = distance(list[i].origin, c["pos"]); if(together(list[i], c["by"])) d = d - 700; if(d < bd) { bd = d; best = list[i]; } }
		if(!isDefined(best)) break; best helpAt(c["pos"], now, sent, c["by"].origin); sent++;
	}
	note("call;" + c["how"] + ";" + ears + " heard it;" + sent + " sent;" + there + " there already");
}
together(a, b) { return ((isDefined(a.tm_lead) && a.tm_lead == b) || (isDefined(b.tm_lead) && b.tm_lead == a)); }
canHelp(pos)
{
	if(!level.nav_ready || getCvarInt("codbots_patrol") < 1 || isDefined(self.codbot_hold) || isDefined(self.codbot_busy) || isDefined(self.cb_perch) || self.cb_role == "sniper" || isDefined(self.nav_climb) || self busyHands()) return false;
	d = distance(self.origin, pos); if(d > 1700 || d < 80 || self.health < 40) return false; if(isDefined(self.tm_order) && !(self worth(pos))) return false;
	if(maps\mp\gametypes\_codbots_goal::active() && (self maps\mp\gametypes\_codbots_goal::holds() || !(self maps\mp\gametypes\_codbots_goal::worth(pos)))) return false; return true;
}
// Planting, defusing, picking something up, carrying it, running away: not to be disturbed.
busyHands() { return (isDefined(self.sd_work) || isDefined(self.re_work) || (isDefined(self.re_job) && self.re_job == "carry") || isDefined(self.bel_flee)); }
// From here on it is as if they had seen somebody disappear there themselves, only that nobody throws a grenade on hearsay.
helpAt(pos, now, nth, from)
{
	self.tm_helps = now; self.tm_helpat = pos; self.f_target = undefined; self.f_visible = false; self.f_last = pos; self.f_lasttime = now - 800; self.f_vel = (0,0,0); self.f_guess = undefined; self.f_height = 40; self.f_mode = "hunt"; self.f_modetime = now; self.f_tossed = true; self.f_blind = 0; self.f_plan = "none";
	self.f_go = "chase"; if(distance(self.origin, pos) > 500 && (nth > 0 || roll(self.s["tactics"] - 25))) self.f_go = "flank";
	how = self.f_go; if(isDefined(from) && distance(self.origin, from) < 900) { w = self fireSpot(pos); if(isDefined(w)) { how = "fire"; self.f_mode = "chase"; self maps\mp\gametypes\_codbots_nav::moveToWaypoint(w); } } // close to the caller: two pairs of eyes are better than going round alone
	note("help;" + self getEntityNumber() + ";" + (int)distance(self.origin, pos) + " away;" + how);
}
// A place close by from where somebody at pos could be seen. Undefined if there is none.
fireSpot(pos)
{
	w = cellNear(self.origin); if(!isDefined(w)) return undefined; list[0] = w; seen[w] = true; best = undefined; bd = 700; looks = 0;
	for(i = 0; i < list.size && list.size < 40; i++) for(k = 0; k < level.nav_n[list[i]] && list.size < 40; k++) { m = level.nav_to[list[i]][k]; if(isDefined(seen[m]) || m >= level.nav_inside || distance(level.nav_o[m], self.origin) > 650) continue; seen[m] = true; list[list.size] = m; }
	for(i = 0; i < list.size && looks < 16; i++)
	{
		o = level.nav_o[list[i]]; d = distance(o, self.origin); e = distance(o, pos); if(d >= bd || e < 250 || e > 1700 || self claimed(o, 70)) continue;
		looks++; if(maps\mp\gametypes\_codbots_sight::clear(o + (0,0,60), pos + (0,0,45), self)) { bd = d; best = list[i]; }
	}
	return best;
}

// ---- loose pairs ----
// Where there is no objective to keep a team together, two bots, or three if one would be left over, go the same way. Who does is
// settled anew in every life: all of them at teamwork 100, half of them at 50. Snipers stay on their own.
pairs(p) { return (thinks(p) && alive(p) && p.cb_role != "sniper" && !isDefined(p.cb_perch) && !isDefined(p.codbot_hold) && !isDefined(p.codbot_busy) && !isDefined(p.tm_order) && getCvarInt("codbots_patrol") > 0); }
mates(team)
{
	p = players(); l = []; for(i = 0; i < p.size; i++) { if(side(p[i]) != team || !isDefined(p[i].codbot)) continue; if(!pairs(p[i])) { if(isDefined(p[i].tm_lead)) p[i] alone(); continue; } if(!isDefined(p[i].tm_will)) p[i].tm_will = roll(p[i].s["teamwork"]); if(p[i].tm_will) l[l.size] = p[i]; else if(isDefined(p[i].tm_lead)) p[i] alone(); }
	for(i = 0; i < l.size; i++) if(isDefined(l[i].tm_lead) && (!isDefined(l[i].tm_lead.tm_will) || !pairs(l[i].tm_lead) || side(l[i].tm_lead) != team || isDefined(l[i].tm_lead.tm_lead) || distance(l[i].origin, l[i].tm_lead.origin) > 2300)) l[i] alone(); // lost them: with whoever is close, then
	for(i = 0; i < l.size; i++) { with[i] = 0; for(k = 0; k < l.size; k++) if(isDefined(l[k].tm_lead) && l[k].tm_lead == l[i]) with[i]++; }
	for(i = 0; i < l.size; i++)
	{
		if(isDefined(l[i].tm_lead) || with[i] > 0) continue; best = -1; bd = 1700;
		for(pass = 0; pass < 2 && best < 0; pass++) for(k = 0; k < l.size; k++) // somebody who is alone, or else a pair
		{
			if(k == i || isDefined(l[k].tm_lead) || with[k] != pass) continue; d = distance(l[i].origin, l[k].origin); if(d < bd) { bd = d; best = k; }
		}
		if(best < 0) continue; a = i; b = best; if(with[b] == 0 && l[a].s["aggression"] > l[b].s["aggression"]) { a = best; b = i; } // the bolder one goes first
		l[a].tm_lead = l[b]; with[b]++; l[a].tm_goal = undefined; l[a].tm_dest = undefined; l[a].tm_rest = undefined; l[a].tm_react = undefined; if(!l[a].f_visible && l[a].nav_state == "moving" && !isDefined(l[a].nav_climb)) l[a] letGo(); note("pair;" + l[a] getEntityNumber() + ";goes with " + l[b] getEntityNumber() + ";" + (int)distance(l[a].origin, l[b].origin) + " apart");
	}
}
alone() { self.tm_lead = undefined; self.tm_dest = undefined; self.tm_rest = undefined; self.tm_goal = undefined; self.tm_react = undefined; if(isDefined(self.tm_taste)) { self.nav_taste = self.tm_taste; self.tm_taste = undefined; } }
// Before the first one goes on to another place: are the others still on their way here? Not for ever, though.
lags(now)
{
	if(!level.tm_on || !isDefined(self.tm_will) || !self.tm_will || isDefined(self.tm_lead)) return false; p = players(); far = false;
	for(i = 0; i < p.size; i++) if(p[i] != self && alive(p[i]) && isDefined(p[i].tm_lead) && p[i].tm_lead == self && distance(p[i].origin, self.origin) > 430) far = true;
	if(!far) { self.tm_lag = undefined; return false; } if(!isDefined(self.tm_lag)) self.tm_lag = now + 5000; if(now < self.tm_lag) return true;
	if(now > self.tm_lag + 3000) self.tm_lag = undefined; return false;
}
underway(l) { return ((l.nav_state == "moving" || l.nav_state == "planning") && isDefined(l.nav_goalwp)); }
pairCheck()
{
	now = getTime(); if(now < self.tm_turn) return; self.tm_turn = now + 300; l = self.tm_lead; if(!alive(l)) { self alone(); return; } d = distance(self.origin, l.origin);
	if(l.f_visible && d > 450 && self.nav_state != "planning" && (!isDefined(self.tm_goal) || self.tm_goal != -2)) { self.tm_goal = undefined; self letGo(); return; } // they have met somebody
	if(underway(l) && !l.f_visible && isDefined(self.tm_goal) && self.tm_goal != l.nav_goalwp) // off to another place
	{
		if(!isDefined(self.tm_react)) { self.tm_react = now + 200 + randomInt(700); return; } if(now < self.tm_react) return; self.tm_react = undefined; self.tm_goal = undefined; self letGo(); return;
	}
	self.tm_react = undefined;
	if(self.nav_state == "moving" && isDefined(self.nav_goal) && d > 550 && underway(l) && distance(self.origin, self.nav_goal) + 350 < distance(l.origin, self.nav_goal) && now > self.tm_halt) // far ahead: let them come up
	{
		self.tm_halt = now + 9000; self letGo(); self.tm_dest = self.origin; self.tm_goal = l.nav_goalwp; self.nav_state = "arrived"; self.tm_rest = now + 4000;
	}
	else if(isDefined(self.tm_rest) && self.tm_rest < self.tm_halt && d < 350) self.tm_rest = now;
}
letGo() { if(self.nav_state == "moving" || self.nav_state == "planning" || self.nav_state == "arrived") self maps\mp\gametypes\_codbots_nav::stopMoving(); self.tm_dest = undefined; self.tm_rest = undefined; self.codbot_pause = undefined; self.codbot_paused = undefined; self.codbot_yaw = undefined; }
// Keeping with somebody: to a place beside the one they are going to, by the streets they like. False: nothing to do, patrol.
pair()
{
	now = getTime(); l = self.tm_lead; if(!alive(l)) { self alone(); return false; } if(self failed(now)) { if(self.tm_fails >= 3) { self.tm_will = false; self alone(); return false; } return true; }
	if(isDefined(self.tm_dest) && (self.nav_state == "idle" || (!isDefined(self.tm_rest) && distance(self.origin, self.tm_dest) > 70))) { self.tm_dest = undefined; self.tm_rest = undefined; }
	if(isDefined(self.tm_dest))
	{
		if(!isDefined(self.tm_rest)) { self.tm_rest = now + 12000; self.tm_look = 0; self.tm_fails = 0; } // until they set out again, see pairCheck()
		self watch(l.origin, now); if(now < self.tm_rest) return true; self.tm_dest = undefined; self.tm_rest = undefined;
	}
	if(underway(l)) { g = l.nav_goalwp; self.tm_goal = g; near = 120; }
	else
	{
		self.tm_goal = -1; if(l.f_visible) self.tm_goal = -2; if(distance(self.origin, l.origin) < 450) { self.tm_dest = self.origin; self.nav_state = "arrived"; self.nav_crouch = false; return true; }
		g = cellNear(l.origin); near = 110;
	}
	if(!isDefined(g)) return false; w = beside(g, level.nav_o[g], near, 420, self.origin); if(!isDefined(w)) return false;
	if(!isDefined(self.tm_taste)) { if(!isDefined(self.nav_taste)) for(i = 0; i < 16; i++) self.nav_taste[i] = 1 + randomFloat(0.35); self.tm_taste = self.nav_taste; } if(isDefined(l.nav_taste)) self.nav_taste = l.nav_taste;
	self.tm_dest = level.nav_o[w]; self maps\mp\gametypes\_codbots_nav::moveToWaypoint(w); return true;
}
// Did the last walk come to nothing? True while there is something to wait for.
failed(now)
{
	if(self.nav_state != "failed") return false; self.tm_dest = undefined; self.tm_rest = undefined;
	if(!isDefined(self.tm_wait)) { self.tm_wait = now + 300 + randomInt(400); self.tm_fails++; return true; } if(now < self.tm_wait) return true; self.tm_wait = undefined; self.nav_state = "idle"; return false;
}

// ---- places ----
// The waypoint for the spot somebody stands on, by the table that route finding uses, or else the closest one.
cellNear(o) { w = cellAt(o); if(isDefined(w)) return w; return maps\mp\gametypes\_codbots_bel::wayNear(o); }
cellAt(o)
{
	x = maps\mp\gametypes\_codbots_nav::floorTo(o[0] + 8, 64); y = maps\mp\gametypes\_codbots_nav::floorTo(o[1] + 8, 64); z = maps\mp\gametypes\_codbots_nav::floorTo(o[2] + 14, 48);
	for(i = 0; i < 3; i++) { h = z; if(i == 1) h = z - 1; if(i == 2) h = z + 1; w = level.nav_cell[x + "_" + y + "_" + h]; if(isDefined(w) && w < level.nav_inside) return w; }
	return undefined;
}
// Of the waypoints a few links round w the one closest to want, no closer to o than near and no farther than far, that nobody else has taken.
beside(w, o, near, far, want)
{
	list[0] = w; seen[w] = true; best = undefined; bs = 1000000;
	for(i = 0; i < list.size && list.size < 40; i++) for(k = 0; k < level.nav_n[list[i]] && list.size < 40; k++) { m = level.nav_to[list[i]][k]; if(isDefined(seen[m]) || m >= level.nav_inside || distance(level.nav_o[m], o) > far) continue; f = level.nav_f[list[i] + "_" + m]; if(isDefined(f) && f >= 4) continue; seen[m] = true; list[list.size] = m; }
	for(i = 0; i < list.size; i++) { q = level.nav_o[list[i]]; d = distance(q, o); if(d < near || level.nav_r[list[i]] < 13) continue; s = distance(q, want) * 0.5 + randomInt(120); if(s < bs && !(self claimed(q, 90))) { bs = s; best = list[i]; } }
	if(!isDefined(best) && list.size > 1) best = list[list.size - 1]; return best;
}
claimed(o, room)
{
	p = players(); for(i = 0; i < p.size; i++) if(p[i] != self && p[i].sessionstate == "playing" && side(p[i]) == side(self) && (distance(p[i].origin, o) < room * 0.6 || (isDefined(p[i].tm_dest) && distance(p[i].tm_dest, o) < room))) return true;
	return false;
}
// A place behind something, between near and far from o, in the direction yaw give or take wide degrees.
coverBy(o, near, far, yaw, wide)
{
	best = undefined; bs = 1000000;
	for(i = 0; i < level.nav_cover.size; i++)
	{
		c = level.nav_cover[i]; if((c["full"] == 0 && c["low"] == 0) || c["w"] >= level.nav_inside) continue; d = distance(c["o"], o); if(d < near || d > far || abs(c["o"][2] - o[2]) > 140) continue;
		if(wide < 180) { a = vectorToAngles(c["o"] - o); if(abs(maps\mp\gametypes\_codbots_nav::wrap(a[1] - yaw)) > wide) continue; }
		s = randomInt(250) + d * 0.5 + distance(self.origin, c["o"]) * 0.4; if(s < bs && !(self claimed(c["o"], 80))) { bs = s; best = c; }
	}
	return best;
}
// Set out for one of the places behind something between near and far from o, whichever is closest on foot. False if there is none.
shelter(o, near, far, reach)
{
	spots = []; lows = []; m = 0; n = level.nav_cover.size; if(n == 0) return false; s = randomInt(n);
	for(i = 0; i < n && m < 10; i++)
	{
		j = (s + i) % n; c = level.nav_cover[j]; if((c["full"] == 0 && c["low"] == 0) || c["w"] >= level.nav_inside || isDefined(spots[c["w"]])) continue; d = distance(c["o"], o); if(d < near || d > far || abs(c["o"][2] - o[2]) > 90 || self claimed(c["o"], 80)) continue;
		spots[c["w"]] = j; lows[c["w"]] = (c["low"] > c["full"]); m++;
	}
	if(m == 0) return false; self.tm_dest = undefined; self.tm_covered = true; self.tm_open = true; self maps\mp\gametypes\_codbots_nav::hideIn(spots, lows, reach); self found(); return true;
}
found() { if(!isDefined(self.tm_open) || !isDefined(self.nav_goal)) return; self.tm_open = undefined; self.tm_dest = self.nav_goal; }
// Look away from the others: that is where nobody else is looking.
watch(o, now)
{
	if(now >= self.tm_look)
	{
		self.tm_look = now + 1500 + randomInt(2500); self.tm_yaw = self maps\mp\gametypes\_codbots::bestView();
		if(roll(65) && distance(o, self.origin) > 20) { a = vectorToAngles(self.origin - o); e = eye(self); bv = -1; for(i = 0; i < 4; i++) { y = a[1] + randomInt(150) - 75; f = anglesToForward((0, y, 0)); t = bulletTrace(e, e + (f[0] * 2500, f[1] * 2500, 0), false, self); if(t["fraction"] > bv) { bv = t["fraction"]; self.tm_yaw = y; } } }
	}
	self maps\mp\gametypes\_codbots_nav::look(self.tm_yaw, 0, 9);
}

// ---- what people say ----
// The voice messages of somebody on the team, from the game's own menus. The game lets nobody say more than one every two seconds.
listen()
{
	self endon("disconnect"); self.tm_ears = level.tm_stamp; quiet = 0;
	for(;;)
	{
		self waittill("menuresponse", menu, response); now = getTime();
		if(!isDefined(menu) || !isDefined(response) || now < quiet || self.sessionstate != "playing" || (side(self) != "axis" && side(self) != "allies")) continue;
		if(menu == game["menu_quickcommands"]) { quiet = now + 2000; self thread orders(response); } else if(menu == game["menu_quickstatements"]) { quiet = now + 2000; self thread states(response); }
	}
}
// Where are they looking? At an enemy they can see close to the middle of the screen, or else at what is there.
lookAt()
{
	e = eye(self); a = self.angles; p = players(); best = undefined; bo = 9;
	for(i = 0; i < p.size; i++)
	{
		if(p[i] == self || !alive(p[i]) || side(p[i]) == side(self) || distance(p[i].origin, self.origin) > level.fo_far) continue; v = vectorToAngles(p[i].origin + (0,0,40) - e); off = abs(maps\mp\gametypes\_codbots_nav::wrap(v[1] - a[1])); if(off >= bo) continue;
		if(maps\mp\gametypes\_codbots_sight::clear(e, p[i].origin + (0,0,42), self) || maps\mp\gametypes\_codbots_sight::clear(e, p[i].origin + (0,0,60), self)) { bo = off; best = p[i]; }
	}
	if(isDefined(best)) return best.origin;
	far = 0; f0 = anglesToForward((0, a[1], 0)); pitch = maps\mp\gametypes\_codbots_nav::wrap(a[0]);
	for(i = 0; i < 4; i++) // the ground may rise or fall away in front of them
	{
		f = anglesToForward((pitch - i * 5, a[1], 0)); t = bulletTrace(e, e + maps\mp\_utility::vectorScale(f, 2200), false, self); d = t["fraction"] * 2200; if(d > far + 150) { far = d; f0 = f; } if(far > 700) break;
	}
	for(i = 0; i < 6; i++) // out at sea or up in the air there is nobody to be sent to: the farthest point on that line that one can walk to
	{
		o = e + maps\mp\_utility::vectorScale(f0, (far - 40) * (1 - i * 0.16)); t = bulletTrace(o, o - (0,0,600), false, self); o = t["position"]; w = cellNear(o); if(isDefined(w) && distance(level.nav_o[w], o) < 260) return o;
	}
	return self.origin;
}
states(r)
{
	now = getTime();
	if(r == "1" || r == "6") { note("said;" + self getEntityNumber() + ";enemy spotted"); call(self, undefined, maps\mp\gametypes\_codbots_fight::roughly(self lookAt(), self.origin, 0.05), "told", now); }
	if(r == "7") { l = self those(100000, 3); if(!isDefined(self.tm_trail)) { self.tm_trail = []; self.tm_steps = 0; } for(i = 0; i < l.size; i++) { l[i] take("regroup", self, self.origin, now); l[i].tm_slot = i; } note("said;" + self getEntityNumber() + ";need reinforcements;" + l.size); if(l.size > 0) l[0] thread answer("3"); }
}
orders(r)
{
	now = getTime(); at = self lookAt(); l = []; what = ""; if((r == "1" || r == "8") && !isDefined(self.tm_trail)) { self.tm_trail = []; self.tm_steps = 0; }
	if(r == "1") { what = "follow"; l = self those(1700, 100); }
	if(r == "2") { what = "go"; l = self those(1900, 100); if(self starts()) { for(i = 0; i < l.size; i++) if(isDefined(l[i].tm_order)) l[i] release(); note("said;" + self getEntityNumber() + ";move in;the whole team goes"); if(l.size > 0) l[0] thread answer("1"); return; } }
	if(r == "3") { what = "back"; l = self those(1700, 100); }
	if(r == "4") { self covers(at, now); return; }
	if(r == "5" || r == "6") { what = "go"; l = self those(1900, 100); }
	if(r == "7") { what = "hold"; l = self those(1700, 100); at = self.origin; }
	if(r == "8") { what = "regroup"; l = self those(100000, 100); }
	if(what == "") return; spot = at; if(what == "back") spot = self.origin;
	for(i = 0; i < l.size; i++)
	{
		l[i] take(what, self, spot, now); l[i].tm_slot = i; if(what == "back") l[i].tm_yaw0 = self.angles[1] + 180; if(what != "go") continue; l[i].tm_legs = []; l[i].tm_legs[0] = at;
		if(r == "2") continue; d = distance(self.origin, at); f = anglesToForward((0, self.angles[1], 0)); s = anglesToRight((0, self.angles[1], 0)); out = d * 0.45; if(out < 450) out = 450; if(out > 900) out = 900; if(r == "5") out = 0 - out;
		l[i].tm_legs[0] = self.origin + maps\mp\_utility::vectorScale(f, d * 0.55) + maps\mp\_utility::vectorScale(s, out); l[i].tm_legs[1] = at; l[i].nav_fear = at; // round it, not through it
	}
	note("said;" + self getEntityNumber() + ";" + what + ";" + r + ";" + l.size + " bots;" + (int)distance(self.origin, at) + " away"); if(l.size > 0) l[0] thread answer("1");
}
// In modes with rounds, "Move in!" is what attackers who are gathering wait for.
starts()
{
	if(level.sd_on && side(self) == game["attackers"] && level.sd_phase == "attack") { for(n = 0; n < level.sd_go.size; n++) level.sd_go[n] = true; return true; }
	if(level.re_on && side(self) == game["re_attackers"] && level.re_phase == "play") { for(n = 0; n < level.re_go.size; n++) level.re_go[n] = true; return true; }
	return false;
}
// The bots who can do something for this person, the closest first.
those(reach, most)
{
	p = players(); l = [];
	for(i = 0; i < p.size; i++)
	{
		if(!thinks(p[i]) || !alive(p[i]) || side(p[i]) != side(self) || p[i].s["teamwork"] < 1 || distance(p[i].origin, self.origin) > reach || isDefined(p[i].cb_perch) || isDefined(p[i].codbot_hold) || isDefined(p[i].codbot_busy) || p[i] busyHands()) continue;
		k = l.size; d = distance(p[i].origin, self.origin); while(k > 0 && distance(l[k - 1].origin, self.origin) > d) { l[k] = l[k - 1]; k--; } l[k] = p[i];
	}
	if(l.size <= most) return l; o = []; for(i = 0; i < most; i++) o[i] = l[i]; return o;
}
answer(n) { wait 0.6 + randomFloat(0.7); if(isDefined(self) && isPlayer(self)) { level.tm_voice[side(self)] = 0; self say("quickresponses", n, 3000); } }
take(what, who, at, now)
{
	self alone(); self.tm_order = what; self.tm_who = who; self.tm_at = at; self.tm_legs = undefined; self.tm_leg = 0; self.tm_slot = 0; self.tm_open = undefined; self.tm_step = -1; self.tm_snag = undefined; self.tm_from = undefined; self.tm_fails = 0; self.tm_wait = undefined; self.tm_start = now + 250 + randomInt(650); self.tm_idle = now; self.tm_whoat = who.origin; self.nav_fear = undefined;
	self.tm_again = 0; self.tm_stood = undefined; self.tm_settled = undefined; self.tm_covered = false;
	self.tm_until = now + 3600000; if(what == "regroup") self.tm_until = now + 45000; if(what == "back") self.tm_until = now + 25000; if(what == "go") self.tm_until = now + 60000;
	self.sd_dest = undefined; self.sd_rest = undefined; self.re_dest = undefined; self.re_rest = undefined; self.hq_dest = undefined; self.hq_rest = undefined; self.bel_dest = undefined; self.bel_rest = undefined; self.bel_open = undefined;
	if(!self.f_visible) self letGo();
}
release() { note("free;" + self getEntityNumber() + ";" + self.tm_order); self.tm_order = undefined; self.tm_who = undefined; self.tm_legs = undefined; self.nav_fear = undefined; self.tm_fails = 0; if(self.f_visible) { self.tm_dest = undefined; self.tm_rest = undefined; } else self letGo(); }
// Is there still a reason to do as they said? Not once they are dead, gone or on the other side, nor if nobody has touched the keys for a while.
stillOn(now)
{
	w = self.tm_who; if(!isDefined(w) || !isPlayer(w) || side(w) != side(self) || now > self.tm_until) return false; if(self.tm_order == "back" || self.tm_order == "go") return true;
	if(w.sessionstate != "playing") return false; if(self.tm_order == "hold") return true;
	if(distance(w.origin, self.tm_whoat) > 60) { self.tm_whoat = w.origin; self.tm_idle = now; } return (now - self.tm_idle < 90000);
}
// Fire at the place they are looking at, whoever can see it, to keep heads down.
covers(at, now)
{
	l = self those(1500, 100); n = 0;
	for(i = 0; i < l.size; i++)
	{
		if(l[i].f_visible) continue; e = eye(self); to = undefined;
		for(k = 0; k < 5 && !isDefined(to); k++) { q = e + maps\mp\_utility::vectorScale(at + (0,0,40) - e, 1 - k * 0.16); d = distance(eye(l[i]), q); if(d < 250 || d > 2500) continue; t = bulletTrace(eye(l[i]), q, false, l[i]); if(t["fraction"] > 0.93) to = q; } // or at least that way
		if(!isDefined(to)) continue;
		l[i] helpAt(to - (0,0,40), now, 0); l[i].f_go = "wait"; l[i].f_lasttime = now - 1000; l[i].f_blind = now + 600 + 2500 + randomInt(1500); l[i].f_blindpos = to; l[i].tm_helps = undefined; if(l[i].nav_state != "idle") l[i] letGo(); if(n == 0) l[i] thread answer("1"); n++;
	}
	level.tm_sent = n; note("said;" + self getEntityNumber() + ";suppressing fire;" + n + " of " + l.size + ";" + (int)distance(self.origin, at) + " away");
}

// ---- carrying it out ----
ordered() { return (level.tm_on && isDefined(self.tm_order)); }
anchor() { if(self.tm_order == "follow" || self.tm_order == "regroup") if(isDefined(self.tm_who) && isPlayer(self.tm_who)) return self.tm_who.origin; return self.tm_at; }
// Go after somebody who was last seen there? Only close to where we have been told to be.
worth(pos) { if(self.tm_order == "go") return false; return (distance(pos, self anchor()) < 650); }
check()
{
	self found(); now = getTime(); if(now < self.tm_turn) return; self.tm_turn = now + 200; if(now < self.tm_start) return; k = self.tm_order;
	if(k == "go") // no stop on the way round
	{
		if(self.nav_state == "moving" && isDefined(self.tm_dest) && isDefined(self.tm_legs) && self.tm_leg + 1 < self.tm_legs.size && distance(self.origin, self.tm_dest) < 160) { self.tm_leg++; self.nav_fear = undefined; self legs(); }
		return;
	}
	if(k != "follow" && k != "regroup") return; w = self.tm_who; if(!isDefined(w) || !isPlayer(w) || !isDefined(self.tm_from)) return; d = distance(w.origin, self.origin); speed = 0; if(isDefined(w.cb_speed)) speed = w.cb_speed;
	if(speed < 25) { if(!isDefined(self.tm_stood)) self.tm_stood = now; } else self.tm_stood = undefined;
	// caught on something: a new route every half second would never let it get free
	if(self.nav_state == "moving" && isDefined(self.cb_speed) && self.cb_speed < 40) { if(!isDefined(self.tm_snag)) self.tm_snag = now; } else self.tm_snag = undefined;
	if(isDefined(self.tm_snag) && now - self.tm_snag > 400) { if(now - self.tm_snag < 6000) return; self.tm_snag = now; }
	gone = distance(w.origin, self.tm_from); room = 210; if(k == "regroup") room = 420; walks = (speed >= 60 && isDefined(w.tm_trail) && self.tm_step != w.tm_steps); if(walks && k == "follow") room = 100;
	if(speed >= 60 && gone < 900 && self.nav_state == "moving" && isDefined(self.tm_dest) && distance(self.origin, self.tm_dest) > 260) return; // still a good way to where they have been: there first, every new route costs time
	if(gone > room && now > self.tm_again && (walks || !isDefined(self.tm_stood) || !isDefined(self.tm_settled))) { self.tm_again = now + 450; self.tm_rest = undefined; self.tm_dest = undefined; self nearThem(now); return; }
	if(isDefined(self.tm_rest) && d < 75 && now > self.tm_again && (speed > 40 || isDefined(self.tm_stood) && now - self.tm_stood > 700)) { self.tm_rest = undefined; self.tm_dest = undefined; self nearThem(now); return; } // in their way
	if(!isDefined(self.tm_settled) && isDefined(self.tm_stood) && now - self.tm_stood > 1100 && self.nav_state != "planning") { self.tm_settled = true; self.tm_rest = undefined; self.tm_dest = undefined; self nearThem(now); }
	else if(!isDefined(self.tm_stood)) self.tm_settled = undefined;
}
place()
{
	self found(); now = getTime(); if(now < self.tm_start) return true; k = self.tm_order; if(self failed(now)) { if(self.tm_fails >= 4) { self release(); return true; } return true; }
	if(isDefined(self.tm_dest) && (self.nav_state == "idle" || (!isDefined(self.tm_rest) && distance(self.origin, self.tm_dest) > 70))) { self.tm_dest = undefined; self.tm_rest = undefined; } // a fight came in between
	if(isDefined(self.tm_dest))
	{
		if(k == "go") { self.nav_fear = undefined; if(self.tm_leg + 1 < self.tm_legs.size) { self.tm_leg++; self.tm_dest = undefined; return self legs(); } note("there;" + self getEntityNumber() + ";" + (int)distance(self.origin, self.tm_at)); self release(); return true; }
		if(!isDefined(self.tm_rest))
		{
			self.tm_rest = now + 9000 + randomInt(9000); self.tm_look = 0; self.tm_fails = 0; self.nav_crouch = (self.tm_covered && randomInt(100) < 50); note("place;" + self getEntityNumber() + ";" + k + ";" + (int)distance(self.origin, self anchor()));
			if(k == "regroup" && self.tm_until > now + 15000) self.tm_until = now + 15000; if(k == "back") self.tm_until = now + 9000;
		}
		self watch(self anchor(), now); if(now < self.tm_rest || k == "back") return true; if(k == "follow" && isDefined(self.tm_stood) && roll(60)) { self.tm_rest = now + 9000; return true; }
		self.tm_dest = undefined; self.tm_rest = undefined;
	}
	if(k == "go") return self legs(); if(k == "follow" || k == "regroup") return self nearThem(now);
	if(k == "hold") { if(self.tm_fails == 0 && self shelter(self.tm_at, 60, 560, distance(self.origin, self.tm_at) * 2 + 1200)) return true; c = undefined; } else { c = self coverBy(self.tm_at, 400, 1300, self.tm_yaw0, 60); if(!isDefined(c)) c = self coverBy(self.tm_at, 300, 1500, self.tm_yaw0, 100); }
	if(isDefined(c)) { self toCover(c); return true; } w = cellNear(self.tm_at); if(isDefined(w)) w = self beside(w, self.tm_at, 80, 500, self.origin); if(!isDefined(w)) { self release(); return true; } self toWaypoint(w); return true;
}
toCover(c) { self.tm_dest = c["o"]; self.tm_covered = true; self maps\mp\gametypes\_codbots_nav::moveToPlace(c["o"], c["w"]); }
toWaypoint(w) { self.tm_dest = level.nav_o[w]; self.tm_covered = false; self maps\mp\gametypes\_codbots_nav::moveToWaypoint(w); }
legs() { w = cellNear(self.tm_legs[self.tm_leg]); if(!isDefined(w)) { self release(); return true; } v = self beside(w, level.nav_o[w], 60, 350, self.origin); if(isDefined(v)) w = v; self toWaypoint(w); return true; }
// Close to a person: behind them while they walk, around them behind something when they stop. Never right beside them, they need room.
nearThem(now)
{
	w = self.tm_who; o = w.origin; self.tm_from = o; speed = 0; if(isDefined(w.cb_speed)) speed = w.cb_speed; far = distance(self.origin, o); self.tm_again = now + 400; self.tm_open = undefined; if(isDefined(w.tm_steps)) self.tm_step = w.tm_steps;
	if(speed >= 60 && isDefined(w.tm_trail) && w.tm_trail.size > 0) // on their heels, one after the other
	{
		l = w.tm_trail; back = 110 + (self.tm_slot % 4) * 65; if(far > 600) back = 110; for(n = l.size - 1; n > 0 && distance(l[n]["o"], o) < back; n--) x = 0; x = l[n]; if(distance(self.origin, x["o"]) < 60) { self.tm_dest = self.origin; self.nav_state = "arrived"; return true; }
		self.tm_dest = x["o"]; self.tm_covered = false; self maps\mp\gametypes\_codbots_nav::moveToPlace(x["o"], x["w"]); return true;
	}
	if(speed < 60) { if(self.tm_fails == 0 && self shelter(o, 100, 430, distance(self.origin, o) * 2 + 900)) return true; want = self.origin; }
	else { v = vectorNormalize((w.cb_vel[0], w.cb_vel[1], 0)); s = 120; if(self getEntityNumber() % 2 == 1) s = -120; want = o + w.cb_vel - maps\mp\_utility::vectorScale(v, 190) + (v[1] * s, 0 - v[0] * s, 0); }
	g = cellNear(o); if(!isDefined(g)) return false; x = self beside(g, o, 110, 430, want); if(!isDefined(x)) return false; self toWaypoint(x); return true;
}
