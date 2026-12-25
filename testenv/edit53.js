const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'latin1');for(let[a,b]of L){if(s.split(a).length!==2)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replace(a,()=>b)}fs.writeFileSync(f,s,'latin1')}
ed('mod/maps/MP/gametypes/_codbots_nav.gsc',[
["\n		// With a clear way ahead, run where the body faces: the path then bends as evenly as the view turns.\n		if(isDefined(seen) && !isDefined(self.nav_glance) && self.nav_far > 60) { x = (self.nav_far - 60) * 0.25; if(x > 25) x = 25; rel = rel - within(rel, x); }",""],
["	a = vectorToAngles(aim - o); want = a[1];\n",`	a = vectorToAngles(aim - o); want = a[1]; sure = 0.27;
	// Nobody changes direction from one step to the next: with a clear way ahead our heading swings round evenly, and the body with it.
	if(isDefined(seen) && self.nav_going > 100 && self.nav_far > 50 && now >= self.nav_brake)
	{
		if(!isDefined(self.nav_head)) { v = o - self.nav_was; l = vectorToAngles((v[0], v[1], 0)); self.nav_head = l[1]; self.nav_swing = 0; }
		x = within(wrap(want - self.nav_head) * 0.45, 24); x = self.nav_swing + within(x - self.nav_swing, 7); self.nav_swing = x; self.nav_head = self.nav_head + x; want = self.nav_head; a = (a[0], want, 0); sure = 0.5;
	}
	else self.nav_head = undefined;
`],
["		self look(face, pitch, 22);","		self look(face, pitch, 22, sure);"],
["look(yaw, pitch, top)\n{","look(yaw, pitch, top, sure)\n{\n	if(!isDefined(sure)) sure = 0.27;"],
["w = within(wrap(yaw - self.angles[1]) * 0.27, top);","w = within(wrap(yaw - self.angles[1]) * sure, top);"],
["lead = 25; if(!tight) lead = 0;","lead = 12; if(!tight) lead = 0;"],
["moving = distance(o, self.nav_was) * 20; self.nav_was = o;\n","moving = distance(o, self.nav_was) * 20; self.nav_was = o; self.nav_going = moving;\n"],
["self.nav_hoveri = -1; self.nav_hoverat = 0;","self.nav_hoveri = -1; self.nav_hoverat = 0; self.nav_head = undefined; self.nav_going = 0;"]]);
