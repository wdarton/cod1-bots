// What the places of an objective have in common, whatever the mode: used by sd.js (bomb zones) and re.js (objects and where to take them).
// prepare() joins the route data to the walkable grid, takes out the links blocked by things that exist only in this mode, and adds ways round them.
const fs=require('fs'),{build,CELL,DX,DY}=require('./grid.js'),{load,MASK}=require('./bsp.js');
class Heap{constructor(){this.a=[]}push(k,v){const a=this.a;let i=a.push([k,v])-1;while(i&&a[(i-1)>>1][0]>a[i][0]){[a[i],a[(i-1)>>1]]=[a[(i-1)>>1],a[i]];i=(i-1)>>1}}
 pop(){const a=this.a,r=a[0],l=a.pop();if(a.length){a[0]=l;let i=0;for(;;){let c=2*i+1;if(c>=a.length)break;if(c+1<a.length&&a[c+1][0]<a[c][0])c++;if(a[c][0]>=a[i][0])break;[a[i],a[c]]=[a[c],a[i]];i=c}}return r}get n(){return this.a.length}}
const moved=(b,o)=>b.planes.map(p=>[p[0],p[1],p[2],p[3]+p[0]*o[0]+p[1]*o[1]+p[2]*o[2]]),originOf=e=>(e.origin||'0 0 0').split(' ').map(Number);
// MODES: script_gameobjectname of what the mode leaves in the map; spawns: class names of its starting points; gone: targetname of what the map's script takes away in it
function prepare(map,MODES,spawns,w0=load(`reference/bsp/${map}.bsp`),gone=[]){
  const t0=Date.now();
  const g=build(map,MODES,gone),N=g.N,nav=fs.readFileSync(`mod/maps/MP/gametypes/_codbots_nav_${map}.gsc`,'latin1');
  const W=[...nav.matchAll(/\bw\(\(([-\d.]+),([-\d.]+),([-\d.]+)\),(\d+)\)/g)].map(m=>m.slice(1,4).map(Number)),RAD=[...nav.matchAll(/\bw\(\([^)]*\),(\d+)\)/g)].map(m=>+m[1]),L=[...nav.matchAll(/\be\((\d+),(\d+),(\d+),(\d+)\)/g)].map(m=>m.slice(1).map(Number));
  const K=[...nav.matchAll(/\bc\(\(([-\d.]+),([-\d.]+),([-\d.]+)\),(\d+),(\d+),(\d+)\)/g)].map(m=>m.slice(1).map(Number)),Q=[...nav.matchAll(/\bp\((\d+),(\d)\)/g)].map(m=>+m[1]);
  const W0=W.length,inside=+((/^\s.*\bb\((\d+)\);/m.exec(nav)||[,W.length])[1]);
  // ---- objects that stand in the way only in this mode
  const things=[];for(const e of w0.ents){if(e.classname!=='script_brushmodel'||!MODES.includes(e.script_gameobjectname)||/^exploder/.test(e.targetname||''))continue;const m=w0.models[+e.model.slice(1)],o=originOf(e);for(const b of w0.brushes.slice(m.n[4],m.n[4]+m.n[5])){const P=moved(b,o);if(b.contents&MASK)things.push(P);if(/nosight/.test(b.mat)&&!(b.contents&1))g.V.add(P,b.min.map((v,k)=>v+o[k]),b.max.map((v,k)=>v+o[k]),'g')}}
  const usable=j=>(j<inside||j>=W0)&&wc[j]>=0,extra=[];
  const hits=(p,q)=>{const n=Math.ceil(Math.hypot(p[0]-q[0],p[1]-q[1])/6)||1;for(let i=0;i<=n;i++){const c=p.map((v,k)=>v+(q[k]-v)*i/n);if(things.some(P=>P.every(z=>z[0]*c[0]+z[1]*c[1]+z[2]*(z[2]>0?c[2]+18:c[2]+70)<z[3]+15*(Math.abs(z[0])+Math.abs(z[1])))))return true}return false};
  const shut=L.filter(([a,b])=>hits(W[a],W[b])),open=new Set(shut.map(([a,b])=>a+','+b)),to=W.map(()=>[]),from=W.map(()=>[]);for(const[a,b]of L)if(!open.has(a+','+b)){to[a].push(b);from[b].push(a)}
  const flood=(s,f)=>{const seen=new Set([s]),q=[s];for(let h=0;h<q.length;h++)for(const m of f[q[h]])if(!seen.has(m)){seen.add(m);q.push(m)}return seen};
  let good;const regood=()=>{good=new Set();for(let s=0;s<Math.min(40,W.length);s+=3){const a=flood(s,to),b=flood(s,from),c=new Set([...a].filter(x=>b.has(x)));if(c.size>good.size)good=c;if(good.size>W.length/2)break}};
  // ---- eyes: walls block them, and so do leaves
  for(const b of g.w.brushes)if(/nosight_noclip|clip_nosight_nothing|clipfoliage/.test(b.mat)&&!(b.contents&1))g.V.add(b.planes,b.min,b.max,'g');g.V.size(1,1);
  const clear=(a,b)=>{const d=Math.hypot(b[0]-a[0],b[1]-a[1],b[2]-a[2]),n=Math.ceil(d/6);for(let i=1;i<n;i++){const k=i/n,z=a[2]+(b[2]-a[2])*k;if(g.V.column(a[0]+(b[0]-a[0])*k,a[1]+(b[1]-a[1])*k,'1_1').some(s=>z>s[0]&&z<s[1]))return false}return true};
  const P=i=>[N[i].x*CELL,N[i].y*CELL,N[i].z],up=(i,h)=>{const p=P(i);p[2]+=h;return p},d3=(p,q)=>Math.hypot(p[0]-q[0],p[1]-q[1],p[2]-q[2]);
  const special=(a,d)=>((N[a].jump|N[a].duck)>>d&1)||N[a].z-N[N[a].nb[d]].z>24;
  const straight=(a,b)=>{let n=a,fx=N[a].x,fy=N[a].y;const s=Math.max(Math.abs(N[b].x-fx),Math.abs(N[b].y-fy));if(!s)return a===b;const w=Math.min(1,N[a].wall,N[b].wall),sx=(N[b].x-fx)/s,sy=(N[b].y-fy)/s;for(let i=0;i<s;i++){fx+=sx;fy+=sy;const x=Math.round(fx)-N[n].x,y=Math.round(fy)-N[n].y;let d=0;while(d<8&&(DX[d]!==x||DY[d]!==y))d++;if(d===8||N[n].nb[d]<0||special(n,d))return false;n=N[n].nb[d];if(N[n].wall<w)return false}return n===b};
  const wc=W.map((p,j)=>{let b=-1,bd=20;for(let x=Math.floor(p[0]/CELL);x<=Math.ceil(p[0]/CELL);x++)for(let y=Math.floor(p[1]/CELL);y<=Math.ceil(p[1]/CELL);y++)for(const n of g.at.get(x+','+y)||[]){const d=d3(P(n),p);if(d<bd){bd=d;b=n}}return b});
  const closest=i=>{const p=P(i);return W.map((w,j)=>[Math.hypot(w[0]-p[0],w[1]-p[1])+Math.abs(w[2]-p[2])*2,j]).filter(([d,j])=>usable(j)&&d<700).sort((a,b)=>a[0]-b[0]).slice(0,30).find(([,j])=>straight(wc[j],i)&&straight(i,wc[j]))?.[1]??-1};
  const bits=n=>[...Array(8)].filter((_,d)=>(n.full|n.low)>>d&1).length,cost=(i,d,m)=>((d&1)?1.4142:1)*CELL+(special(i,d)?150:0);
  const back=N.map(()=>[]),ahead=N.map(()=>[]);N.forEach((n,i)=>{if(n.main){n.nb.forEach((m,d)=>{if(m>=0){back[m].push([i,cost(i,d,m)]);ahead[i].push([m,cost(i,d,m)])}});for(const m of n.lad||[]){back[m].push([i,300]);ahead[i].push([m,300])}}});
  const spread=(S,G)=>{const dist=new Map(S.map(s=>[s,0])),next=new Map(),h=new Heap();for(const s of S)h.push(0,s);while(h.n){const[d,n]=h.pop();if(d>dist.get(n))continue;for(const[m,c]of G[n]){const v=d+c*(N[m].wall?1:1.3);if(v<(dist.get(m)??1e9)){dist.set(m,v);next.set(m,n);h.push(v,m)}}}return{dist,next}};
  // ---- where an object blocks the usual way there may be another one round it, and a zone may lie where no waypoint can be reached in a straight line: add what is missing
  const chain=(a,b)=>{const{dist,next}=spread([wc[b]],back);if(!dist.has(wc[a])||dist.get(wc[a])>2500)return false;const p=[wc[a]];while(p[p.length-1]!==wc[b])p.push(next.get(p[p.length-1]));let i=0,at=a;
    while(i<p.length-1){const d=N[p[i]].nb.indexOf(p[i+1]);if(d<0)return false;let j=i+1,f=0;if(special(p[i],d)){f=(N[p[i]].jump>>d&1?1:0)|(N[p[i]].duck>>d&1?2:0)|(N[p[i]].z-N[p[j]].z>24?4:0)}else for(let k=i+2;k<p.length&&!special(p[k-1],N[p[k-1]].nb.indexOf(p[k]));k++)if(straight(p[i],p[k]))j=k;
      let n=wc.findIndex((c,q)=>c===p[j]&&usable(q));if(n<0){n=W.push(P(p[j]))-1;wc.push(p[j]);to.push([]);from.push([]);extra.push(`w((${P(p[j]).map(Math.round).join()}),${[9,13,20,30,40][N[p[j]].wall]});`)}
      if(n!==at&&!to[at].includes(n)){const c=Math.hypot(W[at][0]-W[n][0],W[at][1]-W[n][1]);to[at].push(n);from[n].push(at);extra.push(`e(${at},${n},${Math.max(8,Math.round(c*1.3+(f&1?120:0)+(f&2?40:0)+(f&4?60:0)))},${f});`)}at=n;i=j}return true};
  const along=(a,b,max)=>{const G=new Map([[a,0]]),h=new Heap();h.push(0,a);while(h.n){const[k,n]=h.pop();if(n===b)return k;if(k>max)return 1e9;if(k>G.get(n))continue;for(const m of to[n]){const c=k+Math.hypot(W[n][0]-W[m][0],W[n][1]-W[m][1]);if(c<(G.get(m)??1e9)){G.set(m,c);h.push(c,m)}}}return 1e9};
  let mended=0;for(let r=0;r<2;r++)for(const[a,b]of shut)if(wc[a]>=0&&wc[b]>=0&&along(a,b,3000)>Math.hypot(W[a][0]-W[b][0],W[a][1]-W[b][1])*1.8+150&&chain(a,b))mended++;
  // waypoints an object stands on: their other neighbours are joined around it
  for(const x of new Set(shut.flat()))if(wc[x]<0||hits(W[x],W[x])){const nb=[...new Set([...L.filter(l=>l[0]===x).map(l=>l[1]),...L.filter(l=>l[1]===x).map(l=>l[0])])].filter(j=>usable(j)&&!hits(W[j],W[j]));for(const a of nb)for(const b of nb)if(a!==b&&along(a,b,3000)>Math.hypot(W[a][0]-W[b][0],W[a][1]-W[b][1])*1.8+150&&chain(a,b))mended++}
  regood();const lost=W.map((_,i)=>i).filter(i=>i<inside&&!good.has(i));lost.forEach(i=>wc[i]=-1);
  const all=g.seeds.filter(s=>spawns.test(s.cls)),starts=['allied','axis'].map(t=>[...new Set(all.filter(s=>s.cls.endsWith(t)&&s.n>=0&&N[s.n].main).map(s=>s.n))]);
  const bad=all.filter(s=>s.n<0||!N[s.n].main);
  const off=starts.map(S=>spread(S.slice(0,1),ahead).dist); // walking distance from each side's starting area
  const tightWays=L.filter(([a,b])=>RAD[a]<=13&&RAD[b]<=13).map(([a,b])=>[W[a],W[b]]); // stairs, planks, gaps: whoever waits there blocks them
  // cells inside a trigger that people can walk into
  const within=z=>N.map((n,i)=>i).filter(i=>{const n=N[i],x=n.x*CELL,y=n.y*CELL;return n.main&&n.z<z.max[2]-2&&n.z+66>z.min[2]&&x>z.min[0]+4&&x<z.max[0]-4&&y>z.min[1]+4&&y<z.max[1]-4&&z.brushes.some(B=>B.every(p=>Math.abs(p[2])>0.5||p[0]*x+p[1]*y+p[2]*(n.z+5)<p[3]-4))});
  // well apart, best first, each with the waypoint to go there from
  const pick=(cand,rate,gaps,most,S=[],top=1e9)=>{const left=cand.slice().sort((a,b)=>rate(b)-rate(a));for(const gap of gaps)for(const i of left){if(S.length>=most)break;if(S.some(s=>d3(P(s.i),P(i))<gap))continue;const w=closest(i);if(w>=0&&w<top)S.push({i,w})}return S};
  // a waypoint at cell b, joined to those around it: 0 if that worked in both directions
  const join=b=>{const p=P(b),q=W.map((w,j)=>[d3(w,p),j]).filter(([d,j])=>usable(j)&&d<900).sort((x,y)=>x[0]-y[0]).slice(0,6);const j=W.push(p)-1;wc.push(b);to.push([]);from.push([]);extra.push(`w((${p.map(Math.round).join()}),${[9,13,20,30,40][N[b].wall]});`);let there=0,home=0;for(const[,k]of q){if(!there&&chain(k,j))there=1;if(!home&&chain(j,k))home=1}return !there||!home};
  // would somebody waiting at a cell be in the way of those who come along next from these places?
  const lanes=(next,froms)=>{const lane=new Set();for(const s of froms){let n=s;while(next.has(n)){n=next.get(n);if(N[n].wall<3)lane.add(n)}}const inLane=i=>{for(let x=-2;x<=2;x++)for(let y=-2;y<=2;y++)for(const n of g.at.get((N[i].x+x)+','+(N[i].y+y))||[])if(lane.has(n)&&Math.abs(N[n].z-N[i].z)<50)return true;
      const p=P(i);return tightWays.some(([a,b])=>{const u=[b[0]-a[0],b[1]-a[1]],l2=u[0]*u[0]+u[1]*u[1]||1,k=Math.max(0,Math.min(1,((p[0]-a[0])*u[0]+(p[1]-a[1])*u[1])/l2));return Math.abs(a[2]+(b[2]-a[2])*k-p[2])<45&&Math.hypot(a[0]+u[0]*k-p[0],a[1]+u[1]*k-p[1])<33})};
    return{lane,inLane}};
  // S: places at the objective, dist/next: the ways there, mid: its middle, own: how far it is from each side's start, more: other places people come from, not: cells to keep free
  const around=(S,dist,next,mid,own,more,not=()=>false)=>{
    // where people come into view, counted for each side
    const V=[],blind=[0,0];starts.forEach((T,side)=>{for(const s of[...T,...more]){if(!dist.has(s))continue;const p=[s];while(next.has(p[p.length-1]))p.push(next.get(p[p.length-1]));let hit=-1;
      for(let k=0;k<p.length&&hit<0;k+=3){if(d3(P(p[k]),mid)>2000)continue;const q=up(p[k],45);if(S.filter(s=>clear(up(s.i,58),q)).length>=Math.min(2,S.length))hit=k}
      if(hit<0){blind[side]++;continue}const q=up(p[Math.min(hit+2,p.length-1)],45);if(d3(q,mid)<150)continue;let o=V.find(v=>d3(v.p,q)<170);if(!o)V.push(o={p:q,n:[0,0]});o.n[side]++}});
    V.sort((a,b)=>b.n[0]+b.n[1]-a.n[0]-a.n[1]);V.splice(10);
    // places around it from where it can be watched, with something to hide behind; k: how much farther from each side's start than the objective itself
    const{inLane}=lanes(next,[...starts.flat(),...more]);
    const G=[],pool=[];for(const[i,d]of dist){if(d<150||d>1300||!N[i].main||N[i].crouch||not(i))continue;const c=bits(N[i]);if(c>6)continue;const e=d3(P(i),mid);if(e<150||inLane(i))continue;pool.push([Math.min(c,4)*0.8+(N[i].wall?0.4:0)-Math.abs(e-450)/600+(i%11)*0.02,i,d])}pool.sort((a,b)=>b[0]-a[0]);
    for(const gap of[150,90])for(const[,i]of pool){if(G.length>=(gap>100?18:8))break;const p=P(i);if(G.some(q=>d3(P(q.i),p)<gap))continue;const eye=up(i,58),v=S.filter(s=>clear(eye,up(s.i,42))).length;if(v<Math.max(1,S.length*0.4))continue;const w=closest(i);if(w>=0)G.push({i,w,k:off.map((o,t)=>Math.max(-999,Math.min(999,Math.round((o.get(i)??1e9)-own[t]))))})}
    return{V,blind,G}};
  return{t0,join,lanes,g,N,W,W0,L,K,Q,inside,things,shut,hits,to,from,wc,extra,P,up,d3,clear,straight,closest,bits,spread,back,ahead,along,chain,lost,all,starts,bad,off,mended,usable,within,pick,around,f:p=>p.map(v=>Math.round(v)).join()}}
module.exports={prepare,moved,originOf,Heap,CELL,DX,DY,load};
