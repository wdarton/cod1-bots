// Writes down where every player is and what is pressed, twenty times a second, for tools/smoothtest.js.
main()
{
	while(!isDefined(level.nav_ready) || !level.nav_ready) wait 0.1;
	if(getCvar("smooth_human") == "1") level thread person();
	if(getCvar("smooth_course") == "1") level thread course();
	logPrint("SM;start\n"); level.sm_end = getTime() + getCvarInt("smooth_seconds") * 1000 + 14000;
	// Bots write their own line right after thinking: tools/smoothtest.js adds that call to the test copy of the mod.
	level thread writer(); if(getCvar("smooth_frames") == "1") level thread frames(); wait 13; logPrint("SM;measure;" + getTime() + "\n");
	while(getTime() < level.sm_end) wait 0.05; wait 0.1;
	logPrint("SM;end\n");
}
// Every server frame, whatever the rate: what the other players are sent
frames()
{
	step = 1.0 / getCvarInt("sv_fps");
	while(getTime() < level.sm_end)
	{
		p = getEntArray("player", "classname"); for(i = 0; i < p.size; i++) if(isDefined(p[i].codbot) && p[i].sessionstate == "playing" && isDefined(p[i].nav_state)) logPrint("FR;" + getTime() + ";" + p[i] getEntityNumber() + ";" + p[i].origin[0] + ";" + p[i].origin[1] + ";" + p[i].angles[1] + ";" + p[i].nav_state + "\n");
		wait step;
	}
}
writer()
{
	while(getTime() < level.sm_end) { p = getEntArray("player", "classname"); for(i = 0; i < p.size; i++) if(!isDefined(p[i].codbot)) p[i] note(); wait 0.05; }
}
note()
{
	if(self.sessionstate != "playing") return;
	n = self getEntityNumber(); s = "-"; f = "-"; if(isDefined(self.nav_state)) s = self.nav_state; if(isDefined(self.f_mode)) f = self.f_mode; v = "0"; if(isDefined(self.f_visible) && self.f_visible) v = "1"; if(isDefined(self.nav_look)) v = v + "L";
	w = "-"; if(isDefined(self.nav_path)) { w = self.nav_i + "/" + self.nav_path.size; r = 0; if(self.nav_i < self.nav_path.size) r = level.nav_r[self.nav_path[self.nav_i]]; if(self.nav_i > 0 && self.nav_i <= self.nav_path.size && level.nav_r[self.nav_path[self.nav_i - 1]] < r) r = level.nav_r[self.nav_path[self.nav_i - 1]]; if(r < 20) w = w + "T"; }
	nf = "0"; if(isDefined(self.nav_far)) nf = "" + (int)self.nav_far; w = w + "~" + nf; logPrint("SM;" + getTime() + ";" + n + ";" + self.origin[0] + ";" + self.origin[1] + ";" + self.origin[2] + ";" + self.angles[1] + ";" + getCvar("codbots_in" + n) + ";" + s + ";" + f + ";" + v + ";" + w + ";" + self getStance() + "\n");
}
// A real game client on the same map: runs with the forward key held and turns with the view, as people do.
person()
{
	h = undefined; while(!isDefined(h)) { wait 0.5; h = maps\mp\gametypes\_codbots_watch::human(); } wait 2;
	h notify("menuresponse", game["menu_team"], "axis"); wait 0.5; h notify("menuresponse", game["menu_weapon_axis"], "kar98k_mp"); wait 0.5; h closeMenu(); wait 0.5; h closeMenu();
	for(i = 0; i < 100 && h.sessionstate != "playing"; i++) wait 0.1;
	for(r = 0; r < 12; r++)
	{
		n = level.nav_o[randomInt(level.nav_o.size)]; y = longest(n); h setOrigin(n + (0,0,2)); h setPlayerAngles((0, y, 0)); wait 0.5;
		h setClientCvar("cb_act", "+forward"); wait 0.9;
		h setClientCvar("cb_act", "+left"); wait 0.3; h setClientCvar("cb_act", "-left"); wait 0.5; h setClientCvar("cb_act", "+right"); wait 0.4; h setClientCvar("cb_act", "-right"); wait 0.6;
		h setClientCvar("cb_act", "-forward"); wait 0.4;
	}
}
longest(n)
{
	best = 0; yaw = 0;
	for(i = 0; i < 12; i++) { f = anglesToForward((0, i * 30, 0)); t = bulletTrace(n + (0,0,30), n + (f[0] * 2000, f[1] * 2000, 30), false, undefined); if(t["fraction"] > best) { best = t["fraction"]; yaw = i * 30; } }
	return yaw;
}

// The same routes in every run, nobody shooting: for comparing one version with another.
course()
{
	setCvar("codbots_patrol", "0"); wait 5.5;
	for(k = 0; k < 8; k++) { b = maps\mp\gametypes\_codbots::addBot("Runner" + k, "axis", "kar98k_mp"); if(isDefined(b)) b thread runner(k); wait 0.1; }
}
runner(k)
{
	self endon("disconnect"); while(self.sessionstate != "playing") wait 0.1; for(i = 0; i < 16; i++) self.nav_taste[i] = 1;
	seed = 7 + k * 1000 + getCvarInt("smooth_seed"); n = level.nav_o.size; wait 1.5;
	most = 30000; if(getCvar("smooth_to") != "") most = 90000;
	for(;;)
	{
		seed = (seed * 137 + 4159) % 100003; a = seed % n; d = 0; for(i = 0; i < 50 && (d < 900 || d > 2000); i++) { seed = (seed * 137 + 4159) % 100003; b = seed % n; d = distance(level.nav_o[a], level.nav_o[b]); }
		if(getCvar("smooth_to") != "") { b = getCvarInt("smooth_to"); a = getCvarInt("smooth_from"); if(k % 2 == 1) a = getCvarInt("smooth_from2"); wait k * 1.2; } // one long route for everyone
		self maps\mp\gametypes\_codbots_nav::stopMoving(); self.nav_from = undefined; self setOrigin(level.nav_o[a] + (0,0,2)); wait 0.3;
		t = getTime(); if(getCvar("smooth_x") != "") self maps\mp\gametypes\_codbots_nav::moveTo((getCvarInt("smooth_x"), getCvarInt("smooth_y"), getCvarInt("smooth_z"))); else self maps\mp\gametypes\_codbots_nav::moveToWaypoint(b); wait 0.05; while((self.nav_state == "moving" || self.nav_state == "planning") && getTime() - t < most) wait 0.05;
		logPrint("SR;" + k + ";" + a + ">" + b + ";" + self.nav_state + ";" + (getTime() - t) + "\n"); wait 0.3;
	}
}
