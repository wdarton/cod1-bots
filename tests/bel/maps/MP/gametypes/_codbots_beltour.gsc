// Bots in Behind Enemy Lines, one case per server. test_case is one of:
//   h  someone who is not a bot is the hunted one and stands still at a spawn point: three hunting bots should find them there, and again somewhere else
//   b  the same, but in the thickest bush that can be found: they should find them all the same
//   n  the same without markers on the compass (scr_bel_showoncompass 0): the hunters should at least go looking
//   e  a hunted bot with nobody after it: it should hide, keep still, and move on to another place. Then somebody comes into view while it is hurt:
//      it should get out of sight and stay there until it is better
//   r  a match of eight bots: is everybody who changes sides back on the right side with the right weapon, and are the sides as large as they should be?
//   a  adaptation: bots should be tougher only while the person they adapt to is on the other side, and each kill counts for the sides at that moment
//   s  whoever kills one of the hunted takes their place even if the victim leaves the match, or is back at once
main()
{
	while(!isDefined(level.codbots) || !isDefined(level.bel_on)) wait 0.05; c = getCvar("test_case"); level thread menus(); wait 5.5; while(!level.bel_on) wait 0.1;
	if(c == "h" || c == "n" || c == "b") hunting(c); if(c == "e") evading(); if(c == "r") roles(); if(c == "a") adapting(); if(c == "s") leaving();
	logPrint("BT;END\n");
}
t(name, ok, text) { r = "FAIL"; if(ok) r = "ok"; logPrint("BT;" + r + ";" + name + ";" + text + "\n"); }
add(n) { name[0] = "Otto"; name[1] = "Karl"; name[2] = "Fritz"; name[3] = "Hans"; name[4] = "Emil"; name[5] = "Kurt"; name[6] = "Heinz"; name[7] = "Werner"; name[8] = "Ernst"; name[9] = "Rolf"; for(i = 0; i < n; i++) { maps\mp\gametypes\_codbots::addBot(name[i], "axis", ""); wait 0.4; } }
// Someone who is not a bot. Whoever joins first becomes one of the hunted.
stranger()
{
	p = addtestclient(); wait 0.4; p notify("menuresponse", game["menu_team"], "axis"); wait 2.6; w["american"] = "m1garand_mp"; w["british"] = "enfield_mp"; w["russian"] = "mosin_nagant_mp"; w["german"] = "kar98k_mp";
	for(i = 0; i < 20 && p.sessionstate != "playing"; i++) { p notify("menuresponse", game["menu_weapon_" + p.pers["team"] + "_only"], w[game[p.pers["team"]]]); wait 0.3; }
	p thread chooses(w); return p;
}
// Gets on with it after every change of sides
chooses(w) { for(;;) { wait 0.5; if(self.sessionstate == "playing" || (self.pers["team"] != "axis" && self.pers["team"] != "allies")) continue; wait 2.5; if(self.sessionstate != "playing") self notify("menuresponse", game["menu_weapon_" + self.pers["team"] + "_only"], w[game[self.pers["team"]]]); } }
strangers() { p = getEntArray("player", "classname"); o = []; for(i = 0; i < p.size; i++) if(!isDefined(p[i].codbot)) o[o.size] = p[i]; return o; }
bots(team) { p = getEntArray("player", "classname"); o = []; for(i = 0; i < p.size; i++) if(isDefined(p[i].codbot) && p[i].sessionstate == "playing" && !p[i].god && (!isDefined(team) || p[i].pers["team"] == team)) o[o.size] = p[i]; return o; }
count(team) { p = getEntArray("player", "classname"); n = 0; for(i = 0; i < p.size; i++) if(p[i].pers["team"] == team) n++; return n; }
menus() { for(;;) { wait 0.25; s = strangers(); for(i = 0; i < s.size; i++) if(isDefined(s[i].awe_weaponselectmsg)) s[i] notify("menuresponse", game["menu_weapon_" + s[i].pers["team"] + "_only"], "close"); } }
putAt(o) { if(!isDefined(self.bt_box)) self.bt_box = spawn("script_origin", (0,0,0)); self unlink(); self.bt_box.origin = o; self setOrigin(o); self linkTo(self.bt_box); }
kills(v) { v thread [[level.callbackPlayerDamage]](self, self, 500, 0, "MOD_RIFLE_BULLET", "kar98k_mp", v.origin + (0,0,40), (0,0,1), "torso_upper"); }

// ---- hunting ----
// Of many waypoints the one that leaves hide best from all sides, though a round would get there. Not close to the last one.
bush(last)
{
	best = level.nav_o[0]; bs = -1;
	for(i = 0; i < 500; i++)
	{
		o = level.nav_o[randomInt(level.nav_inside)]; if(distance(o, last) < 700) continue; s = 0;
		for(k = 0; k < 8; k++) { f = anglesToForward((0, k * 45, 0)); q = o + (f[0] * 220, f[1] * 220, 58); x = bulletTrace(q, o + (0,0,45), false, undefined); if(x["fraction"] < 1) continue; if(maps\mp\gametypes\_codbots_sight::green(q, o + (0,0,45)) && maps\mp\gametypes\_codbots_sight::green(q, o + (0,0,60))) s = s + 1; else s = s - 0.5; }
		if(s > bs) { bs = s; best = o; } if(i % 25 == 24) wait 0.05;
	}
	logPrint("BT;bush;" + best + ";leaves on " + bs + " of 8 sides\n"); return best;
}
noted(eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc) { if(isDefined(eAttacker) && isPlayer(eAttacker) && isDefined(eAttacker.codbot) && !isDefined(self.codbot)) self.bt_hit = eAttacker; self [[level.bt_damage]](eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc); }
hunting(c)
{
	s = stranger(); s.awe_invulnerable = true; t("stand-in is hunted", s.pers["team"] == "allies" && s.sessionstate == "playing", s.pers["team"] + " " + s.sessionstate); add(3); wait 3;
	b = bots("axis"); t("three hunters", b.size == 3 && count("allies") == 1, b.size + " hunters, " + count("allies") + " hunted"); if(c != "n") t("marker", isDefined(s.bel_mark), "on the compass"); else t("no marker", !isDefined(s.bel_mark), "none on the compass");
	level.bt_damage = level.callbackPlayerDamage; level.callbackPlayerDamage = ::noted; sp = getEntArray("mp_teamdeathmatch_spawn", "classname"); last = s.origin;
	for(k = 0; k < 2; k++)
	{
		best = undefined; bd = 0; for(i = 0; i < 30; i++) { q = sp[randomInt(sp.size)].origin; bad = false; for(j = 0; j < level.nav_perch.size; j++) if(distance(q, level.nav_perch[j]) < 60) bad = true; if(bad) continue; d = distance(q, last) + randomInt(600); for(j = 0; j < b.size; j++) if(distance(q, b[j].origin) < 900) d = 1; if(d > bd) { bd = d; best = q; } }
		if(c == "b") best = bush(last);
		if(getCvar("test_x") != "") best = (getCvarFloat("test_x"), getCvarFloat("test_y"), getCvarFloat("test_z")) + (0,0,k); // there, both times
		s putAt(best); last = best; s.bt_hit = undefined; t0 = getTime(); moved = 0; for(j = 0; j < b.size; j++) b[j].bt_was = b[j].origin; found = undefined;
		for(i = 0; i < 800 && !isDefined(found); i++)
		{
			wait 0.1; for(j = 0; j < b.size; j++) { if(b[j].f_visible && isDefined(b[j].f_target) && b[j].f_target == s) found = b[j]; if(i % 10 == 9) { moved = moved + distance(b[j].origin, b[j].bt_was); b[j].bt_was = b[j].origin; } }
			if(isDefined(s.bt_hit)) found = s.bt_hit; // shot at in a bush
			if(c == "n" && i > 250) break;
		}
		sec = (getTime() - t0) * 0.001; near = 100000; for(j = 0; j < b.size; j++) if(distance(b[j].origin, s.origin) < near) near = distance(b[j].origin, s.origin);
		if(c == "n") { t("they go looking", moved / 3 > 700 || isDefined(found), "place " + k + ": " + (int)(moved / 3) + " units each in " + sec + " s"); continue; }
		if(isDefined(found)) t("found", true, "place " + k + " after " + sec + " s by " + found.name + " from " + (int)distance(found.origin, s.origin)); else { t("found", false, "place " + k + " at " + s.origin + " not within " + sec + " s, closest " + (int)near); for(j = 0; j < b.size; j++) logPrint("BT;where;" + b[j].name + ";" + b[j].origin + ";" + b[j].nav_state + ";" + b[j].cb_role + "\n"); }
	}
}

// ---- hiding and running away ----
seenFrom(p, b) { return isDefined(p maps\mp\gametypes\_codbots_fight::sees(b)); } // the same check that bots go by, also for somebody who ducks
evading()
{
	add(1); wait 3; s = stranger(); s.awe_invulnerable = true; s putAt(level.nav_o[0] + (0,0,-3000)); b = undefined; l = bots("allies"); if(l.size > 0) b = l[0]; t("bot is hunted", isDefined(b) && s.pers["team"] == "axis", "stand-in is " + s.pers["team"]); if(!isDefined(b)) return;
	if(isDefined(b.cb_perch)) { b setOrigin(level.nav_o[20] + (0,0,4)); wait 1; } // Ship: up in the crow's nest there is nowhere to go
	n = 0; still = 0; longest = 0; was = undefined; close = 0; far = 0;
	for(i = 0; i < 850 && n < 3; i++)
	{
		wait 0.1; if(b.sessionstate != "playing") { t("stays alive", false, "died alone"); return; }
		if(isDefined(b.cb_speed) && b.cb_speed < 20) { still = still + 0.1; if(still > longest) longest = still; } else still = 0;
		if(isDefined(b.bel_rest) && (!isDefined(was) || distance(was, b.origin) > 60)) { if(isDefined(was)) { d = distance(was, b.origin); if(d < 150) close++; if(d > far) far = d; } was = b.origin; n++; }
	}
	t("moves on", n >= 2 && close == 0 && far >= 400, n + " hiding places, at most " + (int)far + " apart, longest standstill " + (int)longest + " s");
	// hurt, and somebody is in view
	good = 0; tries = 0; note = "";
	for(k = 0; k < 14 && tries < 3; k++)
	{
		for(i = 0; i < 300 && !isDefined(b.bel_rest); i++) wait 0.1; at = undefined;
		for(i = 0; i < 500 && !isDefined(at); i++) { if(i % 60 == 59) wait 0.05; w = level.nav_o[randomInt(level.nav_inside)]; d = distance(w, b.origin); if(d < 420 || d > 1500) continue; a = vectorToAngles(w - b.origin); if(maps\mp\gametypes\_codbots_fight::abs(maps\mp\gametypes\_codbots_fight::wrap(a[1] - b.angles[1])) > 45) continue; if(maps\mp\gametypes\_codbots_sight::clear(w + (0,0,60), b.origin + (0,0,38), undefined)) at = w; }
		if(isDefined(at)) { s putAt(at); wait 0.1; if(!isDefined(b maps\mp\gametypes\_codbots_fight::sees(s))) { s putAt(level.nav_o[0] + (0,0,-3000)); at = undefined; } } // ducking, it could not see them
		if(!isDefined(at)) { b maps\mp\gametypes\_codbots_bel::halt(); wait 2; continue; }
		tries++; s putAt(at); b.health = 25; t0 = getTime(); ran = undefined; gone = 0; hid = false; from = b.origin;
		for(i = 0; i < 200 && !hid; i++) { wait 0.1; if(b.health > 40) b.health = 40; if(!isDefined(ran) && b.health > 24) b.health = 20; if(isDefined(b.bel_flee) && !isDefined(ran)) ran = (getTime() - t0) * 0.001; if(seenFrom(s, b)) gone = 0; else gone = gone + 0.1; if(gone > 1.5 && i > 30) hid = true; }
		if(hid) good++; if(!isDefined(ran)) ran = "-"; note = note + " [" + (int)distance(at, from) + " away: ran after " + ran + ", out of view " + hid + " after " + (getTime() - t0) * 0.001 + " s, " + (int)distance(b.origin, from) + " from there]";
		if(tries == 1 && hid) { inview = 0; for(i = 0; i < 260 && b.health < 85; i++) { wait 0.1; if(seenFrom(s, b)) inview++; } t("gets better", b.health >= 80, "health " + b.health + " after " + i * 0.1 + " s, in view again for " + inview * 0.1 + " s of it, fighting if it is well enough"); }
		s putAt(level.nav_o[0] + (0,0,-3000)); b.health = 100; wait 1;
	}
	t("runs when hurt", tries > 0 && good * 3 >= tries * 2, good + " of " + tries + note);
}

// ---- changing sides ----
allowed(axis) { n = 1; if(axis > 3) n = 2; if(axis > 6) n = 3; if(axis > 9) n = 4; if(axis > 12) n = 5; return n; }
german(w) { return (w == "kar98k_mp" || w == "mp40_mp" || w == "mp44_mp" || w == "kar98k_sniper_mp"); }
roles()
{
	k = getCvarInt("test_bots"); if(k < 1) k = 8; add(k); wait 5; level.bt_turns = 0; level.bt_bad = 0; level.bt_slow = 0; level.bt_idle = 0; p = getEntArray("player", "classname"); for(i = 0; i < p.size; i++) p[i] thread turns();
	odd = 0; n = 0; for(i = 0; i < 100; i++) { wait 0.5; n++; a = count("allies"); w = allowed(count("axis")); if(a < w || a > w + 1) { odd++; } if(i % 20 == 0) logPrint("BT;sides;" + count("axis") + " hunters, " + a + " hunted\n"); }
	for(k = 0; k < 5 && level.bt_turns < 6; k++) { l = bots("allies"); h = bots("axis"); if(l.size > 0 && h.size > 0) h[0] kills(l[0]); wait 9; } // the hunted did too well: help the hunters
	t("sides as large as they should be", odd * 20 < n, odd + " of " + n + " looks were different"); t("turns", level.bt_turns >= 3 && level.bt_bad == 0 && level.bt_slow == 0, level.bt_turns + " changes of sides, " + level.bt_bad + " with a wrong weapon or side, " + level.bt_slow + " took too long"); t("on their way again", level.bt_idle == 0, level.bt_idle + " did not move within 6 s");
}
turns()
{
	was = self.pers["team"];
	for(;;)
	{
		wait 0.05; now = self.pers["team"]; if(now == was) continue; from = was; was = now; t0 = getTime(); died = (self.sessionstate != "playing");
		while(getTime() - t0 < 9000 && (self.sessionstate != "playing" || isDefined(self.bel_side) && self.bel_side != now || self.god)) wait 0.05;
		sec = (getTime() - t0) * 0.001; wait 0.3; if(self.sessionstate != "playing" || self.pers["team"] != now) continue; w = self getWeaponSlotWeapon("primary"); level.bt_turns++; if(german(w) != (now == "axis")) level.bt_bad++; if(sec > 6 || sec < 1.5) level.bt_slow++;
		logPrint("BT;turn;" + self.name + ";" + from + " to " + now + ";" + sec + " s;" + w + ";" + self.cb_role + "\n");
		o = self.origin; d = 0; for(i = 0; i < 60 && self.sessionstate == "playing" && self.pers["team"] == now && d < 60 && !self.f_visible && !isDefined(self.cb_perch); i++) { wait 0.1; d = distance(o, self.origin); } if(i >= 60) { level.bt_idle++; logPrint("BT;idle;" + self.name + ";" + self.origin + ";" + self.nav_state + "\n"); }
	}
}

// ---- adaptation ----
shifts(where)
{
	s = level.bt_s; other = "axis"; if(s.pers["team"] == "axis") other = "allies"; bad = "-"; for(k = 0; k < 24 && bad != ""; k++) { if(k > 0) wait 0.25; b = bots(); bad = ""; n = 0; for(i = 0; i < b.size; i++) { want = 0; if(b[i].pers["team"] == other) want = 1; if(b[i].cb_shift != want) bad = bad + " " + b[i].name + "(" + b[i].pers["team"] + ")=" + b[i].cb_shift; else n++; } } // whoever is loading notices only afterwards
	t("bots adapt to the other side", bad == "" && n > 1, where + ": person is " + s.pers["team"] + ", " + n + " bots right" + bad);
}
adapting()
{
	setCvar("codbots_adapt", "1"); s = stranger(); level.bt_s = s; s.cb_ashuman = true; s.pers["cb_adapt"] = 1; s.awe_invulnerable = true; s putAt(level.nav_o[0] + (0,0,-3000)); add(6); b = bots(); for(i = 0; i < b.size; i++) b[i].awe_invulnerable = true; wait 3; shifts("at first");
	l = bots("axis"); s.awe_invulnerable = undefined; s unlink(); l[0] kills(s); wait 0.5; t("a fight counts for the sides it was between", isDefined(s.pers["cb_fights"]) && s.pers["cb_fights"] == 1 && s.pers["cb_wins"] == 0, "lost one"); wait 1.2; shifts("killed and on the other side"); wait 5; b = bots(); for(i = 0; i < b.size; i++) b[i].awe_invulnerable = undefined; s.awe_invulnerable = true; s putAt(level.nav_o[0] + (0,0,-3000)); shifts("a little later");
	for(i = 0; i < 40; i++) { l = bots("allies"); if(l.size > 0) break; wait 0.25; } f = s.pers["cb_fights"]; w = s.pers["cb_wins"]; s kills(l[0]); wait 0.5; t("a kill counts before the sides change", s.pers["cb_fights"] == f + 1 && s.pers["cb_wins"] == w + 1, "won " + s.pers["cb_wins"] + " of " + s.pers["cb_fights"] + ", now " + s.pers["team"]); wait 1.2; shifts("after the kill");
}

// ---- when the victim does not wait ----
leaving()
{
	add(6); wait 3;
	for(k = 0; k < 2; k++)
	{
		l = bots("allies"); h = bots("axis"); if(l.size == 0 || h.size == 0) { t("both sides", false, l.size + " hunted"); return; } v = l[0]; a = h[0]; a kills(v); wait 0.2; ok = (a.pers["team"] == "allies" && a.god); t0 = getTime();
		if(k == 0) { how = "victim leaves"; wait 0.6; maps\mp\gametypes\_codbots_match::sendAway(v); } else { how = "victim is back at once"; w = "kar98k_mp"; if(v.pers["weapon"] == w) w = "mp40_mp"; wait 0.6; v notify("menuresponse", game["menu_weapon_axis_only"], w); }
		while(getTime() - t0 < 9000 && (a.god || a.sessionstate != "playing")) wait 0.05; wait 0.3; w = a getWeaponSlotWeapon("primary"); t(how, ok && a.pers["team"] == "allies" && !a.god && !german(w) && isDefined(a.bel_mark), "killer is " + a.pers["team"] + " with " + w + " after " + (getTime() - t0) * 0.001 + " s"); wait 3;
	}
}
