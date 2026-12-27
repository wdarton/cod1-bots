// The numbers behind the bots' verdict at the positions of tests/bushview, without a client: total green, and each shape's share.
setup() { while(!isDefined(level.nav_ready) || !level.nav_ready) wait 0.1; wait 1; level.bvn = 0; }
shot(n, a, b)
{
	e = a + (0,0,62); x = ""; for(k = 0; k < 2; k++) { c = b + (0,0,44); if(k == 1) c = b + (0,0,62); x = x + " | " + score(e, c); }
	logPrint("BS;" + level.bvn + ";" + n + ";" + (int)distance(a, b) + x + "\n"); level.bvn++; wait 0.05;
}
score(a, b)
{
	len = distance(a, b); d = b - a; sum = 0; x = "";
	for(n = 0; n < level.fo_c.size; n++)
	{
		if(distance(level.fo_c[n], a) > len + 500) continue;
		t = maps\mp\gametypes\_codbots_sight::inside(n, a, d) * len; if(level.fo_k[n] == 1) t = t * 2; if(t <= 0) continue; sum = sum + t;
		f = maps\mp\gametypes\_codbots_sight::inside(n, a, maps\mp\_utility::vectorScale(d, 2 / len)); i = ""; if(f > 0) i = " EYE";
		x = x + " [t" + level.fo_t[n] + " k" + level.fo_k[n] + " " + (int)t + i + "]";
	}
	return "sum " + (int)sum + x;
}
