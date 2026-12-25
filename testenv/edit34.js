const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'latin1');for(let[a,b]of L){if(s.split(a).length!==2)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replace(a,()=>b)}fs.writeFileSync(f,s,'latin1')}
ed('mod/maps/MP/gametypes/_codbots_nav.gsc',[
["		self.nav_snag++; if(self.nav_snag > 2) self.nav_caught = now + 600; // caught on a corner: take the line exactly\n",`		self.nav_snag++; if(self.nav_snag > 2) self.nav_caught = now + 600; // caught on a corner: take the line exactly
		if(self.nav_snag % 6 == 2 && now > self.nav_shoveuntil) // and push past it at an angle, towards the line first, then to the other side
		{
			if(self.nav_snag > 6) self.nav_shove = 0 - self.nav_shove; else { self.nav_shove = 45; if(lat > 0) self.nav_shove = -45; }
			self.nav_shoveuntil = now + 250;
		}
`],
["	if(isDefined(self.nav_behind) && now < self.nav_behind && pace > 0.6)","	if(now < self.nav_shoveuntil && !aside && !hop) rel = wrap(rel + self.nav_shove);\n	if(isDefined(self.nav_behind) && now < self.nav_behind && pace > 0.6)"],
["off = 0; slide = 0;\n","off = 0; slide = 0; lat = 0;\n"],
["self.nav_pace = 0;","self.nav_pace = 0; self.nav_shoveuntil = 0;"]]);
