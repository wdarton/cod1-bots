// node tools/nav/hq.js <map...> : what bots need to know about each Headquarters radio
// Reads the waypoints from the route data, so run it again whenever tools/nav/build.js has changed that.
// Writes mod/maps/MP/gametypes/_codbots_hq_<map>.gsc
const fs=require('fs'),path=require('path'),{build,CELL,DX,DY}=require('./grid.js'),{load}=require('./bsp.js');
const RADIUS=120,HIGH=50; // from hq.gsc: how close to the radio a player has to be, and how much higher or lower at most
// Later game versions replaced some map scripts, so the newest one counts; what is commented out in it does not. Four maps carry their radios in the map file.
function radios(map){for(const p of['pakb','paka','pak9','pak8']){const f=`reference/${p}/maps/MP/${map}.gsc`;if(!fs.existsSync(f))continue;const r=[...fs.readFileSync(f,'latin1').replace(/\/\*[\s\S]*?\*\//g,'').replace(/\/\/.*/g,'').matchAll(/radio\.origin\s*=\s*\(([^)]*)\)/g)].map(m=>m[1].split(',').map(Number));if(r.length)return r;break}
  return load(`reference/bsp/${map}.bsp`).ents.filter(e=>e.targetname==='hqradio').map(e=>e.origin.split(' ').map(Number))}
class Heap{constructor(){this.a=[]}push(k,v){const a=this.a;let i=a.push([k,v])-1;while(i&&a[(i-1)>>1][0]>a[i][0]){[a[i],a[(i-1)>>1]]=[a[(i-1)>>1],a[i]];i=(i-1)>>1}}
 pop(){const a=this.a,r=a[0],l=a.pop();if(a.length){a[0]=l;let i=0;for(;;){let c=2*i+1;if(c>=a.length)break;if(c+1<a.length&&a[c+1][0]<a[c][0])c++;if(a[c][0]>=a[i][0])break;[a[i],a[c]]=[a[c],a[i]];i=c}}return r}get n(){return this.a.length}}
function make(map){
  const t0=Date.now(),g=build(map),N=g.N,R=radios(map),nav=fs.readFileSync(`mod/maps/MP/gametypes/_codbots_nav_${map}.gsc`,'latin1');
  const W=[...nav.matchAll(/\bw\(\(([-\d.]+),([-\d.]+),([-\d.]+)\),(\d+)\)/g)].map(m=>m.slice(1,4).map(Number)),L=[...nav.matchAll(/\be\((\d+),(\d+),(\d+),(\d+)\)/g)].map(m=>m.slice(1).map(Number));
  const inside=+((/^\s.*\bb\((\d+)\);/m.exec(nav)||[,W.length])[1]);
  // eyes: walls block them, and so do leaves
  for(const b of g.w.brushes)if(/nosight_noclip|clip_nosight_nothing|clipfoliage/.test(b.mat)&&!(b.contents&1))g.V.add(b.planes,b.min,b.max,'g');g.V.size(1,1);
  const clear=(a,b)=>{const d=Math.hypot(b[0]-a[0],b[1]-a[1],b[2]-a[2]),n=Math.ceil(d/6);for(let i=1;i<n;i++){const k=i/n,z=a[2]+(b[2]-a[2])*k;if(g.V.column(a[0]+(b[0]-a[0])*k,a[1]+(b[1]-a[1])*k,'1_1').some(s=>z>s[0]&&z<s[1]))return false}return true};
  const P=i=>[N[i].x*CELL,N[i].y*CELL,N[i].z],up=(i,h)=>{const p=P(i);p[2]+=h;return p},d3=(p,q)=>Math.hypot(p[0]-q[0],p[1]-q[1],p[2]-q[2]);
  const special=(a,d)=>((N[a].jump|N[a].duck)>>d&1)||N[a].z-N[N[a].nb[d]].z>24;
  const straight=(a,b)=>{let n=a,fx=N[a].x,fy=N[a].y;const s=Math.max(Math.abs(N[b].x-fx),Math.abs(N[b].y-fy));if(!s)return a===b;const w=Math.min(1,N[a].wall,N[b].wall),sx=(N[b].x-fx)/s,sy=(N[b].y-fy)/s;for(let i=0;i<s;i++){fx+=sx;fy+=sy;const x=Math.round(fx)-N[n].x,y=Math.round(fy)-N[n].y;let d=0;while(d<8&&(DX[d]!==x||DY[d]!==y))d++;if(d===8||N[n].nb[d]<0||special(n,d))return false;n=N[n].nb[d];if(N[n].wall<w)return false}return n===b};
  const wc=W.map(p=>{let b=-1,bd=20;for(let x=Math.floor(p[0]/CELL);x<=Math.ceil(p[0]/CELL);x++)for(let y=Math.floor(p[1]/CELL);y<=Math.ceil(p[1]/CELL);y++)for(const n of g.at.get(x+','+y)||[]){const d=d3(P(n),p);if(d<bd){bd=d;b=n}}return b});
  const closest=i=>{const p=P(i);return W.map((w,j)=>[Math.hypot(w[0]-p[0],w[1]-p[1])+Math.abs(w[2]-p[2])*2,j]).filter(([d,j])=>j<inside&&d<700&&wc[j]>=0).sort((a,b)=>a[0]-b[0]).slice(0,30).find(([,j])=>straight(wc[j],i)&&straight(i,wc[j]))?.[1]??-1};
  const bits=n=>[...Array(8)].filter((_,d)=>(n.full|n.low)>>d&1).length;
  const back=N.map(()=>[]);N.forEach((n,i)=>{if(n.main){n.nb.forEach((m,d)=>{if(m>=0)back[m].push([i,((d&1)?1.4142:1)*CELL+(special(i,d)?150:0)])});for(const m of n.lad||[])back[m].push([i,300])}});
  const starts=[...new Set(g.seeds.filter(s=>/teamdeathmatch/.test(s.cls)&&s.n>=0&&N[s.n].main).map(s=>s.n))];
  const out=[],say=[];
  R.forEach((r,no)=>{
    const near=(lim,hi,low)=>N.map((n,i)=>i).filter(i=>N[i].main&&(low||!N[i].crouch)&&d3(P(i),r)<=lim&&Math.abs(N[i].z-r[2])<=hi);
    // 1. where to stand inside the circle: next to something solid if there is anything, well apart
    let S=[],cand=[];const rate=i=>Math.min(bits(N[i]),5)*0.6+(N[i].wall?0.5:0)-(d3(P(i),r)>90?1:0)+(i%7)*0.01;
    for(const how of[[96,44,false],[110,47,false],[114,48,true]]){if(S.length>=4)break;S=[];cand=near(...how).sort((a,b)=>rate(b)-rate(a)); // the closer to the radio the better, if there is room
    for(const gap of[52,34,17])for(const i of cand){if(S.length>=8||(gap<50&&S.length>=5)||(gap<30&&S.length>=3))break;if(S.some(s=>d3(P(s.i),P(i))<gap))continue;const w=closest(i);if(w>=0)S.push({i,w})}}
    if(!S.length){say.push(`  radio ${no} (${r}): NO PLACE TO STAND, ${cand.length} cells`);out.push(`r(${no},(${r.join()}));`);return}
    // which of them are joined by a straight walk that stays inside
    const join=S.map((a,k)=>S.reduce((v,b,j)=>v|(j!==k&&straight(a.i,b.i)&&straight(b.i,a.i)?1<<j:0),0));
    // 2. walking distance to the circle from everywhere, and the way there
    const dist=new Map(S.map(s=>[s.i,0])),next=new Map(),h=new Heap();for(const s of S)h.push(0,s.i);while(h.n){const[d,n]=h.pop();if(d>dist.get(n))continue;for(const[m,c]of back[n]){const v=d+c*(N[m].wall?1:1.3);if(v<(dist.get(m)??1e9)){dist.set(m,v);next.set(m,n);h.push(v,m)}}}
    // 3. where people come into view on their way to the radio: what those who hold it should keep an eye on
    const V=[];let blind=0;for(const s of starts){if(!dist.has(s))continue;const p=[s];while(next.has(p[p.length-1]))p.push(next.get(p[p.length-1]));let hit=-1;
      for(let k=0;k<p.length&&hit<0;k+=3){if(d3(P(p[k]),r)>1800)continue;const q=up(p[k],45);if(S.filter(s=>clear(up(s.i,58),q)).length>=Math.min(2,S.length))hit=k}
      if(hit<0){blind++;continue}const q=up(p[Math.min(hit+2,p.length-1)],45);if(d3(q,r)<130)continue;const o=V.find(v=>d3(v.p,q)<170);if(o)o.n++;else V.push({p:q,n:1})}
    V.sort((a,b)=>b.n-a.n);V.splice(8);
    // 4. places around it from where the circle can be watched: something to hide behind, and not all at the same distance
    const G=[],pool=[];for(const[i,d]of dist){if(d<170||d>900||!N[i].main||N[i].crouch)continue;const c=bits(N[i]);if(c>6)continue;const e=d3(P(i),r);if(e<140)continue;pool.push([Math.min(c,4)*0.8+(N[i].wall?0.4:0)-Math.abs(e-380)/500+(i%11)*0.02,i,d])}pool.sort((a,b)=>b[0]-a[0]);
    for(const[,i]of pool){if(G.length>=14)break;const p=P(i);if(G.some(q=>d3(P(q.i),p)<120))continue;const eye=up(i,58),v=S.filter(s=>clear(eye,up(s.i,42))).length;if(v<Math.max(1,S.length*0.4))continue;const w=closest(i);if(w>=0)G.push({i,w})}
    const f=p=>p.map(v=>Math.round(v)).join();
    out.push(`r(${no},(${r.join()}));`,...S.map((s,k)=>`i(${no},(${f(P(s.i))}),${s.w},${join[k]});`),...G.map(q=>`o(${no},(${f(P(q.i))}),${N[q.i].full},${N[q.i].low},${q.w});`),...V.map(v=>`v(${no},(${f(v.p)}),${v.n});`));
    say.push(`  radio ${no} (${r}): ${S.length} places inside${S.length<4?' (FEW)':''}, joined ${join.map(j=>j.toString(2).replace(/0/g,'').length).join('')}, ${G.length} around it, ${V.length} ways in${V.length?'':' (NONE)'} (${V.map(v=>v.n).join()}), unseen from ${blind} of ${starts.length} starts, walk ${Math.round(Math.min(...starts.map(s=>dist.get(s)??1e9)))}..${Math.round(Math.max(...starts.map(s=>dist.get(s)??1e9)))}`);
  });
  const lines=[`// Generated by tools/nav/hq.js from ${map}.bsp and the route data. Do not edit.`,'// r = radio, i = place to stand inside its circle (closest waypoint, which of the others can be walked to directly), o = place around it to watch from',
   '// (solid sides standing / crouching, closest waypoint), v = where people on their way to it come into view (how many of the starting points lead past there).','main()','{',`	level.hq_built = ${W.length}; // waypoints the numbers below refer to`];
  const parts=Math.ceil(out.length/120);for(let k=0;k<parts;k++)lines.push(`	part${k}(); wait 0.05;`);lines.push('}');for(let k=0;k<parts;k++){lines.push(`part${k}()`,'{');const s=out.slice(k*120,k*120+120);for(let j=0;j<s.length;j+=4)lines.push('	'+s.slice(j,j+4).join(' '));lines.push('}')}
  const M='maps\\mp\\gametypes\\_codbots_hq::';lines.push(`r(n, o) { ${M}addRadio(n, o); }`,`i(n, o, w, j) { ${M}addInside(n, o, w, j); }`,`o(n, o, full, low, w) { ${M}addAround(n, o, full, low, w); }`,`v(n, p, c) { ${M}addView(n, p, c); }`);
  fs.writeFileSync(`mod/maps/MP/gametypes/_codbots_hq_${map}.gsc`,lines.join('\n')+'\n');
  return `${map}: ${R.length} radios, ${Date.now()-t0} ms\n`+say.join('\n')}
module.exports={radios};
if(require.main===module)for(const m of process.argv.slice(2))console.log(make(m));
