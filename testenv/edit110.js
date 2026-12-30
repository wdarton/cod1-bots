// Behind Enemy Lines: hooks in the other scripts
const fs=require('fs'),d='mod/maps/MP/gametypes/';
function ed(f,list){const p=d+f;let s=fs.readFileSync(p,'latin1');const crlf=s.includes('\r\n');if(crlf)s=s.replace(/\r\n/g,'\n');for(const[a,b]of list){const n=s.split(a).length-1;if(n!==1){console.log(f,'found',n,'times:',a.slice(0,90));process.exit(1)}s=s.replace(a,()=>b)}fs.writeFileSync(p,crlf?s.replace(/\n/g,'\r\n'):s,'latin1');console.log(f,'ok')}
ed('_codbots_goal.gsc',[
["_codbots_re.gsc Retrieval. In the other modes there is no objective.","_codbots_re.gsc Retrieval,\n// _codbots_bel.gsc Behind Enemy Lines. In the other modes there is no objective."],
["	maps\\mp\\gametypes\\_codbots_re::init();\n","	maps\\mp\\gametypes\\_codbots_re::init();\n	maps\\mp\\gametypes\\_codbots_bel::init();\n"],
["return (level.hq_on || level.sd_on || level.re_on); }","return (level.hq_on || level.sd_on || level.re_on || level.bel_on); }"],
["self maps\\mp\\gametypes\\_codbots_re::newLife(); }","self maps\\mp\\gametypes\\_codbots_re::newLife(); self maps\\mp\\gametypes\\_codbots_bel::newLife(); }"],
["else if(level.re_on) self maps\\mp\\gametypes\\_codbots_re::check(); }","else if(level.re_on) self maps\\mp\\gametypes\\_codbots_re::check(); else if(level.bel_on) self maps\\mp\\gametypes\\_codbots_bel::check(); }"],
["if(level.re_on) return self maps\\mp\\gametypes\\_codbots_re::place(); return false; }","if(level.re_on) return self maps\\mp\\gametypes\\_codbots_re::place(); if(level.bel_on) return self maps\\mp\\gametypes\\_codbots_bel::place(); return false; }"],
["isDefined(self.re_rest) || isDefined(self.re_work)); }","isDefined(self.re_rest) || isDefined(self.re_work) || isDefined(self.bel_rest)); }"],
["if(level.re_on) return self maps\\mp\\gametypes\\_codbots_re::worth(pos); return true; }","if(level.re_on) return self maps\\mp\\gametypes\\_codbots_re::worth(pos); if(level.bel_on) return self maps\\mp\\gametypes\\_codbots_bel::worth(pos); return true; }"],
["first(d) { return (level.re_on && self maps\\mp\\gametypes\\_codbots_re::grabs(d)); }","first(d) { if(level.bel_on) return self maps\\mp\\gametypes\\_codbots_bel::first(d); return (level.re_on && self maps\\mp\\gametypes\\_codbots_re::grabs(d)); }\n// Running away, and not to be stopped by a noise or a memory?\nflees() { return self maps\\mp\\gametypes\\_codbots_bel::flees(); }\n// Behind cover, with nobody in view for this many ms: time to get away from there?\nleaves(gone) { return self maps\\mp\\gametypes\\_codbots_bel::leaves(gone); }\n// Someone the game has made invulnerable for a moment, because they are about to change sides. They still wear our uniform.\nturning(p) { return (level.cb_bel && isDefined(p.god) && p.god); }"],
["perchLimit() { if(level.hq_on) return 12000;","perchLimit() { if(level.hq_on) return 12000; if(level.bel_on) { if(self maps\\mp\\gametypes\\_codbots_bel::hunter()) return 15000; return 90000; }"],
]);
ed('_codbots_fight.gsc',[
["isFoe(p) { if(level.cb_ffa) return true; return","isFoe(p) { if(level.cb_ffa) return true; if(maps\\mp\\gametypes\\_codbots_goal::turning(p)) return false; return"],
["	now = getTime(); best = undefined; bs = 1000000; bh = 40; view = self.angles[1];","	now = getTime(); best = undefined; bs = 1000000; bh = 40; view = self.angles[1]; count = 0;"],
["		if(!isDefined(h)) { self listen(p, d, now); continue; }\n","		if(!isDefined(h)) { self listen(p, d, now); continue; } count++;\n"],
["	if(isDefined(best))\n	{\n		if(!isDefined(self.f_target)","	self.f_count = count;\n	if(isDefined(best))\n	{\n		if(!isDefined(self.f_target)"],
["(!isPlayer(self.f_target) || self.f_target.sessionstate != \"playing\")) self forget();","(!isPlayer(self.f_target) || self.f_target.sessionstate != \"playing\" || !(self isFoe(self.f_target)))) self forget();"],
["self.f_strike = 0; self.f_blind = 0;\n","self.f_strike = 0; self.f_blind = 0; self.f_count = 0;\n"],
["	if(now - self.f_lasttime > 700) self.f_ads = 0; // sights stay up","	if(self maps\\mp\\gametypes\\_codbots_goal::flees()) { self.f_ads = 0; self.nav_look = undefined; self.nav_extra = 0; return false; }\n	if(now - self.f_lasttime > 700) self.f_ads = 0; // sights stay up"],
["	if(self.f_mode == \"cover\")\n	{\n		if(self.nav_state == \"moving\") { self.nav_look","	if(self.f_mode == \"cover\")\n	{\n		if(clip > 0 && self.nav_state == \"arrived\" && self maps\\mp\\gametypes\\_codbots_goal::leaves(gone)) { self forget(); self maps\\mp\\gametypes\\_codbots_nav::stopMoving(); return true; }\n		if(self.nav_state == \"moving\") { self.nav_look"],
["		if(level.cb_rounds && !self.f_tossed &&","		if((level.cb_rounds || level.cb_bel) && !self.f_tossed &&"],
]);
ed('_codbots_nav.gsc',[
["			for(z = 0; z < zones; z++)","			if(isDefined(self.nav_fear) && distance(level.nav_o[m], self.nav_fear) < 450) c = c + 1200; // rather not past there\n			for(z = 0; z < zones; z++)"],
]);
ed('_codbots.gsc',[
["//   _codbots_re.gsc      what to do in Retrieval\n","//   _codbots_re.gsc      what to do in Retrieval            _codbots_bel.gsc     what to do in Behind Enemy Lines\n"],
["	want = team; if(want == \"\") want = \"auto\"; no = 0;","	if(level.cb_bel) { team = \"axis\"; force = true; } // everybody begins there, and the game picks those who change sides\n	want = team; if(want == \"\") want = \"auto\"; no = 0;"],
["	slot = bot getEntityNumber();\n	setCvar(\"codbots_keep\" + slot, team","	slot = bot getEntityNumber(); if(level.cb_bel) { team = \"axis\"; bot thread maps\\mp\\gametypes\\_codbots_bel::lives(); }\n	setCvar(\"codbots_keep\" + slot, team"],
["		if(!isDefined(self.codbot_life) || self.codbot_life != self.deaths)","		if(level.cb_bel && self maps\\mp\\gametypes\\_codbots_bel::between()) { if(self.nav_state != \"idle\") self maps\\mp\\gametypes\\_codbots_nav::stopMoving(); self setInput(0); continue; }\n		if(!isDefined(self.codbot_life) || self.codbot_life != self.deaths)"],
]);
ed('_codbots_roster.gsc',[
["	self.cb_weapon = w; if(level.cb_rounds && !isDefined(self.cb_note)) { self.pers[\"cb_role_\" + team] = self.cb_role; self.pers[\"cb_weapon_\" + team] = w; self otherHalf(","	self.cb_weapon = w; if((level.cb_rounds || level.cb_bel) && !isDefined(self.cb_note)) { self.pers[\"cb_role_\" + team] = self.cb_role; self.pers[\"cb_weapon_\" + team] = w; if(level.cb_rounds) self otherHalf("],
["// In modes with rounds: the same role","// In modes with rounds, and in Behind Enemy Lines: the same role"],
["{ if(!level.cb_rounds || !(self recall(team))) self equip(team); self.cb_ver = 0; }","{ if(!(level.cb_rounds || level.cb_bel) || !(self recall(team))) self equip(team); self.cb_ver = 0; }"],
["!isDefined(self.awe_weaponselectmsg) && (!isDefined(self.pers[\"weapon\"]) || self.pers[\"weapon\"] != self.cb_weapon))","!isDefined(self.awe_weaponselectmsg) && (!isDefined(self.pers[\"weapon\"]) || self.pers[\"weapon\"] != self.cb_weapon) && (!level.cb_bel || self maps\\mp\\gametypes\\_codbots_bel::wantsWeapon(team)))"],
["smallerTeam()\n{\n","smallerTeam()\n{\n	if(level.cb_bel) return \"axis\";\n"],
]);
ed('_codbots_match.gsc',[
["level.cb_rounds = (g == \"sd\" || g == \"re\"); // asked","level.cb_rounds = (g == \"sd\" || g == \"re\"); level.cb_bel = (g == \"bel\"); // asked"],
["	if(!hasTeams() || getCvar(\"g_gametype\") == \"bel\") return false;","	if(!hasTeams() || level.cb_bel) return false;"],
["perTeam() { return (level.cb_mode == \"teams\" && hasTeams() &&","perTeam() { return (level.cb_mode == \"teams\" && hasTeams() && !level.cb_bel &&"],
["	if(level.cb_balance && getCvar(\"g_gametype\") == \"bel\") problem(\"Behind Enemy Lines uses uneven teams on purpose, so balancing is off\");","	if(level.cb_bel) belProblems();"],
["&& g != \"re\") problem(\"bots fight in \" + g + \", but do not know its objectives yet. Deathmatch (dm), Team Deathmatch (tdm), Headquarters (hq), Search and Destroy (sd) and Retrieval (re) are supported\");","&& g != \"re\" && g != \"bel\") problem(\"bots fight in \" + g + \", but do not know its objectives. The game's own modes are supported: dm, tdm, hq, sd, re and bel\");"],
["if(!hasTeams()) t = t + \" (only the total counts in Deathmatch)\";","if(!hasTeams()) t = t + \" (only the total counts in Deathmatch)\"; else if(level.cb_bel) t = t + \" (only the total counts in Behind Enemy Lines)\";"],
["	if(!hasTeams()) return \"no teams in this mode\"; if(!level.cb_balance)","	if(!hasTeams()) return \"no teams in this mode\"; if(level.cb_bel) return \"off, uneven teams are part of this mode\"; if(!level.cb_balance)"],
["// The server's own balancing knows nothing","// Who hunts and who is hunted is for the game to decide. Settings that name a side cannot do what they say here.\nbelProblems()\n{\n	why = \"in Behind Enemy Lines the game decides who is on which side\";\n	if(getCvar(\"codbots_balance\") == \"1\") problem(\"Behind Enemy Lines uses uneven teams on purpose, so balancing is off\");\n	if(level.cb_mode == \"teams\") problem(why + \", so only the total of codbots_axis and codbots_allies counts\");\n	t = getCvar(\"codbots_team\"); if(t == \"axis\" || t == \"allies\") problem(why + \", so codbots_team is ignored\");\n	l = getCvar(\"codbots_lock\"); if(l != \"\" && l != \"none\" && l != \"0\") problem(why + \", so codbots_lock is ignored\");\n}\n// The server's own balancing knows nothing"],
]);
