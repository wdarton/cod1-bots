// node tools/nav/build.js <map> [spacing] : grid -> waypoints, links, cover spots and patrol points
// Writes mod/maps/MP/gametypes/_codbots_nav_<map>.gsc and docs/nav/<map>.png
const fs=require('fs'),{build,CELL,DX,DY}=require('./grid.js'),{Img}=require('./png.js');
const map=process.argv[2],t0=Date.now(),g=build(map),N=g.N,SPACING=+process.argv[3]||{mp_carentan:20,mp_brecourt:34,mp_pavlov:26,mp_bocage:50,mp_hurtgen:50,mp_rocket:34}[map]||22; // spacing in cells of open-ground cost; what each map uses
const MIN=+process.env.NAVMIN||{mp_depot:340}[map]||90; // cells. Depot: without the loads on the railway wagons, from where bots keep falling
const WALLCOST=[1.2,0.45,0.15,0.05,0];
const linkCost=(a,d,b)=>{let m=1+WALLCOST[N[b].wall]+(N[b].cliff?3:0);if(N[a].jump>>d&1)m+=20;if(N[a].duck>>d&1)m+=2;if(N[a].z-N[b].z>24)m+=12;if(Math.abs(N[a].z-N[b].z)>12)m+=2;return((d&1)?1.4142:1)*m};
class Heap{constructor(){this.a=[]}push(k,v){const a=this.a;let i=a.push([k,v])-1;while(i&&a[(i-1)>>1][0]>a[i][0]){[a[i],a[(i-1)>>1]]=[a[(i-1)>>1],a[i]];i=(i-1)>>1}}
 pop(){const a=this.a,r=a[0],l=a.pop();if(a.length){a[0]=l;let i=0;for(;;){let c=2*i+1;if(c>=a.length)break;if(c+1<a.length&&a[c+1][0]<a[c][0])c++;if(a[c][0]>=a[i][0])break;[a[i],a[c]]=[a[c],a[i]];i=c}}return r}get n(){return this.a.length}}
const special=(a,d)=>((N[a].jump|N[a].duck)>>d&1)||N[a].z-N[N[a].nb[d]].z>24;
// Walk the grid in a straight line. Only level links, and no closer to walls than the ends are.
function straight(a,b,floor=1){let n=a,fx=N[a].x,fy=N[a].y;const s=Math.max(Math.abs(N[b].x-fx),Math.abs(N[b].y-fy));if(!s)return a===b;const w=Math.min(floor,N[a].wall,N[b].wall),sx=(N[b].x-fx)/s,sy=(N[b].y-fy)/s;
  for(let i=0;i<s;i++){fx+=sx;fy+=sy;const x=Math.round(fx)-N[n].x,y=Math.round(fy)-N[n].y;let d=0;while(d<8&&(DX[d]!==x||DY[d]!==y))d++;if(d===8||N[n].nb[d]<0||special(n,d))return false;n=N[n].nb[d];if(N[n].wall<w)return false}return n===b}
const dirOf=(a,b)=>N[a].nb.indexOf(b);
const gS=new Float64Array(N.length),st=new Int32Array(N.length),fr=new Int32Array(N.length);let stamp=0;
function route(a,b,max=1e9,extra){stamp++;const h=new Heap();gS[a]=0;st[a]=stamp;fr[a]=-1;h.push(0,a);const done=new Set();
  while(h.n){const[,n]=h.pop();if(n===b){const p=[];for(let i=b;i>=0;i=fr[i])p.push(i);return{path:p.reverse(),cost:gS[b]}}if(done.has(n))continue;done.add(n);if(gS[n]>max)return null;
    for(let d=0;d<8;d++){const m=N[n].nb[d];if(m<0||!N[m].main)continue;const c=gS[n]+linkCost(n,d,m)*(extra?extra(m):1);if(st[m]===stamp&&c>=gS[m])continue;st[m]=stamp;gS[m]=c;fr[m]=n;const x=Math.abs(N[m].x-N[b].x),y=Math.abs(N[m].y-N[b].y);h.push(c+Math.max(x,y)+0.4142*Math.min(x,y),m)}}return null}

// 0. Leave out small islands that need a jump or drop to reach (crate tops, ledges, sills).
{const comp=new Int32Array(N.length).fill(-1),size=[];const level=(a,d)=>{const m=N[a].nb[d];return m>=0&&N[m].main&&!((N[a].jump>>d)&1)&&N[a].z-N[m].z<=24&&N[m].nb.includes(a)?m:-1};
 for(let i=0;i<N.length;i++)if(N[i].main&&comp[i]<0){const q=[i];comp[i]=size.length;for(let h=0;h<q.length;h++)for(let d=0;d<8;d++){const m=level(q[h],d);if(m>=0&&comp[m]<0){comp[m]=size.length;q.push(m)}}size.push(q.length)}
 const before=g.seeds.filter(s=>s.n>=0&&N[s.n].main).length;const kept=new Set();for(const l of g.ladders)for(const n of[l.foot,l.top])if(N[n].main&&comp[n]>=0&&size[comp[n]]>=(g.later?8:12))kept.add(comp[n]);N.forEach((n,i)=>{if(n.main&&size[comp[i]]<MIN&&!kept.has(comp[i]))n.main=false});
 const big=size.indexOf(Math.max(...size)),start=comp.indexOf(big),flood=f=>{const seen=new Uint8Array(N.length),q=[start];seen[start]=1;for(let h=0;h<q.length;h++)for(const m of f(q[h]))if(m>=0&&N[m].main&&!seen[m]){seen[m]=1;q.push(m)}return seen};
 const rev=N.map(()=>[]);N.forEach((n,i)=>n.nb.forEach(m=>m>=0&&rev[m].push(i)));N.forEach((n,i)=>(n.lad||[]).forEach(m=>rev[m].push(i)));const a=flood(i=>N[i].lad?[...N[i].nb,...N[i].lad]:N[i].nb),b=flood(i=>rev[i]);N.forEach((n,i)=>n.main=n.main&&!!(a[i]&&b[i]));
 const on=g.seeds.filter(s=>s.n>=0&&N[s.n].main).length;console.log(map+': level areas '+size.filter(v=>v>=MIN).sort((x,y)=>y-x).slice(0,8)+', cells kept '+N.filter(n=>n.main).length+' of '+g.mainCount+', spawns on it '+on+' (was '+before+' of '+g.seeds.length+')')}
// 1. Spread waypoints: repeatedly take the walkable cell farthest (by walking cost) from all chosen ones.
const dist=new Float64Array(N.length).fill(1e9),own=new Int32Array(N.length).fill(-1),W=[],wpAt=new Map();
function addWp(n){if(wpAt.has(n))return wpAt.get(n);const i=W.push({n,to:new Map()})-1;wpAt.set(n,i);return i}
function grow(i){const h=new Heap();dist[W[i].n]=0;own[W[i].n]=i;h.push(0,W[i].n);while(h.n){const[k,n]=h.pop();if(k>dist[n])continue;for(let d=0;d<8;d++){const m=N[n].nb[d];if(m<0||!N[m].main)continue;const c=k+linkCost(n,d,m);if(c<dist[m]){dist[m]=c;own[m]=i;h.push(c,m)}}for(const m of N[n].lad||[])if(N[m].main&&k+60<dist[m]){dist[m]=k+60;own[m]=i;h.push(k+60,m)}}}
const first=g.seeds.find(s=>s.n>=0&&N[s.n].main).n;grow(addWp(first));
for(;;){let b=-1,bd=0;for(let i=0;i<N.length;i++)if(N[i].main&&dist[i]<1e9){const v=dist[i]*(N[i].wall>=2?1:0.8);if(v>bd){bd=v;b=i}}
  if(bd<SPACING)break;let best=b;for(let r=0,q=[b],seen=new Set(q);r<4;r++){const nx=[];for(const n of q)for(const m of N[n].nb)if(m>=0&&!seen.has(m)&&!special(n,N[n].nb.indexOf(m))){seen.add(m);nx.push(m);if(N[m].main&&N[m].wall>N[best].wall)best=m}q=nx}if(wpAt.has(best))best=b;if(wpAt.has(best))break;grow(addWp(best))}
const base=W.length;
// 2. Join neighbouring regions, in each direction separately, breaking routes at corners, jumps, drops and low gaps.
const pairs=new Set();N.forEach((n,i)=>{if(n.main)n.nb.forEach(m=>{if(m>=0&&own[m]>=0&&own[i]>=0&&own[m]!==own[i])pairs.add(own[i]+','+own[m])})});
const J=1,C=2,D=4;function link(a,b,f){const A=W[a].n,B=W[b].n,c=Math.hypot(N[A].x-N[B].x,N[A].y-N[B].y)*CELL;W[a].to.set(b,{c:Math.max(8,Math.round(c*(1+WALLCOST[Math.min(N[A].wall,N[B].wall)]/2+(N[A].cliff||N[B].cliff?1.5:0))+(f&J?120:0)+(f&C?40:0)+(f&D?60:0))),f})}
// An existing waypoint within two cells that can stand in for a corner.
function near(n,from){const q=[n],seen=new Set(q);for(let h=0;h<q.length&&h<25;h++){const c=q[h];if(wpAt.has(c)&&c!==from&&straight(from,c)&&straight(c,n))return c;if(Math.max(Math.abs(N[c].x-N[n].x),Math.abs(N[c].y-N[n].y))<2)for(const m of N[c].nb)if(m>=0&&!seen.has(m)){seen.add(m);q.push(m)}}return -1}
// Shortest way between two waypoints over the links made so far, or Infinity beyond max.
function via(a,b,max){const G=new Map([[a,0]]),h=new Heap();h.push(0,a);while(h.n){const[k,n]=h.pop();if(n===b)return k;if(k>max)return Infinity;if(k>G.get(n))continue;for(const[m,e]of W[n].to){const c=k+e.c;if(c<(G.get(m)??Infinity)){G.set(m,c);h.push(c,m)}}}return Infinity}
function join(p){let i=0,a=addWp(p[0]),snaps=0;const end=p[p.length-1];while(i<p.length-1){const d=dirOf(p[i],p[i+1]);let j,f=0;
    if(special(p[i],d)){j=i+1;f=(N[p[i]].jump>>d&1?J:0)|(N[p[i]].duck>>d&1?C:0)|(N[p[i]].z-N[p[j]].z>24?D:0);if(f===C)while(j<p.length-1&&(N[p[j]].duck>>dirOf(p[j],p[j+1])&1)&&dirOf(p[j],p[j+1])===d)j++}
    else{j=i+1;let lo=1;for(let k=i+1;k<p.length;k++){if(special(p[k-1],dirOf(p[k-1],p[k])))break;lo=Math.min(lo,N[p[k]].wall);if(straight(p[i],p[k],lo))j=k}} // may brush a wall only where the route itself has to
    if(!f&&j<p.length-1&&!wpAt.has(p[j])&&snaps<8){const c=near(p[j],p[i]);if(c>=0){const q=route(c,end,SPACING*5);if(q){snaps++;const b=wpAt.get(c);if(!W[a].to.has(b))link(a,b,0);a=b;p=q.path;i=0;continue}}}
    const b=addWp(p[j]);if(!W[a].to.has(b))link(a,b,f);a=b;i=j}}
let failed=0;const todo=[];for(const k of pairs){const[a,b]=k.split(',').map(Number),r=route(W[a].n,W[b].n,SPACING*6);if(r)todo.push([r.cost,a,b,r.path]);else failed++}
todo.sort((p,q)=>p[0]-q[0]);for(const[c,a,b,p]of todo){const len=p.reduce((s,n,i)=>i?s+Math.hypot(N[n].x-N[p[i-1]].x,N[n].y-N[p[i-1]].y)*CELL:0,0);const hard=p.some((n,i)=>i&&special(p[i-1],dirOf(p[i-1],n)));if(via(a,b,hard?len*2.2+400:len*1.25+32)<Infinity)continue;if(straight(W[a].n,W[b].n))link(a,b,0);else join(p)}
// 2b. Ladders: from the foot to the floor above and back, joined to the waypoints around both ends.
const LAD=[],UP=8,DOWN=16;{const tie=n=>{const o=own[n],c=W.map((w,j)=>[Math.hypot(N[w.n].x-N[n].x,N[w.n].y-N[n].y)+Math.abs(N[w.n].z-N[n].z)/8,j]).filter(([d,j])=>W[j].n!==n&&d<60).sort((a,b)=>a[0]-b[0]).slice(0,30);let there=0,back=0;const cand=[...(o>=0&&W[o].n!==n?[o]:[]),...c.map(x=>x[1])];addWp(n);
  for(const j of cand){if(!there){const r=route(n,W[j].n,SPACING*8);if(r){join(r.path);there=1}}if(!back){const r=route(W[j].n,n,SPACING*8);if(r){join(r.path);back=1}}if(there&&back)break}return there&&back};
 for(const l of g.ladders){if(!N[l.foot].main||!N[l.top].main)continue;l.ok=[tie(l.foot),tie(l.top)]}
 for(const l of g.ladders){if(!l.ok)continue;const a=addWp(l.foot),b=addWp(l.top),h=l.z1-l.z0;if(W[a].to.has(b)||W[b].to.has(a))continue;W[a].to.set(b,{c:Math.round(h*2.3+60),f:UP});W[b].to.set(a,{c:Math.round(h*1.9+60),f:DOWN});LAD.push([a,b,l])}
 if(g.ladderBlocks)console.log(map+': ladders '+g.ladderBlocks+', used '+LAD.length+(g.ladders.some(l=>l.ok&&!(l.ok[0]&&l.ok[1]))?', loosely joined '+g.ladders.filter(l=>l.ok&&!(l.ok[0]&&l.ok[1])).length:''))}
// 2c. Nooks: places from where no waypoint can be walked to in a straight line, such as the gap behind a crate. Spawn points always get one, others if there is some room.
{const ends=n=>{const o=own[n];if(o<0)return false;addWp(n);let ok=true;for(const[a,b]of[[n,W[o].n],[W[o].n,n]]){const r=route(a,b,SPACING*8);if(r)join(r.path);else ok=false}return ok};
 const bk=new Map();let filed=0;const file=()=>{for(;filed<W.length;filed++){const n=N[W[filed].n],k=(n.x>>4)+','+(n.y>>4);if(!bk.has(k))bk.set(k,[]);bk.get(k).push(filed)}};
 const sees=i=>{const n=N[i],c=[];for(let a=-2;a<=2;a++)for(let b=-2;b<=2;b++)for(const j of bk.get(((n.x>>4)+a)+','+((n.y>>4)+b))||[]){const w=N[W[j].n];c.push([Math.hypot(w.x-n.x,w.y-n.y)*CELL+(w.z-n.z)**2*0.05,j])}return c.sort((a,b)=>a[0]-b[0]).slice(0,24).some(([,j])=>straight(i,W[j].n))};
 file();let sp=0,nk=0;for(const q of g.seeds)if(q.n>=0&&N[q.n].main&&!sees(q.n)){if(ends(q.n))sp++;file()}
 const lone=new Set();N.forEach((n,i)=>{if(n.main&&!sees(i))lone.add(i)});const was=lone.size;for(const i of[...lone]){if(!lone.has(i))continue;let q=[i];const c=new Set(q);for(let h=0;h<q.length;h++)for(const m of N[q[h]].nb)if(m>=0&&lone.has(m)&&!c.has(m)){c.add(m);q.push(m)}
  for(let t=0;t<4&&q.length>=8;t++){let b=q[0],bs=-1;for(const m of q.length>60?q.filter((_,k)=>k%Math.ceil(q.length/60)===0):q){const v=q.reduce((v,o)=>v+(straight(o,m)?1:0),0)+N[m].wall;if(v>bs){bs=v;b=m}}ends(b);nk++;q=q.filter(o=>!straight(o,b))}
  c.forEach(m=>lone.delete(m))}
 console.log(map+': '+was+' places without a straight way to a waypoint; '+sp+' spawn points and '+nk+' nooks got their own')}
// 3. Drop links that save nothing over a two-step way round.
let cut=0;for(let a=0;a<W.length;a++)for(const[b,e]of[...W[a].to]){if(e.f)continue;for(const[m,x]of W[a].to){const y=m!==b&&W[m].to.get(b);if(y&&!x.f&&!y.f&&x.c+y.c<=e.c*1.04){W[a].to.delete(b);cut++;break}}}
// merge pairs of near-identical in-between waypoints is not needed: they only cost a little memory.
// Level links always work both ways, so a bot can turn round when something is in its way.
function cells(a,b){const c=[a];let n=a,fx=N[a].x,fy=N[a].y;const s=Math.max(Math.abs(N[b].x-fx),Math.abs(N[b].y-fy)),sx=(N[b].x-fx)/s,sy=(N[b].y-fy)/s;for(let i=0;i<s;i++){fx+=sx;fy+=sy;const x=Math.round(fx)-N[n].x,y=Math.round(fy)-N[n].y;let d=0;while(d<8&&(DX[d]!==x||DY[d]!==y))d++;if(d===8||N[n].nb[d]<0)return null;n=N[n].nb[d];c.push(n)}return n===b?c:null}
let back=0,oneWay=0;W.forEach((w,a)=>w.to.forEach((e,b)=>{if(e.f||W[b].to.has(a))return;const c=cells(w.n,W[b].n);if(c&&c.every((n,i)=>!i||(N[n].nb.includes(c[i-1])&&!special(n,dirOf(n,c[i-1]))))){link(b,a,0);back++}else oneWay++}));
const dead=W.filter(w=>w.to.size<2).length;console.log(`${map}: ${back} return links added, ${oneWay} level links stay one-way, ${dead} waypoints with a single way out`);
// 4. Check: every waypoint reaches every other.
const reach=(f)=>{const s=new Set([0]),q=[0];for(let h=0;h<q.length;h++)for(const m of f(q[h]))if(!s.has(m)){s.add(m);q.push(m)}return s.size};const inc=W.map(()=>[]);W.forEach((w,i)=>w.to.forEach((e,b)=>inc[b].push(i)));
const okF=reach(i=>[...W[i].to.keys()]),okB=reach(i=>inc[i]);
// 5. Patrol points: where routes between opposing spawns overlap, then a spread over the rest of the map.
const pos=i=>{const n=N[W[i].n];return[n.x*CELL,n.y*CELL,n.z]},d3=(a,b)=>{const p=pos(a),q=pos(b);return Math.hypot(p[0]-q[0],p[1]-q[1],(p[2]-q[2])*4)};
function wpRoute(a,b,noise){const G=new Map([[a,0]]),F=new Map(),h=new Heap();h.push(0,a);const dn=new Set();while(h.n){const[,n]=h.pop();if(n===b)break;if(dn.has(n))continue;dn.add(n);for(const[m,e]of W[n].to){const c=G.get(n)+e.c*(1+noise());if(c<(G.get(m)??1e9)){G.set(m,c);F.set(m,n);h.push(c,m)}}}const p=[];for(let i=b;i!==undefined;i=F.get(i))p.push(i);return p.reverse()}
let rs=12345;const rnd=()=>(rs=(rs*1103515245+12345)&0x7fffffff)/0x7fffffff;const busy=new Float64Array(W.length),sw=g.seeds.filter(s=>/teamdeath|deathmatch/.test(s.cls)&&s.n>=0&&N[s.n].main).map(s=>own[s.n]);
for(let k=0;k<300;k++){const a=sw[rnd()*sw.length|0],b=sw[rnd()*sw.length|0];if(a!==b)for(const i of wpRoute(a,b,()=>rnd()*0.5))busy[i]++}
const P=[],roomy=i=>!g.later||N[W[i].n].wall>=2/* nobody should stop in a doorway */,gap=i=>Math.min(1e9,...P.map(q=>d3(i,q.i)));for(let k=0;k<10;k++){let b=-1;for(let i=0;i<base;i++)if(busy[i]>1&&roomy(i)&&gap(i)>450&&(b<0||busy[i]>busy[b]))b=i;if(b<0)break;P.push({i:b,k:1})}
for(let k=0;k<22;k++){let b=-1,bd=300;for(let i=0;i<base;i++){const v=gap(i);if(v>bd&&!N[W[i].n].crouch&&roomy(i)){bd=v;b=i}}if(b<0)break;P.push({i:b,k:2})}
// 6. Cover spots: something solid on one side, open on another so it is not just a cupboard; spread out.
const cov=[];N.forEach((n,i)=>{if(!n.main||n.crouch||!(n.full|n.low)||n.wall>2)return;const c=[...Array(8)].filter((_,d)=>(n.full|n.low)>>d&1).length;if(c>6)return;cov.push([(n.low?4:0)+(n.wall?1:0)-Math.abs(c-3)*0.5+(i%7)*0.01,i])});cov.sort((a,b)=>b[0]-a[0]);
const K=[],MAXC=240,cg=Math.min(200,Math.max(100,Math.sqrt(g.mainCount/MAXC)*CELL*0.8));for(const[,i]of cov){if(K.length>=MAXC)break;const n=N[i];if(K.some(k=>Math.hypot((N[k.n].x-n.x)*CELL,(N[k.n].y-n.y)*CELL,(N[k.n].z-n.z)*2)<cg))continue;
  const o=W.map((w,j)=>[Math.hypot(N[w.n].x-n.x,N[w.n].y-n.y)+Math.abs(N[w.n].z-n.z)/8,j]).sort((a,b)=>a[0]-b[0]).slice(0,10).find(([,j])=>straight(W[j].n,i)&&straight(i,W[j].n));if(o)K.push({n:i,w:o[1]})}
// 6b. A waypoint a that lies on the link h-b of its neighbour h gets a link to b of its own: a-h-b goes there and back over the same ground.
let spikes=0;{const add=[];W.forEach((w,h)=>w.to.forEach((e,b)=>{if(e.f)return;const p=pos(h),q=pos(b),L=Math.hypot(q[0]-p[0],q[1]-p[1]);for(const a of new Set([...w.to.keys(),...inc[h]])){const x=W[a].to.get(h);if(a===b||!x||x.f||W[a].to.has(b))continue;const o=pos(a),s=((o[0]-p[0])*(q[0]-p[0])+(o[1]-p[1])*(q[1]-p[1]))/L,off=Math.abs((o[0]-p[0])*(q[1]-p[1])-(o[1]-p[1])*(q[0]-p[0]))/L;
  if(s>8&&s<L-8&&off<9&&Math.abs(o[2]-p[2]-(q[2]-p[2])*s/L)<20){if(straight(w.n,W[b].n)&&straight(W[a].n,W[b].n))add.push([a,b]);if(W[b].to.has(h)&&!W[b].to.get(h).f&&!W[b].to.has(a)&&W[h].to.has(a)&&straight(W[b].n,W[a].n))add.push([b,a])}}}));
 for(const[a,b]of add)if(!W[a].to.has(b)){link(a,b,0);spikes++}console.log(map+': '+spikes+' links added against going there and back')}
// 6c. Ways out for spawn points that nobody can walk back to, such as a loft or a tower with a ladder: one way only, with a longer fall if need be.
let exits=0,shut=[];const inside=W.length;{const at=(x,y,z)=>{for(const n of g.at.get(x+','+y)||[])if(Math.abs(N[n].z-z)<=4)return n;return -1};
 for(const s of g.seeds){if(s.n<0){shut.push(s);continue}if(N[s.n].main)continue;const G=new Map([[s.n,0]]),F=new Map(),H=new Heap(),dn=new Set();H.push(0,s.n);let end=-1;
  while(H.n){const[k,n]=H.pop();if(dn.has(n))continue;dn.add(n);if(N[n].main){end=n;break}if(dn.size>40000)break;const go=(m,c,how)=>{if(m>=0&&!dn.has(m)&&k+c<(G.get(m)??1e9)){G.set(m,k+c);F.set(m,[n,how]);H.push(k+c,m)}};
   for(let d=0;d<8;d++){const m=N[n].nb[d];if(m>=0)go(m,linkCost(n,d,m),special(n,d)?((N[n].jump>>d&1?J:0)|(N[n].duck>>d&1?C:0)|(N[n].z-N[m].z>24?D:0)):0)}for(const m of N[n].lad||[]){const l=g.ladders.find(l=>l.top===n&&l.foot===m);if(l)go(m,200,DOWN)}for(const[d,z,far=1]of N[n].falls||[])go(at(N[n].x+DX[d]*far,N[n].y+DY[d]*far,z),N[n].z-z>250?3000:40,D)}
  if(end<0){shut.push(s);continue}
  const p=[],how=[];for(let n=end;n!==undefined;){p.unshift(n);const f=F.get(n);how.unshift(f?f[1]:0);n=f&&f[0]}
  let i=0,a=addWp(p[0]);while(i<p.length-1){let j=i+1,f=how[j];if(!f)for(let k=i+2;k<p.length&&!how[k];k++)if(straight(p[i],p[k],0))j=k;const b=addWp(p[j]);if(f===DOWN&&!W[a].to.has(b)){W[a].to.set(b,{c:300,f});LAD.push([b,a,g.ladders.find(l=>l.top===p[i]&&l.foot===p[j])])}else if(!W[a].to.has(b))link(a,b,f);a=b;i=j}
  if(W[a].n!==W[own[end]].n){const r=route(end,W[own[end]].n);if(r)join(r.path)}exits++}
 console.log(map+': '+exits+' spawn points with a one-way path out, '+shut.length+' without any'+(shut.length?': '+shut.slice(0,6).map(s=>s.cls.replace('mp_','').replace('_spawn','')+' '+[s.x,s.y,s.z]).join(' | '):''))}
// 6d. The grid is coarse. Where a waypoint lies close to an edge and there is room on the other side, put it up to 8 units further in.
// Those close to an edge also have to be hit more exactly, or the way on starts beside the plank instead of on it.
const R0=Math.round,moved=new Map(),tight=new Set();{const S=g.S,KS='15_71.5',KI='10.5_40',floor=(x,y,z,k=KI)=>{let f=-1e9;for(const i of S.column(x,y,k))if(i[1]<=z+8)f=Math.max(f,i[1]);return f},fits=(x,y,z)=>!S.column(x,y,KS).some(i=>i[0]<z+60&&i[1]>z+8);
 const keep=new Set();W.forEach((w,i)=>w.to.forEach((e,b)=>{if(e.f){keep.add(i);keep.add(b)}}));LAD.forEach(([a,b])=>{keep.add(a);keep.add(b)});
 const thin=(x,y,z)=>{let f=-1e9;for(const i of S.column(x,y,'1_40'))if(i[1]<=z+8)f=Math.max(f,i[1]);return f};
 W.forEach((w,i)=>{if(keep.has(i))return;const n=N[w.n],x=n.x*CELL,y=n.y*CELL;if(process.env.TIGHT==='2'&&[0,1,2,3,4,5,6,7].some(d=>{const u=(d&1?.7071:1)*14;return thin(x+DX[d]*u,y+DY[d]*u,n.z)<n.z-24}))tight.add(w.n);const rate=(a,b)=>{if(!fits(x+a,y+b,n.z)||Math.abs(floor(x+a,y+b,n.z,KS)-n.z)>8)return-1;let s=0;for(let d=0;d<8;d++){const u=d&1?.7071:1;for(const r of[5,10,15])if(floor(x+a+DX[d]*u*r,y+b+DY[d]*u*r,n.z)>n.z-24)s++}return s};
  const at0=rate(0,0);if(at0<0||at0===24)return;if(process.env.TIGHT)tight.add(w.n);if(process.env.NONUDGE)return;let best=at0,bp=null;for(const r of[4,8])for(let d=0;d<8;d++){const a=DX[d]*r,b=DY[d]*r,s=rate(a,b);if(s>best){best=s;bp=[a,b]}}if(bp)moved.set(w.n,[x+bp[0],y+bp[1]])});
 console.log(map+': '+moved.size+' waypoints moved away from an edge, '+tight.size+' close to one')}
// 6e. Links that did not work in the game, three times out of three (tools/linktest.js, kept in badlinks.json): out if there is another way, otherwise only as a last resort.
{const bad=(JSON.parse(fs.readFileSync(__dirname+'/badlinks.json','utf8'))[map]||[]),P=i=>{const n=N[W[i].n];return(moved.get(W[i].n)||[n.x*CELL,n.y*CELL]).concat(R0(n.z)).join()},at=new Map(W.map((w,i)=>[P(i),i]));let out=0,dear=0,gone=0;
 for(const[p,q]of bad){const a=at.get(p),b=at.get(q);if(a===undefined||b===undefined||!W[a].to.has(b)){gone++;continue}const e=W[a].to.get(b);W[a].to.delete(b);if(via(a,b,9000)<Infinity)out++;else{W[a].to.set(b,{...e,c:e.c+4000});dear++}}
 if(bad.length)console.log(map+': '+out+' links left out that did not work in the game, '+dear+' only as a last resort'+(gone?', '+gone+' no longer there':''))}
// ---- output
const rad=n=>[9,13,20,30,40][n.wall],R=Math.round,out=[];out.push(`// Generated by tools/nav/build.js from ${map}.bsp. Do not edit.`,'// Map data only: w = waypoint (position, arrival radius), e = one-way link (cost; 1 jump, 2 crouch, 4 drop'+(LAD.length?', 8 ladder up, 16 ladder down':'')+'),','// c = cover spot (solid sides standing / crouching, nearest waypoint), p = patrol point (1 busy, 2 spread), s = spawn point and its first waypoint'+(shut.length?', x = spawn point nobody gets away from':'')+','
,'// d = how far the ground dips below a link, n = link that is narrower than its ends, g = starting waypoint for a 64-unit cell, t = the same for a 32-unit tile where that one is behind something'+(exits?', b = waypoints from this number on may only lead out':'')+(LAD.length?', l = ladder (foot, top, place in front, direction to face).':'.'));
const calls=[];W.forEach((w,i)=>{const n=N[w.n];const m=moved.get(w.n)||[n.x*CELL,n.y*CELL];calls.push(`w((${m[0]},${m[1]},${R(n.z)}),${tight.has(w.n)?6:rad(n)});`)});W.forEach((w,i)=>w.to.forEach((e,b)=>calls.push(`e(${i},${b},${e.c},${e.f});`)));// how far the ground dips below the straight line of a link
const sag=(a,b)=>{let n=a,fx=N[a].x,fy=N[a].y,w=0;const s=Math.max(Math.abs(N[b].x-fx),Math.abs(N[b].y-fy)),sx=(N[b].x-fx)/s,sy=(N[b].y-fy)/s;for(let i=1;i<=s;i++){fx+=sx;fy+=sy;const x=Math.round(fx)-N[n].x,y=Math.round(fy)-N[n].y;let d=0;while(d<8&&(DX[d]!==x||DY[d]!==y))d++;if(d===8||N[n].nb[d]<0)return w;n=N[n].nb[d];w=Math.max(w,N[a].z+(N[b].z-N[a].z)*i/s-N[n].z)}return w};
let dips=0;W.forEach((w,i)=>w.to.forEach((e,b)=>{const v=e.f?0:sag(w.n,W[b].n);if(v>12){dips++;calls.push(`d(${i},${b},${R(v)});`)}}));
// links that squeeze past something although there is room at both ends: no cutting corners there
let slim=0;W.forEach((w,i)=>w.to.forEach((e,b)=>{if(e.f||rad(N[w.n])<20||rad(N[W[b].n])<20)return;const c=cells(w.n,W[b].n);if(!c||c.some(n=>N[n].wall<2)){slim++;calls.push(`n(${i},${b});`)}}));console.log(map+': '+slim+' narrow links between open places');
// ladders: foot, top, where to stand in front of it and which way to face
LAD.forEach(([a,b,l])=>calls.push(`l(${a},${b},(${l.F.join()},0),${l.yaw});`));
K.forEach(k=>{const n=N[k.n];calls.push(`c((${n.x*CELL},${n.y*CELL},${R(n.z)}),${n.full},${n.low},${k.w});`)});P.forEach(p=>calls.push(`p(${p.i},${p.k});`));
{const done=new Set();for(const q of g.seeds)if(q.n>=0&&(N[q.n].main||wpAt.has(q.n))&&!done.has(q.x+','+q.y)){done.add(q.x+','+q.y);const c=W.map((w,j)=>[Math.hypot(N[w.n].x-N[q.n].x,N[w.n].y-N[q.n].y)+Math.abs(N[w.n].z-N[q.n].z)/8,j]).sort((a,b)=>a[0]-b[0]).slice(0,25);
 let o=N[q.n].main?c.find(([,j])=>straight(q.n,W[j].n)):[0,wpAt.get(q.n)];if(!o)o=[0,own[q.n]];calls.push(`s((${q.x},${q.y},${R(N[q.n].z)}),${o[1]});`)}}
// 7. Where to start from: for each 64-unit cell, a waypoint that can be walked to in a straight line from most of it.
// Only stored where the closest waypoint is not already the right answer.
{const cells=new Map();N.forEach((n,i)=>{if(!n.main)return;const k=Math.floor(n.x/4)+'_'+Math.floor(n.y/4)+'_'+Math.floor((n.z+8)/48);if(!cells.has(k))cells.set(k,[]);cells.get(k).push(i)});
 const bucket=new Map();W.forEach((w,j)=>{const k=(N[w.n].x>>4)+','+(N[w.n].y>>4);if(!bucket.has(k))bucket.set(k,[]);bucket.get(k).push(j)});let kept=0,odd=0,tiles=0;const fine=(ns,best)=>{ // places in the cell from where a wall, a fence or a ledge is in the way of that waypoint: tiles of 32 units with one of their own
  const T=new Map();for(const i of ns)if(!straight(i,W[best].n)){odd++;const n=N[i],k=Math.floor(n.x/2)+','+Math.floor(n.y/2)+','+Math.floor((n.z+8)/48);if(!T.has(k))T.set(k,[]);T.get(k).push(i)}
  for(const[k,l]of T){const n=N[l[0]],c=[];for(let a=-2;a<=2;a++)for(let b=-2;b<=2;b++)for(const j of bucket.get(((n.x>>4)+a)+','+((n.y>>4)+b))||[]){const w=N[W[j].n];c.push([Math.hypot(w.x-n.x,w.y-n.y)*CELL+(w.z-n.z)**2*0.05,j])}c.sort((a,b)=>a[0]-b[0]);let w=-1,ws=0;for(const[,j]of c.slice(0,24)){const t=l.filter(i=>straight(i,W[j].n)).length;if(t>ws){ws=t;w=j;if(t===l.length)break}}if(w<0)w=own[l[0]];if(w<0||w===best)continue;tiles++;calls.push(`t(${k},${w});`)}};
 for(const[k,ns]of cells){const m=N[ns[ns.length>>1]],near=[];for(let a=-2;a<=2;a++)for(let b=-2;b<=2;b++)for(const j of bucket.get(((m.x>>4)+a)+','+((m.y>>4)+b))||[]){const w=N[W[j].n];near.push([Math.hypot(w.x-m.x,w.y-m.y)*CELL+(w.z-m.z)**2*0.05,j])}near.sort((a,b)=>a[0]-b[0]);
  const smp=ns.filter((_,i)=>i%3===0||ns.length<6);let best=-1,bs=0;for(const[,j]of near.slice(0,24)){let c=0;for(const i of smp)if(straight(i,W[j].n))c++;if(c>bs){bs=c;best=j;if(c===smp.length)break}}
  if(best<0){const o=own[ns[ns.length>>1]];if(o<0)continue;best=o}
  fine(ns,best);if(near.length&&near[0][1]===best)continue;kept++;calls.push(`g(${k.split("_").join()},${best});`)}
 console.log(map+': start lookup for '+kept+' of '+cells.size+' cells, '+tiles+' tiles for '+odd+' places behind something')}
shut.forEach(s=>calls.push(`x((${s.x},${s.y},${s.z}));`));if(W.length>inside&&exits)calls.push(`b(${inside});`);const parts=Math.ceil(calls.length/250);out.push('main()','{');for(let i=0;i<parts;i++)out.push(`\tpart${i}(); wait 0.05;`);out.push('}');for(let i=0;i<parts;i++){out.push(`part${i}()`,'{');const s=calls.slice(i*250,i*250+250);for(let j=0;j<s.length;j+=5)out.push('\t'+s.slice(j,j+5).join(' '));out.push('}')}
const NAV='maps\\mp\\gametypes\\_codbots_nav::';out.push(`w(o, r) { ${NAV}addWaypoint(o, r); }`,`e(a, b, c, f) { ${NAV}addLink(a, b, c, f); }`,`c(o, full, low, w) { ${NAV}addCover(o, full, low, w); }`,`p(w, k) { ${NAV}addPoint(w, k); }`,`d(a, b, z) { ${NAV}addDip(a, b, z); }`,`n(a, b) { ${NAV}addNarrow(a, b); }`,`t(x, y, z, w) { level.nav_tile[x + "_" + y + "_" + z] = w; }`,`g(x, y, z, w) { level.nav_cell[x + "_" + y + "_" + z] = w; }`,...(exits?['b(n) { level.nav_inside = n; }']:[]),...(shut.length?[`x(o) { ${NAV}addPerch(o); }`]:[]),...(LAD.length?[`l(a, b, o, y) { ${NAV}addLadder(a, b, o, y); }`]:[]),`s(o, w) { ${NAV}addSpawn(o, w); }`);
fs.writeFileSync(`mod/maps/MP/gametypes/_codbots_nav_${map}.gsc`,out.join('\n')+'\n');fs.mkdirSync('docs/nav',{recursive:true});
fs.writeFileSync(`testenv/${map}.json`,JSON.stringify({W:W.map((w,i)=>({p:moved.has(w.n)?[...moved.get(w.n),N[w.n].z]:pos(i),r:rad(N[w.n]),to:[...w.to].map(([b,e])=>[b,e.c,e.f])})),P,K:K.map(k=>({p:[N[k.n].x*CELL,N[k.n].y*CELL,N[k.n].z],full:N[k.n].full,low:N[k.n].low,w:k.w})),spawns:g.seeds.map(s=>[s.cls,s.x,s.y,s.z])}));
const M=N.filter(n=>n.main),mm=f=>M.reduce((r,v)=>[Math.min(r[0],f(v)),Math.max(r[1],f(v))],[1e9,-1e9]),[x0,x1]=mm(n=>n.x),[y0,y1]=mm(n=>n.y),[z0,z1]=mm(n=>n.z),s=Math.max(2,Math.floor(1500/Math.max(x1-x0,y1-y0))),im=new Img((x1-x0+3)*s,(y1-y0+3)*s),X=x=>(x-x0+1.5)*s,Y=y=>(y1-y+1.5)*s;
for(const n of M.sort((a,b)=>a.z-b.z)){const h=(n.z-z0)/(z1-z0||1);im.rect((n.x-x0+1)*s,(y1-n.y+1)*s,s,s,[40+130*h,75+60*(1-Math.abs(h-.5)*2),130-90*h].map(v=>v*(n.wall?0.8:0.5)))}
W.forEach((w,i)=>w.to.forEach((e,b)=>{const a=N[w.n],c=N[W[b].n];im.line(X(a.x),Y(a.y),X(c.x),Y(c.y),e.f&J?[255,90,90]:e.f&D?[255,170,60]:e.f&C?[220,120,255]:[190,200,210])}));K.forEach(k=>im.dot(X(N[k.n].x),Y(N[k.n].y),2,[90,230,120]));P.forEach(p=>im.dot(X(N[W[p.i].n].x),Y(N[W[p.i].n].y),5,p.k===1?[255,220,60]:[90,200,255]));im.save(`docs/nav/${map}.png`);
const L=W.reduce((s,w)=>s+w.to.size,0);console.log(`${map}: ${W.length} waypoints (${base} + ${W.length-base} at corners), ${L} links (jump ${W.reduce((s,w)=>s+[...w.to.values()].filter(e=>e.f&J).length,0)}, crouch ${W.reduce((s,w)=>s+[...w.to.values()].filter(e=>e.f&C).length,0)}, drop ${W.reduce((s,w)=>s+[...w.to.values()].filter(e=>e.f&D).length,0)}), ${cut} redundant removed, unjoined pairs ${failed}, reachable ${okF}/${okB}, points ${P.length}, cover ${K.length}, ${Date.now()-t0} ms, max links ${Math.max(...W.map(w=>w.to.size))}`);
