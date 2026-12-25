const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'latin1');for(let[a,b]of L){if(s.split(a).length!==2)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replace(a,()=>b)}fs.writeFileSync(f,s,'latin1')}
ed('mod/maps/MP/gametypes/_codbots_nav.gsc',[
["		if(!(d < r || passed) || dz > above || dz < under) break;\n",`		// Right at it, but too low or too high to count: a little off will do after a moment. More than that is the wrong floor, so find another way.
		if(d < r + 4 && (dz > above || dz < under))
		{
			if(self.nav_hoveri != self.nav_i) { self.nav_hoveri = self.nav_i; self.nav_hoverat = getTime(); }
			else if(getTime() - self.nav_hoverat > 350)
			{
				if(dz < 45 && dz > -34) { above = 45; under = -34; }
				else if(getTime() - self.nav_hoverat > 700)
				{
					if(self.nav_i > 0 && self.nav_i < self.nav_path.size) self.nav_block[self.nav_path[self.nav_i - 1] + "_" + self.nav_path[self.nav_i]] = getTime() + 30000; else if(self.nav_i == 0) self.nav_badstart[self.nav_path[0]] = getTime() + 20000;
					if(getCvarInt("codbots_navlog") > 0) logPrint("NAV;hover;" + self getEntityNumber() + ";" + self.nav_i + ";" + self.origin + ";" + t + "\\n");
					self.nav_hoveri = -1; self.nav_from = undefined; self press(0); self thread plan(); return;
				}
			}
		}
		else if(self.nav_hoveri == self.nav_i) self.nav_hoveri = -1;
		// Someone is standing where we are going: next to them will do.
		if(last && d < 48 && d >= r) { q = self playerAhead(t); if(isDefined(q) && isDefined(q.cb_speed) && q.cb_speed < 40 && distance(q.origin, t) < 40) { d = 0; self.nav_i = self.nav_path.size; } }
		if(!(d < r || passed) || dz > above || dz < under) break;
`],
["		if(flags == 0 && !final) slide = self passBy(","		if(flags == 0 && !final && !(last && d < 60)) slide = self passBy("],
["	self.nav_slide = slide;\n	a = vectorToAngles(aim - o);","	if(flags >= 4 && dz > 28 && len > 1) aim = aim + maps\\mp\\_utility::vectorScale(vectorNormalize(aim - p), 30); // over the edge, not just up to it\n	self.nav_slide = slide;\n	a = vectorToAngles(aim - o);"],
["if(self.nav_turns < 14) {","if(self.nav_turns < 8) {"],
["self.nav_turns = 0; self.nav_pacing = 0;","self.nav_turns = 0; self.nav_pacing = 0; self.nav_hoveri = -1; self.nav_hoverat = 0;"]]);
