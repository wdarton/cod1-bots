const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'latin1');for(let[a,b,n=1]of L){if(s.split(a).length!==n+1)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replaceAll(a,()=>b)}fs.writeFileSync(f,s,'latin1')}
ed('mod/maps/MP/gametypes/_codbots_nav.gsc',[
["addPoint(w, k) {","// Ladder between waypoints a (foot) and b (top): where to stand in front of it, and which way to face.\naddLadder(a, b, o, y) { i = a + \"_\" + b; level.nav_lad[i][\"o\"] = o; level.nav_lad[i][\"y\"] = y; i = b + \"_\" + a; level.nav_lad[i][\"o\"] = o; level.nav_lad[i][\"y\"] = y; }\naddPoint(w, k) {"],
["level.nav_dip = []; level.nav_slim = [];","level.nav_dip = []; level.nav_slim = []; level.nav_lad = [];"],
["	if(self.nav_state != \"moving\") { self press(0); return; }\n	// move on","	if(self.nav_state != \"moving\") { self press(0); return; }\n	if(self climbs()) return;\n	// move on"],
["			above = 130; if(level.nav_f[","			above = 270; if(level.nav_f["],
["		if(isDefined(level.nav_f[edge])) flags = level.nav_f[edge];\n","		if(isDefined(level.nav_f[edge])) flags = level.nav_f[edge]; if(flags >= 8) flags = 0; // the climbing is done, the rest is walking\n"],
["if(isDefined(f) && f >= 4 && !(self turnsAfter(t, o))) return false;","if(isDefined(f) && f >= 4 && f < 8 && !(self turnsAfter(t, o))) return false;"],
["		if(isDefined(f) && f >= 4) { if(self.nav_i == n - 1","		if(isDefined(f) && f >= 4 && f < 8) { if(self.nav_i == n - 1"],
["	self.nav_state = \"idle\"; self.nav_path = undefined; self.nav_crouch = false;\n","	self.nav_state = \"idle\"; self.nav_path = undefined; self.nav_crouch = false; self.nav_climb = undefined;\n"],
["self.nav_hoveri = -1; self.nav_hoverat = 0;","self.nav_hoveri = -1; self.nav_hoverat = 0; self.nav_climb = undefined; self.nav_climbi = -1;"],
["// Does the floor end this far ahead in the direction we are moving,",`// Ladders. Up: stand in front, look up and walk into it. Down: walk backwards over the edge, facing the ladder.
// True while this takes care of the bot. nav_climb is set while it hangs on the ladder, where nobody can shoot.
climbs()
{
	if(self.nav_i < 1 || self.nav_i >= self.nav_path.size) { self.nav_climb = undefined; return false; }
	edge = self.nav_path[self.nav_i - 1] + "_" + self.nav_path[self.nav_i]; f = level.nav_f[edge]; if(!isDefined(f) || f < 8) { self.nav_climb = undefined; return false; }
	l = level.nav_lad[edge]; t = level.nav_o[self.nav_path[self.nav_i]]; s = level.nav_o[self.nav_path[self.nav_i - 1]]; now = getTime(); up = (f == 8); z = self.origin[2];
	if((up && z > t[2] - 10 && self isOnGround()) || (!up && z < t[2] + 24 && self isOnGround())) { self.nav_climb = undefined; return false; }
	if(self.nav_climbi != self.nav_i) { self.nav_climbi = self.nav_i; self.nav_climbat = now; self.nav_climbz = z; self.nav_climbed = now; }
	d = z - self.nav_climbz; if(d < 0) d = 0 - d; if(d > 12) { self.nav_climbz = z; self.nav_climbed = now; }
	if(now - self.nav_climbed > 3000) // someone in the way, or not where we should be
	{
		if(getCvarInt("codbots_navlog") > 0) logPrint("NAV;ladder;" + self getEntityNumber() + ";" + edge + ";" + self.origin + "\\n");
		self.nav_block[edge] = now + 20000; self.nav_climb = undefined; self.nav_from = undefined; self press(0); self thread plan(); return true;
	}
	self.nav_marktime = now; self.nav_mark = self.origin; self.nav_seen = self.origin;
	o = (self.origin[0], self.origin[1], 0); w = anglesToForward((0, l["y"], 0)); v = o - (l["o"][0], l["o"][1], 0); side = v[0] * w[1] - v[1] * w[0]; if(side < 0) side = 0 - side; to = l["o"]; pace = 1; pitch = -20;
	if(up)
	{
		on = (z > s[2] + 14); if(on || distance(o, to) < 9) { to = o + maps\\mp\\_utility::vectorScale(w, 40); pitch = -60; } else if(distance(o, to) < 40) pace = 0.6;
	}
	else
	{
		on = (z < s[2] - 14); // first line up behind the ladder, then back over the edge
		if(!on && !isDefined(self.nav_climb)) { b = l["o"] + maps\\mp\\_utility::vectorScale(w, 44); if(side > 7 || !isDefined(self.nav_lined) || self.nav_lined != self.nav_i) { to = b; pace = 0.6; if(distance(o, b) < 9 && abs2(wrap(l["y"] - self.angles[1])) < 25) self.nav_lined = self.nav_i; else self.nav_lined = undefined; } }
		if(on || (isDefined(self.nav_lined) && self.nav_lined == self.nav_i)) { to = o - maps\\mp\\_utility::vectorScale(w, 40); pace = 0.8; }
	}
	self.nav_climb = undefined; if(on && !(self isOnGround())) self.nav_climb = true;
	self look(l["y"], pitch, 22); a = vectorToAngles((to[0], to[1], 0) - o); rel = wrap(a[1] - self facing()); if(up && pitch == -60 && !on && (rel > 25 || rel < -25)) pace = 0; // face it first
	self walk(0, rel, pace); return true;
}
abs2(v) { if(v < 0) return 0 - v; return v; }
// Does the floor end this far ahead in the direction we are moving,`]]);
ed('mod/maps/MP/gametypes/_codbots_fight.gsc',[["	now = getTime(); self.nav_glance = undefined;\n","	now = getTime(); self.nav_glance = undefined; if(isDefined(self.nav_climb)) return false; // both hands on the ladder\n"]]);
// every map with routes
const maps=fs.readdirSync('mod/maps/MP/gametypes').map(f=>f.match(/^_codbots_nav_(mp_\w+)\.gsc$/)).filter(Boolean).map(m=>m[1]).sort();console.log(maps.length,maps.join(' '));
const old=m=>`		case "${m}": maps\\mp\\gametypes\\_codbots_nav_${m}::main(); break;\n`;ed('mod/maps/MP/gametypes/_codbots_nav.gsc',[[['mp_carentan','mp_brecourt','mp_pavlov'].map(old).join(''),maps.map(old).join('')]]);
