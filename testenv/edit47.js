const fs=require('fs');let f='tests/runby/maps/MP/gametypes/_codbots_runby.gsc',s=fs.readFileSync(f,'latin1');
const sub=(a,b)=>{if(s.split(a).length!==2)throw Error(s.split(a).length-1+' '+a);s=s.replace(a,()=>b)};
sub('if(getCvar("runby_mode") == "legs" || getCvar("runby_mode") == "slow") { legs(); return; }','if(getCvar("runby_mode") == "legs" || getCvar("runby_mode") == "slow" || getCvar("runby_mode") == "lean") { legs(); return; }');
sub('	if(getCvar("runby_mode") == "slow") slow(bot, h, a, f, y);\n','	if(getCvar("runby_mode") == "slow") slow(bot, h, a, f, y);\n	else if(getCvar("runby_mode") == "lean") lean(bot, a, f, y);\n');
s+=`// Full speed past the camera with a steady sideways share: from which one on does the game use its strafing legs?
// The last two change it all the time, the way steering does.
lean(bot, a, f, y)
{
	p[0] = 0; p[1] = 8; p[2] = 20; p[3] = 36; p[4] = 60; p[5] = 127; p[6] = -12; p[7] = -40; n = "codbots_in" + bot getEntityNumber();
	for(m = 0; m < 8; m++)
	{
		setCvar(n, 1073741824); bot setOrigin(a + (f[0] * 170, f[1] * 170, 2)); bot setPlayerAngles((0, y, 0)); wait 0.7; logPrint("RB;pass " + m + ";" + getTime() + "\\n");
		for(i = 0; i < 38; i++)
		{
			r = p[m]; if(m > 5) { r = 0 - p[m]; if(i % 4 < 2) r = p[m]; }
			setCvar(n, 1073741824 + " 127 " + r); bot setPlayerAngles((0, y, 0)); logPrint("LG;" + m + ";" + getTime() + ";" + r + ";" + bot.origin + "\\n"); wait 0.05;
		}
	}
}
`;fs.writeFileSync(f,s,'latin1');
