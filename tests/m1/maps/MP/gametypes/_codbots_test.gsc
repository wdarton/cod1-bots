// Milestone 1 acceptance driver. Staging uses setOrigin; everything Otto does after "GO" is his own input.
main()
{
	// test_watch 1: wait for a person to connect, so they can see it happen.
	if(getCvarInt("test_watch") > 0)
	{
		while(!isDefined(maps\mp\gametypes\_codbots_watch::human())) wait 0.5;
		wait 5; iPrintLnBold("^3Acceptance test starting"); wait 2;
		setCvar("codbots_add", "1");
	}
	otto = waitBot();
	setCvar("codbots_patrol", "0"); // only move when the test says so
	if(!isDefined(otto)) { t("spawn", false, "no bot"); done(); return; }
	t("spawn", otto.sessionstate == "playing", otto.name + ";" + otto.pers["team"] + ";" + otto getCurrentWeapon());
	t("identity", maps\mp\gametypes\_codbots::isEngineBot(otto getEntityNumber()), "engine sees slot " + otto getEntityNumber() + " as a test client");
	t("empty_slot", !(maps\mp\gametypes\_codbots::isEngineBot(9)), "slot 9 is not a bot");

	foe = addtestclient(); wait 0.2;
	foe maps\mp\gametypes\_codbots::setInput(0);
	foe notify("menuresponse", game["menu_team"], "allies"); wait 0.2;
	foe notify("menuresponse", game["menu_weapon_allies"], "springfield_mp"); wait 0.3;
	foe thread maps\mp\gametypes\_codbots::answerAweMenu();
	c = findCorner();
	if(!isDefined(c)) { t("corner", false, "none found"); done(); return; }
	logPrint("T;route;" + c[0] + ";" + c[1] + ";" + c[2] + "\n");
	foe setOrigin(c[2]); otto setOrigin(c[0]); wait 0.4;
	t("blocked", !(otto maps\mp\gametypes\_codbots::canSee(foe)), "wall between them at the start, distance " + distance(otto.origin, foe.origin));

	clip = otto getWeaponSlotClipAmmo("primary");
	score = otto.score; ts = getTeamScore("axis"); start = otto.origin; maxstep = 0; last = otto.origin; saw = -1; walked = 0;
	iPrintLnBold("Otto walks round the corner to find his opponent"); otto.codbot_busy = true; otto maps\mp\gametypes\_codbots::setInput(0); wait getCvarInt("test_watch"); otto.codbot_busy = undefined; start = otto.origin; last = otto.origin;
	logPrint("T;GO\n");
	otto maps\mp\gametypes\_codbots_nav::moveTo(c[2]);
	for(i = 0; i < 150 && foe.sessionstate == "playing"; i++)
	{
		wait 0.1;
		s = distance(last, otto.origin); last = otto.origin; walked = walked + s;
		if(s > maxstep) maxstep = s;
		if(i % 5 == 0) logPrint("T;pos;" + otto.origin + ";" + otto.angles + "\n");
		if(saw < 0 && otto maps\mp\gametypes\_codbots::canSee(foe)) { saw = i; logPrint("T;sees;" + otto.origin + "\n"); }
	}
	t("walked", walked > 100 && maxstep < 40, "path " + walked + ", largest 0.1s step " + maxstep);
	t("kill", foe.sessionstate != "playing", "clip " + clip + " -> " + otto getWeaponSlotClipAmmo("primary"));
	t("ammo", otto getWeaponSlotClipAmmo("primary") < clip, "");
	wait 0.5;
	t("score", otto.score > score && getTeamScore("axis") > ts, "player " + score + " -> " + otto.score + ", team " + ts + " -> " + getTeamScore("axis"));

	// Now let the opponent fight back with the same brain until Otto dies, then watch him respawn.
	iPrintLnBold("Now the opponent fights back and Otto is unarmed");
	foe thread maps\mp\gametypes\_codbots::think();
	for(i = 0; i < 100 && foe.sessionstate != "playing"; i++) wait 0.1;
	t("foe_respawn", foe.sessionstate == "playing", "");
	deaths = otto.deaths;
	otto setWeaponSlotClipAmmo("primary", 0); otto setWeaponSlotAmmo("primary", 0); // unarmed, so the opponent wins
	for(k = 0; k < 6 && otto.deaths == deaths; k++)
	{
		if(otto.sessionstate == "playing" && foe.sessionstate == "playing") { otto setOrigin(c[1]); foe setOrigin(c[2]); }
		wait 2.5;
	}
	natural = (otto.deaths > deaths);
	if(!natural) otto suicide();
	t("death", otto.deaths > deaths || otto.sessionstate == "dead", "shot by opponent: " + natural);
	for(i = 0; i < 120 && otto.sessionstate != "playing"; i++) wait 0.1;
	t("respawn", otto.sessionstate == "playing", "after " + (i * 0.1) + "s, weapon " + otto getCurrentWeapon());
	n = 0; for(i = 0; i < 16; i++) if(maps\mp\gametypes\_codbots::isEngineBot(i)) n++;
	t("one_bot", n == 2, n + " test clients: Otto and the test opponent");

	iPrintLnBold("Now Otto is kicked and his slot reused");
	// Removal happens from the host console; the harness does it on this line.
	logPrint("T;KICKME\n");
	slot = otto getEntityNumber();
	for(i = 0; i < 100 && isDefined(level.codbots[slot]); i++) wait 0.1;
	t("removed", !isDefined(level.codbots[slot]) && getCvar("codbots_in" + slot) == "0", "slot " + slot + " input cleared");
	wait 0.3;
	t("engine_free", !(maps\mp\gametypes\_codbots::isEngineBot(slot)), "engine no longer runs a bot there");
	p = undefined;
	for(i = 0; i < 24; i++) { p = addtestclient(); if(isPlayer(p)) { if(p getEntityNumber() == slot) break; } wait 0.5; }
	if(isPlayer(p)) t("slot_reuse", p getEntityNumber() == slot && !isDefined(p.codbot) && !isDefined(p.codbot_goal), "new client in slot " + p getEntityNumber() + " named " + p.name + ", nothing inherited");
	else t("slot_reuse", false, "no client");
	done();
}
t(name, ok, note) { r = "FAIL"; if(ok) r = "PASS"; logPrint("T;" + r + ";" + name + ";" + note + "\n"); iPrintLn(r + " " + name); }
done() { iPrintLnBold("^2Test finished.^7 See the results window"); wait 0.2; logPrint("T;END\n"); }
waitBot()
{
	for(i = 0; i < 80; i++)
	{
		if(isDefined(level.codbots)) for(s = 0; s < 16; s++) if(isDefined(level.codbots[s]) && level.codbots[s].sessionstate == "playing") { wait 0.3; return level.codbots[s]; }
		wait 0.25;
	}
	return undefined;
}
// A -> P -> B where A cannot see B but both legs are clear at hull width.
findCorner()
{
	sp = getEntArray("mp_teamdeathmatch_spawn", "classname");
	for(i = 0; i < sp.size; i++)
	{
		wait 0.05;
		for(j = 0; j < sp.size; j++)
		{
			a = sp[i].origin; b = sp[j].origin; d = distance(a, b);
			if(i == j || d < 350 || d > 900 || abs(a[2] - b[2]) > 30) continue;
			if(clear(a, b, 0, 40)) continue;
			for(x = -400; x <= 400; x += 100) for(y = -400; y <= 400; y += 100)
			{
				p = (a[0] + x, a[1] + y, a[2]);
				if(distance(a, p) < 200 || distance(p, b) < 200) continue;
				if(!clear(a, p, 0, 40)) continue;
				g = bulletTrace(p + (0,0,40), p + (0,0,-60), false, undefined);
				if(g["fraction"] == 1 || abs(g["position"][2] - a[2]) > 20) continue;
				if(hull(a, p) && hull(p, b)) { r[0] = a; r[1] = p; r[2] = b; return r; }
			}
			wait 0.05;
		}
	}
	return undefined;
}
abs(v) { if(v < 0) return 0 - v; return v; }
hull(a, b) { return clear(a, b, 20, 20) && clear(a, b, -20, 20) && clear(a, b, 20, 60) && clear(a, b, -20, 60) && clear(b, a, 0, 20); }
clear(a, b, side, z)
{
	n = vectorNormalize((b[0] - a[0], b[1] - a[1], 0));
	o = (n[1] * side, (0 - n[0]) * side, z);
	tr = bulletTrace(a + o, b + o, false, undefined);
	return (tr["fraction"] == 1);
}
