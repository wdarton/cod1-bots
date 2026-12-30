const fs=require('fs');function ed(p,list){let s=fs.readFileSync(p,'latin1');for(const[a,b]of list){if(s.split(a).length!==2)throw p+': '+a.slice(0,80);s=s.replace(a,()=>b)}fs.writeFileSync(p,s,'latin1')}
const d='mod/maps/MP/gametypes/';
ed(d+'_codbots_bel.gsc',[
["{ level.bel_on = true; note(\"on\"); }","{ level.bel_on = true; level thread survey(); }"],
["// The marker everybody on the other side has","// How far one can be seen from at each cover spot: the average over eight directions, and a good deal more for every long lane it lies in.\n// Done bit by bit when the map has started.\nsurvey()\n{\n	for(k = 0; k < 8; k++) { f = anglesToForward((0, k * 45 + 10, 0)); way[k] = (f[0] * 2000, f[1] * 2000, 0); } level.bel_seen = []; n = level.nav_cover.size;\n	for(i = 0; i < n; i++)\n	{\n		e = level.nav_cover[i][\"o\"] + (0,0,52); s = 0;\n		for(k = 0; k < 8; k++) { t = bulletTrace(e, e + way[k], false, undefined); v = t[\"fraction\"] * 2000; if(v > 500 && maps\\mp\\gametypes\\_codbots_sight::green(e, t[\"position\"])) v = 500; s = s + v * 0.125; if(v > 900) s = s + 90; }\n		level.bel_seen[i] = s; if(i % 8 == 7) wait 0.05;\n	}\n	note(\"surveyed;\" + n);\n}\n// The marker everybody on the other side has"],
["walls * 30 + d * 0.35;","walls * 15 + d * 0.35; if(isDefined(level.bel_seen[j])) s = s + level.bel_seen[j] * 0.8; else s = s + 600;"],
]);
