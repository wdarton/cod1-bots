// CodBots Behind Enemy Lines: a few Allies try to stay alive, everybody else hunts them. Whoever kills one takes their place.
// Walking and fighting stay with _codbots_nav and _codbots_fight; the game itself (bel.gsc) decides who is on which side.
//
// Fairness rule, as in combat: bots use what the game shows every player. The hunters' compass has a marker for each of the hunted.
// The game moves it every scr_bel_positiontime seconds, and then only half of the way to where that player is. This script works the
// same marker out for itself, and that is all the hunters know until they see or hear somebody. The hunted are told nothing at all.
// With scr_bel_showoncompass 0 there are no markers, and the hunters have to search the map.
//
//   p.bel_mark     where the marker of this player is on the compass, undefined if there is none
//   bot.bel_prey   the one this hunter is after        bot.bel_flee   set while a hunted bot is running away
init()
{
	level.cb_bel = (getCvar("g_gametype") == "bel"); level.bel_on = false;
	if(level.cb_bel) level thread run();
}
note(msg) { if(getCvarInt("codbots_navlog") > 0) logPrint("BEL;" + msg + "\n"); }
abs(v) { if(v < 0) return 0 - v; return v; }
side(p) { if(isDefined(p.pers["team"])) return p.pers["team"]; return "none"; }
hunter() { return (self.pers["team"] == "axis"); }
isHunted(p) { return (p.sessionstate == "playing" && side(p) == "allies" && !(isDefined(p.god) && p.god)); }

run()
{
	// This mode has other names for the weapon menus. AWE's choice of a second weapon does not know them and opens no menu here at all.
	while(!isDefined(game["menu_weapon_axis_only"])) wait 0.05; game["menu_weapon_axis"] = game["menu_weapon_axis_only"]; game["menu_weapon_allies"] = game["menu_weapon_allies_only"];
	for(;;)
	{
		p = getEntArray("player", "classname"); now = getTime(); turned = false;
		for(i = 0; i < p.size; i++)
		{
			h = isHunted(p[i]);
			if(h && isDefined(p[i].objnum)) { if(!isDefined(p[i].bel_mark)) p[i] thread marker(now); } else if(isDefined(p[i].bel_mark)) { if(isDefined(p[i].codbot)) p[i] caught(now); p[i] notify("bel_marker"); p[i].bel_mark = undefined; }
			p[i] unstick(now); if(p[i].sessionstate == "playing") p[i].bel_out = now;
			s = side(p[i]); if(!isDefined(p[i].bel_was) || p[i].bel_was != s) { if(isDefined(p[i].bel_was)) { note("side;" + p[i] getEntityNumber() + ";" + p[i].bel_was + ";" + s); if(maps\mp\gametypes\_codbots_skill::isHuman(p[i])) turned = true; } p[i].bel_was = s; }
		}
		// Bots adapt to the people on the other side. Here people change sides all the time, so look again whenever one does.
		if(turned && maps\mp\gametypes\_codbots_skill::adapting()) level.cb_version++;
		if(!level.bel_on && isDefined(level.nav_ready) && level.nav_ready) { level.bel_on = true; level thread survey(); }
		wait 0.1;
	}
}
// for the log
caught(now)
{
	how = "open"; if(isDefined(self.bel_rest)) how = "in hiding"; else if(isDefined(self.bel_flee)) how = "in flight"; else if(self.f_visible) how = "in a fight"; else if(self.nav_state == "moving") how = "on the way";
	saw = "unseen"; if(self.f_visible || now - self.f_lasttime < 1500) saw = "seen"; note("caught;" + self getEntityNumber() + ";" + how + ";" + saw + ";" + self.origin);
}
// How far one can be seen from at each cover spot: the average over eight directions, and a good deal more for every long lane it lies in.
// Done bit by bit when the map has started.
survey()
{
	for(k = 0; k < 8; k++) { f = anglesToForward((0, k * 45 + 10, 0)); way[k] = (f[0] * 2000, f[1] * 2000, 0); } level.bel_seen = []; n = level.nav_cover.size;
	for(i = 0; i < n; i++)
	{
		e = level.nav_cover[i]["o"] + (0,0,52); s = 0;
		for(k = 0; k < 8; k++) { t = bulletTrace(e, e + way[k], false, undefined); v = t["fraction"] * 2000; if(v > 500 && maps\mp\gametypes\_codbots_sight::green(e, t["position"])) v = 500; s = s + v * 0.125; if(v > 900) s = s + 90; }
		level.bel_seen[i] = s; if(i % 8 == 7) wait 0.05;
	}
	note("surveyed;" + n);
}
// The marker everybody on the other side has on the compass, by the same steps as make_obj_marker() in the game's bel.gsc.
marker(now)
{
	self notify("bel_marker"); self endon("bel_marker"); self endon("disconnect");
	self.bel_mark = self.origin; self.bel_markwas = self.origin; self.bel_marktime = now; n = 1;
	for(;;)
	{
		level waittill("update obj");
		if(n != level.PositionUpdateTime) { n++; continue; }
		n = 1; if(getCvar("scr_bel_showoncompass") != "1") continue;
		self.bel_markwas = self.bel_mark; self.bel_mark = maps\mp\_utility::vectorScale(self.bel_mark + self.origin, 0.5); self.bel_marktime = getTime();
	}
}
// Whoever has killed one of the hunted cannot be hurt and hurts nobody until the game brings them back as one of the hunted two
// seconds later. The game does that from a thread of the victim's. If the victim leaves within those two seconds, or takes another
// weapon and is back at once, it never happens. Then this has them choose their weapon, which brings them back as well.
unstick(now)
{
	if(side(self) != "allies" || self.sessionstate != "playing" || !isDefined(self.god) || !self.god) { self.bel_godsince = undefined; return; }
	if(!isDefined(self.bel_godsince)) { self.bel_godsince = now; return; }
	if(now - self.bel_godsince < 3500) return;
	self.bel_godsince = undefined; w = self.pers["LastAlliedWeapon"];
	if(!isDefined(w)) { w = "m1garand_mp"; if(game["allies"] == "british") w = "enfield_mp"; if(game["allies"] == "russian") w = "mosin_nagant_mp"; }
	note("unstuck;" + self getEntityNumber()); self.sessionstate = "spectator"; self.pers["weapon"] = undefined; self notify("menuresponse", game["menu_weapon_allies_only"], w);
}

// ---- changing sides ----
// Between the kill and the new life on the other side: the screen is black, and nothing they do counts.
between()
{
	if(isDefined(self.god) && self.god) return true;
	return (isDefined(self.bel_side) && self.bel_side != self.pers["team"]);
}
// Most who change sides do so without dying, so a new life begins with every spawn.
lives() { self endon("disconnect"); for(;;) { self waittill("spawned"); self.codbot_life = undefined; self.bel_side = undefined; } }
// Should this bot choose its weapon in the menu now? The game remembers one for each side, so mostly there is no need to. And it brings
// back at once whoever chooses while dead. Nobody is that quick, so wait for as long as the game makes everyone wait.
wantsWeapon(team)
{
	if(!isDefined(self.pers["weapon"])) return true;
	last = self.pers["LastAxisWeapon"]; if(team == "allies") last = self.pers["LastAlliedWeapon"];
	if(isDefined(last) && last == self.cb_weapon) return false;
	return (self.sessionstate == "playing" || !isDefined(self.bel_out) || getTime() - self.bel_out > 2500);
}

// ---- called by the think loop ----
newLife()
{
	self.bel_side = self.pers["team"]; self.bel_prey = undefined; self.bel_dest = undefined; self.bel_rest = undefined; self.bel_flee = undefined; self.bel_goal = undefined; self.bel_low = false;
	self.bel_fear = []; self.bel_used = []; self.bel_turn = 0; self.bel_look = 0; self.bel_wait = undefined; self.bel_noflee = 0; self.bel_again = 0; self.bel_fought = undefined; self.bel_seek = false; self.bel_open = undefined; self.bel_wp = undefined; self.bel_boxed = undefined; self.nav_fear = undefined;
}
drop() { self.bel_open = undefined; self.bel_dest = undefined; self.bel_rest = undefined; self.codbot_pause = undefined; self.codbot_paused = undefined; self.codbot_yaw = undefined; }
halt() { if(self.nav_state == "moving" || self.nav_state == "planning" || self.nav_state == "arrived") self maps\mp\gametypes\_codbots_nav::stopMoving(); self drop(); }
// Every frame while nothing else is going on: has something changed?
check()
{
	self found(); now = getTime(); if(now < self.bel_turn) return; self.bel_turn = now + 400;
	if(self hunter())
	{
		if(!isDefined(self.bel_prey)) { if(!isDefined(self.bel_dest) && self.nav_state == "moving" && isDefined(self pickPrey())) self halt(); return; } // on patrol, and now there is somebody to look for
		if(!isPlayer(self.bel_prey) || !isDefined(self.bel_prey.bel_mark)) { self.bel_prey = undefined; self halt(); return; } // caught by somebody else
		if(!isDefined(self.bel_goal) || !isDefined(self.bel_dest)) return;
		g = self guess(self.bel_prey); room = 350; d = distance(self.origin, self.bel_goal) * 0.35; if(d > room) room = d; // from far away the direction is enough
		if(distance(g, self.bel_goal) > room) self halt();
		return;
	}
	self feel(now); if(isDefined(self.bel_flee)) return;
	if(!isDefined(self.bel_rest))
	{
		// somebody is where we were going
		if(!isDefined(self.bel_dest) || self.nav_state != "moving" || now < self.bel_again) return; t = self threats(now);
		for(i = 0; i < t.size; i++) if(distance(t[i], self.bel_dest) < 500 && distance(self.origin, self.bel_dest) > 200) { self.bel_again = now + 4000; self halt(); return; }
		return;
	}
	if(now - self.f_hurttime < 1500) { self halt(); return; } // found, and they are somewhere out of sight
	if(isDefined(self.bel_fought)) { self.bel_fought = undefined; t = now + 4000 + randomInt(7000); if(self.bel_rest > t) self.bel_rest = t; } // everybody has heard that
}
// Where to next, or what to do here.
place()
{
	self found(); now = getTime();
	if(self.nav_state == "failed")
	{
		self.bel_boxed = true; // next time by any way there is
		self.bel_open = undefined; self.bel_dest = undefined; self.bel_flee = undefined; if(!isDefined(self.bel_wait)) { self.bel_wait = now + 300 + randomInt(400); return true; }
		if(now < self.bel_wait) return true; self.bel_wait = undefined; self.nav_state = "idle";
	}
	if(isDefined(self.bel_dest) && (self.nav_state == "idle" || (!isDefined(self.bel_rest) && distance(self.origin, self.bel_dest) > 70))) { self.bel_dest = undefined; self.bel_rest = undefined; } // a fight came in between: choose again from here
	if(isDefined(self.bel_rest) && isDefined(self.bel_dest) && !(self hunter()) && isDefined(self.bel_wp) && distance(self.origin, self.bel_dest) > 45) { self.bel_rest = undefined; self maps\mp\gametypes\_codbots_nav::moveToPlace(self.bel_dest, self.bel_wp); return true; } // a few steps to the side in a fight: back behind it
	if(isDefined(self.bel_dest))
	{
		if(!isDefined(self.bel_rest)) self settle(now);
		self watch(now); if(now < self.bel_rest) return true;
		if(!(self hunter()) && self.health < 90 && now < self.bel_rest + 20000) return true; // the hunted get better with time, so give it some
		self drop();
	}
	if(self hunter()) return self hunt(now);
	return self hide(now);
}
// Just got here.
settle(now)
{
	self.bel_look = 0; g = self.s["aggression"];
	if(self hunter())
	{
		self.bel_rest = now + 500 + (int)(randomInt(2200) * (1.5 - g * 0.01)); self.nav_crouch = false;
		if(!self.bel_seek) { self.bel_rest = now + 8000 + randomInt(9000); self.nav_crouch = (randomInt(100) < 60); }
		return;
	}
	self.bel_rest = now + (int)((14000 + randomInt(16000)) * (1.4 - g * 0.008)); if(self.cb_role == "sniper") self.bel_rest = self.bel_rest + 6000;
	self.bel_back = undefined; if(isDefined(self.nav_path)) for(i = self.nav_path.size - 4; i < self.nav_path.size - 1 && !isDefined(self.bel_back); i++) if(i >= 0) { o = level.nav_o[self.nav_path[i]] + (0,0,45); q = bulletTrace(self maps\mp\gametypes\_codbots_fight::eye(), o, false, self); if(q["fraction"] == 1) self.bel_back = o; } // whoever comes after us comes the same way
	self.nav_crouch = (randomInt(100) < 30); if(self.bel_low) self.nav_crouch = (randomInt(100) < 65);
	if(isDefined(self.bel_flee)) { note("away;" + self getEntityNumber() + ";" + self.health + ";" + (now - self.bel_flee) + " ms"); self.bel_flee = undefined; self.bel_noflee = now + 1500; self maps\mp\gametypes\_codbots_fight::forget(); self.nav_crouch = true; }
	k = self.bel_used.size; if(k >= 3) { self.bel_used[0] = self.bel_used[1]; self.bel_used[1] = self.bel_used[2]; k = 2; } self.bel_used[k] = self.origin;
	note("hidden;" + self getEntityNumber() + ";" + self.origin + ";" + self.health + ";" + (self.bel_rest - now));
}
watch(now)
{
	if(now >= self.bel_look)
	{
		self.bel_look = now + 1300 + randomInt(2300); at = undefined; eye = self maps\mp\gametypes\_codbots_fight::eye();
		if(self hunter()) { if(self.bel_seek) self.bel_look = now + 500 + randomInt(600); if(isDefined(self.bel_prey) && isDefined(self.bel_prey.bel_mark) && randomInt(100) < 50) at = self guess(self.bel_prey) + (0,0,45); }
		else { t = self threats(now); if(t.size > 0 && randomInt(100) < 45) at = t[randomInt(t.size)] + (0,0,45); else if(randomInt(100) < 55) at = self.bel_back; }
		if(isDefined(at) && distance(eye, at) > 90) { a = vectorToAngles(at - eye); self.bel_yaw = a[1]; self.bel_pitch = maps\mp\gametypes\_codbots_nav::wrap(a[0]); } else { self.bel_yaw = self maps\mp\gametypes\_codbots::bestView(); self.bel_pitch = 0; }
	}
	self maps\mp\gametypes\_codbots_nav::look(self.bel_yaw, self.bel_pitch, 11);
}

// ---- the hunters ----
// The closest one on the compass, but not all of us after the same if there are several. Rather the one we are after already.
pickPrey()
{
	p = getEntArray("player", "classname"); best = undefined; bs = 1000000;
	for(i = 0; i < p.size; i++)
	{
		if(!isDefined(p[i].bel_mark)) continue; s = distance(self.origin, p[i].bel_mark);
		for(k = 0; k < p.size; k++) if(p[k] != self && isDefined(p[k].bel_prey) && p[k].bel_prey == p[i] && p[k].sessionstate == "playing" && side(p[k]) == "axis") s = s + 500;
		if(isDefined(self.bel_prey) && self.bel_prey == p[i]) s = s - 600; if(s < bs) { bs = s; best = p[i]; }
	}
	return best;
}
// Where they may be now: the marker, and for those who think a little further ahead some of the way it has just moved. Never exact.
guess(p)
{
	if(isDefined(self.bel_gof) && self.bel_gof == p && self.bel_gtime == p.bel_marktime) return self.bel_guess;
	f = self.s["tactics"] * 0.005; v = p.bel_mark - p.bel_markwas; e = 90; if(distance((0,0,0), v) < 40) e = 25; // it has come to rest
	self.bel_gof = p; self.bel_gtime = p.bel_marktime; self.bel_guess = p.bel_mark + maps\mp\_utility::vectorScale(v, f) + (randomInt(e * 2) - e, randomInt(e * 2) - e, 0); return self.bel_guess;
}
hunt(now)
{
	prey = self pickPrey(); self.bel_prey = prey; self.bel_goal = undefined; if(!isDefined(prey)) return false; // nobody on the compass: patrol
	g = self guess(prey); d = distance(self.origin, g); self.bel_goal = g; self.bel_seek = true;
	if(self.cb_role == "sniper" && (d > 700 || randomInt(100) < 50))
	{
		s = self overlook(g); if(isDefined(s)) { self.bel_seek = false; self.bel_dest = s["o"]; note("hunt;" + self getEntityNumber() + ";" + prey getEntityNumber() + ";" + (int)d + ";overlook"); self maps\mp\gametypes\_codbots_nav::moveToPlace(s["o"], s["w"]); return true; }
	}
	near = (d < 450); w = undefined; if(!near || randomInt(100) < 60) w = vantage(g, near); side = isDefined(w); if(!side) w = wayNear(g); if(!isDefined(w)) return false; how = "straight";
	if(near && side) how = "look"; else if(distance(self.origin, level.nav_o[w]) < 450) { how = "search"; for(k = 0; k < 4; k++) { w = stroll(w, 2 + randomInt(5)); if(distance(self.origin, level.nav_o[w]) > 120 && !(self claimed(level.nav_o[w]))) break; } }
	else if(randomInt(100) < 15 + self.s["tactics"] * 0.35) { how = "round"; self.nav_wantflank = true; }
	self.bel_dest = level.nav_o[w]; note("hunt;" + self getEntityNumber() + ";" + prey getEntityNumber() + ";" + (int)d + ";" + how);
	self maps\mp\gametypes\_codbots_nav::moveToWaypoint(w); return true;
}
claimed(o)
{
	p = getEntArray("player", "classname");
	for(i = 0; i < p.size; i++) if(p[i] != self && p[i].sessionstate == "playing" && side(p[i]) == self.pers["team"] && (distance(p[i].origin, o) < 60 || (isDefined(p[i].bel_dest) && distance(p[i].bel_dest, o) < 60))) return true;
	return false;
}
// The closest waypoint one can walk to.
wayNear(o)
{
	best = undefined; bd = 1000000; n = level.nav_inside;
	for(i = 0; i < n; i++) { d = distance(level.nav_o[i], o); if(d < bd) { bd = d; best = i; } }
	return best;
}
// The closest waypoint to o from where somebody there could be seen, or, if any, just one of those round it. There may be a wall between o and
// the closest one of all. Undefined if there is none.
vantage(o, any)
{
	n = level.nav_inside; c = 0; for(k = 0; k < 16; k++) { bd[k] = 520; bi[k] = -1; }
	for(i = 0; i < n; i++)
	{
		d = distance(level.nav_o[i], o); if(d > 520) continue; if(any) d = randomInt(500);
		if(d >= bd[15]) continue; k = 15; while(k > 0 && bd[k - 1] > d) { bd[k] = bd[k - 1]; bi[k] = bi[k - 1]; k--; } bd[k] = d; bi[k] = i;
	}
	for(k = 0; k < 16; k++) { if(bi[k] < 0) return undefined; if(any && distance(self.origin, level.nav_o[bi[k]]) < 100) continue; t = bulletTrace(level.nav_o[bi[k]] + (0,0,58), o + (0,0,45), false, undefined); if(t["fraction"] > 0.97) return bi[k]; }
	return undefined;
}
// A few links from here, in any direction.
stroll(w, steps)
{
	was = -1;
	for(i = 0; i < steps; i++)
	{
		n = level.nav_n[w]; if(n < 1) return w; m = level.nav_to[w][randomInt(n)]; if(m == was && n > 1) m = level.nav_to[w][randomInt(n)];
		if(m >= level.nav_inside) continue; was = w; w = m;
	}
	return w;
}
// Somewhere behind something, from where that place is in view.
overlook(g)
{
	best = undefined; bs = 1000000; looks = 14; n = level.nav_cover.size; if(n == 0) return undefined;
	for(i = 0; i < 60 && looks > 0; i++)
	{
		c = level.nav_cover[randomInt(n)]; d = distance(c["o"], g); if(d < 600 || d > 2400 || c["w"] >= level.nav_inside || (c["full"] == 0 && c["low"] == 0)) continue; s = distance(self.origin, c["o"]) + randomInt(300); if(s > bs || s < 60) continue;
		looks--; if(self claimed(c["o"]) || !maps\mp\gametypes\_codbots_sight::clear(c["o"] + (0,0,58), g + (0,0,45), self)) continue; bs = s; best = c;
	}
	return best;
}

// ---- the hunted ----
// Where enemies have been seen or heard, or shot from. The last four places, for as long as they matter.
feel(now)
{
	if(self.f_visible) self fears(self.f_last, now); if(now - self.f_hurttime < 1500) self fears(self.f_hurtpos, now); if(now - self.f_heardtime < 1500) self fears(self.f_heard, now);
}
fears(o, now)
{
	old = 0; n = self.bel_fear.size;
	for(i = 0; i < n; i++) { if(distance(self.bel_fear[i]["o"], o) < 250) { self.bel_fear[i]["o"] = o; self.bel_fear[i]["t"] = now; return; } if(self.bel_fear[i]["t"] < self.bel_fear[old]["t"]) old = i; }
	if(n < 4) old = n; self.bel_fear[old]["o"] = o; self.bel_fear[old]["t"] = now;
}
// The places to keep away from, the latest first.
threats(now)
{
	out = []; last = -1;
	for(i = 0; i < self.bel_fear.size; i++) if(now - self.bel_fear[i]["t"] < 20000 && (last < 0 || self.bel_fear[i]["t"] > self.bel_fear[last]["t"])) last = i;
	if(last < 0) return out; out[0] = self.bel_fear[last]["o"];
	for(i = 0; i < self.bel_fear.size; i++) if(i != last && now - self.bel_fear[i]["t"] < 20000) out[out.size] = self.bel_fear[i]["o"];
	return out;
}
// On to another place. Staying anywhere for long means being found.
hide(now)
{
	if(!(self hideout(false, now))) return false;
	note("hide;" + self getEntityNumber() + ";" + self.origin + ";" + self.health); return true;
}
// The way there has been found, and with it which of the places it is.
found() { if(!isDefined(self.bel_open) || !isDefined(self.nav_goal)) return; self.bel_open = undefined; self.bel_dest = self.nav_goal; self.bel_wp = self.nav_goalwp; self.bel_low = self.nav_crouch; }
// Set out for a place behind something: with walls on many sides, away from where enemies are known to be, from the others of us, and from
// where we have just been. Of the best few the one that is closest on foot. flee: close by, and out of their sight. False if there is none.
hideout(flee, now)
{
	n = level.nav_cover.size; if(n == 0) return false; near = 150; far = 1600; most = 7; if(flee) { near = 200; far = 1300; most = 20; }
	t = self threats(now); p = getEntArray("player", "classname"); us = []; for(i = 0; i < p.size; i++) if(p[i] != self && isHunted(p[i])) us[us.size] = p[i];
	for(k = 0; k < most; k++) { bs[k] = 1000000; bi[k] = -1; }
	for(i = 0; i < 160; i++)
	{
		j = randomInt(n); c = level.nav_cover[j]; if((c["full"] == 0 && c["low"] == 0) || c["w"] >= level.nav_inside) continue;
		d = distance(self.origin, c["o"]); if(d < near || d > far) continue;
		walls = 0; for(k = 0; k < 8; k++) { if(c["full"] & level.nav_bit[k]) walls = walls + 2; else if(c["low"] & level.nav_bit[k]) walls++; }
		s = randomInt(350) - walls * 15 + d * 0.35; if(isDefined(level.bel_seen[j])) s = s + level.bel_seen[j] * 0.8; else s = s + 600;
		for(k = 0; k < t.size; k++) { x = distance(c["o"], t[k]); if(x < 1200) s = s + (1200 - x) * 0.8; if(x < distance(self.origin, t[k])) s = s + 350; }
		for(k = 0; k < self.bel_used.size; k++) if(distance(c["o"], self.bel_used[k]) < 450) { if(flee) s = s + 200; else s = s + 1200; } // not to and fro between two corners
		for(k = 0; k < us.size; k++) if(distance(us[k].origin, c["o"]) < 500 || (isDefined(us[k].bel_dest) && distance(us[k].bel_dest, c["o"]) < 500)) s = s + 400;
		if(s >= bs[most - 1]) continue; k = most - 1; while(k > 0 && bs[k - 1] > s) { bs[k] = bs[k - 1]; bi[k] = bi[k - 1]; k--; } bs[k] = s; bi[k] = j;
	}
	spots = []; lows = []; m = 0;
	for(k = 0; k < most && m < 7; k++)
	{
		if(bi[k] < 0) break; c = level.nav_cover[bi[k]]; if(isDefined(spots[c["w"]])) continue;
		if(t.size > 0) { q = bulletTrace(t[0] + (0,0,60), c["o"] + (0,0,45), false, self); if(q["fraction"] == 1 && (flee || k > 0 || m > 0)) continue; }
		spots[c["w"]] = bi[k]; lows[c["w"]] = (c["low"] > c["full"]); m++;
	}
	if(m == 0) return false;
	self drop(); self.bel_open = true; self.nav_fear = undefined; if(t.size > 0 && !isDefined(self.bel_boxed)) self.nav_fear = t[0]; self.bel_boxed = undefined;
	self maps\mp\gametypes\_codbots_nav::hideIn(spots, lows, 1000000); self found(); return true;
}

// ---- what combat asks ----
flees() { return (level.bel_on && isDefined(self.bel_flee) && (self.nav_state == "moving" || self.nav_state == "planning")); }
// With an enemy in view, this far away. Hurt, or with several of them in view, the hunted run for it, for they get better with time and
// the hunters come back fresh. True if that is what this frame went into.
first(d)
{
	if(self hunter() || isDefined(self.codbot_hold) || getCvarInt("codbots_patrol") < 1) return false; // told to stay where it is, or it cannot get down from there
	now = getTime(); if(now >= self.bel_turn) { self.bel_turn = now + 400; self feel(now); } self.bel_fought = now;
	if(d < 240) { self.bel_flee = undefined; return false; } // too close to turn one's back
	if(!isDefined(self.bel_flee))
	{
		if(now < self.bel_noflee) return false; limit = 72 - self.s["aggression"] * 0.45; if(self.f_count >= 2) limit = limit + 20; if(self.health >= limit) return false;
		self.bel_noflee = now + 2500; if(randomInt(100) >= 45 + self.s["tactics"] * 0.55) return false;
		if(!(self hideout(true, now))) return false; self.bel_flee = now; self.f_mode = "none"; note("flee;" + self getEntityNumber() + ";" + self.health + ";" + self.f_count + " in view;" + (int)d + " away");
	}
	if(!(self flees())) { self.bel_flee = undefined; return false; }
	self.f_shotuntil = 0; self.f_ads = 0; self.nav_look = undefined; self.nav_extra = 0; self maps\mp\gametypes\_codbots_nav::navStep(); return true;
}
// In hiding one waits for them to come.
expects() { return (level.bel_on && isDefined(self.bel_rest) && !(self hunter())); }
// Someone who keeps still in a corner and does not shoot is easily overlooked at first, all the more when crouching. The same for people and bots.
hiddenness(p)
{
	if(!level.bel_on || side(p) != "allies" || !isDefined(p.cb_speed) || p.cb_speed > 20 || p attackButtonPressed()) return 1;
	if(p getStance() == "stand") return 1.4; return 1.9;
}
// Seen somebody on the way to a hiding place: standing still in the open would be the worst thing to do.
keepsOn() { return (level.bel_on && !(self hunter()) && isDefined(self.bel_dest) && self.nav_state == "moving"); }
// Behind something, hurt, and they are out of view: do not wait for them there.
leaves(gone) { return (level.bel_on && !(self hunter()) && gone > 1200 && self.health < 70); }
// The hunted do not go after anyone. The hunters always do.
worth(pos) { return (self hunter()); }
