const fs=require('fs');const f='tests/bushpick/maps/MP/gametypes/_codbots_bushpick.gsc';let s=fs.readFileSync(f,'latin1');const one=(a,b)=>{if(s.split(a).length!==2)throw Error(a);s=s.replace(a,()=>b)};
one('	for(k = 0; k < 60000; k++)','	far = getCvarInt("bp_far"); if(far > 0) { fogged(far); return; } // bp_far: where fog hides everything; finds long views instead\n	for(k = 0; k < 60000; k++)');
s+=`fogged(far)
{
	for(i = 5; i < 10; i++) got[i] = 0;
	for(k = 0; k < 60000; k++)
	{
		if(k % 80 == 79) wait 0.05; a = level.nav_o[randomInt(level.nav_o.size)]; b = level.nav_o[randomInt(level.nav_o.size)]; d = distance(a, b); i = (int)(d * 10 / far); if(i < 5 || i > 9 || got[i] >= 2) continue;
		e = a + (0,0,60); if(bulletTrace(e, b + (0,0,42), false, undefined)["fraction"] < 1 || bulletTrace(e, b + (0,0,10), false, undefined)["fraction"] < 1 || g(e, b + (0,0,42), 1)) continue; got[i]++;
		logPrint("BP;shot(\\"fog " + (int)(d * 100 / far) + "%\\", (" + (int)a[0] + "," + (int)a[1] + "," + (int)a[2] + "), (" + (int)b[0] + "," + (int)b[1] + "," + (int)b[2] + "));\\n");
	}
	logPrint("BP;END\\n");
}
`;s=s.replace('if(bulletTrace(e, b + (0,0,42), false, undefined)["fraction"] < 1 || bulletTrace(e, b + (0,0,10), false, undefined)["fraction"] < 1 || g(e, b + (0,0,42), 1)) continue;','t = bulletTrace(e, b + (0,0,42), false, undefined); if(t["fraction"] < 1) continue; t = bulletTrace(e, b + (0,0,10), false, undefined); if(t["fraction"] < 1 || g(e, b + (0,0,42), 1)) continue;');fs.writeFileSync(f,s,'latin1');
