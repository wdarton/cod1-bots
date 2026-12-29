// MOD=mod,tests/pistol node tools/server.js start +set g_gametype tdm +map mp_brecourt
// The main weapon has been shot out of a bot's hands, and somebody who does nothing stands in view, far away. Does it fight with its pistol?
main()
{
	while(!isDefined(level.codbots) || !isDefined(level.nav_ready) || !level.nav_ready) wait 0.05; wait 5.5;
	a = maps\mp\gametypes\_codbots::addBot("Hans", "axis", "mp40_mp"); wait 0.3; b = maps\mp\gametypes\_codbots::addBot("Sam", "allies", "enfield_mp"); wait 3; good = 0;
	for(n = 0; n < 5; n++)
	{
		while(a.sessionstate != "playing" || b.sessionstate != "playing") wait 0.1; wait 0.5; b.codbot_busy = true; b maps\mp\gametypes\_codbots_nav::stopMoving(); b maps\mp\gametypes\_codbots::setInput(0); a.codbot_busy = true;
		p = undefined; for(k = 0; k < 3000 && !isDefined(p); k++) { u = level.nav_o[randomInt(level.nav_o.size)]; v = level.nav_o[randomInt(level.nav_o.size)]; d = distance(u, v); if(d > 700 && d < 1300 && maps\mp\gametypes\_codbots_sight::clear(u + (0,0,60), v + (0,0,42), a)) { p = u; q = v; } if(k % 100 == 99) wait 0.05; }
		if(!isDefined(p)) continue; a setOrigin(p + (0,0,2)); b setOrigin(q + (0,0,2)); a takeWeapon(a getWeaponSlotWeapon("primary")); w = vectorToAngles(q - p); a setPlayerAngles((0, w[1], 0)); wait 0.2; clip = a getWeaponSlotClipAmmo("pistol") + a getWeaponSlotAmmo("pistol"); a.codbot_busy = undefined; t0 = getTime();
		while(a.sessionstate == "playing" && b.sessionstate == "playing" && getTime() - t0 < 30000) wait 0.1;
		left = a getWeaponSlotClipAmmo("pistol") + a getWeaponSlotAmmo("pistol"); r = "FAIL"; if(b.sessionstate != "playing") { r = "ok"; good++; } logPrint("PT;" + n + ";" + r + ";" + (int)distance(p, q) + " away;after " + (getTime() - t0) * 0.001 + " s;" + (clip - left) + " rounds;holding " + a getCurrentWeapon() + ";main weapon " + a getWeaponSlotWeapon("primary") + "\n"); b.codbot_busy = undefined; if(r == "FAIL") b suicide(); a suicide(); wait 3;
	}
	logPrint("PT;END;" + good + "\n");
}
