const fs=require('fs');const D='mod/maps/MP/gametypes/';let f,s;const open=n=>{f=D+n;s=fs.readFileSync(f,'latin1');s=s.replace(/\r\n/g,'\n')},save=()=>fs.writeFileSync(f,s,'latin1');
const rep=(a,b)=>{if(s.split(a).length!==2)throw f+' not once ('+(s.split(a).length-1)+'): '+a.slice(0,90);s=s.replace(a,()=>b)};
open('_codbots_nav.gsc');
// steering
const from=s.indexOf('	// turn at a human rate and walk along the route'),to=s.indexOf('// Eight-way movement relative to the view.');if(from<0||to<0)throw 'steering';
s=s.slice(0,from)+`	// ---- steering ----  Keys and view are worked out apart, the way people do it.
	// Feet: stay on the checked line between waypoints by heading for a point on it a little ahead of us. Corners are
	// cut inside the free space round a waypoint, never outside it.
	aim = (t[0], t[1], 0); p = (self.nav_prev[0], self.nav_prev[1], 0); o = (self.origin[0], self.origin[1], 0); len = distance(p, aim); final = (self.nav_i >= self.nav_path.size);
	if(len > 30 && self.nav_i > 0)
	{
		u = vectorNormalize(aim - p); n = (0 - u[1], u[0], 0); along = vectorDot(o - p, u); lat = vectorDot(o - p, n);
		slide = 0; if(flags == 0 && !final) slide = self passBy(p, u, n, along, lat, len, now); self.nav_slide = slide;
		off = lat - slide; if(off < 0) off = 0 - off;
		ahead = 56 - off * 2; if(ahead < 6) ahead = 6; along = along + ahead;
		room = level.nav_r[self.nav_path[self.nav_i - 1]]; if(along < room && distance(o, p) <= room + 4) along = room; if(along < 0) along = 0;
		if(along < len) aim = p + maps\\mp\\_utility::vectorScale(u, along); aim = aim + maps\\mp\\_utility::vectorScale(n, slide);
	}
	else self.nav_slide = 0;
	a = vectorToAngles(aim - o); want = a[1];
	// Eyes: on the route well ahead, so the view leads through a corner; or on whatever needs watching.
	aside = (self.nav_side != 0 && now < self.nav_sideuntil); if(aside) want = want + self.nav_side;
	free = !isDefined(self.nav_keepview); // otherwise someone else is aiming
	if(free)
	{
		pitch = 0;
		if(isDefined(self.nav_look)) { l = vectorToAngles(self.nav_look - (self.origin + (0,0,60))); face = l[1]; pitch = wrap(l[0]); if(isDefined(self.nav_glance)) face = a[1] + within(wrap(face - a[1]), 65); }
		else
		{
			v = self routeAhead(t, 150); v = (v[0], v[1], 0); face = self.nav_face; if(!isDefined(face) || distance(v, o) > 40) { l = vectorToAngles(v - o); face = l[1]; }
			if(!aside) face = a[1] + within(wrap(face - a[1]), 40); self.nav_face = face;
		}
		self look(face, pitch, 22);
	}
	rel = wrap(want - self.angles[1]); moving = distance(o, self.nav_was) * 20; self.nav_was = o;
	if(final && d < moving * 0.11) bits = 0; // coast the last step
	else if(free && !aside && !isDefined(self.nav_look) && (rel > 110 || rel < -110)) { bits = 0; self.nav_marktime = now; self.nav_mark = self.origin; } // turn round first, then run
	else if(free && !aside && !isDefined(self.nav_look)) bits = self keysFor(within(rel, 45));
	else bits = self keysFor(rel);
	if(isDefined(self.nav_behind) && now < self.nav_behind) bits = 0; // on someone's heels
	if((flags & 2) || (isDefined(self.nav_duck) && now < self.nav_duck)) bits = bits + 32768;
	if((flags & 1) || now < self.nav_hop) { if((now % 600) < 300) bits = bits + 1048576; } // jump has to be released between hops
	self press(bits);
}
within(v, most) { if(v > most) return most; if(v < 0 - most) return 0 - most; return v; }
// A point on the route this far on from the next waypoint's side of us.
routeAhead(t, far)
{
	far = far - distance((self.origin[0], self.origin[1], 0), (t[0], t[1], 0)); q = t;
	for(i = self.nav_i + 1; far > 0 && i < self.nav_path.size; i++)
	{
		b = level.nav_o[self.nav_path[i]]; s = distance(q, b); if(s > far) return q + maps\\mp\\_utility::vectorScale(b - q, far / s);
		far = far - s; q = b;
	}
	return q;
}
// Turn the view the way a hand on a mouse does: it gathers speed, slows down before the end, and never snaps.
look(yaw, pitch, top)
{
	now = getTime(); if(!isDefined(self.v_time) || now - self.v_time > 120) self.v_spin = 0; self.v_time = now;
	w = within(wrap(yaw - self.angles[1]) * 0.27, top); most = 2.5 + top * 0.2; w = self.v_spin + within(w - self.v_spin, most); self.v_spin = w;
	self.f_pitch = self.f_pitch + within((pitch - self.f_pitch) * 0.3, 7);
	self setPlayerAngles((self.f_pitch, self.angles[1] + w, 0));
}
// The keys only know eight directions. For the ones in between, share the frames out between the two nearest.
keysFor(rel)
{
	if(!isDefined(self.nav_owed)) self.nav_owed = 0;
	if(rel < 8 && rel > -8) { self.nav_owed = 0; return 65536; }
	x = rel + self.nav_owed; k = (int)((x + 360 + 22.5) / 45) * 45 - 360; self.nav_owed = within(x - k, 22);
	return walkBits(wrap(k));
}
// Someone is in the way: pass them on one side, if there is floor there and no wall. Returns how far left of the line to walk.
passBy(p, u, n, along, lat, len, now)
{
	if(!isDefined(self.nav_slide)) self.nav_slide = 0; if(!isDefined(self.nav_slidecheck)) { self.nav_slidecheck = 0; self.nav_slideto = 0; }
	if(now >= self.nav_slidecheck)
	{
		self.nav_slidecheck = now + 150; self.nav_slideto = 0; close = 130; e = undefined; pl = getEntArray("player", "classname");
		for(i = 0; i < pl.size; i++)
		{
			if(pl[i] == self || pl[i].sessionstate != "playing") continue; v = pl[i].origin - self.origin; if(v[2] > 50 || v[2] < -50) continue;
			f = vectorDot(v, u); if(f < 4 || f > close) continue; side = vectorDot(pl[i].origin - p, n); if(side > 42 || side < -42) continue;
			if(isDefined(pl[i].cb_vel) && vectorDot(pl[i].cb_vel, u) > 110) { if(f < 42 && side - lat < 26 && side - lat > -26) self.nav_behind = now + 60; continue; } // going our way
			close = f; e = pl[i]; at = side;
		}
		if(isDefined(e))
		{
			gap = 40; if(isDefined(e.codbot) && comesAt(e, self)) gap = 24; // another bot steps aside as well
			r = at - gap; l = at + gap; if(l + 14 < 0 - r) { x = l; y = r; } else { x = r; y = l; } // on the right, unless the left is much closer
			if(self beside2(p, u, n, along, close, x)) self.nav_slideto = x; else if(self beside2(p, u, n, along, close, y)) self.nav_slideto = y;
		}
	}
	return self.nav_slide + within(self.nav_slideto - self.nav_slide, 7);
}
beside2(p, u, n, along, f, x)
{
	if(x > 52 || x < -52) return false; w = 16; if(x < 0) w = -16;
	c = p + maps\\mp\\_utility::vectorScale(u, along + f) + (0,0,self.origin[2]); b = c + maps\\mp\\_utility::vectorScale(n, x + w); m = c + maps\\mp\\_utility::vectorScale(n, x);
	t = bulletTrace(self.origin + (0,0,24), b + (0,0,24), false, self); if(t["fraction"] < 1) return false;
	t = bulletTrace(m + (0,0,24), m + (0,0,-30), false, self); return (t["fraction"] < 1);
}
`+s.slice(to);
rep(`passed = (d < r * 1.5 + 6 && vectorDot`,`slack = 0; if(isDefined(self.nav_slide)) slack = self.nav_slide; if(slack < 0) slack = 0 - slack; // walking round someone\n		passed = (d < r * 1.5 + 6 + slack && vectorDot`);
rep(`	self.nav_path = route;
	self.nav_mark = self.origin;`,`	self.nav_path = route; self.nav_was = (self.origin[0], self.origin[1], 0); self.nav_face = undefined; self.nav_slide = 0;
	self.nav_mark = self.origin;`);
rep(`self notify("nav_plan"); self.nav_path = route; self.nav_i = 0;`,`self notify("nav_plan"); self.nav_path = route; self.nav_was = (self.origin[0], self.origin[1], 0); self.nav_face = undefined; self.nav_slide = 0; self.nav_i = 0;`);
rep(`d = wrap(yaw - self.angles[1]); if(d > 24) d = 24; if(d < -24) d = -24; self setPlayerAngles((0, self.angles[1] + d, 0));`,`self look(yaw, 0, 20);`);
save();
open('_codbots_fight.gsc');
rep(`if(isDefined(p[i].cb_was)) p[i].cb_speed = distance(p[i].origin, p[i].cb_was) * 5; else p[i].cb_speed = 0;`,`if(isDefined(p[i].cb_was)) { p[i].cb_speed = distance(p[i].origin, p[i].cb_was) * 5; p[i].cb_vel = maps\\mp\\_utility::vectorScale(p[i].origin - p[i].cb_was, 5); } else p[i].cb_speed = 0;`);
rep(`	if(now - self.f_heardtime < 1300)
	{
		if(self.nav_state == "moving") { self.nav_look = self.f_heard + (0,0,50); return false; } // keep going, eyes on the noise
`,`	if(self.nav_state == "moving" && now - self.f_heardtime < 1700) { self.nav_look = self.f_heard + (0,0,50); self.nav_glance = true; return false; } // keep going, eyes towards the noise
	if(now - self.f_heardtime < 1300)
	{
`);
rep(`	self.nav_look = undefined; self.nav_extra = 0;
	return false;
}
turnTo(pos, now)
{`,`	self.nav_look = undefined; self.nav_extra = 0;
	return false;
}
turnTo(pos, now)
{
	self.nav_glance = undefined;`);
rep(`	now = getTime();
	if(!self.f_visible) self rifleOut();`,`	now = getTime(); self.nav_glance = undefined;
	if(!self.f_visible) self rifleOut();`);
rep(`	if(dy > rate) dy = rate; if(dy < 0 - rate) dy = 0 - rate; if(dp > rate)`,`	if(!self.f_visible) { self maps\\mp\\gametypes\\_codbots_nav::look(y, p, rate); return off; } // no hurry: turn smoothly
	if(dy > rate) dy = rate; if(dy < 0 - rate) dy = 0 - rate; self.v_spin = dy; self.v_time = getTime(); if(dp > rate)`);
rep(`			self.nav_look = undefined; t = bulletTrace(self eye(), self.f_last + (0,0,50), false, self); if(t["fraction"] == 1) self.nav_look = self.f_last + (0,0,45);
`,`			if(now >= self.f_glimpse) { self.f_glimpse = now + 400; self.nav_look = undefined; t = bulletTrace(self eye(), self.f_last + (0,0,50), false, self); if(t["fraction"] == 1) self.nav_look = self.f_last + (0,0,45); }
`);
rep(`self.f_look2 = 0; self.f_vel`,`self.f_look2 = 0; self.f_glimpse = 0; self.f_vel`);
save();
open('_codbots.gsc');
rep(`			d = maps\\mp\\gametypes\\_codbots_nav::wrap(self.codbot_yaw - self.angles[1]); if(d > 7) d = 7; if(d < -7) d = -7;
			self setPlayerAngles((0, self.angles[1] + d, 0)); self.f_pitch = 0;`,`			self maps\\mp\\gametypes\\_codbots_nav::look(self.codbot_yaw, 0, 8);`);
save();
