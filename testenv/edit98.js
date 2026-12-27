const fs=require('fs');let f='tests/bushpick/maps/MP/gametypes/_codbots_bushpick.gsc',s=fs.readFileSync(f,'latin1');const one=(a,b)=>{if(s.split(a).length!==2)throw Error(s.split(a).length-1+' '+a);s=s.replace(a,()=>b)};
one("	for(k = 0; k < 60000; k++)\n	{\n		if(k % 60 == 59) wait 0.05; a = level.nav_o[randomInt(level.nav_o.size)]; b = level.nav_o[randomInt(level.nav_o.size)]; d = distance(a, b); if(d < 200 || d > 700) continue;","	n = getCvarInt(\"bp_edge\"); if(n > 0) { edges(n); return; } // bp_edge: this many places that are only just visible to the bots\n	for(k = 0; k < 60000; k++)\n	{\n		if(k % 60 == 59) wait 0.05; a = level.nav_o[randomInt(level.nav_o.size)]; b = level.nav_o[randomInt(level.nav_o.size)]; d = distance(a, b); if(d < 200 || d > 700) continue;");
s+=`edges(n)
{
	used = []; traces = 0;
	for(k = 0; k < 900000 && n > 0; k++)
	{
		if(k % 1500 == 1499 || traces > 90) { traces = 0; wait 0.05; } a = level.nav_o[randomInt(level.nav_o.size)]; b = level.nav_o[randomInt(level.nav_o.size)]; d = distance(a, b); if(d < 180 || d > 700) continue;
		traces++; e = a + (0,0,62); c = b + (0,0,44); t = bulletTrace(e, c, false, undefined); if(t["fraction"] < 1) continue; if(!g(e, c, 8) || g(e, c, 16) || !g(e, c + (0,0,18), 8)) continue;
		near = false; for(i = 0; i < used.size; i++) if(distance(used[i], a) < 150) near = true; if(near) continue; used[used.size] = a; n--;
		logPrint("BP;shot(\\"edge\\", (" + (int)a[0] + "," + (int)a[1] + "," + (int)a[2] + "), (" + (int)b[0] + "," + (int)b[1] + "," + (int)b[2] + "));\\n");
	}
	logPrint("BP;END\\n");
}
`;fs.writeFileSync(f,s,'latin1');
f='tests/bushview/maps/MP/gametypes/_codbots_bushview.gsc';s=fs.readFileSync(f,'latin1');s=s.replace(/\tif\(getCvarInt\("bv_auto"\) > 0\)[^\n]*\n/,'	if(getCvarInt("bv_auto") > 0) { maps\\mp\\gametypes\\_codbots_bushedges::main(); logPrint("BV;END\\n"); return; } // places found by tests/bushpick\n');s=s.slice(0,s.indexOf('// bv_auto <n>'));fs.writeFileSync(f,s,'latin1');
f='tools/bushview.js';s=fs.readFileSync(f,'utf8');s=s.replace("AUTO=8: eight random spots where the bots only just see someone through leaves","AUTO=1: the places in _codbots_bushedges.gsc instead, where bots only just see someone through leaves (found by tools/bushedges.js)");fs.writeFileSync(f,s);
