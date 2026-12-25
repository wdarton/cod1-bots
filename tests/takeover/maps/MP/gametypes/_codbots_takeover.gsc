// A person takes the slot a bot just left. Nothing of the bot's may remain.
main()
{
	h = undefined;
	while(!isDefined(h)) { wait 0.5; h = maps\mp\gametypes\_codbots_watch::human(); }
	h thread check(h); // runs on the player, so it ends if they leave
}
check(h)
{
	slot = h getEntityNumber();
	v("same_slot", slot == getCvarInt("test_slot"), "bot had slot " + getCvar("test_slot") + ", you have slot " + slot);
	v("not_a_bot", !(maps\mp\gametypes\_codbots::isEngineBot(slot)) && !isDefined(h.codbot) && !isDefined(level.codbots[slot]), "engine and mod both see a person");
	v("input_cleared", getCvar("codbots_in" + slot) == "0", "no bot input left in the slot");
	while(h.sessionstate != "playing") wait 0.25;
	for(k = 0; k < 3; k++)
	{
		h iPrintLnBold("^3Hands off^7 keyboard and mouse for 5 seconds"); wait 2.5;
		o = h.origin; a = h.angles; c = h getWeaponSlotClipAmmo("primary"); wait 5;
		still = (distance(o, h.origin) < 2 && distance(a, h.angles) < 1 && c == h getWeaponSlotClipAmmo("primary"));
		if(still || k == 2) break;
		h iPrintLnBold("You moved, trying again"); wait 1.5;
	}
	v("hands_off", still, "with no input you do not move, turn or fire");
	h iPrintLnBold("^3Now walk around and fire a few shots");
	moved = 0; fired = false; l = h.origin; c = h getWeaponSlotClipAmmo("primary");
	for(i = 0; i < 600 && (moved < 400 || !fired); i++)
	{
		wait 0.1; moved = moved + distance(l, h.origin); l = h.origin;
		if(h getWeaponSlotClipAmmo("primary") < c) fired = true; c = h getWeaponSlotClipAmmo("primary");
	}
	v("full_control", moved >= 400 && fired, "you walked " + (int)moved + " units and fired: " + fired);
	iPrintLnBold("^2Done.^7 See the results window"); logPrint("V;END\n");
}
v(name, ok, note) { r = "FAIL"; if(ok) r = "PASS"; logPrint("V;" + r + ";" + name + ";" + note + "\n"); iPrintLn(r + " " + name); }
