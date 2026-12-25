// How fast and which way a bot really walks for a given forward and right number, for every stance.
main()
{
	setCvar("codbots_patrol", "0"); while(!isDefined(level.nav_ready) || !level.nav_ready) wait 0.1; wait 5;
	bot = maps\mp\gametypes\_codbots::addBot("Runner", "axis", "kar98k_mp"); while(bot.sessionstate != "playing") wait 0.1; wait 1.5; bot.codbot_busy = true;
	ok = false; seed = 2; a = (0,0,0); y = 0;
	for(k = 0; k < 20000 && !ok; k++) // flat open ground
	{
		if(k % 60 == 59) wait 0.05; seed = (seed * 137 + 4159) % 100003; a = level.nav_o[seed % level.nav_o.size]; ok = true;
		for(q = 0; q < 8 && ok; q++) { f = anglesToForward((0, q * 45, 0)); t = bulletTrace(a + (0,0,30), a + (f[0] * 260, f[1] * 260, 30), false, undefined); if(t["fraction"] < 1) ok = false; for(j = 1; j <= 5 && ok; j++) { p = a + (f[0] * 50 * j, f[1] * 50 * j, 0); t = bulletTrace(p + (0,0,30), p - (0,0,30), false, undefined); if(t["fraction"] == 1) ok = false; else { g = t["position"][2] - a[2]; if(g > 9 || g < -9) ok = false; } } }
	}
	if(!ok) { logPrint("PC;none\nPC;END\n"); return; }
	list = "127 0;127 32;127 64;127 100;127 127;100 127;64 127;32 127;0 127;-32 127;-64 127;-127 127;-127 64;-127 0;100 0;80 0;64 0;48 0;32 0;16 0;64 64;90 45"; s = maps\mp\gametypes\_codbots_skill::split(list, ";");
	for(c = 0; c < 2; c++) for(i = 0; i < s.size; i++)
	{
		bits = 1073741824; if(c == 1) bits = bits + 32768; n = "codbots_in" + bot getEntityNumber();
		setCvar(n, bits); bot setOrigin(a + (0,0,1)); bot setPlayerAngles((0, 0, 0)); wait 0.35;
		setCvar(n, bits + " " + s[i]); wait 0.6; o = bot.origin; wait 0.3; v = bot.origin - o;
		logPrint("PC;" + c + ";" + s[i] + ";" + (v[0] / 0.3) + ";" + (v[1] / 0.3) + "\n");
	}
	logPrint("PC;END\n");
}
