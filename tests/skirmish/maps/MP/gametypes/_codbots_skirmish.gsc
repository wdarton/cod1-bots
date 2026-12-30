// Two teams of patrolling bots. test_axis / test_allies set the numbers.
main()
{
	while(!isDefined(level.codbots)) wait 0.1;
	if(isDefined(game["sk_done"])) { level thread table(); return; } game["sk_done"] = true; // modes with rounds start the scripts afresh every round, the bots stay
	if(getCvar("test_host") != "") level thread hostJoins(getCvar("test_host"));
	wait 5.5;
	p = getEntArray("player", "classname"); for(i = 0; i < p.size; i++) if(isDefined(p[i].codbot)) return; // map_restart: they are still here
	if(getCvarInt("test_nobush") > 0) level.fo_off = true;
	ax = getCvarInt("test_axis"); al = getCvarInt("test_allies");
	names[0] = "Otto"; names[1] = "Jack"; names[2] = "Karl"; names[3] = "Bill"; names[4] = "Fritz"; names[5] = "Sam"; names[6] = "Hans"; names[7] = "Joe"; names[8] = "Emil"; names[9] = "Tom"; names[10] = "Kurt"; names[11] = "Walt";
	if(getCvarInt("test_profiles") > 0) { setCvar("codbots_add", ax + al); wait (ax + al) * 0.6 + 1; ax = 0; al = 0; } // let the profiles decide
	for(i = 0; i < 6; i++)
	{
		if(i < ax) { maps\mp\gametypes\_codbots::addBot(names[i * 2], "axis", ""); wait 0.3; }
		if(i < al) { maps\mp\gametypes\_codbots::addBot(names[i * 2 + 1], "allies", ""); wait 0.3; }
	}
	if(getCvar("test_tw_axis") != "") { wait 1; p = getEntArray("player", "classname"); for(i = 0; i < p.size; i++) if(isDefined(p[i].codbot)) { p[i].cb_profile["teamwork"] = getCvarInt("test_tw_" + maps\mp\gametypes\_codbots_match::teamOf(p[i])); p[i].cb_ver = 0; } } // one side works together, the other does not
	logPrint("SK;ready\n");
	if(getCvar("g_gametype") == "hq") level thread points();
	if(getCvarInt("test_seconds") < 1) return;
	wait getCvarInt("test_seconds");
	p = getEntArray("player", "classname");
	for(i = 0; i < p.size; i++) logPrint("SK;" + p[i].name + ";" + p[i].pers["team"] + ";score " + p[i].score + ";deaths " + p[i].deaths + ";" + p[i].nav_state + ";" + p[i].origin + "\n");
	logPrint("SK;end\n");
}

// Headquarters: the points of both teams, for tools/matchtest.js
points() { for(;;) { logPrint("HQP;allies;" + getTeamScore("allies") + "\n"); logPrint("HQP;axis;" + getTeamScore("axis") + "\n"); wait 3; } }
// Modes with rounds: who is where, a few seconds into each round. For tools/roundtest.js
table()
{
	wait 8; p = getEntArray("player", "classname"); logPrint("RD;round " + game["roundsplayed"] + ";codbots_axis " + getCvar("codbots_axis") + ";codbots_allies " + getCvar("codbots_allies") + ";codbots_lock " + getCvar("codbots_lock") + ";score " + game["axisscore"] + " " + game["alliedscore"] + "\n");
	for(i = 0; i < p.size; i++) { if(!isDefined(p[i].codbot)) continue; r = "-"; if(isDefined(p[i].cb_role)) r = p[i].cb_role; logPrint("RDP;" + p[i].name + ";" + p[i].pers["team"] + ";" + r + ";" + p[i].pers["weapon"] + ";" + p[i] getWeaponSlotWeapon("primary") + ";" + p[i].cb_mood + ";" + p[i].sessionstate + ";deaths " + p[i].pers["deaths"] + "\n"); }
}
// In Behind Enemy Lines whoever joins first is made one of the hunted at once and chooses a weapon for that side.
// The one whose game window it is closes the server info, picks a side and a weapon, and then stands about. For tools/hosttest.js
hostJoins(team)
{
	w["american"] = "m1garand_mp"; w["british"] = "enfield_mp"; w["russian"] = "mosin_nagant_mp"; w["german"] = "kar98k_mp"; me = undefined;
	while(!isDefined(me)) { wait 0.5; p = getEntArray("player", "classname"); for(i = 0; i < p.size; i++) if(p[i] getEntityNumber() == 0 && !isDefined(p[i].codbot)) me = p[i]; }
	wait 1; me notify("menuresponse", game["menu_serverinfo"], "close"); wait 0.5; me closeMenu(); me notify("menuresponse", game["menu_team"], team); wait 0.5; if(level.cb_bel) { wait 2; team = me.pers["team"]; } me closeMenu(); me notify("menuresponse", game["menu_weapon_" + team], w[game[team]]); wait 0.5; me closeMenu();
	logPrint("SK;host;" + me.name + ";" + me.pers["team"] + ";" + me.sessionstate + "\n");
}
