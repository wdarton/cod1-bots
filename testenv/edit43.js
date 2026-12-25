const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'latin1');for(let[a,b]of L){if(s.split(a).length!==2)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replace(a,()=>b)}fs.writeFileSync(f,s,'latin1')}
ed('mod/maps/MP/gametypes/_codbots_nav.gsc',[
["if(last && d < 42 && d >= r && self.nav_snag > 1)","if(last && d < 38 && d >= r && self.nav_snag > 7)"],
["|| dz > above || dz < under) break;\n		if(beat)","|| dz > above || dz < under || (last && !(self isOnGround()))) break; // the end of the route counts once we stand on it\n		if(beat)"]]);
