const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'latin1');for(let[a,b]of L){if(s.split(a).length!==2)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replace(a,()=>b)}fs.writeFileSync(f,s,'latin1')}
ed('tools/nav/build.js',[
["s = spawn point and its first waypoint,'","s = spawn point and its first waypoint'+(shut.length?', x = spawn point nobody gets away from':'')+',"+"'"],
["if(W.length>inside&&exits)calls.push(`b(${inside});`);","shut.forEach(s=>calls.push(`x((${s.x},${s.y},${s.z}));`));if(W.length>inside&&exits)calls.push(`b(${inside});`);"],
["...(exits?['b(n) { level.nav_inside = n; }']:[]),","...(exits?['b(n) { level.nav_inside = n; }']:[]),...(shut.length?[`x(o) { ${NAV}addPerch(o); }`]:[]),"]]);
ed('mod/maps/MP/gametypes/_codbots_nav.gsc',[
["level.nav_spawn = []; ","level.nav_spawn = []; level.nav_perch = []; "],
["addDip(a, b, z) {","addPerch(o) { level.nav_perch[level.nav_perch.size] = o; }\naddDip(a, b, z) {"]]);
ed('mod/maps/MP/gametypes/_codbots.gsc',[
["			self maps\\mp\\gametypes\\_codbots_fight::reset();\n		}\n","			self maps\\mp\\gametypes\\_codbots_fight::reset(); self findPerch();\n		}\n"],
["// Patrol: pause and look about,",`// Some spawn points, such as the crow's nests on Ship, have no way down that a person would survive either.
// A bot that starts there keeps watch from it, and gives the place up when there has been nobody to shoot at for a while.
findPerch()
{
	if(isDefined(self.cb_perch)) { self.cb_perch = undefined; self.codbot_hold = undefined; }
	if(!level.nav_ready || isDefined(self.codbot_hold) || getCvarInt("codbots_patrol") < 1) return;
	for(i = 0; i < level.nav_perch.size; i++) if(distance(self.origin, level.nav_perch[i]) < 40) { self.cb_perch = level.nav_perch[i]; self.cb_perchtime = getTime(); self.codbot_hold = true; return; }
}
perch()
{
	now = getTime();
	if(self.f_visible) self.cb_perchtime = now;
	if(distance(self.origin, self.cb_perch) > 120) { self.cb_perch = undefined; self.codbot_hold = undefined; return; } // no longer up there
	if(now - self.cb_perchtime > 45000) { botLog("perch;" + self.name + ";" + self.origin); self suicide(); return; }
	if(!isDefined(self.codbot_yaw) || now % 3000 < 50) self.codbot_yaw = self bestView();
	self maps\\mp\\gametypes\\_codbots_nav::look(self.codbot_yaw, 15, 6);
}

// Patrol: pause and look about,`],
["choosePlace()\n{\n","choosePlace()\n{\n	if(isDefined(self.cb_perch)) { self perch(); return; }\n"]]);
