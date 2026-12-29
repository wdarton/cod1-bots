// MOD=mod,tests/foot node tools/server.js start +set g_gametype tdm +map mp_railyard
// Somebody who does nothing stands right beside a bot that has just taken hold of a ladder, or is about to. Nobody can shoot while holding on to one: does the bot let go and fight?
main()
{
	while(!isDefined(level.codbots) || !isDefined(level.nav_ready) || !level.nav_ready) wait 0.05; wait 5.5;
	a = maps\mp\gametypes\_codbots::addBot("Hans", "axis", "mp40_mp"); wait 0.3; b = maps\mp\gametypes\_codbots::addBot("Sam", "allies", ""); wait 3; good = 0; n = 0; m = level.nav_o.size;
	for(i = 0; i < m && n < 12; i++) for(j = 0; j < level.nav_n[i] && n < 12; j++)
	{
		e = i + "_" + level.nav_to[i][j]; if(!isDefined(level.nav_lad[e]) || level.nav_o[level.nav_to[i][j]][2] < level.nav_o[i][2]) continue; l = level.nav_lad[e]; w = anglesToForward((0, l["y"], 0)); s = 1; if(n % 2 == 1) s = -1;
		foot = (l["o"][0], l["o"][1], level.nav_o[i][2]); at = undefined; for(k = 0; k < 6 && !isDefined(at); k++) { y = l["y"] + s * (180 - k * 25); f = anglesToForward((0, y, 0)); q = foot + (f[0] * 36, f[1] * 36, 0); t = bulletTrace(foot + (0,0,40), q + (0,0,40), false, undefined); u = bulletTrace(q + (0,0,30), q + (0,0,-20), false, undefined); if(t["fraction"] == 1 && u["fraction"] < 1) at = u["position"]; } if(!isDefined(at)) continue;
		while(a.sessionstate != "playing" || b.sessionstate != "playing") wait 0.1; wait 0.5; b.codbot_busy = true; b maps\mp\gametypes\_codbots_nav::stopMoving(); b maps\mp\gametypes\_codbots::setInput(0); a.codbot_busy = true; a maps\mp\gametypes\_codbots_nav::stopMoving();
		b setOrigin(level.nav_o[0] + (0,0,2)); a setOrigin(foot + (0,0,2)); a setPlayerAngles((-40, l["y"], 0)); wait 0.3; h = 0; for(k = 0; k < 40 && a getCurrentWeapon() != "none"; k++) { a setPlayerAngles((-40, l["y"], 0)); a maps\mp\gametypes\_codbots::setInput(65536); wait 0.05; } a maps\mp\gametypes\_codbots::setInput(0); held = a getCurrentWeapon(); h = a.origin[2] - foot[2];
		b setOrigin(at + (0,0,2)); wait 0.1; a.f_target = b; a.f_visible = true; a.f_last = b.origin; a.f_lasttime = getTime(); a.f_since = getTime(); a.codbot_busy = undefined; t0 = getTime(); free = undefined;
		while(a.sessionstate == "playing" && b.sessionstate == "playing" && getTime() - t0 < 12000) { wait 0.05; if(!isDefined(free) && a getCurrentWeapon() != "none") free = (getTime() - t0) * 0.001; }
		if(!isDefined(free)) free = "never"; r = "FAIL"; if(b.sessionstate != "playing") { r = "ok"; good++; } logPrint("FT;" + n + ";" + r + ";ladder " + e + ";up " + h + ";held " + held + ";weapon out after " + free + ";over after " + (getTime() - t0) * 0.001 + " s;now " + a getCurrentWeapon() + ";" + a.origin + ";foot " + foot + "\n"); n++; b.codbot_busy = undefined; if(r == "FAIL") b suicide(); a suicide(); wait 2;
	}
	logPrint("FT;END;" + good + " of " + n + "\n");
}
