const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'latin1');const crlf=s.includes('\r\n');for(let[a,b]of L){if(crlf){a=a.replace(/\n/g,'\r\n');b=b.replace(/\n/g,'\r\n')}if(s.split(a).length!==2)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replace(a,()=>b)}fs.writeFileSync(f,s,'latin1')}
const f='mod/maps/MP/gametypes/_codbots_nav.gsc';let s=fs.readFileSync(f,'latin1').replace(/\r\n/g,'\n');const cut=(a,b,n)=>{const i=s.indexOf(a),j=s.indexOf(b,i);if(i<0||j<0||s.indexOf(a,i+1)>=0)throw Error('cut '+a.slice(0,60));s=s.slice(0,i)+n+s.slice(j)};
// the end of navStep: how fast to go and in which direction
cut("	most = 110; if(hop) most = 35; // line up before a jump\n","// Does the floor end this far ahead",
`	rel = wrap(want - self.angles[1]); vel = o - self.nav_was; moving = distance(o, self.nav_was) * 20; self.nav_was = o;
	if(moving > 60 && !hop && flags < 4 && (r < 30 || self.nav_i == 0 || level.nav_r[self.nav_path[self.nav_i - 1]] < 30) && self edgeAhead(vectorNormalize(vel), 4 + moving * 0.14, t, o)) self.nav_brake = now + 150;
	if(moving < 70 * self.nav_pace) // pushing against something
	{
		self.nav_snag++; if(self.nav_snag > 2) self.nav_caught = now + 600; // caught on a corner: take the line exactly
		if(self.nav_snag == 3 && t[2] > self.origin[2] + 8 && now > self.nav_jump + 700 && self isOnGround() && !isDefined(self playerAhead(t))) self.nav_jump = now; // a step too high to walk up: hop, as anyone would
	}
	else self.nav_snag = 0;
	// How fast: flat out, but slower where a person would be, and never from full speed to nothing.
	pace = self easing(t, d);
	if(free && !aside && !isDefined(self.nav_look) && (rel > 110 || rel < -110)) { if(pace > 0.35) pace = 0.35; self.nav_turns++; if(self.nav_turns < 14) { self.nav_marktime = now; self.nav_mark = self.origin; } } // turn round first, then run; turning again and again is being stuck
	else if(now < self.nav_brake && moving > 45) // running at an edge: slow down in time, and push back if the way turns off here
	{
		v = vectorNormalize(aim - o); if(vectorDot(v, vectorNormalize(vel)) < 0.7) { l = vectorToAngles(maps\\mp\\_utility::vectorScale(v, 100) - maps\\mp\\_utility::vectorScale(vel, 20)); rel = wrap(l[1] - self.angles[1]); }
		else if(pace > 0.3) pace = 0.3;
	}
	else if(tight && d < 34 && moving > 135 && pace > 0.5 && self.nav_i + 1 < self.nav_path.size && r < 20 && flags == 0 && self turnsAfter(t, o)) pace = 0.5; // a corner into a jump or a low gap
	if(isDefined(self.nav_behind) && now < self.nav_behind && pace > 0.6) pace = 0.6; // on someone's heels
	self.nav_pace = pace; bits = 0;
	if((flags & 2) || (isDefined(self.nav_duck) && now < self.nav_duck)) bits = bits + 32768;
	if(now - self.nav_jump < 150) bits = bits + 1048576;
	else if(hop || now < self.nav_hop) { if((now % 600) < 300) bits = bits + 1048576; } // jump has to be released between hops
	self walk(bits, rel, pace);
}
// Walk this many degrees to the left of the view, at this share of full speed.
walk(bits, rel, pace)
{
	v = anglesToForward((0, rel, 0)); f = v[0]; r = 0 - v[1]; a = f; if(a < 0) a = 0 - a; b = r; if(b < 0) b = 0 - b; if(b > a) a = b;
	self.cb_go = " " + (int)(f * 127 * pace / a) + " " + (int)(r * 127 * pace / a); self press(bits); self.cb_go = undefined;
}
// Full speed until the end of the route is near, then slower with every step, so as to come to rest on it.
easing(t, d)
{
	far = d; q = t; n = self.nav_path.size;
	for(i = self.nav_i + 1; i <= n && far < 40; i++)
	{
		if(i < n) b = level.nav_o[self.nav_path[i]]; else if(isDefined(self.nav_final)) b = self.nav_final; else break;
		far = far + distance((q[0], q[1], 0), (b[0], b[1], 0)); q = b;
	}
	if(far >= 40) return 1;
	if(self.nav_i < n && n > 1) { f = level.nav_f[self.nav_path[n - 2] + "_" + self.nav_path[n - 1]]; if(isDefined(f) && f >= 4) far = far - 30; } // it lies at the bottom of a drop: arrive there slowly
	x = far * 0.0275; if(x < 0.22) x = 0.22; return x;
}
`);
cut("// Time to let go so as to come to rest on the last waypoint","turnsAfter(t, o)\n{","");
cut("// Forward, with a sidestep once the feet","// Someone is in the way: pass them","");
cut("// Eight-way movement relative to the view.","wrap(a) {","");
const rep=(a,b)=>{if(s.split(a).length!==2)throw Error(s.split(a).length-1+' '+a);s=s.replace(a,()=>b)};
rep("lead = 8; if(hop || !tight) lead = 0;","lead = 25; if(!tight) lead = 0;");
rep("self.nav_pressed = false;","self.nav_pace = 0;");
rep("Keys and view are worked out apart, the way people do it.","Feet and view are worked out apart.");
fs.writeFileSync(f,s,'latin1');
ed('mod/maps/MP/gametypes/_codbots.gsc',[["	setCvar(\"codbots_in\" + self getEntityNumber(), 1073741824 + bits + w);","	n = 1073741824 + bits + w; if(isDefined(self.cb_go)) n = n + self.cb_go; // which way and how fast, in place of the movement keys\n	setCvar(\"codbots_in\" + self getEntityNumber(), n);"]]);
ed('mod/maps/MP/gametypes/_codbots_match.gsc',[["	if(getCvarInt(\"codbots_native\") < 1)","	if(getCvarInt(\"codbots_native\") > 0 && getCvarInt(\"codbots_native\") < 3) problem(\"bots cannot walk: the CodBots game DLL is older than these scripts\");\n	if(getCvarInt(\"codbots_native\") < 1)"]]);
