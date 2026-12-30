const fs=require('fs');function ed(p,list){let s=fs.readFileSync(p,'latin1');for(const[a,b]of list){if(s.split(a).length!==2)throw p+' '+(s.split(a).length-1)+': '+a.slice(0,80);s=s.replace(a,()=>b)}fs.writeFileSync(p,s,'latin1')}
ed('mod/maps/MP/gametypes/_codbots_bel.gsc',[
["distance(self.origin, self.bel_dest) > 70))) self.bel_dest = undefined; // a fight","distance(self.origin, self.bel_dest) > 70))) { self.bel_dest = undefined; self.bel_rest = undefined; } // a fight"],
["	if(isDefined(self.bel_rest) && !(self hunter()) && isDefined(self.bel_wp) &&","	if(isDefined(self.bel_rest) && isDefined(self.bel_dest) && !(self hunter()) && isDefined(self.bel_wp) &&"],
]);
