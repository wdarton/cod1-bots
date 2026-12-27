// CodBots sight: what a bot can really see. Bullets pass through bushes and hedges; eyes do not.
// The game's own trace only knows about bullets, so the green things come from the generated _codbots_foliage_<map>.gsc.
init()
{
	level.fo_limit = 16; m = getCvar("mapname"); if(m == "mp_bocage" || m == "mp_neuville" || m == "mp_hurtgen") level.fo_limit = 8;
	level.fo_far = fogEnds() * 0.8; // from pictures taken with a real client: a clear shape at 75% of the way to where fog hides everything, a trace at 87%
	level.fo_c = []; level.fo_h = []; level.fo_d = []; level.fo_t = []; level.fo_k = []; level.fo_cell = []; level.fo_size = 384;
	switch(getCvar("mapname"))
	{
		case "mp_bocage": maps\mp\gametypes\_codbots_foliage_mp_bocage::main(); break;
		case "mp_brecourt": maps\mp\gametypes\_codbots_foliage_mp_brecourt::main(); break;
		case "mp_carentan": maps\mp\gametypes\_codbots_foliage_mp_carentan::main(); break;
		case "mp_chateau": maps\mp\gametypes\_codbots_foliage_mp_chateau::main(); break;
		case "mp_dawnville": maps\mp\gametypes\_codbots_foliage_mp_dawnville::main(); break;
		case "mp_depot": maps\mp\gametypes\_codbots_foliage_mp_depot::main(); break;
		case "mp_harbor": maps\mp\gametypes\_codbots_foliage_mp_harbor::main(); break;
		case "mp_hurtgen": maps\mp\gametypes\_codbots_foliage_mp_hurtgen::main(); break;
		case "mp_neuville": maps\mp\gametypes\_codbots_foliage_mp_neuville::main(); break;
		case "mp_pavlov": maps\mp\gametypes\_codbots_foliage_mp_pavlov::main(); break;
		case "mp_powcamp": maps\mp\gametypes\_codbots_foliage_mp_powcamp::main(); break;
		case "mp_railyard": maps\mp\gametypes\_codbots_foliage_mp_railyard::main(); break;
		case "mp_rocket": maps\mp\gametypes\_codbots_foliage_mp_rocket::main(); break;
		case "mp_ship": maps\mp\gametypes\_codbots_foliage_mp_ship::main(); break;
		case "mp_stalingrad": maps\mp\gametypes\_codbots_foliage_mp_stalingrad::main(); break;
		case "mp_tigertown": maps\mp\gametypes\_codbots_foliage_mp_tigertown::main(); break;
		default: logPrint("CODBOTS;sight;no foliage data for " + getCvar("mapname") + ", bots there can see through bushes\n"); return;
	}
	logPrint("CODBOTS;sight;" + level.fo_c.size + " bushes and hedges block the view\n");
}
// Where fog hides everything, from the maps' own scripts, or from AWE's settings if those put in their own.
fogEnds()
{
	if(getCvarInt("scr_awe_cfog") > 0) { d = getCvarInt("scr_awe_cfog_distance"); e = getCvarInt("scr_awe_cfog_distance2"); if(e > 0 && e < d) d = e; if(d > 0) return d; }
	if(getCvarInt("scr_awe_efog") > 0) { d = getCvarFloat("scr_awe_efog_density"); e = getCvarFloat("scr_awe_efog_density2"); if(e > d) d = e; if(d > 0) return 2 / d; } // 80% gone at 1.6 / density
	m = getCvar("mapname"); if(m == "mp_rocket") return 4500; if(m == "mp_hurtgen") return 5000; if(m == "mp_pavlov") return 6000; if(m == "mp_harbor") return 6500; if(m == "mp_depot" || m == "mp_ship") return 7500;
	return 8000; // or more: farther than any bot looks
}
// centre, half size, (cos, sin, lean), shape 1 rounded / 2 box / 3 fir, dense 1 / loose leaves 0
addFoliage(c, h, d, t, k)
{
	i = level.fo_c.size; level.fo_c[i] = c; level.fo_h[i] = h; level.fo_d[i] = d; level.fo_t[i] = t; level.fo_k[i] = k;
	r = h[0]; if(h[1] > r) r = h[1]; r = r + 24; if(t == 2) r = r * 1.35; // corners of a turned box
	for(x = cell(c[0] - r); x <= cell(c[0] + r); x++) for(y = cell(c[1] - r); y <= cell(c[1] + r); y++)
	{
		key = x + "_" + y; if(!isDefined(level.fo_cell[key])) level.fo_cell[key] = []; n = level.fo_cell[key].size; level.fo_cell[key][n] = i;
	}
}
cell(v) { k = (int)(v / level.fo_size); if(v < 0) k--; return k; }

// Can someone at a see a point at b? who: the one looking, left out of the trace.
clear(a, b, who)
{
	t = bulletTrace(a, b, false, who); if(t["fraction"] < 1) return false;
	return !green(a, b);
}
// Is there too much green in the way? Adds up how far the line runs through leaves, weighed by how deep inside the
// bush it is: the edge is thin, the middle is not. Hedges and the hearts of bushes count double.
// The limit is from pictures taken with a real client (tests/bushview): people in plain view scored 14 or less, people
// out of sight 33 or more, and in between there is a faint shape among the leaves. In doubt the bot does not see it.
// On Bocage, Neuville and Hurtgen the leaves and twigs are drawn well beyond the shapes the map gives them, so half as much is enough there.
green(a, b) { return greenerThan(a, b, level.fo_limit); }
greenerThan(a, b, limit)
{
	if(isDefined(level.fo_off)) return false; // tests only
	len = distance(a, b); if(len < 70 || level.fo_c.size == 0) return false;
	steps = (int)(len / (level.fo_size * 0.5)) + 1; last = ""; d = b - a; seen = []; sum = 0;
	for(s = 0; s <= steps; s++)
	{
		k = s * 1.0 / steps; key = cell(a[0] + d[0] * k) + "_" + cell(a[1] + d[1] * k); if(key == last) continue; last = key;
		list = level.fo_cell[key]; if(!isDefined(list)) continue;
		for(i = 0; i < list.size; i++)
		{
			n = list[i]; if(isDefined(seen[n])) continue; seen[n] = true;
			t = inside(n, a, d) * len; if(level.fo_k[n] == 1) t = t * 2;
			sum = sum + t; if(sum > limit) return true;
		}
	}
	return false;
}
// The share (0-1) of the line from a, along d, that lies inside shape n, weighed by depth. Worked out in the shape's own frame, where it
// is a unit ball or cube.
inside(n, a, d)
{
	c = level.fo_c[n]; h = level.fo_h[n]; r = level.fo_d[n];
	x = a[0] - c[0]; y = a[1] - c[1]; z = a[2] - c[2];
	pz = z / h[2]; dz = d[2] / h[2]; if((pz > 1.05 && pz + dz > 1.05) || (pz < -1.05 && pz + dz < -1.05)) return 0; // above or below all the way
	px = (x * r[0] + y * r[1] - r[2] * z) / h[0]; py = (y * r[0] - x * r[1]) / h[1];
	dx = (d[0] * r[0] + d[1] * r[1] - r[2] * d[2]) / h[0]; dy = (d[1] * r[0] - d[0] * r[1]) / h[1];
	lo = 0; hi = 1;
	if(level.fo_t[n] == 3) // a fir: r[2] is how wide the top is, compared with the bottom
	{
		px = (x * r[0] + y * r[1]) / h[0]; dx = (d[0] * r[0] + d[1] * r[1]) / h[0];
		if(dz > 0.0001 || dz < -0.0001) { u = (-1 - pz) / dz; v = (1 - pz) / dz; if(u > v) { w = u; u = v; v = w; } if(u > lo) lo = u; if(v < hi) hi = v; } else if(pz > 1 || pz < -1) return 0;
		q = dx * dx + dy * dy; if(q > 0.000001) { m = px * dx + py * dy; w = m * m - q * (px * px + py * py - 1); if(w <= 0) return 0; w = root(w); u = (0 - m - w) / q; v = (w - m) / q; if(u > lo) lo = u; if(v < hi) hi = v; } else if(px * px + py * py > 1) return 0;
		if(hi <= lo) return 0; w = 0;
		for(i = 0; i < 6; i++) { k = lo + (hi - lo) * (i + 0.5) / 6; x = px + dx * k; y = py + dy * k; z = pz + dz * k; m = (1 + r[2]) * 0.5 - (1 - r[2]) * 0.5 * z; q = x * x + y * y; if(m > 0 && q < m * m) w = w + 1 - q / (m * m); }
		if(lo <= 0) w = w * 2; // looking out from between the branches: they fill the view
		return (hi - lo) * w / 6;
	}
	if(level.fo_t[n] == 1)
	{
		q = dx * dx + dy * dy + dz * dz; if(q < 0.000001) return 0;
		m = px * dx + py * dy + pz * dz; w = m * m - q * (px * px + py * py + pz * pz - 1); if(w <= 0) return 0;
		w = root(w); u = (0 - m - w) / q; v = (w - m) / q; if(u > lo) lo = u; if(v < hi) hi = v;
		if(hi <= lo) return 0; w = 0;
		for(i = 0; i < 4; i++) { k = lo + (hi - lo) * (i + 0.5) * 0.25; x = px + dx * k; y = py + dy * k; z = pz + dz * k; q = 1 - (x * x + y * y + z * z); if(q > 0) w = w + q; }
		return (hi - lo) * w * 0.25;
	}
	if(dx > 0.0001 || dx < -0.0001) { u = (-1 - px) / dx; v = (1 - px) / dx; if(u > v) { w = u; u = v; v = w; } if(u > lo) lo = u; if(v < hi) hi = v; } else if(px > 1 || px < -1) return 0;
	if(dy > 0.0001 || dy < -0.0001) { u = (-1 - py) / dy; v = (1 - py) / dy; if(u > v) { w = u; u = v; v = w; } if(u > lo) lo = u; if(v < hi) hi = v; } else if(py > 1 || py < -1) return 0;
	if(dz > 0.0001 || dz < -0.0001) { u = (-1 - pz) / dz; v = (1 - pz) / dz; if(u > v) { w = u; u = v; v = w; } if(u > lo) lo = u; if(v < hi) hi = v; } else if(pz > 1 || pz < -1) return 0;
	if(hi <= lo) return 0; w = 0;
	for(i = 0; i < 4; i++)
	{
		k = lo + (hi - lo) * (i + 0.5) * 0.25; x = px + dx * k; y = py + dy * k; if(x < 0) x = 0 - x; if(y < 0) y = 0 - y; if(y > x) x = y; w = w + 1 - x;
	}
	return (hi - lo) * w * 0.25;
}
root(v) { g = v; if(g < 1) g = 1; for(i = 0; i < 14; i++) { n = (g + v / g) * 0.5; if(g - n < 0.0005 && n - g < 0.0005) return n; g = n; } return g; }
