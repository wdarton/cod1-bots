const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'latin1');for(let[a,b]of L){if(s.split(a).length!==2)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replace(a,()=>b)}fs.writeFileSync(f,s,'latin1')}
ed('mod/maps/MP/gametypes/_codbots_fight.gsc',[
["if(self friendInWay(d)) { self.f_shotuntil = 0; self.f_blocked = now; }","if(self friendInWay(d)) { self.f_shotuntil = 0; self getClear(now); }"],
["if(self friendInWay(d)) { self.f_blocked = now; self.f_moveuntil = 0; }","if(self friendInWay(d)) self getClear(now);"],
["else if(now - self.f_blocked < 600) self.f_move = side();","else if(now - self.f_blocked < 600) self.f_move = self.f_way;"],
["			self.f_move = other(self.f_move); if(!(self roomTo(self.f_move))) self.f_move = 0;","			self.f_move = other(self.f_move); if(!(self roomTo(self.f_move))) self.f_move = 0; else self.f_way = self.f_move;"],
["footwork(now, d, kind)\n{",`// A teammate is in the line of fire. Choose a side to step to and keep to it until the line is clear.
getClear(now)
{
	if(now - self.f_blocked > 600) { self.f_way = side(); self.f_moveuntil = 0; }
	self.f_blocked = now;
}
footwork(now, d, kind)
{`]]);
ed('mod/maps/MP/gametypes/_codbots_nav.gsc',[
["	pace = self easing(t, d);\n","	pace = self easing(t, d, moving);\n"],
["// Full speed until the end of the route is near, then slower with every step, so as to come to rest on it.\neasing(t, d)","// Full speed until the end of the route is near, then let go and slide to rest on it, the way people stop. Creeping up to it\n// would show the running animation in slow motion.\neasing(t, d, moving)"],
["	x = far * 0.0275; if(x < 0.22) x = 0.22; return x;","	if(far < moving * 0.16) return 0; return 0.6;"]]);
