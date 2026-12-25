const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'latin1');const crlf=s.includes('\r\n');for(let[a,b]of L){if(crlf){a=a.replace(/\n/g,'\r\n');b=b.replace(/\n/g,'\r\n')}if(s.split(a).length!==2)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replace(a,()=>b)}fs.writeFileSync(f,s,'latin1')}
ed('mod/maps/MP/gametypes/_codbots_nav.gsc',[
["{ hop = false; bits = 0; self.nav_marktime = now; self.nav_mark = self.origin; } // turn round first, then run","{ hop = false; bits = 0; self.nav_turns++; if(self.nav_turns < 14) { self.nav_marktime = now; self.nav_mark = self.origin; } } // turn round first, then run; turning again and again is being stuck"],
["		self.nav_i++; self.nav_hop = 0;\n","		self.nav_i++; self.nav_hop = 0; self.nav_turns = 0;\n"],
["if(closer) { self.nav_best = d; self.nav_pacing = 0; }","if(closer) { self.nav_best = d; self.nav_pacing = 0; self.nav_turns = 0; }"],
["self.nav_brake = 0; self.nav_jump = 0;","self.nav_brake = 0; self.nav_jump = 0; self.nav_turns = 0; self.nav_pacing = 0;"],
["if(z > 34 || z < -60) return false;","if(z > 26 || z < -60) return false; // more than a step below it is not on it"],
["	if(self.origin[2] < ground - 36 && self isOnGround()","	lost = 28; if(self.nav_i < self.nav_path.size && self.nav_i > 0 && isDefined(level.nav_f[self.nav_path[self.nav_i - 1] + \"_\" + self.nav_path[self.nav_i]])) lost = 36;\n	if(self.origin[2] < ground - lost && self isOnGround()"]]);
