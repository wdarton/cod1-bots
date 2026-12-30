// Milestone 5 tests. test_only: people | slots | teams | dm | mistakes | idle
// "People" are test players that count as people. Commands are the same settings a host types.
main()
{
	wait 5.5; if(getCvarInt("test_watch") > 0) { while(!isDefined(maps\mp\gametypes\_codbots_watch::human())) wait 0.5; wait 4; }
	o = getCvar("test_only"); if(o == "people") people(); if(o == "slots") slots(); if(o == "teams") teams(); if(o == "dm") dm(); if(o == "mistakes") mistakes(); if(o == "guest") guest(); if(o == "idle") return;
	logPrint("T;END\n"); iPrintLnBold("^2Test finished");
}
t(name, ok, note) { r = "FAIL"; if(ok) r = "PASS"; logPrint("T;" + r + ";" + name + ";" + note + "\n"); iPrintLn(r + " " + name); }
cap(msg) { iPrintLnBold(msg); logPrint("CAP;" + msg + "\n"); }
person(name, team)
{
	setCvar("codbots_nextname", name); p = addtestclient(); setCvar("codbots_nextname", ""); if(!isDefined(p) || !isPlayer(p)) return undefined;
	p.cb_ashuman = true; p maps\mp\gametypes\_codbots::setInput(0); p thread settle(team); return p;
}
settle(team)
{
	wait 0.3; if(team == "") return; self notify("menuresponse", game["menu_team"], team); wait 0.3; w = "kar98k_mp"; if(team == "allies") { w = "m1garand_mp"; if(game["allies"] == "russian") w = "mosin_nagant_mp"; }
	self notify("menuresponse", game["menu_weapon_" + team], w); self thread maps\mp\gametypes\_codbots::answerAweMenu();
	for(;;) { wait 0.2; if(self.sessionstate == "dead" || (self.sessionstate == "spectator" && isDefined(self.pers["weapon"]))) { self maps\mp\gametypes\_codbots::setInput(64); wait 0.1; self maps\mp\gametypes\_codbots::setInput(0); wait 0.4; } else if(self.pers["team"] != "spectator" && !isDefined(self.pers["weapon"])) { w = "kar98k_mp"; if(self.pers["team"] == "allies") w = "m1garand_mp"; self notify("menuresponse", game["menu_weapon_" + self.pers["team"]], w); } }
}
leave(p) { n = p getEntityNumber(); for(i = 0; i < 40 && isDefined(p); i++) { if(getCvarInt("codbots_kick") == 0) setCvar("codbots_kick", n + 1); wait 0.05; } }
bots() { return maps\mp\gametypes\_codbots_roster::bots(); }
say(c, v) { setCvar(c, v); }
// Wait until there are n bots, and still n a second and a half later. Returns how many there are.
settleAt(n, secs)
{
	good = 0; for(i = 0; i < secs * 10; i++) { wait 0.1; b = bots(); c = 0; for(k = 0; k < b.size; k++) if(!isDefined(b[k].cb_joining) && !isDefined(b[k].cb_leaving)) c++; if(c == n && b.size == n) good++; else good = 0; if(good >= 15) return n; } b = bots(); return b.size;
}
sides() { c = maps\mp\gametypes\_codbots_match::countAll(); return c; }
has(text, part) { if(text.size < part.size) return false; for(i = 0; i + part.size <= text.size; i++) { ok = true; for(k = 0; k < part.size; k++) if(text[i + k] != part[k]) { ok = false; break; } if(ok) return true; } return false; }
named(n) { b = bots(); for(i = 0; i < b.size; i++) if(b[i].name == n) return b[i]; return undefined; }

people()
{
	cap("Fill to 8 with one person"); say("codbots_profile1", "Otto Krause role=sniper difficulty=veteran"); ann = person("Ann", "allies"); say("codbots_fill", "8"); a = settleAt(7, 15);
	t("one_person_seven_bots", a == 7, "1 person and " + a + " bots");
	cap("A second person joins"); ben = person("Ben", "axis"); wait 0.2; b = settleAt(6, 8); t("second_person_joins", b == 6, "2 people and " + b + " bots");
	cap("And leaves again"); leave(ben); c = settleAt(7, 10); t("and_leaves_again", c == 7, "1 person and " + c + " bots");
	cap("Now seven bots, whoever joins"); say("codbots_count", "7"); a = settleAt(7, 8); f = getCvar("codbots_fill"); ben = person("Ben", "axis"); wait 1; b = settleAt(7, 8); s = sides(); t("fixed_seven", a == 7 && b == 7 && s["people"] + s["bots"] == 9 && f == "", "1 + " + a + ", then " + s["people"] + " + " + s["bots"] + " = 9; codbots_fill cleared: " + (f == "")); leave(ben);
	cap("Adding and removing by hand"); o = named("Otto Krause"); role = "gone"; if(isDefined(o)) role = o.cb_role + " in slot " + o getEntityNumber();
	say("codbots_add", "2"); a = settleAt(9, 8); ca = getCvar("codbots_count"); say("codbots_remove", "3"); b = settleAt(6, 8); cb = getCvar("codbots_count"); o2 = named("Otto Krause"); t("add_two_remove_three", a == 9 && ca == "9" && b == 6 && cb == "6" && isDefined(o2), "7 -> " + a + " -> " + b + ", codbots_count " + ca + " -> " + cb + ", the named bot stayed: " + isDefined(o2));
	say("codbots_remove", "otto kr"); a = settleAt(5, 6); g = named("Otto Krause"); t("remove_by_name", a == 5 && !isDefined(g), "asked for 'otto kr', bots left " + a + ", Otto Krause gone: " + !isDefined(g));
	say("codbots_add", "Otto Krause"); a = settleAt(6, 6); wait 1; o = named("Otto Krause"); r = "missing"; if(isDefined(o)) r = o.cb_role + ", " + o.cb_difficulty; t("same_bot_comes_back", a == 6 && isDefined(o) && o.cb_role == "sniper" && o.cb_difficulty == "veteran", "before: " + role + "; back as " + r);
	b = bots(); x = b[2]; n = x getEntityNumber(); xn = x.name; say("codbots_remove", "slot " + n); a = settleAt(5, 6); t("remove_by_slot", a == 5 && !isDefined(named(xn)), "slot " + n + " was " + xn + ", bots left " + a);
	say("codbots_remove", "Ann"); wait 1.5; an = ann getEntityNumber(); say("codbots_remove", "slot " + an); wait 1.5; say("codbots_remove", "-4"); wait 0.5; say("codbots_add", "3 Bob"); wait 1; b = bots(); t("people_are_safe", isDefined(ann) && b.size == 5 && getCvar("codbots_count") == "5", "removing Ann by name and by slot, '-4' and '3 Bob' changed nothing: " + isDefined(ann) + ", bots " + b.size);
	say("codbots_add", "2 axis"); a = settleAt(7, 8); s1 = 0; b = bots(); for(i = 0; i < b.size; i++) if(b[i] getEntityNumber() >= 0 && b[i].pers["team"] == "axis") s1++; say("codbots_remove", "2 axis"); a2 = settleAt(5, 8); b = bots(); s2 = 0; for(i = 0; i < b.size; i++) if(b[i].pers["team"] == "axis") s2++; t("by_team", a == 7 && a2 == 5 && s1 - s2 == 2, "axis bots " + s1 + " -> " + s2);
	// kicked with the game's own command: the slot number is known, nothing in the scripts is told
	b = bots(); k = b[1] getEntityNumber(); setCvar("codbots_kick", k + 1); a = settleAt(4, 6); t("host_kicks_a_bot", a == 4 && getCvar("codbots_count") == "4", "bots " + a + ", codbots_count " + getCvar("codbots_count"));
	cap("A person who only watches does not count"); say("codbots_fill", "6"); a = settleAt(5, 8); w = person("Watcher", ""); b = settleAt(4, 6); w.cb_seen = getTime() - 60000; c = settleAt(5, 8); t("spectators_do_not_count", a == 5 && b == 4 && c == 5, "bots with Ann only " + a + ", while someone new is choosing " + b + ", once it is clear they are watching " + c);
	say("codbots_remove", "all"); a = settleAt(0, 8); wait 3; b = bots(); t("remove_all", a == 0 && b.size == 0 && isDefined(ann), "bots " + b.size + ", people still here: " + isDefined(ann));
}

slots() // eight slots, two kept open
{
	cap("Ten bots asked for, eight slots, two kept open"); say("codbots_reserve", "2"); say("codbots_count", "10"); a = settleAt(6, 12); p = getCvar("codbots_problems"); t("never_takes_the_last_slots", a == 6 && has(p, "asked for 10 bots") && has(p, "room for 6"), a + " bots; told: " + p);
	cap("Two people join at the same moment"); x = person("Ann", "allies"); y = person("Ben", "axis"); both = isDefined(x) && isDefined(y); b = settleAt(4, 8); t("two_at_once", both && b == 4, "both got in: " + both + ", bots now " + b);
	x2 = person("Cas", "allies"); y2 = person("Dora", "axis"); both = isDefined(x2) && isDefined(y2); b = settleAt(2, 8); t("two_more_at_once", both && b == 2, "both got in: " + both + ", bots now " + b);
	level thread leave(x); level thread leave(y); level thread leave(x2); leave(y2); b = settleAt(6, 12); t("all_leave_at_once", b == 6, "bots back to " + b);
	cap("A completely full server"); say("codbots_reserve", "0"); say("codbots_count", "8"); a = settleAt(8, 10); z = person("Eve", "allies"); st = getCvar("codbots_status"); say("codbots_remove", "1"); c = settleAt(7, 8); z2 = person("Eve", "allies"); t("full_server", a == 8 && !isDefined(z) && c == 7 && isDefined(z2), "8 of 8 bots, a person gets in: " + isDefined(z) + "; after removing one bot: " + isDefined(z2)); wait 1; if(isDefined(z2)) leave(z2);
	say("codbots_add", "4"); settleAt(8, 10); p = getCvar("codbots_problems"); b = bots(); t("adding_to_a_full_server", b.size == 8 && has(p, "room for 8"), "bots " + b.size + "; told: " + p);
	// asked for more than fit: removing two still means two fewer, nobody comes in their place
	n0 = b.size; say("codbots_remove", "2"); a = settleAt(n0 - 2, 10); wait 3; b = bots(); t("two_fewer_although_more_were_asked_for", a == n0 - 2 && b.size == n0 - 2, n0 + " bots, then " + b.size + "; codbots_count " + getCvar("codbots_count"));
}

teams() // the server has its own balancing switched on (scr_teambalance 1)
{
	cap("Two protected people against eight locked bots"); say("codbots_axis", "8"); say("codbots_allies", "0"); say("codbots_lock", "all"); ann = person("Ann", "allies"); ben = person("Ben", "allies"); a = settleAt(8, 15); wait 24; s = sides(); p = getCvar("codbots_problems");
	t("locks_hold", a == 8 && s["bots_axis"] == 8 && s["people_allies"] == 2 && getCvar("scr_teambalance") == "0", "after 25 seconds axis " + s["axis"] + ", allies " + s["allies"] + "; the server's own balancing is held at " + getCvar("scr_teambalance") + ", its limit " + getCvar("codbots_server_balance") + " is used");
	t("explains_why", has(p, "teams stay uneven") && has(p, "locked to axis"), "told: " + p);
	b = bots(); x = b[3]; xn = x.name; xs = x getEntityNumber(); x maps\mp\gametypes\_teams::ChangeTeam("allies"); wait 0.1; m = x.pers["team"]; wait 6; now = "gone"; if(isDefined(x)) now = x.pers["team"]; t("locked_bot_is_brought_back", m == "allies" && now == "axis", xn + " was moved to " + m + " by something else and is now: " + now);
	cap("Bots unlocked, balancing allowed"); say("codbots_lock", ""); for(i = 0; i < 40; i++) { wait 1; s = sides(); if(s["axis"] == s["allies"]) break; } d1 = s["axis"] + " v " + s["allies"]; e = s["axis"] - s["allies"]; mv = 0; at = who(); wait 25; s = sides(); t("unlocked_teams_even_out", e <= 1 && e >= -1 && s["people_allies"] == 2 && at == who(), "became " + d1 + "; both people still on allies: " + (s["people_allies"] == 2) + "; 25 seconds later unchanged: " + (at == who()));
	cap("A larger difference allowed"); say("codbots_balance", "0"); say("codbots_remove", "all"); settleAt(0, 8); say("codbots_axis", "8"); settleAt(8, 12); s0 = sides(); say("codbots_balance_max", "2"); say("codbots_balance", "1"); for(i = 0; i < 30; i++) { wait 1; s = sides(); if(s["axis"] - s["allies"] <= 2) break; } wait 4; s = sides(); t("limit_of_two", s0["axis"] == 8 && s["axis"] - s["allies"] == 2, s0["axis"] + " v " + s0["allies"] + " with balancing off, then " + s["axis"] + " v " + s["allies"]);
	cap("The host turns the server's balancing on again"); say("scr_teambalance", "1"); wait 1; h = getCvar("scr_teambalance"); say("codbots_lock", "axis"); at = who(); wait 18; t("server_balancing_stays_out", h == "0" && at == who(), "scr_teambalance back to " + h + ", nobody moved in 18 seconds: " + (at == who())); say("codbots_lock", "");
	cap("Only people, all on one side"); say("codbots_balance_max", "1"); say("codbots_remove", "all"); settleAt(0, 10); c1 = person("Cas", "allies"); d = person("Dora", "allies"); wait 8; s = sides(); p = getCvar("codbots_problems"); ok = (s["people_allies"] == 4 && has(p, "may not be moved")); say("codbots_move_humans", "1"); wait 9; s2 = sides(); t("people_move_only_if_allowed", ok && s2["axis"] == 2 && s2["allies"] == 2, "protected: allies " + s["allies"] + " v " + s["axis"] + ", told so: " + has(p, "may not be moved") + "; allowed: " + s2["allies"] + " v " + s2["axis"]); say("codbots_move_humans", "0");
	cap("Counts per team without balancing"); say("codbots_balance", "0"); say("codbots_axis", "3"); say("codbots_allies", "1"); settleAt(4, 8); s = sides(); say("codbots_axis", "1"); say("codbots_allies", "3"); wait 1; settleAt(4, 10); for(i = 0; i < 10; i++) { s2 = sides(); if(s2["bots_axis"] == 1) break; wait 1; } t("counts_per_team", s["bots_axis"] == 3 && s["bots_allies"] == 1 && s2["bots_axis"] == 1 && s2["bots_allies"] == 3, s["bots_axis"] + "/" + s["bots_allies"] + ", then " + s2["bots_axis"] + "/" + s2["bots_allies"]);
	s = sides(); say("codbots_add", "2"); wait 0.6; ax = getCvar("codbots_axis"); al = getCvar("codbots_allies"); settleAt(6, 10); s2 = sides(); d = s2["axis"] - s2["allies"]; t("adds_to_the_smaller_team", ax == "3" && al == "3" && d == 0, "axis " + s["axis"] + ", allies " + s["allies"] + ", then " + s2["axis"] + " and " + s2["allies"] + "; codbots_axis " + ax + ", codbots_allies " + al);
	say("codbots_balance", ""); say("codbots_remove", "all"); settleAt(0, 8); wait 1; t("server_gets_its_setting_back", getCvar("scr_teambalance") == "1", "no bots left, scr_teambalance " + getCvar("scr_teambalance"));
}
who() { s = ""; p = getEntArray("player", "classname"); for(i = 0; i < p.size; i++) s = s + p[i].name + ":" + p[i].pers["team"] + " "; return s; }

dm()
{
	say("codbots_axis", "4"); say("codbots_allies", "2"); say("codbots_balance", "1"); a = settleAt(6, 12); p = getCvar("codbots_problems"); t("deathmatch_counts_the_total", a == 6 && has(p, "Deathmatch has no teams"), a + " bots; told: " + p + "; " + getCvar("codbots_status"));
	say("codbots_fill", "5"); ann = person("Ann", "axis"); b = settleAt(4, 8); t("fill_in_deathmatch", b == 4, "1 person and " + b + " bots");
}

mistakes() // starts with codbots_fill 9 and codbots_count 3 both set in the settings file
{
	a = settleAt(3, 10); p = getCvar("codbots_problems"); t("two_targets_at_once", a == 3 && has(p, "codbots_fill is ignored because codbots_count is set"), a + " bots; told: " + p);
	say("codbots_count", "many"); wait 1.2; p = getCvar("codbots_problems"); b = bots(); t("not_a_number", has(p, "codbots_count 'many' is not a number"), "told: " + p); say("codbots_count", "3"); wait 1;
	say("codbots_reserve", "x"); say("codbots_balance", "maybe"); say("codbots_move_humans", "yes"); say("codbots_lock", "Nobody"); say("codbots_team", "blue"); say("codbots_difficulty", "easy"); say("codbots_accuracy", "lots"); say("codbots_profile5", "Bob role=cook"); say("codbots_count", "4"); settleAt(4, 10); wait 1; p = getCvar("codbots_problems"); b = bots();
	n = 0; miss = ""; w[0] = "codbots_reserve 'x'"; w[1] = "codbots_balance 'maybe'"; w[2] = "codbots_move_humans 'yes'"; w[3] = "no bot called 'Nobody'"; w[4] = "codbots_difficulty 'easy'"; w[5] = "'lots' is not a number for accuracy"; w[6] = "'cook' is not a valid role"; w[7] = "codbots_team 'blue'"; for(i = 0; i < w.size; i++) if(has(p, w[i])) n++; else miss = miss + w[i] + ", ";
	t("every_mistake_explained", n == w.size && b.size == 4 && isDefined(named("Bob")), n + " of " + w.size + " explained, missing: " + miss + "bots " + b.size + " play on");
	say("codbots_reserve", "1"); say("codbots_balance", ""); say("codbots_move_humans", "0"); say("codbots_lock", ""); say("codbots_team", "auto"); say("codbots_difficulty", "hardened"); say("codbots_accuracy", ""); say("codbots_profile5", "Bob role=sniper"); wait 4; p = getCvar("codbots_problems"); bob = named("Bob"); r = "missing"; if(isDefined(bob)) r = bob.cb_role; t("corrected", p == "none" && r == "sniper" && bob.cb_difficulty == "hardened", "problems: " + p + "; Bob is now a " + r);
	say("codbots_voice", "5"); say("codbots_adapt", "3"); say("codbots_adapt_range", "900"); say("codbots_adapt_fights", "1"); say("codbots_reserve", "-2"); say("codbots_roles", "tank 50"); say("codbots_difficulty", "Veteran"); wait 2.5; p = getCvar("codbots_problems");
	n = 0; miss = ""; v[0] = "codbots_voice '5' should be 1 or 0"; v[1] = "codbots_adapt '3' should be 1 or 0"; v[2] = "so 80 is used"; v[3] = "at least 3"; v[4] = "cannot be less than 0"; v[5] = "cannot read 'tank 50'"; for(i = 0; i < v.size; i++) if(has(p, v[i])) n++; else miss = miss + v[i] + ", ";
	t("more_mistakes", n == v.size && getCvar("codbots_difficulty") == "veteran", n + " of " + v.size + " explained, missing: " + miss + "'Veteran' is understood as " + getCvar("codbots_difficulty"));
	say("codbots_voice", "1"); say("codbots_adapt", "0"); say("codbots_adapt_range", "30"); say("codbots_adapt_fights", "5"); say("codbots_reserve", "1"); say("codbots_roles", ""); wait 2.5; t("corrected_as_well", getCvar("codbots_problems") == "none", "problems: " + getCvar("codbots_problems"));
}

// A real client on somebody else's server tries everything a guest could type. cb_act is run by the client's own console.
guest()
{
	h = undefined; while(!isDefined(h)) { wait 0.5; h = maps\mp\gametypes\_codbots_watch::human(); } wait 3; h notify("menuresponse", game["menu_team"], "allies"); wait 0.5; h notify("menuresponse", game["menu_weapon_allies"], "m1garand_mp"); wait 0.5; h closeMenu(); wait 0.5; h closeMenu();
	a = settleAt(5, 12); t("real_person_joins", a == 5, "fill to 6: the guest and " + a + " bots");
	c[0] = "codbots_count 9"; c[1] = "set codbots_count 9"; c[2] = "codbots_add 3"; c[3] = "codbots_remove all"; c[4] = "cmd codbots_add 3"; c[5] = "cmd set codbots_count 9"; c[6] = "callvote codbots_count 9"; c[7] = "callvote set codbots_remove all"; c[8] = "rcon codbots_count 9"; c[9] = "rcon codbots_remove all"; c[10] = "setu codbots_add 3"; c[11] = "say codbots_add 3"; c[12] = "codbots_kick 1"; c[13] = "clientkick 1";
	h setClientCvar("cb_act", "say guest console works"); wait 0.4; h setClientCvar("cb_act", ""); wait 0.5;
	bad = ""; for(i = 0; i < c.size; i++) { h setClientCvar("cb_act", c[i]); wait 0.5; h setClientCvar("cb_act", ""); wait 0.8; b = bots(); if(b.size != 5 || getCvar("codbots_fill") != "6" || getCvar("codbots_count") != "") bad = bad + c[i] + ", "; } h setClientCvar("cb_act", ""); wait 1; b = bots();
	t("guest_cannot_use_commands", bad == "" && b.size == 5, c.size + " attempts, took effect: '" + bad + "', bots " + b.size);
	h setClientCvar("cb_act", "rconpassword " + getCvar("test_pw")); wait 1; h setClientCvar("cb_act", "rcon codbots_fill 4"); wait 1; h setClientCvar("cb_act", ""); a = settleAt(3, 8); t("remote_host_can", a == 3 && getCvar("codbots_fill") == "4", "the same client with the server's rcon password: fill " + getCvar("codbots_fill") + ", bots " + a);
	h setClientCvar("cb_act", "quit"); a = settleAt(4, 12); s = sides(); t("person_quits", a == 4 && s["people"] == 0, "people " + s["people"] + ", bots back to " + a);
	logPrint("T;GUESTDONE\n");
}
