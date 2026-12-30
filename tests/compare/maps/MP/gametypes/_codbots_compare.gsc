// Same place, same target, same weapon: a bot and a real game client take turns, and the results are compared.
main()
{
	setCvar("codbots_patrol", "0"); while(!isDefined(level.nav_ready) || !level.nav_ready) wait 0.1; wait 5;
	level.codbots_saved = level.callbackPlayerDamage; level.callbackPlayerDamage = ::note;
	bot = maps\mp\gametypes\_codbots::addBot("Bot", "axis", "kar98k_mp"); bot.codbot_busy = true;
	setCvar("codbots_nextname", "Target"); foe = addtestclient(); setCvar("codbots_nextname", ""); wait 0.2; foe maps\mp\gametypes\_codbots::setInput(0);
	foe notify("menuresponse", game["menu_team"], "allies"); wait 0.2; foe notify("menuresponse", game["menu_weapon_allies"], "m1garand_mp");
	h = undefined; while(!isDefined(h)) { wait 0.5; h = maps\mp\gametypes\_codbots_watch::human(); } wait 2;
	h notify("menuresponse", game["menu_team"], "axis"); wait 0.5; h notify("menuresponse", game["menu_weapon_axis"], "kar98k_mp"); wait 0.5; h closeMenu(); wait 0.5; h closeMenu();
	for(i = 0; i < 100 && (h.sessionstate != "playing" || bot.sessionstate != "playing" || foe.sessionstate != "playing"); i++) wait 0.1;
	q = spot(); level.target = foe; level.far = level.nav_o[1];
	run(bot, "bot", q); run(h, "human", q);
	logPrint("CP;END\n");
}
note(eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc)
{
	level.lasthit = iDamage + " " + sHitLoc + " " + sWeapon;
	self [[level.codbots_saved]](eInflictor, eAttacker, iDamage, iDFlags, sMeansOfDeath, sWeapon, vPoint, vDir, sHitLoc);
}
spot() // level open ground with 1500 units of clear air ahead
{
	for(k = 0; k < 20000; k++)
	{
		if(k % 200 == 199) wait 0.05; n = level.nav_o[randomInt(level.nav_o.size)]; y = randomInt(360); f = anglesToForward((0,y,0)); ok = true;
		for(s = 100; s <= 900 && ok; s = s + 100) { g = bulletTrace(n + (f[0] * s, f[1] * s, 60), n + (f[0] * s, f[1] * s, -40), false, undefined); if(g["fraction"] == 1 || g["position"][2] - n[2] > 14 || n[2] - g["position"][2] > 14) ok = false; }
		t = bulletTrace(n + (0,0,40), n + (f[0] * 1500, f[1] * 1500, 300), false, undefined); if(!ok || t["fraction"] < 1) continue;
		q["o"] = n; q["y"] = y; q["f"] = f; return q;
	}
	return undefined;
}
isBot() { return isDefined(self.codbot); }
fire(on) { if(self isBot()) self maps\mp\gametypes\_codbots::setInput(self.ix + on); else { c = "-attack"; if(on) c = "+attack"; self setClientCvar("cb_act", c); } }
choose(slot) { w = self getWeaponSlotWeapon(slot); self.ix = 0; if(self isBot()) { self.ix = level.cb_windex[w] * 4194304; self fire(0); } else self setClientCvar("cb_act", "weaponslot " + slot); for(i = 0; i < 40 && self getCurrentWeapon() != w; i++) wait 0.05; wait 0.8; }
run(p, name, q)
{
	level.target.health = 100000000; p.ix = 0; p setOrigin(q["o"] + (0,0,2)); wait 0.5; b = q["o"] + (q["f"][0] * 160, q["f"][1] * 160, 0); g = bulletTrace(b + (0,0,60), b + (0,0,-60), false, undefined); level.target setOrigin(g["position"] + (0,0,1)); wait 0.5;
	p choose("primary");
	hs[0] = 64; hs[1] = 45; hs[2] = 14; nm[0] = "head"; nm[1] = "chest"; nm[2] = "legs";
	// from the hip the rifle scatters, for people and bots alike, so one shot at the head or the legs says nothing: eight each
	for(i = 0; i < 3; i++)
	{
		hits = 0; seen = ""; used = 0;
		for(j = 0; j < 8; j++)
		{
		p setWeaponSlotClipAmmo("primary", 5); a = vectorToAngles((level.target.origin + (0,0,hs[i])) - (p.origin + (0,0,60))); p setPlayerAngles((a[0], a[1], 0)); wait 0.5;
		level.lasthit = "none"; p fire(1); for(k = 0; k < 20 && p getWeaponSlotClipAmmo("primary") == 5; k++) wait 0.05; wait 0.1; p fire(0); wait 1.2;
		used = used + 5 - p getWeaponSlotClipAmmo("primary"); if(level.lasthit != "none") { hits++; seen = seen + level.lasthit + ", "; }
		}
		logPrint("CP;" + name + ";shot_" + nm[i] + ";" + hits + " of 8 hit;" + seen + "rounds used " + used + "\n");
	}
	// fastest bolt cycle: press and release as quickly as possible until four rounds are gone
	p setWeaponSlotClipAmmo("primary", 5); wait 0.3; last = 5; first = 0; end = 0; for(k = 0; k < 160 && last > 1; k++) { p fire(k % 4 < 2); wait 0.05; c = p getWeaponSlotClipAmmo("primary"); if(c < last) { if(first == 0) first = getTime(); end = getTime(); last = c; } } p fire(0);
	logPrint("CP;" + name + ";ms_between_shots;" + (int)((end - first) / 3) + "\n"); wait 1.5;
	// grenade: same angle, about a second of cooking; then once more with the target standing near where it went off
	level.target setOrigin(level.far + (0,0,2)); at = undefined;
	for(r = 0; r < 2; r++)
	{
		p setWeaponSlotClipAmmo("grenade", 3); p choose("grenade"); a = vectorToAngles(q["f"]); p setPlayerAngles((-6, a[1], 0)); wait 0.4;
		if(isDefined(at)) { s = at - q["o"]; b = q["o"] + maps\mp\_utility::vectorScale(s, 1 + 90 / distance(at, q["o"])); g = bulletTrace(b + (0,0,80), b + (0,0,-80), false, undefined); level.target setOrigin(g["position"] + (0,0,1)); wait 0.4; }
		level.lasthit = "none"; t0 = getTime(); p fire(1); wait 1; p fire(0); e = undefined; for(k = 0; k < 30 && !isDefined(e); k++) { wait 0.05; n = getEntArray("grenade", "classname"); if(n.size > 0) e = n[0]; }
		if(!isDefined(e)) { logPrint("CP;" + name + ";grenade;none thrown\n"); continue; }
		sp = e.origin; wait 0.1; v = 0; if(isDefined(e)) v = distance(sp, e.origin) * 10; l = sp; while(isDefined(e)) { l = e.origin; wait 0.05; } wait 0.2;
		if(!isDefined(at)) { at = l; logPrint("CP;" + name + ";grenade_flight;speed " + (int)v + ";went off " + (int)distance(l, q["o"]) + " away;" + (getTime() - t0 - 200) + " ms after pulling the pin\n"); }
		else logPrint("CP;" + name + ";grenade_damage;" + level.lasthit + " at " + (int)distance(l, level.target.origin) + " units\n");
		wait 0.8;
	}
	p setOrigin(level.far + (0,0,2)); wait 0.3;
}
