// One team of bots visits the radios test_from .. test_to one after the other. Nobody stops them: the other team has one
// bot, which stays dead. Every radio should be found, captured, and held until the game takes it away again.
main()
{
	while(!isDefined(level.codbots) || !isDefined(level.radio)) wait 0.05;
	level.wavetime = 8; level.reinforcement_time = 8; level.RadioMaxHold = 2; level.RadioSpawnDelay = 8; level.counter = 8;
	while(!level.hq_on) wait 0.05;
	a = getCvarInt("test_from"); b = getCvarInt("test_to"); some = []; // only these
	for(n = a; n <= b; n++) for(i = 0; i < level.radio.size; i++) if(isDefined(level.radio[i].cb_no) && level.radio[i].cb_no == n) some[some.size] = level.radio[i];
	k = some.size; for(i = 0; k < 2 && i < level.radio.size; i++) if(level.radio[i] != some[0]) { some[1] = level.radio[i]; k++; } // the game needs two
	level.radio = some; objective_add(0, "current", level.radio[0].origin, game["radio_prespawn"]);
	wait 5.5;
	maps\mp\gametypes\_codbots::addBot("Nobody", "axis", ""); wait 0.4; level thread stayDead();
	names[0] = "Bill"; names[1] = "Sam"; names[2] = "Joe"; names[3] = "Tom"; names[4] = "Walt"; names[5] = "Ned";
	for(i = 0; i < 6; i++) { maps\mp\gametypes\_codbots::addBot(names[i], "allies", ""); wait 0.3; }
	if(getCvarInt("test_person") > 0) level thread person();
	done = 0; r = undefined; was = "none"; t0 = getTime(); end = getTime() + getCvarInt("test_seconds") * 1000;
	arrived = 0; in = 0; near = 0; samples = 0; empty = 0; broke = 0; last = 0;
	while(getTime() < end && done < b - a + 1)
	{
		wait 0.25; s = level.hq_state; k = count(); // inside, close by
		if(s != was || (s != "none" && isDefined(r) && isDefined(level.hq_no) && r != level.hq_no))
		{
			if(was == "allies") { done++; logPrint("HT;held;" + r + ";inside " + (in / samples) + ";close by " + (near / samples) + ";nobody inside " + empty * 0.25 + " s of " + samples * 0.25 + "\n"); }
			if(s == "soon" || (s == "open" && was != "soon")) { t0 = getTime(); arrived = 0; broke = 0; last = 0; } if(s == "open") t1 = getTime();
			if(s == "allies") { logPrint("HT;captured;" + level.hq_no + ";first inside after " + (arrived - t0) + " ms;captured " + (getTime() - t1) + " ms after it appeared;capture broken off " + broke + "x\n"); in = 0; near = 0; samples = 0; empty = 0; }
			was = s; if(isDefined(level.hq_no)) r = level.hq_no;
		}
		if(arrived == 0 && k["in"] > 0) arrived = getTime();
		if(s == "open") { if(last > 0 && k["in"] == 0) broke++; last = k["in"]; }
		if(s == "allies" && getTime() - t1 > 0) { samples++; in = in + k["in"]; near = near + k["near"]; if(k["in"] == 0) empty++; }
	}
	if(done < b - a + 1) { x = ""; if(isDefined(level.hq_no)) x = level.hq_no; logPrint("HT;TIMEOUT;at radio " + x + ";" + was + "\n"); report(); }
	logPrint("HT;END\n");
}
count()
{
	k["in"] = 0; k["near"] = 0; if(!isDefined(level.hq_no)) return k; p = getEntArray("player", "classname");
	for(i = 0; i < p.size; i++) if(p[i].pers["team"] == "allies" && p[i].sessionstate == "playing") { if(p[i] maps\mp\gametypes\_codbots_hq::inCircle(0)) k["in"]++; else if(distance(p[i].origin, level.hq_origin) < 1000) k["near"]++; }
	return k;
}
report()
{
	p = getEntArray("player", "classname");
	for(i = 0; i < p.size; i++) { j = "none"; if(isDefined(p[i].hq_job)) j = p[i].hq_job; d = "none"; if(isDefined(p[i].hq_dest)) d = p[i].hq_dest; logPrint("HT;bot;" + p[i].name + ";" + p[i].sessionstate + ";" + p[i].origin + ";" + p[i].nav_state + ";job " + j + ";to " + d + "\n"); }
}
// Someone who is not one of ours stands in the circle all the time: one bot less should go in.
person()
{
	w = "m1garand_mp"; if(game["allies"] == "british") w = "enfield_mp"; if(game["allies"] == "russian") w = "mosin_nagant_mp";
	p = addtestclient(); wait 0.4; p notify("menuresponse", game["menu_team"], "allies"); wait 0.3; p notify("menuresponse", game["menu_weapon_allies"], w); at = -1; bots = 0; n = 0; was = "none";
	for(;;)
	{
		wait 0.25; if(isDefined(p.awe_weaponselectmsg)) p notify("menuresponse", game["menu_weapon_allies"], "close"); if(p.sessionstate != "playing" || !isDefined(level.hq_no)) continue;
		if(at != level.hq_no || !(p maps\mp\gametypes\_codbots_hq::inCircle(0))) { at = level.hq_no; p setOrigin(level.hq_in[at][0]["o"] + (0,0,4)); }
		if(level.hq_state == "allies") { q = getEntArray("player", "classname"); n++; for(i = 0; i < q.size; i++) if(isDefined(q[i].codbot) && q[i].sessionstate == "playing" && q[i] maps\mp\gametypes\_codbots_hq::inCircle(0)) bots++; }
		if(was == "allies" && level.hq_state != "allies" && n > 0) { logPrint("HT;person;" + (bots / n) + " bots beside a person\n"); bots = 0; n = 0; }
		was = level.hq_state;
	}
}
stayDead()
{
	for(;;)
	{
		wait 0.2; p = getEntArray("player", "classname");
		for(i = 0; i < p.size; i++) if(p[i].pers["team"] == "axis" && p[i].sessionstate == "playing") { p[i] suicide(); p[i] thread stay(); }
	}
}
stay() { self endon("disconnect"); wait 2.3; self notify("end_respawn"); }
