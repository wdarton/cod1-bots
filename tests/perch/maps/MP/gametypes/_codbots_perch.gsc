// Spawn points the route data has no way out of: does anybody get away from there by running off in any direction, and in what state?
// perch_extra adds points: "x y z x y z ..."
main()
{
	setCvar("codbots_patrol", "0"); while(!isDefined(level.nav_ready) || !level.nav_ready) wait 0.1; wait 5;
	p = []; for(i = 0; i < level.nav_perch.size; i++) p[p.size] = level.nav_perch[i];
	t = getCvar("perch_extra"); if(t != "") { v = maps\mp\gametypes\_codbots_skill::split(t, " "); for(i = 0; i + 2 < v.size; i += 3) p[p.size] = ((int)v[i], (int)v[i + 1], (int)v[i + 2]); }
	level.pe_done = 0; for(i = 0; i < p.size; i++) { level thread one(p[i], i); wait 0.3; }
	while(level.pe_done < p.size) wait 0.2;
	logPrint("PE;END\n");
}
one(o, n)
{
	b = maps\mp\gametypes\_codbots::addBot("Perch" + n, "axis", "kar98k_mp"); while(b.sessionstate != "playing") wait 0.1; wait 0.5; b.codbot_busy = true;
	for(y = 0; y < 360; y += 45)
	{
		if(b.sessionstate != "playing") { b.codbot_busy = undefined; while(b.sessionstate != "playing") wait 0.1; wait 0.3; b.codbot_busy = true; }
		b.health = 100; b setOrigin(o); wait 0.3; s = b.origin; h = b.health;
		for(i = 0; i < 50 && b.sessionstate == "playing"; i++) { b setPlayerAngles((0, y, 0)); k = 65536; if(i % 20 > 10) k = k + 1048576; b maps\mp\gametypes\_codbots::setInput(k); wait 0.05; }
		if(b.sessionstate == "playing") { b maps\mp\gametypes\_codbots::setInput(0); wait 0.8; }
		logPrint("PE;" + o + ";" + y + ";start " + s + ";end " + b.origin + ";health " + b.health + ";" + b.sessionstate + "\n");
	}
	level.pe_done++;
}
