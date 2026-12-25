// A bot runs a route with corners in it past a real game client standing still. The client records a demo, which
// tools/runby.js turns into evenly spaced pictures.
main()
{
	if(getCvar("runby_mode") == "legs" || getCvar("runby_mode") == "slow" || getCvar("runby_mode") == "lean") { legs(); return; }
	setCvar("codbots_patrol", "0"); while(!isDefined(level.nav_ready) || !level.nav_ready) wait 0.1; wait 5;
	bot = maps\mp\gametypes\_codbots::addBot("Runner", "axis", "kar98k_mp"); while(bot.sessionstate != "playing") wait 0.1; for(i = 0; i < 16; i++) bot.nav_taste[i] = 1;
	h = undefined; while(!isDefined(h)) { wait 0.5; h = maps\mp\gametypes\_codbots_watch::human(); } wait 2;
	h notify("menuresponse", game["menu_team"], "axis"); wait 0.5; h notify("menuresponse", game["menu_weapon_axis"], "kar98k_mp"); wait 0.5; h closeMenu(); wait 0.5; h closeMenu();
	for(i = 0; i < 100 && h.sessionstate != "playing"; i++) wait 0.1;
	seed = getCvarInt("runby_seed"); n = level.nav_o.size; found = false; tries = 0;
	while(!found && tries < 400)
	{
		tries++; seed = (seed * 137 + 4159) % 100003; a = seed % n; seed = (seed * 137 + 4159) % 100003; b = seed % n; d = distance(level.nav_o[a], level.nav_o[b]); if(d < 550 || d > 900) continue;
		bot maps\mp\gametypes\_codbots_nav::stopMoving(); bot.nav_from = undefined; bot setOrigin(level.nav_o[a] + (0,0,2)); wait 0.1; bot maps\mp\gametypes\_codbots_nav::moveToWaypoint(b); while(bot.nav_state == "planning") wait 0.05;
		if(!isDefined(bot.nav_path)) continue; path = bot.nav_path; if(path.size < 5 || path.size > 12) continue; bend = 0;
		for(i = 1; i + 1 < path.size; i++) { u = vectorNormalize(level.nav_o[path[i]] - level.nav_o[path[i - 1]]); v = vectorNormalize(level.nav_o[path[i + 1]] - level.nav_o[path[i]]); if(vectorDot(u, v) < 0.75) bend++; } if(bend < 2) continue;
		mid = level.nav_o[path[(int)(path.size / 2)]];
		for(k = 0; k < 400 && !found; k++)
		{
			seed = (seed * 137 + 4159) % 100003; c = level.nav_o[seed % n]; dd = distance(c, mid); if(k % 100 == 99) wait 0.05; if(dd < 200 || dd > 420) continue; found = true; hid = 0;
			for(i = 0; i < path.size && found; i++) { if(distance(c, level.nav_o[path[i]]) < 80) found = false; else if(!maps\mp\gametypes\_codbots_sight::clear(c + (0,0,60), level.nav_o[path[i]] + (0,0,40), bot)) hid++; if(hid * 4 > path.size) found = false; }
		}
	}
	if(!found) { logPrint("RB;none\nRB;END\n"); return; }
	logPrint("RB;route " + a + " to " + b + ", " + path.size + " steps, camera " + c + "\n");
	h setOrigin(c + (0,0,2)); wait 0.3; l = vectorToAngles(mid + (0,0,35) - (c + (0,0,60))); h setPlayerAngles((l[0], l[1], 0)); wait 0.5; h setPlayerAngles((l[0], l[1], 0));
	bot maps\mp\gametypes\_codbots_nav::stopMoving(); bot.nav_from = undefined; bot setOrigin(level.nav_o[a] + (0,0,2)); wait 0.6;
	h setClientCvar("cb_act", "record runby"); wait 0.4; h setClientCvar("cb_act", "wait"); wait 0.8;
	bot maps\mp\gametypes\_codbots_nav::moveToWaypoint(b); t = getTime(); wait 0.1; while((bot.nav_state == "moving" || bot.nav_state == "planning") && getTime() - t < 9000) { bot maps\mp\gametypes\_codbots_smooth::note(); wait 0.05; } wait 0.6;
	h setClientCvar("cb_act", "stoprecord"); wait 0.6; h setClientCvar("cb_act", "wait"); logPrint("RB;END\n");
}
// One bot runs straight past the camera three times: forward key only, then with short sidesteps like the steering makes,
// then with the forward key let go now and then. Shows what the game draws for each.
legs()
{
	setCvar("codbots_patrol", "0"); while(!isDefined(level.nav_ready) || !level.nav_ready) wait 0.1; wait 5;
	w = getCvar("runby_gun"); if(w == "") w = "kar98k_mp";
	bot = maps\mp\gametypes\_codbots::addBot("Runner", "axis", w); while(bot.sessionstate != "playing") wait 0.1;
	h = undefined; while(!isDefined(h)) { wait 0.5; h = maps\mp\gametypes\_codbots_watch::human(); } wait 2;
	h notify("menuresponse", game["menu_team"], "axis"); wait 0.5; h notify("menuresponse", game["menu_weapon_axis"], "kar98k_mp"); wait 0.5; h closeMenu(); wait 0.5; h closeMenu();
	for(i = 0; i < 100 && h.sessionstate != "playing"; i++) wait 0.1;
	ok = false; seed = getCvarInt("runby_seed");
	for(k = 0; k < 20000 && !ok; k++) // flat open ground, 760 long, with room for the camera beside it
	{
		if(k % 60 == 59) wait 0.05; seed = (seed * 137 + 4159) % 100003; a = level.nav_o[seed % level.nav_o.size]; seed = (seed * 137 + 4159) % 100003; y = seed % 360; f = anglesToForward((0, y, 0)); r = (f[1], 0 - f[0], 0); ok = true;
		for(j = 0; j <= 19 && ok; j++) { p = a + (f[0] * 40 * j, f[1] * 40 * j, 0); t = bulletTrace(p + (0,0,40), p - (0,0,40), false, undefined); if(t["fraction"] == 1) ok = false; else { g = t["position"][2] - a[2]; if(g > 14 || g < -14) ok = false; } }
		if(!ok) continue; c = a + (f[0] * 380 + r[0] * 330, f[1] * 380 + r[1] * 330, 0); t = bulletTrace(c + (0,0,60), c - (0,0,40), false, undefined); if(t["fraction"] == 1) { ok = false; continue; } c = t["position"];
		for(e = -1; e <= 1 && ok; e++) { side = (r[0] * 18 * e, r[1] * 18 * e, 0); for(z = 20; z <= 60; z = z + 20) { t = bulletTrace(a + side + (0,0,z), a + side + (f[0] * 760, f[1] * 760, z), false, undefined); if(t["fraction"] < 1) ok = false; } }
		for(j = 0; j <= 4 && ok; j++) if(!maps\mp\gametypes\_codbots_sight::clear(c + (0,0,60), a + (f[0] * 190 * j, f[1] * 190 * j, 20), undefined)) ok = false;
	}
	if(!ok) { logPrint("RB;none\nRB;END\n"); return; }
	h setOrigin(c + (0,0,4)); wait 0.3; l = vectorToAngles((0 - r[0], 0 - r[1], 0)); h setPlayerAngles((4, l[1], 0)); wait 0.5; h setPlayerAngles((4, l[1], 0)); h takeAllWeapons(); bot.codbot_busy = true;
	bot maps\mp\gametypes\_codbots::setInput(0); bot setOrigin(a + (0,0,2)); wait 0.8; h setClientCvar("cb_act", "record runby"); wait 0.4; h setClientCvar("cb_act", "wait"); wait 0.8;
	if(getCvar("runby_mode") == "slow") slow(bot, h, a, f, y);
	else if(getCvar("runby_mode") == "lean") lean(bot, a, f, y);
	else for(m = 0; m < 3; m++)
	{
		bot maps\mp\gametypes\_codbots::setInput(0); bot setOrigin(a + (0,0,2)); bot setPlayerAngles((0, y, 0)); wait 0.8; logPrint("RB;pass " + m + ";" + getTime() + "\n");
		for(i = 0; i < 64; i++)
		{
			b = 65536; v = y; n = i % 16; if(m == 1 && n >= 8 && n < 11) { b = b + 262144; v = y + 45; if(getCvar("runby_turn") == "0") v = y; } if(m == 2 && n >= 8 && n < 10) b = 0;
			bot maps\mp\gametypes\_codbots::setInput(b); bot setPlayerAngles((0, y, 0)); logPrint("LG;" + m + ";" + getTime() + ";" + b + ";" + bot.origin + "\n"); wait 0.05;
		}
	}
	bot maps\mp\gametypes\_codbots::setInput(0); wait 0.5; h setClientCvar("cb_act", "stoprecord"); wait 0.6; h setClientCvar("cb_act", "wait"); logPrint("RB;END\n");
}
// The same place, but slowly: steady paces from a crawl to a run, then standing and turning, then stop and go.
slow(bot, h, a, f, y)
{
	p[0] = 28; p[1] = 45; p[2] = 76; p[3] = 127; p[4] = 0; p[5] = -1; n = "codbots_in" + bot getEntityNumber();
	for(m = 0; m < 6; m++)
	{
		go = p[m]; back = go * 218 / 127 * 0.8; if(go < 0) back = 100; setCvar(n, 1073741824); bot setOrigin(a + (f[0] * (380 - back), f[1] * (380 - back), 2)); bot setPlayerAngles((0, y, 0)); wait 0.8; logPrint("RB;pass " + m + ";" + getTime() + "\n"); v = y;
		for(i = 0; i < 32; i++)
		{
			x = go; if(go < 0) { x = 127; if(i % 12 > 6) x = 0; } if(m == 4) { v = v + 6; }
			setCvar(n, 1073741824 + " " + x + " 0"); bot setPlayerAngles((0, v, 0)); logPrint("LG;" + m + ";" + getTime() + ";" + x + ";" + bot.origin + "\n"); wait 0.05;
		}
	}
}
// Full speed past the camera with a steady sideways share: from which one on does the game use its strafing legs?
// The last two change it all the time, the way steering does.
lean(bot, a, f, y)
{
	p[0] = 0; p[1] = 8; p[2] = 20; p[3] = 36; p[4] = 60; p[5] = 127; p[6] = -12; p[7] = -40; n = "codbots_in" + bot getEntityNumber();
	for(m = 0; m < 8; m++)
	{
		setCvar(n, 1073741824); bot setOrigin(a + (f[0] * 170, f[1] * 170, 2)); bot setPlayerAngles((0, y, 0)); wait 0.7; logPrint("RB;pass " + m + ";" + getTime() + "\n");
		for(i = 0; i < 38; i++)
		{
			r = p[m]; if(m > 5) { r = 0 - p[m]; if(i % 4 < 2) r = p[m]; }
			setCvar(n, 1073741824 + " 127 " + r); bot setPlayerAngles((0, y, 0)); logPrint("LG;" + m + ";" + getTime() + ";" + r + ";" + bot.origin + "\n"); wait 0.05;
		}
	}
}
