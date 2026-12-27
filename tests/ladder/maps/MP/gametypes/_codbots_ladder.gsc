// Every ladder of the map, up and down, by bots that walk there like in a match.
main()
{
	setCvar("codbots_patrol", "0"); setCvar("codbots_navlog", "1"); while(!isDefined(level.nav_ready) || !level.nav_ready) wait 0.1; wait 5;
	level.ld_a = []; n = 0; // pairs foot, top
	for(a = 0; a < level.nav_o.size; a++) for(l = 0; l < level.nav_n[a]; l++) { b = level.nav_to[a][l]; f = level.nav_f[a + "_" + b]; r = level.nav_f[b + "_" + a]; both = (isDefined(r) && r >= 8); if(isDefined(f) && f >= 8 && !(both && level.nav_o[b][2] < level.nav_o[a][2])) { level.ld_both[n] = both; level.ld_a[n] = a; level.ld_b[n] = b; n++; } }
	level.ld_next = 0; level.ld_done = 0; logPrint("LD;" + n + " ladders\n"); k = 8; if(n < k) k = n;
	for(i = 0; i < k; i++) { b = maps\mp\gametypes\_codbots::addBot("Climber" + i, "axis", "kar98k_mp"); if(isDefined(b)) b thread climber(); wait 0.2; }
	while(level.ld_done < n) wait 0.2;
	logPrint("LD;END\n");
}
climber()
{
	while(self.sessionstate != "playing") wait 0.1; wait 1.5;
	while(level.ld_next < level.ld_a.size)
	{
		i = level.ld_next; level.ld_next++; self way(level.ld_a[i], level.ld_b[i]); if(level.ld_both[i]) self way(level.ld_b[i], level.ld_a[i]); // one after the other: nobody else on this ladder
		level.ld_done++;
	}
}
way(a, b)
{
		up = "down"; if(level.nav_o[b][2] > level.nav_o[a][2]) up = "up";
		self maps\mp\gametypes\_codbots_nav::stopMoving(); self.nav_from = undefined; self.nav_badstart = []; h = self.health;
		// start at a neighbour of the near end if there is one, and go on to a neighbour of the far end
		s = a; for(l = 0; l < level.nav_n[a]; l++) { m = level.nav_to[a][l]; if(m != b && !isDefined(level.nav_f[a + "_" + m])) s = m; } g = b; for(l = 0; l < level.nav_n[b]; l++) { m = level.nav_to[b][l]; if(m != a && !isDefined(level.nav_f[b + "_" + m])) g = m; }
		self setOrigin(level.nav_o[s] + (0,0,2)); wait 0.4; self.health = 100; t = getTime();
		self maps\mp\gametypes\_codbots_nav::moveToWaypoint(g); wait 0.05; used = false; while((self.nav_state == "moving" || self.nav_state == "planning") && getTime() - t < 25000) { if(isDefined(self.nav_climb)) used = true; if(getCvar("ld_trace") == a + ">" + b) logPrint("LT;" + (getTime() - t) + ";" + self.origin + ";" + (int)self.angles[1] + ";" + getCvar("codbots_in" + self getEntityNumber()) + self maps\mp\gametypes\_codbots_nav::whereTo() + "\n"); wait 0.05; }
		r = "FAIL"; if(self.nav_state == "arrived") { r = "PASS"; if(!used) r = "AROUND"; } logPrint("LD;" + r + ";" + up + ";" + a + ">" + b + ";" + level.nav_o[a] + ";" + (getTime() - t) + " ms;health " + self.health + ";at " + self.origin + "\n");
		if(self.sessionstate != "playing") { while(self.sessionstate != "playing") wait 0.1; wait 1.5; }
}
