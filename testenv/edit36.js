const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'latin1');for(let[a,b]of L){if(s.split(a).length!==2)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replace(a,()=>b)}fs.writeFileSync(f,s,'latin1')}
ed('mod/maps/MP/gametypes/_codbots_nav.gsc',[
["	if((flags & 2) || (isDefined(self.nav_duck) && now < self.nav_duck)) bits = bits + 32768;","	if((flags & 2) || (isDefined(self.nav_duck) && now < self.nav_duck) || self lowNear(d, distance(o, p))) bits = bits + 32768;"],
["// Walk this many degrees to the left of the view,",`// Just before or just after a low gap? Standing up with the shoulders still under it can wedge a player fast.
lowNear(d, gone)
{
	i = self.nav_i; n = self.nav_path.size;
	if(d < 22 && i + 1 < n) { f = level.nav_f[self.nav_path[i] + "_" + self.nav_path[i + 1]]; if(isDefined(f) && (f & 2)) return true; }
	if(gone < 28 && i > 1 && i <= n) { f = level.nav_f[self.nav_path[i - 2] + "_" + self.nav_path[i - 1]]; if(isDefined(f) && (f & 2)) return true; }
	return false;
}
// Walk this many degrees to the left of the view,`],
["{ if(!self unstick(t, edge)) return; }","{ self.nav_wedged = (moved < 1); if(!self unstick(t, edge)) return; }"],
["	if(self.nav_still == 2) { self.nav_side = 60;","	if(!isDefined(p) && self.nav_still == 2 && self.nav_wedged && self getStance() == \"stand\") { self.nav_duck = now + 1200; self.nav_hop = 0; return true; } // has not moved at all: crouch out of it\n	if(self.nav_still == 2) { self.nav_side = 60;"]]);
