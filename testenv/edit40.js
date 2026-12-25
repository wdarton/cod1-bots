const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'latin1');for(let[a,b]of L){if(s.split(a).length!==2)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replace(a,()=>b)}fs.writeFileSync(f,s,'latin1')}
ed('mod/maps/MP/gametypes/_codbots_nav.gsc',[
["	if(self.nav_i < n && n > 1) { f = level.nav_f[self.nav_path[n - 2] + \"_\" + self.nav_path[n - 1]]; if(isDefined(f) && f >= 4) far = far - 30; } // it lies at the bottom of a drop: arrive there slowly\n	if(far < moving * 0.16) return 0; return 0.6;",
`	if(self.nav_i < n && n > 1) // it lies at the bottom of a drop: go over the edge slowly, but do go
	{
		f = level.nav_f[self.nav_path[n - 2] + "_" + self.nav_path[n - 1]];
		if(isDefined(f) && f >= 4) { if(self.nav_i == n - 1 && self.origin[2] - t[2] > 28) return 0.6; far = far - 30; }
	}
	if(moving > 45 && far < moving * 0.16) return 0; return 0.6;`],
["				else if(getTime() - self.nav_hoverat > 700)\n","				else if(getTime() - self.nav_hoverat > 700 + 1500 * (above < 45 && dz > 45 && self.nav_i > 0))\n"],
["if(last && d < 48 && d >= r)","if(last && d < 38 && d >= r)"]]);
