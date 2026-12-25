const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'latin1');for(let[a,b]of L){if(s.split(a).length!==2)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replace(a,()=>b)}fs.writeFileSync(f,s,'latin1')}
ed('mod/maps/MP/gametypes/_codbots_nav.gsc',[
["	if(flags >= 4 && dz > 28 && len > 1) aim = aim",`	// Better than following the line from point to point: run at the farthest spot on the route we could walk to straight from here.
	seen = undefined; if(flags == 0 && !final && now >= self.nav_caught && now >= self.nav_shoveuntil && dz < 60 && dz > -60) seen = self sightAhead(t, d);
	if(isDefined(seen)) { aim = (seen[0], seen[1], 0) + maps\\mp\\_utility::vectorScale(n2(p, aim, seen, o), slide); tight = false; }
	if(flags >= 4 && dz > 28 && len > 1) aim = aim`],
["// Does the floor end this far ahead in the direction","__SIGHT__// Does the floor end this far ahead in the direction"],
["self.nav_hoveri = -1; self.nav_hoverat = 0;","self.nav_hoveri = -1; self.nav_hoverat = 0; self.nav_far = 40;"]]);
const SIGHT=`// The farthest spot on the route that can be walked to in a straight line. It moves on smoothly with us, so the way we
// head changes gradually and corners round themselves off. Undefined where there is no room for anything but the exact line.
sightAhead(t, d)
{
	far = self.nav_far + 30; if(far > 240) far = 240;
	q = self alongRoute(t, d, far); if(self walkable(q)) { self.nav_far = far; self overtake(t); return q; }
	far = self.nav_far - 14; if(far >= 30) { q = self alongRoute(t, d, far); if(self walkable(q)) { self.nav_far = far; self overtake(t); return q; } }
	far = self.nav_far * 0.5; if(far >= 30) { q = self alongRoute(t, d, far); if(self walkable(q)) { self.nav_far = far; self overtake(t); return q; } }
	self.nav_far = 40; return undefined;
}
// The point this far along the route from here. Stops short of jumps, drops and low gaps. nav_seg: the waypoint it lies before.
alongRoute(t, d, far)
{
	self.nav_seg = self.nav_i; if(far <= d) return self.origin + maps\\mp\\_utility::vectorScale(t - self.origin, far / d);
	far = far - d; q = t; n = self.nav_path.size;
	for(i = self.nav_i + 1; i <= n; i++)
	{
		if(i == n) { if(!isDefined(self.nav_final)) break; b = self.nav_final; }
		else { b = level.nav_o[self.nav_path[i]]; if(isDefined(level.nav_f[self.nav_path[i - 1] + "_" + self.nav_path[i]])) break; }
		self.nav_seg = i; s = distance(q, b); if(s > far) return q + maps\\mp\\_utility::vectorScale(b - q, far / s);
		far = far - s; q = b;
	}
	return q;
}
// Waypoints we are cutting past count as reached once we are level with them.
overtake(t)
{
	if(self.nav_seg <= self.nav_i || self.nav_i + 1 >= self.nav_path.size) return;
	b = level.nav_o[self.nav_path[self.nav_i + 1]]; v = self.origin - t; u = t - self.nav_prev; w = b - t;
	if(vectorDot((v[0], v[1], 0), (w[0], w[1], 0)) > 0 || (self.nav_i > 0 && vectorDot((v[0], v[1], 0), (u[0], u[1], 0)) > 0)) { self.nav_prev = t; self.nav_i++; self.nav_hop = 0; self.nav_turns = 0; }
}
// Room for a body all the way from here, and floor under it without steps or holes?
walkable(q)
{
	a = self.origin; v = (q[0] - a[0], q[1] - a[1], 0); len = distance((0,0,0), v); if(len < 12) return true; u = vectorNormalize(v); s = (u[1] * 17, 0 - u[0] * 17, 0);
	t = bulletTrace(a + (0,0,48), q + (0,0,48), false, undefined); if(t["fraction"] < 1) return false;
	t = bulletTrace(a + s + (0,0,22), q + s + (0,0,22), false, undefined); if(t["fraction"] < 1) return false;
	t = bulletTrace(a - s + (0,0,22), q - s + (0,0,22), false, undefined); if(t["fraction"] < 1) return false;
	was = a[2];
	for(x = 28; x < len; x = x + 28)
	{
		m = a + maps\\mp\\_utility::vectorScale(q - a, x / len);
		t = bulletTrace(m + (0,0,30), m + (0,0,-34), false, undefined); if(t["fraction"] == 1) return false; z = t["position"][2]; if(z - was > 20 || was - z > 24) return false; was = z;
		t = bulletTrace(m + s + (0,0,30), m + s + (0,0,-34), false, undefined); if(t["fraction"] == 1) return false;
		t = bulletTrace(m - s + (0,0,30), m - s + (0,0,-34), false, undefined); if(t["fraction"] == 1) return false;
	}
	return (q[2] - was < 24 && was - q[2] < 28);
}
`;
let f='mod/maps/MP/gametypes/_codbots_nav.gsc',s=fs.readFileSync(f,'latin1').replace('__SIGHT__',()=>SIGHT);
// sideways offset for passing someone: square to the way we are heading
s=s.replace("aim = (seen[0], seen[1], 0) + maps\\mp\\_utility::vectorScale(n2(p, aim, seen, o), slide); tight = false; }","v = vectorNormalize((seen[0], seen[1], 0) - o); aim = (seen[0], seen[1], 0) + maps\\mp\\_utility::vectorScale((0 - v[1], v[0], 0), slide); tight = false; }");
fs.writeFileSync(f,s,'latin1');
