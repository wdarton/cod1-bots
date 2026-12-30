const fs=require('fs');function ed(p,list){let s=fs.readFileSync(p,'latin1');for(const[a,b]of list){if(s.split(a).length!==2)throw p+' '+(s.split(a).length-1)+': '+a.slice(0,90);s=s.replace(a,()=>b)}fs.writeFileSync(p,s,'latin1')}
ed('mod/maps/MP/gametypes/_codbots_team.gsc',[["how, now); self say(\"quickstatements\", \"1\", 9000);","how, now); self say(\"quickstatements\", \"1\", 12000);"]]);
ed('tests/team/maps/MP/gametypes/_codbots_teamtest.gsc',[
["main()\n{","//   m  orders in the modes with an objective: bots leave their job for the person, and take it up again afterwards. In modes with rounds \"Move in!\" sends all of them\nmain()\n{"],
["wait 5.5; level thread menus(); c = getCvar(\"test_case\");","c = getCvar(\"test_case\"); if(c == \"m\") { modes(); return; } wait 5.5; level thread menus();"],
["// ---- orders ----\n",`// ---- in the other modes ----
modes()
{
	g = getCvar("g_gametype"); rounds = (g == "sd" || g == "re"); mine = "axis"; theirs = "allies"; if(rounds) { mine = game["attackers"]; if(g == "re") mine = game["re_attackers"]; theirs = "allies"; if(mine == "allies") theirs = "axis"; }
	if(!isDefined(game["tt_on"]))
	{
		game["tt_on"] = true; wait 5.5; level thread menus(); n[0] = "Bill"; n[1] = "Sam"; n[2] = "Joe"; n[3] = "Tom"; for(i = 0; i < 4; i++) { maps\\mp\\gametypes\\_codbots::addBot(n[i], mine, ""); wait 0.35; } if(g == "bel") maps\\mp\\gametypes\\_codbots::addBot("Walt", mine, "");
		p = stranger(mine); if(g != "bel") { e = stranger(theirs); if(!rounds) away(e); } if(rounds) return; // the round starts now
	}
	else level thread menus();
	p = undefined; for(i = 0; i < 200 && (rounds && !game["matchstarted"]); i++) wait 0.1; if(rounds && !game["matchstarted"]) return; wait 3; l = getEntArray("player", "classname"); for(i = 0; i < l.size; i++) if(!isDefined(l[i].codbot)) { if(l[i].pers["team"] == mine && !isDefined(p)) p = l[i]; else away(l[i]); l[i].awe_invulnerable = true; }
	if(!isDefined(p)) { t("person", false, "nobody on " + mine); logPrint("TT;END\\n"); return; } p.cb_ashuman = true; p.nav_stuckcount = 0; p.nav_lost = 0; p.f_erry = 0; p.f_errp = 0; p.f_visible = false; p.cb_spawned = getTime(); p maps\\mp\\gametypes\\_codbots_fight::reset(); setCvar("codbots_teamwork", "50");
	wait 5; b = side(mine); near0 = 0; for(i = 0; i < b.size; i++) { x = b[i] maps\\mp\\gametypes\\_codbots_team::beside(maps\\mp\\gametypes\\_codbots_team::cellNear(p.origin), p.origin, 120, 600, p.origin); if(isDefined(x) && !isDefined(b[i].cb_perch)) { b[i] maps\\mp\\gametypes\\_codbots_nav::stopMoving(); b[i] put(level.nav_o[x]); } }
	p speaks("quickcommands", "1"); wait 1; n = order(b, "follow"); p walkTo(goal(p.origin, 700, 1500)); wait 8; b = side(mine); m = near(b, p.origin, 700); t("follow me in " + g, n >= b.size - 1 && m >= b.size - 1, n + " of " + b.size + " told, " + m + " with the person at the end");
	if(rounds) { p speaks("quickcommands", "2"); wait 1.2; go = false; if(g == "sd") { for(i = 0; i < level.sd_go.size; i++) if(level.sd_go[i]) go = true; } else for(i = 0; i < level.re_go.size; i++) if(level.re_go[i]) go = true; t("move in starts the attack", go && order(b, "follow") == 0, "go " + go + ", still following " + order(b, "follow")); }
	else { p.awe_invulnerable = undefined; p suicide(); }
	wait 9; b = side(mine); job = 0; busy = 0; for(i = 0; i < b.size; i++) { if(isDefined(b[i].sd_job) || isDefined(b[i].re_job) || isDefined(b[i].hq_job) || isDefined(b[i].bel_prey) || isDefined(b[i].bel_dest)) job++; if(!isDefined(b[i].tm_order)) busy++; } t("back to work in " + g, busy == b.size && job >= b.size - 1, job + " of " + b.size + " have a job again");
	logPrint("TT;END\\n");
}
side(team) { p = getEntArray("player", "classname"); o = []; for(i = 0; i < p.size; i++) if(isDefined(p[i].codbot) && p[i].sessionstate == "playing" && p[i].pers["team"] == team) o[o.size] = p[i]; return o; }

// ---- orders ----
`],
]);
ed('tools/teamtest.js',[
["CASES=\"c p v\", one server for each; \"p0\" is p with codbots_teamwork 0.","CASES=\"c p v\", one server for each; \"p0\" is p with codbots_teamwork 0, \"msd\", \"mre\", \"mhq\" and \"mbel\" are m in those modes."],
["'+set','g_gametype','tdm',","'+set','g_gametype',c[0]==='m'?c.slice(1):'tdm',"],
]);
