const fs=require('fs');const f='mod/maps/MP/gametypes/_codbots_nav.gsc';let s=fs.readFileSync(f,'latin1');
const rep=(a,b)=>{if(s.split(a).length!==2)throw f+' not once: '+a.slice(0,90);s=s.replace(a,()=>b)};
rep(`len = distance(p, aim); final = (self.nav_i >= self.nav_path.size);
`,`len = distance(p, aim); final = (self.nav_i >= self.nav_path.size); hop = (flags & 1);
	tight = (r < 20 || flags > 0 || (self.nav_i > 0 && level.nav_r[self.nav_path[self.nav_i - 1]] < 20)); // every hand's breadth counts here
`);
rep(`ahead = 56 - off * 2; if(ahead < 6) ahead = 6;`,`ahead = 56 - off * 2; if(tight) ahead = 42 - off * 5; if(ahead < 6) ahead = 6;`);
rep(`if(!aside) face = a[1] + within(wrap(face - a[1]), 25);`,`lead = 25; if(hop) lead = 0; if(!aside) face = a[1] + within(wrap(face - a[1]), lead);`);
rep(`	rel = wrap(want - self.angles[1]); moving =`,`	most = 110; if(hop) most = 35; // line up before a jump
	rel = wrap(want - self.angles[1]); moving =`);
rep(`&& (rel > 110 || rel < -110)) {`,`&& (rel > most || rel < 0 - most)) { hop = false;`);
rep(`	else if(free && !aside && (!isDefined(self.nav_look) || isDefined(self.nav_glance))) { tight = (r < 20 || (self.nav_i > 0 && level.nav_r[self.nav_path[self.nav_i - 1]] < 20)); bits = self holdKeys(rel, tight); }
`,`	else if(tight && d < 34 && moving > 135 && self.nav_i + 1 < self.nav_path.size && r < 20 && flags == 0 && self turnsAfter(t, o)) bits = 0; // brake for a sharp corner
	else if(!tight && free && !aside && (!isDefined(self.nav_look) || isDefined(self.nav_glance))) bits = self holdKeys(rel);
`);
rep(`	if((flags & 1) || now < self.nav_hop) {`,`	if(hop || now < self.nav_hop) {`);
rep(`holdKeys(rel, tight)
{
	most = 30; if(tight) most = 25; if(!isDefined`,`holdKeys(rel)
{
	most = 30; if(!isDefined`);
rep(`	if(rel < 8 && rel > -8)`,`	if(rel < 5 && rel > -5)`);
rep(`within(v, most) {`,`turnsAfter(t, o)
{
	n = level.nav_o[self.nav_path[self.nav_i + 1]]; n = vectorNormalize((n[0], n[1], 0) - (t[0], t[1], 0));
	return (vectorDot(n, vectorNormalize((t[0], t[1], 0) - o)) < 0.5);
}
within(v, most) {`);
fs.writeFileSync(f,s,'latin1');
