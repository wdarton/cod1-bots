// Can a bot climb? One ladder on Depot, with different views and keys.
main()
{
	setCvar("codbots_patrol", "0"); wait 6;
	bot = maps\mp\gametypes\_codbots::addBot("Climber", "axis", "kar98k_mp"); while(bot.sessionstate != "playing") wait 0.1; wait 1.5; bot.codbot_busy = true; n = "codbots_in" + bot getEntityNumber();
	x = getCvarInt("lad_x"); y = getCvarInt("lad_y"); z = getCvarInt("lad_z"); yaw = getCvarInt("lad_yaw"); f = anglesToForward((0, yaw, 0));
	p[0] = -45; p[1] = 0; p[2] = 30; p[3] = -80;
	for(k = 0; k < 4; k++)
	{
		setCvar(n, 1073741824); bot setOrigin((x - f[0] * 30, y - f[1] * 30, z + 2)); bot setPlayerAngles((p[k], yaw, 0)); wait 0.5; logPrint("LD;up pitch " + p[k] + "\n");
		for(i = 0; i < 90; i++) { setCvar(n, 1073741824 + " 127 0"); bot setPlayerAngles((p[k], yaw, 0)); if(i % 5 == 0) logPrint("LD;" + (i * 50) + ";" + bot.origin + "\n"); wait 0.05; }
		if(k > 0) continue;
		// down again: back over the edge, facing the ladder
		logPrint("LD;down, backwards\n");
		for(i = 0; i < 90; i++) { setCvar(n, 1073741824 + " -127 0"); bot setPlayerAngles((-20, yaw, 0)); if(i % 5 == 0) logPrint("LD;" + (i * 50) + ";" + bot.origin + "\n"); wait 0.05; }
	}
	logPrint("LD;END\n");
}
