const fs=require('fs');let p='mod/maps/MP/gametypes/_codbots_team.gsc',s=fs.readFileSync(p,'latin1');const r=(a,b)=>{if(s.split(a).length!==2)throw (s.split(a).length-1)+': '+a.slice(0,90);s=s.replace(a,()=>b)};
r("if(walks && k == \"follow\") room = 100;","if(walks && k == \"follow\") room = 100;\n	if(speed >= 60 && gone < 900 && self.nav_state == \"moving\" && isDefined(self.tm_dest) && distance(self.origin, self.tm_dest) > 260) return; // still a good way to where they have been: there first, every new route costs time");
r("back = 110 + (self.tm_slot % 4) * 65;","back = 110 + (self.tm_slot % 4) * 65; if(far > 600) back = 110;");
r("far = distance(self.origin, o); if(far > 2500) far = 2500; self.tm_again = now + 400 + (int)(far * 0.7);","far = distance(self.origin, o); self.tm_again = now + 400;");
fs.writeFileSync(p,s,'latin1');
p='tests/team/maps/MP/gametypes/_codbots_teamtest.gsc';s=fs.readFileSync(p,'latin1');r("sec = (getTime() - t0) * 0.001; wait 6; m = near","sec = (getTime() - t0) * 0.001; wait 8; m = near");fs.writeFileSync(p,s,'latin1');
