// Playtest staging: the bot has no routes yet, so bring it near the player and walk it straight at them.
main()
{
	last = "";
	for(;;)
	{
		wait 0.5;
		otto = undefined;
		if(isDefined(level.codbots)) for(s = 0; s < 16; s++) if(isDefined(level.codbots[s])) { otto = level.codbots[s]; break; }
		h = maps\mp\gametypes\_codbots_watch::human();
		if(!isDefined(h) || !isDefined(otto)) continue;
		if(!isDefined(h.told)) { h.told = true; logPrint("V;INFO;hosted;you are slot " + h getEntityNumber() + ", " + otto.name + " is slot " + otto getEntityNumber() + "\n"); }
		if(h.sessionstate != "playing" || otto.sessionstate != "playing") { last = ""; continue; }
		if(last == "")
		{
			last = "on";
			stage(otto, h);
			h iPrintLnBold("^3" + otto.name + "^7 is nearby and coming for you");
		}
		if(!isDefined(otto.playnext) || getTime() > otto.playnext) { otto.playnext = getTime() + 4000; otto maps\mp\gametypes\_codbots_nav::moveTo(h.origin); }
	}
}
stage(otto, h)
{
	sp = getEntArray("mp_teamdeathmatch_spawn", "classname");
	best = undefined; bd = 100000;
	for(i = 0; i < sp.size; i++)
	{
		d = distance(sp[i].origin, h.origin);
		if(d > 600 && d < bd) { best = sp[i]; bd = d; }
	}
	if(isDefined(best)) otto setOrigin(best.origin);
}
