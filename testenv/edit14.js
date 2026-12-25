const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'latin1');const crlf=s.includes('\r\n');for(let[a,b]of L){if(crlf){a=a.replace(/\n/g,'\r\n');b=b.replace(/\n/g,'\r\n')}if(s.split(a).length!==2)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replace(a,()=>b)}fs.writeFileSync(f,s,'latin1')}
ed('tools/nav/build.js',[["// ---- output\n",`// 6b. A waypoint a that lies on the link h-b of its neighbour h gets a link to b of its own: a-h-b goes there and back over the same ground.
let spikes=0;{const add=[];W.forEach((w,h)=>w.to.forEach((e,b)=>{if(e.f)return;const p=pos(h),q=pos(b),L=Math.hypot(q[0]-p[0],q[1]-p[1]);for(const a of new Set([...w.to.keys(),...inc[h]])){const x=W[a].to.get(h);if(a===b||!x||x.f||W[a].to.has(b))continue;const o=pos(a),s=((o[0]-p[0])*(q[0]-p[0])+(o[1]-p[1])*(q[1]-p[1]))/L,off=Math.abs((o[0]-p[0])*(q[1]-p[1])-(o[1]-p[1])*(q[0]-p[0]))/L;
  if(s>8&&s<L-8&&off<9&&Math.abs(o[2]-p[2]-(q[2]-p[2])*s/L)<20){if(straight(w.n,W[b].n)&&straight(W[a].n,W[b].n))add.push([a,b]);if(W[b].to.has(h)&&!W[b].to.get(h).f&&!W[b].to.has(a)&&W[h].to.has(a)&&straight(W[b].n,W[a].n))add.push([b,a])}}}));
 for(const[a,b]of add)if(!W[a].to.has(b)){link(a,b,0);spikes++}console.log(map+': '+spikes+' links added against going there and back')}
// ---- output
`]]);
ed('mod/maps/MP/gametypes/_codbots_nav.gsc',[
["if(run > 1 && d < run) ground = t[2] + (self.nav_prev[2] - t[2]) * d / run; // stairs: where we should be along the link","if(run > 1) { k = d / run; if(k > 1) k = 1; ground = t[2] + (self.nav_prev[2] - t[2]) * k; } // stairs: where we should be along the link"],
["	rel = wrap(want - self.angles[1]); moving = distance(o, self.nav_was) * 20; self.nav_was = o;\n",`	rel = wrap(want - self.angles[1]); vel = o - self.nav_was; moving = distance(o, self.nav_was) * 20; self.nav_was = o;
	if(moving > 90 && !hop && flags < 4 && (r < 30 || self.nav_i == 0 || level.nav_r[self.nav_path[self.nav_i - 1]] < 30) && self edgeAhead(vectorNormalize(vel), moving * 0.16, t, o)) self.nav_brake = now + 150;\n`],
["	else if(tight && d < 34 && moving > 135 &&",`	else if(now < self.nav_brake && moving > 60) // running at an edge: let go in time, and against the run if the way turns off here
	{
		bits = 0; v = vectorNormalize(aim - o); if(vectorDot(v, vectorNormalize(vel)) < 0.7) { l = vectorToAngles(maps\\mp\\_utility::vectorScale(v, 100) - maps\\mp\\_utility::vectorScale(vel, 20)); bits = self keysFor(wrap(l[1] - self.angles[1])); }
	}
	else if(tight && d < 34 && moving > 135 &&`],
["turnsAfter(t, o)\n{",`// Does the floor end this far ahead in the direction we are moving, other than where the route drops down?
edgeAhead(dir, far, t, o)
{
	if(self.nav_i > 0 && self.nav_i + 1 < self.nav_path.size) { f = level.nav_f[self.nav_path[self.nav_i] + "_" + self.nav_path[self.nav_i + 1]]; if(isDefined(f) && f >= 4 && !(self turnsAfter(t, o))) return false; }
	if(!(self isOnGround())) return false;
	c = self.origin + maps\\mp\\_utility::vectorScale(dir, far);
	b = bulletTrace(self.origin + (0,0,30), c + (0,0,30), false, self); if(b["fraction"] < 1) return false;
	b = bulletTrace(c + (0,0,30), c + (0,0,-44), false, self); return (b["fraction"] == 1);
}
turnsAfter(t, o)
{`]]);
let f='mod/maps/MP/gametypes/_codbots_nav.gsc',s=fs.readFileSync(f,'latin1');const n=s.split('self.nav_snag = 0; self.nav_caught = 0;').length-1;s=s.replaceAll('self.nav_snag = 0; self.nav_caught = 0;','self.nav_snag = 0; self.nav_caught = 0; self.nav_brake = 0;');fs.writeFileSync(f,s,'latin1');console.log('resets',n);
