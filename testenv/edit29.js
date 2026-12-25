const fs=require('fs');let f='tests/runby/maps/MP/gametypes/_codbots_runby.gsc',s=fs.readFileSync(f,'latin1');const nl=s.includes('\r\n')?'\r\n':'\n';
s=s.replace('	setCvar("codbots_patrol", "0"); while(','	if(getCvar("runby_mode") == "legs") { legs(); return; }'+nl+'	setCvar("codbots_patrol", "0"); while(');
s+=`// One bot runs straight past the camera three times: forward key only, then with short sidesteps like the steering makes,
// then with the forward key let go now and then. Shows what the game draws for each.
legs()
{
	setCvar("codbots_patrol", "0"); while(!isDefined(level.nav_ready) || !level.nav_ready) wait 0.1; wait 5;
	w = getCvar("runby_gun"); if(w == "") w = "kar98k_mp";
	bot = maps\\mp\\gametypes\\_codbots::addBot("Runner", "axis", w); while(bot.sessionstate != "playing") wait 0.1;
	h = undefined; while(!isDefined(h)) { wait 0.5; h = maps\\mp\\gametypes\\_codbots_watch::human(); } wait 2;
	h notify("menuresponse", game["menu_team"], "axis"); wait 0.5; h notify("menuresponse", game["menu_weapon_axis"], "kar98k_mp"); wait 0.5; h closeMenu(); wait 0.5; h closeMenu();
	for(i = 0; i < 100 && h.sessionstate != "playing"; i++) wait 0.1;
	ok = false;
	for(k = 0; k < 6000 && !ok; k++) // flat open ground, 760 long, with room for the camera beside it
	{
		if(k % 60 == 59) wait 0.05; a = level.nav_o[randomInt(level.nav_o.size)]; y = randomInt(360); f = anglesToForward((0, y, 0)); r = (f[1], 0 - f[0], 0); ok = true;
		for(j = 0; j <= 19 && ok; j++) { p = a + (f[0] * 40 * j, f[1] * 40 * j, 0); t = bulletTrace(p + (0,0,40), p - (0,0,40), false, undefined); if(t["fraction"] == 1) ok = false; else { g = t["position"][2] - a[2]; if(g > 14 || g < -14) ok = false; } }
		if(!ok) continue; c = a + (f[0] * 380 + r[0] * 230, f[1] * 380 + r[1] * 230, 0); t = bulletTrace(c + (0,0,60), c - (0,0,40), false, undefined); if(t["fraction"] == 1) { ok = false; continue; } c = t["position"];
		for(e = -1; e <= 1 && ok; e++) { side = (r[0] * 18 * e, r[1] * 18 * e, 0); for(z = 20; z <= 60; z = z + 20) { t = bulletTrace(a + side + (0,0,z), a + side + (f[0] * 760, f[1] * 760, z), false, undefined); if(t["fraction"] < 1) ok = false; } }
		for(j = 0; j <= 4 && ok; j++) if(!maps\\mp\\gametypes\\_codbots_sight::clear(c + (0,0,60), a + (f[0] * 190 * j, f[1] * 190 * j, 20), undefined)) ok = false;
	}
	if(!ok) { logPrint("RB;none\\nRB;END\\n"); return; }
	h setOrigin(c + (0,0,4)); wait 0.3; l = vectorToAngles((0 - r[0], 0 - r[1], 0)); h setPlayerAngles((4, l[1], 0)); wait 0.5; h setPlayerAngles((4, l[1], 0)); bot.codbot_busy = true;
	bot maps\\mp\\gametypes\\_codbots::setInput(0); bot setOrigin(a + (0,0,2)); wait 0.8; h setClientCvar("cb_act", "record runby"); wait 0.4; h setClientCvar("cb_act", "wait"); wait 0.8;
	for(m = 0; m < 3; m++)
	{
		bot maps\\mp\\gametypes\\_codbots::setInput(0); bot setOrigin(a + (0,0,2)); bot setPlayerAngles((0, y, 0)); wait 0.8; logPrint("RB;pass " + m + ";" + getTime() + "\\n");
		for(i = 0; i < 64; i++)
		{
			b = 65536; v = y; n = i % 16; if(m == 1 && n >= 8 && n < 11) { b = b + 262144; v = y + 45; if(getCvar("runby_turn") == "0") v = y; } if(m == 2 && n >= 8 && n < 10) b = 0;
			bot maps\\mp\\gametypes\\_codbots::setInput(b); bot setPlayerAngles((0, y, 0)); logPrint("LG;" + m + ";" + getTime() + ";" + b + ";" + bot.origin + "\\n"); wait 0.05;
		}
	}
	bot maps\\mp\\gametypes\\_codbots::setInput(0); wait 0.5; h setClientCvar("cb_act", "stoprecord"); wait 0.6; h setClientCvar("cb_act", "wait"); logPrint("RB;END\\n");
}
`;fs.writeFileSync(f,s,'latin1');
f='tools/runby.js';s=fs.readFileSync(f,'utf8');s=s.replace("'+set','runby_seed',seed,","'+set','runby_seed',seed,'+set','runby_mode',process.env.MODE||'','+set','runby_gun',process.env.GUN||'',");fs.writeFileSync(f,s);
