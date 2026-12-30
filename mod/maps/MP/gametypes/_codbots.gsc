// CodBots: bot population and the think loop. Bots play through the engine's normal player input.
//   _codbots_nav.gsc     gets them from place to place       _codbots_fight.gsc   handles enemies
//   _codbots_sight.gsc   bushes and hedges block the view   _codbots_goal.gsc    the mode's objective, asked for here:
//   _codbots_hq.gsc      what to do in Headquarters         _codbots_sd.gsc      what to do in Search and Destroy
//   _codbots_re.gsc      what to do in Retrieval            _codbots_bel.gsc     what to do in Behind Enemy Lines
//   _codbots_team.gsc    call-outs, pairs, and what people on the team say
//   _codbots_match.gsc   how many bots, on which team, and the host's commands
//   _codbots_skill.gsc   difficulty and adaptation           _codbots_roster.gsc  profiles, roles, weapons
// Loaded from AWE's _user_Ravir_admin hook, so AWE's own files stay unmodified.
// Needs the CodBots game_mp_x86.dll in the same mod folder for walking and firing.
//
// Host settings are described at the top of the script that uses them, and all together in codbots_example.cfg.
//             codbots_patrol 1    walk between points of interest when nobody is in sight
main()
{
	defaultCvar("codbots_native", "0");   // set to 1 by the CodBots game DLL
	defaultCvar("codbots_nextname", "");
	defaultCvar("codbots_add", "0");
	defaultCvar("codbots_name", "");
	defaultCvar("codbots_team", "auto");
	defaultCvar("codbots_weapon", "");
	defaultCvar("codbots_patrol", "1");
	for(i = 0; i < 64; i++)
	{
		setCvar("codbots_in" + i, "0");           // input for the bot in this slot
		defaultCvar("codbots_bot" + i, "0");      // kept at 1 by the DLL while a test client owns the slot
	}
	level.codbots = [];
	maps\mp\gametypes\_codbots_match::init();
	maps\mp\gametypes\_codbots_fight::init();
	maps\mp\gametypes\_codbots_skill::init();
	maps\mp\gametypes\_codbots_roster::init();
	level thread maps\mp\gametypes\_codbots_nav::init();
	level thread maps\mp\gametypes\_codbots_sight::init();
	maps\mp\gametypes\_codbots_goal::init();
	wait 0.5;
	maps\mp\gametypes\_codbots_match::followSwap();
	readoptBots();
	wait 4.5; // the engine rejects test clients in the first seconds of a map
	maps\mp\gametypes\_codbots_match::run();
}

// map_restart keeps test clients connected but clears script state. Take back the ones that are ours.
readoptBots()
{
	players = getEntArray("player", "classname");
	for(slot = 0; slot < 64; slot++)
	{
		keep = getCvar("codbots_keep" + slot);
		if(keep == "")
			continue;
		bot = undefined;
		for(i = 0; i < players.size; i++)
			if(players[i] getEntityNumber() == slot && isEngineBot(slot))
				bot = players[i];
		if(!isDefined(bot)) { setCvar("codbots_keep" + slot, ""); continue; }
		k = maps\mp\gametypes\_codbots_skill::split(keep, " "); // team, profile number, weapon or "-"
		describe(bot, (int)maps\mp\gametypes\_codbots_skill::number(k[1]), k[2]);
		team = k[0]; if(isDefined(bot.pers["team"]) && (bot.pers["team"] == "axis" || bot.pers["team"] == "allies")) team = bot.pers["team"]; // still known after a round; the teams may have been swapped
		manage(bot, team);
	}
}

defaultCvar(name, value)
{
	if(getCvar(name) == "")
		setCvar(name, value);
}

// One bot. Without a name: the next unused profile that fits, or a made-up one. An empty team means the smaller one.
// force: this team, whatever the profile says.
addNext(name, team, force)
{
	weapon = getCvar("codbots_weapon"); if(name == "") { name = getCvar("codbots_name"); if(name != "") setCvar("codbots_name", ""); } if(weapon != "") setCvar("codbots_weapon", "");
	if(level.cb_bel) { team = "axis"; force = true; } // everybody begins there, and the game picks those who change sides
	want = team; if(want == "") want = "auto"; no = 0;
	if(name != "") no = maps\mp\gametypes\_codbots_roster::profileNamed(name);
	else if(weapon == "") { no = maps\mp\gametypes\_codbots_roster::unusedProfile(want); if(no == 0 && force) no = maps\mp\gametypes\_codbots_roster::unusedProfile("auto"); }
	if(no > 0)
	{
		p = maps\mp\gametypes\_codbots_roster::profile(no); name = p["name"];
		if(isDefined(p["team"]) && !force) team = p["team"];
	}
	if(team == "") team = maps\mp\gametypes\_codbots_roster::smallerTeam();
	if(name == "") name = maps\mp\gametypes\_codbots_roster::freeName(team);
	return connect(name, team, weapon, no);
}
// One bot with everything given. An empty weapon leaves role and weapon to the roster.
addBot(name, team, weapon) { return connect(name, team, weapon, 0); }

connect(name, team, weapon, profile)
{
	if(getCvarInt("scr_awe_bots") > 0)
	{
		botLog("add;refused;scr_awe_bots is on, so AWE would also add bots");
		return undefined;
	}
	setCvar("codbots_nextname", name);
	bot = addtestclient();
	setCvar("codbots_nextname", "");
	if(!isPlayer(bot))
	{
		botLog("add;failed;server full or map still starting");
		return undefined;
	}
	if(weapon == "") weapon = "-";
	describe(bot, profile, weapon);
	manage(bot, team);
	return bot;
}
// Attach what the host said about this bot.
describe(bot, no, weapon)
{
	bot.cb_profile = undefined; bot.cb_profileno = no; bot.cb_rolefixed = undefined; bot.cb_role = undefined; bot.cb_team = undefined; bot.cb_weapon = undefined; bot.cb_keepweapon = weapon;
	if(no > 0) bot.cb_profile = maps\mp\gametypes\_codbots_roster::profile(no);
	if(weapon != "-") bot.cb_profile["weapon"] = weapon;
	if(!isDefined(bot.pers["cb_mood"])) bot.pers["cb_mood"] = maps\mp\gametypes\_codbots_roster::randomMood(); // the same in every round
	bot.cb_mood = bot.pers["cb_mood"];
	if(!isDefined(bot.cb_profile)) return;
	if(isDefined(bot.cb_profile["role"])) bot.cb_rolefixed = bot.cb_profile["role"];
	if(isDefined(bot.cb_profile["personality"])) bot.cb_mood = bot.cb_profile["personality"]; else bot.cb_mood = "steady";
}

manage(bot, team)
{
	slot = bot getEntityNumber(); if(level.cb_bel) { team = "axis"; bot thread maps\mp\gametypes\_codbots_bel::lives(); }
	setCvar("codbots_keep" + slot, team + " " + bot.cb_profileno + " " + bot.cb_keepweapon);
	bot.codbot = true; bot.cb_joining = team;
	bot.cb_shots = 0; bot.cb_hits = 0; bot.cb_covers = 0; bot.cb_flanks = 0; bot.cb_relocates = 0; // counted for the tests
	level.codbots[slot] = bot;
	bot.nav_state = "idle"; bot.nav_crouch = false;
	level thread releaseOnDisconnect(bot, slot);
	bot setInput(0);
	bot thread join(team);
}

// Clears everything tied to the slot, so a human who takes it next inherits nothing.
releaseOnDisconnect(bot, slot)
{
	name = bot.name; team = "none";
	// 1.5 frees the player entity without a usable "disconnect" notify, so watch the entity itself.
	while(isDefined(bot) && isPlayer(bot))
	{
		name = bot.name; team = maps\mp\gametypes\_codbots_match::teamOf(bot);
		wait 0.05;
	}
	setCvar("codbots_in" + slot, "0");
	setCvar("codbots_keep" + slot, "");
	level.codbots[slot] = undefined;
	botLog("released;slot=" + slot);
	maps\mp\gametypes\_codbots_match::hasLeft(slot, name, team);
}

// Ask the engine, not the script, whether a slot belongs to a test client.
isEngineBot(slot)
{
	return (getCvarInt("codbots_bot" + slot) == 1);
}

join(team)
{
	self endon("disconnect");
	wait 0.4;
	if(!isDefined(self.pers["team"]) || self.pers["team"] != team || !isDefined(self.pers["weapon"])) self notify("menuresponse", game["menu_team"], team); // not after a round: still on it, with a weapon
	wait 0.1;
	self thread maps\mp\gametypes\_codbots_roster::armory(); // picks a role and a weapon, now and after any team change
	self thread answerAweMenu();
	self thread think();
	for(i = 0; i < 40 && self.sessionstate != "playing"; i++) wait 0.1;
	self.cb_joining = undefined; wait 0.3;
	botLog("joined;slot=" + self getEntityNumber() + ";" + self.pers["team"] + ";" + self.sessionstate + ";" + self getCurrentWeapon());
}

// AWE's secondary weapon menu blocks a spawn until answered; "close" keeps the normal loadout.
answerAweMenu()
{
	self endon("disconnect");
	for(;;)
	{
		if(isDefined(self.awe_weaponselectmsg))
			self notify("menuresponse", game["menu_weapon_" + self.pers["team"]], "close");
		wait 0.5;
	}
}

think()
{
	self endon("disconnect");
	self.nav_state = "idle"; self.nav_stuckcount = 0; self.nav_lost = 0; frame = 0; self.cb_ver = 0;
	if(!isDefined(self.cb_role)) self.cb_role = "rifleman";
	if(!isDefined(self.cb_shots)) { self.cb_shots = 0; self.cb_hits = 0; self.cb_covers = 0; self.cb_flanks = 0; self.cb_relocates = 0; }
	self.wd_shots = self.cb_shots; self maps\mp\gametypes\_codbots_skill::refresh();
	self maps\mp\gametypes\_codbots_fight::reset();
	for(;;)
	{
		wait 0.05;
		// The killcam runs in the "spectator" state while the bot still has a team and weapon.
		killcam = (self.sessionstate == "spectator" && self.pers["team"] != "spectator" && isDefined(self.pers["weapon"]));
		if(self.sessionstate == "dead" || killcam)
		{
			// Out until the next round: only the killcam can be skipped.
			if(level.cb_rounds && !isDefined(self.killcam)) { self setInput(0); wait 0.4; continue; }
			// Skip the killcam and respawn the way a player does: press use.
			self setInput(64); wait 0.1; self setInput(0); wait 0.4;
			continue;
		}
		if(self.sessionstate != "playing")
		{
			self setInput(0);
			continue;
		}
		if(level.cb_bel && self maps\mp\gametypes\_codbots_bel::between()) { if(self.nav_state != "idle") self maps\mp\gametypes\_codbots_nav::stopMoving(); self setInput(0); continue; }
		if(!isDefined(self.codbot_life) || self.codbot_life != self.deaths) // new life, old route no longer applies
		{
			self.codbot_life = self.deaths; self.cb_spawned = getTime();
			self.cb_ver = 0; self.wd_pos = undefined; // the wait for a respawn is not standing still
			if(self.nav_state != "idle") self maps\mp\gametypes\_codbots_nav::stopMoving();
			self maps\mp\gametypes\_codbots_fight::reset(); self findPerch(); self maps\mp\gametypes\_codbots_goal::newLife();
		}

		if(self.cb_ver != level.cb_version && isDefined(self.cb_role)) // new life, new role, or the host changed something
		{
			self maps\mp\gametypes\_codbots_skill::refresh();
			self maps\mp\gametypes\_codbots_roster::checkIssued();
		}
		self watchdog();
		if(isDefined(self.codbot_busy)) // something else is driving
			continue;
		frame++;
		if((frame + self getEntityNumber()) % 2 == 0)
			self maps\mp\gametypes\_codbots_fight::perceive();
		if(self maps\mp\gametypes\_codbots_fight::act())
			continue;
		self maps\mp\gametypes\_codbots_goal::check();
		if(self.nav_state == "moving")
		{
			self maps\mp\gametypes\_codbots_nav::navStep();
			continue;
		}
		if(self.nav_state == "idle" || self.nav_state == "failed" || self.nav_state == "arrived")
			self choosePlace();
		if(self getWeaponSlotClipAmmo("primary") <= 2 && self getWeaponSlotAmmo("primary") > 0)
			self reload();
		else if(isDefined(self.nav_crouch) && self.nav_crouch && self.nav_state == "arrived")
			self setInput(32768); // stay low behind low cover
		else
			self setInput(0);
	}
}

// A bot that has not moved for 20 seconds without a reason has lost its way. Say what it was doing and start it afresh.
watchdog()
{
	now = getTime(); held = (isDefined(self.codbot_busy) || isDefined(self.codbot_hold) || !level.nav_ready || getCvarInt("codbots_patrol") < 1 || (self.cb_role == "sniper" && !self.f_visible) || self.cb_shots != self.wd_shots || self maps\mp\gametypes\_codbots_goal::waits());
	if(held || !isDefined(self.wd_pos) || distance(self.origin, self.wd_pos) > 40) { self.wd_pos = self.origin; self.wd_time = now; self.wd_snags = self.nav_stuckcount; self.wd_shots = self.cb_shots; return; }
	if(now - self.wd_time < 20000) return;
	if(isDefined(self.wd_last) && distance(self.origin, self.wd_last) < 60 && self.nav_stuckcount - self.wd_snags > 12) { botLog("wedged;" + self.name + ";" + self.origin); self.wd_last = undefined; self suicide(); return; } // walking into something for 40 seconds
	self.wd_last = self.origin;
	self.wd_time = now; known = "none"; if(isDefined(self.f_target)) known = "someone"; last = "none"; if(isDefined(self.f_last)) last = distance(self.f_last, self.origin) + " away " + (now - self.f_lasttime) + " ms ago"; pause = 0; if(isDefined(self.codbot_pause)) pause = self.codbot_pause - now;
	v = "0"; if(self.f_visible) v = "1";
	botLog("stuck;" + self.name + ";at " + self.origin + ";nav " + self.nav_state + self maps\mp\gametypes\_codbots_nav::whereTo() + ";mode " + self.f_mode + ";go " + self.f_go + ";visible " + v + ";target " + known + ";last seen " + last + ";health " + self.health + ";stance " + self getStance() + ";holding " + self getCurrentWeapon() + ";primary " + self getWeaponSlotWeapon("primary") + " " + self getWeaponSlotClipAmmo("primary") + "/" + self getWeaponSlotAmmo("primary") + ";pause " + pause + ";hurt " + (now - self.f_hurttime) + ";heard " + (now - self.f_heardtime) + ";dodge " + (self.f_dodge - now) + ";since " + (now - self.f_since) + ";next " + (self.f_next - now) + ";strike " + (now - self.f_strike) + ";yaw " + (int)self.angles[1] + ";off " + self.f_erry + ";input " + getCvar("codbots_in" + self getEntityNumber()));
	self maps\mp\gametypes\_codbots_nav::stopMoving(); self maps\mp\gametypes\_codbots_fight::reset();
	self.codbot_pause = undefined; self.codbot_paused = undefined; self.codbot_yaw = undefined;
}

// Some spawn points, such as the crow's nests on Ship, have no way down that the route data knows.
// A bot that starts there keeps watch from it, and gives the place up when there has been nobody to shoot at for a while.
findPerch()
{
	if(isDefined(self.cb_perch)) { self.cb_perch = undefined; self.codbot_hold = undefined; }
	if(!level.nav_ready || isDefined(self.codbot_hold) || getCvarInt("codbots_patrol") < 1) return;
	for(i = 0; i < level.nav_perch.size; i++) if(distance(self.origin, level.nav_perch[i]) < 40) { self.cb_perch = level.nav_perch[i]; self.cb_perchtime = getTime(); self.codbot_hold = true; return; }
}
perch()
{
	now = getTime();
	if(self.f_visible) self.cb_perchtime = now;
	if(distance(self.origin, self.cb_perch) > 120) { self.cb_perch = undefined; self.codbot_hold = undefined; return; } // no longer up there
	if(now - self.cb_perchtime > self maps\mp\gametypes\_codbots_goal::perchLimit()) { botLog("perch;" + self.name + ";" + self.origin); self suicide(); return; }
	if(!isDefined(self.codbot_yaw) || now % 3000 < 50) self.codbot_yaw = self bestView();
	self maps\mp\gametypes\_codbots_nav::look(self.codbot_yaw, 15, 6);
}

// Patrol: pause and look about, then head for another point of interest, busy crossings more often than quiet corners.
// Snipers stay longer, low down, and pick places with a long view.
choosePlace()
{
	if(isDefined(self.cb_perch)) { self perch(); return; }
	if(!level.nav_ready || getCvarInt("codbots_patrol") < 1 || isDefined(self.codbot_hold))
		return;
	sniper = (self.cb_role == "sniper"); now = getTime();
	if(self.nav_state == "failed" && self.nav_lost >= 3) { self maps\mp\gametypes\_codbots_nav::wander(); return; }
	if(self maps\mp\gametypes\_codbots_goal::leads() && self maps\mp\gametypes\_codbots_goal::place()) return;
	if(!isDefined(self.codbot_pause))
		self.codbot_pause = now + 500;
	else if(self.nav_state == "failed") // wait a moment, once, then pick somewhere else
	{
		self.nav_state = "idle";
		self.codbot_pause = now + 500;
	}
	else if(self.nav_state == "arrived" && !isDefined(self.codbot_paused))
	{
		self.codbot_paused = true; ease = 1.6 - self.s["aggression"] * 0.012; // bold bots hardly stop
		self.codbot_pause = now + (int)((800 + randomInt(2500)) * ease);
		if(sniper) { self.codbot_pause = now + 7000 + randomInt(8000); self.nav_crouch = true; }
		self.codbot_yaw = self bestView();
	}
	if(now < self.codbot_pause)
	{
		if(isDefined(self.codbot_yaw))
		{
			if(sniper && now % 4000 < 50) self.codbot_yaw = self bestView();
			self maps\mp\gametypes\_codbots_nav::look(self.codbot_yaw, 0, 8);
		}
		return;
	}
	if(self maps\mp\gametypes\_codbots_team::lags(now)) { if(!isDefined(self.codbot_yaw) || now % 3000 < 50) self.codbot_yaw = self bestView(); self maps\mp\gametypes\_codbots_nav::look(self.codbot_yaw, 0, 8); return; } // the others are not here yet
	self.codbot_paused = undefined; self.codbot_yaw = undefined; best = undefined; bv = -1; tries = 1; if(sniper) tries = 4;
	for(i = 0; i < 14 && tries > 0; i++)
	{
		p = level.nav_point[randomInt(level.nav_point.size)];
		o = level.nav_o[p["w"]];
		if(distance(o, self.origin) < 500 || (!sniper && p["kind"] == 2 && randomInt(100) < 40))
			continue;
		tries--; v = 0; if(sniper) v = longestView(o);
		if(v > bv) { bv = v; best = p; }
	}
	if(isDefined(best)) self maps\mp\gametypes\_codbots_nav::moveToWaypoint(best["w"]);
}
longestView(o)
{
	best = 0; e = o + (0,0,45);
	for(i = 0; i < 8; i++) { f = anglesToForward((0, i * 45, 0)); t = bulletTrace(e, e + (f[0] * 4000, f[1] * 4000, 0), false, undefined); v = t["fraction"] * 4000; if(v > best && maps\mp\gametypes\_codbots_sight::green(e, e + (f[0] * v, f[1] * v, 0))) v = v * 0.4; if(v > best) best = v; }
	return best;
}
// A direction worth watching: the longest of a few random views.
bestView()
{
	best = 0; yaw = self.angles[1]; e = self.origin + (0,0,45);
	for(i = 0; i < 5; i++) { y = randomInt(360); f = anglesToForward((0, y, 0)); t = bulletTrace(e, e + (f[0] * 3000, f[1] * 3000, 0), false, self); v = t["fraction"]; if(v > best && maps\mp\gametypes\_codbots_sight::green(e, e + (f[0] * 3000 * v, f[1] * 3000 * v, 0))) v = v * 0.4; if(v > best) { best = v; yaw = y; } }
	return yaw;
}

// Plain line of sight, used by tests. Combat has its own check that respects stance.
canSee(p)
{
	t = bulletTrace(self.origin + (0,0,60), p.origin + (0,0,40), false, self);
	return (t["fraction"] == 1);
}

reload()
{
	self setInput(2048); wait 0.1;
	self setInput(0);
	for(i = 0; i < 50 && self.sessionstate == "playing" && self getWeaponSlotClipAmmo("primary") <= 2 && !self.f_visible; i++)
	{
		wait 0.1;
		self maps\mp\gametypes\_codbots_fight::perceive();
	}
}

// Bit layout is documented in native/codbots_game.c. The top value marks the slot as managed.
setInput(bits)
{
	w = 0; if(isDefined(self.f_weapon)) w = self.f_weapon * 4194304; // weapon being switched to, if any
	n = 1073741824 + bits + w; if(isDefined(self.cb_go)) n = n + self.cb_go; // which way and how fast, in place of the movement keys
	setCvar("codbots_in" + self getEntityNumber(), n);
}

botLog(msg) { logPrint("CODBOTS;" + msg + "\n"); }
