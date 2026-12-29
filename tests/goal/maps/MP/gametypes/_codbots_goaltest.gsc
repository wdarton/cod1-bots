// Does a delivery count while somebody else stands in the goal? Nobody has to walk for this: everyone is put where they are needed.
main()
{
	while(!isDefined(level.codbots)) wait 0.05; mine = game["re_attackers"]; theirs = game["re_defenders"];
	if(!isDefined(game["gt_on"])) { game["gt_on"] = true; wait 5.5; for(i = 0; i < 4; i++) { maps\mp\gametypes\_codbots::addBot("Bill" + i, mine, ""); wait 0.3; } maps\mp\gametypes\_codbots::addBot("Otto", theirs, ""); return; }
	if(!game["matchstarted"]) return; if(!isDefined(game["gt_n"])) game["gt_n"] = 0; n = game["gt_n"]; game["gt_n"] = n + 1; if(n >= 6) { logPrint("GT;END\n"); return; }
	while(!level.re_on) wait 0.05; wait 2; b = []; p = getEntArray("player", "classname"); for(i = 0; i < p.size; i++) if(p[i].pers["team"] == mine) b[b.size] = p[i];
	c = b[0]; for(i = 1; i < b.size; i++) if(b[i] getEntityNumber() > c getEntityNumber()) c = b[i]; l = level.re_near[level.re_goal[0]]; k = 0; help = (n % 2 == 1); c.codbot = true; // only the library of the mod would tell after a restart
	for(i = 0; i < b.size; i++) { b[i].codbot_busy = true; if(b[i] == c || k >= l.size - 1) continue; b[i] setOrigin(l[k]["o"] + (0,0,2)); k++; }
	wait 1; level.retrieval_objective[0].trigger notify("trigger", c); wait 0.5; e = level.re_ent[0]; h = maps\mp\gametypes\_codbots_re::holder(e); got = "nobody"; if(isDefined(h)) got = h.name; if(!help) level thread mute(c);
	c setOrigin(l[k]["o"] + (0,0,2)); t0 = getTime(); level thread watch(c); while(isDefined(level.re_ent[0]) && level.objectives_done == 0 && getTime() - t0 < 8000) wait 0.05;
	logPrint("GT;" + n + ";carried by " + got + ";help " + help + ";in the goal " + c isTouching(level.retrieval_objective[0].goal) + ";at " + c.origin + " put at " + l[k]["o"] + ";delivered " + level.objectives_done + ";after " + (getTime() - t0) + " ms\n"); if(!level.roundended) level thread maps\mp\gametypes\re::endRound("draw");
}
mute(c) { while(isDefined(c) && !level.roundended) { c.re_in = undefined; c.re_in = getTime() + 100000; wait 0.05; } }
watch(c)
{
	for(i = 0; i < 12 && !level.roundended; i++) { r = "-"; if(isDefined(c.re_in)) r = getTime() - c.re_in; t = "no goal"; e = level.re_ent[0]; if(isDefined(e) && isDefined(e.goal)) t = c isTouching(e.goal); b = "-"; if(isDefined(level.re_by[0])) b = level.re_by[0].name; logPrint("GW;" + i + ";in " + r + ";touching " + t + ";state " + level.re_state[0] + ";by " + b + ";ours " + isDefined(c.codbot) + ";" + c.origin + ";" + c.sessionstate + "\n"); wait 0.3; }
}
