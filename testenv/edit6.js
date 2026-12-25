const fs=require('fs');const f='mod/maps/MP/gametypes/_codbots_nav.gsc';let s=fs.readFileSync(f,'latin1');
const rep=(a,b)=>{if(s.split(a).length!==2)throw f+' not once: '+a.slice(0,90);s=s.replace(a,()=>b)};
rep(`	else self.nav_slide = 0;
	a = vectorToAngles(aim - o);`,`	else { self.nav_slide = 0; off = 0; }
	a = vectorToAngles(aim - o);`);
rep(`	else if(!tight && free && !aside && (!isDefined(self.nav_look) || isDefined(self.nav_glance))) bits = self holdKeys(rel);
`,`	else if(free && !aside && !hop && (!tight || (off < 4 && moving > 90)) && (!isDefined(self.nav_look) || isDefined(self.nav_glance))) bits = self holdKeys(rel);
`);
rep(`w = within(wrap(yaw - self.angles[1]) * 0.27, top); most = 2.5 + top * 0.2;`,`w = within(wrap(yaw - self.angles[1]) * 0.36, top); most = 3 + top * 0.27;`);
fs.writeFileSync(f,s,'latin1');
