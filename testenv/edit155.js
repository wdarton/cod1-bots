const fs=require('fs');function ed(p,list){let s=fs.readFileSync(p,'latin1');for(const[a,b]of list){if(s.split(a).length!==2)throw p+' '+(s.split(a).length-1)+': '+a.slice(0,90);s=s.replace(a,()=>b)}fs.writeFileSync(p,s,'latin1')}
ed('tests/team/maps/MP/gametypes/_codbots_teamtest.gsc',[
["//   m  orders in the modes","//   r  a real game window (HOSTED=1): does the script take its player for a person, where does it think they look, and do bots listen to them?\n//   m  orders in the modes"],
["	if(c == \"c\") callOuts();","	if(c == \"r\") real(); if(c == \"c\") callOuts();"],
["// ---- in the other modes ----\n",`// ---- a real player ----
real()
{
	me = undefined; while(!isDefined(me)) { wait 0.5; p = getEntArray("player", "classname"); for(i = 0; i < p.size; i++) if(p[i] getEntityNumber() == 0 && !isDefined(p[i].codbot)) me = p[i]; } w["american"] = "m1garand_mp"; w["british"] = "enfield_mp"; w["russian"] = "mosin_nagant_mp";
	wait 1; me notify("menuresponse", game["menu_serverinfo"], "close"); wait 0.5; me closeMenu(); me notify("menuresponse", game["menu_team"], "allies"); wait 0.5; me closeMenu(); me notify("menuresponse", game["menu_weapon_allies"], w[game["allies"]]); wait 0.5; me closeMenu(); wait 1; b = add(4, "allies"); wait 4; me.awe_invulnerable = true;
	t("a person", me.sessionstate == "playing" && maps\\mp\\gametypes\\_codbots_skill::isHuman(me) && isDefined(me.tm_ears), me.name + " " + me.sessionstate);
	for(k = 0; k < 3; k++) { me setPlayerAngles((20 - k * 20, 60 + k * 90, 0)); wait 1; o = me maps\\mp\\gametypes\\_codbots_team::lookAt(); a = vectorToAngles(o - me.origin); d = abs(maps\\mp\\gametypes\\_codbots_fight::wrap(a[1] - me.angles[1])); logPrint("TT;looks;set " + (20 - k * 20) + " " + (60 + k * 90) + ";script reads " + me.angles + ";place " + (int)distance(o, me.origin) + " away, " + d + " degrees off\\n"); }
	for(i = 0; i < 4; i++) { x = b[i] maps\\mp\\gametypes\\_codbots_team::beside(maps\\mp\\gametypes\\_codbots_team::cellNear(me.origin), me.origin, 150, 700, me.origin); b[i] maps\\mp\\gametypes\\_codbots_nav::stopMoving(); if(isDefined(x)) b[i] put(level.nav_o[x]); }
	me speaks("quickcommands", "1"); wait 1; n = order(b, "follow"); wait 9; m = near(b, me.origin, 650); c = near(b, me.origin, 55); t("follow me", n == 4 && m >= 3 && c == 0, n + " told, " + m + " around the person, " + c + " too close"); me speaks("quickcommands", "8"); wait 1; t("regroup", order(b, "regroup") == 4, order(b, "regroup") + " told");
}

// ---- in the other modes ----
`]]);
