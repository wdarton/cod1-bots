const fs=require('fs');function ed(p,list){let s=fs.readFileSync(p,'latin1');for(const[a,b]of list){if(s.split(a).length!==2)throw p+': '+a.slice(0,80);s=s.replace(a,()=>b)}fs.writeFileSync(p,s,'latin1')}
const d='mod/maps/MP/gametypes/';
ed(d+'_codbots_fight.gsc',[["	if(isDefined(self.f_last) && now - self.f_lasttime < self.k[\"memory\"]) return self hunt(now);","	if(isDefined(self.f_last) && self.f_mode != \"cover\" && self maps\\mp\\gametypes\\_codbots_goal::keepsOn()) { if(now - self.f_lasttime < 1500) { self.nav_look = self.f_last + (0,0,50); self.nav_glance = true; } else self.nav_look = undefined; return false; }\n	if(isDefined(self.f_last) && now - self.f_lasttime < self.k[\"memory\"]) return self hunt(now);"]]);
ed(d+'_codbots_goal.gsc',[["// Behind cover, with nobody in view for this many ms","// On the way somewhere, and not to be held up by someone who was in view for a moment?\nkeepsOn() { return self maps\\mp\\gametypes\\_codbots_bel::keepsOn(); }\n// Behind cover, with nobody in view for this many ms"]]);
ed(d+'_codbots_bel.gsc',[
["hideIn(spots, lows, far * 2);","hideIn(spots, lows, 12000);"],
["// Behind something, hurt, and they are out of view","// Seen somebody on the way to a hiding place: standing still in the open would be the worst thing to do.\nkeepsOn() { return (level.bel_on && !(self hunter()) && isDefined(self.bel_dest) && self.nav_state == \"moving\"); }\n// Behind something, hurt, and they are out of view"],
["	if(!isDefined(self.bel_rest)) return;\n","	if(!isDefined(self.bel_rest))\n	{\n		// somebody is where we were going\n		if(!isDefined(self.bel_dest) || self.nav_state != \"moving\" || now < self.bel_again) return; t = self threats(now);\n		for(i = 0; i < t.size; i++) if(distance(t[i], self.bel_dest) < 500 && distance(self.origin, self.bel_dest) > 200) { self.bel_again = now + 4000; self halt(); return; }\n		return;\n	}\n"],
["self.bel_noflee = 0; self.bel_fought","self.bel_noflee = 0; self.bel_again = 0; self.bel_fought"],
]);
