const fs=require('fs');const f='mod/maps/MP/gametypes/_codbots_nav.gsc';let s=fs.readFileSync(f,'latin1');
const rep=(a,b)=>{if(s.split(a).length!==2)throw f+' not once: '+a.slice(0,90);s=s.replace(a,()=>b)};
const a=s.indexOf('	// Feet: stay on the checked line'),b=s.indexOf('	// Eyes: on the route well ahead');
s=s.slice(0,a)+`	// Feet: with room around, head for a point on the route well ahead and let the view do the steering, which rounds the
	// corners off. In tight places stay on the checked line between waypoints, heading for a point on it just ahead.
	aim = (t[0], t[1], 0); p = (self.nav_prev[0], self.nav_prev[1], 0); o = (self.origin[0], self.origin[1], 0); len = distance(p, aim); final = (self.nav_i >= self.nav_path.size); hop = (flags & 1);
	tight = (r < 20 || flags > 0 || final || (self.nav_i > 0 && level.nav_r[self.nav_path[self.nav_i - 1]] < 20)); off = 0; slide = 0;
	if(len > 30 && self.nav_i > 0)
	{
		u = vectorNormalize(aim - p); n = (0 - u[1], u[0], 0); along = vectorDot(o - p, u); lat = vectorDot(o - p, n);
		if(flags == 0 && !final) slide = self passBy(p, u, n, along, lat, len, now);
		off = lat - slide; if(off < 0) off = 0 - off;
		if(!tight) ahead = r * 3; else { ahead = 42 - off * 5; if(ahead < 6) ahead = 6; } // a chord this long stays inside the free space at the corner
		along = along + ahead; room = level.nav_r[self.nav_path[self.nav_i - 1]]; if(along < room && distance(o, p) <= room + 4) along = room; if(along < 0) along = 0;
		if(along < len) aim = p + maps\\mp\\_utility::vectorScale(u, along);
		else if(!tight) { aim = self routeAhead(t, ahead); aim = (aim[0], aim[1], 0); }
		aim = aim + maps\\mp\\_utility::vectorScale(n, slide);
	}
	self.nav_slide = slide;
	a = vectorToAngles(aim - o); want = a[1];
`+s.slice(b);
rep(`			v = self routeAhead(t, 120);`,`			if(!tight) self.nav_face = a[1];
			v = self routeAhead(t, 120);`);
rep(`lead = 25; if(hop) lead = 0; if(!aside)`,`lead = 15; if(hop || !tight) lead = 0; if(!aside)`);
rep(`bits = self holdKeys(rel);`,`{ start = 50; if(tight) start = 24; if(self.nav_slideto != 0 && off > 8) start = 12; bits = self holdKeys(rel, start); }`);
const c=s.indexOf('// Forward, or forward and a sidestep'),d=s.indexOf('// The keys only know eight directions.');
s=s.slice(0,c)+`// Forward, with a sidestep once the feet have to go this far off the view, and until that is about halved.
holdKeys(rel, start)
{
	if(!isDefined(self.nav_key)) self.nav_key = 0; if(self.nav_key < 0) rel = 0 - rel; // measured towards the side we step to
	if(self.nav_key != 0) { if(rel < start * 0.55) self.nav_key = 0; }
	else if(rel > start) self.nav_key = 45; else if(rel < 0 - start) self.nav_key = -45;
	return walkBits(self.nav_key);
}
`+s.slice(d);
rep(`self.nav_face = undefined; self.nav_slide = 0;
	self.nav_mark`,`self.nav_face = undefined; self.nav_slide = 0; self.nav_slideto = 0; self.nav_slidecheck = 0;
	self.nav_mark`);
rep(`self.nav_face = undefined; self.nav_slide = 0; self.nav_i = 0;`,`self.nav_face = undefined; self.nav_slide = 0; self.nav_slideto = 0; self.nav_slidecheck = 0; self.nav_i = 0;`);
rep(`if(!isDefined(self.nav_slide)) self.nav_slide = 0; if(!isDefined(self.nav_slidecheck)) { self.nav_slidecheck = 0; self.nav_slideto = 0; }
	`,``);
fs.writeFileSync(f,s,'latin1');
