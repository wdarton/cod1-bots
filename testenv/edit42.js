const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'latin1');for(let[a,b]of L){if(s.split(a).length!==2)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replace(a,()=>b)}fs.writeFileSync(f,s,'latin1')}
ed('mod/maps/MP/gametypes/_codbots_nav.gsc',[
["		if(last && d < 42 && d >= r && self.nav_snag > 1) {","		beat = false; if(last && d < 42 && d >= r && self.nav_snag > 1) {"],
["{ d = 0; self.nav_i = self.nav_path.size; } }","{ d = 0; beat = true; } }"],
["		if(!(d < r || passed) || dz > above || dz < under) break;\n","		if(!(d < r || passed) || dz > above || dz < under) break;\n		if(beat) self.nav_i = self.nav_path.size;\n"],
["self.origin[2] - t[2] > 28) return 0.6; far = far - 30; }","self.origin[2] - t[2] > 28) return 0.35; far = far - 30; }"]]);
