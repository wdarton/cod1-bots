const fs=require('fs');let f='tests/bushview/maps/MP/gametypes/_codbots_bushview.gsc',s=fs.readFileSync(f,'latin1');const one=(a,b)=>{if(s.split(a).length!==2)throw Error(s.split(a).length-1+' '+a);s=s.replace(a,()=>b)};
one("	switch(getCvar(\"mapname\"))","	if(getCvarInt(\"bv_auto\") > 0) { auto(getCvarInt(\"bv_auto\")); logPrint(\"BV;END\\n\"); return; }\n	switch(getCvar(\"mapname\"))");
s+=`// bv_auto <n>: n places where the bots' rule only just says "visible" although there are leaves in between. A person has to see something there too.
auto(n)
{
	for(k = 0; k < 90000 && n > 0; k++)
	{
		if(k % 60 == 59) wait 0.05; a = level.nav_o[randomInt(level.nav_o.size)]; b = level.nav_o[randomInt(level.nav_o.size)]; d = distance(a, b); if(d < 180 || d > 700) continue;
		e = a + (0,0,62); c = b + (0,0,44); t = bulletTrace(e, c, false, undefined); if(t["fraction"] < 1) continue; if(!over(e, c, 8) || over(e, c, 16) || !over(e, c + (0,0,18), 8)) continue;
		shot("auto", a, b); n--;
	}
}
over(e, c, l) { return maps\\mp\\gametypes\\_codbots_sight::greenerThan(e, c, l); }
`;fs.writeFileSync(f,s,'latin1');
f='tools/bushview.js';s=fs.readFileSync(f,'utf8');s=s.split("'+set','scr_awe_mortar','0','+map',map]").join("'+set','scr_awe_mortar','0','+set','bv_auto',process.env.AUTO||'0','+map',map]");s=s.replace("with the bots' verdict for each","with the bots' verdict for each. AUTO=8: eight random spots where the bots only just see someone through leaves");fs.writeFileSync(f,s);
