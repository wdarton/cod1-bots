const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'latin1');for(let[a,b]of L){if(s.split(a).length!==2)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replace(a,()=>b)}fs.writeFileSync(f,s,'latin1')}
ed('mod/maps/MP/gametypes/_codbots_nav.gsc',[
["				else if(getTime() - self.nav_hoverat > 700 + 1500 * (above < 45 && dz > 45 && self.nav_i > 0))\n","				else if(getTime() - self.nav_hoverat > 1000)\n"],
["if(last && d < 38 && d >= r)","if(last && d < 42 && d >= r && self.nav_snag > 1)"]]);
