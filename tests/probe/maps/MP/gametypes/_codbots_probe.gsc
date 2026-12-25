// Script-only capability probe. Results go to games_mp.log as "PROBE;..." lines.
main()
{
	wait 5; // the engine rejects connects in the first ~3 s
	bot = addtestclient();
	wait 0.5;
	if(!isPlayer(bot)) { logPrint("PROBE;add;FAIL\n"); return; }
	logPrint("PROBE;add;" + bot getEntityNumber() + ";" + bot.name + "\n");
	bot notify("menuresponse", game["menu_team"], "axis");
	wait 0.5;
	bot notify("menuresponse", game["menu_weapon_axis"], "kar98k_mp");
	wait 1;
	bot report("spawned");

	// 1. What does the engine do with an unattended test client?
	for(i = 0; i < 12; i++) { wait 1; bot report("idle"); }

	// 2. Does setplayerangles hold, and does the body follow it?
	bot setPlayerAngles((0,90,0));
	wait 0.05; bot report("angles90_1frame");
	wait 2; bot report("angles90_2s");

	// 3. Can a script stop the engine's own input?
	bot freezeControls(true);
	wait 0.2; bot report("frozen_start");
	wait 4; bot report("frozen_4s");

	// 4. linkto: does it carry the player, and does it respect walls?
	o = spawn("script_origin", bot.origin);
	bot linkto(o);
	o moveto(bot.origin + (1500,0,0), 3);
	for(i = 0; i < 4; i++) { wait 1; bot report("linked"); }
	bot unlink();
	bot freezeControls(false);
	wait 1; bot report("end");
}

report(tag)
{
	logPrint("PROBE;" + tag + ";t=" + getTime() + ";state=" + self.sessionstate + ";hp=" + self.health + ";pos=" + self.origin + ";ang=" + self.angles
		+ ";weap=" + self getCurrentWeapon() + ";clip=" + self getWeaponSlotClipAmmo("primary") + ";atk=" + self attackButtonPressed() + ";use=" + self useButtonPressed() + ";ground=" + self isOnGround() + "\n");
}
