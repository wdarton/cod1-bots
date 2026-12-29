// Builds the walkable grid for one map: nodes every 16 units on every floor, and the steps possible between them.
const {load,Solids,triPlanes,MASK}=require('./bsp.js');
const CELL=16,STEP=18,DROP=120,FALL=300/* up to about 250 does not hurt, 300 costs up to a third of the health */,STAND=71.5,CROUCH=52,DX=[1,1,0,-1,-1,-1,0,1],DY=[0,1,1,1,0,-1,-1,-1];
// Maps built with the later rules: crouching down into a low doorway (not Ship, where it only adds crawl spaces), and ladders that end under a ceiling. The data of the
// other maps was made without them, and stays reproducible that way.
const LATER=process.env.LATER?()=>process.env.LATER==='1':m=>/^mp_(rocket|ship)$/.test(m);
// solid: objects that exist only in some modes and stand in the way there, by script_gameobjectname. gone: what the map's script takes away in this mode, by targetname
function build(map,solid=[],gone=[]){const later=LATER(map),slips=later||map==='mp_depot',JUMP=map==='mp_ship'?37:33; // a jump is good for 39 units; Ship has crates of 36 below its ladders
  const w=load(`reference/bsp/${map}.bsp`),S=new Solids(),V=new Solids(),T=new Solids(); // player collision | sight | hazards
  const box=v=>[[0,1,2].map(k=>Math.min(...v.map(p=>p[k]))),[0,1,2].map(k=>Math.max(...v.map(p=>p[k])))];
  const w0=w.models[0].n,modelOf=(i)=>w.models.findIndex(m=>i>=m.n[4]&&i<m.n[4]+m.n[5]);
  const entOf={};w.ents.forEach(e=>{if(e.model&&e.model[0]==='*')entOf[+e.model.slice(1)]=e});
  w.brushes.forEach((b,i)=>{const m=modelOf(i);let min=b.min,max=b.max,P=b.planes;
    if(m>0){const e=entOf[m];if(!e)return;const o=(e.origin||'0 0 0').split(' ').map(Number);P=P.map(p=>[p[0],p[1],p[2],p[3]+p[0]*o[0]+p[1]*o[1]+p[2]*o[2]]);min=min.map((v,k)=>v+o[k]);max=max.map((v,k)=>v+o[k]);
      if(/^trigger/.test(e.classname)){if(e.targetname==='minefield'||e.classname==='trigger_hurt')T.add(P,min,max,e.classname);return}
      if(gone.includes(e.targetname))return;
      if(e.script_gameobjectname&&!(solid.includes(e.script_gameobjectname)&&!/^exploder/.test(e.targetname||'')))return;}
    if(b.contents&MASK)S.add(P,min,max,'b');if(b.contents&1)V.add(P,min,max,'b')});
  for(const t of w.tris){const P=triPlanes(t),[a,b]=box(t.v);if(t.contents&MASK)S.add(P,a,b,'t');if(t.contents&1)V.add(P,a,b,'t')}
  const KS=S.size(15,STAND),KC=S.size(15,CROUCH),KF=S.size(4,40),KI=S.size(10.5,40),K1=S.size(1,40),KP=V.size(4,8),KT=T.size(15,STAND);
  const cache=new Map(),col=(x,y,k)=>{const id=(k===KS?'s':k===KC?'c':'f')+x+','+y;let c=cache.get(id);if(!c)cache.set(id,c=S.column(x*CELL/2,y*CELL/2,k));return c}; // x,y in half cells
  // free gap containing height z: {floor, slope, top} or null
  const gap=(x,y,k,z)=>{const c=col(x,y,k);let fl=-1e9,nz=1;for(const i of c){if(i[1]<=z+0.03){fl=i[1];nz=i[2]}else return i[0]>=z-0.03?{fl,nz,top:i[0]}:null}return{fl,nz,top:1e9}};
  const N=[],at=new Map();
  const find=(cx,cy,z)=>{for(const n of at.get(cx+','+cy)||[])if(Math.abs(N[n].z-z)<=4)return n;return-1};
  const add=(cx,cy,z)=>{if(T.column(cx*CELL,cy*CELL,KT).some(i=>z+1>i[0]&&z+1<i[1]))return-1;const g=gap(cx*2,cy*2,KS,z+0.1);
    const n=N.push({x:cx,y:cy,z,crouch:!(g&&g.top>=z&&z-g.fl<1),nb:new Array(8).fill(-1),jump:0,duck:0,wall:4,main:false,full:0,low:0})-1;const k=cx+','+cy;if(at.has(k))at.get(k).push(n);else at.set(k,[n]);return n};
  // The player is a rounded capsule. Move one along in small steps: its feet ride over what is under it, and whatever
  // stands 15 units ahead may be at most "rise" above the feet. Many small stairs pass, one tall ledge does not.
  const at2=(x,y,z)=>{let fl=-1e9;for(const i of S.column(x,y,KF)){if(i[1]<=z+0.03)fl=i[1];else return i[0]>=z-0.03?fl:null}return fl};
  const under=(x,y,ux,uy,z)=>{let f=-1e9;for(let r=-15;r<=15;r+=3){const h=at2(x+ux*r,y+uy*r,z);if(h===null)continue;f=Math.max(f,h-(15-Math.sqrt(225-r*r)))}return f};
  const climbs=(n,d,rise)=>{const len=(d&1)?1.41421:1,ux=DX[d]/len,uy=DY[d]/len,x=n.x*CELL,y=n.y*CELL;let feet=under(x,y,ux,uy,n.z+1);if(feet<n.z-20)feet=n.z-8;
    for(let s=0;s<=CELL*len+0.1;s+=4){const f=under(x+ux*s,y+uy*s,ux,uy,feet+rise+0.5);if(f<feet-60)return false;feet=f;if(at2(x+ux*(s+15),y+uy*(s+15),feet+rise+0.5)===null)return false}return true};
  // Feet are round: more than about 10 units over an edge a player slips off, and where the ground right below is too steep it slides down,
  // even if one corner of the player's box would still find something to rest on.
  const holds=new Map(),firm=(cx,cy,z)=>{const id=cx+','+cy+','+Math.round(z);let r=holds.get(id);if(r!==undefined)return r;let a=-1e9,b=-1e9,nz=1;for(const i of S.column(cx*CELL,cy*CELL,KI))if(i[1]<=z+0.1)a=i[1];
    for(const i of S.column(cx*CELL,cy*CELL,K1))if(i[1]<=z+0.1){b=i[1];nz=i[2]}r=a>z-12&&!(b>z-26&&nz<0.7);holds.set(id,r);return r};
  // up, across (checked halfway and at the far cell), then down
  const step=(n,d,rise,k)=>{const a=gap(n.x*2,n.y*2,k,n.z+0.1);if(!a)return null;const u=Math.min(n.z+rise,a.top-0.05);if(u<n.z)return null;
    const m=gap(n.x*2+DX[d],n.y*2+DY[d],k,u);if(!m)return null;const e=gap(n.x*2+2*DX[d],n.y*2+2*DY[d],k,u);if(!e)return null;if(e.fl<n.z-24)n.cliff=true;
    // a sill with too little under the feet to stand on, with a drop behind it: one slips off and down
    if(slips&&k===KS&&rise===STEP&&e.nz>=0.7&&Math.abs(e.fl-n.z)<12&&!firm(n.x+DX[d],n.y+DY[d],e.fl)){const q=gap(n.x*2+4*DX[d],n.y*2+4*DY[d],k,n.z+1);if(q&&q.nz>=0.7&&q.fl<n.z-24&&q.fl>=n.z-FALL&&firm(n.x+2*DX[d],n.y+2*DY[d],q.fl)&&!(n.falls||[]).some(f=>f[0]===d))(n.falls??=[]).push([d,q.fl,2])}
    if(e.nz<0.7||!firm(n.x+DX[d],n.y+DY[d],e.fl))return null;if(e.fl<n.z-DROP){if(e.fl>=n.z-FALL&&k===KS&&rise===STEP)(n.falls??=[]).push([d,e.fl]);return null}
    if(e.fl>n.z-10){const low=(x,y,z)=>{const q=gap(x,y,KF,z+0.5);return q&&q.fl>z-40?q.fl:z},feet=Math.min(low(n.x*2,n.y*2,n.z),low(n.x*2+DX[d],n.y*2+DY[d],Math.max(m.fl,n.z-20)));
      if(e.fl-feet>12&&!climbs(n,d,rise))return null} // the quick look says it goes up a fair bit: walk it properly
    return e.fl};
  const seeds=[];for(const e of w.ents)if(/^mp_.*_spawn(_|$)/.test(e.classname)){const [x,y,z]=e.origin.split(' ').map(Number);let best=-1,bd=1e9;
    for(let cx=Math.round(x/CELL)-1;cx<=Math.round(x/CELL)+1;cx++)for(let cy=Math.round(y/CELL)-1;cy<=Math.round(y/CELL)+1;cy++){let g=null;for(let up=4;up<=28&&!g;up+=8)g=gap(cx*2,cy*2,KS,z+up);if(!g||g.nz<0.7||z-g.fl>220||g.fl>z+10)continue;const dd=(cx*CELL-x)**2+(cy*CELL-y)**2;if(dd<bd){let n=find(cx,cy,g.fl);if(n<0)n=add(cx,cy,g.fl);if(n>=0){best=n;bd=dd}}}
    seeds.push({cls:e.classname,x,y,z,n:best})}
  let h=0;const spread=()=>{for(;h<N.length;h++){const n=N[h];if(N.length>(+process.env.NAVCAP||900000)){if(process.env.NAVCAP)break;throw Error('ran away')}
    for(let d=0;d<8;d++){let z=null,jump=0,duck=0;if(!n.crouch)z=step(n,d,STEP,KS)??step(n,d,0.2,KS)/* going down under a low ceiling: no room to lift the feet, and no need */;if(z===null){z=step(n,d,STEP,KC)??(later&&map!=='mp_ship'?step(n,d,0.2,KC):null);duck=z!==null}if(z===null&&!n.crouch){z=step(n,d,JUMP,KS);jump=z!==null}if(z===null)continue;
      let m=find(n.x+DX[d],n.y+DY[d],z);if(m<0)m=add(n.x+DX[d],n.y+DY[d],z);if(m<0)continue;n.nb[d]=m;if(jump)n.jump|=1<<d;if(duck)n.duck|=1<<d}}};spread();
  // Ladders. One stands in front, climbs until the floor behind the ladder is reached, and steps over. Upper floors that
  // only ladders lead to are found this way, so go round until nothing new turns up.
  const ladders=[],brs=w.brushes.filter(b=>b.ladder&&b.max[2]-b.min[2]>40),low=(x,y,z0,z1)=>{let r=-1;for(const n of at.get(x+','+y)||[])if(N[n].z>=z0&&N[n].z<=z1&&!N[n].crouch&&(r<0||N[n].z>N[r].z))r=n;return r};
  for(let round=0,had=-1;round<6&&had!==ladders.length;round++){had=ladders.length;
    for(const b of brs)for(const side of[-1,1]){if(ladders.some(l=>l.b===b&&l.side===side))continue;const t=b.max[0]-b.min[0]<b.max[1]-b.min[1]?0:1,c=[(b.min[0]+b.max[0])/2,(b.min[1]+b.max[1])/2],half=(b.max[t]-b.min[t])/2,off=k=>t===0?[c[0]+side*k,c[1]]:[c[0],c[1]+side*k];
      const F=off(half+15.6),fx=Math.round(F[0]/CELL),fy=Math.round(F[1]/CELL);let foot=-1,fd=1e9;
      for(let i=-1;i<=1;i++)for(let j=-1;j<=1;j++){const n=low(fx+i,fy+j,b.min[2]-50,b.min[2]+30);if(n<0)continue;const o=[(fx+i)*CELL-F[0],(fy+j)*CELL-F[1]];if((t===0?o[0]:o[1])*side<-9)continue;const q=Math.hypot(...o);if(q<fd){fd=q;foot=n}}
      if(foot<0)continue;const free=(p,z)=>{const c=S.column(p[0],p[1],KS);let top=1e9;for(const i of c){if(i[1]<=z+0.5)continue;if(i[0]<=z+0.5)return -1;top=Math.min(top,i[0])}return top};
      if(free(F,N[foot].z+19)<b.max[2]-6)continue; // no room to climb on this side
      // the floor one steps onto: straight over the ladder
      let top=-1,land=null;for(let k=16;k<=44&&top<0;k+=4){const p=off(-(half+k)),cx=Math.round(p[0]/CELL),cy=Math.round(p[1]/CELL);if((t===0?(cx*CELL-c[0]):(cy*CELL-c[1]))*-side<half+14)continue;const g=S.column(cx*CELL,cy*CELL,KS);let fl=null;for(const i of g)if(i[1]>=b.max[2]-80&&i[1]<=b.max[2]+18&&i[2]>=0.7)fl=i[1];if(fl===null||fl<N[foot].z+40)continue;
        const mid=[(F[0]+cx*CELL)/2,(F[1]+cy*CELL)/2],fits=(need,over)=>free(F,fl+2)>=need&&free(mid,over)>=need;if(!fits(fl+STAND,fl+19)&&!(later&&fits(fl+6,fl+2)))continue;/* heights of the feet: the player's own height is in the columns already */top=find(cx,cy,fl);if(top<0)top=add(cx,cy,fl);land=[cx*CELL,cy*CELL]}
      if(top<0)continue;ladders.push({b,side,foot,top,F:F.map(Math.round),yaw:t===0?(side>0?180:0):(side>0?270:90),z0:N[foot].z,z1:N[top].z});(N[foot].lad??=[]).push(top);(N[top].lad??=[]).push(foot)}
    spread()}
  // distance (0-4 cells) to the nearest wall or edge
  for(const n of N)for(let d=0;d<8;d++)if(n.nb[d]<0||((n.jump|n.duck)>>d&1)||n.z-N[n.nb[d]].z>24)n.wall=0;
  for(let k=1;k<4;k++)for(const n of N)if(n.wall===k-1)for(const m of n.nb)if(m>=0&&N[m].wall>k)N[m].wall=k;
  // main area: reachable from the spawns, and able to get back
  const rev=N.map(()=>[]);N.forEach((n,i)=>{n.nb.forEach(m=>m>=0&&rev[m].push(i));for(const m of n.lad||[])rev[m].push(i)});
  const flood=(s,f)=>{const seen=new Uint8Array(N.length),q=[s];seen[s]=1;for(let h=0;h<q.length;h++)for(const m of f(q[h]))if(m>=0&&!seen[m]){seen[m]=1;q.push(m)}return seen};
  let best=0;for(const s of seeds)if(s.n>=0&&!N[s.n].main&&best<N.length/3){const a=flood(s.n,i=>N[i].lad?[...N[i].nb,...N[i].lad]:N[i].nb),b=flood(s.n,i=>rev[i]);let c=0;N.forEach((n,i)=>c+=a[i]&&b[i]);if(c>best){best=c;N.forEach((n,i)=>n.main=!!(a[i]&&b[i]))}}
  // cover: does something solid stand within 48 units, at crouching height and at eye height?
  const solidAt=(x,y,z)=>V.column(x,y,KP).some(i=>z>i[0]&&z<i[1]);
  for(const n of N)if(n.main&&n.wall<3)for(let d=0;d<8;d++){const l=(d&1)?0.7071:1;let lo=false,hi=false;for(let r=16;r<=48&&!(lo&&hi);r+=6){const x=n.x*CELL+DX[d]*r*l,y=n.y*CELL+DY[d]*r*l;lo=lo||solidAt(x,y,n.z+30);hi=hi||solidAt(x,y,n.z+60)}if(lo&&hi)n.full|=1<<d;else if(lo)n.low|=1<<d}
  return{map,later,w,ladders,ladderBlocks:brs.length,N,seeds,mainCount:best,S,V,KP,at,CELL,DX,DY};}
module.exports={build,CELL,DX,DY};
