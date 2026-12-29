// MOD=mod,tests/goal node tools/server.js start +set g_gametype re +set scr_re_scorelimit 0 +map mp_dawnville, or another map with two objects
// One delivers the first object and stays in the goal, then another comes with the second. Does that one count, whatever slots the two are in, and
// if the carrier is not a bot? test_ears 1 shows who the game's trigger notices.
main()
{
	while(!isDefined(level.codbots)) wait 0.05; mine = game["re_attackers"]; theirs = game["re_defenders"];
	if(!isDefined(game["gt_on"])) { game["gt_on"] = true; wait 5.5; for(i = 0; i < 4; i++) { maps\mp\gametypes\_codbots::addBot("Bill" + i, mine, ""); wait 0.3; } maps\mp\gametypes\_codbots::addBot("Otto", theirs, ""); return; }
	if(!game["matchstarted"]) return; if(!isDefined(game["gt_n"])) game["gt_n"] = 0; n = game["gt_n"]; game["gt_n"] = n + 1; if(n >= 3) { logPrint("GT;END\n"); return; }
	while(!level.re_on) wait 0.05; wait 2; b = []; p = getEntArray("player", "classname"); for(i = 0; i < p.size; i++) if(p[i].pers["team"] == mine) { b[p[i] getEntityNumber()] = p[i]; p[i].codbot_busy = true; p[i] maps\mp\gametypes\_codbots_nav::stopMoving(); p[i] maps\mp\gametypes\_codbots::setInput(0); }

	c = b[1]; d = b[3]; if(n == 1) { c = b[3]; d = b[1]; } if(n == 2) c.codbot = undefined; l = level.re_near[level.re_goal[0]]; o = level.retrieval_objective;
	for(k = 0; k < o.size; k++) level thread ears(k, o[k].goal);
	o[0].trigger notify("trigger", d); wait 0.5; d setOrigin(l[0]["o"] + (0,0,2)); wait 2; logPrint("GT;first in;delivered " + level.objectives_done + "\n");
	g = o[1].goal; o[1].trigger notify("trigger", c); wait 0.5; c setOrigin(l[1]["o"] + (0,0,2)); t0 = getTime(); while(level.objectives_done < 2 && getTime() - t0 < 6000) wait 0.05;
	logPrint("GT;" + n + ";carrier " + c getEntityNumber() + " other " + d getEntityNumber() + ";touching " + c isTouching(g) + ";delivered " + level.objectives_done + ";after " + (getTime() - t0) + " ms\n"); if(!level.roundended) level thread maps\mp\gametypes\re::endRound("draw");
}
ears(k, g) { n = 0; for(;;) { g waittill("trigger", x); n++; if(n < 40 || n % 50 == 0) if(getCvarInt("test_ears") > 0) logPrint("GE;" + k + ";" + n + ";" + getTime() + ";by " + x getEntityNumber() + "\n"); } }
