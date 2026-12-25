// Soak test: many bots walk to random waypoints. Every arrival, failure and snag is logged for tools/walktest.js.
main()
{
	setCvar("codbots_patrol", "0"); setCvar("codbots_navlog", "1");
	while(!isDefined(level.nav_ready) || !level.nav_ready) wait 0.1;
	wait 5;
	n = getCvarInt("test_bots");
	for(i = 0; i < n; i++) { b = maps\mp\gametypes\_codbots::addBot("Walker" + i, "axis", "kar98k_mp"); if(isDefined(b)) b thread walk(); wait 0.2; }
	logPrint("WK;start;" + getTime() + "\n");
	wait getCvarInt("test_seconds");
	p = getEntArray("player", "classname");
	for(i = 0; i < p.size; i++) logPrint("WK;bot;" + i + ";" + p[i].walked + ";" + p[i].nav_state + ";" + p[i].origin + ";maxstep " + p[i].maxstep + ";deaths " + p[i].deaths + "\n");
	logPrint("WK;end\n");
}
walk()
{
	self endon("disconnect"); self.walked = 0; self.maxstep = 0;
	while(self.sessionstate != "playing") wait 0.1;
	wait 0.5; self thread meter();
	for(;;)
	{
		w = randomInt(level.nav_o.size); s = self.origin; t = getTime();
		self maps\mp\gametypes\_codbots_nav::moveToWaypoint(w); wait 0.05;
		while(self.nav_state == "planning") wait 0.05;
		pt = getTime() - t; len = -1; if(isDefined(self.nav_path)) len = self.nav_path.size;
		while(self.nav_state == "moving" || self.nav_state == "planning") wait 0.1;
		logPrint("WK;" + self.nav_state + ";" + self getEntityNumber() + ";from " + s + ";to " + w + " " + level.nav_o[w] + ";plan " + pt + ";hops " + len + ";took " + (getTime() - t) + ";at " + self.origin + "\n");
		wait 0.2;
	}
}
meter()
{
	self endon("disconnect"); l = self.origin;
	for(;;) { wait 0.1; d = distance(self.origin, l); l = self.origin; self.walked = self.walked + d; if(d > self.maxstep) self.maxstep = d; }
}
