// Where do grenades land for a given view pitch? Eight throwers on open ground in Brecourt.
main()
{
	setCvar("codbots_patrol", "0"); while(!isDefined(level.nav_ready) || !level.nav_ready) wait 0.1; wait 5;
	level.lf = 0;
	for(i = 0; i < 8; i++)
	{
		team = "axis"; w = "kar98k_mp"; if(i >= 6) { team = "allies"; w = "m1garand_mp"; }
		b = maps\mp\gametypes\_codbots::addBot("Lob" + i, team, w); b.codbot_hold = true; wait 0.2; b thread go(i);
	}
	while(level.lf < 8) wait 0.2; logPrint("LB;END\n");
}
go(i)
{
	while(self.sessionstate != "playing") wait 0.1; wait 0.6;
	pit[0] = 4; pit[1] = 10; pit[2] = 16; pit[3] = 22; pit[4] = 30; pit[5] = 38; pit[6] = 10; pit[7] = 22; pitch = pit[i];
	self notify("disconnect"); // stop the normal brain for this test
	// a direction with clear air
	o = (2700 + i * 40, 1500 - i * 260, 0); w = maps\mp\gametypes\_codbots_nav::nearest(o + (0,0,-60), false, undefined);
	best = undefined; for(k = 0; k < 400 && !isDefined(best); k++) { n = level.nav_o[randomInt(level.nav_o.size)]; y = randomInt(360); f = anglesToForward((0,y,0)); t = bulletTrace(n + (0,0,60), n + (f[0] * 1300, f[1] * 1300, 60), false, undefined); u = bulletTrace(n + (0,0,60), n + (f[0] * 500, f[1] * 500, 460), false, undefined); if(t["fraction"] == 1 && u["fraction"] == 1) { best = n; by = y; } if(k % 100 == 99) wait 0.05; }
	if(!isDefined(best)) { level.lf++; return; }
	self setOrigin(best + (0,0,2)); wait 0.5; g = self getWeaponSlotWeapon("grenade"); ix = level.cb_windex[g] * 4194304;
	for(r = 0; r < 2; r++)
	{
		self setPlayerAngles((0 - pitch, by, 0)); self maps\mp\gametypes\_codbots::setInput(ix); wait 1.1;
		self maps\mp\gametypes\_codbots::setInput(ix + 1); wait 1.0; self maps\mp\gametypes\_codbots::setInput(ix);
		t0 = getTime(); ent = undefined;
		for(k = 0; k < 30 && !isDefined(ent); k++) { wait 0.05; e = getEntArray("grenade", "classname"); for(q = 0; q < e.size; q++) if(distance(e[q].origin, self.origin) < 220) ent = e[q]; }
		if(!isDefined(ent)) { logPrint("LB;" + pitch + ";" + g + ";no grenade seen, clip " + self getWeaponSlotClipAmmo("grenade") + "\n"); continue; }
		last = ent.origin; bounce = undefined; pv = 0;
		while(isDefined(ent)) { p = ent.origin; v = p[2] - last[2]; if(!isDefined(bounce) && pv < -3 && v > pv + 4) bounce = p; pv = v; last = p; wait 0.05; }
		if(!isDefined(bounce)) bounce = last;
		s = self.origin; logPrint("LB;" + pitch + ";" + g + ";first bounce " + (int)distance((s[0],s[1],0),(bounce[0],bounce[1],0)) + ";drop " + (int)(bounce[2] - s[2]) + ";exploded at " + (int)distance((s[0],s[1],0),(last[0],last[1],0)) + ";after " + (getTime() - t0) + "ms\n");
	}
	level.lf++;
}
