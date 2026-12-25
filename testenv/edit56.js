const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'latin1');for(let[a,b]of L){if(s.split(a).length!==2)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replace(a,()=>b)}fs.writeFileSync(f,s,'latin1')}
ed('mod/maps/MP/gametypes/_codbots_nav.gsc',[
["self.cb_face = yaw - half * 0.5; self thread restOfTurn(pitch, yaw);","self.cb_face = yaw - half * 0.5; self thread restOfTurn(pitch, yaw, self.angles[1]);"],
["restOfTurn(pitch, yaw) { self notify(\"cb_turn\"); self endon(\"cb_turn\"); self endon(\"disconnect\"); wait 0.025; if(self.sessionstate == \"playing\") self setPlayerAngles((pitch, yaw, 0)); }",
`restOfTurn(pitch, yaw, half)
{
	self notify("cb_turn"); self endon("cb_turn"); self endon("disconnect"); wait 0.025;
	d = wrap(self.angles[1] - half); if(self.sessionstate == "playing" && d < 1 && d > -1) self setPlayerAngles((pitch, yaw, 0)); // unless something else, a respawn for one, has turned us since
}`]]);
