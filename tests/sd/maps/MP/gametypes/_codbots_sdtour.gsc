// Bots at the bomb zones, one case per round. test_cases is a list such as "p0,p1" or "d0,d1,d0":
//   p<zone>  five attackers with nobody in the way: they should plant there, stay close, and get away before it explodes
//   d<zone>  somebody has planted somewhere in that zone: five defenders should find the bomb and defuse it in time
//   x<zone>  as p, but someone of the other side turns up while the first of them is planting: he should break off, fight, and plant after all
//   y<zone>  as d, but someone turns up while the bomb is being defused, with time to spare
//   z<zone>  the same with no time to spare: carry on
//   h<zone>  someone who is not a bot, on the bots' side, goes for that zone while the bots are sent to the other one: they should come along,
//            and leave the planting to that person
//   g<zone>  someone who is not a bot guards that zone together with the bots, and defuses the bomb there: the bots share out the zones with
//            that person in mind and leave the defusing alone
//   m<zone>  as p, but a bot of the other side is put right next to the one who plants, a moment before the bomb is in: one of them should win quickly
//   k<zone>  as d, but the bots are put here and there around the bomb just before it explodes: who survives, and who does not?
// The other side has someone who is out of everyone's sight below the map, so that the round goes on.
main()
{
	while(!isDefined(level.codbots)) wait 0.05;
	list = maps\mp\gametypes\_codbots_skill::split(getCvar("test_cases"), ","); attack = (list[0][0] == "p" || list[0][0] == "x" || list[0][0] == "h" || list[0][0] == "m"); mine = game["defenders"]; theirs = game["attackers"]; if(attack) { mine = game["attackers"]; theirs = game["defenders"]; }
	if(!isDefined(game["st_on"]))
	{
		game["st_on"] = true; wait 5.5; names[0] = "Bill"; names[1] = "Sam"; names[2] = "Joe"; names[3] = "Tom"; names[4] = "Walt"; k = getCvarInt("test_bots"); if(k < 1) k = 5;
		for(i = 0; i < k; i++) { maps\mp\gametypes\_codbots::addBot(names[i], mine, ""); wait 0.3; }
		for(i = 0; i < 2; i++) { stranger(theirs); wait 0.2; }
		if(list[0][0] == "h" || list[0][0] == "g") stranger(mine); if(list[0][0] == "m") maps\mp\gametypes\_codbots::addBot("Jack", theirs, "");
		return;
	}
	if(!game["matchstarted"]) return;
	if(!isDefined(game["st_n"])) game["st_n"] = 0; n = game["st_n"]; game["st_n"] = n + 1; if(n >= list.size) { logPrint("ST;END\n"); return; }
	level thread menus(); what = list[n]; kind = what[0]; at = 0; if(what[1] == "1") at = 1;
	while(!level.sd_on) wait 0.05;
	s = strangers(theirs); for(i = 0; i < s.size; i++) s[i] thread below(at, i); mate = undefined; if(kind == "h" || kind == "g") { l = strangers(mine); mate = l[0]; mate thread person(at, kind); level thread shares(mate, at, kind); }
	if(kind == "h") { maps\mp\gametypes\_codbots_sd::switchTo(1 - at, "test"); level.sd_switched = false; } else if(attack) { maps\mp\gametypes\_codbots_sd::switchTo(at, "test"); if(kind == "x") level thread surprise(s[0], at, kind); if(kind == "m") level thread brawl(theirs, what); } else { wait 11; s[1] thread plants(at); if(kind == "y" || kind == "z") level thread surprise(s[0], at, kind); if(kind == "k") level thread scatter(); }
	t0 = getTime(); while(!level.bombplanted && !level.roundended && getTime() - t0 < 150000) wait 0.05;
	if(!level.bombplanted) { logPrint("ST;" + what + ";FAIL;no bomb planted\n"); report(); if(!level.roundended) level thread maps\mp\gametypes\sd::endRound("draw"); return; }
	t1 = getTime(); if(attack) logPrint("ST;" + what + ";planted;" + (t1 - t0) * 0.001 + ";" + level.bombmodel.origin + "\n"); alive = 0; p = getEntArray("player", "classname"); for(i = 0; i < p.size; i++) if(isDefined(p[i].codbot) && p[i].sessionstate == "playing") alive++;
	if(kind == "m") return;
	close = 0; samples = 0;
	while(!level.roundended && getTime() - t1 < 63000)
	{
		wait 0.25; if(getTime() - t1 > 58000 && isDefined(level.sd_bomb)) { p = getEntArray("player", "classname"); for(i = 0; i < p.size; i++) if(isDefined(p[i].codbot) && p[i].sessionstate == "playing") { p[i].st_d = distance(p[i].origin, level.sd_bomb); p[i].st_h = ""; if(isDefined(p[i].sd_sheltered) && p[i].sd_sheltered) p[i].st_h = " sheltered"; } }
		if(getTime() - t1 > 45000) continue; samples++; p = getEntArray("player", "classname"); for(i = 0; i < p.size; i++) if(isDefined(p[i].codbot) && p[i].sessionstate == "playing" && isDefined(level.sd_bomb) && distance(p[i].origin, level.sd_bomb) < 1000) close++;
	}
	took = (getTime() - t1) * 0.001; left = 0; p = getEntArray("player", "classname"); for(i = 0; i < p.size; i++) if(isDefined(p[i].codbot) && p[i].sessionstate == "playing") left++;
	if(attack) for(i = 0; i < p.size; i++) if(isDefined(p[i].st_d)) logPrint("STE;" + (int)p[i].st_d + p[i].st_h + ";" + p[i].sessionstate + "\n"); // how far from it everybody was
	if(attack) { r = "ok"; if(!level.bombexploded || left < alive) r = "FAIL"; logPrint("ST;" + what + ";" + r + ";exploded " + level.bombexploded + ";" + left + " of " + alive + " got away;" + (close / samples) + " close by\n"); }
	else { r = "ok"; if(level.bombexploded) r = "FAIL"; logPrint("ST;" + what + ";" + r + ";over after " + took + ";exploded " + level.bombexploded + ";" + level.sd_bomb + ";" + left + " of " + alive + " alive\n"); if(r == "FAIL") report(); }
	if(!level.roundended) { logPrint("ST;" + what + ";FAIL;the round went on\n"); level thread maps\mp\gametypes\sd::endRound("draw"); }
}
stranger(team)
{
	w["american"] = "m1garand_mp"; w["british"] = "enfield_mp"; w["russian"] = "mosin_nagant_mp"; w["german"] = "kar98k_mp";
	p = addtestclient(); wait 0.4; p notify("menuresponse", game["menu_team"], team); wait 0.3; p notify("menuresponse", game["menu_weapon_" + team], w[game[team]]);
}
strangers(team) { p = getEntArray("player", "classname"); o = []; for(i = 0; i < p.size; i++) if(!isDefined(p[i].codbot) && (!isDefined(team) || p[i].pers["team"] == team)) o[o.size] = p[i]; return o; }
// A person on the bots' side: stands at the zone, plants there after a while, or defuses the bomb.
person(n, kind)
{
	self.awe_invulnerable = true; o = level.sd_plant[n][0]["o"]; self setOrigin(o + (0,0,2));
	if(kind == "h") { wait 25; for(k = 0; k < 160 && !level.bombplanted; k++) { self hold(64); wait 0.05; } self hold(0); logPrint("ST;person;planted " + level.bombplanted + "\n"); return; }
	while(!level.bombplanted) wait 0.05; wait 1; while(level.sd_phase != "bomb") wait 0.05; if(level.sd_reach.size > 0) self setOrigin(level.sd_reach[0]["o"] + (0,0,2)); wait 0.5;
	for(k = 0; k < 300 && !level.roundended; k++) { a = vectorToAngles(level.sd_bomb + (0,0,7) - (self.origin + (0,0,60))); self setPlayerAngles((maps\mp\gametypes\_codbots_nav::wrap(a[0]), a[1], 0)); self hold(64); wait 0.05; } self hold(0);
}
// Where the bots are meanwhile, and whether any of them does what the person is doing.
shares(who, n, kind)
{
	same = 0; far = 0; k = 0; busy = 0; t0 = getTime(); while(!level.sd_on) wait 0.05;
	while(!level.roundended && getTime() - t0 < 70000) { wait 0.25; if(level.bombplanted && kind == "h") break; p = getEntArray("player", "classname"); for(i = 0; i < p.size; i++) if(isDefined(p[i].codbot) && p[i].sessionstate == "playing") { if(isDefined(p[i].sd_work)) busy++; if(isDefined(p[i].sd_where) && !level.bombplanted) { if(p[i].sd_where == n) same++; else far++; } } if(!level.bombplanted) k++; }
	logPrint("ST;person;on average " + (same / k) + " bots at the same zone, " + (far / k) + " at the other;bots planting or defusing meanwhile " + busy * 0.25 + " s\n");
}
menus() { for(;;) { wait 0.25; s = strangers(); for(i = 0; i < s.size; i++) if(isDefined(s[i].awe_weaponselectmsg)) s[i] notify("menuresponse", game["menu_weapon_" + s[i].pers["team"]], "close"); } }
// Out of sight and out of reach
below(n, i)
{
	self.awe_invulnerable = true; if(!isDefined(self.st_box)) self.st_box = spawn("script_origin", (0,0,0)); self unlink(); self.st_box.origin = level.sd_zone[n] + (i * 100, 0, -2500); self setOrigin(self.st_box.origin); self linkTo(self.st_box);
}
hold(bits) { setCvar("codbots_in" + self getEntityNumber(), 1073741824 + bits); }
// Nothing solid between a and b at this height? The stand-in is put at its place, and it must be one that a person could have walked to.
walkable(a, b, z) { t = bulletTrace(a + (0,0,z), b + (0,0,z), false, self); return (t["fraction"] == 1); }
// tools/nav/sd.js sees to it that there is one of these within 48 units of wherever in the zone a person can stand
beside(n, o) { l = level.sd_plant[n]; for(i = 0; i < l.size; i++) if(distance(l[i]["o"], o) < 48) return true; l = level.sd_near[n]; for(i = 0; i < l.size; i++) if(distance(l[i]["o"], o) < 48) return true; return false; }
plants(n)
{
	level.planttime = 0.3; l = level.sd_plant[n]; z = level.sd_ent[n]; self unlink();
	for(i = 0; i < 40; i++)
	{
		a = l[randomInt(l.size)]["o"]; b = l[randomInt(l.size)]["o"]; k = randomFloat(1); o = a + maps\mp\_utility::vectorScale(b - a, k); if(i > 30) o = a; if(i <= 30 && !(walkable(a, o, 24) && walkable(a, o, 50) && beside(n, o))) continue; t = bulletTrace(o + (0,0,40), o + (0,0,-60), false, self); o = t["position"];
		self setOrigin(o + (0,0,2)); self setPlayerAngles((0, randomInt(360), 0)); wait 0.4; if(!(self isTouching(z))) continue;
		for(k = 0; k < 30 && !level.bombplanted; k++) { self hold(64); wait 0.05; } self hold(0); if(level.bombplanted) break;
	}
	self thread below(n, 1);
}
// Someone appears in plain view of the one who is planting or defusing, some way off.
surprise(who, n, kind)
{
	bot = undefined; done = 0;
	while(!isDefined(bot)) { wait 0.05; if(level.roundended) return; p = getEntArray("player", "classname"); for(i = 0; i < p.size; i++) if(isDefined(p[i].sd_work)) bot = p[i]; }
	if(kind == "z") { while(isDefined(bot.sd_work) && (!isDefined(level.sd_trigger.progresstime) || level.sd_trigger.progresstime < 1.5)) wait 0.05; level.sd_boom = getTime() + 10500; } else wait 1.3; if(!isDefined(bot.sd_work)) { logPrint("ST;surprise;too late\n"); return; } // z: make them think that there is only just enough time
	f = anglesToForward((0, bot.angles[1], 0)); best = undefined;
	for(d = 420; d > 100 && !isDefined(best); d = d - 60) for(y = 0; y < 60 && !isDefined(best); y = y + 20)
	{
		f = anglesToForward((0, bot.angles[1] + y - 20, 0)); o = bot.origin + (f[0] * d, f[1] * d, 0); t = bulletTrace(o + (0,0,60), o + (0,0,-80), false, undefined); if(t["fraction"] == 1 || t["fraction"] == 0) continue; o = t["position"] + (0,0,2);
		t = bulletTrace(bot maps\mp\gametypes\_codbots_fight::eye(), o + (0,0,42), false, bot); if(t["fraction"] == 1) best = o;
	}
	if(!isDefined(best)) { logPrint("ST;surprise;no room\n"); return; }
	who unlink(); who setOrigin(best); who.awe_invulnerable = undefined; at = getTime(); logPrint("ST;surprise;" + bot getEntityNumber() + ";" + distance(best, bot.origin) + " away;" + (int)maps\mp\gametypes\_codbots_sd::timeLeft() + " s left\n");
	stop = 0; for(k = 0; k < 160 && who.sessionstate == "playing"; k++) { wait 0.05; if(stop == 0 && !isDefined(bot.sd_work)) stop = getTime() - at; }
	dead = "alive"; if(who.sessionstate != "playing") dead = "dead after " + (getTime() - at) * 0.001; logPrint("ST;surprise;broke off after " + stop + " ms;stranger " + dead + "\n"); if(who.sessionstate == "playing") who thread below(n, 0);
}
report()
{
	p = getEntArray("player", "classname");
	for(i = 0; i < p.size; i++) if(isDefined(p[i].codbot)) { j = "none"; if(isDefined(p[i].sd_job)) j = p[i].sd_job; d = "none"; if(isDefined(p[i].sd_dest)) d = p[i].sd_dest; w = "-"; if(isDefined(p[i].sd_where)) w = p[i].sd_where; logPrint("ST;bot;" + p[i].name + ";" + p[i].sessionstate + ";" + p[i].origin + ";" + p[i].nav_state + ";job " + j + " at " + w + ";to " + d + "\n"); }
}
scatter()
{
	while(!level.bombplanted) wait 0.05; t0 = getTime(); p = getEntArray("player", "classname"); for(i = 0; i < p.size; i++) if(isDefined(p[i].codbot)) { p[i].codbot_busy = true; p[i] maps\mp\gametypes\_codbots::setInput(0); }
	wait 57.5; b = level.bombmodel.origin; used = [];
	for(i = 0; i < p.size; i++)
	{
		if(!isDefined(p[i].codbot) || p[i].sessionstate != "playing") continue; hide = (i % 5 != 0);
		for(k = 0; k < 400; k++) { w = randomInt(level.nav_o.size); o = level.nav_o[w]; d = distance(o, b); if(d < 120 || d > 540 || isDefined(used[w])) continue; c = maps\mp\gametypes\_codbots_sd::clearly(b + (0,0,10), o + (0,0,40), undefined); if(hide && c) continue; if(!hide && !c) continue; used[w] = true; p[i] setOrigin(o + (0,0,2)); break; }
	}
	wait 1; for(i = 0; i < p.size; i++) if(isDefined(p[i].codbot)) { p[i].st_d = distance(p[i].origin, b); n = 0; for(z = 5; z < 75; z = z + 13) if(maps\mp\gametypes\_codbots_sd::clearly(b + (0,0,3), p[i].origin + (0,0,z), undefined)) n++; p[i].st_c = n; p[i].st_z = p[i].origin[2] - b[2]; }
	while(!level.bombexploded) wait 0.05; wait 0.5; for(i = 0; i < p.size; i++) if(isDefined(p[i].codbot)) { r = "dead"; if(p[i].sessionstate == "playing") r = "alive, health " + p[i].health; logPrint("STK;" + (int)p[i].st_d + " away;" + (int)p[i].st_z + " higher;" + p[i].st_c + " of 6 in view;" + r + "\n"); }
}
brawl(team, what)
{
	p = getEntArray("player", "classname"); foe = undefined; for(i = 0; i < p.size; i++) if(isDefined(p[i].codbot) && p[i].pers["team"] == team) foe = p[i]; foe.codbot_busy = true; foe setOrigin((level.sd_zone[0][0], level.sd_zone[0][1], -3000)); box = spawn("script_origin", foe.origin); foe linkTo(box); foe.awe_invulnerable = true;
	bot = undefined; while(!isDefined(bot)) { wait 0.05; p = getEntArray("player", "classname"); for(i = 0; i < p.size; i++) if(isDefined(p[i].sd_work) && p[i] != foe && isDefined(level.sd_ent[p[i].sd_where]) && isDefined(level.sd_ent[p[i].sd_where].progresstime) && level.sd_ent[p[i].sd_where].progresstime > 4.3 && isDefined(level.sd_ent[p[i].sd_where].planting)) bot = p[i]; }
	f = anglesToForward((0, bot.angles[1] + 180, 0)); for(y = 0; y < 360; y = y + 45) { f = anglesToForward((0, bot.angles[1] + 180 + y, 0)); o = bot.origin + (f[0] * 34, f[1] * 34, 0); t = bulletTrace(o + (0,0,60), o + (0,0,4), false, undefined); if(t["fraction"] > 0.9) break; }
	foe unlink(); foe setOrigin(o + (0,0,2)); foe.codbot_busy = undefined; foe.awe_invulnerable = undefined; t0 = getTime(); for(i = 0; i < p.size; i++) if(p[i] != bot && p[i] != foe && isDefined(p[i].codbot)) p[i].codbot_busy = true;
	for(k = 0; k < 30 && bot.sessionstate == "playing" && foe.sessionstate == "playing"; k++) { if(k % 2 == 0) logPrint("STM;" + (getTime() - t0) + ";" + distance(bot.origin, foe.origin) + " apart;planter " + bot getCurrentWeapon() + " " + bot.health + " " + bot.f_mode + " " + bot.f_visible + ";foe " + foe getCurrentWeapon() + " " + foe.health + " " + foe.f_mode + " " + foe.f_visible + " work " + isDefined(foe.sd_work) + "\n"); wait 0.5; }
	r = "FAIL;both still there"; if(foe.sessionstate != "playing") r = "ok;the planter won"; else if(bot.sessionstate != "playing") r = "ok;the other won"; logPrint("ST;" + what + ";" + r + " after " + (getTime() - t0) * 0.001 + " s\n"); level thread maps\mp\gametypes\sd::endRound("draw");
}
