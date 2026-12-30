// CodBots roster: who the bots are, what they do on the team, and which weapon they carry.
//
// Order of priority: what the server allows > what the host asked for > the team's role targets > automatic choice.
//
//   codbots_profile1 .. 16   "Otto Krause role=sniper difficulty=veteran team=axis weapon=kar98k_sniper_mp aggression=20"
//                            keys: role team weapon difficulty personality lock=yes, and any control from _codbots_skill.gsc
//   codbots_roles            "rifleman 50 assault 35 sniper 15"  percent of a team's bots; also codbots_roles_axis / _allies
init()
{
	level.cb_roles = maps\mp\gametypes\_codbots_skill::split("rifleman assault support sniper", " ");
	arm("american", "rifleman", "m1garand_mp m1carbine_mp"); arm("american", "assault", "thompson_mp"); arm("american", "support", "bar_mp"); arm("american", "sniper", "springfield_mp");
	arm("british", "rifleman", "enfield_mp"); arm("british", "assault", "sten_mp"); arm("british", "support", "bren_mp"); arm("british", "sniper", "springfield_mp");
	arm("russian", "rifleman", "mosin_nagant_mp"); arm("russian", "assault", "ppsh_mp"); arm("russian", "support", "ppsh_mp"); arm("russian", "sniper", "mosin_nagant_sniper_mp");
	arm("german", "rifleman", "kar98k_mp"); arm("german", "assault", "mp40_mp mp44_mp"); arm("german", "support", "mp44_mp"); arm("german", "sniper", "kar98k_sniper_mp");
	// next best role when nothing for the first choice is allowed
	level.cb_next["sniper"] = "rifleman support assault"; level.cb_next["rifleman"] = "support assault sniper"; level.cb_next["assault"] = "support rifleman sniper"; level.cb_next["support"] = "assault rifleman sniper";
	allow("m1carbine_mp", "m1carbine"); allow("m1garand_mp", "m1garand"); allow("thompson_mp", "thompson"); allow("bar_mp", "bar"); allow("springfield_mp", "springfield");
	allow("enfield_mp", "enfield"); allow("sten_mp", "sten"); allow("bren_mp", "bren"); allow("mosin_nagant_mp", "nagant"); allow("ppsh_mp", "ppsh"); allow("mosin_nagant_sniper_mp", "nagantsniper");
	allow("kar98k_mp", "kar98k"); allow("mp40_mp", "mp40"); allow("mp44_mp", "mp44"); allow("kar98k_sniper_mp", "kar98ksniper");
	// automatic targets: open maps favour range, towns and buildings favour close work
	level.cb_auto["default"] = "rifleman 50 assault 35 support 5 sniper 10";
	level.cb_auto["mp_carentan"] = "rifleman 45 assault 40 support 5 sniper 10";
	level.cb_auto["mp_brecourt"] = "rifleman 50 assault 20 support 10 sniper 20";
	level.cb_auto["mp_pavlov"] = "rifleman 40 assault 45 support 5 sniper 10";
	// the others by how far one can see on them: halls and ruins, towns, open country (Neuville, POW Camp and Railyard use the default)
	level.cb_auto["mp_harbor"] = level.cb_auto["mp_pavlov"]; level.cb_auto["mp_stalingrad"] = level.cb_auto["mp_pavlov"];
	level.cb_auto["mp_chateau"] = level.cb_auto["mp_carentan"]; level.cb_auto["mp_dawnville"] = level.cb_auto["mp_carentan"]; level.cb_auto["mp_depot"] = level.cb_auto["mp_carentan"]; level.cb_auto["mp_tigertown"] = level.cb_auto["mp_carentan"];
	level.cb_auto["mp_rocket"] = "rifleman 50 assault 25 support 10 sniper 15"; level.cb_auto["mp_ship"] = level.cb_auto["mp_rocket"];
	level.cb_auto["mp_bocage"] = level.cb_auto["mp_brecourt"]; level.cb_auto["mp_hurtgen"] = level.cb_auto["mp_brecourt"];
	level.cb_auto["dm"] = "rifleman 45 assault 45 support 5 sniper 5"; // everyone for themselves: fewer who sit and wait
	level.cb_names["german"] = maps\mp\gametypes\_codbots_skill::split("Otto Karl Fritz Hans Emil Kurt Heinz Werner Ernst Rolf Dieter Klaus Anton Bruno Gerd Willi", " ");
	level.cb_names["american"] = maps\mp\gametypes\_codbots_skill::split("Jack Bill Sam Joe Tom Walt Frank Eddie Ray Hank Earl Gus Leo Mike Pete Roy", " ");
	level.cb_names["british"] = maps\mp\gametypes\_codbots_skill::split("Alfie Bert Cyril Stan Archie Reg Percy Nigel Clive Harold Sid Len Ted Wilf Basil Ron", " ");
	level.cb_names["russian"] = maps\mp\gametypes\_codbots_skill::split("Ivan Boris Dmitri Yuri Oleg Sergei Pavel Nikolai Viktor Lev Misha Grigori Igor Maxim Roman Fyodor", " ");
	for(i = 1; i <= 16; i++) maps\mp\gametypes\_codbots_skill::def("codbots_profile" + i, "");
	maps\mp\gametypes\_codbots_skill::def("codbots_roles", ""); maps\mp\gametypes\_codbots_skill::def("codbots_roles_axis", ""); maps\mp\gametypes\_codbots_skill::def("codbots_roles_allies", "");
	level thread watchProfiles();
}
arm(nation, role, list) { level.cb_arm[nation][role] = maps\mp\gametypes\_codbots_skill::split(list, " "); }
allow(weapon, cvar) { level.cb_allow[weapon] = "scr_allow_" + cvar; }
isAllowed(weapon) { if(!isDefined(level.cb_allow[weapon])) return false; return (getCvarInt(level.cb_allow[weapon]) != 0); }
warn(msg) { maps\mp\gametypes\_codbots_skill::warn(msg); }
say(msg) { maps\mp\gametypes\_codbots_skill::say(msg); }
isRole(r) { for(i = 0; i < level.cb_roles.size; i++) if(level.cb_roles[i] == r) return true; return false; }

// ---- profiles ----
// Reads codbots_profile<n>. Returns undefined if it is empty.
profile(n)
{
	text = getCvar("codbots_profile" + n); if(text == "") return undefined;
	where = "codbots_profile" + n; w = maps\mp\gametypes\_codbots_skill::split(text, " "); p["name"] = "";
	for(i = 0; i < w.size; i++)
	{
		kv = maps\mp\gametypes\_codbots_skill::split(w[i], "=");
		if(kv.size == 1) { if(p["name"] != "") p["name"] = p["name"] + " "; p["name"] = p["name"] + kv[0]; continue; }
		k = kv[0]; v = kv[1]; good = true;
		if(k == "role") good = isRole(v);
		else if(k == "team") good = (v == "axis" || v == "allies");
		else if(k == "weapon") good = isDefined(level.cb_allow[v]);
		else if(k == "lock") good = (v == "yes" || v == "no");
		else if(k == "difficulty") good = isDefined(level.cb_preset[v]);
		else if(k == "personality") good = (v == "steady" || v == "rusher" || v == "careful" || v == "marksman" || v == "grenadier");
		else
		{
			known = false; for(j = 0; j < level.cb_knob.size; j++) if(level.cb_knob[j] == k) known = true;
			if(!known) { warn(where + ": '" + k + "' is not something a profile can set, ignored"); continue; }
			v = maps\mp\gametypes\_codbots_skill::value(k, v, where); if(!isDefined(v)) continue;
		}
		if(!good) { warn(where + ": '" + v + "' is not a valid " + k + ", ignored"); continue; }
		if(k == "team" && maps\mp\gametypes\_codbots_match::swapped()) v = maps\mp\gametypes\_codbots_match::otherSide(v);
		p[k] = v;
	}
	return p;
}
// By full name, or by the start of it if only one profile fits. 0 if there is none.
profileNamed(name)
{
	name = maps\mp\gametypes\_codbots_match::lower(name); part = 0; hits = 0;
	for(n = 1; n <= 16; n++)
	{
		if(getCvar("codbots_profile" + n) == "") continue; p = profile(n); x = maps\mp\gametypes\_codbots_match::lower(p["name"]); if(x == name) return n;
		if(x.size <= name.size) continue; same = true; for(k = 0; k < name.size; k++) if(x[k] != name[k]) { same = false; break; }
		if(same) { part = n; hits++; }
	}
	if(hits == 1) return part; return 0;
}
// Something was changed: forget the mistakes told so far and look again, so that the list shows what is wrong now and nothing else.
recheck()
{
	level.cb_warned = []; level.cb_notes = []; level.cb_version++; // the bots read difficulty and fine tuning again themselves
	for(n = 1; n <= 16; n++) profile(n);
	if(!level.cb_ffa) { targets("axis"); targets("allies"); }
}
// Pick up changes the host makes to a profile while its bot is playing. A new name waits until the bot next joins.
watchProfiles()
{
	for(n = 1; n <= 16; n++) was[n] = getCvar("codbots_profile" + n);
	for(;;)
	{
		wait 1;
		for(n = 1; n <= 16; n++)
		{
			t = getCvar("codbots_profile" + n); if(t == was[n]) continue; was[n] = t; recheck(); b = bots();
			for(i = 0; i < b.size; i++) if(b[i].cb_profileno == n && t != "") { maps\mp\gametypes\_codbots::describe(b[i], n, b[i].cb_keepweapon); tm = maps\mp\gametypes\_codbots_match::teamOf(b[i]); if(tm != "none") b[i] equip(tm); else b[i].cb_role = "rifleman"; b[i].cb_ver = 0; say("profile changed;" + b[i].name); }
		}
	}
}
// The next profile nobody is using that fits this team ("auto" fits any).
unusedProfile(team)
{
	for(n = 1; n <= 16; n++)
	{
		used = false; b = bots(); for(i = 0; i < b.size; i++) if(isDefined(b[i].cb_profileno) && b[i].cb_profileno == n) used = true;
		if(used) continue; p = profile(n); if(!isDefined(p)) continue;
		if(isDefined(p["team"]) && team != "auto" && p["team"] != team) continue;
		return n;
	}
	return 0;
}
bots()
{
	out = []; for(s = 0; s < 64; s++) if(isDefined(level.codbots[s]) && isPlayer(level.codbots[s])) out[out.size] = level.codbots[s];
	return out;
}
nationOf(team) { return game[team]; }
smallerTeam()
{
	if(level.cb_bel) return "axis";
	p = getEntArray("player", "classname"); ax = 0; al = 0;
	for(i = 0; i < p.size; i++)
	{
		t = p[i].pers["team"]; if(isDefined(p[i].cb_joining)) t = p[i].cb_joining;
		if(isDefined(t)) { if(t == "axis") ax++; if(t == "allies") al++; }
	}
	if(ax < al) return "axis"; if(al < ax) return "allies"; if(randomInt(2) == 0) return "axis"; return "allies";
}
freeName(team)
{
	list = level.cb_names[nationOf(team)]; if(!isDefined(list)) list = level.cb_names["american"];
	// not the first name of a profile either: with an Otto next to Otto Krause, "codbots_remove Otto" would take the wrong one
	first = []; for(i = 1; i <= 16; i++) { w = maps\mp\gametypes\_codbots_skill::split(getCvar("codbots_profile" + i), " "); if(w.size > 0) first[first.size] = w[0]; }
	p = getEntArray("player", "classname"); start = randomInt(list.size);
	for(k = 0; k < list.size; k++)
	{
		n = list[(start + k) % list.size]; taken = false; for(i = 0; i < first.size; i++) if(first[i] == n) taken = true;
		for(i = 0; i < p.size; i++) if(p[i].name == n) taken = true;
		if(!taken) return n;
	}
	return "Bot " + randomInt(1000);
}

// ---- roles ----
// Share of each role wanted on this team, adding up to 1.
targets(team)
{
	text = getCvar("codbots_roles_" + team); if(level.cb_ffa) text = ""; from = "codbots_roles_" + team;
	if(text == "") { text = getCvar("codbots_roles"); from = "codbots_roles"; }
	if(text != "") { t = recent(text, from); if(isDefined(t)) return t; }
	key = getCvar("mapname"); if(level.cb_ffa) key = "dm"; if(!isDefined(level.cb_auto[key])) key = "default";
	return recent(level.cb_auto[key], "automatic");
}
// Reading the text takes a while, and at the start of a round all bots ask at once.
recent(text, from) { if(isDefined(level.cb_read) && isDefined(level.cb_read[text])) return level.cb_read[text]; t = readTargets(text, from); if(isDefined(t)) level.cb_read[text] = t; return t; }
readTargets(text, from)
{
	for(i = 0; i < level.cb_roles.size; i++) t[level.cb_roles[i]] = 0;
	flat = ""; for(i = 0; i < text.size; i++) { c = text[i]; if(c == "=" || c == ",") c = " "; flat = flat + c; }
	w = maps\mp\gametypes\_codbots_skill::split(flat, " "); sum = 0;
	for(i = 0; i + 1 < w.size; i = i + 2)
	{
		if(!isRole(w[i]) || !(maps\mp\gametypes\_codbots_skill::isNumber(w[i + 1]))) { warn(from + ": cannot read '" + w[i] + " " + w[i + 1] + "', using automatic roles"); return undefined; }
		v = maps\mp\gametypes\_codbots_skill::number(w[i + 1]); t[w[i]] = t[w[i]] + v; sum = sum + v;
	}
	if(sum <= 0) return undefined;
	for(i = 0; i < level.cb_roles.size; i++) t[level.cb_roles[i]] = t[level.cb_roles[i]] / sum;
	return t;
}
// How far the team is short of each role. Bots with a role chosen by the host count like any other.
shortage(team, except)
{
	t = targets(team); b = bots(); n = 1;
	for(i = 0; i < level.cb_roles.size; i++) have[level.cb_roles[i]] = 0;
	for(i = 0; i < b.size; i++)
	{
		if(b[i] == except || !isDefined(b[i].cb_role) || !isDefined(b[i].cb_team) || b[i].cb_team != team) continue;
		have[b[i].cb_role]++; n++;
	}
	for(i = 0; i < level.cb_roles.size; i++) { r = level.cb_roles[i]; out[r] = t[r] * n - have[r]; }
	return out;
}
neededRole(team, except)
{
	s = shortage(team, except); best = "rifleman"; bv = 0 - 1000;
	for(i = 0; i < level.cb_roles.size; i++) if(s[level.cb_roles[i]] > bv + 0.001) { best = level.cb_roles[i]; bv = s[best]; }
	return best;
}
roleOf(weapon, nation)
{
	for(i = 0; i < level.cb_roles.size; i++) { l = level.cb_arm[nation][level.cb_roles[i]]; for(k = 0; k < l.size; k++) if(l[k] == weapon) return level.cb_roles[i]; }
	return "rifleman";
}

// ---- weapons ----
// A legal weapon for this role on this team. Notes on self.cb_note why it is not the first choice, if it is not.
pickWeapon(team, role, wish)
{
	nation = nationOf(team); self.cb_note = undefined; own = false;
	if(isDefined(wish))
	{
		own = ownWeapon(wish, nation);
		if(own && isAllowed(wish)) return wish;
		if(own) self.cb_note = wish + " is not allowed on this server"; else self.cb_note = wish + " is not a " + nation + " weapon";
	}
	w = firstAllowed(nation, role); if(isDefined(w)) return w;
	first = level.cb_arm[nation][role][0]; if(!isDefined(self.cb_note)) self.cb_note = first + " is not allowed on this server";
	next = maps\mp\gametypes\_codbots_skill::split(level.cb_next[role], " ");
	for(i = 0; i < next.size; i++) { w = firstAllowed(nation, next[i]); if(isDefined(w)) return w; }
	return undefined;
}
firstAllowed(nation, role) { l = level.cb_arm[nation][role]; for(i = 0; i < l.size; i++) if(isAllowed(l[i])) return l[i]; return undefined; }

// Give the bot a role and weapon for the team it is on now.
equip(team)
{
	wish = undefined; self.cb_team = team;
	if(isDefined(self.cb_profile)) { if(isDefined(self.cb_profile["weapon"])) wish = self.cb_profile["weapon"]; }
	if(isDefined(self.cb_rolefixed)) self.cb_role = self.cb_rolefixed;
	else self.cb_role = neededRole(team, self);
	if(isDefined(wish) && !(isDefined(self.cb_profile["role"]))) self.cb_role = roleOf(wish, nationOf(team));
	w = self pickWeapon(team, self.cb_role, wish);
	if(!isDefined(w)) { warn("no weapon is allowed for " + team + ", " + self.name + " cannot spawn"); self.cb_weapon = undefined; return; }
	if(isDefined(self.cb_note)) say("substitute;" + self.name + ";" + self.cb_role + ";" + self.cb_note + ";using " + w);
	self.cb_weapon = w; if((level.cb_rounds || level.cb_bel) && !isDefined(self.cb_note)) { self.pers["cb_role_" + team] = self.cb_role; self.pers["cb_weapon_" + team] = w; if(level.cb_rounds) self otherHalf(maps\mp\gametypes\_codbots_match::otherSide(team)); }
}
// If AWE swaps the teams after a round, have a weapon ready for the other side. Otherwise nobody would have one when the next round
// begins, and the game would stop that round as soon as the first ones have chosen.
otherHalf(team)
{
	if(isDefined(self.pers["cb_role_" + team]) || !isDefined(level.awe_teamswap) || !level.awe_teamswap) return;
	w = self pickWeapon(team, self.cb_role, undefined); if(!isDefined(w) || isDefined(self.cb_note)) { self.cb_note = undefined; return; }
	self.pers["cb_role_" + team] = self.cb_role; self.pers["cb_weapon_" + team] = w; if(team == "axis") self.pers["awe_axisweapon"] = w; else self.pers["awe_alliedweapon"] = w;
}
// In modes with rounds, and in Behind Enemy Lines: the same role and weapon as in the round before, also after going to the other side and back.
recall(team)
{
	r = self.pers["cb_role_" + team]; w = self.pers["cb_weapon_" + team]; if(!isDefined(r) || !isDefined(w) || !isAllowed(w)) return false;
	if(isDefined(self.cb_rolefixed) && self.cb_rolefixed != r) return false; if(isDefined(self.cb_profile) && isDefined(self.cb_profile["weapon"]) && self.cb_profile["weapon"] != w && ownWeapon(self.cb_profile["weapon"], nationOf(team))) return false;
	self.cb_team = team; self.cb_role = r; self.cb_weapon = w; self.cb_note = undefined; return true;
}
// Keeps role and weapon right for the whole match: first join, team changes of any kind, new server limits, new targets.
armory()
{
	self endon("disconnect"); lives = -1;
	for(;;)
	{
		wait 0.2; team = self.pers["team"];
		if(!isDefined(team) || (team != "axis" && team != "allies")) continue;
		if(!isDefined(self.cb_team) || self.cb_team != team || !isDefined(self.cb_weapon)) { if(!(level.cb_rounds || level.cb_bel) || !(self recall(team))) self equip(team); self.cb_ver = 0; }
		else if(!isAllowed(self.cb_weapon) || self betterNow(team)) { self equip(team); self.cb_ver = 0; } // limits tightened, or lifted again
		else if(lives != self.deaths && !isDefined(self.cb_rolefixed) && !(isDefined(self.cb_profile) && isDefined(self.cb_profile["weapon"])))
		{
			// once per life: change role if the team now has one too many of ours and is short of another
			lives = self.deaths; s = shortage(team, self); r = neededRole(team, self);
			if(r != self.cb_role && s[self.cb_role] < 0.25 && s[r] > 0.75) { self equip(team); self.cb_ver = 0; }
		}
		// AWE's second weapon menu listens for the same message, so wait until it is closed
		if(isDefined(self.cb_weapon) && !isDefined(self.awe_weaponselectmsg) && (!isDefined(self.pers["weapon"]) || self.pers["weapon"] != self.cb_weapon) && (!level.cb_bel || self maps\mp\gametypes\_codbots_bel::wantsWeapon(team)))
			self notify("menuresponse", game["menu_weapon_" + team], self.cb_weapon);
	}
}
// Carrying a substitute although the first choice is allowed again?
betterNow(team)
{
	if(!isDefined(self.cb_note)) return false;
	if(isDefined(self.cb_profile) && isDefined(self.cb_profile["weapon"])) first = self.cb_profile["weapon"]; else first = firstAllowed(nationOf(team), self.cb_role);
	return (isDefined(first) && first != self.cb_weapon && isAllowed(first) && ownWeapon(first, nationOf(team)));
}
ownWeapon(w, nation) { for(i = 0; i < level.cb_roles.size; i++) { l = level.cb_arm[nation][level.cb_roles[i]]; for(k = 0; k < l.size; k++) if(l[k] == w) return true; } return false; }
// AWE can force one weapon on everyone. The bot plays with what it is given; the host is told once.
checkIssued()
{
	if(!isDefined(level.awe_primaryweapon) || !isDefined(self.cb_weapon)) return; nation = nationOf(self.pers["team"]);
	forced = level.awe_primaryweapon["default"]; if(isDefined(level.awe_primaryweapon[nation]) && level.awe_primaryweapon[nation] != "") forced = level.awe_primaryweapon[nation];
	if(isDefined(forced) && forced != "" && forced != self.cb_weapon) warn("AWE gives every " + nation + " player " + forced + ", so roles there do not change the main weapon");
}
// A personality for bots the host did not describe. Leaves accuracy and reaction alone, so the preset still means something.
randomMood() { r = randomInt(100); if(r < 50) return "steady"; if(r < 68) return "rusher"; if(r < 86) return "careful"; return "grenadier"; }
