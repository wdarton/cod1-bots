// How much room is left in the engine's table of script strings with this map's data loaded? Ends in the engine's own error.
main()
{
	while(!isDefined(level.nav_ready) || !level.nav_ready) wait 0.1; wait 8; setCvar("codbots_count", "16"); wait 14;
	for(i = 0; i < 60000; i++) { level.fillup["zq" + i] = 1; if(i % 250 == 249) { logPrint("SS;" + (i + 1) + "\n"); wait 0.05; } }
	logPrint("SS;END\n");
}
