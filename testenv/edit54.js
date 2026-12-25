const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'latin1');const crlf=s.includes('\r\n');for(let[a,b]of L){if(crlf){a=a.replace(/\n/g,'\r\n');b=b.replace(/\n/g,'\r\n')}if(s.split(a).length!==2)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replace(a,()=>b)}fs.writeFileSync(f,s,'latin1')}
ed('mod/maps/MP/gametypes/_codbots_nav.gsc',[
["	self setPlayerAngles((self.f_pitch, self.angles[1] + w, 0));\n}",`	self turnView(self.f_pitch, self.angles[1] + w);
}
// Bots think 20 times a second. If the server runs 40 frames a second, go half of the way now and the rest in the frame
// between, so that a turn reaches the other players as evenly as a person's does.
turnView(pitch, yaw)
{
	if(getCvarInt("sv_fps") != 40) { self setPlayerAngles((pitch, yaw, 0)); return; }
	half = wrap(yaw - self.angles[1]) * 0.5; was = pitch; if(isDefined(self.cb_pitch)) was = self.cb_pitch; self.cb_pitch = pitch;
	self setPlayerAngles(((was + pitch) * 0.5, self.angles[1] + half, 0)); self.cb_turned = getTime(); self.cb_face = yaw - half * 0.5; self thread restOfTurn(pitch, yaw);
}
restOfTurn(pitch, yaw) { self notify("cb_turn"); self endon("cb_turn"); self endon("disconnect"); wait 0.025; if(self.sessionstate == "playing") self setPlayerAngles((pitch, yaw, 0)); }
// Where the body faces until we think again, on average.
facing() { if(isDefined(self.cb_turned) && self.cb_turned == getTime()) return self.cb_face; return self.angles[1]; }`],
["	rel = wrap(want - self.angles[1]); vel = o - self.nav_was;","	rel = wrap(want - self facing()); vel = o - self.nav_was;"],
["rel = wrap(l[1] - self.angles[1]); }","rel = wrap(l[1] - self facing()); }"]]);
ed('mod/maps/MP/gametypes/_codbots_fight.gsc',[["	self setPlayerAngles((self.f_pitch, self.angles[1] + dy, 0));\n	return off;","	if(dy > 4 || dy < -4) self maps\\mp\\gametypes\\_codbots_nav::turnView(self.f_pitch, self.angles[1] + dy); else self setPlayerAngles((self.f_pitch, self.angles[1] + dy, 0)); // on target: no half turns, a shot may go off now\n	return off;"]]);
ed('tests/smooth/maps/MP/gametypes/_codbots_smooth.gsc',[["	level thread writer(); wait 13;","	level thread writer(); if(getCvar(\"smooth_frames\") == \"1\") level thread frames(); wait 13;"],
["writer()\n{",`// Every server frame, whatever the rate: what the other players are sent
frames()
{
	step = 1.0 / getCvarInt("sv_fps");
	while(getTime() < level.sm_end)
	{
		p = getEntArray("player", "classname"); for(i = 0; i < p.size; i++) if(isDefined(p[i].codbot) && p[i].sessionstate == "playing" && isDefined(p[i].nav_state)) logPrint("FR;" + getTime() + ";" + p[i] getEntityNumber() + ";" + p[i].origin[0] + ";" + p[i].origin[1] + ";" + p[i].angles[1] + ";" + p[i].nav_state + "\\n");
		wait step;
	}
}
writer()
{`]]);
