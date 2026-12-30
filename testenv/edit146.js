const fs=require('fs');let p='mod/maps/MP/gametypes/_codbots_team.gsc',s=fs.readFileSync(p,'latin1');const r=(a,b)=>{if(s.split(a).length!==2)throw (s.split(a).length-1)+': '+a.slice(0,90);s=s.replace(a,()=>b)};
const i=s.indexOf('// Where somebody has walked whom bots keep with'),j=s.indexOf('// Of the waypoints a few links round w the one closest to o');
s=s.slice(0,i)+`// Where somebody has walked whom bots keep with, a point every hundred units or so, and the waypoint to go there from. Going after them on
// their own way is surer than looking for a way to a place beside them, which may be behind a hedge.
trails()
{
	p = players();
	for(i = 0; i < p.size; i++)
	{
		if(!isDefined(p[i].tm_trail) || p[i].sessionstate != "playing" || !(p[i] isOnGround())) continue; l = p[i].tm_trail; n = l.size; o = p[i].origin; if(n > 0 && distance(l[n - 1]["o"], o) < 100) continue;
		w = undefined; if(n > 0) w = closest(l[n - 1]["w"], o); if(!isDefined(w) || distance(level.nav_o[w], o) > 200) w = cellNear(o); if(!isDefined(w) || distance(level.nav_o[w], o) > 400) continue;
		if(!(maps\\mp\\gametypes\\_codbots_nav::open(level.nav_o[w], o))) { if(distance(level.nav_o[w], o) > 200) continue; o = level.nav_o[w]; }
		if(n >= 12) { for(k = 1; k < n; k++) l[k - 1] = l[k]; n--; } l[n]["o"] = o; l[n]["w"] = w; p[i].tm_trail = l; p[i].tm_steps++;
	}
}
`+s.slice(j);
r("n = w.tm_trail.size - 2 - self.tm_slot % 4; if(n < 0) n = 0; x = w.tm_trail[n]; if(distance(self.origin, level.nav_o[x]) < 50) { self.tm_dest = self.origin; self.nav_state = \"arrived\"; return true; } self toWaypoint(x); return true;","l = w.tm_trail; back = 110 + (self.tm_slot % 4) * 65; for(n = l.size - 1; n > 0 && distance(l[n][\"o\"], o) < back; n--) x = 0; x = l[n]; if(distance(self.origin, x[\"o\"]) < 60) { self.tm_dest = self.origin; self.nav_state = \"arrived\"; return true; }\n		self.tm_dest = x[\"o\"]; self.tm_covered = false; self maps\\mp\\gametypes\\_codbots_nav::moveToPlace(x[\"o\"], x[\"w\"]); return true;");
fs.writeFileSync(p,s,'latin1');
