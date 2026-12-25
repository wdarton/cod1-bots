const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'latin1');for(let[a,b]of L){if(s.split(a).length!==2)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replace(a,()=>b)}fs.writeFileSync(f,s,'latin1')}
ed('mod/maps/MP/gametypes/_codbots_nav.gsc',[
["		if(along < len) aim = p + maps\\mp\\_utility::vectorScale(u, along);\n		else if(!tight)\n",`		if(along < len) aim = p + maps\\mp\\_utility::vectorScale(u, along);
		else if(tight)
		{
			// Start into the corner a little before it, as far as the room there allows, instead of turning on the spot.
			over = along - len; if(over > r * 1.7 - 6) over = r * 1.7 - 6;
			if(flags == 0 && !final && !last && over > 0 && now >= self.nav_caught && dz < 28 && dz > -14 && !isDefined(level.nav_f[self.nav_path[self.nav_i] + "_" + self.nav_path[self.nav_i + 1]])) { b = level.nav_o[self.nav_path[self.nav_i + 1]]; b = (b[0], b[1], 0); q = distance(aim, b); if(over > q) over = q; if(q > 1) aim = aim + maps\\mp\\_utility::vectorScale(b - aim, over / q); }
		}
		else
`],
["&& (!isDefined(self.nav_look) || isDefined(self.nav_glance))) rel = within(rel, 45);","&& (!isDefined(self.nav_look) || isDefined(self.nav_glance)))\n	{\n		rel = within(rel, 45); if(!tight && !isDefined(self.nav_glance)) rel = rel - within(rel, 15); // with room around, run where the body faces: the path then bends as evenly as the view turns\n	}"]]);
