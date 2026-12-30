// CodBots Search and Destroy: who attacks which bomb zone, who plants, who guards what, who defuses, and when to run.
// Places come from the generated _codbots_sd_<map>.gsc files; walking and fighting stay with _codbots_nav and _codbots_fight.
//
// Fairness rule, as in combat: bots use what the game shows or says to every player. That is where the two zones are, that a bomb
// has been planted and where it lies, how much time is left, and who has died. That somebody is planting or defusing they know
// only if it is one of their own, if they see them, or if they are close enough to hear it. Teammates tell each other when they
// have met someone, as people do.
//
// level.sd_phase: "none", "attack" (no bomb yet), "bomb" (it ticks), "over" (this round is decided).
// Jobs: "plant" goes into the zone and plants, "cover" takes a place around it, "in" keeps to the zone or the bomb, "defuse", "flee".
// self.sd_where is the zone a bot is working at: 0 is A, 1 is B.
init()
{
	level.sd_on = false; level.sd_phase = "none"; level.sd_zone = []; level.sd_plant = []; level.sd_near = []; level.sd_out = []; level.sd_view = []; level.sd_ent = [];
	level.sd_order = 0; level.sd_reach = []; level.sd_switched = false;
	for(n = 0; n < 2; n++) { level.sd_go[n] = false; level.sd_hot[n] = -100000; level.sd_first[n] = 0; level.sd_lost[n] = 0; level.sd_busy[n] = false; }
	if(getCvar("g_gametype") == "sd") level thread run();
}
// The numbers in the map's file refer to its waypoints.
fits(n) { level.sd_from = n; if(level.nav_o.size == n) return true; logPrint("CODBOTS;sd;the places do not belong to this route data, run tools/nav/sd.js\n"); level.sd_bad = true; return false; }
addZone(n, o) { level.sd_zone[n] = o; level.sd_plant[n] = []; level.sd_near[n] = []; level.sd_out[n] = []; level.sd_view[n] = []; }
addPlant(n, o, w) { i = level.sd_plant[n].size; level.sd_plant[n][i]["o"] = o; level.sd_plant[n][i]["w"] = w; addNear(n, o, w); }
addNear(n, o, w) { i = level.sd_near[n].size; level.sd_near[n][i]["o"] = o; level.sd_near[n][i]["w"] = w; }
addAround(n, o, full, low, w, a, x) { i = level.sd_out[n].size; level.sd_out[n][i]["o"] = o; level.sd_out[n][i]["w"] = w; level.sd_out[n][i]["full"] = full; level.sd_out[n][i]["low"] = low; level.sd_out[n][i]["allies"] = a; level.sd_out[n][i]["axis"] = x; }
addView(n, p, a, x) { i = level.sd_view[n].size; level.sd_view[n][i]["p"] = p; level.sd_view[n][i]["allies"] = a; level.sd_view[n][i]["axis"] = x; }
// Something that is only there in this mode stands in the way.
shutLink(a, b)
{
	n = level.nav_n[a]; for(k = 0; k < n; k++) if(level.nav_to[a][k] == b) { level.nav_to[a][k] = level.nav_to[a][n - 1]; level.nav_c[a][k] = level.nav_c[a][n - 1]; level.nav_n[a] = n - 1; return; }
}
dropPoint(i) { k = 0; if(i == 0) k = 1; level.nav_point[i] = level.nav_point[k]; }

other(team) { if(team == "allies") return "axis"; return "allies"; }
attacks() { return (self.pers["team"] == game["attackers"]); }
players() { return getEntArray("player", "classname"); }
abs(v) { if(v < 0) return 0 - v; return v; }
note(s) { if(getCvarInt("codbots_navlog") > 0) logPrint("SD;" + s + "\n"); }
// Seconds until the round ends without a bomb, or until the bomb goes off.
timeLeft() { if(level.sd_phase == "bomb") return (level.sd_boom - getTime()) * 0.001; return level.roundlength * 60 - (getTime() - level.starttime) * 0.001; }

run()
{
	while(!isDefined(level.nav_ready) || !level.nav_ready) wait 0.05; // never, on a map without route data
	switch(getCvar("mapname"))
	{
		case "mp_bocage": maps\mp\gametypes\_codbots_sd_mp_bocage::main(); break;
		case "mp_brecourt": maps\mp\gametypes\_codbots_sd_mp_brecourt::main(); break;
		case "mp_carentan": maps\mp\gametypes\_codbots_sd_mp_carentan::main(); break;
		case "mp_dawnville": maps\mp\gametypes\_codbots_sd_mp_dawnville::main(); break;
		case "mp_depot": maps\mp\gametypes\_codbots_sd_mp_depot::main(); break;
		case "mp_harbor": maps\mp\gametypes\_codbots_sd_mp_harbor::main(); break;
		case "mp_hurtgen": maps\mp\gametypes\_codbots_sd_mp_hurtgen::main(); break;
		case "mp_neuville": maps\mp\gametypes\_codbots_sd_mp_neuville::main(); break;
		case "mp_pavlov": maps\mp\gametypes\_codbots_sd_mp_pavlov::main(); break;
		case "mp_powcamp": maps\mp\gametypes\_codbots_sd_mp_powcamp::main(); break;
		case "mp_railyard": maps\mp\gametypes\_codbots_sd_mp_railyard::main(); break;
		case "mp_rocket": maps\mp\gametypes\_codbots_sd_mp_rocket::main(); break;
		case "mp_stalingrad": maps\mp\gametypes\_codbots_sd_mp_stalingrad::main(); break;
		case "mp_tigertown": maps\mp\gametypes\_codbots_sd_mp_tigertown::main(); break;
		default: logPrint("CODBOTS;sd;no places known for " + getCvar("mapname") + ", bots fight but leave the bomb alone\n"); return;
	}
	if(isDefined(level.sd_bad)) return;
	level.sd_ent[0] = getEnt("bombzone_A", "targetname"); level.sd_ent[1] = getEnt("bombzone_B", "targetname"); level.sd_trigger = getEnt("bombtrigger", "targetname");
	if(!isDefined(level.sd_trigger)) return;
	level.sd_site = randomInt(2); r = randomInt(100); level.sd_style = "gather"; if(r < 20) level.sd_style = "rush"; else if(r < 40) level.sd_style = "split";
	logPrint("CODBOTS;sd;zones known;attackers " + game["attackers"] + " " + level.sd_style + " at " + level.sd_site + "\n");
	while(getTime() - level.cb_start < 1500) wait 0.05; // until the bots from the round before are known as such
	level.sd_on = true; given = 0; ticked = -1;
	for(;;)
	{
		now = getTime(); was = level.sd_phase;
		if(game["state"] == "intermission" || level.roundended || !game["matchstarted"]) phase = "over"; else if(level.bombplanted) phase = "bomb"; else phase = "attack";
		if(phase == "bomb" && was != "bomb") planted(now);
		level.sd_phase = phase;
		if(phase != was) { level.sd_order++; note("phase;" + phase + ";" + (int)timeLeft() + " s left"); given = 0; }
		if(phase == "attack") for(n = 0; n < 2; n++)
		{
			on = (isDefined(level.sd_ent[n]) && isDefined(level.sd_ent[n].planting)); if(on && !level.sd_busy[n]) heard(game["defenders"], level.sd_zone[n], n, now); level.sd_busy[n] = on;
		}
		if(phase == "bomb" && isDefined(level.sd_trigger)) // the progress moves on only while somebody holds the key
		{
			p = 0; if(isDefined(level.sd_trigger.progresstime)) p = level.sd_trigger.progresstime; on = (ticked >= 0 && p != ticked); ticked = p;
			if(on && !level.sd_defusing) level.sd_told = heard(game["attackers"], level.sd_bomb, level.sd_where, now); level.sd_defusing = on; if(!on) level.sd_told = false;
		}
		if(phase != "over" && now - given >= 1000) { given = now; losses(now); if(phase == "attack") { plan(now); giveJobs(game["attackers"], now); giveJobs(game["defenders"], now); } else { giveJobs(game["attackers"], now); giveJobs(game["defenders"], now); } }
		wait 0.25;
	}
}
// The whole server has just been told, and everyone's compass shows where.
planted(now)
{
	level.sd_boom = now + 60000; level.sd_bomb = level.bombmodel.origin; level.sd_defusing = false; level.sd_told = false; level.sd_where = 0; if(distance(level.sd_bomb, level.sd_zone[1]) < distance(level.sd_bomb, level.sd_zone[0])) level.sd_where = 1;
	n = level.sd_where; level.sd_reach = []; aim = level.sd_bomb + (0,0,6);
	for(far = 50; far <= 62 && level.sd_reach.size < 2; far = far + 6)
	{
		level.sd_reach = [];
		for(i = 0; i < level.sd_near[n].size; i++) { s = level.sd_near[n][i]; if(distance(s["o"], level.sd_bomb) > far || distance(s["o"], level.sd_bomb) < 14) continue; t = bulletTrace(s["o"] + (0,0,58), aim, false, undefined); if(t["fraction"] < 0.9) continue; level.sd_reach[level.sd_reach.size] = s; }
	}
	level.sd_safe = []; for(i = 0; i < level.nav_o.size; i++) if((i < level.nav_inside || i >= level.sd_from) && distance(level.nav_o[i], level.sd_bomb) > 600) level.sd_safe[i] = true; // out of reach of the explosion
	level.sd_eyes = []; // where to look from: the bomb itself is solid, and something may stand right beside it, so take only points that can be seen from where people stand
	for(z = 16; z < 50 && level.sd_eyes.size < 2; z = z + 9) for(i = 0; i < level.sd_reach.size; i++) if(clearly(level.sd_bomb + (0,0,z), level.sd_reach[i]["o"] + (0,0,58), undefined)) { level.sd_eyes[level.sd_eyes.size] = level.sd_bomb + (0,0,z); break; }
	if(level.sd_eyes.size > 0) level thread shelters();
	for(i = 0; i < level.sd_out[n].size; i++) level.sd_out[n][i]["sees"] = (clearly(level.sd_out[n][i]["o"] + (0,0,58), level.sd_bomb + (0,0,20), undefined) || clearly(level.sd_out[n][i]["o"] + (0,0,58), level.sd_bomb + (0,0,50), undefined));
	note("planted;" + n + ";" + level.sd_bomb + ";" + level.sd_reach.size + " places to defuse it from");
}
// Walls keep the explosion off, so a place behind one will do as well. This takes a while to look through.
shelters()
{
	k = 0; for(i = 0; i < level.nav_o.size; i++)
	{
		if((i >= level.nav_inside && i < level.sd_from) || isDefined(level.sd_safe[i]) || distance(level.nav_o[i], level.sd_bomb) < 320) continue;
		if(hidden(level.nav_o[i], 36)) level.sd_safe[i] = true; k++; if(k % 5 == 0) wait 0.05;
	}
}
// Is somebody at o out of sight of the bomb from head to foot, and this far to either side?
hidden(o, wide)
{
	for(i = 0; i < level.sd_eyes.size; i++)
	{
		b = level.sd_eyes[i]; v = maps\mp\_utility::vectorScale(vectorNormalize((o[1] - b[1], b[0] - o[0], 0)), wide);
		for(z = 6; z < 70; z = z + 30) { u = o + (0,0,z); if(reaches(b, u) || reaches(b, u + v) || reaches(b, u - v)) return false; }
	}
	return (level.sd_eyes.size > 0);
}
// Would the explosion get from a to b? Only the map itself stops it: what the bomb is there to destroy is gone by then.
reaches(a, b) { t = bulletTrace(a, b, false, undefined); return (t["fraction"] > 0.97 || isDefined(t["entity"])); }
// Planting and defusing make a noise. Those of the other side who are close enough prick up their ears, and tell the others.
heard(team, pos, n, now)
{
	p = players(); k = 0;
	for(i = 0; i < p.size; i++)
	{
		if(!ours(p[i]) || p[i].sessionstate != "playing" || p[i].pers["team"] != team || distance(p[i].origin, pos) > 800 * p[i].k["hearing"]) continue;
		p[i].sd_alarm = now + 9000; k++; if(!p[i].f_visible) { p[i].f_heardtime = now; p[i].f_heard = p[i] maps\mp\gametypes\_codbots_fight::roughly(pos, p[i].origin, 0.1); }
	}
	if(k > 0) level.sd_hot[n] = now;
	note("noise;" + team + ";zone " + n + ";heard by " + k);
	return (k > 0);
}
// Who has died, and where, is known to everyone.
losses(now)
{
	p = players();
	for(i = 0; i < p.size; i++)
	{
		if(!isDefined(p[i].sd_where) || p[i].sessionstate == "playing" || isDefined(p[i].sd_dead)) continue; p[i].sd_dead = true; n = p[i].sd_where;
		if(p[i].pers["team"] == game["attackers"]) level.sd_lost[n]++; else if(isDefined(p[i].sd_at) && distance(p[i].sd_at, level.sd_zone[n]) < 1300) level.sd_hot[n] = now;
	}
	for(i = 0; i < p.size; i++) if(p[i].sessionstate == "playing") p[i].sd_at = p[i].origin;
}
ours(p) { return (isDefined(p.codbot) && isDefined(p.cb_ver)); } // a bot that has begun to think
alarmed() { return (isDefined(self.sd_alarm) && self.sd_alarm > getTime()); }

// ---- the attackers' plan ----
// At which zone is this? Some maps have one above the other, so the closer one counts. -1 if both are farther away than that.
zoneAt(o, reach) { a = distance(o, level.sd_zone[0]); b = distance(o, level.sd_zone[1]); if(a <= b && a < reach) return 0; if(b < a && b < reach) return 1; return -1; }
plan(now)
{
	team = game["attackers"]; p = players(); left = timeLeft(); alive = 0; bots = 0; for(n = 0; n < 2; n++) { group[n] = 0; near[n] = 0; man[n] = 0; }
	for(i = 0; i < p.size; i++)
	{
		if(p[i].sessionstate != "playing" || p[i].pers["team"] != team) continue; alive++; at = zoneAt(p[i].origin, 1000);
		if(!isDefined(p[i].codbot)) { if(at >= 0) { man[at]++; near[at]++; group[at]++; } continue; }
		if(!ours(p[i]) || isDefined(p[i].tm_order)) continue; bots++; if(!isDefined(p[i].sd_where)) continue; n = p[i].sd_where; group[n]++; if(distance(p[i].origin, level.sd_zone[n]) < 1000) near[n]++; // whoever does what a person has told them is not ours to send
	}
	if(bots == 0) return;
	// People on our side have gone for the other zone: better all together. And after two men lost at one zone some try the other.
	s = level.sd_site; o = 1 - s;
	if(!level.sd_switched && left > 45 && !level.sd_busy[0] && !level.sd_busy[1])
	{
		if(man[o] > 0 && man[s] == 0 && near[s] == 0) switchTo(o, "people went there"); else if(level.sd_lost[s] >= 2 && alive <= level.sd_lost[s] + 1 && left > 90 && randomInt(100) < 8) switchTo(o, "too many lost");
	}
	for(n = 0; n < 2; n++) // everyone in position? Then one goes in.
	{
		if(level.sd_go[n] || group[n] == 0) continue; if(near[n] > 0 && level.sd_first[n] == 0) level.sd_first[n] = now;
		if(level.sd_style == "rush" || left < 80 || (near[n] > 0 && (near[n] * 10 >= group[n] * 7 || now - level.sd_first[n] > 14000))) { if(near[n] > 0 || left < 80) { level.sd_go[n] = true; note("go;" + n + ";" + near[n] + " of " + group[n] + " there;" + (int)left + " s left"); } }
	}
}
switchTo(n, why) { level.sd_switched = true; level.sd_site = n; level.sd_go[n] = false; level.sd_first[n] = 0; p = players(); for(i = 0; i < p.size; i++) if(isDefined(p[i].codbot) && p[i].pers["team"] == game["attackers"] && !isDefined(p[i].sd_work)) { p[i].sd_where = undefined; p[i].sd_job = undefined; } note("switch;" + n + ";" + why); }

// ---- who does what ----
giveJobs(team, now)
{
	p = players(); b = []; man[0] = 0; man[1] = 0; attack = (team == game["attackers"]);
	for(i = 0; i < p.size; i++)
	{
		if(p[i].sessionstate != "playing" || p[i].pers["team"] != team) continue;
		if(!isDefined(p[i].codbot)) { n = zoneAt(p[i].origin, 900); if(n >= 0) man[n]++; continue; }
		if(!ours(p[i]) || isDefined(p[i].cb_perch) || isDefined(p[i].tm_order)) continue; b[b.size] = p[i];
	}
	if(b.size == 0) return;
	if(level.sd_phase == "bomb") { for(i = 0; i < b.size; i++) b[i].sd_where = level.sd_where; afterwards(b, attack, now); return; }
	if(attack) share(b); else guard(b, man, now);
	for(n = 0; n < 2; n++)
	{
		if(!isDefined(level.sd_ent[n])) continue; list = []; for(i = 0; i < b.size; i++) if(b[i].sd_where == n) list[list.size] = b[i];
		if(attack) { want = 0; if(level.sd_go[n]) want = 1; job = "plant"; } else { want = 0; if(list.size >= 3) want = 1; job = "in"; }
		if(attack && level.sd_busy[n]) { want = 0; for(i = 0; i < list.size; i++) if(isDefined(list[i].sd_work)) want = 1; } // somebody is at it already
		assign(list, job, want, level.sd_zone[n]);
	}
}
// Attackers: most go together, one or half of them to the other zone.
share(b)
{
	s = level.sd_site; o = 1 - s; there = 0; new = [];
	for(i = 0; i < b.size; i++) if(!isDefined(b[i].sd_where)) new[new.size] = b[i]; else if(b[i].sd_where == o) there++;
	if(new.size == 0) return;
	want = 0; if(b.size >= 5 && level.sd_style == "gather") want = 1; if(b.size >= 4 && level.sd_style == "split") want = (int)(b.size / 2); if(level.sd_switched) want = 0;
	for(i = 0; i < new.size; i++) { k = (i + level.sd_order) % new.size; if(there < want && new[k].cb_role != "sniper") { new[k].sd_where = o; there++; } else new[k].sd_where = s; }
}
// Defenders: half and half, people included. When there is a fight at one zone, all but one go there, and later back again.
guard(b, man, now)
{
	for(n = 0; n < 2; n++) have[n] = man[n];
	for(i = 0; i < b.size; i++) if(isDefined(b[i].sd_where)) { n = b[i].sd_where; have[n]++; if((b[i].f_visible || now - b[i].f_hurttime < 1500) && distance(b[i].origin, level.sd_zone[n]) < 1400) level.sd_hot[n] = now; } // they call out
	for(i = 0; i < b.size; i++)
	{
		if(isDefined(b[i].sd_where)) continue; n = 0; if(have[1] < have[0] || (have[1] == have[0] && randomInt(2) == 0)) n = 1; b[i].sd_where = n; have[n]++;
	}
	total = have[0] + have[1]; hot = -1; for(n = 0; n < 2; n++) if(now - level.sd_hot[n] < 15000 && now - level.sd_hot[1 - n] >= 15000) hot = n;
	for(n = 0; n < 2; n++) // n: where to send someone
	{
		most = (int)((total + 1) / 2); if(hot == n) { most = total - 1; if(total == 1 || have[1 - n] == 0) most = total; if(total == 2 && now - level.sd_hot[n] > 2500) most = 2; } else if(hot >= 0) continue;
		if(have[n] >= most || (hot < 0 && have[1 - n] - have[n] < 2)) continue;
		best = undefined; bd = 1000000;
		for(i = 0; i < b.size; i++) { if(b[i].sd_where == n || b[i].f_visible || (isDefined(b[i].sd_sent) && now - b[i].sd_sent < 12000)) continue; d = distance(b[i].origin, level.sd_zone[n]); if(b[i].cb_role == "sniper") d = d + 800; if(d < bd) { bd = d; best = b[i]; } }
		if(isDefined(best)) { best.sd_where = n; best.sd_sent = now; have[n]++; have[1 - n]--; note("rotate;" + best getEntityNumber() + ";to " + n + ";hot " + hot); }
	}
}
// The ones closest to pos get the job, the rest cover. Whoever has it keeps it.
assign(list, job, want, pos)
{
	in = 0; if(want > list.size) want = list.size;
	for(i = 0; i < list.size; i++) if(isDefined(list[i].sd_job) && list[i].sd_job == job) { if(in < want && !isDefined(list[i].sd_unfit)) in++; else list[i].sd_job = "cover"; }
	while(in < want)
	{
		best = undefined; bd = 1000000;
		for(i = 0; i < list.size; i++)
		{
			if(isDefined(list[i].sd_job) && list[i].sd_job == job) continue;
			d = distance(list[i].origin, pos); if(list[i].cb_role == "sniper") d = d + 2000; if(list[i].cb_role == "assault") d = d - 150; if(isDefined(list[i].sd_unfit)) d = d + 4000;
			if(d < bd) { bd = d; best = list[i]; }
		}
		if(!isDefined(best)) break; best.sd_job = job; best.sd_unfit = undefined; in++;
	}
	for(i = 0; i < list.size; i++) if(!isDefined(list[i].sd_job) || (list[i].sd_job != job && list[i].sd_job != "cover")) list[i].sd_job = "cover";
}
// The bomb ticks. Defenders: one defuses, two of three go in with them, the others cover. Attackers: watch it, and go in only when
// somebody is at it. Everyone: out of there in time.
afterwards(b, attack, now)
{
	left = (level.sd_boom - now) * 0.001; stay = []; busy = false;
	for(i = 0; i < b.size; i++)
	{
		if(isDefined(b[i].sd_work)) { busy = true; continue; } d = distance(b[i].origin, level.sd_bomb); if(!isDefined(b[i].sd_nerve)) b[i].sd_nerve = randomFloat(1.5); late = false;
		// Ten seconds before the end nobody can begin to defuse any more: time to go, a little sooner or later. For a defender it is too late as soon as the way there takes too long as well.
		if(attack) late = (left < 10 - b[i].sd_nerve && !level.sd_told); else late = (left < 10.3 + (d - 60) / 170);
		if(isDefined(b[i].sd_job) && b[i].sd_job == "flee") late = true;
		if(late) { if(!isDefined(b[i].sd_job) || b[i].sd_job != "flee") { b[i].sd_job = "flee"; note("flee;" + b[i] getEntityNumber() + ";" + (int)d + " away;" + (int)left + " s left"); } continue; }
		stay[stay.size] = b[i];
	}
	if(stay.size == 0) return;
	if(attack) { want = 0; if(level.sd_told) want = (int)((stay.size + 1) / 2); assign(stay, "in", want, level.sd_bomb); return; }
	one = 1; if(busy || personDefuses()) one = 0; assign(stay, "defuse", one, level.sd_bomb);
	rest = []; for(i = 0; i < stay.size; i++) if(stay[i].sd_job != "defuse") rest[rest.size] = stay[i];
	want = (int)((stay.size * 2 + 2) / 3) - one; assign(rest, "in", want, level.sd_bomb);
}
personDefuses()
{
	p = players(); if(!isDefined(level.sd_trigger)) return false;
	for(i = 0; i < p.size; i++) if(!isDefined(p[i].codbot) && p[i].sessionstate == "playing" && p[i].pers["team"] == game["defenders"] && distance(p[i].origin, level.sd_bomb) < 64 && p[i] useButtonPressed()) return true;
	return false;
}

// ---- called by the think loop ----
newLife() { self.sd_job = undefined; self.sd_where = undefined; self.sd_dest = undefined; self.sd_rest = undefined; self.sd_seen = undefined; self.sd_react = undefined; self.sd_wait = undefined; self.sd_work = undefined; self.sd_alarm = undefined; self.sd_unfit = undefined; self.sd_sent = undefined; self.sd_tries = 0; self.sd_nerve = undefined; self.sd_spot = undefined; self.sd_dead = undefined; }
code() { j = 0; if(self.sd_job == "plant") j = 1; if(self.sd_job == "in") j = 2; if(self.sd_job == "defuse") j = 3; if(self.sd_job == "flee") j = 4; k = level.sd_order * 100 + self.sd_where * 10 + j; if(self alarmed() && self.sd_job != "flee") k = k + 0.5; return k; }
// Something has changed: finish the thought, then drop the old errand. Called every frame while nothing else is going on.
check()
{
	if(level.sd_phase == "over" || level.sd_phase == "none" || !isDefined(self.sd_job)) { if(isDefined(self.sd_dest)) { self.sd_dest = undefined; self.sd_rest = undefined; if(self.nav_state == "moving") self maps\mp\gametypes\_codbots_nav::stopMoving(); } return; }
	task = self code(); if(isDefined(self.sd_seen) && self.sd_seen == task) return;
	now = getTime(); if(!isDefined(self.sd_react)) { self.sd_react = now + 200 + randomInt(700); if(!isDefined(self.sd_seen)) self.sd_react = now + randomInt(900); return; }
	if(now < self.sd_react) return;
	self.sd_react = undefined; self.sd_seen = task;
	self drop(); if(self.nav_state == "moving" || self.nav_state == "planning" || self.nav_state == "arrived") self maps\mp\gametypes\_codbots_nav::stopMoving();
}
drop() { self.sd_dest = undefined; self.sd_rest = undefined; self.codbot_pause = undefined; self.codbot_paused = undefined; self.codbot_yaw = undefined; }
place()
{
	if(level.sd_phase == "over" || level.sd_phase == "none") { self.sd_rest = undefined; return false; }
	if(!isDefined(self.sd_job) || !isDefined(self.sd_seen)) return true; // the job comes within a second
	now = getTime();
	if(self.nav_state == "failed")
	{
		self.sd_dest = undefined; if(!isDefined(self.sd_wait)) { self.sd_wait = now + 300 + randomInt(400); self.sd_tries++; if(self.sd_tries >= 3) { self.sd_unfit = true; self.sd_tries = 0; } return true; }
		if(now < self.sd_wait) return true; self.sd_wait = undefined; self.nav_state = "idle";
	}
	if(isDefined(self.sd_dest) && (self.nav_state == "idle" || (!isDefined(self.sd_rest) && distance(self.origin, self.sd_dest) > 70))) self.sd_dest = undefined; // a fight came in between: choose again from here
	if(self.sd_job == "flee") return self flee(now);
	if(self.sd_job == "plant" && isDefined(self.sd_dest) && self readyToPlant()) { self plant(); return true; }
	if(self.sd_job == "defuse" && isDefined(self.sd_dest) && isDefined(level.sd_trigger) && distance(self.origin, level.sd_bomb) < 63.5) { self defuse(); return true; }
	if(isDefined(self.sd_dest))
	{
		if(!isDefined(self.sd_rest)) // just got here
		{
			self.sd_rest = now + 6000 + randomInt(9000); if(self.cb_role == "sniper") self.sd_rest = now + 14000 + randomInt(12000); self.sd_look = 0;
			self.nav_crouch = (randomInt(100) < 45 || self.cb_role == "sniper"); if(!self.sd_lowspot && self.cb_role != "sniper") self.nav_crouch = (randomInt(100) < 25);
		}
		self watch(now); if(now < self.sd_rest) return true;
		self.sd_dest = undefined; self.sd_rest = undefined;
	}
	return self choose();
}
choose()
{
	n = self.sd_where; job = self.sd_job;
	if(job == "plant") list = level.sd_plant[n];
	else if(job == "defuse") { list = level.sd_reach; if(list.size == 0) { self.sd_dest = level.sd_bomb; self.sd_rest = undefined; self maps\mp\gametypes\_codbots_nav::moveTo(level.sd_bomb); return true; } }
	else if(job == "in" || (self alarmed() && self.cb_role != "sniper")) list = level.sd_near[n];
	else list = level.sd_out[n];
	best = undefined; bs = 1000000; mine = self.pers["team"]; out = (job == "cover" && !(self alarmed() && self.cb_role != "sniper")); bomb = (level.sd_phase == "bomb");
	for(i = 0; i < list.size; i++)
	{
		o = list[i]["o"]; if(self claimed(o)) continue; d = distance(self.origin, o); if(d < 40 && job != "plant" && job != "defuse") continue;
		s = randomInt(500);
		if(!out) { s = s * 0.4 + d * 0.5; if(bomb && job == "in" && distance(o, level.sd_bomb) < 50) s = s + 300; }
		else
		{
			if(self.cb_role == "sniper") s = s - distance(o, level.sd_zone[n]); else s = s + d * 0.35;
			if(bomb) { if(list[i]["sees"]) s = s - 450; if(distance(o, level.sd_bomb) < 200) s = s + 200; }
			else if(self attacks()) { if(list[i][mine] > 80) s = s + 300 + list[i][mine]; } // on our side of the zone
			else if(list[i][other(mine)] < -900) s = s + 400; // not too far forward
		}
		if(s < bs) { bs = s; best = list[i]; }
	}
	if(!isDefined(best)) { if(job == "plant" || job == "defuse") self.sd_unfit = true; self drop(); self.sd_dest = self.origin; self.sd_lowspot = false; self.nav_state = "arrived"; return true; } // all taken: stay for a while
	self go(best); self maps\mp\gametypes\_codbots_nav::moveToPlace(best["o"], best["w"]); return true;
}
go(spot) { self drop(); self.sd_dest = spot["o"]; self.sd_lowspot = false; if(isDefined(spot["low"]) && spot["low"] > spot["full"]) self.sd_lowspot = true; }
claimed(o)
{
	p = players();
	for(i = 0; i < p.size; i++)
	{
		if(p[i] == self || p[i].sessionstate != "playing" || p[i].pers["team"] != self.pers["team"]) continue;
		if(distance(p[i].origin, o) < 34 || (isDefined(p[i].sd_dest) && distance(p[i].sd_dest, o) < 20)) return true;
	}
	return false;
}

// ---- the bomb ----
readyToPlant() { z = level.sd_ent[self.sd_where]; return (isDefined(z) && self.nav_state == "arrived" && self isOnGround() && self isTouching(z)); }
// Hold the key for five seconds, eyes open.
plant()
{
	z = level.sd_ent[self.sd_where]; if(isDefined(z.planting) || (isDefined(level.sd_ent[1 - self.sd_where]) && isDefined(level.sd_ent[1 - self.sd_where].planting))) { self watch(getTime()); return; } // a teammate is at it
	self.sd_work = true; begun = getTime(); self.sd_look = begun + 1200; done = 0; why = "done"; note("plant;" + self getEntityNumber() + ";zone " + self.sd_where + ";" + self.origin);
	for(f = 0; ; f++)
	{
		self maps\mp\gametypes\_codbots::setInput(64); wait 0.05; now = getTime();
		if(level.bombplanted) break; if(self.sessionstate != "playing") { why = "killed"; break; } if(level.roundended || !isDefined(z)) { why = "over"; break; }
		if(isDefined(z.planting) && isDefined(z.progresstime)) done = z.progresstime; else done = 0;
		if(done == 0 && now - begun > 1500) { why = "nothing happened"; self.sd_tries++; if(self.sd_tries >= 3) { self.sd_unfit = true; self.sd_tries = 0; } self.sd_dest = undefined; break; }
		if(f % 2 == 0) self maps\mp\gametypes\_codbots_fight::perceive(); if(self disturbed(level.planttime - done, 999)) { why = "disturbed"; self.sd_dest = undefined; break; }
		self watch(now);
	}
	note("plant " + why + ";" + self getEntityNumber() + ";" + done); self stopWork();
}
defuse()
{
	z = level.sd_trigger; p = players(); taken = personDefuses(); for(i = 0; i < p.size; i++) if(p[i] != self && isDefined(p[i].sd_work) && p[i].sessionstate == "playing" && p[i].pers["team"] == self.pers["team"]) taken = true; if(taken) { self watch(getTime()); return; } // one at a time
	self.sd_work = true; begun = getTime(); done = 0; was = -1; why = "done"; note("defuse;" + self getEntityNumber() + ";" + distance(self.origin, level.sd_bomb) + " away;" + (int)timeLeft() + " s left"); on = false; low = 0; if(isDefined(z.progresstime)) was = z.progresstime;
	for(f = 0; ; f++)
	{
		if(!on) { a = vectorToAngles(level.sd_bomb + (0,0,7) - self maps\mp\gametypes\_codbots_fight::eye()); self maps\mp\gametypes\_codbots_nav::look(a[1], maps\mp\gametypes\_codbots_nav::wrap(a[0]), 22); }
		bits = low; if(on || self isLookingAt(z)) bits = bits + 64; self maps\mp\gametypes\_codbots::setInput(bits); wait 0.05; now = getTime();
		if(!isDefined(z)) break; if(self.sessionstate != "playing") { why = "killed"; break; } if(level.roundended) { why = "over"; break; }
		if(isDefined(z.progresstime) && z.progresstime != was) { was = z.progresstime; done = was; if(!on) { on = true; self.sd_look = now + 1500; } moved = now; } else if(on && now - moved > 300) { why = "let go"; break; }
		if(!on && now - begun > 1500 && low == 0) low = 32768; // look at it from lower down
		if(!on && now - begun > 3500) { why = "cannot get at it"; self.sd_tries++; self.sd_dest = undefined; if(self.sd_tries >= 3) { self.sd_unfit = true; self.sd_tries = 0; } break; }
		if(f % 2 == 0) self maps\mp\gametypes\_codbots_fight::perceive(); if(self disturbed(level.defusetime - done, timeLeft() - level.defusetime - 3)) { why = "disturbed"; break; }
		if(!on && timeLeft() < level.defusetime + 0.2) { why = "too late"; break; }
		if(on) self watch(now);
	}
	if(done >= level.defusetime - 0.1) why = "done"; note("defuse " + why + ";" + self getEntityNumber() + ";" + done + ";" + (int)timeLeft() + " s left"); self stopWork();
}
stopWork() { self.sd_work = undefined; self.sd_rest = undefined; self maps\mp\gametypes\_codbots_fight::want(self getWeaponSlotWeapon("primary")); self maps\mp\gametypes\_codbots::setInput(0); }
// Break off because of someone in view, or a hit? Not if it is nearly done, and not if there would be no time to start again.
disturbed(need, spare)
{
	now = getTime(); if(need < 1.2 || spare < 0) return false;
	if(self.f_visible && now >= self.f_since) return true;
	return (now - self.f_hurttime < 300 && need > 2);
}
// Run to the closest place on foot that the explosion does not reach.
flee(now)
{
	if(!isDefined(self.sd_spot) || distance(self.origin, self.sd_spot) > 8) { self.sd_spot = self.origin; self.sd_sheltered = (distance(self.origin, level.sd_bomb) > 560 || (distance(self.origin, level.sd_bomb) > 300 && hidden(self.origin, 24))); }
	if(self.sd_sheltered) { self.sd_dest = undefined; self watch(now); return true; }
	if(self.nav_state == "arrived" && isDefined(self.nav_goalwp)) level.sd_safe[self.nav_goalwp] = undefined; // not quite, seen from where we stand
	self drop(); self maps\mp\gametypes\_codbots_nav::moveToAny(level.sd_safe, level.sd_bomb); return true;
}

// ---- keeping watch ----
// From one thing worth looking at to the next: where the other side comes from, the zone or the bomb itself, and now and then anywhere.
watch(now)
{
	n = self.sd_where; foe = other(self.pers["team"]); alarm = self alarmed(); if(!isDefined(self.sd_look)) self.sd_look = 0; if(alarm && self.sd_look > now + 900) self.sd_look = now;
	if(now >= self.sd_look)
	{
		self.sd_look = now + 1500 + randomInt(2500); eye = self maps\mp\gametypes\_codbots_fight::eye(); at = undefined; r = randomInt(100); close = 30; if(level.sd_phase == "bomb" && self attacks()) close = 55; if(isDefined(self.sd_work)) close = 0;
		if(alarm) { self.sd_look = now + 500 + randomInt(500); close = 100; }
		if(r < close)
		{
			if(level.sd_phase == "bomb" && clearly(eye, level.sd_bomb + (0,0,40), self) && distance(eye, level.sd_bomb) > 90) at = level.sd_bomb + (0,0,40);
			l = level.sd_plant[n]; for(k = 0; k < 4 && !isDefined(at) && l.size > 0; k++) { q = l[randomInt(l.size)]["o"] + (0,0,45); if(distance(eye, q) > 60 && clearly(eye, q, self)) at = q; }
		}
		if(!isDefined(at) && r < 85)
		{
			l = level.sd_view[n]; bs = -1;
			for(k = 0; k < 4 && l.size > 0; k++) { v = l[randomInt(l.size)]; if(distance(eye, v["p"]) < 90 || !clearly(eye, v["p"], self)) continue; s = randomInt(10) + v[foe]; if(s > bs) { bs = s; at = v["p"]; } }
		}
		if(isDefined(at)) { a = vectorToAngles(at - eye); self.sd_yaw = a[1]; self.sd_pitch = maps\mp\gametypes\_codbots_nav::wrap(a[0]); } else { self.sd_yaw = self maps\mp\gametypes\_codbots::bestView(); self.sd_pitch = 0; }
	}
	if(!isDefined(self.sd_yaw)) return; top = 9; if(alarm) top = 18; self maps\mp\gametypes\_codbots_nav::look(self.sd_yaw, self.sd_pitch, top);
}
clearly(a, b, who) { t = bulletTrace(a, b, false, who); return (t["fraction"] > 0.97); }

// ---- what combat asks ----
hurried()
{
	if(level.sd_phase == "over" || level.sd_phase == "none" || !isDefined(self.sd_job)) return false; left = timeLeft();
	if(self.sd_job == "flee") return true; if(level.sd_phase == "bomb") return (!(self attacks()) && left < 30); return (self attacks() && left < 40);
}
// Go after someone who was last seen at pos? Attackers fight their way there, but the bomb comes first; nobody is lured far away from it.
worth(pos)
{
	if(level.sd_phase == "over" || level.sd_phase == "none" || !isDefined(self.sd_job)) return true;
	if(isDefined(self.sd_work) || self.sd_job == "flee" || self hurried()) return false;
	if(level.sd_phase == "bomb") return (distance(pos, level.sd_bomb) < 650);
	if(self attacks()) return (distance(pos, self.origin) < 900 && timeLeft() > 60);
	return (distance(pos, level.sd_zone[self.sd_where]) < 750);
}
