// Milestone 3 scenarios, one after another. A "puppet" is a test client that only does what the test tells it.
main()
{
	setCvar("codbots_patrol", "0"); while(!isDefined(level.nav_ready) || !level.nav_ready) wait 0.1; wait 5;
	level.nohurt = [];
	if(getCvarInt("test_watch") > 0) { while(!isDefined(maps\mp\gametypes\_codbots_watch::human())) wait 0.5; wait 4; }
	foeteam = "allies"; if(level.cb_ffa) foeteam = "axis"; // in Deathmatch both wear the same uniform
	bot = maps\mp\gametypes\_codbots::addBot("Otto", "axis", "kar98k_mp"); wait 0.4;
	foe = puppet("Foe", foeteam); mate = puppet("Mate", "axis");
	for(i = 0; i < 60 && (bot.sessionstate != "playing" || foe.sessionstate != "playing" || mate.sessionstate != "playing"); i++) wait 0.1;
	wait 0.5; level.bot = bot; level.foe = foe; level.mate = mate; bot thread shotCounter();
	only = getCvar("test_only"); // "": everything; otherwise one group
	if(only == "" || only == "aim") { duel("near", 300, 450); duel("mid", 600, 800); duel("far", 1200, 1700); }
	if(only == "far") for(i = 0; i < 4; i++) duel("far", 1200, 1700); // looking for rare misses
	if(only == "nade") for(i = 0; i < 3; i++) grenade(); // how close grenades land, more often
	if(only == "" || only == "rules") { memory(); behind(); if(level.cb_ffa) sameUniform(); else teammate(); protected(); }
	if(only == "" || only == "survive") { touching(); hurtCover(); sidearm(); grenade(); flee(); }
	if(only == "bush") { behindBush(); ducksBehindBush(); shotThroughBush(); }
	logPrint("T;END\n"); iPrintLnBold("^2Combat test finished");
}
t(name, ok, note) { r = "FAIL"; if(ok) r = "PASS"; logPrint("T;" + r + ";" + name + ";" + note + "\n"); iPrintLn(r + " " + name); }
puppet(name, team)
{
	setCvar("codbots_nextname", name); p = addtestclient(); setCvar("codbots_nextname", ""); wait 0.2;
	p keys(0); p notify("menuresponse", game["menu_team"], team); wait 0.2;
	w = "kar98k_mp"; if(team == "allies") { w = "m1garand_mp"; if(game["allies"] == "russian") w = "mosin_nagant_mp"; }
	p notify("menuresponse", game["menu_weapon_" + team], w); wait 0.2; p thread maps\mp\gametypes\_codbots::answerAweMenu(); p thread stayAlive(); return p;
}
keys(bits) { self maps\mp\gametypes\_codbots::setInput(bits); }
stayAlive() { for(;;) { wait 0.1; if(self.sessionstate == "dead" || (self.sessionstate == "spectator" && isDefined(self.pers["weapon"]))) { self keys(64); wait 0.1; self keys(0); wait 0.4; } } }
shotCounter() { self.shots = 0; last = self getWeaponSlotClipAmmo("primary"); for(;;) { wait 0.05; c = self getWeaponSlotClipAmmo("primary"); if(c < last) { self.shots = self.shots + last - c; if(!isDefined(self.firstshot)) self.firstshot = getTime(); } last = c; } }
clearView(a, b) { return (maps\mp\gametypes\_codbots_sight::clear(a + (0,0,60), b + (0,0,42), undefined) && maps\mp\gametypes\_codbots_sight::clear(a + (0,0,40), b + (0,0,20), undefined)); }
// a pair of waypoints lo..hi apart with a clear (or, if hidden, blocked) line between them
pair(lo, hi, hidden)
{
	for(k = 0; k < 6000; k++)
	{
		if(k % 200 == 199) wait 0.05;
		a = level.nav_o[randomInt(level.nav_o.size)]; b = level.nav_o[randomInt(level.nav_o.size)]; d = distance(a, b);
		if(d < lo || d > hi || a[2] - b[2] > 60 || b[2] - a[2] > 60 || clearView(a, b) == hidden) continue;
		r[0] = a; r[1] = b; return r;
	}
	return undefined;
}
park(p, where) { p keys(0); if(p.sessionstate == "playing") p setOrigin(where + (0,0,2)); }
away() { return (level.nav_o[0][0], level.nav_o[0][1], level.nav_o[0][2]); }
ready(bot)
{
	for(i = 0; i < 80 && (level.bot.sessionstate != "playing" || level.foe.sessionstate != "playing" || level.mate.sessionstate != "playing"); i++) wait 0.1;
	level.bot maps\mp\gametypes\_codbots_nav::stopMoving(); level.bot maps\mp\gametypes\_codbots_fight::reset();
	level.bot setWeaponSlotClipAmmo("primary", 5); level.bot setWeaponSlotAmmo("primary", 60); level.bot.health = 100; level.foe.health = 100; level.mate.health = 100;
	level.bot.shots = 0; level.bot.firstshot = undefined; level.foe.awe_invulnerable = undefined; level.bot.awe_invulnerable = undefined;
}
// mates out of the way: a waypoint neither can see
hideMate(a, b) { for(k = 0; k < 800; k++) { o = level.nav_o[randomInt(level.nav_o.size)]; if(distance(o, a) > 900 && !clearView(a, o) && !clearView(b, o)) { park(level.mate, o); return; } } }
face(p, to) { a = vectorToAngles(to - p.origin); p setPlayerAngles((0, a[1], 0)); }

tell(b, foe)
{
	a = vectorToAngles(foe.origin - b.origin); v = "-"; if(b.f_visible) v = "V"; m = "s"; if(b.nav_state == "moving") m = "m"; if(b.nav_state == "planning") m = "p";
	return " " + v + b.f_mode + m + (int)maps\mp\gametypes\_codbots_nav::wrap(a[1] - b.angles[1]) + "/" + b.shots;
}
duel(name, lo, hi)
{
	times = ""; shots = 0; kills = 0; firsts = 0; timed = 0; n = 4;
	for(r = 0; r < n; r++)
	{
		ready(); q = pair(lo, hi, false); if(!isDefined(q)) continue; hideMate(q[0], q[1]);
		park(level.foe, q[1]); park(level.bot, q[0]); face(level.bot, q[1]); level.bot maps\mp\gametypes\_codbots_fight::reset(); s = getTime();
		tale = ""; for(i = 0; i < 200 && level.foe.sessionstate == "playing"; i++) { wait 0.05; if(i % 5 == 0) tale = tale + tell(level.bot, level.foe); }
		if(level.foe.sessionstate == "playing") // say why
		{
			b = level.bot; a = vectorToAngles(level.foe.origin - b.origin); v = "0"; if(b.f_visible) v = "1"; c = "0"; if(clearView(b.origin, level.foe.origin)) c = "1";
			logPrint("M3;noshot;" + name + ";" + r + ";foe " + level.foe.origin + " put at " + q[1] + ";bot " + b.origin + " put at " + q[0] + ";view " + (int)b.angles[1] + " foe is at " + (int)a[1] + ";seen " + v + ";clear " + c + ";mode " + b.f_mode + ";nav " + b.nav_state + ";clip " + b getWeaponSlotClipAmmo("primary") + ";gun " + b getCurrentWeapon() + ";bot " + b.sessionstate + ";" + tale + "\n");
		}
		if(level.foe.sessionstate != "playing") { kills++; times = times + ((getTime() - s) / 1000) + "s "; }
		wait 0.1; // let a killing first shot be counted
		shots = shots + level.bot.shots; if(isDefined(level.bot.firstshot)) { firsts = firsts + level.bot.firstshot - s; timed++; }
		wait 0.3;
	}
	if(timed == 0) timed = 1;
	t("aim_" + name, kills >= n - 1 && firsts / timed > 450, kills + " of " + n + " killed, first shot after " + (int)(firsts / timed) + " ms on average, " + shots + " shots, times " + times);
}
// Seen, steps behind a wall, walks on unseen, comes back. The bot must keep watching the old place, not the person.
memory()
{
	for(tries = 1; tries <= 14; tries++) if(rememberOnce(tries)) return;
	t("memory", false, "no clean place to hide found in " + (tries - 1) + " tries");
}
// Returns false if the enemy came into view while walking about, which makes the try worthless.
rememberOnce(tries)
{
	ready(); found = undefined; level.bot.codbot_hold = true; // stay put, so this only tests what the bot knows
	for(k = 0; k < 80 && !isDefined(found); k++)
	{
		q = pair(350, 900, false); if(!isDefined(q)) break;
		for(j = 0; j < 200; j++)
		{
			o = level.nav_o[randomInt(level.nav_o.size)]; d = distance(o, q[1]); if(d < 220 || d > 500) continue; bad = false;
			for(x = -70; x <= 70 && !bad; x = x + 70) for(y = -70; y <= 70; y = y + 70) if(clearView(q[0], o + (x,y,0)) || clearView(q[0], o + (x,y,20))) { bad = true; break; }
			if(!bad) { found = o; break; }
		}
		wait 0.05;
	}
	if(!isDefined(found)) { level.bot.codbot_hold = undefined; return false; }
	hideMate(q[0], q[1]); level.foe.health = 1000000; level.bot.health = 1000000; park(level.bot, q[0]); park(level.foe, q[1]); face(level.bot, q[1]); wait 1.4;
	saw = level.bot.f_visible; level.foe setOrigin(found + (0,0,2)); wait 0.3; if(!saw || level.bot.f_visible) { level.bot.codbot_hold = undefined; return false; }
	a0 = level.bot.f_last; drift = 0; off = 0; seen = false; walked = 0; was = level.foe.origin;
	for(i = 0; i < 40; i++) // walk about out of sight for two seconds
	{
		level.foe setPlayerAngles((0, i * 18, 0)); level.foe keys(65536); wait 0.05; walked = walked + distance(level.foe.origin, was); was = level.foe.origin;
		if(isDefined(level.bot maps\mp\gametypes\_codbots_fight::sees(level.foe))) seen = true;
		if(distance(level.bot.f_last, a0) > drift) drift = distance(level.bot.f_last, a0);
		v = vectorToAngles(a0 - level.bot.origin); w = maps\mp\gametypes\_codbots_fight::abs(maps\mp\gametypes\_codbots_fight::wrap(v[1] - level.bot.angles[1])); if(i > 10 && w > off) off = w;
	}
	level.foe keys(0); wait 0.5; // stand still first, or they slide on after being put back
	if(seen) { level.bot.codbot_hold = undefined; return false; }
	gone = distance(level.foe.origin, a0); level.foe setOrigin(q[1] + (0,0,2)); s = getTime(); for(i = 0; i < 60 && !level.bot.f_visible; i++) wait 0.05; re = getTime() - s;
	level.bot.shots = 0; b = level.bot; st = ""; for(i = 0; i < 6; i++) { wait 0.5; v = "0"; if(b.f_visible) v = "1"; st = st + "[vis " + v + " wait " + (b.f_since - getTime()) + " next " + (b.f_next - getTime()) + " clip " + b getWeaponSlotClipAmmo("primary") + " " + b getCurrentWeapon() + " blocked " + (getTime() - b.f_blocked) + " mode " + b.f_mode + " nav " + b.nav_state + "]"; }
	if(b.shots == 0) { c = "blocked"; if(clearView(b.origin, level.foe.origin)) c = "clear"; logPrint("DBG;bot " + b.origin + " placed " + q[0] + ";foe " + level.foe.origin + " placed " + q[1] + " " + level.foe.sessionstate + " " + level.foe getStance() + ";line now " + c + ";bot facing " + b.angles + ";target known " + isDefined(b.f_target) + ";" + st + "\n"); }
	level.bot.codbot_hold = undefined;
	t("memory", drift < 1 && off < 12 && re < 1500 && level.bot.shots > 0, "enemy walked " + (int)walked + " unseen and was " + (int)gone + " from the remembered place, memory moved " + (int)drift + ", view strayed " + (int)off + " deg, noticed the return after " + re + " ms and fired " + level.bot.shots + " (try " + tries + ")");
	return true;
}
behind()
{
	for(tries = 0; tries < 5; tries++) if(behindOnce()) return;
	t("shot_from_behind", false, "no fair position in " + tries + " tries");
}
// Returns false if the bot already knew about someone, or the test shooter could not hit.
behindOnce()
{
	ready(); q = pair(350, 700, false); hideMate(q[0], q[1]); level.bot.health = 1000000; level.foe.health = 1000000;
	park(level.bot, q[0]); park(level.foe, q[1]); a = vectorToAngles(q[0] - q[1]); level.bot setPlayerAngles((0, a[1], 0)); level.bot maps\mp\gametypes\_codbots_fight::reset(); wait 1.5; unaware = !(level.bot.f_visible); if(!unaware) return false;
	b = vectorToAngles(level.bot.origin + (0,0,42) - (level.foe.origin + (0,0,60))); level.foe setPlayerAngles((b[0], b[1], 0)); level.foe keys(16); wait 0.5; h = level.bot.health; s = getTime(); for(k = 0; k < 6 && level.bot.health == h; k++) { s = getTime(); level.foe keys(17); wait 0.1; level.foe keys(16); if(level.bot.health == h) wait 1.5; }
	faced = false;
	for(i = 0; i < 60 && !faced; i++) { wait 0.05; v = vectorToAngles(level.foe.origin - level.bot.origin); if(maps\mp\gametypes\_codbots_fight::abs(maps\mp\gametypes\_codbots_fight::wrap(v[1] - level.bot.angles[1])) < 15) faced = true; }
	took = getTime() - s; for(i = 0; i < 10 && !level.bot.f_visible; i++) wait 0.05; canview = isDefined(level.bot maps\mp\gametypes\_codbots_fight::sees(level.foe));
	if(level.bot.health == h) { level.foe keys(0); return false; }
	if(!faced || (canview && !level.bot.f_visible))
	{
		b2 = level.bot; v = vectorToAngles(level.foe.origin - b2.origin); vis = "no"; if(isDefined(b2 maps\mp\gametypes\_codbots_fight::sees(level.foe))) vis = "yes"; l = "none"; if(isDefined(b2.f_last)) l = "" + b2.f_last;
		logPrint("DBG;bot " + b2.origin + " facing " + b2.angles[1] + " foe direction " + v[1] + " distance " + (int)distance(b2.origin, level.foe.origin) + " sees " + vis + " stance " + b2 getStance() + ";foe " + level.foe.origin + " " + level.foe getStance() + " " + level.foe.sessionstate + ";hurt " + (getTime() - b2.f_hurttime) + " ago at " + b2.f_hurtpos + ";last " + l + ";mode " + b2.f_mode + ";nav " + b2.nav_state + ";dodge " + (b2.f_dodge - getTime()) + ";fov " + b2.k["fov"] + ";sight " + b2.k["sight"] + ";placed bot " + q[0] + " foe " + q[1] + "\n");
	}
	note = ", then saw them"; if(!canview) note = ", but the hit had pushed it where it cannot see them";
	t("shot_from_behind", unaware && faced && (level.bot.f_visible || !canview), "unaware first: " + unaware + ", hit for " + (h - level.bot.health) + ", turned to the shooter within " + took + " ms" + note); level.foe keys(0); return true;
}
// Only rounds fired by the bot count, not falls or anything else that befalls the teammate.
mateDamage(eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc)
{
	if(self == level.mate && isDefined(eAttacker) && isPlayer(eAttacker) && eAttacker == level.bot) level.matehit++;
	self [[level.beforeMate]](eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc);
}
teammate()
{
	level.matehit = 0; level.beforeMate = level.callbackPlayerDamage; level.callbackPlayerDamage = ::mateDamage;
	setCvar("scr_friendlyfire", "1"); level.friendlyfire = "1"; hurt = 0; kills = 0; with = 0; n = 4;
	for(r = 0; r < n; r++)
	{
		ready(); q = pair(450, 900, false); k = 0.25 + r * 0.15;
		mid = (q[0][0] * (1 - k) + q[1][0] * k, q[0][1] * (1 - k) + q[1][1] * k, q[0][2] * (1 - k) + q[1][2] * k + 4); level.foe.health = 1000000;
		park(level.foe, q[1]); park(level.mate, mid); park(level.bot, q[0]); face(level.bot, q[1]); level.bot maps\mp\gametypes\_codbots_fight::reset();
		a = vectorToAngles(q[1] - q[0]); side = 90;
		for(i = 0; i < 90; i++) // the teammate stands in the line, then keeps crossing it
		{
			if(i > 20 && level.mate.sessionstate == "playing") { if(i % 14 == 0) side = 0 - side; level.mate setPlayerAngles((0, a[1] + side, 0)); level.mate keys(65536); }
			wait 0.05; if(level.mate.sessionstate != "playing" || level.mate.health < 100) break;
		}
		level.mate keys(0); if(level.matehit > 0) hurt++; level.matehit = 0;
		with = with + level.bot.shots; hideMate(q[0], q[1]); level.foe.health = 100;
		for(i = 0; i < 300 && level.foe.sessionstate == "playing"; i++) wait 0.05; if(level.foe.sessionstate != "playing") kills++;
	}
	level.callbackPlayerDamage = level.beforeMate;
	t("teammate_in_line", hurt == 0 && kills >= n - 1, "teammate hit in " + hurt + " of " + n + " rounds, " + with + " safe shots past them, enemy killed once clear in " + kills);
	setCvar("scr_friendlyfire", "0"); level.friendlyfire = "0";
}
sameUniform()
{
	ready(); q = pair(350, 700, false); hideMate(q[0], q[1]); park(level.bot, q[0]); park(level.mate, q[1]); park(level.foe, level.nav_o[1]); face(level.bot, q[1]); sc = level.bot.score;
	for(i = 0; i < 200 && level.mate.sessionstate == "playing"; i++) wait 0.05; wait 0.3;
	t("same_uniform", level.mate.sessionstate != "playing" && level.bot.score > sc, "both on '" + level.bot.pers["team"] + "' in Deathmatch: killed " + (level.mate.sessionstate != "playing") + ", score " + sc + " -> " + level.bot.score);
}
protected()
{
	for(tries = 0; tries < 5; tries++) if(protectedOnce(tries)) return;
	t("spawn_protection", false, "the bot never got a shot in " + tries + " tries");
}
// Returns false if no shot was fired at the protected player, which proves nothing either way.
protectedOnce(tries)
{
	ready(); q = pair(350, 700, false); hideMate(q[0], q[1]); level.foe.awe_invulnerable = true; park(level.foe, q[1]); park(level.bot, q[0]); face(level.bot, q[1]); level.bot maps\mp\gametypes\_codbots_fight::reset();
	wait 5; h = level.foe.health; s = level.bot.shots; level.foe.awe_invulnerable = undefined; if(s == 0 && h == 100) return false; for(i = 0; i < 160 && level.foe.sessionstate == "playing"; i++) wait 0.05;
	if(h == 100 && level.foe.sessionstate == "playing" && tries < 4) return false; // lost each other in the meantime; the rule itself held
	t("spawn_protection", h == 100 && s > 0 && level.foe.sessionstate != "playing", s + " shots while protected did " + (100 - h) + " damage, killed after it ended: " + (level.foe.sessionstate != "playing"));
	return true;
}
// Face to face: the bot must win without hurting itself.
touching()
{
	kills = 0; self_hurt = 0; n = 5; times = "";
	for(r = 0; r < n; r++)
	{
		ready(); q = pair(300, 900, false); hideMate(q[0], q[1]); f = vectorNormalize(q[1] - q[0]); park(level.foe, q[0] + (f[0] * 48, f[1] * 48, 0)); park(level.bot, q[0]); face(level.bot, q[1]); level.bot maps\mp\gametypes\_codbots_fight::reset(); s = getTime();
		for(i = 0; i < 120 && level.foe.sessionstate == "playing" && level.bot.sessionstate == "playing"; i++) wait 0.05;
		if(level.foe.sessionstate != "playing") { kills++; times = times + ((getTime() - s) / 1000.0) + "s "; } if(level.bot.sessionstate != "playing" || level.bot.health < 100) self_hurt++;
	}
	t("face_to_face", kills >= n - 1 && self_hurt == 0, kills + " of " + n + " won, hurt itself " + self_hurt + " times, after " + times);
}
hurtCover()
{
	good = 0; n = 3; note = "";
	for(r = 0; r < n; r++)
	{
		// a place from which the bot itself says cover is close enough to be worth it
		ok = false; q = undefined;
		for(k = 0; k < 25 && !ok; k++)
		{
			ready(); q = pair(500, 1100, false); if(!isDefined(q)) break;
			level.bot.codbot_busy = true; park(level.bot, q[0]); wait 0.1;
			if(level.bot maps\mp\gametypes\_codbots_nav::takeCover(q[1], 750)) { wait 0.05; while(level.bot.nav_state == "planning") wait 0.05; ok = (level.bot.nav_state == "moving"); }
			level.bot maps\mp\gametypes\_codbots_nav::stopMoving(); level.bot.codbot_busy = undefined;
		}
		if(!ok) { note = note + "no place found, "; continue; }
		hideMate(q[0], q[1]); level.foe.health = 1000000; park(level.foe, q[1]); park(level.bot, q[0]); face(level.bot, q[1]); level.bot maps\mp\gametypes\_codbots_fight::reset(); level.bot.health = 30; s = getTime();
		for(i = 0; i < 240; i++) { wait 0.05; v = level.foe maps\mp\gametypes\_codbots_fight::sees(level.bot); if(i > 20 && !isDefined(v)) break; }
		if(!isDefined(v)) good++; else note = note + "NOT "; note = note + "hidden after " + ((getTime() - s) / 1000) + "s (" + level.bot.f_mode + "), ";
	}
	t("cover_when_hurt", good >= 2, note);
}
sidearm()
{
	ready(); q = pair(200, 380, false); hideMate(q[0], q[1]); level.foe.health = 1000000; park(level.foe, q[1]); park(level.bot, q[0]); face(level.bot, q[1]); level.bot maps\mp\gametypes\_codbots_fight::reset();
	level.bot setWeaponSlotClipAmmo("primary", 0); level.bot setWeaponSlotAmmo("primary", 30); pc = level.bot getWeaponSlotClipAmmo("pistol"); used = "none"; inview = 0; trail = ""; back = false; re = false; level.bot.codbot_hold = true; // no running for cover here, that has its own test
	for(i = 0; i < 160; i++) { wait 0.05; w = level.bot getCurrentWeapon(); if(level.bot.f_visible) inview++; if(i % 16 == 15) { b = level.bot; vis = "0"; if(b.f_visible) vis = "1"; trail = trail + "[" + vis + " " + w + " clip " + b getWeaponSlotClipAmmo("primary") + " pistol " + b getWeaponSlotClipAmmo("pistol") + " " + b.f_mode + " " + b.nav_state + " d " + (int)distance(b.origin, level.foe.origin) + " want " + b.f_weapon + "]"; } if(w == level.bot getWeaponSlotWeapon("pistol") && level.bot getWeaponSlotClipAmmo("pistol") < pc) used = w; }
	level.bot.codbot_hold = undefined; hideMate(q[0], q[1]); o = pair(500, 900, true); level.foe setOrigin(o[1] + (0,0,2)); level.bot setOrigin(o[0] + (0,0,2)); level.bot maps\mp\gametypes\_codbots_fight::reset();
	for(i = 0; i < 120 && !(back && re); i++) { wait 0.05; back = (level.bot getCurrentWeapon() == level.bot getWeaponSlotWeapon("primary")); re = (level.bot getWeaponSlotClipAmmo("primary") > 0); }
	if(used == "none" && inview < 40 && !isDefined(level.sideagain)) { level.sideagain = true; sidearm(); return; } // the enemy was out of view: once more elsewhere
	if(used == "none") logPrint("DBG;sidearm;in view " + inview + " of 160;" + trail + "\n");
	t("sidearm_and_reload", used != "none" && back && re, "empty rifle: fired " + used + ", then back to the rifle: " + back + ", reloaded: " + re + " (" + level.bot getWeaponSlotClipAmmo("primary") + " rounds)");
}
grenade()
{
	n = 4; near = 0; note = ""; thrown = 0;
	for(r = 0; r < n; r++)
	{
		ready(); q = pair(420, 950, false); if(!isDefined(q)) continue; hideMate(q[0], q[1]); park(level.foe, level.nav_o[1]); park(level.bot, q[0]); face(level.bot, q[1]); wait 0.4;
		level.bot setWeaponSlotClipAmmo("grenade", 3); level.bot.f_last = q[1]; level.bot.f_lasttime = getTime(); level.bot.codbot_busy = true; wait 0.1;
		level.watch = undefined; level thread follow(level.bot); ok = level.bot maps\mp\gametypes\_codbots_fight::toss(); if(!ok) { note = note + "refused, "; level notify("stopfollow"); level.bot.codbot_busy = undefined; continue; }
		thrown++; level.bot maps\mp\gametypes\_codbots_fight::forget(); wait 4.2; if(!isDefined(level.watch)) { note = note + "lost, "; continue; }
		m = distance(level.watch, q[1]); note = note + (int)distance(q[0], q[1]) + " away missed by " + (int)m + ", "; if(m < 260) near++;
		level.bot.codbot_busy = undefined;
	}
	t("grenade", thrown > 0 && near * 2 >= thrown, near + " of " + thrown + " went off within 260 units: " + note);
}
follow(b) { level endon("stopfollow"); e = undefined; for(i = 0; i < 120 && !isDefined(e); i++) { wait 0.05; g = getEntArray("grenade", "classname"); if(g.size > 0) e = g[0]; } while(isDefined(e)) { level.watch = e.origin; wait 0.05; } }
// Four grenades thrown at the bot's feet. What matters is whether it would have lived.
flee()
{
	level.fleenote = ""; lived = 0; n = 0;
	for(r = 0; r < 4; r++) { h = fleeOnce(); if(h < 0) continue; n++; if(h < 100) lived++; }
	t("flee_grenade", n > 0 && lived * 4 >= n * 3, "survived " + lived + " of " + n + ": " + level.fleenote);
}
fleeOnce()
{
	ready(); q = pair(250, 350, false); if(!isDefined(q)) return 0 - 1; hideMate(q[0], q[1]); level.bot.health = 1000000; park(level.bot, q[0]); level.foe.health = 1000000; park(level.foe, q[1]); a = vectorToAngles(q[1] - q[0]); level.bot setPlayerAngles((0, a[1] + 180, 0));
	g = level.foe getWeaponSlotWeapon("grenade"); if(g == "none") { level.foe giveWeapon("fraggrenade_mp"); g = level.foe getWeaponSlotWeapon("grenade"); } if(!isDefined(level.cb_windex[g])) return 0 - 1;
	ix = level.cb_windex[g] * 4194304; level.foe setWeaponSlotClipAmmo("grenade", 3); b = vectorToAngles(q[0] - q[1]); level.foe setPlayerAngles((35, b[1], 0)); level.bot maps\mp\gametypes\_codbots_fight::reset();
	level.foe keys(ix); wait 1.1; level.foe keys(ix + 1); wait 0.8; level.foe keys(ix); s = level.bot.origin; near = 100000; e = undefined;
	for(i = 0; i < 90; i++) { wait 0.05; n = getEntArray("grenade", "classname"); if(n.size > 0) { e = n[0].origin; d = distance(e, level.bot.origin); if(d < near) near = d; } else if(isDefined(e)) break; }
	wait 0.2; hurt = 1000000 - level.bot.health; level.foe keys(0); if(!isDefined(e)) return 0 - 1;
	level.fleenote = level.fleenote + (int)distance(level.bot.origin, e) + " away (moved " + (int)distance(s, level.bot.origin) + ") took " + hurt + ", ";
	return hurt;
}

// ---- bushes ----
// Two places with nothing solid but plenty of leaves between them, at every height that matters.
leafy(a, b)
{
	for(z = 20; z <= 60; z = z + 20)
	{
		t = bulletTrace(a + (0,0,60), b + (0,0,z), false, undefined); if(t["fraction"] < 1) return false;
		if(!(maps\mp\gametypes\_codbots_sight::greenerThan(a + (0,0,60), b + (0,0,z), 45))) return false; // well hidden, not a borderline case
	}
	return true;
}
bushPair(lo, hi)
{
	for(k = 0; k < 9000; k++)
	{
		if(k % 60 == 59) wait 0.05; a = level.nav_o[randomInt(level.nav_o.size)]; b = level.nav_o[randomInt(level.nav_o.size)]; d = distance(a, b);
		if(d < lo || d > hi || !leafy(a, b)) continue; r[0] = a; r[1] = b; return r;
	}
	return undefined;
}
// Someone stands behind a bush. The bot looks straight at it for four seconds and must not notice.
// The same again with bushes switched off shows what it used to do.
behindBush()
{
	iPrintLnBold("An enemy stands behind a bush. The bot must not notice."); spare = 5; n = 5; seen = 0; shots = 0; before = 0; rounds = 0; dist = "";
	for(r = 0; r < n; r++)
	{
		ready(); q = bushPair(250, 1000); if(!isDefined(q)) break; rounds++; dist = dist + (int)distance(q[0], q[1]) + " "; hideMate(q[0], q[1]); level.foe.health = 1000000; level.bot.codbot_hold = true; level.bot.codbot_busy = true;
		park(level.foe, q[1]); park(level.bot, q[0]); face(level.bot, q[1]); wait 0.4; tr = bulletTrace(level.bot.origin + (0,0,60), level.foe.origin + (0,0,42), false, undefined); level.bot.codbot_busy = undefined;
		if(tr["fraction"] < 1 && spare > 0) { spare--; r--; rounds--; level.bot.codbot_hold = undefined; continue; } // settled behind a bump in the ground: not a bush test
		level.bot maps\mp\gametypes\_codbots_fight::reset(); v = false;
		for(i = 0; i < 80; i++) { wait 0.05; if(level.bot.f_visible) v = true; } if(v) seen++; shots = shots + level.bot.shots;
		level.fo_off = true; level.bot.shots = 0; face(level.bot, q[1]); level.bot maps\mp\gametypes\_codbots_fight::reset(); v = false; for(i = 0; i < 40; i++) { wait 0.05; if(level.bot.f_visible) v = true; } if(v) before++;
		level.fo_off = undefined; level.bot.codbot_hold = undefined;
	}
	t("behind_bush", rounds == n && seen == 0 && shots == 0 && before == n, "noticed in " + seen + " of " + rounds + ", shots " + shots + "; with bushes ignored, as before: noticed in " + before + " of " + rounds + "; distances " + dist);
}
// Seen in the open, then slips behind a bush and walks about there. The bot must keep to the place it last saw.
ducksBehindBush() { iPrintLnBold("Seen in the open, then gone behind a bush. The bot must keep to the last place it saw."); for(tries = 1; tries <= 14; tries++) if(duckOnce(tries)) return; t("ducks_behind_bush", false, "no clean place in " + (tries - 1) + " tries"); }
duckOnce(tries)
{
	ready(); level.bot.codbot_hold = true; open = undefined;
	for(k = 0; k < 25 && !isDefined(open); k++)
	{
		q = bushPair(300, 900); if(!isDefined(q)) break; ok = true;
		for(x = -60; x <= 60 && ok; x = x + 60) for(y = -60; y <= 60; y = y + 60) if(clearView(q[0], q[1] + (x,y,0))) { ok = false; break; }
		if(!ok) continue; for(j = 0; j < 150; j++) { o = level.nav_o[randomInt(level.nav_o.size)]; d = distance(o, q[1]); if(d > 120 && d < 500 && distance(o, q[0]) > 250 && clearView(q[0], o)) { open = o; break; } }
	}
	if(!isDefined(open)) { level.bot.codbot_hold = undefined; return false; }
	hideMate(q[0], q[1]); level.foe.health = 1000000; level.bot.health = 1000000; park(level.bot, q[0]); park(level.foe, open); face(level.bot, open); level.bot maps\mp\gametypes\_codbots_fight::reset(); wait 1.6;
	if(!level.bot.f_visible) { level.bot.codbot_hold = undefined; return false; }
	level.foe setOrigin(q[1] + (0,0,2)); wait 0.3; if(level.bot.f_visible) { level.bot.codbot_hold = undefined; t("ducks_behind_bush", false, "still seen right after slipping behind the bush"); return true; }
	a0 = level.bot.f_last; level.bot.shots = 0; drift = 0; walked = 0; was = level.foe.origin; out = false; solid = 0;
	for(i = 0; i < 40; i++)
	{
		level.foe setPlayerAngles((0, i * 30, 0)); level.foe keys(65536); wait 0.05; walked = walked + distance(level.foe.origin, was); was = level.foe.origin;
		if(isDefined(level.bot maps\mp\gametypes\_codbots_fight::sees(level.foe))) out = true; tr = bulletTrace(level.bot.origin + (0,0,60), level.foe.origin + (0,0,40), false, undefined); if(tr["fraction"] < 1) solid++;
		if(distance(level.bot.f_last, a0) > drift) drift = distance(level.bot.f_last, a0);
	}
	level.foe keys(0); wait 0.5; if(out) { level.bot.codbot_hold = undefined; return false; }
	aimed = level.bot.shots; level.foe setOrigin(open + (0,0,2)); s = getTime(); for(i = 0; i < 60 && !level.bot.f_visible; i++) wait 0.05; re = getTime() - s; level.bot.shots = 0; wait 3; level.bot.codbot_hold = undefined;
	t("ducks_behind_bush", drift < 1 && aimed == 0 && re < 1500 && level.bot.shots > 0, "enemy walked " + (int)walked + " behind the leaves (bullets could reach them " + (40 - solid) + " of 40 times), memory moved " + (int)drift + ", shots " + aimed + "; back in the open: noticed after " + re + " ms, fired " + level.bot.shots + " (try " + tries + ")");
	return true;
}
// Someone fires out of a bush. The rounds hurt, the bot turns that way, but it still does not see them.
shotThroughBush()
{
	iPrintLnBold("Shot from inside a bush. The bot turns that way, but must not see the shooter."); hits = 0; turned = 0; seen = 0; exact = 0; rounds = 0; n = 4; off = "";
	for(r = 0; r < n; r++)
	{
		ready(); q = bushPair(300, 700); if(!isDefined(q)) break; hideMate(q[0], q[1]); level.bot.health = 1000000; level.foe.health = 1000000; level.bot.codbot_hold = true; park(level.bot, q[0]); park(level.foe, q[1]);
		a = vectorToAngles(q[1] - q[0]); level.bot setPlayerAngles((0, a[1] + 110, 0)); level.bot maps\mp\gametypes\_codbots_fight::reset(); wait 0.3; b = vectorToAngles(level.bot.origin + (0,0,42) - (level.foe.origin + (0,0,60))); level.foe setPlayerAngles((b[0], b[1], 0)); level.foe keys(16); wait 0.5;
		h = level.bot.health; for(k = 0; k < 6 && level.bot.health == h; k++) { level.foe keys(17); wait 0.1; level.foe keys(16); if(level.bot.health == h) wait 0.5; } level.foe keys(0); rounds++;
		if(level.bot.health == h) { level.bot.codbot_hold = undefined; continue; } hits++; wait 1.2; w = maps\mp\gametypes\_codbots_fight::abs(maps\mp\gametypes\_codbots_fight::wrap(a[1] - level.bot.angles[1])); if(w < 35) turned++; if(level.bot.f_visible) seen++;
		m = distance(level.bot.f_hurtpos, level.foe.origin); off = off + (int)m + " "; level.bot.codbot_hold = undefined;
	}
	t("shot_through_bush", hits > 0 && turned == hits && seen == 0, "hit in " + hits + " of " + rounds + " rounds, turned towards it " + turned + ", saw the shooter " + seen + "; its idea of where was off by " + off);
}
