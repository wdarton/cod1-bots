const fs=require('fs');function ed(p,list){let s=fs.readFileSync(p,'latin1');for(const[a,b]of list){if(s.split(a).length!==2)throw p+' '+(s.split(a).length-1)+': '+a.slice(0,90);s=s.replace(a,()=>b)}fs.writeFileSync(p,s,'latin1')}
ed('mod/maps/MP/gametypes/_codbots_team.gsc',[
["		if(n % 5 != 0) continue; p = players();\n","		if(n % 2 == 0) trails(); if(n % 5 != 0) continue; p = players();\n"],
["// ---- voice ----\n",`// Where somebody has walked whom bots keep with: the last waypoints they came past. Going after them on their own way is surer than looking
// for a way to a place beside them, which may be behind a hedge.
trails()
{
	p = players();
	for(i = 0; i < p.size; i++)
	{
		if(!isDefined(p[i].tm_trail) || p[i].sessionstate != "playing") continue; w = cellAt(p[i].origin); if(!isDefined(w) || distance(level.nav_o[w], p[i].origin) > 80) continue;
		l = p[i].tm_trail; n = l.size; if(n > 0 && distance(level.nav_o[l[n - 1]], level.nav_o[w]) < 90) continue;
		if(n >= 12) { for(k = 1; k < n; k++) l[k - 1] = l[k]; n--; } l[n] = w; p[i].tm_trail = l; p[i].tm_steps++;
	}
}

// ---- voice ----
`],
["cellNear(o)\n{\n	x = maps","cellNear(o) { w = cellAt(o); if(isDefined(w)) return w; return maps\\mp\\gametypes\\_codbots_bel::wayNear(o); }\ncellAt(o)\n{\n	x = maps"],
["if(isDefined(w) && w < level.nav_inside) return w; }\n	return maps\\mp\\gametypes\\_codbots_bel::wayNear(o);\n}","if(isDefined(w) && w < level.nav_inside) return w; }\n	return undefined;\n}"],
["// Look away from the others:",`// Set out for one of the places behind something between near and far from o, whichever is closest on foot. False if there is none.
shelter(o, near, far, reach)
{
	spots = []; lows = []; m = 0; n = level.nav_cover.size; if(n == 0) return false; s = randomInt(n);
	for(i = 0; i < n && m < 10; i++)
	{
		j = (s + i) % n; c = level.nav_cover[j]; if((c["full"] == 0 && c["low"] == 0) || c["w"] >= level.nav_inside || isDefined(spots[c["w"]])) continue; d = distance(c["o"], o); if(d < near || d > far || abs(c["o"][2] - o[2]) > 90 || self claimed(c["o"], 80)) continue;
		spots[c["w"]] = j; lows[c["w"]] = (c["low"] > c["full"]); m++;
	}
	if(m == 0) return false; self.tm_dest = undefined; self.tm_covered = true; self.tm_open = true; self maps\\mp\\gametypes\\_codbots_nav::hideIn(spots, lows, reach); self found(); return true;
}
found() { if(!isDefined(self.tm_open) || !isDefined(self.nav_goal)) return; self.tm_open = undefined; self.tm_dest = self.nav_goal; }
// Look away from the others:`],
// orders
["		l[i] take(what, self, spot, now); if(what == \"back\")","		l[i] take(what, self, spot, now); l[i].tm_slot = i; if(what == \"back\")"],
["	now = getTime(); at = self lookAt(); l = []; what = \"\";","	now = getTime(); at = self lookAt(); l = []; what = \"\"; if((r == \"1\" || r == \"8\") && !isDefined(self.tm_trail)) { self.tm_trail = []; self.tm_steps = 0; }"],
["self.tm_leg = 0; self.tm_from = undefined;","self.tm_leg = 0; self.tm_slot = 0; self.tm_open = undefined; self.tm_step = -1; self.tm_from = undefined;"],
["for(i = 0; i < l.size; i++) l[i] take(\"regroup\", self, self.origin, now);","if(!isDefined(self.tm_trail)) { self.tm_trail = []; self.tm_steps = 0; } for(i = 0; i < l.size; i++) { l[i] take(\"regroup\", self, self.origin, now); l[i].tm_slot = i; }"],
["		if(l[i].f_visible || distance(l[i].origin, at) > 2500 || distance(l[i].origin, at) < 150) continue; t = bulletTrace(eye(l[i]), at + (0,0,40), false, l[i]); if(t[\"fraction\"] < 0.93) continue;\n","		if(l[i].f_visible) continue; e = eye(self); to = undefined;\n		for(k = 0; k < 5 && !isDefined(to); k++) { q = e + maps\\mp\\_utility::vectorScale(at + (0,0,40) - e, 1 - k * 0.16); d = distance(eye(l[i]), q); if(d < 250 || d > 2500) continue; t = bulletTrace(eye(l[i]), q, false, l[i]); if(t[\"fraction\"] > 0.93) to = q; } // or at least that way\n		if(!isDefined(to)) continue;\n"],
["l[i] helpAt(at, now, 0); l[i].f_go = \"wait\";","l[i] helpAt(to - (0,0,40), now, 0); l[i].f_go = \"wait\";"],["l[i].f_blindpos = at + (0,0,36);","l[i].f_blindpos = to;"],
// following
["	now = getTime(); if(now < self.tm_turn) return; self.tm_turn = now + 200; if(now < self.tm_start) return; k = self.tm_order;","	self found(); now = getTime(); if(now < self.tm_turn) return; self.tm_turn = now + 200; if(now < self.tm_start) return; k = self.tm_order;"],
["	gone = distance(w.origin, self.tm_from); room = 210; if(d * 0.3 > room) room = d * 0.3; if(k == \"regroup\") room = room + 200;\n	if(gone > room && now > self.tm_again) {","	gone = distance(w.origin, self.tm_from); room = 210; if(k == \"regroup\") room = 420; walks = (speed >= 60 && isDefined(w.tm_trail) && self.tm_step != w.tm_steps);\n	if(gone > room && now > self.tm_again && (walks || !isDefined(self.tm_stood) || !isDefined(self.tm_settled))) {"],
["	if(isDefined(self.tm_rest) && d < 75 && speed > 40) {","	if(isDefined(self.tm_rest) && d < 75 && now > self.tm_again && (speed > 40 || isDefined(self.tm_stood) && now - self.tm_stood > 700)) {"],
["	now = getTime(); if(now < self.tm_start) return true; k = self.tm_order; if(self failed(now))","	self found(); now = getTime(); if(now < self.tm_start) return true; k = self.tm_order; if(self failed(now))"],
["	if(k == \"hold\") c = self coverBy(self.tm_at, 60, 560, 0, 180); else {","	if(k == \"hold\") { if(self.tm_fails == 0 && self shelter(self.tm_at, 60, 560, distance(self.origin, self.tm_at) * 2 + 1200)) return true; c = undefined; } else {"],
["	w = self.tm_who; o = w.origin; self.tm_from = o; speed = 0; if(isDefined(w.cb_speed)) speed = w.cb_speed; self.tm_again = now + 450;\n	if(speed < 60) { c = self coverBy(o, 100, 430, 0, 180); if(isDefined(c) && abs(c[\"o\"][2] - o[2]) < 90) { self toCover(c); return true; } want = self.origin; }\n	else { v","	w = self.tm_who; o = w.origin; self.tm_from = o; speed = 0; if(isDefined(w.cb_speed)) speed = w.cb_speed; self.tm_again = now + 450; self.tm_open = undefined; if(isDefined(w.tm_steps)) self.tm_step = w.tm_steps;\n	if(speed >= 60 && isDefined(w.tm_trail) && w.tm_trail.size > 0) // on their heels, one after the other\n	{\n		n = w.tm_trail.size - 2 - self.tm_slot % 5; if(n < 0) n = 0; x = w.tm_trail[n]; if(distance(self.origin, level.nav_o[x]) < 50) { self.tm_dest = self.origin; self.nav_state = \"arrived\"; return true; } self toWaypoint(x); return true;\n	}\n	if(speed < 60) { if(self.tm_fails == 0 && self shelter(o, 100, 430, distance(self.origin, o) * 2 + 900)) return true; want = self.origin; }\n	else { v"],
]);
ed('tests/team/maps/MP/gametypes/_codbots_teamtest.gsc',[
["wait 27; t(\"free again after regrouping\", order(b, \"regroup\") == 0, order(b, \"regroup\") + \" still regrouping\");","t0 = getTime(); while(order(b, \"regroup\") > 0 && getTime() - t0 < 47000) wait 0.2; t(\"free again after regrouping\", order(b, \"regroup\") == 0, order(b, \"regroup\") + \" still regrouping \" + (getTime() - t0) * 0.001 + \" s later\");"],
["if(d > 700 && d < 1700 && clearly(u, v) && abs(u[2] - v[2]) < 120) { q = v; }","if(d > 1000 && d < 1900 && clearly(u, v) && abs(u[2] - v[2]) < 120) { q = v; }"],
["if(distance(b[j].origin, at) < 520) b[j].tt_there = true;","if(distance(b[j].origin, at) < 420) b[j].tt_there = true;"],
["c = near(b, p.origin, 40);","c = near(b, p.origin, 55);"],
]);
