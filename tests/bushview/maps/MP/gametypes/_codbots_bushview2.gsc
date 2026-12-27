// Puts a real game client in front of bushes with someone behind them and takes a picture, so the bots' idea of
// "hidden" can be compared with what a person sees.
setup()
{
	setCvar("codbots_patrol", "0"); while(!isDefined(level.nav_ready) || !level.nav_ready) wait 0.1; wait 5;
	setCvar("codbots_nextname", "Target"); f = addtestclient(); setCvar("codbots_nextname", ""); wait 0.2; f maps\mp\gametypes\_codbots::setInput(0);
	f notify("menuresponse", game["menu_team"], "axis"); wait 0.2; f notify("menuresponse", game["menu_weapon_axis"], "kar98k_mp");
	h = undefined; while(!isDefined(h)) { wait 0.5; h = maps\mp\gametypes\_codbots_watch::human(); } wait 2;
	h notify("menuresponse", game["menu_team"], "allies"); wait 0.5; g = "m1garand_mp"; if(game["allies"] == "british") g = "enfield_mp"; if(game["allies"] == "russian") g = "mosin_nagant_mp"; h notify("menuresponse", game["menu_weapon_allies"], g); wait 0.5; h closeMenu(); wait 0.5; h closeMenu();
	for(i = 0; i < 100 && (h.sessionstate != "playing" || f.sessionstate != "playing"); i++) wait 0.1; level.bvh = h; level.bvf = f; level.bvn = 0; h setClientCvar("cg_drawgun", "0"); h setClientCvar("cg_draw2d", "0"); wait 6;
}
shot(n, a, b)
{
	h = level.bvh; f = level.bvf; h setOrigin(a + (0,0,2)); f setOrigin(b + (0,0,2)); wait 0.3; v = vectorToAngles(f.origin + (0,0,42) - (h.origin + (0,0,60))); h setPlayerAngles((v[0], v[1], 0)); f setPlayerAngles((0, v[1] + 180, 0)); wait 0.5;
	e = h.origin + (0,0,60); c = "hidden"; if(maps\mp\gametypes\_codbots_sight::clear(e, f.origin + (0,0,42), h)) c = "visible"; d = "hidden"; if(maps\mp\gametypes\_codbots_sight::clear(e, f.origin + (0,0,60), h)) d = "visible";
	t = bulletTrace(e, f.origin + (0,0,42), false, h); s = "bullets pass"; if(t["fraction"] < 1) s = "SOLID in the way";
	logPrint("BV;" + level.bvn + ";" + n + ";" + (int)distance(a, b) + " units;chest " + c + ";head " + d + ";" + s + ";" + h getStance() + " at " + h.origin + " asked " + a + " view " + h.angles + "\n"); level.bvn++;
	h setClientCvar("cb_act", "vstr cb_shot"); wait 1.2;
}
