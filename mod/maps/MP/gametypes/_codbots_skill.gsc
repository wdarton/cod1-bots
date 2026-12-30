// CodBots skill: difficulty presets, separate behaviour controls, personalities and team-based adaptation.
//
// Seven controls decide how a bot plays. Each comes from the first of these that sets it:
//   the bot's own profile  >  the host's codbots_<control> cvar  >  the difficulty preset
// Personality and role then nudge the preset values. Adaptation, if on, shifts reaction, accuracy and awareness only.
// Health and weapon damage are never touched.
//
//   reaction    ms from noticing someone to acting        aggression  chases and advances (100) or holds back (0)
//   accuracy    0-100: aim error, turning, settling       tactics     0-100: cover, moving after shots, flanking, anticipation
//   awareness   0-100: field of view, sight, hearing      grenades    % chance to throw one when an enemy ducks away
//   teamwork    0-100: call-outs, keeping with a partner, see _codbots_team.gsc. 0: everybody on their own
init()
{
	n = "reaction accuracy awareness aggression tactics grenades teamwork"; level.cb_knob = split(n, " ");
	preset("greenhorn", 900, 25, 35, 35, 15, 10, 30);
	preset("regular",   600, 50, 55, 50, 45, 25, 65);
	preset("hardened",  400, 70, 75, 60, 70, 35, 80);
	preset("veteran",   250, 88, 90, 60, 90, 40, 95);
	//                       reaction accuracy awareness aggression tactics grenades teamwork
	nudge("steady",     0,   0,  0,   0,   0,  0,  0);
	nudge("rusher",     0,   0,  0,  35, -15,  0,-15);
	nudge("careful",    0,   0,  0, -25,  10,  0, 15);
	nudge("marksman",  60,  12,  0, -20,   0,-10,-10);
	nudge("grenadier",  0,   0,  0,   5,   0, 45,  0);
	// roles lean on the same table
	nudge("rifleman",   0,   0,  0,   0,   0,  0,  0);
	nudge("assault",    0,   0,  0,  15,   0,  0,  0);
	nudge("support",    0,   0,  0, -10,   0,  0, 10);
	nudge("sniper",     0,   0,  5, -25,   5,-15,  0);

	def("codbots_difficulty", "regular"); plain();
	for(i = 0; i < level.cb_knob.size; i++) def("codbots_" + level.cb_knob[i], ""); // blank: use the preset
	def("codbots_adapt", "0");         // team modes only: bots adjust to the humans on the other side
	def("codbots_adapt_range", "30");  // most it may change a setting, in percent
	def("codbots_adapt_fights", "5");  // fights with one human before it looks for a trend

	level.cb_version = 1; level.cb_warned = [];
	level.cb_killed = level.callbackPlayerKilled;
	level.callbackPlayerKilled = ::onKilled;
	level thread watchHost();
}
preset(name, a, b, c, d, e, f, g) { level.cb_preset[name] = seven(a, b, c, d, e, f, g); }
nudge(name, a, b, c, d, e, f, g) { level.cb_nudge[name] = seven(a, b, c, d, e, f, g); }
seven(a, b, c, d, e, f, g) { v["teamwork"] = g; v["reaction"] = a; v["accuracy"] = b; v["awareness"] = c; v["aggression"] = d; v["tactics"] = e; v["grenades"] = f; return v; }
def(name, value) { if(getCvar(name) == "") setCvar(name, value); }
say(msg) { logPrint("CODBOTS;" + msg + "\n"); }
// Say something once, not every time it is noticed.
warn(msg) { if(isDefined(level.cb_warned[msg])) return; level.cb_warned[msg] = true; maps\mp\gametypes\_codbots_match::note(msg); }

// ---- small text helpers ----
split(s, sep)
{
	out = []; w = "";
	for(i = 0; i < s.size; i++) { if(s[i] == sep) { if(w != "") out[out.size] = w; w = ""; } else w = w + s[i]; }
	if(w != "") out[out.size] = w;
	return out;
}
isNumber(s)
{
	if(s == "" || s.size > 6) return false; dots = 0;
	for(i = 0; i < s.size; i++)
	{
		if(s[i] == ".") { dots++; if(dots > 1) return false; continue; }
		ok = false; d = "0123456789"; for(k = 0; k < 10; k++) if(s[i] == d[k]) { ok = true; break; }
		if(!ok) return false;
	}
	return true;
}
number(s) { setCvar("codbots_tmp", s); return getCvarFloat("codbots_tmp"); }
// A usable value for a control, or undefined (with one warning) if it makes no sense.
value(knob, text, where)
{
	if(text == "") return undefined;
	top = 100; low = 0; if(knob == "reaction") { top = 3000; low = 50; }
	if(!isNumber(text)) { warn(where + ": '" + text + "' is not a number for " + knob + ", ignored"); return undefined; }
	v = number(text);
	if(v < low || v > top) { warn(where + ": " + knob + " " + text + " is outside " + low + "-" + top + ", limited"); if(v < low) v = low; if(v > top) v = top; }
	return v;
}
clamp(v, a, b) { if(v < a) return a; if(v > b) return b; return v; }

// ---- working out one bot's settings ----
// self.s holds the seven controls after everything is applied; self.k holds what combat uses directly.
refresh()
{
	p = self.cb_profile; name = getCvar("codbots_difficulty"); host = "codbots_difficulty";
	if(!isDefined(level.cb_preset[name])) { warn("codbots_difficulty '" + name + "' is not greenhorn, regular, hardened or veteran, using regular"); name = "regular"; }
	if(isDefined(p) && isDefined(p["difficulty"])) name = p["difficulty"];
	self.cb_difficulty = name; mood = self.cb_mood; if(!isDefined(mood)) mood = "steady"; role = self.cb_role; if(!isDefined(role)) role = "rifleman";
	chosen = (isDefined(p) && isDefined(p["personality"]));
	for(i = 0; i < level.cb_knob.size; i++)
	{
		k = level.cb_knob[i]; v = level.cb_preset[name][k]; set = false;
		h = value(k, getCvar("codbots_" + k), "codbots_" + k); if(isDefined(h)) { v = h; set = true; }
		if(isDefined(p) && isDefined(p[k])) { v = p[k]; set = true; }
		else if(chosen) v = v + level.cb_nudge[mood][k];             // the host picked this personality
		else if(!set) v = v + level.cb_nudge[mood][k];               // picked at random: never overrides a host setting
		if(!set) v = v + level.cb_nudge[role][k];
		if(k == "reaction") v = clamp(v, 50, 3000); else v = clamp(v, 0, 100);
		self.s[k] = v;
	}
	// adaptation: -1 (ease off as far as allowed) to 1 (get as tough as allowed)
	self.cb_shift = shiftFor(self.pers["team"]); r = clamp(getCvarFloat("codbots_adapt_range"), 0, 80) / 100 * self.cb_shift;
	self.s["reaction"] = clamp(self.s["reaction"] * (1 - r), 50, 3000);
	self.s["accuracy"] = clamp(self.s["accuracy"] * (1 + r), 0, 100);
	self.s["awareness"] = clamp(self.s["awareness"] * (1 + r), 0, 100);

	x = 1 - self.s["accuracy"] / 100; a = self.s["awareness"]; t = self.s["tactics"];
	self.k["aimerror"] = 0.5 + 3 * x + 2 * x * x;                    // degrees on first aim
	self.k["turnrate"] = 9 + self.s["accuracy"] * 0.16;              // degrees per 0.05 s
	self.k["settle"] = 0.0008 + self.s["accuracy"] * 0.000016;       // how fast the error shrinks
	self.k["fov"] = 45 + a * 0.35;                                   // half angle
	self.k["sight"] = 1800 + a * 26;
	self.k["hearing"] = 0.5 + a * 0.01;
	self.k["memory"] = 5000 + a * 120;                               // ms to keep looking for someone
	self.k["coverhealth"] = 70 - self.s["aggression"] * 0.4;         // below this, get out of the way
	self.k["footwork"] = 15 + t * 0.85;                              // % chance to move between shots
	self.cb_ver = level.cb_version;
	if(!isDefined(self.cb_weapon) || !isDefined(self.pers["weapon"])) return;
	line = self describe(); if(!isDefined(self.cb_line) || self.cb_line != line) { self.cb_line = line; say("bot;" + line); }
}
describe()
{
	w = "none"; if(isDefined(self.cb_weapon)) w = self.cb_weapon; if(isDefined(self.pers["weapon"])) w = self.pers["weapon"]; r = "-"; if(isDefined(self.cb_role)) r = self.cb_role; m = "steady"; if(isDefined(self.cb_mood)) m = self.cb_mood;
	how = "auto"; if(isDefined(self.cb_rolefixed)) how = "chosen by host";
	s = "slot=" + self getEntityNumber() + ";" + self.name + ";" + self.pers["team"] + ";" + r + " (" + how + ");" + w + ";" + self.cb_difficulty + ";" + m;
	for(i = 0; i < level.cb_knob.size; i++) s = s + ";" + level.cb_knob[i] + "=" + (int)(self.s[level.cb_knob[i]] + 0.5);
	return s + ";adapted=" + self.cb_shift;
}
// Notice when the host changes something in the console. Bots pick it up at once.
watchHost()
{
	last = hostLine();
	for(;;)
	{
		wait 0.5; now = hostLine();
		if(now != last) { last = now; plain(); maps\mp\gametypes\_codbots_roster::recheck(); say("settings changed by the host"); }
	}
}
// "Hardened" is as good as "hardened".
plain() { d = getCvar("codbots_difficulty"); if(isDefined(level.cb_preset[d])) return; l = maps\mp\gametypes\_codbots_match::lower(d); if(isDefined(level.cb_preset[l])) setCvar("codbots_difficulty", l); }
hostLine()
{
	s = getCvar("codbots_difficulty") + "/" + getCvar("codbots_adapt") + "/" + getCvar("codbots_adapt_range") + "/" + getCvar("codbots_roles") + "/" + getCvar("codbots_roles_axis") + "/" + getCvar("codbots_roles_allies");
	for(i = 0; i < level.cb_knob.size; i++) s = s + "/" + getCvar("codbots_" + level.cb_knob[i]);
	return s;
}

// ---- team-based adaptation ----
// Every human carries their own running result against bots. A team's bots use the average over the humans they face,
// so each human counts the same however often they fight, and the effect follows people when teams are swapped.
adapting() { return (!level.cb_ffa && getCvarInt("codbots_adapt") > 0); } // Deathmatch always keeps the host's settings
isHuman(p)
{
	if(isDefined(p.cb_ashuman)) return true; // set only by the tests
	if(isDefined(p.codbot)) return false; // the engine only confirms a new bot one frame later
	return !(maps\mp\gametypes\_codbots::isEngineBot(p getEntityNumber()));
}
onKilled(eInflictor, attacker, iDamage, sMeansOfDeath, sWeapon, vDir, sHitLoc)
{
	record(attacker, self); // before the game's own handler, which may move people between teams
	self [[level.cb_killed]](eInflictor, attacker, iDamage, sMeansOfDeath, sWeapon, vDir, sHitLoc);
}
record(attacker, victim)
{
	if(!adapting() || !isDefined(attacker) || !isPlayer(attacker) || attacker == victim) return;
	if(!isDefined(attacker.pers["team"]) || !isDefined(victim.pers["team"]) || attacker.pers["team"] == victim.pers["team"]) return;
	a = isHuman(attacker); v = isHuman(victim); if(a == v) return; // bot against bot, or human against human
	h = victim; if(a) h = attacker;
	if(!isDefined(h.pers["cb_fights"])) { h.pers["cb_fights"] = 0; h.pers["cb_wins"] = 0; }
	if(!isDefined(h.pers["cb_adapt"])) h.pers["cb_adapt"] = 0;
	h.pers["cb_fights"]++; if(a) h.pers["cb_wins"]++;
	need = getCvarInt("codbots_adapt_fights"); if(need < 3) need = 3;
	// Judge at two fixed points only. Looking after every fight would mistake a lucky streak for a trend.
	n = h.pers["cb_fights"]; if(n != need && n < need * 2) return;
	share = h.pers["cb_wins"] * 1.0 / n; limit = 0.75; if(n > need) limit = 0.65; step = 0;
	if(share >= limit) step = 0.25; if(share <= 1 - limit) step = 0 - 0.25;
	if(step == 0 && n == need) return; // not clear yet: count as many again
	if(step != 0)
	{
		h.pers["cb_adapt"] = clamp(h.pers["cb_adapt"] + step, 0 - 1, 1);
		say("adapt;" + h.name + " won " + h.pers["cb_wins"] + " of " + h.pers["cb_fights"] + " against bots;now " + h.pers["cb_adapt"] + ";bots facing " + h.pers["team"] + " change when they respawn");
	}
	h.pers["cb_fights"] = 0; h.pers["cb_wins"] = 0;
}
// How far bots on this team should shift: the plain average over the humans on the other side, nobody there means no shift.
shiftFor(team)
{
	if(!adapting() || !isDefined(team)) return 0;
	p = getEntArray("player", "classname"); n = 0; sum = 0;
	for(i = 0; i < p.size; i++)
	{
		if(!isDefined(p[i].pers["team"]) || p[i].pers["team"] == team || (p[i].pers["team"] != "axis" && p[i].pers["team"] != "allies") || !isHuman(p[i])) continue;
		n++; if(isDefined(p[i].pers["cb_adapt"])) sum = sum + p[i].pers["cb_adapt"];
	}
	if(n == 0) return 0;
	return sum / n;
}
