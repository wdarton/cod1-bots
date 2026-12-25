const fs=require('fs'),f='mod/maps/MP/gametypes/_codbots_nav.gsc';let s=fs.readFileSync(f,'latin1');const nl=s.includes('\r\n')?'\r\n':'\n';
function sub(a,b){a=a.replace(/\n/g,nl);b=b.replace(/\n/g,nl);if(s.split(a).length!==2)throw Error('found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replace(a,()=>b)}
// start on our own side of the one who wants to pass
sub(`if(!isDefined(a)) a = self whereAmI(); if(!isDefined(a)) return false;\n`,`if(!isDefined(a)) a = self whereAmI(); if(!isDefined(a)) return false;
	if(blocks(self.origin, level.nav_o[a], p.origin)) // they stand between us and it: start from another end of a link we are on
		for(l = 0; l < level.nav_n[a]; l++) { m = level.nav_to[a][l]; if(self beside(level.nav_o[a], level.nav_o[m]) && !blocks(self.origin, level.nav_o[m], p.origin)) { a = m; break; } }\n`);
sub(`// Walk to the closest waypoint that is not on their way, wait`,`// Is o in the way of someone walking from a to b?
blocks(a, b, o)
{
	len = distance(a, b); if(len < 1) return false; k = vectorDot(o - a, b - a) / (len * len); if(k < 0) k = 0; if(k > 1) k = 1;
	d = distance(a + maps\\mp\\_utility::vectorScale(b - a, k), o); return (d < 40 && d < distance(a, o) - 3);
}
// Walk to the closest waypoint that is not on their way, wait`);
// nobody may end up "standing aside" for good in the middle of the way
sub(`	{
		self press(0); self.nav_state = "arrived"; self notify("nav_arrived"); return false;
	}`,`	{
		self.nav_yield = undefined; self.nav_rank = undefined; // no use stepping aside from here
		self press(0); self.nav_state = "arrived"; self notify("nav_arrived"); return false;
	}`);
sub(`	if(isDefined(p) && self.nav_still >= 2 && idles(p, self) && p giveWay(self)) { self.nav_still = 1; self.nav_wait = now + 500; return true; } // a teammate doing nothing makes room`,
`	if(isDefined(p) && self.nav_still >= 2 && idles(p, self)) // a teammate doing nothing makes room, but do not go on asking for ever
	{
		if(!isDefined(self.nav_asked) || now - self.nav_asked > 20000) self.nav_asked = now;
		if(now - self.nav_asked < 6000 && p giveWay(self)) { self.nav_still = 1; self.nav_wait = now + 500; return true; }
	}`);
fs.writeFileSync(f,s,'latin1');
