// For people watching a test: closes the join menus and points every spectator's camera at the bot.
main()
{
	turn = 0; since = getTime();
	for(;;)
	{
		wait 0.5;
		bot = undefined;
		// follow each bot in turn, eight seconds at a time, preferring ones on the move
		if(getTime() - since > 8000) { turn++; since = getTime(); }
		if(isDefined(level.codbots)) for(k = 0; k < 24; k++)
		{
			s = (turn + k) % 24; if(!isDefined(level.codbots[s])) continue;
			if(!isDefined(bot)) bot = level.codbots[s];
			if(isDefined(level.codbots[s].nav_state) && level.codbots[s].nav_state == "moving") { bot = level.codbots[s]; turn = s; break; }
		}
		players = getEntArray("player", "classname");
		for(i = 0; i < players.size; i++)
		{
			p = players[i];
			if(maps\mp\gametypes\_codbots::isEngineBot(p getEntityNumber()) || p.sessionstate != "spectator") continue;
			if(!isDefined(p.watchwait)) p.watchwait = 0;
			p.watchwait++;
			if(p.watchwait > 2 && p.watchwait < 6) p closeMenu();
			if(isDefined(bot)) p.spectatorclient = bot getEntityNumber(); else p.spectatorclient = -1;
		}
	}
}
// First player who is not a test client, or undefined.
human()
{
	players = getEntArray("player", "classname");
	for(i = 0; i < players.size; i++)
		if(!isDefined(players[i].codbot) && !isDefined(players[i].cb_ashuman) && !maps\mp\gametypes\_codbots::isEngineBot(players[i] getEntityNumber())) return players[i];
	return undefined;
}
