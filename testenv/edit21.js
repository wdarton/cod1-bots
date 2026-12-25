const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'latin1');const crlf=s.includes('\r\n');for(let[a,b]of L){if(crlf){a=a.replace(/\n/g,'\r\n');b=b.replace(/\n/g,'\r\n')}if(s.split(a).length!==2)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replace(a,()=>b)}fs.writeFileSync(f,s,'latin1')}
const W="self.nav_was = (self.origin[0], self.origin[1], 0); self.nav_face = undefined; self.nav_slide = 0; self.nav_slideto = 0; self.nav_slidecheck = 0; self.nav_snag = 0; self.nav_caught = 0; self.nav_brake = 0; self.nav_jump = 0; self.nav_pressed = false;";
const M="self.nav_mark = self.origin; self.nav_marktime = getTime(); self.nav_still = 0; self.nav_wait = 0; self.nav_side = 0; self.nav_sideuntil = 0; self.nav_hop = 0; self.nav_target = undefined;";
ed('mod/maps/MP/gametypes/_codbots_nav.gsc',[
["	self.nav_path = route; "+W+"\n	"+M+"\n	self.nav_state = \"moving\";\n}","	self setOff(route);\n}\n// Everything the walking keeps in mind from step to step, as new.\nsetOff(route)\n{\n	self.nav_path = route; "+W+"\n	"+M+"\n	self.nav_state = \"moving\";\n}"],
["self notify(\"nav_plan\"); self.nav_path = route; "+W+" self.nav_i = 0;","self notify(\"nav_plan\"); self setOff(route); self.nav_i = 0;"],
[" self.nav_from = undefined; self.nav_state = \"moving\";\n	self.nav_rank = rank(p);"," self.nav_from = undefined;\n	self.nav_rank = rank(p);"],
["self.nav_yielduntil = getTime() + 9000; self.nav_still = 0; self.nav_mark = self.origin; self.nav_marktime = getTime(); self.nav_wait = 0; self.nav_side = 0; self.nav_sideuntil = 0; self.nav_target = undefined;","self.nav_yielduntil = getTime() + 9000;"],
["(last && !final && !isDefined(self.nav_final) && d < moving * 0.16)) bits = 0; // coast the last step","(!final && self stopsHere(t, d, moving))) bits = 0; // coast the last step"],
["turnsAfter(t, o)\n{",`// Time to let go so as to come to rest on the last waypoint, earlier if it lies at the bottom of a drop?
stopsHere(t, d, moving)
{
	n = self.nav_path.size - 1; if(isDefined(self.nav_final) || self.nav_i < n - 1) return false;
	if(self.nav_i == n) return (d < moving * 0.16);
	b = level.nav_o[self.nav_path[n]]; far = d + distance((t[0], t[1], 0), (b[0], b[1], 0)); f = level.nav_f[self.nav_path[n - 1] + "_" + self.nav_path[n]]; if(isDefined(f) && f >= 4) far = far - 30;
	return (moving > 80 && far < moving * 0.16);
}
turnsAfter(t, o)
{`]]);
