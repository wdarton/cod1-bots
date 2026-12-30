const fs=require('fs');function ed(p,list){let s=fs.readFileSync(p,'latin1');for(const[a,b]of list){if(s.split(a).length!==2)throw p+': '+a.slice(0,80);s=s.replace(a,()=>b)}fs.writeFileSync(p,s,'latin1')}
const d='mod/maps/MP/gametypes/';
ed(d+'_codbots_nav.gsc',[["	if(n == 0) return false;\n	self stopMoving();\n	self.nav_goal = undefined;","	if(n == 0) return false;\n	self hideIn(spots, lows, self.nav_reach); return true;\n}\n// Go to one of these cover spots, whichever is closest on foot. spots: their numbers, lows: whether one has to duck there, both by waypoint.\nhideIn(spots, lows, reach)\n{\n	self stopMoving(); self.nav_reach = reach;\n	self.nav_goal = undefined;"],
["self.nav_goals = spots; self.nav_lowspot = lows; self.nav_anyway = undefined;\n	self thread plan();\n	return true;\n","self.nav_goals = spots; self.nav_lowspot = lows; self.nav_anyway = undefined;\n	self thread plan();\n"]]);
ed(d+'_codbots_bel.gsc',[
["	s = self hideout(false, now); if(!isDefined(s)) return false;\n	self setOut(s, now); note(\"hide;\" + self getEntityNumber() + \";\" + (int)distance(self.origin, s[\"o\"]) + \";\" + self.health); return true;\n}\n","	if(!(self hideout(false, now))) return false;\n	note(\"hide;\" + self getEntityNumber() + \";\" + self.origin + \";\" + self.health); return true;\n}\n"],
[`setOut(s, now)
{
	self drop(); self.bel_dest = s["o"]; self.bel_low = (s["low"] > s["full"]); t = self threats(now); self.nav_fear = undefined; if(t.size > 0) self.nav_fear = t[0];
	self maps\\mp\\gametypes\\_codbots_nav::moveToPlace(s["o"], s["w"]);
}
// A place behind something: with walls on many sides, away from where enemies are known to be, from the others of us, and from where we
// have just been. flee: close by, and out of their sight.
`,`// The way there has been found, and with it which of the places it is.
found() { if(!isDefined(self.bel_open) || !isDefined(self.nav_goal)) return; self.bel_open = undefined; self.bel_dest = self.nav_goal; self.bel_low = self.nav_crouch; }
// Set out for a place behind something: with walls on many sides, away from where enemies are known to be, from the others of us, and from
// where we have just been. Of the best few the one that is closest on foot. flee: close by, and out of their sight. False if there is none.
`],
["	n = level.nav_cover.size; if(n == 0) return undefined; near","	n = level.nav_cover.size; if(n == 0) return false; near"],
["	for(k = 0; k < 4; k++) { bs[k] = 1000000; bi[k] = -1; }","	for(k = 0; k < 7; k++) { bs[k] = 1000000; bi[k] = -1; }"],
["		if(s >= bs[3]) continue; k = 3; while","		if(s >= bs[6]) continue; k = 6; while"],
[`	if(bi[0] < 0) return undefined; if(t.size == 0) return level.nav_cover[bi[0]];
	for(k = 0; k < 4; k++) if(bi[k] >= 0) { c = level.nav_cover[bi[k]]; q = bulletTrace(t[0] + (0,0,60), c["o"] + (0,0,45), false, self); if(q["fraction"] < 1) return c; }
	if(flee) return undefined; return level.nav_cover[bi[0]];
`,`	spots = []; lows = []; m = 0;
	for(k = 0; k < 7; k++)
	{
		if(bi[k] < 0) break; c = level.nav_cover[bi[k]]; if(isDefined(spots[c["w"]])) continue;
		if(t.size > 0) { q = bulletTrace(t[0] + (0,0,60), c["o"] + (0,0,45), false, self); if(q["fraction"] == 1 && (flee || k > 0 || m > 0)) continue; }
		spots[c["w"]] = bi[k]; lows[c["w"]] = (c["low"] > c["full"]); m++;
	}
	if(m == 0) return false;
	self drop(); self.bel_open = true; self.nav_fear = undefined; if(t.size > 0) self.nav_fear = t[0];
	self maps\\mp\\gametypes\\_codbots_nav::hideIn(spots, lows, far * 2); self found(); return true;
`],
["		s = self hideout(true, now); if(!isDefined(s)) return false;\n		self setOut(s, now); self.bel_flee = now;","		if(!(self hideout(true, now))) return false; self.bel_flee = now;"],
["(int)d + \" away;\" + (int)distance(self.origin, s[\"o\"]) + \" to go\");","(int)d + \" away\");"],
["drop() { self.bel_dest = undefined;","drop() { self.bel_open = undefined; self.bel_dest = undefined;"],
["	now = getTime(); if(now < self.bel_turn) return; self.bel_turn = now + 400;\n	if(self hunter())\n	{\n		if(!isDefined(self.bel_prey))","	self found(); now = getTime(); if(now < self.bel_turn) return; self.bel_turn = now + 400;\n	if(self hunter())\n	{\n		if(!isDefined(self.bel_prey))"],
["	now = getTime();\n	if(self.nav_state == \"failed\")\n	{\n		self.bel_dest = undefined; self.bel_flee","	self found(); now = getTime();\n	if(self.nav_state == \"failed\")\n	{\n		self.bel_open = undefined; self.bel_dest = undefined; self.bel_flee"],
["self.bel_seek = false; self.nav_fear = undefined;\n}","self.bel_seek = false; self.bel_open = undefined; self.nav_fear = undefined;\n}"],
// for the log: what a hunted one was doing when caught
["else if(isDefined(p[i].bel_mark)) { p[i] notify(","else if(isDefined(p[i].bel_mark)) { if(isDefined(p[i].codbot)) p[i] caught(now); p[i] notify("],
["// The marker everybody on the other side has","// for the log\ncaught(now)\n{\n	how = \"open\"; if(isDefined(self.bel_rest)) how = \"in hiding\"; else if(isDefined(self.bel_flee)) how = \"in flight\"; else if(self.f_visible) how = \"in a fight\"; else if(self.nav_state == \"moving\") how = \"on the way\";\n	saw = \"unseen\"; if(self.f_visible || now - self.f_lasttime < 1500) saw = \"seen\"; note(\"caught;\" + self getEntityNumber() + \";\" + how + \";\" + saw + \";\" + self.origin);\n}\n// The marker everybody on the other side has"],
]);
