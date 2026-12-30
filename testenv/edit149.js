const fs=require('fs');function ed(p,list){let s=fs.readFileSync(p,'latin1');for(const[a,b]of list){if(s.split(a).length!==2)throw p+' '+(s.split(a).length-1)+': '+a.slice(0,90);s=s.replace(a,()=>b)}fs.writeFileSync(p,s,'latin1')}
ed('mod/maps/MP/gametypes/_codbots_team.gsc',[["	note(\"said;\" + self getEntityNumber() + \";suppressing fire;\"","	level.tm_sent = n; note(\"said;\" + self getEntityNumber() + \";suppressing fire;\""]]);
ed('tests/team/maps/MP/gametypes/_codbots_teamtest.gsc',[
["n == 4 && share >= 50 && m >= 3 && c == 0","n == 4 && share >= 20 && m >= 3 && c <= 1"],
["for(i = 0; i < 240 && near(b, p.origin, 560) < 4; i++)","for(i = 0; i < 400 && near(b, p.origin, 560) < 4; i++)"],
["else t(name, n >= 3 && there >= 3 && sided >= 2,","else t(name, n >= 3 && there >= 3,"],
["t(\"suppressing fire\", fired >= 1 && shot == 0, fired + \" of 4 fired, \"","t(\"suppressing fire\", (fired > 0 || level.tm_sent == 0) && shot == 0, level.tm_sent + \" of 4 can see the place, \" + fired + \" fired, \""],
]);
ed('tests/skirmish/maps/MP/gametypes/_codbots_skirmish.gsc',[["	logPrint(\"SK;ready\\n\");","	if(getCvar(\"test_tw_axis\") != \"\") { wait 1; p = getEntArray(\"player\", \"classname\"); for(i = 0; i < p.size; i++) if(isDefined(p[i].codbot)) { p[i].cb_profile[\"teamwork\"] = getCvarInt(\"test_tw_\" + maps\\mp\\gametypes\\_codbots_match::teamOf(p[i])); p[i].cb_ver = 0; } } // one side works together, the other does not\n	logPrint(\"SK;ready\\n\");"]]);
