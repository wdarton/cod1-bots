const fs=require('fs');function ed(p,list){let s=fs.readFileSync(p,'latin1');for(const[a,b]of list){if(s.split(a).length!==2)throw p+' '+(s.split(a).length-1)+': '+a.slice(0,90);s=s.replace(a,()=>b)}fs.writeFileSync(p,s,'latin1')}
ed('mod/maps/MP/gametypes/_codbots_team.gsc',[
["n = w.tm_trail.size - 2 - self.tm_slot % 5;","n = w.tm_trail.size - 2 - self.tm_slot % 4;"],
["walks = (speed >= 60 && isDefined(w.tm_trail) && self.tm_step != w.tm_steps);","walks = (speed >= 60 && isDefined(w.tm_trail) && self.tm_step != w.tm_steps); if(walks && k == \"follow\") room = 100;"],
["isDefined(level.nav_o[w]) || distance(level.nav_o[l[n - 1]], level.nav_o[w]) < 90","isDefined(level.nav_o[w]) || distance(level.nav_o[l[n - 1]], level.nav_o[w]) < 90"],
].slice(0,2));
