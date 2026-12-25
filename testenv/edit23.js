const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'latin1');const crlf=s.includes('\r\n');for(let[a,b]of L){if(crlf){a=a.replace(/\n/g,'\r\n');b=b.replace(/\n/g,'\r\n')}if(s.split(a).length!==2)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replace(a,()=>b)}fs.writeFileSync(f,s,'latin1')}
ed('tests/m3/maps/MP/gametypes/_codbots_combat.gsc',[["		for(i = 0; i < 200 && level.foe.sessionstate == \"playing\"; i++) wait 0.05;\n		if(level.foe.sessionstate != \"playing\") { kills++; times",`		for(i = 0; i < 200 && level.foe.sessionstate == "playing"; i++) wait 0.05;
		if(!isDefined(level.bot.firstshot)) // say why
		{
			b = level.bot; a = vectorToAngles(level.foe.origin - b.origin); v = "0"; if(b.f_visible) v = "1"; c = "0"; if(clearView(b.origin, level.foe.origin)) c = "1";
			logPrint("M3;noshot;" + name + ";" + r + ";foe " + level.foe.origin + " put at " + q[1] + ";bot " + b.origin + " put at " + q[0] + ";view " + (int)b.angles[1] + " foe is at " + (int)a[1] + ";seen " + v + ";clear " + c + ";mode " + b.f_mode + ";nav " + b.nav_state + ";clip " + b getWeaponSlotClipAmmo("primary") + ";gun " + b getCurrentWeapon() + ";bot " + b.sessionstate + "\\n");
		}
		if(level.foe.sessionstate != "playing") { kills++; times`]]);
