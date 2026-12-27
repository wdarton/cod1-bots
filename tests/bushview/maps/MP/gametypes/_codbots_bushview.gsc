main()
{
	maps\mp\gametypes\_codbots_bushview2::setup();
	if(getCvarInt("bv_auto") > 0) { maps\mp\gametypes\_codbots_bushedges::main(); logPrint("BV;END\n"); return; } // places found by tests/bushpick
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
		case "mp_hurtgen": // firs
			shot("seen", (416,-208,-234), (96,-560,-194));
			shot("seen", (64,1568,-86), (288,1056,-233));
			shot("just_seen", (576,2640,-154), (192,2512,-60));
			shot("just_seen", (-1232,-3744,-211), (-1056,-3440,-174));
			shot("just_seen", (-2256,-624,69), (-2416,-1040,40));
			shot("just_hidden", (96,-1968,-129), (64,-1616,-252));
			shot("just_hidden", (-960,-3408,-170), (-1056,-4048,-245));
			shot("hidden", (192,-1008,-210), (288,-528,-205));
			shot("hidden", (336,-976,-204), (224,-432,-204));
			shot("fog 58%", (3184,-1440,70), (544,-2688,-77)); // of the distance where fog hides everything
			shot("fog 66%", (544,-2688,-77), (656,608,-292));
			shot("fog 73%", (368,-2096,-78), (1344,1440,-244));
			shot("fog 78%", (3824,-432,-7), (-32,-1168,-243));
			shot("fog 87%", (-2112,-1392,115), (816,-4640,-103));
			break;
		case "mp_rocket":
			shot("just_seen", (12544,6240,406), (12352,6048,438));
			shot("just_seen", (7616,-16,473), (7936,-496,296));
			shot("just_hidden", (8752,2992,655), (9008,3440,335));
			shot("just_hidden", (8640,6256,484), (9024,5888,364));
			shot("hidden", (8736,3872,426), (8656,3184,455));
			shot("fog 55%", (11680,4144,397), (12112,6624,406));
			shot("fog 63%", (9408,4480,306), (10768,6960,544));
			shot("fog 74%", (12208,6960,500), (9424,5136,371));
			shot("fog 83%", (12064,6464,404), (8352,5856,450));
			shot("fog 87%", (10016,3888,277), (10048,-48,251));
			break;
		case "mp_bocage":
			shot("seen", (2592,8080,20), (2368,8304,70));
			shot("just_seen", (192,4240,21), (-256,4640,25));
			shot("just_seen", (-480,4096,36), (-816,3856,68));
			shot("just_hidden", (-1536,816,108), (-1120,896,107));
			shot("just_hidden", (2448,7552,112), (2592,8080,20));
			shot("hidden", (-1264,2096,92), (-1488,2288,50));
			break;
	}
	logPrint("BV;END\n");
}
shot(n, a, b) { maps\mp\gametypes\_codbots_bushview2::shot(n, a, b); }
