const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'latin1');for(let[a,b]of L){if(s.split(a).length!==2)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replace(a,()=>b)}fs.writeFileSync(f,s,'latin1')}
ed('mod/maps/MP/gametypes/_codbots_nav.gsc',[
["		on = (z > s[2] + 14); if(on","		on = (z > s[2] + 14 && side < 14 && !(self isOnGround())); if(on"],
["		if(on || (isDefined(self.nav_lined) && self.nav_lined == self.nav_i)) { to = o - maps\\mp\\_utility::vectorScale(w, 40); pace = 0.8; }\n",`		if(on) { to = o - maps\\mp\\_utility::vectorScale(w, 40); pace = 0.8; }
		else if(isDefined(self.nav_lined) && self.nav_lined == self.nav_i) // over the edge, and there straight down: the opening may be no wider than we are
		{
			to = o - maps\\mp\\_utility::vectorScale(w, 40); pace = 0.6; if(vectorDot(v, w) < -1) pace = 0;
		}
`]]);
