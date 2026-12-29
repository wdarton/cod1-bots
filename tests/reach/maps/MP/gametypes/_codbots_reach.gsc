// MOD=mod,tests/reach node tools/server.js start +set g_gametype tdm +set test_x 9792 +set test_y 6128 +set test_z 160 +map mp_rocket
// Somebody who does nothing stands within arm's reach of a bot, on all sides of the place given and in view: does the bot get them, whatever is between the two?
// With test_noblows 1 blows have no effect, as if there were a railing between the two.
noBlows(eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc) { if(sMeansOfDeath == "MOD_MELEE") return; self [[level.rt_damage]](eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc); }
main()
{
	while(!isDefined(level.codbots) || !isDefined(level.nav_ready) || !level.nav_ready) wait 0.05; wait 5.5; o = (getCvarFloat("test_x"), getCvarFloat("test_y"), getCvarFloat("test_z"));
	a = maps\mp\gametypes\_codbots::addBot("Hans", "axis", "kar98k_sniper_mp"); wait 0.3; b = maps\mp\gametypes\_codbots::addBot("Sam", "allies", ""); wait 3; good = 0; n = 0; level.nav_ready = false; // stay where they are
	if(getCvarInt("test_noblows") > 0) { level.rt_damage = level.callbackPlayerDamage; level.callbackPlayerDamage = ::noBlows; }
	for(far = 36; far < 62; far = far + 12) for(y = 0; y < 360; y = y + 30)
	{
		f = anglesToForward((0, y, 0)); q = o + (f[0] * far, f[1] * far, 0); u = bulletTrace(q + (0,0,40), q + (0,0,-60), false, undefined); if(u["fraction"] == 1 || u["fraction"] < 0.1) continue; q = u["position"];
		while(a.sessionstate != "playing" || b.sessionstate != "playing") wait 0.1; wait 0.3; b.codbot_busy = true; a.codbot_busy = true; b maps\mp\gametypes\_codbots::setInput(0); a maps\mp\gametypes\_codbots::setInput(0);
		a setOrigin(o + (0,0,2)); b setOrigin(q + (0,0,2)); a setPlayerAngles((0, y, 0)); wait 0.4; d = distance(a.origin, b.origin); if(d > 75 || !isDefined(a maps\mp\gametypes\_codbots_fight::sees(b))) continue;
		a maps\mp\gametypes\_codbots_fight::reset(); a.f_target = b; a.f_visible = true; a.f_last = b.origin; a.f_lasttime = getTime(); a.f_since = getTime(); t = bulletTrace(a.origin + (0,0,40), b.origin + (0,0,40), false, a); a.codbot_busy = undefined; t0 = getTime(); s0 = a.cb_shots;
		while(a.sessionstate == "playing" && b.sessionstate == "playing" && getTime() - t0 < 9000) wait 0.05; r = "FAIL"; if(b.sessionstate != "playing") { r = "ok"; good++; } n++;
		logPrint("RT;" + r + ";" + y + " degrees;" + (int)d + " away;after " + (getTime() - t0) * 0.001 + " s;" + (a.cb_shots - s0) + " shots;free at the hip " + t["fraction"] + ";" + b.origin + ";dz " + (b.origin[2] - a.origin[2]) + "\n"); b.codbot_busy = undefined; if(r == "FAIL") b suicide();
	}
	logPrint("RT;END;" + good + " of " + n + "\n");
}
