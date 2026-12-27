const fs=require('fs');function ed(f,L){let s=fs.readFileSync(f,'utf8');for(let[a,b]of L){if(s.split(a).length!==2)throw Error(f+' found '+(s.split(a).length-1)+': '+a.slice(0,80));s=s.replace(a,()=>b)}fs.writeFileSync(f,s)}
ed('tools/nav/build.js',[
// small islands stay if a ladder leads to them: guard towers, crow's nests
["N.forEach((n,i)=>{if(n.main&&size[comp[i]]<MIN)n.main=false});","const kept=new Set();for(const l of g.ladders)for(const n of[l.foot,l.top])if(N[n].main&&comp[n]>=0&&size[comp[n]]>=12)kept.add(comp[n]);N.forEach((n,i)=>{if(n.main&&size[comp[i]]<MIN&&!kept.has(comp[i]))n.main=false});"],
["const a=flood(i=>N[i].nb),b=flood(i=>rev[i]);","N.forEach((n,i)=>(n.lad||[]).forEach(m=>rev[m].push(i)));const a=flood(i=>N[i].lad?[...N[i].nb,...N[i].lad]:N[i].nb),b=flood(i=>rev[i]);"],
["const c=k+linkCost(n,d,m);if(c<dist[m]){dist[m]=c;own[m]=i;h.push(c,m)}}}}","const c=k+linkCost(n,d,m);if(c<dist[m]){dist[m]=c;own[m]=i;h.push(c,m)}}for(const m of N[n].lad||[])if(N[m].main&&k+60<dist[m]){dist[m]=k+60;own[m]=i;h.push(k+60,m)}}}"],
["// 3. Drop links that save nothing over a two-step way round.\n",`// 2b. Ladders: from the foot to the floor above and back, joined to the waypoints around both ends.
const LAD=[],UP=8,DOWN=16;{const tie=n=>{const o=own[n],c=W.map((w,j)=>[Math.hypot(N[w.n].x-N[n].x,N[w.n].y-N[n].y)+Math.abs(N[w.n].z-N[n].z)/8,j]).filter(([d,j])=>W[j].n!==n&&d<60).sort((a,b)=>a[0]-b[0]).slice(0,30);let there=0,back=0;const cand=[...(o>=0&&W[o].n!==n?[o]:[]),...c.map(x=>x[1])];addWp(n);
  for(const j of cand){if(!there){const r=route(n,W[j].n,SPACING*8);if(r){join(r.path);there=1}}if(!back){const r=route(W[j].n,n,SPACING*8);if(r){join(r.path);back=1}}if(there&&back)break}return there&&back};
 for(const l of g.ladders){if(!N[l.foot].main||!N[l.top].main)continue;l.ok=[tie(l.foot),tie(l.top)]}
 for(const l of g.ladders){if(!l.ok)continue;const a=addWp(l.foot),b=addWp(l.top),h=l.z1-l.z0;if(W[a].to.has(b)||W[b].to.has(a))continue;W[a].to.set(b,{c:Math.round(h*2.3+60),f:UP});W[b].to.set(a,{c:Math.round(h*1.9+60),f:DOWN});LAD.push([a,b,l])}
 if(g.ladderBlocks)console.log(map+': ladders '+g.ladderBlocks+', used '+LAD.length+(g.ladders.some(l=>l.ok&&!(l.ok[0]&&l.ok[1]))?', loosely joined '+g.ladders.filter(l=>l.ok&&!(l.ok[0]&&l.ok[1])).length:''))}
// 3. Drop links that save nothing over a two-step way round.
`],
["for(const[d,z]of N[n].falls||[])go(","for(const m of N[n].lad||[]){const l=g.ladders.find(l=>l.top===n&&l.foot===m);if(l)go(m,200,DOWN)}for(const[d,z]of N[n].falls||[])go("],
["const b=addWp(p[j]);if(!W[a].to.has(b))link(a,b,f);a=b;i=j}\n  if(W[a].n","const b=addWp(p[j]);if(f===DOWN&&!W[a].to.has(b)){W[a].to.set(b,{c:300,f});LAD.push([b,a,g.ladders.find(l=>l.top===p[i]&&l.foot===p[j])])}else if(!W[a].to.has(b))link(a,b,f);a=b;i=j}\n  if(W[a].n"],
["K.forEach(k=>{const n=N[k.n];calls.push(","// ladders: foot, top, where to stand in front of it and which way to face\nLAD.forEach(([a,b,l])=>calls.push(`l(${a},${b},(${l.F.join()},0),${l.yaw});`));\nK.forEach(k=>{const n=N[k.n];calls.push("],
["`g(k, w) { level.nav_cell[k] = w; }`,","`g(k, w) { level.nav_cell[k] = w; }`,...(LAD.length?[`l(a, b, o, y) { ${NAV}addLadder(a, b, o, y); }`]:[]),"],
["'// d = how far the ground dips below a link, n = link that is narrower than its ends, g = starting waypoint for a 64-unit cell.'","'// d = how far the ground dips below a link, n = link that is narrower than its ends, g = starting waypoint for a 64-unit cell'+(LAD.length?', l = ladder (foot, top, place in front, direction to face).':'.')"],
["(cost; 1 jump, 2 crouch, 4 drop),'","(cost; 1 jump, 2 crouch, 4 drop'+(LAD.length?', 8 ladder up, 16 ladder down':'')+'),'"]]);
