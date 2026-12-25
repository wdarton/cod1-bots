const fs=require('fs');const f='mod/maps/MP/gametypes/_codbots_nav.gsc';let s=fs.readFileSync(f,'latin1');
const rep=(a,b)=>{if(s.split(a).length!==2)throw f+' not once: '+a.slice(0,90);s=s.replace(a,()=>b)};
rep(`		if(along < len) aim = p + maps\\mp\\_utility::vectorScale(u, along); aim = aim`,`		if(along < len) aim = p + maps\\mp\\_utility::vectorScale(u, along);
		else if(r >= 20 && flags == 0 && self.nav_i + 1 < self.nav_path.size && !isDefined(level.nav_f[self.nav_path[self.nav_i] + "_" + self.nav_path[self.nav_i + 1]])) // into the corner already
		{
			b = level.nav_o[self.nav_path[self.nav_i + 1]]; b = (b[0], b[1], 0); over = within(along - len, r); s = distance(aim, b); if(s > 1) aim = aim + maps\\mp\\_utility::vectorScale(b - aim, within(over / s, 1));
		}
		aim = aim`);
rep(`self routeAhead(t, 150)`,`self routeAhead(t, 120)`);
fs.writeFileSync(f,s,'latin1');
