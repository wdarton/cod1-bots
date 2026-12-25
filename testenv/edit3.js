const fs=require('fs');let f='tests/smooth/maps/MP/gametypes/_codbots_smooth.gsc',s=fs.readFileSync(f,'latin1');
const rep=(a,b)=>{if(s.split(a).length!==2)throw f+' not once: '+a.slice(0,90);s=s.replace(a,()=>b)};
rep(`	if(getCvar("smooth_human") == "1") level thread person();
`,`	if(getCvar("smooth_human") == "1") level thread person();
	if(getCvar("smooth_course") == "1") level thread course();
`);
s+=`
// The same routes in every run, nobody shooting: for comparing one version with another.
course()
{
	setCvar("codbots_patrol", "0"); wait 5.5;
	for(k = 0; k < 8; k++) { b = maps\\mp\\gametypes\\_codbots::addBot("Runner" + k, "axis", "kar98k_mp"); if(isDefined(b)) b thread runner(k); wait 0.1; }
}
runner(k)
{
	self endon("disconnect"); while(self.sessionstate != "playing") wait 0.1; for(i = 0; i < 16; i++) self.nav_taste[i] = 1;
	seed = 7 + k * 1000; n = level.nav_o.size; wait 1.5;
	for(;;)
	{
		seed = (seed * 137 + 4159) % 100003; a = seed % n; d = 0; for(i = 0; i < 50 && (d < 900 || d > 2000); i++) { seed = (seed * 137 + 4159) % 100003; b = seed % n; d = distance(level.nav_o[a], level.nav_o[b]); }
		self maps\\mp\\gametypes\\_codbots_nav::stopMoving(); self.nav_from = undefined; self setOrigin(level.nav_o[a] + (0,0,2)); wait 0.3;
		t = getTime(); self maps\\mp\\gametypes\\_codbots_nav::moveToWaypoint(b); wait 0.05; while((self.nav_state == "moving" || self.nav_state == "planning") && getTime() - t < 30000) wait 0.05;
		logPrint("SR;" + k + ";" + a + ">" + b + ";" + self.nav_state + ";" + (getTime() - t) + "\\n"); wait 0.3;
	}
}
`;fs.writeFileSync(f,s,'latin1');
f='tools/smoothtest.js';s=fs.readFileSync(f,'utf8');
rep(`'+set','codbots_count',bots,`,`...(process.env.COURSE?['+set','smooth_course','1','+set','codbots_navlog','1']:['+set','codbots_count',bots]),`);
rep(`HUMAN=1 adds a real game client as the yardstick.`,`HUMAN=1 adds a real game client as the yardstick.
// COURSE=1: fixed routes without fighting, the same in every run. BASE=folder tests another copy of the mod. TAG names the logs.`);
rep(`  return (r==='matched'?'':r+' ')+show(map,b)`,`  const g=fs.readFileSync(f,'latin1'),R=[...g.matchAll(/SR;(\\d+);(\\S+?);(\\w+);(\\d+)/g)];const extra=process.env.COURSE?\`\\n              routes finished \${R.filter(x=>x[3]==='arrived').length}, not \${R.filter(x=>x[3]!=='arrived').length}, snags \${(g.match(/NAV;stuck/g)||[]).length}, slips \${(g.match(/NAV;slip/g)||[]).length}\`:'';
  return (r==='matched'?'':r+' ')+show(map,b)+extra`);
rep(`module.exports={read,`,`module.exports={routes:file=>Object.fromEntries([...fs.readFileSync(file,'latin1').matchAll(/SR;(\\d+);(\\S+?);(\\w+);(\\d+)/g)].map(x=>[x[1]+' '+x[2],x[3]==='arrived'?+x[4]:null])),read,`);
fs.writeFileSync(f,s);
