const fs=require('fs');function ed(p,list){let s=fs.readFileSync(p,'latin1');for(const[a,b]of list){if(s.split(a).length!==2)throw p+': '+a.slice(0,80);s=s.replace(a,()=>b)}fs.writeFileSync(p,s,'latin1')}
const d='mod/maps/MP/gametypes/';
ed(d+'_codbots_bel.gsc',[
["near = 250; far = 1600;","near = 150; far = 1600;"],
["walls * 30 + d * 0.15; if(flee) s = s + d * 0.25;","walls * 30 + d * 0.35;"],
["(int)((9000 + randomInt(14000)) * (1.4 - g * 0.008))","(int)((14000 + randomInt(16000)) * (1.4 - g * 0.008))"],
["t = now + 1500 + randomInt(3500);","t = now + 4000 + randomInt(7000);"],
["	self.nav_crouch = (randomInt(100) < 30); if(self.bel_low)","	self.bel_back = undefined; if(isDefined(self.nav_path)) for(i = self.nav_path.size - 4; i < self.nav_path.size - 1 && !isDefined(self.bel_back); i++) if(i >= 0) { o = level.nav_o[self.nav_path[i]] + (0,0,45); q = bulletTrace(self maps\\mp\\gametypes\\_codbots_fight::eye(), o, false, self); if(q[\"fraction\"] == 1) self.bel_back = o; } // whoever comes after us comes the same way\n	self.nav_crouch = (randomInt(100) < 30); if(self.bel_low)"],
["else { t = self threats(now); if(t.size > 0 && randomInt(100) < 45) at = t[randomInt(t.size)] + (0,0,45); }","else { t = self threats(now); if(t.size > 0 && randomInt(100) < 45) at = t[randomInt(t.size)] + (0,0,45); else if(randomInt(100) < 55) at = self.bel_back; }"],
]);
