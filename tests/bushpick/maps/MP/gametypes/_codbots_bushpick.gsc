// Finds places for tests/bushview: two waypoints with leaves between them that the bots' rule only just calls hidden, or only just calls visible.
main()
{
	while(!isDefined(level.nav_ready) || !level.nav_ready) wait 0.1; wait 2; got["seen"] = 0; got["just_seen"] = 0; got["just_hidden"] = 0; got["hidden"] = 0;
	far = getCvarInt("bp_far"); if(far > 0) { fogged(far); return; } // bp_far: where fog hides everything; finds long views instead
	for(k = 0; k < 60000; k++)
	{
		if(k % 60 == 59) wait 0.05; a = level.nav_o[randomInt(level.nav_o.size)]; b = level.nav_o[randomInt(level.nav_o.size)]; d = distance(a, b); if(d < 200 || d > 700) continue;
		e = a + (0,0,60); c = b + (0,0,42); t = bulletTrace(e, c, false, undefined); if(t["fraction"] < 1) continue; if(!g(e, c, 4)) continue;
		n = "seen"; if(g(e, c, 11)) n = "just_seen"; if(g(e, c, 16)) n = "just_hidden"; if(g(e, c, 24)) n = "hidden"; if(got[n] >= 3) continue; got[n]++;
		logPrint("BP;shot(\"" + n + "\", (" + (int)a[0] + "," + (int)a[1] + "," + (int)a[2] + "), (" + (int)b[0] + "," + (int)b[1] + "," + (int)b[2] + "));\n");
	}
	logPrint("BP;END\n");
}
g(e, c, l) { return maps\mp\gametypes\_codbots_sight::greenerThan(e, c, l); }
fogged(far)
{
	for(i = 5; i < 10; i++) got[i] = 0;
	for(k = 0; k < 60000; k++)
	{
		if(k % 80 == 79) wait 0.05; a = level.nav_o[randomInt(level.nav_o.size)]; b = level.nav_o[randomInt(level.nav_o.size)]; d = distance(a, b); i = (int)(d * 10 / far); if(i < 5 || i > 9 || got[i] >= 2) continue;
		e = a + (0,0,60); t = bulletTrace(e, b + (0,0,42), false, undefined); if(t["fraction"] < 1) continue; t = bulletTrace(e, b + (0,0,10), false, undefined); if(t["fraction"] < 1 || g(e, b + (0,0,42), 1)) continue; got[i]++;
		logPrint("BP;shot(\"fog " + (int)(d * 100 / far) + "%\", (" + (int)a[0] + "," + (int)a[1] + "," + (int)a[2] + "), (" + (int)b[0] + "," + (int)b[1] + "," + (int)b[2] + "));\n");
	}
	logPrint("BP;END\n");
}
