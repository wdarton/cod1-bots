const fs=require('fs');let f='tests/runby/maps/MP/gametypes/_codbots_runby.gsc',s=fs.readFileSync(f,'latin1');
const sub=(a,b)=>{if(s.split(a).length!==2)throw Error(s.split(a).length-1+' '+a);s=s.replace(a,()=>b)};
sub('	for(m = 0; m < 3; m++)\n	{\n		bot maps','	if(getCvar("runby_mode") == "slow") slow(bot, h, a, f, y);\n	else for(m = 0; m < 3; m++)\n	{\n		bot maps');
sub('if(getCvar("runby_mode") == "legs") { legs(); return; }','if(getCvar("runby_mode") == "legs" || getCvar("runby_mode") == "slow") { legs(); return; }');
s+=`// The same place, but slowly: steady paces from a crawl to a run, then standing and turning, then stop and go.
slow(bot, h, a, f, y)
{
	p[0] = 28; p[1] = 45; p[2] = 76; p[3] = 127; p[4] = 0; p[5] = -1; n = "codbots_in" + bot getEntityNumber();
	for(m = 0; m < 6; m++)
	{
		go = p[m]; back = go * 218 / 127 * 0.8; if(go < 0) back = 100; setCvar(n, 1073741824); bot setOrigin(a + (f[0] * (380 - back), f[1] * (380 - back), 2)); bot setPlayerAngles((0, y, 0)); wait 0.8; logPrint("RB;pass " + m + ";" + getTime() + "\\n"); v = y;
		for(i = 0; i < 32; i++)
		{
			x = go; if(go < 0) { x = 127; if(i % 12 > 6) x = 0; } if(m == 4) { v = v + 6; }
			setCvar(n, 1073741824 + " " + x + " 0"); bot setPlayerAngles((0, v, 0)); logPrint("LG;" + m + ";" + getTime() + ";" + x + ";" + bot.origin + "\\n"); wait 0.05;
		}
	}
}
`;fs.writeFileSync(f,s,'latin1');
