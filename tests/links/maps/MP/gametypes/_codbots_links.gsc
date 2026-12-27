// Walks every link of the route data once, except ladders (tests/ladder). What does not work is tried again, up to three times.
main()
{
	setCvar("codbots_patrol", "0"); while(!isDefined(level.nav_ready) || !level.nav_ready) wait 0.1; wait 5;
	level.lk_a = []; n = 0;
	for(a = 0; a < level.nav_o.size; a++) for(l = 0; l < level.nav_n[a]; l++) { b = level.nav_to[a][l]; f = level.nav_f[a + "_" + b]; if(isDefined(f) && f >= 8) continue; level.lk_a[n] = a; level.lk_b[n] = b; level.lk_t[n] = 0; n++; }
	level.lk_n = n; level.lk_i = 0; level.lk_busy = 0; level.lk_again = []; level.lk_next = 0; k = getCvarInt("lk_bots");
	step = 397; while(n % step == 0) step = step + 2; level.lk_step = step; logPrint("LK;links;" + n + "\n"); // neighbours far apart in time, so bots do not meet
	for(i = 0; i < k; i++) { b = maps\mp\gametypes\_codbots::addBot("Link" + i, "axis", "kar98k_mp"); if(isDefined(b)) b thread worker(); wait 0.2; }
	wait 3; while(level.lk_i < level.lk_n || level.lk_next < level.lk_again.size || level.lk_busy > 0) wait 0.2;
	logPrint("LK;END\n");
}
take()
{
	if(level.lk_i < level.lk_n) { i = (level.lk_i * level.lk_step) % level.lk_n; level.lk_i++; return i; }
	if(level.lk_next < level.lk_again.size) { i = level.lk_again[level.lk_next]; level.lk_next++; return i; }
	return -1;
}
worker()
{
	while(self.sessionstate != "playing") wait 0.1; wait 1;
	for(;;)
	{
		i = take(); if(i < 0) { if(level.lk_busy == 0) return; wait 0.3; continue; }
		level.lk_busy++; a = level.lk_a[i]; b = level.lk_b[i]; level.lk_t[i]++;
		self maps\mp\gametypes\_codbots_nav::stopMoving(); self.nav_from = undefined; self.nav_badstart = []; self.nav_stuckcount = 0; self.health = 100; o = level.nav_o[a];
		v = vectorToAngles(level.nav_o[b] - o); self setPlayerAngles((0, v[1], 0));
		self setOrigin(o + (0,0,2)); wait 0.15; t = getTime(); len = distance(o, level.nav_o[b]); most = 3000 + len * 11;
		self maps\mp\gametypes\_codbots_nav::moveToWaypoint(b); wait 0.05; while((self.nav_state == "moving" || self.nav_state == "planning") && getTime() - t < most && self.nav_stuckcount < 3 && self.nav_falls < 1) wait 0.05;
		if(self.nav_state != "arrived")
		{
			if(level.lk_t[i] < 3) level.lk_again[level.lk_again.size] = i;
			else { f = level.nav_f[a + "_" + b]; if(!isDefined(f)) f = 0; logPrint("LK;FAIL;" + a + ">" + b + ";" + level.nav_o[a] + ";" + level.nav_o[b] + ";kind " + f + ";" + (int)len + " long;snags " + self.nav_stuckcount + ";falls " + self.nav_falls + ";" + (getTime() - t) + " ms;at " + self.origin + "\n"); }
			if(self.sessionstate != "playing") { while(self.sessionstate != "playing") wait 0.1; wait 0.5; }
		}
		level.lk_busy--;
	}
}
