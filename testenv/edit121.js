const fs=require('fs');function ed(p,list){let s=fs.readFileSync(p,'latin1');for(const[a,b]of list){if(s.split(a).length!==2)throw p+' '+(s.split(a).length-1)+': '+a.slice(0,80);s=s.replace(a,()=>b)}fs.writeFileSync(p,s,'latin1')}
ed('tests/bel/maps/MP/gametypes/_codbots_beltour.gsc',[
["seenFrom(p, b) { e = p.origin + (0,0,60); return (maps\\mp\\gametypes\\_codbots_sight::clear(e, b.origin + (0,0,30), p) || maps\\mp\\gametypes\\_codbots_sight::clear(e, b.origin + (0,0,55), p)); }","seenFrom(p, b) { return isDefined(p maps\\mp\\gametypes\\_codbots_fight::sees(b)); } // the same check that bots go by, also for somebody who ducks"],
["	n = 0; still = 0; longest = 0;","	if(isDefined(b.cb_perch)) { b setOrigin(level.nav_o[20] + (0,0,4)); wait 1; } // Ship: up in the crow's nest there is nowhere to go\n	n = 0; still = 0; longest = 0;"],
["b.origin + (0,0,38), undefined)) at = w; }","b.origin + (0,0,38), undefined) && isDefined(b maps\\mp\\gametypes\\_codbots_fight::sees(s)) == false) at = w; }"],
]);
let p='tests/bel/maps/MP/gametypes/_codbots_beltour.gsc',s=fs.readFileSync(p,'latin1');s=s.replace(" && isDefined(b maps\\mp\\gametypes\\_codbots_fight::sees(s)) == false","");s=s.replace("if(!isDefined(at)) { b maps","if(isDefined(at)) { s putAt(at); wait 0.1; if(!isDefined(b maps\\mp\\gametypes\\_codbots_fight::sees(s))) { s putAt(level.nav_o[0] + (0,0,-3000)); at = undefined; } } // ducking, it could not see them\n		if(!isDefined(at)) { b maps");s=s.replace("k < 9 && tries < 3","k < 14 && tries < 3");fs.writeFileSync(p,s,'latin1');
ed('mod/maps/MP/gametypes/_codbots_bel.gsc',[
["self.bel_open = undefined; self.bel_dest = self.nav_goal;","self.bel_open = undefined; self.bel_dest = self.nav_goal; self.bel_wp = self.nav_goalwp;"],
["	if(isDefined(self.bel_dest))\n	{\n		if(!isDefined(self.bel_rest)) self settle(now);","	if(isDefined(self.bel_rest) && !(self hunter()) && isDefined(self.bel_wp) && distance(self.origin, self.bel_dest) > 45) { self.bel_rest = undefined; self maps\\mp\\gametypes\\_codbots_nav::moveToPlace(self.bel_dest, self.bel_wp); return true; } // a few steps to the side in a fight: back behind it\n	if(isDefined(self.bel_dest))\n	{\n		if(!isDefined(self.bel_rest)) self settle(now);"],
["self.bel_open = undefined; self.nav_fear = undefined;\n}\ndrop","self.bel_open = undefined; self.bel_wp = undefined; self.nav_fear = undefined;\n}\ndrop"],
]);
