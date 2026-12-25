const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'latin1');for(let[a,b]of L){if(s.split(a).length!==2)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replace(a,()=>b)}fs.writeFileSync(f,s,'latin1')}
ed('mod/maps/MP/gametypes/_codbots_nav.gsc',[
["	a = vectorToAngles(aim - o); want = a[1];\n",`	a = vectorToAngles(aim - o); want = a[1];
	// Nobody changes direction from one step to the next: the way we are heading swings round, quicker where there is little room.
	if(!isDefined(self.nav_head) || hop || final || flags > 0 || now < self.nav_caught || now < self.nav_brake || now < self.nav_shoveuntil || self.nav_going < 60) { self.nav_head = want; self.nav_swing = 0; }
	else
	{
		x = wrap(want - self.nav_head) * 0.6; most = 9; if(tight) most = 13; x = self.nav_swing + within(x - self.nav_swing, most); self.nav_swing = x;
		self.nav_head = self.nav_head + x; want = self.nav_head;
	}
`],
["moving = distance(o, self.nav_was) * 20; self.nav_was = o;\n","moving = distance(o, self.nav_was) * 20; self.nav_was = o; self.nav_going = moving;\n"],
["self.nav_hoveri = -1; self.nav_hoverat = 0;","self.nav_hoveri = -1; self.nav_hoverat = 0; self.nav_head = undefined; self.nav_going = 0;"]]);
