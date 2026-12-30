const fs=require('fs');function ed(p,list){let s=fs.readFileSync(p,'latin1');for(const[a,b]of list){if(s.split(a).length!==2)throw p+' '+(s.split(a).length-1)+': '+a.slice(0,80);s=s.replace(a,()=>b)}fs.writeFileSync(p,s,'latin1')}
ed('mod/maps/MP/gametypes/_codbots_bel.gsc',[
["hideIn(spots, lows, 12000);","hideIn(spots, lows, 1000000);"],
["self.nav_fear = undefined; if(t.size > 0) self.nav_fear = t[0];","self.nav_fear = undefined; if(t.size > 0 && !isDefined(self.bel_boxed)) self.nav_fear = t[0]; self.bel_boxed = undefined;"],
["		self.bel_open = undefined; self.bel_dest = undefined; self.bel_flee = undefined; if(!isDefined(self.bel_wait))","		self.bel_boxed = true; // next time by any way there is\n		self.bel_open = undefined; self.bel_dest = undefined; self.bel_flee = undefined; if(!isDefined(self.bel_wait))"],
["self.bel_wp = undefined; self.nav_fear = undefined;","self.bel_wp = undefined; self.bel_boxed = undefined; self.nav_fear = undefined;"],
]);
