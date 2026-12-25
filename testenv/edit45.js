const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'latin1');const crlf=s.includes('\r\n');for(let[a,b]of L){if(crlf){a=a.replace(/\n/g,'\r\n');b=b.replace(/\n/g,'\r\n')}if(s.split(a).length!==2)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replace(a,()=>b)}fs.writeFileSync(f,s,'latin1')}
ed('tests/m2/maps/MP/gametypes/_codbots_routes.gsc',[["	ok = (b.nav_state == \"arrived\" && distance(b.origin, level.nav_o[c[\"w\"]]) < 40 &&",`	// If someone already stands there, next to them will do.
	reach = 40; goal = level.nav_o[c["w"]]; pl = getEntArray("player", "classname"); for(i2 = 0; i2 < pl.size; i2++) if(pl[i2] != b && distance(pl[i2].origin, goal) < 40) reach = 60;
	ok = (b.nav_state == "arrived" && distance(b.origin, goal) < reach &&`],
["s, largest step \" + big);","s, largest step \" + big + \", stopped \" + (int)distance(b.origin, goal) + \" from the goal\");"]]);
