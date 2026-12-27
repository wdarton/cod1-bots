// What a bullet hits straight down, and where a bot placed there comes to rest: "fl_x x0 x1 step", "fl_y", fl_z from, fl_d depth. Also walks fl_a -> fl_b.
main()
{
	setCvar("codbots_patrol", "0"); while(!isDefined(level.nav_ready) || !level.nav_ready) wait 0.1; wait 5;
	x = nums("fl_x"); y = nums("fl_y"); z = getCvarInt("fl_z"); d = getCvarInt("fl_d");
	for(j = y[1]; j >= y[0]; j -= y[2]) { r = ""; for(i = x[0]; i <= x[1]; i += x[2]) { t = bulletTrace((i, j, z), (i, j, z - d), false, undefined); v = "."; if(t["fraction"] < 1) v = "" + (int)t["position"][2]; r = r + " " + v; } logPrint("FL;" + j + ";" + r + "\n"); wait 0.05; }
	b = maps\mp\gametypes\_codbots::addBot("Floor", "axis", "kar98k_mp"); while(b.sessionstate != "playing") wait 0.1; wait 0.5; b.codbot_busy = true;
	for(j = y[1]; j >= y[0]; j -= y[2] * 2) { r = ""; for(i = x[0]; i <= x[1]; i += x[2] * 2) { t = bulletTrace((i, j, z), (i, j, z - d), false, undefined); b setOrigin(t["position"] + (0,0,12)); wait 0.35; r = r + " " + (int)b.origin[0] + "," + (int)b.origin[1] + "," + (int)b.origin[2]; b.health = 100; } logPrint("FB;" + j + ";" + r + "\n"); }
	logPrint("FL;END\n");
}
nums(c) { v = maps\mp\gametypes\_codbots_skill::split(getCvar(c), " "); for(i = 0; i < v.size; i++) r[i] = (int)v[i]; return r; }
