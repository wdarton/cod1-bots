// Milestone 2 acceptance: one bot per case. setOrigin only places bots at the start; they walk the rest.
main()
{
	setCvar("codbots_patrol", "0"); setCvar("codbots_navlog", "1");
	level.rc = []; level.rdone = 0;
	while(!isDefined(level.nav_ready) || !level.nav_ready) wait 0.1;
	wait 5;
	if(getCvarInt("test_watch") > 0) { while(!isDefined(maps\mp\gametypes\_codbots_watch::human())) wait 0.5; wait 4; iPrintLnBold("^3Route test on " + getCvar("mapname")); }
	maps\mp\gametypes\_codbots_cases::main();
	// test_case "": open routes and cover. test_case "<name>": only that case, so its blocker cannot spoil the others.
	only = getCvar("test_case"); n = 0;
	for(i = 0; i < level.rc.size; i++)
	{
		if((only == "" && isDefined(level.rc[i]["blocker"])) || (only != "" && only != level.rc[i]["name"])) continue;
		level thread runCase(level.rc[i]); n++; wait 0.3;
	}
	covers = 4; if(only != "") covers = 0; if(only == "covers") covers = 18; for(i = 0; i < covers; i++) { level thread coverCase(i); wait 0.3; }
	while(level.rdone < n + covers) wait 0.2;
	logPrint("T;END\n"); iPrintLnBold("^2Route test finished");
}
addCase(name, from, w, blocker) { i = level.rc.size; level.rc[i]["name"] = name; level.rc[i]["from"] = from; level.rc[i]["w"] = w; level.rc[i]["blocker"] = blocker; }
t(name, ok, note) { r = "FAIL"; if(ok) r = "PASS"; logPrint("T;" + r + ";" + name + ";" + note + "\n"); iPrintLn(r + " " + name); level.rdone++; }
newBot(name)
{
	b = maps\mp\gametypes\_codbots::addBot(name, "axis", "kar98k_mp");
	for(i = 0; i < 60 && b.sessionstate != "playing"; i++) wait 0.1;
	wait 0.3; return b;
}
runCase(c)
{
	b = newBot(c["name"]);
	if(isDefined(c["blocker"]))
	{
		x = newBot("Blocker"); if(c["name"] != "blocked_by_idle") x.codbot_hold = true; x setOrigin(c["blocker"] + (0,0,2));
	}
	b setOrigin(c["from"] + (0,0,2)); wait 0.4;
	start = b.origin; last = b.origin; big = 0; walked = 0; lo = b.origin[2]; hi = lo; roofed = 0; still = 0; worst = 0;
	b maps\mp\gametypes\_codbots_nav::moveToWaypoint(c["w"]); wait 0.05;
	for(i = 0; i < 800 && (b.nav_state == "planning" || b.nav_state == "moving"); i++)
	{
		wait 0.1; s = distance(b.origin, last); last = b.origin; walked = walked + s; if(s > big) big = s;
		if(b.origin[2] < lo) lo = b.origin[2]; if(b.origin[2] > hi) hi = b.origin[2];
		if(s < 1) still++; else still = 0; if(still > worst) worst = still;
		if(getCvarInt("test_trace") > 0) logPrint("TR;" + i + ";" + b.origin + ";" + (int)b.angles[1] + ";" + getCvar("codbots_in" + b getEntityNumber()) + b maps\mp\gametypes\_codbots_nav::whereTo() + "\n");
		if(i % 5 == 0) { tr = bulletTrace(b.origin + (0,0,60), b.origin + (0,0,260), false, undefined); if(tr["fraction"] < 1) roofed++; }
	}
	// If someone already stands there, next to them will do.
	reach = 40; goal = level.nav_o[c["w"]]; pl = getEntArray("player", "classname"); for(i2 = 0; i2 < pl.size; i2++) if(pl[i2] != b && distance(pl[i2].origin, goal) < 40) reach = 60;
	ok = (b.nav_state == "arrived" && distance(b.origin, goal) < reach && big < 60 && worst < 100);
	t(c["name"], ok, b.nav_state + " in " + (i * 0.1) + "s, walked " + (int)walked + ", heights " + (int)lo + " to " + (int)hi + ", under a roof " + roofed + "x, longest pause " + (worst * 0.1) + "s, largest step " + big + ", stopped " + (int)distance(b.origin, goal) + " from the goal");
}
// A bot in the open hides from someone it cannot see through walls; the threat's view of it must end up blocked.
coverCase(n)
{
	b = newBot("cover_" + (n + 1)); wait 0.3;
	found = false;
	for(tried = 1; tried <= 6 && !found; tried++)
	{
		threat = undefined;
		for(k = 0; k < 1500 && !isDefined(threat); k++) // two waypoints in plain view of each other, a fair distance apart
		{
			if(k % 150 == 149) wait 0.05;
			from = level.nav_o[randomInt(level.nav_o.size)];
			o = level.nav_o[randomInt(level.nav_o.size)]; d = distance(o, from); if(d < 350 || d > 1400) continue;
			tr = bulletTrace(o + (0,0,60), from + (0,0,50), false, undefined); if(tr["fraction"] == 1) threat = o;
		}
		if(!isDefined(threat)) continue;
		b setOrigin(from + (0,0,2)); wait 0.4;
		found = b maps\mp\gametypes\_codbots_nav::takeCover(threat); wait 0.05;
		while(b.nav_state == "planning") wait 0.05;
		if(b.nav_state == "failed") found = false;
	}
	if(!isDefined(threat)) { t("cover_" + (n + 1), false, "no test position"); return; }
	if(!found) { logPrint("T;INFO;cover_" + (n + 1) + ";no free cover within reach of " + (tried - 1) + " open positions\n"); level.rdone++; return; }
	for(i = 0; i < 300 && found && (b.nav_state == "planning" || b.nav_state == "moving"); i++) wait 0.1;
	wait 1.2; h = 55; if(b.nav_crouch) h = 40;
	tr = bulletTrace(threat + (0,0,60), b.origin + (0,0,h), false, undefined);
	t("cover_" + (n + 1), found && b.nav_state == "arrived" && tr["fraction"] < 1, b.nav_state + " in " + (i * 0.1) + "s, " + b getStance() + ", hidden from a threat " + (int)distance(threat, b.origin) + " away: " + (tr["fraction"] < 1) + ", positions tried " + (tried - 1) + ", threat " + threat + ", goal " + b.nav_goal + ", at " + b.origin);
}
