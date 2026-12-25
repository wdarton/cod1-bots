const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'latin1');for(let[a,b]of L){if(s.split(a).length!==2)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replace(a,()=>b)}fs.writeFileSync(f,s,'latin1')}
ed('mod/maps/MP/gametypes/_codbots_nav.gsc',[
["		else if(!tight) { aim = self routeAhead(t, ahead); aim = (aim[0], aim[1], 0); }\n",`		else if(!tight)
		{
			aim = self routeAhead(t, ahead); aim = (aim[0], aim[1], 0);
			// The route doubles back and the way ahead is right here: go on with it instead of circling round the turning point.
			if(distance(aim, o) < 45 && self.nav_i + 1 < self.nav_path.size && dz < 28 && dz > -28 && !isDefined(level.nav_f[self.nav_path[self.nav_i] + "_" + self.nav_path[self.nav_i + 1]])) { self.nav_prev = t; self.nav_i++; self.nav_hop = 0; self.nav_turns = 0; }
		}
`]]);
