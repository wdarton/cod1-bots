// CodBots match manager: how many bots there are, which team they are on, and what the host is told about it.
//
// How many (the last one set wins, blank means unused):
//   codbots_fill 8              keep 8 players in the match, counting people; bots make up the difference
//   codbots_count 7             always 7 bots, however many people there are
//   codbots_axis 8 / codbots_allies 0    bots per team
// By hand (changes the number above, so it lasts):
//   codbots_add 2 | codbots_add 2axis | codbots_add Otto | codbots_add "Otto Krause"
//   codbots_remove 2 | 2axis | axis | all | Otto | slot3
// Rules:
//   codbots_reserve 1           slots always kept open for people
//   codbots_balance             1 on, 0 off, blank: as the server's own scr_teambalance says
//   codbots_balance_max         largest difference between the teams, blank: scr_teambalance, or 1
//   codbots_move_humans 0       whether balancing may move people
//   codbots_lock                bots that must stay on their team: all, axis, allies, or names separated by commas
// Reading:
//   codbots_status, codbots_bots, codbots_problems   type the name to see it; always up to date
//   codbots_answer              what the last command replied, for hosts who use rcon
//   codbots_report 1            prints everything to the host's console         codbots_help 1   prints the commands
//
// Order of priority: slots and server rules > locks and protected people > balancing > counts per team > profiles.
init()
{
	g = getCvar("g_gametype"); level.cb_ffa = (g == "dm"); level.cb_rounds = (g == "sd" || g == "re"); level.cb_bel = (g == "bel"); // asked for by the threads started below
	def("codbots_fill", ""); def("codbots_count", ""); def("codbots_axis", ""); def("codbots_allies", "");
	def("codbots_reserve", "1"); def("codbots_balance", ""); def("codbots_balance_max", ""); def("codbots_move_humans", "0"); def("codbots_lock", "");
	def("codbots_updates", "40"); if(getCvar("codbots_fps_before") == "") setCvar("codbots_fps_before", getCvarInt("sv_fps")); setRate();
	def("codbots_report", "0"); def("codbots_help", "0"); def("codbots_server_balance", "0"); setCvar("codbots_kick", "0"); setCvar("codbots_print", ""); setCvar("codbots_remove", "");
	n = split("codbots_status codbots_bots codbots_problems", " "); for(i = 0; i < n.size; i++) if(getCvar(n[i]) == "") setCvar(n[i], "");
	setCvar("codbots_version", "2.0");
	level.cb_answer = ""; if(getCvar("codbots_answer") == "") setCvar("codbots_answer", "");
	level.cb_start = getTime(); level.cb_queue = []; level.cb_leaving = []; level.cb_out = []; level.cb_problem = []; level.cb_told = []; level.cb_notes = [];
	level.cb_nextadd = 0; level.cb_nextmove = 0; level.cb_uneven = 0; level.cb_ready = false; level.cb_mode = "none"; level.cb_want = 0; level.cb_last = []; level.cb_balance = false; level.cb_limit = 1; level.cb_lockall = false; level.cb_lockname = []; level.cb_lockteam["axis"] = false; level.cb_lockteam["allies"] = false;
	level thread speak();
	level thread holdServerBalance();
}
def(name, value) { if(getCvar(name) == "") setCvar(name, value); }
split(s, c) { return maps\mp\gametypes\_codbots_skill::split(s, c); }
isNumber(s) { return maps\mp\gametypes\_codbots_skill::isNumber(s); }
number(s) { return (int)maps\mp\gametypes\_codbots_skill::number(s); }
jot(msg) { logPrint("CODBOTS;" + msg + "\n"); }
s(n, one, many) { if(n == 1) return n + " " + one; return n + " " + many; }

// ---- talking to the host ----
// Goes to the host's console, never to other players' screens. One line per frame.
tell(msg)
{
	level.cb_out[level.cb_out.size] = msg; if(isDefined(level.cb_answerfull)) return;
	if(level.cb_answer.size + msg.size >= 850) { level.cb_answer = level.cb_answer + " | ... and more: see codbots_bots and codbots_problems"; level.cb_answerfull = true; return; }
	if(level.cb_answer != "") level.cb_answer = level.cb_answer + " | "; level.cb_answer = level.cb_answer + msg;
}
speak()
{
	for(;;)
	{
		if(level.cb_out.size > 0)
		{
			l = level.cb_out; level.cb_out = []; h = listenHost();
			for(i = 0; i < l.size; i++)
			{
				if(getCvarInt("codbots_native") >= 2) setCvar("codbots_print", "CodBots: " + l[i]);
				if(isDefined(h) && l.size < 4) h iPrintLn("^3CodBots:^7 " + l[i]);
				wait 0.1;
			}
		}
		wait 0.05;
	}
}
listenHost()
{
	if(getCvarInt("dedicated") > 0) return undefined; p = getEntArray("player", "classname");
	for(i = 0; i < p.size; i++) if(p[i] getEntityNumber() == 0 && isPerson(p[i])) return p[i];
	return undefined;
}
// Something the host asked for cannot be done as asked. Told once, listed for as long as it is true.
problem(msg) { level.cb_problem[level.cb_problem.size] = msg; }
// How often a second the server moves everyone and tells the players about it. The game's own rate is 20; at 40 movement looks
// smoother. Other rates do not fit the game's scripts, which work in steps of 1/20 second. 0 or blank: the server's own sv_fps.
setRate()
{
	w = getCvar("codbots_updates"); own = (w == "" || w == "0"); if(own) w = getCvar("codbots_fps_before");
	if(!own && w != "20" && w != "40") { if(isDefined(level.cb_problem)) problem("codbots_updates '" + w + "' should be 40, 20, or 0 for the server's own sv_fps, so it stays at " + getCvarInt("sv_fps")); return; }
	if(w != "" && getCvar("sv_fps") != w) setCvar("sv_fps", w);
}
// A message about a mistake in a setting. Stays in the list until the settings change.
note(msg) { level.cb_notes[level.cb_notes.size] = msg; if(toldBefore(msg)) return; jot("warning;" + msg); tell(msg); }

// ---- who is here ----
isPerson(p) { return maps\mp\gametypes\_codbots_skill::isHuman(p); }
isOurs(p) { n = p getEntityNumber(); return (isDefined(level.codbots[n]) && level.codbots[n] == p); }
teamOf(p)
{
	if(isDefined(p.cb_joining)) return p.cb_joining;
	if(isDefined(p.pers["team"]) && (p.pers["team"] == "axis" || p.pers["team"] == "allies")) return p.pers["team"];
	return "none";
}
countAll()
{
	c["people"] = 0; c["playing"] = 0; c["bots"] = 0; c["others"] = 0; c["axis"] = 0; c["allies"] = 0; c["people_axis"] = 0; c["people_allies"] = 0; c["bots_axis"] = 0; c["bots_allies"] = 0; c["none"] = 0; c["people_none"] = 0; c["bots_none"] = 0; c["leaving"] = 0;
	p = getEntArray("player", "classname"); now = getTime();
	for(i = 0; i < p.size; i++)
	{
		t = teamOf(p[i]);
		if(isOurs(p[i])) { if(isDefined(p[i].cb_leaving)) { c["leaving"]++; continue; } c["bots"]++; c["bots_" + t]++; c[t]++; continue; }
		if(!isPerson(p[i])) { c["others"]++; c[t]++; continue; } // test players from elsewhere
		if(!isDefined(p[i].cb_seen)) p[i].cb_seen = now;
		c["people"]++; c["people_" + t]++; c[t]++;
		// someone who has just arrived is about to pick a team, so make room at once; after 45 seconds they are watching
		if(t != "none") { p[i].cb_played = true; c["playing"]++; } else if(!isDefined(p[i].cb_played) && now - p[i].cb_seen < 45000) c["playing"]++;
	}
	return c;
}

// ---- settings ----
// A whole number from a setting: -1 if blank. Nonsense counts as blank and is explained.
readCount(name, top)
{
	v = getCvar(name); if(v == "") return -1;
	if(!isNumber(v)) { if(v[0] == "-") problem(name + " '" + v + "' cannot be less than 0, so it is ignored"); else problem(name + " '" + v + "' is not a number, so it is ignored"); return -1; }
	n = number(v); if(n > top) { problem(name + " " + v + " is more than " + top + ", using " + top); n = top; }
	return n;
}
// Which setting decides the number of bots. When the host sets another one, the older ones are cleared, so what is
// shown is what is in force.
chooseMode()
{
	n = modes();
	for(i = 0; i < n.size; i++)
	{
		v = getCvar(n[i]); if(!isDefined(level.cb_last[n[i]])) { level.cb_last[n[i]] = v; continue; }
		if(level.cb_last[n[i]] == v) continue; level.cb_last[n[i]] = v; if(v == "") continue;
		if(!isNumber(v)) continue;
		team = (n[i] == "codbots_axis" || n[i] == "codbots_allies"); cleared = "";
		for(k = 0; k < n.size; k++)
		{
			if(k == i || getCvar(n[k]) == "" || (team && (n[k] == "codbots_axis" || n[k] == "codbots_allies"))) continue;
			cleared = cleared + " " + n[k]; setCvar(n[k], ""); level.cb_last[n[k]] = "";
		}
		if(cleared != "") tell(n[i] + " " + v + " now decides the number of bots. Cleared:" + cleared);
	}
}
modes() { return split("codbots_fill codbots_count codbots_axis codbots_allies", " "); }
setMode(name, v) { setCvar(name, v); level.cb_last[name] = "" + v; }
readMode()
{
	fill = readCount("codbots_fill", 64); count = readCount("codbots_count", 64); ax = readCount("codbots_axis", 64); al = readCount("codbots_allies", 64);
	level.cb_fill = fill; level.cb_count = count; level.cb_teamcount["axis"] = ax; level.cb_teamcount["allies"] = al; used = "none";
	if(ax >= 0 || al >= 0)
	{
		used = "teams"; if(ax < 0) level.cb_teamcount["axis"] = 0; if(al < 0) level.cb_teamcount["allies"] = 0;
		if(count >= 0) problem("codbots_count is ignored because codbots_axis or codbots_allies is set"); if(fill >= 0) problem("codbots_fill is ignored because codbots_axis or codbots_allies is set");
	}
	else if(count >= 0) { used = "count"; if(fill >= 0) problem("codbots_fill is ignored because codbots_count is set"); }
	else if(fill >= 0) used = "fill";
	level.cb_mode = used;
}
hasTeams() { return !level.cb_ffa; }
// Teams of different sizes are part of Behind Enemy Lines, and round-based modes may only change between rounds.
mayBalance()
{
	if(!hasTeams() || level.cb_bel) return false;
	if(level.cb_rounds) return ((isDefined(level.roundended) && level.roundended && !level.mapended) || !game["matchstarted"]); // the seconds between two rounds, when nobody loses a life by it
	return true;
}
readBalance()
{
	b = getCvar("codbots_balance"); srv = getCvarInt("codbots_server_balance"); level.cb_balance = false; level.cb_limit = 1; level.cb_balancefrom = "codbots_balance";
	if(b == "") { level.cb_balance = (srv > 0); level.cb_balancefrom = "the server's scr_teambalance"; if(srv > 0) level.cb_limit = srv; }
	else if(b == "1" || b == "0") level.cb_balance = (b == "1");
	else problem("codbots_balance '" + b + "' should be 1, 0 or blank, so balancing is off");
	m = readCount("codbots_balance_max", 32); if(m >= 0) level.cb_limit = m;
	setRate();
	mv = getCvar("codbots_move_humans"); level.cb_movepeople = (mv == "1"); if(mv != "0" && mv != "1" && mv != "") problem("codbots_move_humans '" + mv + "' should be 1 or 0, so people are not moved");
	if(level.cb_balance && getCvar("g_gametype") == "dm") problem("Deathmatch has no teams, so balancing does nothing"); 
	if(level.cb_bel) belProblems();
}
// Who hunts and who is hunted is for the game to decide. Settings that name a side cannot do what they say here.
belProblems()
{
	why = "in Behind Enemy Lines the game decides who is on which side";
	if(getCvar("codbots_balance") == "1") problem("Behind Enemy Lines uses uneven teams on purpose, so balancing is off");
	if(level.cb_mode == "teams") problem(why + ", so only the total of codbots_axis and codbots_allies counts");
	t = getCvar("codbots_team"); if(t == "axis" || t == "allies") problem(why + ", so codbots_team is ignored");
	l = getCvar("codbots_lock"); if(l != "" && l != "none" && l != "0") problem(why + ", so codbots_lock is ignored");
}
// The server's own balancing knows nothing of locked bots and protected people and would undo what is done here.
// While there are bots, or codbots_balance is set, it is switched off, and its limit is used instead. It gets its setting back when they are gone.
holdServerBalance()
{
	for(;;)
	{
		v = getCvarInt("scr_teambalance"); b = bots(); wanted = (level.cb_want > 0 || b.size > 0 || getCvar("codbots_balance") != "") && hasTeams();
		if(wanted && v > 0)
		{
			setCvar("codbots_server_balance", v); setCvar("scr_teambalance", "0"); level.teambalance = 0; level.cb_held = true;
			jot("balance;took over from the server;limit " + v); tell("team balancing is now done by CodBots with the server's limit of " + v + " (scr_teambalance), so that locks are respected");
		}
		else if(!wanted && level.cb_ready && getCvarInt("codbots_server_balance") > 0 && v == 0)
		{
			setCvar("scr_teambalance", getCvar("codbots_server_balance")); setCvar("codbots_server_balance", "0"); jot("balance;given back to the server");
		}
		wait 0.05;
	}
}
bots() { return maps\mp\gametypes\_codbots_roster::bots(); }

// ---- locks ----
lower(s)
{
	up = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"; lo = "abcdefghijklmnopqrstuvwxyz"; o = "";
	for(i = 0; i < s.size; i++) { c = s[i]; if(c == "^" && i + 1 < s.size) { i++; continue; } for(k = 0; k < 26; k++) if(up[k] == c) { c = lo[k]; break; } o = o + c; }
	return o;
}
trim(s)
{
	a = 0; b = s.size - 1; while(a <= b && s[a] == " ") a++; while(b >= a && s[b] == " ") b--;
	o = ""; for(i = a; i <= b; i++) o = o + s[i]; return o;
}
readLocks()
{
	t = getCvar("codbots_lock"); level.cb_lockall = false; level.cb_lockteam["axis"] = false; level.cb_lockteam["allies"] = false; level.cb_lockname = [];
	if(t == "" || t == "none" || t == "0") return;
	l = split(t, ",");
	for(i = 0; i < l.size; i++)
	{
		w = lower(trim(l[i])); if(w == "") continue;
		if(w == "all" || w == "1") level.cb_lockall = true; else if(w == "axis" || w == "allies") level.cb_lockteam[w] = true;
		else { level.cb_lockname[level.cb_lockname.size] = w; b = bots(); hit = false; for(k = 0; k < b.size; k++) if(lower(b[k].name) == w) hit = true; if(!hit && level.cb_ready) problem("codbots_lock: there is no bot called '" + trim(l[i]) + "' right now"); }
	}
}
// Is this bot tied to the team it is on? Remembers which team that was, so it can be brought back.
isLocked(b)
{
	y = level.cb_lockall; t = teamOf(b); if(isDefined(b.cb_lockedto)) t = b.cb_lockedto;
	if(!y && t != "none" && level.cb_lockteam[t]) y = true;
	if(!y) { n = lower(b.name); for(i = 0; i < level.cb_lockname.size; i++) if(level.cb_lockname[i] == n) y = true; }
	if(!y && isDefined(b.cb_profile) && isDefined(b.cb_profile["lock"]) && b.cb_profile["lock"] == "yes") y = true;
	if(!y) b.cb_lockedto = undefined; else if(!isDefined(b.cb_lockedto) && t != "none") b.cb_lockedto = t;
	return y;
}

// ---- commands ----
commands()
{
	level.cb_answer = ""; level.cb_answerfull = undefined;
	a = getCvar("codbots_add"); if(a != "" && a != "0") { setCvar("codbots_add", "0"); doAdd(a); }
	r = getCvar("codbots_remove"); if(r != "" && r != "0") { setCvar("codbots_remove", ""); doRemove(r); }
	if(getCvar("codbots_report") != "0") { setCvar("codbots_report", "0"); report(); }
	if(getCvar("codbots_help") != "0") { setCvar("codbots_help", "0"); help(); }
	if(level.cb_answer != "") setCvar("codbots_answer", level.cb_answer);
}
// "2", "2 axis", "axis", "Otto Krause", "Otto Krause axis", "slot 3". The game's console passes on only the first word
// of a line unless it is in quotes, so the same also works in one piece: 2axis, 2,axis, slot3, Otto_Krause.
apart(text)
{
	o = ""; for(i = 0; i < text.size; i++) { c = text[i]; if(c == "," || c == "_") c = " "; o = o + c; }
	w = split(o, " "); out = []; k[0] = "axis"; k[1] = "allies"; k[2] = "slot";
	for(i = 0; i < w.size; i++)
	{
		x = lower(w[i]); hit = false;
		for(n = 0; n < 3 && !hit; n++)
		{
			a = k[n]; if(x.size <= a.size) continue; d = x.size - a.size; front = true; back = true;
			for(m = 0; m < a.size; m++) { if(x[m] != a[m]) front = false; if(x[m + d] != a[m]) back = false; }
			num = ""; if(front) for(m = a.size; m < x.size; m++) num = num + x[m]; else if(back) for(m = 0; m < d; m++) num = num + x[m];
			if((front || back) && isNumber(num)) { if(a == "slot") { out[out.size] = a; out[out.size] = num; } else { out[out.size] = num; out[out.size] = a; } hit = true; }
		}
		if(!hit) out[out.size] = w[i];
	}
	return out;
}
parse(text)
{
	w = apart(text); q["n"] = 0; q["team"] = ""; q["name"] = ""; q["bad"] = false; q["slot"] = -1;
	for(i = 0; i < w.size; i++)
	{
		x = lower(w[i]);
		if(x == "slot" && i + 1 < w.size && isNumber(w[i + 1])) { q["slot"] = number(w[i + 1]); i++; }
		else if(isNumber(w[i]) && q["n"] == 0 && q["name"] == "") q["n"] = number(w[i]);
		else if(x == "axis" || x == "allies") q["team"] = x;
		else if(w[i][0] == "-") q["bad"] = true;
		else { if(q["name"] != "") q["name"] = q["name"] + " "; q["name"] = q["name"] + w[i]; }
	}
	if(q["n"] > 0 && q["name"] != "") q["bad"] = true;
	return q;
}
doAdd(text)
{
	q = parse(text); if(q["n"] > 64) { tell("codbots_add '" + text + "' is too many, 64 is the most"); jot("add;refused;" + text); return; }
	if(q["bad"] || q["slot"] >= 0) { tell("codbots_add '" + text + "' not understood. Use a number, a team, or a name: codbots_add 2, codbots_add 2axis, codbots_add Otto"); jot("add;refused;" + text); return; }
	n = q["n"]; if(n == 0) n = 1; free = room(); own = ""; 
	if(q["name"] != "" && maps\mp\gametypes\_codbots_roster::profileNamed(q["name"]) > 0) { p = maps\mp\gametypes\_codbots_roster::profile(maps\mp\gametypes\_codbots_roster::profileNamed(q["name"])); q["name"] = p["name"]; if(isDefined(p["team"])) own = p["team"]; }
	if(q["name"] != "" && isDefined(botNamed(q["name"]))) { tell(q["name"] + " is already playing"); jot("add;refused;" + text + ";already playing"); return; }
	for(i = 0; i < n; i++) { r["team"] = q["team"]; r["name"] = q["name"]; level.cb_queue[level.cb_queue.size] = r; }
	t = q["team"]; c = countAll(); base = c["bots"];
	if(level.cb_mode == "fill") { if(level.cb_fill < c["playing"] + c["bots"]) level.cb_fill = c["playing"] + c["bots"]; setMode("codbots_fill", level.cb_fill + n); what = "codbots_fill is now " + getCvar("codbots_fill"); }
	else if(level.cb_mode == "teams")
	{
		// to the team that was named, the one new bots go to, or whichever will be smaller, one after the other
		if(t == "") t = own; if(t == "") { w = getCvar("codbots_team"); if(w == "axis" || w == "allies") t = w; }
		more["axis"] = 0; more["allies"] = 0;
		for(i = 0; i < n; i++) { x = t; if(x == "") { x = "axis"; if(level.cb_teamcount["axis"] + c["people_axis"] + more["axis"] > level.cb_teamcount["allies"] + c["people_allies"] + more["allies"]) x = "allies"; } more[x]++; }
		what = ""; if(more["axis"] > 0) { setMode("codbots_axis", level.cb_teamcount["axis"] + more["axis"]); what = "codbots_axis is now " + getCvar("codbots_axis"); }
		if(more["allies"] > 0) { setMode("codbots_allies", level.cb_teamcount["allies"] + more["allies"]); if(what != "") what = what + ", "; what = what + "codbots_allies is now " + getCvar("codbots_allies"); }
	}
	else { if(level.cb_mode == "count") base = level.cb_count; setMode("codbots_count", base + n); what = "codbots_count is now " + getCvar("codbots_count"); }
	jot("add;" + text + ";" + what);
	if(free < n) tell("room for " + free + " of " + s(n, "bot", "bots") + " right now: " + roomText(c) + ". " + what + ", the rest join when there is room"); else tell("adding " + s(n, "bot", "bots") + ". " + what);
}
doRemove(text)
{
	q = parse(text); if(q["bad"]) { tell("codbots_remove '" + text + "' not understood. Use a number, a team, a name, slot3 or all"); jot("remove;refused;" + text); return; }
	b = bots(); gone = [];
	if(q["slot"] >= 0)
	{
		x = level.codbots[q["slot"]];
		if(!isDefined(x)) { p = getEntArray("player", "classname"); who = "nobody is in it"; for(i = 0; i < p.size; i++) if(p[i] getEntityNumber() == q["slot"]) who = p[i].name + " is a person"; tell("slot " + q["slot"] + " has no bot (" + who + "), so nothing was removed"); jot("remove;refused;" + text + ";" + who); return; }
		gone[0] = x;
	}
	else if(q["name"] != "" && lower(q["name"]) != "all")
	{
		x = botNamed(q["name"]);
		if(!isDefined(x))
		{
			p = getEntArray("player", "classname"); why = "no bot is called '" + q["name"] + "'"; for(i = 0; i < p.size; i++) if(isPerson(p[i]) && lower(p[i].name) == lower(q["name"])) why = p[i].name + " is a person, not a bot (the game's own clientkick removes people)";
			tell(why + ", so nothing was removed"); jot("remove;refused;" + text + ";" + why); return;
		}
		gone[0] = x;
	}
	else
	{
		n = q["n"]; if(q["name"] != "" || n == 0) n = 64; if(q["name"] == "" && q["n"] == 0 && q["team"] == "") return;
		for(k = 0; k < n; k++) { x = leastNeeded(q["team"], gone); if(!isDefined(x)) break; gone[gone.size] = x; }
		if(gone.size == 0) { tell("there are no bots to remove"); jot("remove;nothing;" + text); return; }
	}
	names = ""; f = level.cb_fill; ct = level.cb_count; tc["axis"] = level.cb_teamcount["axis"]; tc["allies"] = level.cb_teamcount["allies"];
	// more asked for than there is room for: take that off first, or somebody else would come for each one who goes
	if(isDefined(level.cb_asked) && level.cb_asked > level.cb_want)
	{
		over = level.cb_asked - level.cb_want; f = f - over; ct = ct - over; c = countAll();
		while(over > 0 && (tc["axis"] > c["bots_axis"] || tc["allies"] > c["bots_allies"])) { x = "axis"; if(tc["allies"] - c["bots_allies"] > tc["axis"] - c["bots_axis"]) x = "allies"; tc[x]--; over--; }
	}
	for(i = 0; i < gone.size; i++)
	{
		if(i > 0) names = names + ", "; names = names + gone[i].name; t = teamOf(gone[i]); if(t != "none") tc[t]--; f--; ct--; sendAway(gone[i]);
	}
	level.cb_queue = []; all = (lower(q["name"]) == "all"); if(all) { f = 0; ct = 0; tc["axis"] = 0; tc["allies"] = 0; }
	if(f < 0) f = 0; if(ct < 0) ct = 0; if(tc["axis"] < 0) tc["axis"] = 0; if(tc["allies"] < 0) tc["allies"] = 0;
	what = "";
	if(level.cb_mode == "fill") { setMode("codbots_fill", f); what = "codbots_fill is now " + f; } else if(level.cb_mode == "count") { setMode("codbots_count", ct); what = "codbots_count is now " + ct; }
	else if(level.cb_mode == "teams") { setMode("codbots_axis", tc["axis"]); setMode("codbots_allies", tc["allies"]); what = "codbots_axis is now " + tc["axis"] + ", codbots_allies " + tc["allies"]; }
	jot("remove;" + text + ";" + names + ";" + what); tell("removed " + names + ". " + what);
}
// By full name, or by the start of it if only one bot fits.
botNamed(name)
{
	b = bots(); n = lower(name); part = undefined; hits = 0;
	for(i = 0; i < b.size; i++)
	{
		if(isDefined(b[i].cb_leaving)) continue; x = lower(b[i].name); if(x == n) return b[i];
		if(x.size > n.size) { same = true; for(k = 0; k < n.size; k++) if(x[k] != n[k]) { same = false; break; } if(same) { part = b[i]; hits++; } }
	}
	if(hits == 1) return part; return undefined;
}

// ---- adding and removing ----
// Free slots for bots: what is left after everyone here and the slots kept open for people.
room() { c = countAll(); return slotsForBots(c) - c["bots"]; }
slotsForBots(c)
{
	r = readReserve(); n = getCvarInt("sv_maxclients") - getCvarInt("sv_privateClients") - c["people"] - c["others"] - c["leaving"] - r; if(n < 0) n = 0; return n;
}
readReserve() { v = getCvar("codbots_reserve"); if(v == "" || !isNumber(v)) return 1; return number(v); }
roomText(c) { r = readReserve(); t = getCvarInt("sv_maxclients") + " slots, " + s(c["people"], "person", "people"); if(c["others"] > 0) t = t + ", " + c["others"] + " other test players"; if(getCvarInt("sv_privateClients") > 0) t = t + ", " + getCvar("sv_privateClients") + " private"; return t + ", " + r + " kept open"; }
sendAway(b)
{
	if(isDefined(b.cb_leaving)) return; b.cb_leaving = true; n = b getEntityNumber(); level.cb_leaving[n] = true; b thread leave(n);
}
leave(n)
{
	for(i = 0; i < 40 && isDefined(self) && isDefined(level.codbots[n]) && level.codbots[n] == self; i++)
	{
		if(getCvarInt("codbots_kick") == 0) setCvar("codbots_kick", n + 1); // several at once take turns
		wait 0.05;
	}
	wait 1; if(isDefined(self) && isDefined(level.codbots[n]) && level.codbots[n] == self) { self.cb_leaving = undefined; level.cb_leaving[n] = undefined; } // it did not work, so it still counts
}
// Who goes first: made-up bots before named profiles, the bigger team before the smaller, the dead before the living.
leastNeeded(team, except)
{
	b = bots(); c = countAll(); best = undefined; bv = -100000;
	for(i = 0; i < b.size; i++)
	{
		if(isDefined(b[i].cb_leaving)) continue; skip = false; for(k = 0; k < except.size; k++) if(except[k] == b[i]) skip = true; t = teamOf(b[i]); if(skip || (team != "" && t != team)) continue;
		v = 0; if(b[i].cb_profileno > 0) v = v - 100 + b[i].cb_profileno; if(t != "none" && hasTeams()) { o = "axis"; if(t == "axis") o = "allies"; v = v + (c[t] - c[o]) * 20; }
		if(b[i].sessionstate != "playing") v = v + 15; if(isLocked(b[i])) v = v - 40; if(isDefined(b[i].cb_joined)) v = v + (b[i].cb_joined - level.cb_start) * 0.00001;
		if(v > bv) { bv = v; best = b[i]; }
	}
	return best;
}
// Do the counts per team hold right now, or only their total? Balancing wins over them unless the bots are locked.
perTeam() { return (level.cb_mode == "teams" && hasTeams() && !level.cb_bel && (!level.cb_balance || level.cb_lockall)); }
// The team for the next bot, "" if there is no rule and the smaller one will do.
placeTeam(c)
{
	if(perTeam()) { a = level.cb_teamcount["axis"] - c["bots_axis"]; b = level.cb_teamcount["allies"] - c["bots_allies"]; if(a <= 0 && b <= 0) return ""; if(a >= b) return "axis"; return "allies"; }
	t = getCvar("codbots_team"); if(t == "axis" || t == "allies") return t;
	return "";
}
target(c)
{
	if(level.cb_mode == "fill") { n = level.cb_fill - c["playing"]; if(n < 0) n = 0; return n; }
	if(level.cb_mode == "count") return level.cb_count;
	if(level.cb_mode == "teams") return level.cb_teamcount["axis"] + level.cb_teamcount["allies"];
	return c["bots"]; // nothing asked for: leave whoever is there alone
}
population(now)
{
	c = countAll(); want = target(c); fits = slotsForBots(c); level.cb_asked = want; if(level.cb_mode == "none") { level.cb_want = 0; return; }
	if(want > fits)
	{
		problem("asked for " + s(want, "bot", "bots") + ", but there is room for " + fits + ": " + roomText(c)); want = fits;
	}
	level.cb_want = want;
	if(want > 0 && now - level.cb_start > 9000) // what this version does not cover, said plainly
	{
		if(!level.nav_ready) problem("bots know no routes on " + getCvar("mapname") + " yet, so they stay where they spawn. The 16 maps that came with the game are supported");
		g = getCvar("g_gametype"); if(g != "dm" && g != "tdm" && g != "hq" && g != "sd" && g != "re" && g != "bel") problem("bots fight in " + g + ", but do not know its objectives. The game's own modes are supported: dm, tdm, hq, sd, re and bel");
	}
	if(getCvarInt("codbots_native") > 0 && getCvarInt("codbots_native") < 3) problem("bots cannot walk: the CodBots game DLL is older than these scripts");
	if(getCvarInt("codbots_native") < 1) { if(want > c["bots"]) problem("no bots can join: the CodBots game DLL is not loaded"); return; }
	if(c["bots"] > want && getCvarInt("codbots_native") < 2) { problem("bots cannot be removed: the CodBots game DLL is older than these scripts"); return; }
	if(getCvarInt("scr_awe_bots") > 0) { problem("no bots are added while scr_awe_bots is on, because AWE would add its own as well"); return; }
	if(c["bots"] > want) { x = leastNeeded(surplusTeam(c), []); if(!isDefined(x)) x = leastNeeded("", []); if(isDefined(x)) { jot("fewer;" + x.name + ";" + c["bots"] + " bots, " + want + " wanted, " + c["playing"] + " people playing"); sendAway(x); } return; }
	if(c["bots"] < want && now >= level.cb_nextadd)
	{
		level.cb_nextadd = now + 400; if(!isDefined(bringIn(c))) { level.cb_nextadd = now + 2000; problem("the server did not accept another bot, trying again"); }
		return;
	}
	if(perTeam() && c["bots"] == want && now >= level.cb_nextmove && (!level.cb_rounds || mayBalance())) // right number, wrong side
	{
		t = surplusTeam(c); if(t == "") return;
		b = bots(); for(i = 0; i < b.size; i++) if(isLocked(b[i]) && isDefined(b[i].cb_lockedto) && teamOf(b[i]) != b[i].cb_lockedto) return; // moved by something else: balance() brings it back
		level.cb_nextmove = now + 700; o = "axis"; if(t == "axis") o = "allies";
		x = movable(t); if(isDefined(x)) sendTo(x, o, "codbots_" + o + " asks for " + level.cb_teamcount[o]); else { x = leastNeeded(t, []); if(isDefined(x)) sendAway(x); }
	}
}
surplusTeam(c)
{
	if(!perTeam()) return ""; if(c["bots_axis"] > level.cb_teamcount["axis"]) return "axis"; if(c["bots_allies"] > level.cb_teamcount["allies"]) return "allies"; return "";
}
bringIn(c)
{
	name = ""; team = "";
	if(level.cb_queue.size > 0) { r = level.cb_queue[0]; q = []; for(i = 1; i < level.cb_queue.size; i++) q[i - 1] = level.cb_queue[i]; level.cb_queue = q; name = r["name"]; team = r["team"]; }
	if(team == "") team = placeTeam(c);
	b = maps\mp\gametypes\_codbots::addNext(name, team, perTeam()); if(isDefined(b)) b.cb_joined = getTime(); return b;
}

// ---- teams ----
movable(team)
{
	b = bots(); best = undefined; bv = -1;
	for(i = 0; i < b.size; i++)
	{
		if(isDefined(b[i].cb_leaving) || isDefined(b[i].cb_joining) || teamOf(b[i]) != team || isLocked(b[i])) continue;
		v = 1; if(b[i].sessionstate != "playing") v = 10; if(!(b[i].cb_profileno > 0)) v = v + 3; if(v > bv) { bv = v; best = b[i]; }
	}
	return best;
}
sendTo(p, team, why)
{
	jot("move;" + p.name + ";to " + team + ";" + why); p maps\mp\gametypes\_teams::ChangeTeam(team);
	if(isDefined(p.codbot)) remember(p);
}
// What a map_restart needs to know about a bot.
remember(b) { t = teamOf(b); if(t != "none") setCvar("codbots_keep" + b getEntityNumber(), t + " " + b.cb_profileno + " " + b.cb_keepweapon); }
balance(now)
{
	level.cb_unmet = ""; b = bots();
	for(i = 0; i < b.size; i++) // bring back locked bots that something else has moved
	{
		if(!isLocked(b[i]) || isDefined(b[i].cb_joining) || isDefined(b[i].cb_leaving) || !isDefined(b[i].cb_lockedto) || teamOf(b[i]) == b[i].cb_lockedto || teamOf(b[i]) == "none" || !mayBalance()) continue;
		if(now >= level.cb_nextmove) { level.cb_nextmove = now + 500; sendTo(b[i], b[i].cb_lockedto, "locked to that team"); }
	}
	if(!level.cb_balance || !mayBalance()) { level.cb_uneven = 0; return; }
	c = countAll(); d = c["axis"] - c["allies"]; big = "axis"; small = "allies"; if(d < 0) { d = 0 - d; big = "allies"; small = "axis"; }
	limit = level.cb_limit; if(limit < 1 && (c["axis"] + c["allies"]) % 2 == 1) limit = 1; // an odd number cannot be split evenly
	if(d <= limit || d < 2) { level.cb_uneven = 0; return; }
	x = movable(big); person = undefined; if(!isDefined(x) && level.cb_movepeople) person = latestPerson(big);
	if(!isDefined(x) && !isDefined(person))
	{
		locked = 0; for(i = 0; i < b.size; i++) if(teamOf(b[i]) == big && isLocked(b[i])) locked++;
		why = ""; if(locked > 0) why = s(locked, "bot is", "bots are") + " locked to " + big; if(c["people_" + big] > 0) { if(why != "") why = why + " and "; why = why + s(c["people_" + big], "person there", "people there") + " may not be moved (codbots_move_humans 0)"; }
		if(why == "") why = "nobody there can be moved";
		problem("teams stay uneven, axis " + c["axis"] + " and allies " + c["allies"] + " with a limit of " + limit + ": " + why); level.cb_uneven = 0; return;
	}
	if(level.cb_uneven == 0) level.cb_uneven = now;
	if((now - level.cb_uneven < 3000 && !level.cb_rounds) || now < level.cb_nextmove) return; // not for a passing moment, and one at a time
	// better someone who is dead anyway, but do not wait for ever
	if(isDefined(x)) { if(x.sessionstate == "playing" && now - level.cb_uneven < 8000 && !level.cb_rounds) return; level.cb_nextmove = now + 700; sendTo(x, small, "axis " + c["axis"] + ", allies " + c["allies"] + ", limit " + limit); return; }
	level.cb_nextmove = now + 1500; tell("moving " + person.name + " to " + small + " to even the teams"); sendTo(person, small, "axis " + c["axis"] + ", allies " + c["allies"] + ", limit " + limit + ", no bot can be moved");
}
latestPerson(team)
{
	p = getEntArray("player", "classname"); best = undefined; bv = -1;
	for(i = 0; i < p.size; i++) { if(isOurs(p[i]) || !isPerson(p[i]) || teamOf(p[i]) != team) continue; v = 0; if(isDefined(p[i].pers["teamTime"])) v = p[i].pers["teamTime"]; if(v > bv) { bv = v; best = p[i]; } }
	return best;
}

// ---- the loop ----
run()
{
	level.cb_ready = true; n = 0;
	for(;;)
	{
		now = getTime(); level.cb_problem = []; r = getCvar("codbots_reserve");
		t = getCvar("codbots_team"); if(t != "axis" && t != "allies" && t != "auto" && t != "") problem("codbots_team '" + t + "' should be axis, allies or auto, so the smaller team is used");
		if(r != "" && !isNumber(r)) { if(r[0] == "-") problem("codbots_reserve '" + r + "' cannot be less than 0, so 1 slot is kept open"); else problem("codbots_reserve '" + r + "' is not a number, so 1 slot is kept open"); }
		onOff("codbots_voice"); onOff("codbots_adapt"); adaptLimits();
		chooseMode(); readMode(); readBalance(); readLocks(); commands(); chooseMode(); readMode2();
		population(now); balance(now); follow(); announce(); if(n % 4 == 0) publish(); n++;
		wait 0.25;
	}
}
// Settings that are 1 or 0. Anything else still counts as one of the two, and the host is told which.
onOff(name)
{
	v = getCvar(name); if(v == "" || v == "0" || v == "1") return;
	how = "0"; if(getCvarInt(name) > 0) how = "1"; problem(name + " '" + v + "' should be 1 or 0, so it counts as " + how);
}
adaptLimits()
{
	v = getCvar("codbots_adapt_range"); if(v != "" && (!isNumber(v) || getCvarFloat("codbots_adapt_range") > 80)) { u = "0"; if(getCvarFloat("codbots_adapt_range") > 80) u = "80"; problem("codbots_adapt_range '" + v + "' should be a number from 0 to 80, so " + u + " is used"); }
	v = getCvar("codbots_adapt_fights"); if(v != "" && (!isNumber(v) || getCvarInt("codbots_adapt_fights") < 3)) problem("codbots_adapt_fights '" + v + "' should be a number, at least 3, so 3 is used");
}
// Commands may have changed the numbers; take the new ones without repeating the explanations.
readMode2() { p = level.cb_problem; readMode(); level.cb_problem = p; }
follow() // notice team changes made elsewhere
{
	if(level.cb_rounds) { p = getEntArray("player", "classname"); for(i = 0; i < p.size; i++) if(isDefined(p[i].pers["team"]) && p[i].pers["team"] != "spectator") p[i].pers["cb_side"] = p[i].pers["team"]; }
	b = bots(); for(i = 0; i < b.size; i++) { t = teamOf(b[i]); if(isDefined(b[i].cb_joining) || t == "none") continue; if(!isDefined(b[i].cb_on) || b[i].cb_on != t) { b[i].cb_on = t; remember(b[i]); } }
}
announce()
{
	seen = []; for(i = 0; i < level.cb_problem.size; i++) { m = level.cb_problem[i]; seen[m] = true; if(!isDefined(level.cb_told[m]) && !toldBefore(m)) { jot("problem;" + m); tell(m); } }
	level.cb_told = seen;
}
// In modes with rounds the scripts start afresh every round. The host does not want to read the same thing each time.
toldBefore(m)
{
	if(!level.cb_rounds) return false; n = 0; if(isDefined(game["cb_tolds"])) n = game["cb_tolds"];
	for(i = 0; i < n; i++) if(game["cb_told" + i] == m) return true;
	if(n < 24) { game["cb_told" + n] = m; game["cb_tolds"] = n + 1; } return false;
}

// ---- rounds ----
// AWE can swap the teams after every round (scr_awe_team_swap). Settings that name a side then follow the players who were on it:
// two friends against eight bots stay together. A new map starts with the host's own settings again.
otherSide(t) { if(t == "axis") return "allies"; if(t == "allies") return "axis"; return t; }
followSwap()
{
	if(!isDefined(game["cb_begun"])) { game["cb_begun"] = true; if(getCvar("codbots_swapped") == "1") turnSettings("0"); return; }
	p = getEntArray("player", "classname"); same = 0; turned = 0;
	for(i = 0; i < p.size; i++) { if(!isDefined(p[i].pers["cb_side"]) || !isDefined(p[i].pers["team"])) continue; if(p[i].pers["team"] == p[i].pers["cb_side"]) same++; else if(p[i].pers["team"] == otherSide(p[i].pers["cb_side"])) turned++; }
	if(turned > same) { v = "1"; if(getCvar("codbots_swapped") == "1") v = "0"; turnSettings(v); jot("teams swapped;" + turned + " players"); }
}
turnSettings(v)
{
	setCvar("codbots_swapped", v); a = getCvar("codbots_axis"); setCvar("codbots_axis", getCvar("codbots_allies")); setCvar("codbots_allies", a); setCvar("codbots_team", otherSide(getCvar("codbots_team")));
	t = getCvar("codbots_lock"); if(t == "") return; l = split(t, ","); o = ""; for(i = 0; i < l.size; i++) { if(i > 0) o = o + ","; w = lower(trim(l[i])); if(w == "axis" || w == "allies") o = o + otherSide(w); else o = o + l[i]; } setCvar("codbots_lock", o);
}
swapped() { return (getCvar("codbots_swapped") == "1"); }

// A bot has gone. If nobody here sent it away, the host kicked it: do not bring it straight back.
hasLeft(slot, name, team)
{
	if(isDefined(level.cb_leaving[slot])) { level.cb_leaving[slot] = undefined; return; }
	if(!level.cb_ready) return;
	if(level.cb_mode == "count" && level.cb_count > 0) { setMode("codbots_count", level.cb_count - 1); level.cb_count--; tell(name + " was kicked, codbots_count is now " + level.cb_count); }
	else if(level.cb_mode == "teams" && isDefined(level.cb_teamcount[team]) && level.cb_teamcount[team] > 0) { level.cb_teamcount[team]--; setMode("codbots_" + team, level.cb_teamcount[team]); tell(name + " was kicked, codbots_" + team + " is now " + level.cb_teamcount[team]); }
	else if(level.cb_mode == "fill") tell(name + " was kicked. codbots_fill " + level.cb_fill + " brings in another; use codbots_remove to have fewer");
}

// ---- showing ----
modeText()
{
	if(level.cb_mode == "fill") return "fill to " + s(level.cb_fill, "player", "players"); if(level.cb_mode == "count") return s(level.cb_count, "bot", "bots") + " whoever joins";
	if(level.cb_mode == "teams") { t = level.cb_teamcount["axis"] + " axis and " + level.cb_teamcount["allies"] + " allied bots"; if(!perTeam()) { if(!hasTeams()) t = t + " (only the total counts in Deathmatch)"; else if(level.cb_bel) t = t + " (only the total counts in Behind Enemy Lines)"; else t = t + " (only the total counts while balancing is on)"; } return t; }
	return "nothing set, bots are added by hand";
}
balanceText()
{
	if(!hasTeams()) return "no teams in this mode"; if(level.cb_bel) return "off, uneven teams are part of this mode"; if(!level.cb_balance) return "off"; t = "on, limit " + level.cb_limit + " from " + level.cb_balancefrom; if(level.cb_movepeople) return t + ", people may be moved"; return t + ", people are never moved";
}
statusLine(c)
{
	t = s(c["people"], "person", "people") + " + " + s(c["bots"], "bot", "bots") + " | target: " + modeText();
	if(hasTeams()) t = t + " | axis " + c["axis"] + " (" + s(c["people_axis"], "person", "people") + "), allies " + c["allies"] + " (" + s(c["people_allies"], "person", "people") + ") | balancing " + balanceText();
	free = getCvarInt("sv_maxclients") - c["people"] - c["bots"] - c["others"];
	return t + " | " + free + " of " + getCvarInt("sv_maxclients") + " slots free, " + readReserve() + " kept open | problems: " + (level.cb_problem.size + level.cb_notes.size);
}
botLine(b)
{
	r = "-"; if(isDefined(b.cb_role)) r = b.cb_role; d = "-"; if(isDefined(b.cb_difficulty)) d = b.cb_difficulty; t = b getEntityNumber() + " " + b.name + " " + teamOf(b) + " " + r + " " + d; if(isLocked(b)) t = t + " locked"; return t;
}
showLine(name, text) { if(text.size > 900) { o = ""; for(i = 0; i < 890; i++) o = o + text[i]; text = o + " ..."; } if(getCvar(name) != text) setCvar(name, text); }
publish()
{
	c = countAll(); showLine("codbots_status", statusLine(c)); b = bots(); t = ""; for(i = 0; i < b.size; i++) { if(i > 0) t = t + " | "; t = t + botLine(b[i]); } if(t == "") t = "none"; showLine("codbots_bots", t);
	t = ""; l = allProblems(); for(i = 0; i < l.size; i++) { if(i > 0) t = t + " | "; t = t + l[i]; } if(t == "") t = "none"; showLine("codbots_problems", t);
}
allProblems() { l = []; for(i = 0; i < level.cb_problem.size; i++) l[l.size] = level.cb_problem[i]; for(i = 0; i < level.cb_notes.size; i++) l[l.size] = level.cb_notes[i]; return l; }
report()
{
	c = countAll(); tell("---- report, version " + getCvar("codbots_version") + " ----"); tell(s(c["people"], "person", "people") + " and " + s(c["bots"], "bot", "bots") + ", " + (c["playing"] + c["bots"]) + " playing. Target: " + modeText());
	if(hasTeams()) tell("axis " + c["axis"] + " (" + s(c["people_axis"], "person", "people") + "), allies " + c["allies"] + " (" + s(c["people_allies"], "person", "people") + "). Balancing " + balanceText());
	l = getCvar("codbots_lock"); if(l == "") l = "none"; tell("locked: " + l + ". Slots: " + roomText(c) + ". New bots join: " + getCvar("codbots_team"));
	t = "difficulty " + getCvar("codbots_difficulty"); k = level.cb_knob; for(i = 0; i < k.size; i++) if(getCvar("codbots_" + k[i]) != "") t = t + ", " + k[i] + " " + getCvar("codbots_" + k[i]); if(getCvarInt("codbots_adapt") > 0) t = t + ", adapting up to " + (int)maps\mp\gametypes\_codbots_skill::clamp(getCvarFloat("codbots_adapt_range"), 0, 80) + " percent"; else t = t + ", not adapting"; tell(t);
	l = allProblems(); if(l.size == 0) tell("no problems"); for(i = 0; i < l.size; i++) tell("problem: " + l[i]); // before the bots: with many of them the answer for rcon has no room for all
	b = bots(); for(i = 0; i < b.size; i++) tell("  slot " + botLine(b[i]));
	jot("report;" + statusLine(c));
}
help()
{
	tell("codbots_fill 8        keep 8 players in the match, counting people"); tell("codbots_count 7       always 7 bots"); tell("codbots_axis 4 and codbots_allies 4   bots per team");
	tell("codbots_add 2 | 2axis | Otto        codbots_remove 2 | 2axis | Otto | slot3 | all"); tell("codbots_reserve 1     slots kept open for people"); tell("codbots_balance 1     codbots_balance_max 1     codbots_move_humans 0     codbots_lock all | axis | allies | Otto, Karl");
	tell("codbots_difficulty greenhorn | regular | hardened | veteran"); tell("codbots_teamwork 65   call-outs, pairs and your voice messages (V, 1, 1: Follow me). 0 switches it off     codbots_voice 1"); tell("codbots_updates 40    how often a second players see everyone move: 40 is smoother, 20 is the game's own"); tell("codbots_report 1      everything as it is now. Or type codbots_status, codbots_bots, codbots_problems or codbots_answer");
}
