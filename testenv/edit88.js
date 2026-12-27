const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'latin1');for(let[a,b]of L){if(s.split(a).length!==2)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replace(a,()=>b)}fs.writeFileSync(f,s,'latin1')}
ed('mod/maps/MP/gametypes/_codbots_sight.gsc',[["		return (hi - lo) * w / 6;\n","		if(lo <= 0) w = w * 2; // looking out from between the branches: they fill the view\n		return (hi - lo) * w / 6;\n"],
["init()\n{\n","init()\n{\n	level.fo_far = fogEnds() * 0.8; // from pictures taken with a real client: a clear shape at 75% of the way to where fog hides everything, a trace at 87%\n"],
["// centre, half size,",`// Where fog hides everything, from the maps' own scripts, or from AWE's settings if those put in their own.
fogEnds()
{
	if(getCvarInt("scr_awe_cfog") > 0) { d = getCvarInt("scr_awe_cfog_distance"); e = getCvarInt("scr_awe_cfog_distance2"); if(e > 0 && e < d) d = e; if(d > 0) return d; }
	if(getCvarInt("scr_awe_efog") > 0) { d = getCvarFloat("scr_awe_efog_density"); e = getCvarFloat("scr_awe_efog_density2"); if(e > d) d = e; if(d > 0) return 2 / d; } // 80% gone at 1.6 / density
	m = getCvar("mapname"); if(m == "mp_rocket") return 4500; if(m == "mp_hurtgen") return 5000; if(m == "mp_pavlov") return 6000; if(m == "mp_harbor") return 6500; if(m == "mp_depot" || m == "mp_ship") return 7500;
	return 8000; // or more: farther than any bot looks
}
// centre, half size,`]]);
ed('mod/maps/MP/gametypes/_codbots_fight.gsc',[["if(d > self.k[\"sight\"]) continue;","if(d > self.k[\"sight\"] || d > level.fo_far) continue; // fog"]]);
