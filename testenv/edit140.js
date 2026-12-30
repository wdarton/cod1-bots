// teamwork: hooks in the other scripts
const fs=require('fs'),d='mod/maps/MP/gametypes/';
function ed(p,list){let s=fs.readFileSync(p,'latin1');const crlf=s.includes('\r\n');if(crlf)s=s.replace(/\r\n/g,'\n');for(const[a,b]of list){if(s.split(a).length!==2)throw p+' '+(s.split(a).length-1)+': '+a.slice(0,90);s=s.replace(a,()=>b)}fs.writeFileSync(p,crlf?s.replace(/\n/g,'\r\n'):s,'latin1');console.log(p,'ok')}
ed(d+'_codbots_team.gsc',[
["isDefined(c) && self maps\\mp\\gametypes\\_codbots_bel::sameFloor(c[\"o\"], o))","isDefined(c) && abs(c[\"o\"][2] - o[2]) < 90)"],
["self.tm_fails = 0; self.tm_lag = undefined; self.tm_tongue = 0;","self.tm_fails = 0; self.tm_lag = undefined; self.tm_tongue = 0; self.tm_halt = 0; self.tm_again = 0; self.tm_stood = undefined; self.tm_settled = undefined; self.tm_covered = false; self.tm_start = 0;"],
["	self.tm_until = now + 3600000;","	self.tm_again = 0; self.tm_stood = undefined; self.tm_settled = undefined; self.tm_covered = false;\n	self.tm_until = now + 3600000;"],
]);
const G='maps\\mp\\gametypes\\_codbots_team::';
ed(d+'_codbots_goal.gsc',[
["	maps\\mp\\gametypes\\_codbots_bel::init();\n}\n","	maps\\mp\\gametypes\\_codbots_bel::init();\n	maps\\mp\\gametypes\\_codbots_team::init();\n}\n"],
["newLife() { ",`// Is there somewhere to be: for the objective, because somebody on the team said so, or to keep with a partner?
leads() { return (active() || (level.tm_on && (isDefined(self.tm_order) || isDefined(self.tm_lead)))); }
// Something that matters more than going after somebody who is out of sight?
bound() { return (active() || self ${G}ordered()); }
newLife() { self ${G}newLife(); `],
["check() { if(level.hq_on)",`check() { if(self ${G}ordered()) { self ${G}check(); return; } if(level.hq_on)`],
["else if(level.bel_on) self maps\\mp\\gametypes\\_codbots_bel::check(); }",`else if(level.bel_on) self maps\\mp\\gametypes\\_codbots_bel::check(); else if(isDefined(self.tm_lead)) self ${G}pairCheck(); }`],
["place() { if(level.hq_on)",`place() { if(self ${G}ordered()) return self ${G}place(); if(level.hq_on)`],
["if(level.bel_on) return self maps\\mp\\gametypes\\_codbots_bel::place(); return false; }",`if(level.bel_on) return self maps\\mp\\gametypes\\_codbots_bel::place(); if(isDefined(self.tm_lead)) return self ${G}pair(); return false; }`],
["|| isDefined(self.bel_rest)); }","|| isDefined(self.bel_rest) || isDefined(self.tm_rest)); }"],
["holds() { if(level.hq_on)",`holds() { if(self ${G}ordered()) return false; if(level.hq_on)`],
["worth(pos) { if(level.hq_on)",`worth(pos) { if(self ${G}ordered()) return self ${G}worth(pos); if(level.hq_on)`],
["patience() { p = 1300 + self.s[\"tactics\"] * 15;",`patience() { p = 1300 + self.s["tactics"] * 15; if(self ${G}ordered()) return 500;`],
]);
ed(d+'_codbots_fight.gsc',[
["		if(now >= self.f_since) { self fightOn(now); return true; }",`		if(now >= self.f_since) { self ${G}sees(self.f_target, now); self fightOn(now); return true; }`],
["	if(now - self.f_hurttime < 1600)\n	{\n",`	if(now - self.f_hurttime < 1600)\n	{\n		self ${G}hit(now);\n`],
["	if(maps\\mp\\gametypes\\_codbots_goal::active() && !(self","	if(self maps\\mp\\gametypes\\_codbots_goal::bound() && !(self"],
]);
ed(d+'_codbots.gsc',[
["_codbots_bel.gsc     what to do in Behind Enemy Lines\n","_codbots_bel.gsc     what to do in Behind Enemy Lines\n//   _codbots_team.gsc    call-outs, pairs, and what people on the team say\n"],
["	if(maps\\mp\\gametypes\\_codbots_goal::active() && self maps","	if(self maps\\mp\\gametypes\\_codbots_goal::leads() && self maps"],
["	self.codbot_paused = undefined; self.codbot_yaw = undefined; best = undefined; bv = -1;",`	if(self ${G}lags(now)) { if(!isDefined(self.codbot_yaw) || now % 3000 < 50) self.codbot_yaw = self bestView(); self maps\\mp\\gametypes\\_codbots_nav::look(self.codbot_yaw, 0, 8); return; } // the others are not here yet\n	self.codbot_paused = undefined; self.codbot_yaw = undefined; best = undefined; bv = -1;`],
]);
ed(d+'_codbots_sd.gsc',[
["		if(!ours(p[i])) continue; bots++;","		if(!ours(p[i]) || isDefined(p[i].tm_order)) continue; bots++; // whoever does what a person has told them is not ours to send"],
["		if(!ours(p[i]) || isDefined(p[i].cb_perch)) continue; b[b.size] = p[i];","		if(!ours(p[i]) || isDefined(p[i].cb_perch) || isDefined(p[i].tm_order)) continue; b[b.size] = p[i];"],
]);
ed(d+'_codbots_re.gsc',[
["		if(!ours(p[i])) continue; bots++;","		if(!ours(p[i]) || isDefined(p[i].tm_order)) continue; bots++;"],
["		if(!ours(p[i]) || isDefined(p[i].cb_perch)) continue; b[b.size] = p[i];","		if(!ours(p[i]) || isDefined(p[i].cb_perch) || isDefined(p[i].tm_order)) continue; b[b.size] = p[i];"],
]);
ed(d+'_codbots_hq.gsc',[["		if(!isDefined(p[i].codbot)) { if(p[i] inCircle(0)) there++; continue; }","		if(!isDefined(p[i].codbot) || isDefined(p[i].tm_order)) { if(p[i] inCircle(0)) there++; continue; } // people, and bots who do what a person has told them"]]);
ed(d+'_codbots_skill.gsc',[
["// Six controls decide how a bot plays.","// Seven controls decide how a bot plays."],
["//   awareness   0-100: field of view, sight, hearing      grenades    % chance to throw one when an enemy ducks away\n","//   awareness   0-100: field of view, sight, hearing      grenades    % chance to throw one when an enemy ducks away\n//   teamwork    0-100: call-outs, keeping with a partner, see _codbots_team.gsc. 0: everybody on their own\n"],
["n = \"reaction accuracy awareness aggression tactics grenades\";","n = \"reaction accuracy awareness aggression tactics grenades teamwork\";"],
["900, 25, 35, 35, 15, 10);","900, 25, 35, 35, 15, 10, 25);"],["600, 50, 55, 50, 45, 25);","600, 50, 55, 50, 45, 25, 50);"],["400, 70, 75, 60, 70, 35);","400, 70, 75, 60, 70, 35, 75);"],["250, 88, 90, 60, 90, 40);","250, 88, 90, 60, 90, 40, 90);"],
["reaction accuracy awareness aggression tactics grenades\n	nudge","reaction accuracy awareness aggression tactics grenades teamwork\n	nudge"],
["nudge(\"steady\",     0,   0,  0,   0,   0,  0);","nudge(\"steady\",     0,   0,  0,   0,   0,  0,  0);"],["nudge(\"rusher\",     0,   0,  0,  35, -15,  0);","nudge(\"rusher\",     0,   0,  0,  35, -15,  0,-15);"],["nudge(\"careful\",    0,   0,  0, -25,  10,  0);","nudge(\"careful\",    0,   0,  0, -25,  10,  0, 15);"],["nudge(\"marksman\",  60,  12,  0, -20,   0,-10);","nudge(\"marksman\",  60,  12,  0, -20,   0,-10,-10);"],["nudge(\"grenadier\",  0,   0,  0,   5,   0, 45);","nudge(\"grenadier\",  0,   0,  0,   5,   0, 45,  0);"],
["nudge(\"rifleman\",   0,   0,  0,   0,   0,  0);","nudge(\"rifleman\",   0,   0,  0,   0,   0,  0,  0);"],["nudge(\"assault\",    0,   0,  0,  15,   0,  0);","nudge(\"assault\",    0,   0,  0,  15,   0,  0,  0);"],["nudge(\"support\",    0,   0,  0, -10,   0,  0);","nudge(\"support\",    0,   0,  0, -10,   0,  0, 10);"],["nudge(\"sniper\",     0,   0,  5, -25,   5,-15);","nudge(\"sniper\",     0,   0,  5, -25,   5,-15,  0);"],
["preset(name, a, b, c, d, e, f) { level.cb_preset[name] = six(a, b, c, d, e, f); }\nnudge(name, a, b, c, d, e, f) { level.cb_nudge[name] = six(a, b, c, d, e, f); }\nsix(a, b, c, d, e, f) {","preset(name, a, b, c, d, e, f, g) { level.cb_preset[name] = seven(a, b, c, d, e, f, g); }\nnudge(name, a, b, c, d, e, f, g) { level.cb_nudge[name] = seven(a, b, c, d, e, f, g); }\nseven(a, b, c, d, e, f, g) { v[\"teamwork\"] = g;"],
["// self.s holds the six controls","// self.s holds the seven controls"],
]);
