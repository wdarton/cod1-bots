// CodBots combat: what a bot notices, remembers and does about it.
// Fairness rule: decisions use only what the bot has seen, heard or been hit by. Nothing here reads the position
// of an enemy who is out of sight, except to test whether they can be seen or heard at that moment.
init()
{
	level.cb_ffa = (getCvar("g_gametype") == "dm");
	// Weapon index for the input command: position in the alphabetical list of weapon files.
	n = "bar_mp bar_slow_mp bren_mp colt_mp enfield_mp fg42_mp fg42_semi_mp fraggrenade_mp kar98k_mp kar98k_sniper_mp luger_mp m1carbine_mp m1garand_mp mg42_bipod_duck_mp mg42_bipod_prone_mp mg42_bipod_stand_mp mk1britishfrag_mp mosin_nagant_mp mosin_nagant_sniper_mp mp40_mp mp44_mp mp44_semi_mp panzerfaust_mp ppsh_mp ppsh_semi_mp PTRS41_Antitank_Rifle_mp rgd-33russianfrag_mp springfield_mp sten_mp stielhandgranate_mp thompson_mp thompson_semi_mp ";
	i = 1; name = "";
	for(k = 0; k < n.size; k++)
	{
		if(n[k] != " ") { name = name + n[k]; continue; }
		level.cb_windex[name] = i; level.cb_wkind[name] = "auto"; i++; name = "";
	}
	bolt[0] = "kar98k_mp"; bolt[1] = "kar98k_sniper_mp"; bolt[2] = "mosin_nagant_mp"; bolt[3] = "mosin_nagant_sniper_mp"; bolt[4] = "springfield_mp"; bolt[5] = "enfield_mp"; bolt[6] = "PTRS41_Antitank_Rifle_mp";
	for(k = 0; k < bolt.size; k++) level.cb_wkind[bolt[k]] = "bolt";
	semi[0] = "m1garand_mp"; semi[1] = "m1carbine_mp"; semi[2] = "colt_mp"; semi[3] = "luger_mp"; semi[4] = "fg42_semi_mp"; semi[5] = "mp44_semi_mp";
	for(k = 0; k < semi.size; k++) level.cb_wkind[semi[k]] = "semi";
	close[0] = "thompson_mp"; close[1] = "mp40_mp"; close[2] = "sten_mp"; close[3] = "ppsh_mp"; close[4] = "thompson_semi_mp"; close[5] = "ppsh_semi_mp";
	for(k = 0; k < close.size; k++) level.cb_wkind[close[k]] = "smg";

	// Be told when a bot is hit. The original handler still does all the work.
	level.cb_damage = level.callbackPlayerDamage;
	level.callbackPlayerDamage = ::onDamage;
	level thread meter();
}
onDamage(eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc)
{
	if(isDefined(self.codbot) && isDefined(eAttacker) && isPlayer(eAttacker) && eAttacker != self && self isFoe(eAttacker))
	{
		self.f_hurttime = getTime(); self.f_hurtpos = roughly(eAttacker.origin, self.origin, 0.12);
	}
	if(isDefined(eAttacker) && isPlayer(eAttacker) && isDefined(eAttacker.codbot) && eAttacker != self && sMeansOfDeath != "MOD_GRENADE_SPLASH") eAttacker.cb_hits++;
	self [[level.cb_damage]](eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc);
}
// How fast everyone is moving, sampled once for all bots. Used only for footsteps and lead-free aim error.
meter()
{
	for(;;)
	{
		p = getEntArray("player", "classname");
		for(i = 0; i < p.size; i++)
		{
			if(isDefined(p[i].cb_was)) { p[i].cb_speed = distance(p[i].origin, p[i].cb_was) * 5; p[i].cb_vel = maps\mp\_utility::vectorScale(p[i].origin - p[i].cb_was, 5); } else p[i].cb_speed = 0;
			p[i].cb_was = p[i].origin;
		}
		g = getEntArray("grenade", "classname");
		for(i = 0; i < g.size; i++)
		{
			if(isDefined(g[i].cb_was)) g[i].cb_roll = g[i].origin - g[i].cb_was;
			g[i].cb_was = g[i].origin;
		}
		wait 0.2;
	}
}
// Forget everything. Called at the start of each life.
reset()
{
	self.f_target = undefined; self.f_visible = false; self.f_since = 0; self.f_last = undefined; self.f_lasttime = 0; self.f_height = 40;
	self.f_hurttime = -100000; self.f_heardtime = -100000; self.f_ads = 0; self.f_next = 0; self.f_shotuntil = 0; self.f_move = 0; self.f_moveuntil = 0;
	self.f_erry = 0; self.f_errp = 0; self.f_errtime = 0; self.f_pitch = 0; self.f_mode = "none"; self.f_modetime = 0; self.f_tossed = false; self.f_weapon = 0;
	self.f_reload = 0; self.f_look = 0; self.nav_look = undefined; self.nav_extra = 0; self.f_blocked = 0; self.f_dodge = 0; self.f_look2 = 0; self.f_glimpse = 0; self.f_vel = (0,0,0); self.f_guess = undefined; self.f_clip = 0; self.f_burst = 0; self.f_peeks = 0; self.f_left = undefined; self.f_plan = "none"; self.f_go = "chase"; self.f_strike = 0; self.f_blind = 0; self.f_count = 0; self.f_hang = undefined; self.f_blows = 0; self.f_closeat = 0; self.f_hitsat = 0; self.f_blockedat = 0;
}
isFoe(p) { if(level.cb_ffa) return true; if(maps\mp\gametypes\_codbots_goal::turning(p)) return false; return (p.pers["team"] != self.pers["team"]); }
roll(percent) { return (randomInt(100) < percent); }
roughly(pos, from, share)
{
	e = (int)(distance(pos, from) * share) + 10;
	return pos + (randomInt(e * 2) - e, randomInt(e * 2) - e, 0);
}
eye() { h = 60; s = self getStance(); if(s == "crouch") h = 40; if(s == "prone") h = 12; return self.origin + (0,0,h); }
// Height at which p can be seen from here (chest first, then head), or undefined. Bushes hide people, see _codbots_sight.
sees(p)
{
	s = p getStance(); chest = 42; head = 60; if(s == "crouch") { chest = 26; head = 40; } if(s == "prone") { chest = 8; head = 12; }
	e = self eye();
	if(maps\mp\gametypes\_codbots_sight::clear(e, p.origin + (0,0,chest), self)) return chest;
	if(maps\mp\gametypes\_codbots_sight::clear(e, p.origin + (0,0,head), self)) return head;
	return undefined;
}
wrap(a) { while(a > 180) a = a - 360; while(a < -180) a = a + 360; return a; }
abs(v) { if(v < 0) return 0 - v; return v; }

// ---- noticing ----
perceive()
{
	now = getTime(); best = undefined; bs = 1000000; bh = 40; view = self.angles[1]; count = 0;
	alert = (now - self.f_hurttime < 4000 || now - self.f_heardtime < 3000 || now - self.f_lasttime < 5000);
	players = getEntArray("player", "classname");
	for(i = 0; i < players.size; i++)
	{
		p = players[i]; if(p == self || p.sessionstate != "playing" || !(self isFoe(p))) continue;
		d = distance(self.origin, p.origin); if(d > self.k["sight"] || d > level.fo_far) continue; // fog
		a = vectorToAngles(p.origin - self.origin); off = abs(wrap(a[1] - view));
		same = (isDefined(self.f_target) && self.f_target == p && now - self.f_lasttime < 1500);
		h = undefined;
		if(off < self.k["fov"] || d < 110 || (same && off < self.k["fov"] + 30)) h = self sees(p);
		if(!isDefined(h)) { self listen(p, d, now); continue; } count++;
		s = d; if(same) s = s * 0.65; if(now - self.f_hurttime < 2500 && distance(p.origin, self.f_hurtpos) < 250) s = s * 0.6;
		if(s < bs) { bs = s; best = p; bh = h; }
	}
	self.f_count = count;
	if(isDefined(best))
	{
		if(!isDefined(self.f_target) || self.f_target != best || (!self.f_visible && now - self.f_lasttime > 1200))
		{
			delay = self.s["reaction"] * (0.8 + randomFloat(0.4)); if(alert || self maps\mp\gametypes\_codbots_goal::expects()) delay = delay * 0.55; // expecting trouble
			delay = delay * self maps\mp\gametypes\_codbots_goal::hiddenness(best);
			self.f_since = now + (int)delay; self.f_tossed = false; self.f_plan = "none"; self.f_guess = undefined;
		}
		// how they are moving, from where they have been seen; used to guess where they come out again
		if(self.f_visible && self.f_target == best && now > self.f_lasttime) { v = maps\mp\_utility::vectorScale(best.origin - self.f_last, 1000 / (now - self.f_lasttime)); self.f_vel = maps\mp\_utility::vectorScale(self.f_vel + v, 0.5); }
		else if(!self.f_visible) self.f_vel = (0,0,0);
		self.f_target = best; self.f_visible = true; self.f_last = best.origin; self.f_lasttime = now; self.f_height = bh;
		return;
	}
	if(self.f_visible) { self.f_visible = false; self.f_lost = now; self lostSight(now); }
	if(isDefined(self.f_target) && (!isPlayer(self.f_target) || self.f_target.sessionstate != "playing" || !(self isFoe(self.f_target)))) self forget(); // the obituary is public
}
forget() { self.f_plan = "none"; self.f_guess = undefined; self.f_target = undefined; self.f_visible = false; self.f_last = undefined; self.f_mode = "none"; self.nav_look = undefined; self.nav_extra = 0; }
// Gunfire carries, running feet do not. Either gives a rough place, not a track: at most one fix every 1.5 seconds.
listen(p, d, now)
{
	if(now - self.f_heardtime < 1500) return;
	loud = (d < 1700 * self.k["hearing"] && p attackButtonPressed() && p getWeaponSlotClipAmmo("primary") > 0);
	feet = (d < 330 * self.k["hearing"] && isDefined(p.cb_speed) && p.cb_speed > 130 && p getStance() == "stand");
	if(!loud && !feet) return;
	self.f_heardtime = now; self.f_heard = roughly(p.origin, self.origin, 0.2);
}

// ---- deciding ----  Returns true when combat has used this frame.
act()
{
	now = getTime(); self.nav_glance = undefined; if(isDefined(self.nav_climb)) return false; // both hands on the ladder
	if(self letsGo(now)) return true;
	if(!self.f_visible) self rifleOut();
	if(self dodgeGrenade(now)) return true;
	if(self.f_visible && isDefined(self.f_target) && isPlayer(self.f_target))
	{
		if(now >= self.f_since) { self maps\mp\gametypes\_codbots_team::sees(self.f_target, now); self fightOn(now); return true; }
		if(self.f_since - now < 150 && self.nav_state != "moving") { self aim(self.f_last + (0,0,self.f_height), 12); }
		return false; // seen, but it has not sunk in yet
	}
	if(self maps\mp\gametypes\_codbots_goal::flees()) { self.f_ads = 0; self.nav_look = undefined; self.nav_extra = 0; return false; }
	if(now - self.f_lasttime > 700) self.f_ads = 0; // sights stay up through a short interruption
	// Hit from somewhere they are not looking: that comes before searching for someone else.
	if(now - self.f_hurttime < 1600)
	{
		self maps\mp\gametypes\_codbots_team::hit(now);
		a = vectorToAngles(self.f_hurtpos - self.origin);
		if(abs(wrap(a[1] - self.angles[1])) > 40) { self turnTo(self.f_hurtpos, now); return true; }
	}
	if(isDefined(self.f_last) && self.f_mode != "cover" && self maps\mp\gametypes\_codbots_goal::keepsOn()) { if(now - self.f_lasttime < 1500) { self.nav_look = self.f_last + (0,0,50); self.nav_glance = true; } else self.nav_look = undefined; return false; }
	if(isDefined(self.f_last) && now - self.f_lasttime < self.k["memory"]) return self hunt(now);
	if(isDefined(self.f_last)) self forget();
	if(now - self.f_hurttime < 2500) { self turnTo(self.f_hurtpos, now); return true; }
	if(self.nav_state == "moving" && now - self.f_heardtime < 1700) { self.nav_look = self.f_heard + (0,0,50); self.nav_glance = true; return false; } // keep going, eyes towards the noise
	if(now - self.f_heardtime < 1300)
	{
		self turnTo(self.f_heard, now); return true;
	}
	self.nav_look = undefined; self.nav_extra = 0;
	return false;
}
// One takes hold of a ladder just by walking into it, in a fight for example, and with both hands on it nobody can shoot or hit. If the way
// does not lead up there: let go, away from it.
letsGo(now)
{
	if(self getCurrentWeapon() != "none" || self.nav_state == "moving" || self.nav_state == "planning" || isDefined(self.sd_work) || isDefined(self.re_work) || (self getWeaponSlotWeapon("primary") == "none" && self getWeaponSlotWeapon("pistol") == "none")) { self.f_hang = undefined; return false; }
	if(!isDefined(self.f_hang)) self.f_hang = now; y = self maps\mp\gametypes\_codbots_nav::ladderHere(); need = 150; if(!isDefined(y)) { y = self.angles[1]; need = 1500; } // empty hands for so long: one the map data does not know
	t = (now - self.f_hang) % 6000; if(t < need || t > need + 2000) return false;
	b = maps\mp\gametypes\_codbots_nav::walkBits(wrap(y + 180 - self.angles[1])); if((t - need) % 500 < 100) b = b + 1048576; self press(b); return true;
}
turnTo(pos, now)
{
	self.nav_glance = undefined;
	if(self.nav_state == "moving") { self.nav_look = pos + (0,0,50); self maps\mp\gametypes\_codbots_nav::navStep(); return; }
	self aim(pos + (0,0,50), 22); self press(0);
}

// ---- shooting ----
// Turn towards a point at a limited rate. Returns how far off the view still is, in degrees.
aim(pos, rate)
{
	a = vectorToAngles(pos - self eye()); y = a[1] + self.f_erry; p = wrap(a[0]) + self.f_errp;
	dy = wrap(y - self.angles[1]); dp = p - self.f_pitch; off = abs(dy); if(abs(dp) > off) off = abs(dp);
	if(!self.f_visible) { self maps\mp\gametypes\_codbots_nav::look(y, p, rate); return off; } // no hurry: turn smoothly
	if(dy > rate) dy = rate; if(dy < 0 - rate) dy = 0 - rate; self.v_spin = dy; self.v_time = getTime(); if(dp > rate) dp = rate; if(dp < 0 - rate) dp = 0 - rate;
	self.f_pitch = self.f_pitch + dp;
	if(dy > 4 || dy < -4) self maps\mp\gametypes\_codbots_nav::turnView(self.f_pitch, self.angles[1] + dy); else self setPlayerAngles((self.f_pitch, self.angles[1] + dy, 0)); // on target: no half turns, a shot may go off now
	return off;
}
// Aim error starts wide and settles while the target stays in view; movement on either side widens it.
wobble(now)
{
	if(now < self.f_errtime) return;
	self.f_errtime = now + 250 + randomInt(200);
	e = self.k["aimerror"] / (1 + (now - self.f_since) * self.k["settle"]);
	if(isDefined(self.f_target.cb_speed) && self.f_target.cb_speed > 90) e = e + self.k["aimerror"] * 0.3;
	if(isDefined(self.cb_speed) && self.cb_speed > 60) e = e + self.k["aimerror"] * 0.25;
	self.f_erry = (randomFloat(2) - 1) * e; self.f_errp = (randomFloat(2) - 1) * e * 0.6;
}
weaponKind() { k = level.cb_wkind[self getCurrentWeapon()]; if(!isDefined(k)) return "none"; return k; }
fightOn(now)
{
	t = self.f_target; d = distance(self.origin, t.origin); kind = self weaponKind();
	primary = self getWeaponSlotWeapon("primary"); clip = self getWeaponSlotClipAmmo("primary");
	if(clip < self.f_clip && self getCurrentWeapon() == primary) { self.cb_shots = self.cb_shots + self.f_clip - clip; self.f_burst = self.f_burst + 1; }
	self.f_clip = clip;
	if(self maps\mp\gametypes\_codbots_goal::first(d)) return;
	run = self maps\mp\gametypes\_codbots_goal::runs(d);
	self wobble(now);
	off = self aim(t.origin + (0,0,self.f_height), self.k["turnrate"]);
	bits = 0;

	// Within arm's reach: hit them. Firing while touching someone can send the round back into the shooter.
	if(d < 82 && self.origin[2] - t.origin[2] < 50 && t.origin[2] - self.origin[2] < 50 && !(self vain(now)))
	{
		if(now >= self.f_next && off < 25) { self.f_strike = now + 150; self.f_next = now + 750; self.f_blows++; }
		if(now < self.f_strike) bits = 32; if(d > 50) bits = bits + 65536;
		if(self.nav_state == "moving" || self.nav_state == "planning") self maps\mp\gametypes\_codbots_nav::stopMoving();
		if(self getCurrentWeapon() == "none") { w = primary; if(w == "none") w = self getWeaponSlotWeapon("pistol"); self want(w); } // empty hands, after planting or defusing, or because the weapon was shot out of them: get one out first
		self.f_shotuntil = 0; self.f_ads = 0; self press(bits); return;
	}

	// which weapon: sidearm when the main one is empty and there is no time to load it
	pistol = self getWeaponSlotWeapon("pistol"); using = self getCurrentWeapon(); armed = clip > 0;
	if((clip == 0 && d < 600 || primary == "none") && pistol != "none" && self getWeaponSlotClipAmmo("pistol") > 0) { self want(pistol); armed = (using == pistol); } // at any distance once the main weapon is lost
	else if(using != primary) { self want(primary); armed = false; }
	else self.f_weapon = 0;

	// Tactics: get behind something when hurt or empty, fire from cover when there is time for it, move on after a few shots.
	if(level.nav_ready && !run && !isDefined(self.codbot_hold) && !(self maps\mp\gametypes\_codbots_goal::holds()) && self.f_mode != "cover" && self.f_mode != "peek" && now - self.f_modetime > 2500)
	{
		why = "none"; tactics = self.s["tactics"];
		if(now - self.f_blocked < 300 && now - self.f_blockedat > 2500) { why = "relocate"; self.f_blockedat = now; } // one of us has been in the way all the time: from somewhere else, then
		else if(self.health < self.k["coverhealth"] || (clip == 0 && using == primary)) { self.f_modetime = now; if(roll(25 + tactics)) why = "hurt"; }
		else if(self.f_plan == "none" && self.f_burst > 0) { self.f_plan = "decided"; if(d > 450 && roll(tactics - 15)) why = "settle"; } // shoot first, then find a better place
		else if(self.f_burst >= 3) { self.f_burst = 0; if(d > 400 && roll(tactics - 35)) why = "relocate"; }
		if(why != "none") { self.f_modetime = now; self.f_burst = 0; } reach = 750; if(why == "settle") reach = 320; if(why == "relocate") reach = 500;
		if(why != "none")
		{
			if(why == "relocate") self.f_left = self.origin;
			if(self maps\mp\gametypes\_codbots_nav::takeCover(t.origin, reach)) { self.f_mode = "cover"; self.f_peeks = 0; self.cb_covers++; if(why == "relocate") self.cb_relocates++; }
			else self.f_mode = "stand";
		}
	}
	if(clip == 0 && using == primary && now > self.f_reload) { bits = 2048; self.f_reload = now + 900; }
	if(primary == "none" && using == pistol && pistol != "none" && self getWeaponSlotClipAmmo("pistol") == 0 && now > self.f_reload) { bits = 2048; self.f_reload = now + 1500; }

	// sights for anything but close work; they take a moment to come up
	sights = (kind != "smg" && d > 260) || d > 900;
	if(sights) { bits = bits + 16; if(self.f_ads == 0) self.f_ads = now; } else self.f_ads = 0;
	steady = (!sights || now - self.f_ads > 380);

	// a rifle on the run hits nothing beyond close range: get there first
	if((run || self.f_mode == "cover") && self.nav_state == "moving" && d > 380 && (kind == "bolt" || kind == "semi")) armed = false;
	if(now < self.f_shotuntil) { if(self friendInWay(d)) { self.f_shotuntil = 0; self getClear(now); } else if(armed) bits = bits + 1; }
	else if(armed && steady && now >= self.f_next && off < 1.5 + 500 / (d + 60) && kind != "none")
	{
		if(self friendInWay(d)) self getClear(now);
		else
		{
			bits = bits + 1; self.f_shotuntil = now + 60; self.f_next = now + 260 + randomInt(160);
			if(kind == "bolt") { self.f_next = now + 1420 + randomInt(250); self.f_moveuntil = 0; }
			if(kind == "smg" || kind == "auto") { burst = 350 + randomInt(300); if(d < 300) burst = 700; self.f_shotuntil = now + burst; self.f_next = now + burst + 220 + randomInt(200); }
		}
	}

	if(self.f_mode == "peek") // up from behind low cover: hold still, fire, and drop again
	{
		if(now - self.f_modetime > 2200 || (self.f_burst > 0 && self.f_next - now > 200) || clip == 0) { self.f_mode = "cover"; self.f_modetime = now; self.f_burst = 0; self press(bits + 32768); return; }
		self press(bits); return;
	}
	if(self.f_mode == "cover" && self.nav_state == "arrived" && self.nav_crouch) { self press(bits + 32768); return; }
	if(self.f_mode == "cover" && self.nav_state == "failed") self.f_mode = "stand"; // nothing close enough: fight on
	if(run || (self.f_mode == "cover" && self.nav_state != "arrived" && self.nav_state != "failed" && self.nav_state != "idle"))
	{
		self.nav_look = undefined; self.nav_extra = bits; self.nav_keepview = true;
		if(self.nav_state == "moving") self maps\mp\gametypes\_codbots_nav::navStep(); else self press(bits);
		self.nav_keepview = undefined; self.nav_extra = 0;
		return;
	}
	if(self.nav_state == "moving" || self.nav_state == "planning") self maps\mp\gametypes\_codbots_nav::stopMoving();
	self press(bits + self footwork(now, d, kind));
}
// Something can be between the two that rounds get through and blows do not. After five blows without effect: shoot.
vain(now)
{
	if(now - self.f_closeat > 1500 || self.cb_hits != self.f_hitsat) { self.f_blows = 0; self.f_hitsat = self.cb_hits; } self.f_closeat = now;
	return (self.f_blows >= 5 && (self getWeaponSlotClipAmmo("primary") > 0 || self getWeaponSlotClipAmmo("pistol") > 0));
}
// Sidestep between shots, hold still for the shot itself, sometimes drop to a crouch.
// A teammate is in the line of fire. Choose a side to step to and keep to it until the line is clear.
getClear(now)
{
	if(now - self.f_blocked > 600) { self.f_way = side(); self.f_moveuntil = 0; self.f_blockedat = now; }
	self.f_blocked = now;
}
footwork(now, d, kind)
{
	if(isDefined(self.codbot_hold)) return 0; // told to stay put
	if(now >= self.f_moveuntil)
	{
		r = randomInt(100); self.f_move = 0; self.f_moveuntil = now + 400 + randomInt(500); w = self.k["footwork"]; g = self.s["aggression"];
		if(kind == "bolt" && self.f_next - now > 700) { self.f_moveuntil = self.f_next - 420; if(r < w) self.f_move = side(); }
		else if(now - self.f_blocked < 600) self.f_move = self.f_way;
		else if(kind == "smg" && d > 450 && roll(20 + g * 0.6)) self.f_move = 65536; // too far for this weapon: close in
		else if(kind == "smg" || d < 260) { if(r < w) self.f_move = side(); else if(r < w + g * 0.2 && d > 200) self.f_move = 65536; }
		else if(self.cb_role == "sniper") self.f_move = 32768;
		else if(r < w * 0.5) self.f_move = side(); else if(r < w * 0.5 + 25) self.f_move = 32768;
		if(self.f_move != 0 && self.f_move != 32768 && !(self roomTo(self.f_move)))
		{
			self.f_move = other(self.f_move); if(!(self roomTo(self.f_move))) self.f_move = 0; else self.f_way = self.f_move;
			if(self.f_move == 0 && now - self.f_blocked < 600) { if(self roomTo(65536)) self.f_move = 65536; else if(self roomTo(131072)) self.f_move = 131072; } // neither side is free
		}
	}
	// stop short of losing sight of them, or of a drop
	if((self.f_move == 262144 || self.f_move == 524288) && now % 150 < 50 && !(self roomTo(self.f_move))) self.f_move = 0;
	return self.f_move;
}
side() { if(randomInt(2) == 0) return 262144; return 524288; }
other(m) { if(m == 262144) return 524288; return 262144; }
// Is there floor and no wall in that direction, and could we still see the enemy from there?
roomTo(m)
{
	y = self.angles[1]; if(m == 262144) y = y - 90; if(m == 524288) y = y + 90; if(m == 131072) y = y + 180;
	f = anglesToForward((0, y, 0)); to = self.origin + (f[0] * 60, f[1] * 60, 0);
	if(self maps\mp\gametypes\_codbots_goal::holds() && !maps\mp\gametypes\_codbots_goal::allows(to)) return false; // stay with the objective
	t = bulletTrace(self.origin + (0,0,22), to + (0,0,22), false, self); if(t["fraction"] < 1) return false;
	t = bulletTrace(to + (0,0,22), to + (0,0,-34), false, self); if(t["fraction"] == 1) return false;
	if(!self.f_visible) return true;
	return maps\mp\gametypes\_codbots_sight::clear(to + (0,0,60), self.f_last + (0,0,self.f_height), self); // keep them in sight
}
// Would a shot now risk hitting a teammate? Checks where the gun points and where it is turning to,
// since the round leaves a moment later, with a margin that grows with distance.
friendInWay(d)
{
	if(level.cb_ffa) return false;
	e = self eye(); now = anglesToForward((self.f_pitch, self.angles[1], 0));
	aimed = vectorNormalize(self.f_last + (0,0,self.f_height) - e);
	t = bulletTrace(e, e + maps\mp\_utility::vectorScale(now, d), true, self);
	if(isDefined(t["entity"]) && isPlayer(t["entity"]) && !(self isFoe(t["entity"]))) return true;
	p = getEntArray("player", "classname");
	for(i = 0; i < p.size; i++)
	{
		if(p[i] == self || p[i].sessionstate != "playing" || self isFoe(p[i])) continue;
		if(near(p[i], e, now, d) || near(p[i], e, aimed, d)) return true;
	}
	return false;
}
near(p, e, dir, d)
{
	v = p.origin + (0,0,38) - e; along = vectorDot(v, dir); if(along < 0 || along > d + 60) return false; // rounds go through people, too
	at = maps\mp\_utility::vectorScale(dir, along); up = v[2] - at[2]; margin = 28 + along * 0.03;
	return (up > -50 && up < 50 && distance((v[0], v[1], 0), (at[0], at[1], 0)) < margin);
}
// Back to the main weapon once nobody is in sight.
rifleOut()
{
	primary = self getWeaponSlotWeapon("primary");
	if(primary != "none" && self getCurrentWeapon() != primary) self want(primary); else self.f_weapon = 0;
}
want(weapon) { i = level.cb_windex[weapon]; if(isDefined(i)) self.f_weapon = i; }
press(bits) { self maps\mp\gametypes\_codbots::setInput(bits); }

// ---- out of sight ----
// They are gone from view. Decide once, from character: go after them, go round, wait for them, or let it be.
lostSight(now)
{
	if(self.f_mode == "peek") { self.f_mode = "cover"; self.f_modetime = now; return; }
	if(self.f_mode == "cover") return;
	d = distance(self.origin, self.f_last); g = self.s["aggression"]; tactics = self.s["tactics"];
	self.f_mode = "hunt"; self.f_modetime = now; self.f_guess = undefined; self.f_go = "chase"; self.f_blind = 0;
	// Gone behind leaves, not a wall: some fire a few rounds at the place where they vanished. Never at where they are now.
	// Judged from the way they were moving when last seen.
	in = self.f_last + maps\mp\_utility::vectorScale(self.f_vel, 0.35) + (0,0,38); t = bulletTrace(self eye(), in, false, self);
	if(t["fraction"] == 1 && maps\mp\gametypes\_codbots_sight::green(self eye(), in) && roll(15 + g * 0.5) && self getWeaponSlotClipAmmo("primary") > 1) { self.f_blind = now + 500 + randomInt(900); self.f_blindpos = in + (randomInt(50) - 25, randomInt(50) - 25, 0); if(getCvarInt("codbots_navlog") > 0) logPrint("FI;blind;" + self getEntityNumber() + ";" + (int)d + " away\n"); }
	// Good players work out where a runner will come out. This uses only the movement they saw, so doubling back fools it.
	if(roll((tactics - 60) * 3) && distance((0,0,0), self.f_vel) > 70) self.f_guess = self.f_last + maps\mp\_utility::vectorScale(self.f_vel, 1.1);
	if(!roll(30 + g * 0.75)) self.f_go = "wait";
	else if(d > 400 && d < 2200 && roll((tactics - 40) * 1.3)) self.f_go = "flank";
}
hunt(now)
{
	gone = now - self.f_lasttime; d = distance(self.origin, self.f_last); clip = self getWeaponSlotClipAmmo("primary");
	primary = self getWeaponSlotWeapon("primary");
	low = (clip == 0 || (gone > 1500 && clip <= 2)); reload = 0;
	if(low && self getCurrentWeapon() == primary && now > self.f_reload && self getWeaponSlotAmmo("primary") > 0) { reload = 2048; self.f_reload = now + 1200; }

	if(self.f_mode == "cover")
	{
		if(clip > 0 && self.nav_state == "arrived" && self maps\mp\gametypes\_codbots_goal::leaves(gone)) { self forget(); self maps\mp\gametypes\_codbots_nav::stopMoving(); return true; }
		if(self.nav_state == "moving") { self.nav_look = self.f_last + (0,0,45); self.nav_extra = reload; self maps\mp\gametypes\_codbots_nav::navStep(); self.nav_extra = 0; return true; }
		if(self.nav_state == "planning") { self press(reload); return true; }
		// behind cover: keep down, face the last place they were, load, then come up to look or go on
		self aim(self.f_last + (0,0,45), 18); c = 0; if(self.nav_crouch) c = 32768;
		self press(reload + c); down = now - self.f_modetime;
		if(clip == 0 && self getWeaponSlotAmmo("primary") > 0 && down < 6000) return true;
		if(self.nav_crouch && down > 1000 && self.f_peeks < 3 + self.s["tactics"] * 0.03 && roll(12))
		{
			self.f_mode = "peek"; self.f_modetime = now; self.f_burst = 0; self.f_peeks++; return true;
		}
		if(self.f_peeks >= 2 && down < 60 && roll(self.s["tactics"] - 35))
		{
			self.f_left = self.origin; if(self maps\mp\gametypes\_codbots_nav::takeCover(self.f_last, 500)) { self.f_mode = "cover"; self.f_modetime = now + 100; self.f_peeks = 0; self.cb_relocates++; return true; }
		}
		if(down > 4500) { self.f_mode = "hunt"; self.f_modetime = now; self.f_peeks = 0; self.nav_crouch = false; if(!isDefined(self.f_go)) self.f_go = "chase"; }
		return true;
	}
	watch = self.f_last; if(isDefined(self.f_guess)) watch = self.f_guess;
	if(now < self.f_blind && self.nav_state != "moving" && !isDefined(self.codbot_hold))
	{
		off = self aim(self.f_blindpos, 12); b = 16; if(off < 3 && now >= self.f_next && !(self friendInWay(distance(self.origin, self.f_blindpos)))) { b = 17; self.f_next = now + 500 + randomInt(500); if(self weaponKind() == "bolt") self.f_next = now + 1500; }
		self press(b); return true;
	}
	if(self.f_mode == "peek")
	{
		// standing up behind low cover, looking for them
		self aim(watch + (0,0,45), 16); self press(16 + reload);
		if(now - self.f_modetime > 1500) { self.f_mode = "cover"; self.f_modetime = now; }
		return true;
	}
	if(gone < 700) // hold the angle: they may step back out
	{
		if(self.nav_state == "moving") self maps\mp\gametypes\_codbots_nav::stopMoving();
		self.f_erry = 0; self.f_errp = 0; self aim(watch + (0,0,45), 14); self press(16 + reload); return true;
	}
	if(isDefined(self.codbot_hold)) { self aim(self.f_last + (0,0,45), 14); self press(reload); return true; } // told to stay put
	if(self maps\mp\gametypes\_codbots_goal::bound() && !(self maps\mp\gametypes\_codbots_goal::worth(self.f_last))) // the objective matters more than they do: watch the place for a moment, then get on with it
	{
		if((level.cb_rounds || level.cb_bel) && !self.f_tossed && !(self maps\mp\gametypes\_codbots_goal::holds())) { self.f_tossed = true; if(roll(self.s["grenades"]) && self toss()) return true; }
		if(gone > self maps\mp\gametypes\_codbots_goal::patience()) { self forget(); self maps\mp\gametypes\_codbots_nav::stopMoving(); return true; }
		self aim(watch + (0,0,45), 14); c = 0; if(self.k["footwork"] > 40 && self maps\mp\gametypes\_codbots_goal::holds()) c = 32768; self press(16 + reload + c); return true;
	}
	if(!self.f_tossed)
	{
		self.f_tossed = true;
		if(getCvarInt("codbots_navlog") > 0) logPrint("FI;lost;" + self getEntityNumber() + ";" + (int)d + " away;clip " + clip + ";" + self getWeaponSlotWeapon("grenade") + " " + self getWeaponSlotClipAmmo("grenade") + "\n");
		if(roll(self.s["grenades"]) && self toss()) return true;
	}
	if(self.f_mode == "hunt")
	{
		if(!level.nav_ready || d < 60) { self.f_mode = "scan"; self.f_modetime = now; self.f_look = self.angles[1]; }
		else if(self.f_go == "wait") // stay put and keep an eye on the place for a while
		{
			self aim(watch + (0,0,45), 12); c = 0; if(self.k["footwork"] > 40) c = 32768; self press(16 + reload + c);
			if(now - self.f_modetime > 3000 + self.s["tactics"] * 40) { if(roll(self.s["aggression"])) self.f_go = "chase"; else { self forget(); self maps\mp\gametypes\_codbots_nav::stopMoving(); } }
			return true;
		}
		else
		{
			if(self.f_go == "flank") self maps\mp\gametypes\_codbots_nav::flankTo(watch); else self maps\mp\gametypes\_codbots_nav::moveTo(watch);
			self.f_mode = "chase"; self.f_modetime = now;
		}
	}
	if(self.f_mode == "chase")
	{
		if(self.nav_state == "planning") { self press(reload); return true; }
		if(self.nav_state == "moving" && now - self.f_modetime < 14000)
		{
			if(now >= self.f_glimpse) { self.f_glimpse = now + 400; self.nav_look = undefined; t = bulletTrace(self eye(), self.f_last + (0,0,50), false, self); if(t["fraction"] == 1) self.nav_look = self.f_last + (0,0,45); }
			self.nav_extra = reload; self maps\mp\gametypes\_codbots_nav::navStep(); self.nav_extra = 0; return true;
		}
		self.f_mode = "scan"; self.f_modetime = now; self.f_look = self.angles[1];
	}
	// at the last known place: look left, right and behind, then give up
	s = now - self.f_modetime; y = self.f_look; if(s < 900) y = y + 75; else if(s < 1900) y = y - 75; else y = y + 180;
	f = anglesToForward((0, y, 0)); self.f_erry = 0; self.f_errp = 0; self aim(self eye() + (f[0] * 200, f[1] * 200, 0), 13); self press(reload);
	if(s > 3000) { self forget(); self maps\mp\gametypes\_codbots_nav::stopMoving(); }
	return true;
}

// ---- grenades ----
// Lob one at the last known position. Uses the normal select, hold, release input; the game decides the rest.
toss()
{
	g = self getWeaponSlotWeapon("grenade"); if(g == "none" || !isDefined(level.cb_windex[g]) || self getWeaponSlotClipAmmo("grenade") < 1) return false;
	to = self.f_last; d = distance(self.origin, to); if(d < 380 || d > 1400 || to[2] - self.origin[2] > 120) return false; // not up to another floor: it would come back off the wall
	p = getEntArray("player", "classname");
	if(!level.cb_ffa) for(i = 0; i < p.size; i++) if(p[i] != self && p[i].sessionstate == "playing" && !(self isFoe(p[i])) && distance(p[i].origin, to) < 320) return false;
	t = bulletTrace(self eye(), self eye() + (0,0,110), false, self); if(t["fraction"] < 1) return false; // low ceiling
	pitch = lobPitch(d, to[2] - self.origin[2]);
	f = vectorNormalize((to[0] - self.origin[0], to[1] - self.origin[1], 0)); e = self eye();
	t = bulletTrace(e, e + (f[0] * 130, f[1] * 130, 130 * pitch / 45), false, self); if(t["fraction"] < 1) return false; // it would bounce back
	if(self.nav_state == "moving") self maps\mp\gametypes\_codbots_nav::stopMoving();
	a = vectorToAngles(f); had = self getWeaponSlotClipAmmo("grenade");
	for(i = 0; i < 26 && self.sessionstate == "playing" && self getCurrentWeapon() != g; i++) { self want(g); self press(0); wait 0.05; }
	if(self getCurrentWeapon() != g) { self.f_weapon = 0; return true; }
	for(i = 0; i < 22 && self.sessionstate == "playing"; i++)
	{
		dy = wrap(a[1] - self.angles[1]); if(dy > 20) dy = 20; if(dy < -20) dy = -20; self.f_pitch = 0 - pitch;
		self setPlayerAngles((self.f_pitch, self.angles[1] + dy, 0)); self press(1); wait 0.05;
	}
	for(i = 0; i < 14 && self.sessionstate == "playing" && self getWeaponSlotClipAmmo("grenade") == had; i++) { self press(0); wait 0.05; }
	if(getCvarInt("codbots_navlog") > 0) logPrint("FI;toss;" + self getEntityNumber() + ";" + self.origin + ";" + to + ";pitch " + pitch + ";left " + self getWeaponSlotClipAmmo("grenade") + "\n");
	self.f_mode = "hunt"; self.f_modetime = getTime();
	return true;
}
// View angle (up is positive) for a grenade to go off about distance d away, h higher or lower.
// Measured in game with tests/lob: thrown level it goes off some 690 units out, and 33 farther per degree.
lobPitch(d, h) { p = (d + h - 690) / 33; if(p > 25) p = 25; if(p < -12) p = -12; return p; }
// A live grenade close by and in view: run from it.
dodgeGrenade(now)
{
	if(now < self.f_dodge) { self press(self.f_dodgebits); return true; }
	if(now < self.f_look2) return false;
	self.f_look2 = now + 200; // look around five times a second
	n = getEntArray("grenade", "classname");
	for(i = 0; i < n.size; i++)
	{
		d = distance(n[i].origin, self.origin); if(d > 340) continue;
		t = bulletTrace(self eye(), n[i].origin + (0,0,4), false, self); if(t["fraction"] < 0.95 || (d > 90 && maps\mp\gametypes\_codbots_sight::green(self eye(), n[i].origin + (0,0,4)))) continue;
		a = vectorToAngles(self.origin - n[i].origin); best = -1;
		if(isDefined(n[i].cb_roll) && distance((0,0,0), (n[i].cb_roll[0], n[i].cb_roll[1], 0)) > 12) // still rolling: get out of its path, sideways
		{
			v = n[i].cb_roll; o = self.origin - n[i].origin; b = vectorToAngles((v[0], v[1], 0));
			if(v[0] * o[1] - v[1] * o[0] > 0) a = (0, b[1] + 80, 0); else a = (0, b[1] - 80, 0);
		}
		for(k = 0; k < 5 && best < 0; k++)
		{
			y = a[1]; if(k == 1) y = y + 45; if(k == 2) y = y - 45; if(k == 3) y = y + 80; if(k == 4) y = y - 80;
			f = anglesToForward((0, y, 0)); to = self.origin + (f[0] * 90, f[1] * 90, 0);
			t = bulletTrace(self.origin + (0,0,22), to + (0,0,22), false, self); if(t["fraction"] < 1) continue;
			t = bulletTrace(to + (0,0,22), to + (0,0,-60), false, self); if(t["fraction"] < 1) best = y;
		}
		if(best < 0) continue;
		if(self.nav_state == "moving") self maps\mp\gametypes\_codbots_nav::stopMoving();
		self.f_dodgebits = maps\mp\gametypes\_codbots_nav::walkBits(wrap(best - self.angles[1])); self.f_dodge = now + 250; self.f_look2 = 0;
		self press(self.f_dodgebits); return true;
	}
	return false;
}
