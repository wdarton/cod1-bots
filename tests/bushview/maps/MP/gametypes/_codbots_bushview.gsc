main()
{
	maps\mp\gametypes\_codbots_bushview2::setup();
	switch(getCvar("mapname"))
	{
		case "mp_carentan":
			shot("border_seen 18/17", (304,-192,53), (624,-224,47));
			shot("seen 3/3", (640,-816,24), (896,-880,-6));
			shot("border_seen 18/18", (624,-144,33), (160,-48,53));
			shot("hidden 91/92", (304,-192,53), (-288,-160,126));
			shot("border_hidden 38/38", (-224,-80,88), (64,-496,111));
			shot("border_hidden 33/33", (-32,144,17), (-464,416,8));
			break;
		case "mp_brecourt":
			shot("seen 5/5", (-976,-432,16), (-1216,-512,-14));
			shot("hidden 61/55", (2000,-2528,37), (2144,-2848,37));
			shot("border_seen 20/19", (-880,-2304,33), (-1248,-2560,-16));
			shot("border_hidden 29/27", (-48,-2672,46), (-400,-2784,85));
			shot("border_seen 18/18", (-1024,-1216,20), (-480,-1424,12));
			shot("border_hidden 38/38", (-1088,-496,16), (-1296,-1040,28));
			break;
	}
	logPrint("BV;END\n");
}
shot(n, a, b) { maps\mp\gametypes\_codbots_bushview2::shot(n, a, b); }
