const fs=require('fs'),p='mod/maps/MP/gametypes/_codbots_bel.gsc';let s=fs.readFileSync(p,'latin1');
const r=(a,b)=>{if(s.split(a).length!==2)throw a;s=s.replace(a,()=>b)};
r("			p[i] unstick(now);\n","			p[i] unstick(now); if(p[i].sessionstate == \"playing\") p[i].bel_out = now;\n");
r("	if(self.sessionstate == \"playing\") self.bel_out = getTime(); last = self.pers[\"LastAxisWeapon\"];","	last = self.pers[\"LastAxisWeapon\"];");
r("near = 500; far = 2000; if(flee) { near = 200; far = 1300; }","near = 250; far = 1600; if(flee) { near = 200; far = 1300; }");
r("s = randomInt(350) - walls * 30; if(flee) s = s + d * 0.4;","s = randomInt(350) - walls * 30 + d * 0.15; if(flee) s = s + d * 0.25;");
fs.writeFileSync(p,s,'latin1');
