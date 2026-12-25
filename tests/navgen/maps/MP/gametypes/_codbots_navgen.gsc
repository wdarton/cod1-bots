// Builds nav\<map>.nav. Run with tools/navgen.js.
main()
{
	wait 2;
	n = 0;
	n = n + avoid("minefield", "targetname");
	n = n + avoid("trigger_hurt", "classname");
	logPrint("NG;avoid;" + n + "\n");
	seed("mp_teamdeathmatch_spawn"); seed("mp_deathmatch_spawn");
	seed("mp_searchanddestroy_spawn_allied"); seed("mp_searchanddestroy_spawn_axis");
	seed("mp_retrieval_spawn_allied"); seed("mp_retrieval_spawn_axis");
	if(getCvarInt("codbots_navdebug") == 1) { p = addtestclient(); wait 0.3; p notify("menuresponse", game["menu_team"], "axis"); wait 0.2; p notify("menuresponse", game["menu_weapon_axis"], "kar98k_mp"); wait 0.3; p setPlayerAngles((10, 77, 0)); setCvar("codbots_navdebug", "1"); wait 0.2; logPrint("NG;pos;" + p.origin + "\n"); }
	cmd("build");
	while(getCvar("codbots_navbuilt") == "") wait 0.1;
	logPrint("NG;built;" + getCvar("codbots_navbuilt") + "\n");
}
cmd(s) { setCvar("codbots_navcmd", s); while(getCvar("codbots_navcmd") != "") wait 0.05; }
avoid(v, k)
{
	e = getEntArray(v, k);
	for(i = 0; i < e.size; i++) cmd("avoid " + e[i] getEntityNumber());
	return e.size;
}
seed(c)
{
	e = getEntArray(c, "classname"); step = 1; if(e.size > 40) step = 2;
	for(i = 0; i < e.size; i = i + step) cmd("seed " + e[i].origin[0] + " " + e[i].origin[1] + " " + e[i].origin[2]);
	logPrint("NG;seeds;" + c + ";" + e.size + "\n");
}
